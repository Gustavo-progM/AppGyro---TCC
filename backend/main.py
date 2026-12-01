"""API REST do app Gyro - FastAPI + MySQL 8.

Baseado nas tabelas de gyro_bd_mysql.sql. Inicie com:
    python -m uvicorn main:app --reload --host 0.0.0.0 --port 8000

AVISO: exemplo para desenvolvimento. Para produção, configure HTTPS,
permissões por função, armazenamento seguro de arquivos e implantação apropriada.
"""

from __future__ import annotations

import os
import re
from datetime import date, datetime, timedelta, timezone
from pathlib import Path
from typing import Annotated, Literal
from uuid import uuid4

import bcrypt
import jwt
import mysql.connector
from dotenv import load_dotenv
from fastapi import Depends, FastAPI, File, HTTPException, Query, UploadFile, status
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import FileResponse
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from mysql.connector import IntegrityError
from pydantic import BaseModel, EmailStr, Field

load_dotenv(Path(__file__).resolve().parent / ".env")

DB_CONFIG = {
    "host": os.getenv("MYSQL_HOST", "127.0.0.1"),
    "port": int(os.getenv("MYSQL_PORT", "3306")),
    "user": os.getenv("MYSQL_USER", "gyro_api"),
    "password": os.getenv("MYSQL_PASSWORD", ""),
    "database": os.getenv("MYSQL_DATABASE", "gyro_bd"),
    "connection_timeout": 5,
}
JWT_SECRET = os.getenv("JWT_SECRET", "")
if len(JWT_SECRET) < 32 or JWT_SECRET.startswith("SUBSTITUA"):
    raise RuntimeError("Configure JWT_SECRET com pelo menos 32 caracteres no arquivo .env")
if not DB_CONFIG["password"] or DB_CONFIG["password"].startswith("COLOQUE_"):
    raise RuntimeError("Configure MYSQL_PASSWORD no arquivo .env")

JWT_ALG = "HS256"
TOKEN_HORAS = 12
UPLOAD_DIR = Path(__file__).resolve().parent / "uploads"
MAX_FILE_SIZE = 20 * 1024 * 1024  # 20 MB por arquivo
EXTENSOES = {".pdf", ".png", ".jpg", ".jpeg", ".txt", ".docx", ".xlsx", ".csv"}
STATUS_MAQUINA = Literal["operando", "manutencao", "parada"]

app = FastAPI(title="Gyro API", version="1.0.0", description="API do aplicativo Gyro")
origins = [x.strip() for x in os.getenv("CORS_ORIGINS", "http://localhost:8080").split(",") if x.strip()]
app.add_middleware(
    CORSMiddleware,
    allow_origins=origins,
    allow_credentials=False,
    allow_methods=["GET", "POST", "PATCH", "DELETE"],
    allow_headers=["Authorization", "Content-Type"],
)
security = HTTPBearer(auto_error=False)


# ─── MySQL: abrir/fechar conexões e usar queries parametrizadas ───────────────
def obter_conexao():
    try:
        conexao = mysql.connector.connect(**DB_CONFIG)
    except mysql.connector.Error as exc:
        raise HTTPException(status_code=503, detail="Não foi possível conectar ao MySQL") from exc
    try:
        yield conexao
    finally:
        conexao.close()


def todos(conn, sql: str, params: tuple = ()) -> list[dict]:
    cur = conn.cursor(dictionary=True)
    try:
        cur.execute(sql, params)
        return cur.fetchall()
    finally:
        cur.close()


def um(conn, sql: str, params: tuple = ()) -> dict | None:
    cur = conn.cursor(dictionary=True)
    try:
        cur.execute(sql, params)
        return cur.fetchone()
    finally:
        cur.close()


def executar(conn, sql: str, params: tuple = ()) -> int:
    cur = conn.cursor()
    try:
        cur.execute(sql, params)
        novo_id = cur.lastrowid
        conn.commit()
        return novo_id
    except IntegrityError as exc:
        conn.rollback()
        if exc.errno == 1062:
            raise HTTPException(status_code=409, detail="Esse registro já existe") from exc
        if exc.errno in (1451, 1452):
            raise HTTPException(status_code=400, detail="Relacionamento inválido com outro registro") from exc
        raise
    except Exception:
        conn.rollback()
        raise
    finally:
        cur.close()


def exigir_registro(registro: dict | None, mensagem: str = "Registro não encontrado") -> dict:
    if registro is None:
        raise HTTPException(status_code=404, detail=mensagem)
    return registro


# ─── Autenticação ─────────────────────────────────────────────────────────────
class Cadastro(BaseModel):
    nome: str = Field(min_length=1, max_length=150)
    email: EmailStr
    senha: str = Field(min_length=8)


class Login(BaseModel):
    email: EmailStr
    senha: str


class PerfilEditar(BaseModel):
    nome: str | None = Field(default=None, min_length=1, max_length=150)
    email: EmailStr | None = None
    cargo: str | None = Field(default=None, max_length=100)
    departamento: str | None = Field(default=None, max_length=100)
    id_funcionario: str | None = Field(default=None, max_length=50)
    data_admissao: date | None = None
    telefone: str | None = Field(default=None, max_length=30)
    foto_url: str | None = None
    status_online: bool | None = None


def token_para(id_usuario: int) -> str:
    agora = datetime.now(timezone.utc)
    return jwt.encode(
        {"sub": str(id_usuario), "iat": agora, "exp": agora + timedelta(hours=TOKEN_HORAS)},
        JWT_SECRET,
        algorithm=JWT_ALG,
    )


def usuario_atual(
    credenciais: Annotated[HTTPAuthorizationCredentials | None, Depends(security)],
    conn=Depends(obter_conexao),
) -> dict:
    if credenciais is None or credenciais.scheme.lower() != "bearer":
        raise HTTPException(status_code=401, detail="Faça login para continuar")
    try:
        payload = jwt.decode(credenciais.credentials, JWT_SECRET, algorithms=[JWT_ALG])
        id_usuario = int(payload["sub"])
    except (jwt.PyJWTError, ValueError, TypeError, KeyError) as exc:
        raise HTTPException(status_code=401, detail="Token inválido ou expirado") from exc

    usuario = um(
        conn,
        "SELECT id, nome, email, cargo, departamento, id_funcionario, "
        "data_admissao, telefone, foto_url, status_online, criado_em "
        "FROM usuarios WHERE id = %s",
        (id_usuario,),
    )
    if not usuario:
        raise HTTPException(status_code=401, detail="Usuário não encontrado")
    return usuario


@app.get("/health")
def saude(conn=Depends(obter_conexao)):
    um(conn, "SELECT 1 AS ok")
    return {"status": "ok", "banco": "conectado"}


@app.post("/auth/cadastro", status_code=201)
def cadastro(payload: Cadastro, conn=Depends(obter_conexao)):
    senha = payload.senha.encode("utf-8")
    if len(senha) > 72:
        raise HTTPException(status_code=422, detail="Senha deve ter no máximo 72 bytes")
    senha_hash = bcrypt.hashpw(senha, bcrypt.gensalt()).decode("utf-8")
    novo_id = executar(
        conn,
        "INSERT INTO usuarios (nome, email, senha_hash) VALUES (%s, %s, %s)",
        (payload.nome.strip(), str(payload.email).lower(), senha_hash),
    )
    return {"id": novo_id, "mensagem": "Cadastro realizado"}


@app.post("/auth/login")
def login(payload: Login, conn=Depends(obter_conexao)):
    registro = um(conn, "SELECT id, senha_hash FROM usuarios WHERE email = %s", (str(payload.email).lower(),))
    senha = payload.senha.encode("utf-8")
    if not registro or len(senha) > 72 or not bcrypt.checkpw(senha, registro["senha_hash"].encode("utf-8")):
        raise HTTPException(status_code=401, detail="E-mail ou senha incorretos")
    executar(conn, "UPDATE usuarios SET status_online = 1 WHERE id = %s", (registro["id"],))
    return {"access_token": token_para(registro["id"]), "token_type": "bearer", "usuario_id": registro["id"]}


@app.post("/auth/logout")
def logout(usuario=Depends(usuario_atual), conn=Depends(obter_conexao)):
    executar(conn, "UPDATE usuarios SET status_online = 0 WHERE id = %s", (usuario["id"],))
    return {"mensagem": "Status de presença atualizado; descarte o token no Flutter"}


@app.get("/auth/me")
def meu_usuario(usuario=Depends(usuario_atual)):
    return usuario


@app.patch("/auth/me")
def atualizar_meu_usuario(payload: PerfilEditar, usuario=Depends(usuario_atual), conn=Depends(obter_conexao)):
    dados = payload.model_dump(exclude_unset=True)
    if not dados:
        return usuario
    if "nome" in dados and dados["nome"] is None:
        raise HTTPException(status_code=422, detail="Nome não pode ser vazio")
    if "email" in dados:
        if dados["email"] is None:
            raise HTTPException(status_code=422, detail="E-mail não pode ser vazio")
        dados["email"] = str(dados["email"]).lower()
    # As chaves vêm exclusivamente dos campos da classe PerfilEditar.
    campos = ", ".join(f"`{campo}` = %s" for campo in dados)
    executar(conn, f"UPDATE usuarios SET {campos} WHERE id = %s", (*dados.values(), usuario["id"]))
    return um(conn, "SELECT id, nome, email, cargo, departamento, id_funcionario, data_admissao, telefone, "
                    "foto_url, status_online, criado_em FROM usuarios WHERE id = %s", (usuario["id"],))


@app.get("/usuarios")
def listar_usuarios(usuario=Depends(usuario_atual), conn=Depends(obter_conexao)):
    return todos(conn, "SELECT id, nome, email, cargo, departamento, foto_url, status_online FROM usuarios ORDER BY nome")


# ─── Máquinas e histórico ─────────────────────────────────────────────────────
class MaquinaNova(BaseModel):
    nome: str = Field(min_length=1, max_length=150)
    setor: str = Field(min_length=1, max_length=50)
    status: STATUS_MAQUINA = "operando"


class AlterarStatus(BaseModel):
    status: STATUS_MAQUINA
    descricao: str | None = None


@app.get("/maquinas")
def listar_maquinas(usuario=Depends(usuario_atual), conn=Depends(obter_conexao)):
    return todos(conn, "SELECT id, nome, setor, status, criado_em FROM maquinas ORDER BY id")


@app.post("/maquinas", status_code=201)
def criar_maquina(payload: MaquinaNova, usuario=Depends(usuario_atual), conn=Depends(obter_conexao)):
    cur = conn.cursor()
    try:
        cur.execute("INSERT INTO maquinas (nome, setor, status) VALUES (%s, %s, %s)",
                    (payload.nome.strip(), payload.setor.strip(), payload.status))
        maquina_id = cur.lastrowid
        cur.execute("INSERT INTO historico_status (maquina_id, anterior, novo, alterado_por) VALUES (%s, NULL, %s, %s)",
                    (maquina_id, payload.status, usuario["id"]))
        conn.commit()
        return {"id": maquina_id, "mensagem": "Máquina cadastrada"}
    except Exception:
        conn.rollback()
        raise
    finally:
        cur.close()


@app.patch("/maquinas/{maquina_id}/status")
def mudar_status(maquina_id: int, payload: AlterarStatus, usuario=Depends(usuario_atual), conn=Depends(obter_conexao)):
    cur = conn.cursor(dictionary=True)
    try:
        cur.execute("SELECT id, status FROM maquinas WHERE id = %s FOR UPDATE", (maquina_id,))
        anterior = cur.fetchone()
        exigir_registro(anterior, "Máquina não encontrada")
        if anterior["status"] == payload.status:
            conn.rollback()
            return {"id": maquina_id, "status": payload.status, "mensagem": "Status já estava atualizado"}
        cur.execute("UPDATE maquinas SET status = %s WHERE id = %s", (payload.status, maquina_id))
        cur.execute(
            "INSERT INTO historico_status (maquina_id, anterior, novo, alterado_por, descricao) "
            "VALUES (%s, %s, %s, %s, %s)",
            (maquina_id, anterior["status"], payload.status, usuario["id"], payload.descricao),
        )
        conn.commit()
        return {"id": maquina_id, "status": payload.status, "mensagem": "Status atualizado"}
    except Exception:
        conn.rollback()
        raise
    finally:
        cur.close()


@app.get("/historico")
def listar_historico(maquina_id: int | None = None, limite: int = Query(default=100, ge=1, le=500),
                    usuario=Depends(usuario_atual), conn=Depends(obter_conexao)):
    sql = (
        "SELECT h.id, h.maquina_id, m.nome AS maquina_nome, h.anterior, h.novo, "
        "h.alterado_por, u.nome AS usuario_nome, h.descricao, h.data_hora "
        "FROM historico_status h JOIN maquinas m ON m.id = h.maquina_id "
        "LEFT JOIN usuarios u ON u.id = h.alterado_por "
    )
    params = []
    if maquina_id is not None:
        sql += "WHERE h.maquina_id = %s "
        params.append(maquina_id)
    sql += "ORDER BY h.data_hora DESC, h.id DESC LIMIT %s"
    params.append(limite)
    return todos(conn, sql, tuple(params))


# ─── Reuniões e calendário ────────────────────────────────────────────────────
class ReuniaoNova(BaseModel):
    titulo: str = Field(min_length=1, max_length=150)
    local: str = Field(default="", max_length=150)
    link: str | None = None
    data_hora: datetime


class ReuniaoEditar(BaseModel):
    titulo: str | None = Field(default=None, min_length=1, max_length=150)
    local: str | None = Field(default=None, max_length=150)
    link: str | None = None
    data_hora: datetime | None = None


@app.get("/reunioes")
def listar_reunioes(inicio: datetime | None = None, fim: datetime | None = None,
                    usuario=Depends(usuario_atual), conn=Depends(obter_conexao)):
    sql = "SELECT r.id, r.titulo, r.`local`, r.link, r.data_hora, r.criado_por, u.nome AS organizador, r.criado_em " \
          "FROM reunioes r LEFT JOIN usuarios u ON u.id = r.criado_por WHERE 1=1 "
    params = []
    if inicio:
        sql += "AND r.data_hora >= %s "
        params.append(inicio)
    if fim:
        sql += "AND r.data_hora <= %s "
        params.append(fim)
    sql += "ORDER BY r.data_hora"
    return todos(conn, sql, tuple(params))


@app.post("/reunioes", status_code=201)
def criar_reuniao(payload: ReuniaoNova, usuario=Depends(usuario_atual), conn=Depends(obter_conexao)):
    novo_id = executar(conn, "INSERT INTO reunioes (titulo, `local`, link, data_hora, criado_por) "
                          "VALUES (%s, %s, %s, %s, %s)",
                        (payload.titulo, payload.local, payload.link, payload.data_hora, usuario["id"]))
    return {"id": novo_id, "mensagem": "Reunião criada"}


def exigir_dono_reuniao(conn, id_reuniao: int, id_usuario: int):
    reuniao = exigir_registro(um(conn, "SELECT id, criado_por FROM reunioes WHERE id = %s", (id_reuniao,)),
                             "Reunião não encontrada")
    if reuniao["criado_por"] != id_usuario:
        raise HTTPException(status_code=403, detail="Somente o criador pode editar esta reunião")


@app.patch("/reunioes/{reuniao_id}")
def editar_reuniao(reuniao_id: int, payload: ReuniaoEditar, usuario=Depends(usuario_atual), conn=Depends(obter_conexao)):
    exigir_dono_reuniao(conn, reuniao_id, usuario["id"])
    dados = payload.model_dump(exclude_unset=True)
    if not dados:
        return {"mensagem": "Nenhuma alteração enviada"}
    if any(dados.get(campo, "ok") is None for campo in ("titulo", "local", "data_hora")):
        raise HTTPException(status_code=422, detail="Título, local e data não podem ser nulos")
    campos = ", ".join(f"`{campo}` = %s" for campo in dados)
    executar(conn, f"UPDATE reunioes SET {campos} WHERE id = %s", (*dados.values(), reuniao_id))
    return {"mensagem": "Reunião atualizada"}


@app.delete("/reunioes/{reuniao_id}")
def excluir_reuniao(reuniao_id: int, usuario=Depends(usuario_atual), conn=Depends(obter_conexao)):
    exigir_dono_reuniao(conn, reuniao_id, usuario["id"])
    executar(conn, "DELETE FROM reunioes WHERE id = %s", (reuniao_id,))
    return {"mensagem": "Reunião removida"}


# ─── Biblioteca de documentos ─────────────────────────────────────────────────
class PastaNova(BaseModel):
    nome: str = Field(min_length=1, max_length=100)


class DocumentoNovo(BaseModel):
    pasta_id: int
    nome: str = Field(min_length=1, max_length=255)
    tamanho_bytes: int = Field(default=0, ge=0)
    arquivo_url: str = Field(min_length=1)


@app.get("/pastas")
def listar_pastas(usuario=Depends(usuario_atual), conn=Depends(obter_conexao)):
    return todos(conn, "SELECT id, nome, criado_em FROM pastas_documentos ORDER BY id")


@app.post("/pastas", status_code=201)
def criar_pasta(payload: PastaNova, usuario=Depends(usuario_atual), conn=Depends(obter_conexao)):
    novo_id = executar(conn, "INSERT INTO pastas_documentos (nome) VALUES (%s)", (payload.nome,))
    return {"id": novo_id, "mensagem": "Pasta criada"}


@app.get("/documentos")
def listar_documentos(pasta_id: int | None = None, usuario=Depends(usuario_atual), conn=Depends(obter_conexao)):
    sql = "SELECT d.id, d.pasta_id, p.nome AS pasta_nome, d.nome, d.tamanho_bytes, " \
          "d.arquivo_url, d.enviado_por, d.criado_em FROM documentos d " \
          "JOIN pastas_documentos p ON p.id = d.pasta_id "
    if pasta_id is None:
        return todos(conn, sql + "ORDER BY d.criado_em DESC")
    return todos(conn, sql + "WHERE d.pasta_id = %s ORDER BY d.criado_em DESC", (pasta_id,))


@app.post("/documentos", status_code=201)
def criar_documento(payload: DocumentoNovo, usuario=Depends(usuario_atual), conn=Depends(obter_conexao)):
    novo_id = executar(conn,
        "INSERT INTO documentos (pasta_id, nome, tamanho_bytes, arquivo_url, enviado_por) "
        "VALUES (%s, %s, %s, %s, %s)",
        (payload.pasta_id, payload.nome, payload.tamanho_bytes, payload.arquivo_url, usuario["id"]),
    )
    return {"id": novo_id, "mensagem": "Documento registrado"}


@app.delete("/documentos/{documento_id}")
def excluir_documento(documento_id: int, usuario=Depends(usuario_atual), conn=Depends(obter_conexao)):
    doc = exigir_registro(um(conn, "SELECT id, enviado_por FROM documentos WHERE id = %s", (documento_id,)),
                         "Documento não encontrado")
    if doc["enviado_por"] != usuario["id"]:
        raise HTTPException(status_code=403, detail="Somente quem enviou pode excluir")
    executar(conn, "DELETE FROM documentos WHERE id = %s", (documento_id,))
    return {"mensagem": "Documento removido do banco (arquivo físico não é apagado)"}


@app.post("/arquivos/upload", status_code=201)
async def enviar_arquivo(arquivo: UploadFile = File(...), usuario=Depends(usuario_atual)):
    """Salva arquivo localmente; registre a URL retornada via POST /documentos ou /compartilhamentos."""
    nome = Path(arquivo.filename or "arquivo").name
    extensao = Path(nome).suffix.lower()
    if extensao not in EXTENSOES:
        raise HTTPException(status_code=415, detail="Tipo de arquivo não permitido")
    UPLOAD_DIR.mkdir(parents=True, exist_ok=True)
    identificador = uuid4().hex + extensao
    destino = UPLOAD_DIR / identificador
    tamanho = 0
    try:
        with destino.open("wb") as saida:
            while bloco := await arquivo.read(1024 * 1024):
                tamanho += len(bloco)
                if tamanho > MAX_FILE_SIZE:
                    raise HTTPException(status_code=413, detail="Arquivo excede 20 MB")
                saida.write(bloco)
    except Exception:
        destino.unlink(missing_ok=True)
        raise
    finally:
        await arquivo.close()
    return {"nome": nome, "arquivo_url": f"/arquivos/{identificador}", "tamanho_bytes": tamanho}


@app.get("/arquivos/{identificador}")
def baixar_arquivo(identificador: str, usuario=Depends(usuario_atual)):
    if not re.fullmatch(r"[0-9a-f]{32}\.[a-z0-9]+", identificador):
        raise HTTPException(status_code=404, detail="Arquivo não encontrado")
    arquivo = UPLOAD_DIR / identificador
    if not arquivo.is_file():
        raise HTTPException(status_code=404, detail="Arquivo não encontrado")
    # Autenticação é obrigatória, mas não há permissões individuais por arquivo.
    return FileResponse(arquivo)


# ─── Compartilhamento de arquivos ─────────────────────────────────────────────
class CompartilhamentoNovo(BaseModel):
    destinatario_id: int
    nome_arquivo: str = Field(min_length=1, max_length=255)
    arquivo_url: str = Field(min_length=1)
    tamanho: str | None = Field(default=None, max_length=20)
    descricao: str | None = None


class CompartilhamentoStatus(BaseModel):
    status: str = Field(min_length=1, max_length=50)


@app.get("/compartilhamentos")
def listar_compartilhamentos(usuario=Depends(usuario_atual), conn=Depends(obter_conexao)):
    return todos(conn,
        "SELECT c.id, c.remetente_id, remet.nome AS remetente_nome, c.destinatario_id, "
        "dest.nome AS destinatario_nome, c.nome_arquivo, c.arquivo_url, c.tamanho, "
        "c.descricao, c.status, c.enviado_em FROM compartilhamento_arquivos c "
        "JOIN usuarios remet ON remet.id = c.remetente_id "
        "JOIN usuarios dest ON dest.id = c.destinatario_id "
        "WHERE c.remetente_id = %s OR c.destinatario_id = %s ORDER BY c.enviado_em DESC",
        (usuario["id"], usuario["id"]),
    )


@app.post("/compartilhamentos", status_code=201)
def compartilhar(payload: CompartilhamentoNovo, usuario=Depends(usuario_atual), conn=Depends(obter_conexao)):
    novo_id = executar(conn,
        "INSERT INTO compartilhamento_arquivos "
        "(remetente_id, destinatario_id, nome_arquivo, arquivo_url, tamanho, descricao) "
        "VALUES (%s, %s, %s, %s, %s, %s)",
        (usuario["id"], payload.destinatario_id, payload.nome_arquivo, payload.arquivo_url,
         payload.tamanho, payload.descricao),
    )
    return {"id": novo_id, "mensagem": "Arquivo compartilhado"}


@app.patch("/compartilhamentos/{compartilhamento_id}/status")
def editar_compartilhamento_status(compartilhamento_id: int, payload: CompartilhamentoStatus,
                                 usuario=Depends(usuario_atual), conn=Depends(obter_conexao)):
    registro = exigir_registro(um(conn, "SELECT destinatario_id FROM compartilhamento_arquivos WHERE id = %s",
                                 (compartilhamento_id,)), "Compartilhamento não encontrado")
    if registro["destinatario_id"] != usuario["id"]:
        raise HTTPException(status_code=403, detail="Somente o destinatário pode alterar o status")
    executar(conn, "UPDATE compartilhamento_arquivos SET status = %s WHERE id = %s",
             (payload.status, compartilhamento_id))
    return {"mensagem": "Status atualizado"}


# ─── Chat ─────────────────────────────────────────────────────────────────────
class MensagemNova(BaseModel):
    canal_ou_grupo: str = Field(min_length=1, max_length=100)
    conteudo: str = Field(min_length=1)


@app.get("/chat/mensagens")
def listar_mensagens(canal_ou_grupo: str = Query(min_length=1),
                    limite: int = Query(default=100, ge=1, le=500),
                    usuario=Depends(usuario_atual), conn=Depends(obter_conexao)):
    mensagens = todos(conn,
        "SELECT c.id, c.remetente_id, u.nome AS remetente_nome, u.foto_url AS remetente_foto, "
        "c.canal_ou_grupo, c.conteudo, c.enviado_em FROM chat_mensagens c "
        "JOIN usuarios u ON u.id = c.remetente_id WHERE c.canal_ou_grupo = %s "
        "ORDER BY c.enviado_em DESC, c.id DESC LIMIT %s",
        (canal_ou_grupo, limite),
    )
    return list(reversed(mensagens))  # mais antigas primeiro, para a tela de chat


@app.post("/chat/mensagens", status_code=201)
def enviar_mensagem(payload: MensagemNova, usuario=Depends(usuario_atual), conn=Depends(obter_conexao)):
    novo_id = executar(conn,
        "INSERT INTO chat_mensagens (remetente_id, canal_ou_grupo, conteudo) VALUES (%s, %s, %s)",
        (usuario["id"], payload.canal_ou_grupo, payload.conteudo),
    )
    return {"id": novo_id, "mensagem": "Mensagem enviada"}
