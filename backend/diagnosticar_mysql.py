r"""Diagnóstico da conexão entre o backend Gyro e o MySQL.

Execute dentro da pasta backend:
    .\.venv\Scripts\python.exe diagnosticar_mysql.py

Lê .env localizado ao lado deste arquivo; não exibe a senha nem a chave JWT.
"""
from __future__ import annotations

import os
import socket
import sys
from pathlib import Path

try:
    import mysql.connector
    from dotenv import load_dotenv
except ImportError:
    print("ERRO: instale as dependências: python -m pip install -r requirements.txt")
    sys.exit(2)

ENV = Path(__file__).resolve().parent / ".env"
TABELAS = {
    "usuarios", "maquinas", "historico_status", "reunioes",
    "pastas_documentos", "documentos", "compartilhamento_arquivos",
    "chat_mensagens",
}


def terminar(mensagem: str, codigo: int = 1) -> None:
    print(f"\n{mensagem}")
    sys.exit(codigo)


def main() -> None:
    if not ENV.is_file():
        terminar(f"ERRO: arquivo .env não encontrado em {ENV.parent}")
    load_dotenv(ENV, override=True)

    host = os.getenv("MYSQL_HOST", "127.0.0.1").strip()
    raw_porta = os.getenv("MYSQL_PORT", "3306").strip()
    usuario = os.getenv("MYSQL_USER", "gyro_api").strip()
    senha = os.getenv("MYSQL_PASSWORD", "")
    banco = os.getenv("MYSQL_DATABASE", "gyro_bd").strip()

    try:
        porta = int(raw_porta)
        if not 1 <= porta <= 65535:
            raise ValueError
    except ValueError:
        terminar("ERRO: MYSQL_PORT inválida no .env (ex.: 3306).")

    print("=== Diagnóstico MySQL - Gyro ===")
    print(f"Configuração: host={host} | porta={porta} | usuário={usuario} | banco={banco}")
    print("Senha e JWT: ocultados por segurança.")
    if not senha or senha.upper().startswith(("TROQUE", "SUA_SENHA", "COLOQUE")):
        terminar("ERRO: MYSQL_PASSWORD ausente ou ainda com valor de exemplo no .env.")

    print("\n1) Testando rede/porta...")
    try:
        with socket.create_connection((host, porta), timeout=4):
            pass
        print("OK: porta TCP acessível.")
    except (OSError, TimeoutError) as exc:
        print(f"FALHA: não foi possível alcançar {host}:{porta} ({type(exc).__name__}).")
        terminar(
            "Confira se o serviço MySQL está iniciado e se a porta do .env coincide "
            "com a porta usada no MySQL Workbench/XAMPP. Se usar 3307, ajuste MYSQL_PORT=3307."
        )

    print("\n2) Testando autenticação e banco...")
    try:
        conexao = mysql.connector.connect(
            host=host, port=porta, user=usuario, password=senha,
            database=banco, connection_timeout=5,
        )
    except mysql.connector.Error as exc:
        numero = getattr(exc, "errno", None)
        print(f"FALHA: MySQL recusou a conexão (código {numero or 'desconhecido'}).")
        dicas = {
            1045: (
                "Acesso negado: usuário/senha ou Host da conta MySQL não correspondem. "
                "Abra ajustar_usuario_mysql.sql no Workbench (com conta administradora), "
                "escolha uma nova senha e coloque a MESMA em MYSQL_PASSWORD no .env."
            ),
            1044: (
                "Usuário sem permissão para acessar o banco. Execute os comandos GRANT "
                "de ajustar_usuario_mysql.sql no Workbench."
            ),
            1049: (
                "Banco não encontrado. Importe gyro_bd_mysql.sql no MESMO servidor/porta "
                "configurado no .env e confira MYSQL_DATABASE=gyro_bd."
            ),
            2003: "Servidor MySQL indisponível. Verifique o serviço e a porta.",
            2005: "Nome do host inválido. Confira MYSQL_HOST no .env.",
            2059: "Erro no plugin de autenticação. Confira a compatibilidade do servidor MySQL.",
        }
        terminar(dicas.get(numero, "Confira usuário, senha, host, porta e permissões no MySQL."))

    try:
        print("OK: login no MySQL realizado.")
        print("\n3) Conferindo tabelas...")
        cursor = conexao.cursor()
        try:
            cursor.execute("SHOW TABLES")
            presentes = {linha[0] for linha in cursor.fetchall()}
            faltando = sorted(TABELAS - presentes)
            if faltando:
                terminar(
                    "Faltam tabelas no banco configurado: " + ", ".join(faltando)
                    + ". Execute gyro_bd_mysql.sql no mesmo servidor, "
                    "mas evite executá-lo novamente se ele já tiver criado as tabelas."
                )
            cursor.execute("SELECT 1")
            cursor.fetchone()
            print(f"OK: {len(TABELAS)} tabelas esperadas encontradas.")
        finally:
            cursor.close()
    except mysql.connector.Error as exc:
        numero = getattr(exc, "errno", None)
        terminar(
            f"FALHA ao consultar o banco (código {numero or 'desconhecido'}). "
            "Confirme as permissões SELECT e o schema gyro_bd."
        )
    finally:
        conexao.close()

    print("\nSUCESSO: o backend tem acesso ao banco. Agora inicie o Uvicorn e teste /health.")


if __name__ == "__main__":
    main()
