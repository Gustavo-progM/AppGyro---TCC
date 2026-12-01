r"""
Gera a senha criptografada (bcrypt) para colar no arquivo novo_usuario.sql.

COMO USAR (no Windows, dentro da pasta backend):
    .\.venv\Scripts\python.exe gerar_hash.py
"""
from getpass import getpass

import bcrypt

senha = getpass("Digite a senha (mínimo 8 caracteres; não aparece ao digitar): ")
if len(senha) < 8:
    raise SystemExit("A senha precisa ter pelo menos 8 caracteres.")
if len(senha.encode("utf-8")) > 72:
    raise SystemExit("Senha muito longa (máximo 72 caracteres).")
if getpass("Repita a senha: ") != senha:
    raise SystemExit("As senhas não são iguais.")

print("\nCopie a linha abaixo (começa com $2b$) e cole no lugar de COLE_O_HASH_AQUI:\n")
print(bcrypt.hashpw(senha.encode("utf-8"), bcrypt.gensalt(rounds=12)).decode())
