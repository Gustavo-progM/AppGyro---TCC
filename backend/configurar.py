r"""
Configuração inicial da API Gyro: cria o arquivo .env (senha do MySQL e chave
de segurança). É chamado automaticamente pelo instalar.bat.
"""
import secrets
from getpass import getpass
from pathlib import Path

ENV = Path(__file__).resolve().parent / ".env"


def entre_aspas(valor):
    """Protege senhas com caracteres especiais (#, $, espaço...) no .env."""
    return "'" + valor.replace("\\", "\\\\").replace("'", "\\'") + "'"


def perguntar(texto, padrao):
    resposta = input(f"{texto} [{padrao}]: ").strip()
    return resposta or padrao


def main():
    if ENV.exists():
        r = input("Ja existe um arquivo .env. Deseja refazer? (s/n) [n]: ").strip().lower()
        if r not in ("s", "sim"):
            print("Mantendo o .env atual.")
            return 0

    print("\nConfiguracao da conexao com o MySQL (Enter aceita o valor entre colchetes)\n")
    host = perguntar("Endereco do MySQL", "127.0.0.1")
    while True:
        porta = perguntar("Porta do MySQL", "3306")
        if porta.isdigit():
            break
        print("  -> Digite apenas numeros.")
    usuario = perguntar("Usuario do MySQL usado pela API", "gyro_api")
    banco = perguntar("Nome do banco", "gyro_bd")
    while True:
        senha = getpass("Senha desse usuario do MySQL (nao aparece ao digitar): ")
        if not senha:
            print("  -> A senha nao pode ficar em branco.")
        elif "${" in senha:
            print("  -> A senha nao pode conter a sequencia ${ (o programa a confundiria).")
        else:
            break

    linhas = [
        "# Arquivo criado pelo configurar.py. NAO envie para ninguem.",
        f"MYSQL_HOST={host}",
        f"MYSQL_PORT={porta}",
        f"MYSQL_USER={usuario}",
        f"MYSQL_PASSWORD={entre_aspas(senha)}",
        f"MYSQL_DATABASE={banco}",
        f"JWT_SECRET={secrets.token_urlsafe(48)}",
        "CORS_ORIGINS=http://localhost:8080",
    ]
    ENV.write_text("\n".join(linhas) + "\n", encoding="utf-8")
    print("\n[OK] Arquivo .env criado.")

    try:
        import mysql.connector

        conn = mysql.connector.connect(
            host=host, port=int(porta), user=usuario,
            password=senha, database=banco, connection_timeout=5,
        )
        conn.close()
        print("[OK] Conexao com o MySQL funcionando.")
    except Exception as exc:  # noqa: BLE001
        print(f"\n[ATENCAO] Nao foi possivel conectar ao MySQL agora: {exc}")
        print("O .env foi salvo. Confira se o MySQL esta ligado e se o usuario e a")
        print("senha existem (veja criar_usuario_mysql.sql), depois ligue a API.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
