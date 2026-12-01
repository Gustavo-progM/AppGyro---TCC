-- =====================================================================
-- MODELO PARA CRIAR UM USUÁRIO (pelo MySQL Workbench)
--
-- ATENÇÃO: o banco NÃO guarda a senha digitada, e sim uma versão
-- criptografada (hash). O MySQL não sabe criar esse hash sozinho.
--
-- PASSO A PASSO:
--   1. Na pasta backend, rode:   .\.venv\Scripts\python.exe gerar_hash.py
--      Digite a senha provisória; o programa mostra uma linha que começa
--      com $2b$12$... — copie essa linha inteira.
--   2. Abaixo, troque cada valor entre aspas pelos dados da pessoa.
--      (Mantenha as aspas ' ' e a vírgula no fim de cada linha.)
--      Cole o hash no lugar de COLE_O_HASH_AQUI.
--   3. Execute no Workbench (raio). Para criar outra pessoa, copie o
--      bloco INSERT e troque os dados.
--
-- DICA: se preferir não mexer com hash, use o criar_usuario.bat (dois
-- cliques): ele faz as perguntas e cria tudo sozinho.
-- =====================================================================
USE gyro_bd;

INSERT INTO usuarios
  (nome, email, senha_hash, papel, cargo, departamento, id_funcionario, data_admissao, telefone)
VALUES
  ('NOME COMPLETO',                       -- nome
   'email.da.pessoa@empresa.com.br',     -- e-mail de acesso (use letras minúsculas)
   'COLE_O_HASH_AQUI',                   -- senha criptografada (passo 1)
   'funcionario',                        -- 'funcionario' ou 'admin'
   'Cargo da pessoa',                    -- cargo (pode ser NULL, sem aspas)
   'Departamento',                       -- departamento (pode ser NULL)
   '00000',                              -- matrícula / ID do funcionário (pode ser NULL)
   '2026-01-31',                         -- data de admissão AAAA-MM-DD (pode ser NULL)
   '(11) 90000-0000');                   -- telefone (pode ser NULL)

-- Conferir (a senha não aparece):
SELECT id, nome, email, papel, cargo, departamento FROM usuarios ORDER BY id;
