# Backend Python do app Gyro

Este backend usa o banco **gyro_bd** do seu arquivo **gyro_bd_mysql.sql**, sem recriar tabelas ou alterar o esquema.

## 1. Onde colocar

Crie a pasta **backend** na raiz do projeto Flutter, no mesmo nível de `lib`, `android` e `pubspec.yaml`.

```
appgyrotest/
├─ android/
├─ lib/
│  ├─ pages/
│  │  ├─ api_service.dart    # continue usando; adapte as chamadas de HTTP
│  │  └─ database.dart       # não conecte diretamente ao MySQL no Flutter
│  └─ main.dart
├─ backend/
│  ├─ main.py
│  ├─ requirements.txt
│  ├─ .env                 # criado por você, com suas senhas
│  ├─ .env.exemplo
│  └─ uploads/             # gerada ao enviar um arquivo
└─ pubspec.yaml
```

## 2. Banco MySQL

1. Instale/inicie MySQL 8 e abra o MySQL Workbench.
2. Importe e execute o `gyro_bd_mysql.sql` fornecido por você **apenas uma vez**. Ele cria as tabelas e dados iniciais.
3. Opcional/recomendado: execute `criar_usuario_mysql.sql` após alterar a senha `TROQUE_POR_SENHA_FORTE`.
4. Preencha o `.env` com o usuário/senha/host corretos, conforme `.env.exemplo`.

> Se já executou seu script SQL, não o reexecute porque os INSERTs de exemplo serão repetidos.

## 3. Instalar e executar

No terminal do VS Code, entre na pasta `backend` e rode:

```powershell
cd backend
py -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
Copy-Item .env.exemplo .env
.\.venv\Scripts\python.exe -c "import secrets; print(secrets.token_urlsafe(48))"
```

Cole o resultado da última linha em `JWT_SECRET` dentro de `backend/.env`; coloque também a senha real de `MYSQL_PASSWORD`.

Depois execute:

```powershell
.\.venv\Scripts\python.exe -m uvicorn main:app --reload --host 0.0.0.0 --port 8000
```

Teste em `http://127.0.0.1:8000/health` (deve dizer `banco: conectado`) e abra a documentação interativa `http://127.0.0.1:8000/docs`.

**Dica:** no `/docs`, crie um usuário com `POST /auth/cadastro`, faça login em `POST /auth/login`, e autentique os outros endpoints com o token Bearer.

## 4. Endereços usados pelo Flutter

- **Android Emulator:** `http://10.0.2.2:8000`
- **Flutter Windows / Flutter Web no mesmo PC:** `http://localhost:8000`
- **Celular físico na mesma rede Wi-Fi:** `http://IP_DO_COMPUTADOR:8000` (precisa permitir acesso no firewall; nunca exponha sem segurança)

Use `flutter pub add http` no diretório do app Flutter.

Para Flutter Web, use a porta 8080 durante o teste (por causa do CORS):

```powershell
flutter run -d chrome --web-port 8080
```

No Android, o aplicativo precisa da permissão de INTERNET e, para HTTP local em debug, de exceção para tráfego sem TLS. Em produção use HTTPS.

## 5. Rotas da API (JSON)

| Página Flutter | Endpoint | Método |
|---|---|---|
| `login.dart` | `/auth/cadastro` | POST |
| `login.dart` | `/auth/login` | POST |
| `perfil.dart` | `/auth/me` | GET, PATCH |
| usuários (chat/compartilhamento) | `/usuarios` | GET |
| `maquinas.dart` | `/maquinas` | GET, POST |
| `maquinas.dart` | `/maquinas/{id}/status` | PATCH |
| `historico.dart` | `/historico?maquina_id=1` | GET |
| `reunioes.dart`, `calendario.dart` | `/reunioes` | GET, POST |
| `reunioes.dart` | `/reunioes/{id}` | PATCH, DELETE |
| `biblioteca.dart` | `/pastas` | GET, POST |
| `biblioteca.dart` | `/documentos?pasta_id=1` | GET |
| `biblioteca.dart` | `/documentos` | POST |
| `biblioteca.dart` | `/documentos/{id}` | DELETE |
| `comp_arquivos.dart` | `/arquivos/upload` | POST (multipart `arquivo`) |
| arquivos | `/arquivos/{identificador}` | GET (com token) |
| `comp_arquivos.dart` | `/compartilhamentos` | GET, POST |
| `comp_arquivos.dart` | `/compartilhamentos/{id}/status` | PATCH |
| `chat.dart` | `/chat/mensagens?canal_ou_grupo=Geral` | GET |
| `chat.dart` | `/chat/mensagens` | POST |

Exemplo do corpo para cadastrar usuário:

```json
{"nome": "João", "email": "joao@exemplo.com", "senha": "senha-forte-123"}
```

Exemplo para login:

```json
{"email": "joao@exemplo.com", "senha": "senha-forte-123"}
```

O login retorna `access_token`. Em todas as rotas privadas envie o cabeçalho:

```
Authorization: Bearer SEU_ACCESS_TOKEN
```

Exemplo alteração de máquina `PATCH /maquinas/1/status`:

```json
{"status": "manutencao", "descricao": "Revisão preventiva"}
```

Exemplo reunião `POST /reunioes`:

```json
{"titulo": "Reunião semanal", "local": "Sala A", "link": null, "data_hora": "2026-10-27T15:00:00"}
```

Exemplo mensagem `POST /chat/mensagens`:

```json
{"canal_ou_grupo": "Geral", "conteudo": "Olá, equipe!"}
```

Para o upload: envie multipart/form-data com o campo `arquivo`. A resposta fornece `arquivo_url`, `nome` e `tamanho_bytes`; em seguida registre via `POST /documentos` ou compartilhe via `POST /compartilhamentos`.

## 6. Integração Flutter

Seu arquivo `lib/pages/api_service.dart` já existe; **não sobrescreva sem ver o código atual**. Há um exemplo em `exemplo_api_service.dart` para adaptar, com login, listar máquinas e alterar status.

Este projeto já salva e lê dados reais no MySQL quando as chamadas HTTP do Flutter estiverem apontadas para estas rotas. Como o código dos seus arquivos `.dart` não foi fornecido, ainda pode ser necessário adaptar os nomes dos campos, modelos e chamadas.

## Observações importantes

- Este é um backend de desenvolvimento, não um sistema pronto para produção.
- As senhas usam hash bcrypt; as credenciais MySQL ficam no `.env` e não no Flutter.
- O token expira em 12 horas; logout marca o usuário como offline, mas não invalida imediatamente o token já emitido. Nunca confie em `status_online` como presença em tempo real.
- O chat é HTTP (consulta/envio), **não é WebSocket em tempo real**.
- Uploads são salvos no disco do servidor local. Qualquer usuário autenticado consegue baixar arquivos enviados; falta controle de acesso por arquivo, políticas de permissões e armazenamento durável para produção.
- As operações de escrever máquinas, pastas e compartilhar estão liberadas a qualquer usuário autenticado; para produção defina níveis de acesso.
- O SQL não contém tabela separada de contratos; a pasta de documentos `Contratos` guarda documentos dessa categoria.
- O campo `data_hora` do MySQL não registra fuso horário. Neste exemplo, use datas locais consistentes entre app e servidor.
- Não publique o `.env` no GitHub. Adicione `backend/.env`, `backend/.venv/` e `backend/uploads/` ao `.gitignore` da raiz.
