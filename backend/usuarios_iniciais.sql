-- =====================================================================
-- USUÁRIOS INICIAIS DO APP (1 administrador + 4 funcionários)
--
-- COMO USAR:
--   1. No MySQL Workbench, conecte com a conta ADMINISTRATIVA (root).
--      (não use o usuário gyro_api: ele não tem permissão de ALTER)
--   2. Abra este arquivo e clique no raio (executar tudo) UMA ÚNICA VEZ.
--
-- As senhas abaixo estão guardadas CRIPTOGRAFADAS (bcrypt), como a API exige.
-- As senhas de verdade (provisórias) foram entregues a você na conversa.
-- =====================================================================
USE gyro_bd;

-- 1) Nova coluna "papel" (administrador ou funcionário).
--    Só é criada se ainda não existir (pode rodar em qualquer banco).
SET @existe = (SELECT COUNT(*) FROM information_schema.COLUMNS
               WHERE TABLE_SCHEMA = 'gyro_bd' AND TABLE_NAME = 'usuarios'
                 AND COLUMN_NAME = 'papel');
SET @comando = IF(@existe = 0,
  'ALTER TABLE usuarios ADD COLUMN papel ENUM(''admin'',''funcionario'') NOT NULL DEFAULT ''funcionario'' AFTER senha_hash',
  'SELECT ''coluna papel ja existe'' AS aviso');
PREPARE stmt FROM @comando;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- 2) Os 5 usuários.
INSERT INTO usuarios
  (nome, email, senha_hash, papel, cargo, departamento, id_funcionario, data_admissao, telefone)
VALUES
  ('Administrador', 'admin@technova.com.br', '$2b$12$ajEi587IaPdpx6n70XQ/seU73.75wywAmUDLxnzhZFkPK4LIhUdeW', 'admin', 'Administrador do Sistema', 'Tecnologia', 'ADM001', NULL, '(11) 90000-0001'),
  ('Edward Santana', 'edward.santana@technova.com.br', '$2b$12$bKuZmSxlnNKMMgHnJ6aDjemTWbK4XaeGu4VyIw7ZETBiPkhgZXp9i', 'funcionario', 'Analista de Sistemas Pleno', 'Tecnologia', '24680', '2026-06-01', '(11) 90000-0002'),
  ('Mariana Souza', 'mariana.souza@technova.com.br', '$2b$12$Dtr7FktdgKo4zMPToK6rQ.BVR7OrFMw6B8Anvfu2LpCNGH8ILuUKm', 'funcionario', 'Operadora de Máquinas', 'Operações', '24681', '2025-03-10', '(11) 90000-0003'),
  ('Carlos Lima', 'carlos.lima@technova.com.br', '$2b$12$QN9OKoTzPznwfyT40L5ZauljVIVKiWjYgWwnORKpHdgwdGyqq3q4K', 'funcionario', 'Técnico de Manutenção', 'Manutenção', '24682', '2024-08-19', '(11) 90000-0004'),
  ('Fernanda Alves', 'fernanda.alves@technova.com.br', '$2b$12$88TjqcwewP3OUfI1uqvSZe.3iGUyIvaLoYqVKzZg8cbcZPq65jga6', 'funcionario', 'Supervisora de Produção', 'Produção', '24683', '2023-11-06', '(11) 90000-0005');

-- 3) Conferir (as senhas NÃO aparecem, só os dados):
SELECT id, nome, email, papel, cargo, departamento FROM usuarios ORDER BY id;
