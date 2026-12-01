# Corrigir a conexão MySQL do Gyro

O servidor FastAPI está iniciando normalmente, mas **GET /health devolve HTTP 503** porque `mysql.connector.connect` falha. O erro exibido pela API é genérico, então ainda não é possível saber se é senha, porta, usuário, servidor desligado ou permissão.

## Descoberta no ZIP original

- `backend/.env` contém uma senha preenchida.
- `backend/criar_usuario_mysql.sql` contém uma senha de exemplo **diferente**.
- O SQL original usa `CREATE USER IF NOT EXISTS`, que **não troca a senha de um usuário já existente**.

Isso sugere conflito de credenciais, **mas não comprova qual código de erro o MySQL retornou**.

## Arquivos deste ZIP

- `diagnosticar_mysql.py`: exibe o **código do erro do MySQL** e a correção provável; não exibe senha nem JWT.
- `ajustar_usuario_mysql.sql`: cria ou atualiza a senha da conta `gyro_api` e concede permissões, sem apagar os dados.

## Passo a passo no Windows

1. Copie `diagnosticar_mysql.py` para `appgyroteste/backend/`.
2. Deixe o MySQL rodando (serviço Windows ou XAMPP, conforme sua instalação).
3. Abra o PowerShell no diretório raiz do Flutter e execute:

```powershell
cd backend
.\.venv\Scripts\python.exe diagnosticar_mysql.py
```

4. Se aparecer **código 1045**, no MySQL Workbench, com uma conta administradora, abra `ajustar_usuario_mysql.sql`, substitua **as duas ocorrências** de `SENHA_FORTE_AQUI` pela mesma senha nova e execute todas as instruções. Atualize `MYSQL_PASSWORD` no `backend/.env` com essa senha (sem aspas). Recomenda-se usar uma senha forte que não contenha aspas simples para facilitar a edição do SQL.
5. Se aparecer **erro de porta**, confira a porta da conexão no MySQL Workbench ou no painel do XAMPP. Atualize `MYSQL_PORT` no `.env` (normalmente 3306, às vezes 3307).
6. Execute novamente:

```powershell
.\.venv\Scripts\python.exe diagnosticar_mysql.py
```

7. Quando o diagnóstico mostrar **SUCESSO**, inicie a API em outro terminal (ou pare a antiga com Ctrl+C):

```powershell
.\.venv\Scripts\python.exe -m uvicorn main:app --reload --host 0.0.0.0 --port 8000
```

8. Abra `http://127.0.0.1:8000/health`. Resultado esperado:

```json
{"status":"ok","banco":"conectado"}
```

Se vier outro código de erro no diagnóstico, envie **somente as mensagens do diagnóstico**, nunca `.env` ou senha.

## Sobre os arquivos Dart

Os três arquivos `api_service.dart`, `maquinas.dart` e `maquinas_data.dart` já foram recebidos. Para terminar a integração com token e carregamento, os próximos arquivos são:

- `lib/pages/login.dart`
- `lib/main.dart`
- `lib/pages/database.dart`
- `lib/pages/menu_page.dart`

Envie também o Dart de uma página que ainda falhe, caso seja outra página além de máquinas.

## Segurança

**Não envie** o `.env`, credenciais ou a pasta `.venv` ao compartilhar o projeto. O ZIP original incluía ambos. Recomenda-se trocar a senha MySQL e a chave JWT após a configuração, pois foram incluídas no arquivo compartilhado. Este pacote de correção **não contém credenciais**.

Este procedimento corrige/configura o acesso; não altera a estrutura das suas tabelas e não exclui informações.
