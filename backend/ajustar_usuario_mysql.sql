-- IMPORTANTE: execute no MySQL Workbench conectado à MESMA instância
-- (host/porta) informada no backend/.env, com um usuário administrador.
-- NÃO exclui tabelas nem dados do banco gyro_bd.
--
-- 1) Substitua AS DUAS ocorrências de SENHA_FORTE_AQUI pela mesma senha
--    forte que você escolheu. Não deixe o texto de exemplo.
-- 2) Execute todas as instruções.
-- 3) Coloque essa mesma senha em MYSQL_PASSWORD no backend/.env.
-- 4) Apague sua senha deste arquivo SQL depois de executar (ou não o compartilhe).

CREATE USER IF NOT EXISTS 'gyro_api'@'127.0.0.1'
  IDENTIFIED BY 'SENHA_FORTE_AQUI';

-- ALTER USER é ESSENCIAL: atualiza a senha se o usuário já existia.
ALTER USER 'gyro_api'@'127.0.0.1'
  IDENTIFIED BY 'SENHA_FORTE_AQUI';

GRANT SELECT, INSERT, UPDATE, DELETE ON gyro_bd.*
  TO 'gyro_api'@'127.0.0.1';

-- Opcional: confira se a conta existe; não mostra a senha:
SELECT User, Host FROM mysql.user WHERE User = 'gyro_api';
