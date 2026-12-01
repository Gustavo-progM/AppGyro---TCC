-- Execute no MySQL Workbench usando uma conta administrativa.
-- Execute primeiro o arquivo gyro_bd_mysql.sql para criar as tabelas.
-- SUBSTITUA A SENHA abaixo antes de executar!
CREATE USER IF NOT EXISTS 'gyro_api'@'127.0.0.1' IDENTIFIED BY 'TROQUE_POR_SENHA_FORTE';
GRANT SELECT, INSERT, UPDATE, DELETE ON gyro_bd.* TO 'gyro_api'@'127.0.0.1';
-- O usuário da API não precisa de CREATE, DROP ou ALTER.
