r"""
Cria um usuário do app Gyro direto no banco de dados (MySQL).

COMO USAR (no Windows, dentro da pasta backend):
    .\.venv\Scripts\python.exe criar_usuario.py
ou dê dois cliques no arquivo criar_usuario.bat

O script faz as perguntas, criptografa a senha (bcrypt) e grava no banco.
Usa as mesmas configurações do arquivo .env da API.
"""
import os
import re
import sys
from datetime import datetime
from getpass import getpass
from pathlib import Path

import bcrypt
import mysql.connector
from dotenv import load_dotenv

load_dotenv(Path(__file__).resolve().parent / ".env")

CONFIG = {
    "host": os.getenv("MYSQL_HOST", "127.0.0.1"),
    "port": int(os.getenv("MYSQL_PORT", "3306")),
    "user": os.getenv("MYSQL_USER", "gyro_api"),
    "password": os.getenv("MYSQL_PASSWORD", ""),
    "database": os.getenv("MYSQL_DATABASE", "gyro_bd"),
    "connection_timeout": 5,
}

EMAIL_OK = re.compile(r"^[^@\s]+@[^@\s]+\.[^@\s]+$")


def perguntar(texto, obrigatorio=False, maximo=150):
    """Faz uma pergunta. Se não for obrigatória, Enter deixa em branco."""
    while True:
        resposta = input(texto + (" " if obrigatorio else " (Enter para pular) ")).strip()
        if not resposta and obrigatorio:
            print("  -> Este campo é obrigatório.")
            continue
        if len(resposta) > maximo:
            print(f"  -> Máximo de {maximo} caracteres.")
            continue
        return resposta or None


def perguntar_email():
    while True:
        email = input("E-mail de acesso: ").strip().lower()
        if EMAIL_OK.match(email) and len(email) <= 150:
            return email
        print("  -> E-mail inválido. Exemplo: nome.sobrenome@empresa.com.br")


def perguntar_data():
    while True:
        texto = input("Data de admissão DD/MM/AAAA (Enter para pular): ").strip()
        if not texto:
            return None
        try:
            return datetime.strptime(texto, "%d/%m/%Y").date()
        except ValueError:
            print("  -> Data inválida. Exemplo: 15/03/2025")


def perguntar_papel():
    while True:
        r = input("Tipo de usuário: [1] Funcionário  [2] Administrador (Enter = 1): ").strip()
        if r in ("", "1"):
            return "funcionario"
        if r == "2":
            return "admin"
        print("  -> Digite 1 ou 2.")


def perguntar_senha():
    while True:
        senha = getpass("Senha provisória (mínimo 8 caracteres; não aparece ao digitar): ")
        if len(senha) < 8:
            print("  -> A senha precisa ter pelo menos 8 caracteres.")
            continue
        if len(senha.encode("utf-8")) > 72:
            print("  -> Senha muito longa (máximo 72 caracteres).")
            continue
        if getpass("Repita a senha: ") != senha:
            print("  -> As senhas não são iguais. Tente de novo.")
            continue
        return senha


def criar_um(conn):
    print("\n=== NOVO USUÁRIO ===")
    nome = perguntar("Nome completo:", obrigatorio=True)
    email = perguntar_email()
    papel = perguntar_papel()
    cargo = perguntar("Cargo (ex.: Operador de Máquinas):", maximo=100)
    departamento = perguntar("Departamento (ex.: Operações):", maximo=100)
    id_funcionario = perguntar("Matrícula / ID do funcionário:", maximo=50)
    telefone = perguntar("Telefone:", maximo=30)
    admissao = perguntar_data()
    senha = perguntar_senha()

    senha_hash = bcrypt.hashpw(senha.encode("utf-8"), bcrypt.gensalt(rounds=12)).decode()

    cur = conn.cursor()
    try:
        cur.execute(
            "INSERT INTO usuarios "
            "(nome, email, senha_hash, papel, cargo, departamento, id_funcionario, data_admissao, telefone) "
            "VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s)",
            (nome, email, senha_hash, papel, cargo, departamento, id_funcionario, admissao, telefone),
        )
        conn.commit()
    except mysql.connector.IntegrityError as exc:
        conn.rollback()
        if exc.errno == 1062:
            print(f"\n[ERRO] Já existe um usuário com o e-mail {email}.")
        else:
            print(f"\n[ERRO] Não foi possível criar: {exc}")
        return
    except mysql.connector.Error as exc:
        conn.rollback()
        if exc.errno == 1054:
            print("\n[ERRO] A tabela usuarios não tem a coluna 'papel'. "
                  "Execute antes o arquivo usuarios_iniciais.sql no MySQL Workbench.")
        else:
            print(f"\n[ERRO] Não foi possível criar: {exc}")
        return
    finally:
        cur.close()

    print(f"\n[OK] Usuário criado: {nome} <{email}> ({'administrador' if papel == 'admin' else 'funcionário'})")
    print("     Entregue o e-mail e a senha provisória à pessoa.")


def main():
    if not CONFIG["password"] or CONFIG["password"].startswith("COLOQUE_"):
        print("[ERRO] Configure MYSQL_PASSWORD no arquivo .env da pasta backend.")
        return 1
    try:
        conn = mysql.connector.connect(**CONFIG)
    except mysql.connector.Error as exc:
        print(f"[ERRO] Não foi possível conectar ao MySQL: {exc}")
        print("       Confira se o MySQL está ligado e se o arquivo .env está certo.")
        return 1

    try:
        while True:
            criar_um(conn)
            outro = input("\nCriar outro usuário? (s/n): ").strip().lower()
            if outro not in ("s", "sim"):
                break
    finally:
        conn.close()
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except KeyboardInterrupt:
        print("\nCancelado.")
        sys.exit(1)
