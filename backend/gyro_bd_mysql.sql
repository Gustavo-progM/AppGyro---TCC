-- =====================================================================
-- gyro_bd (MySQL 8) — versão adaptada ao app Flutter
-- Base: script do parceiro. Veja no final do arquivo o que mudou.
-- =====================================================================
CREATE DATABASE IF NOT EXISTS gyro_bd
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE gyro_bd;

-- 1. Usuários e perfil corporativo (Perfil, login, chat) ---------------
CREATE TABLE usuarios (
  id              INT AUTO_INCREMENT PRIMARY KEY,
  nome            VARCHAR(150) NOT NULL,
  email           VARCHAR(150) NOT NULL UNIQUE,
  senha_hash      VARCHAR(255) NOT NULL,          -- NUNCA a senha pura (use bcrypt)
  cargo           VARCHAR(100),                   -- ex: 'Operador de Máquinas'
  departamento    VARCHAR(100),                   -- ex: 'Operações'
  id_funcionario  VARCHAR(50),                    -- ex: '24680'
  data_admissao   DATE,
  telefone        VARCHAR(30),
  foto_url        TEXT,
  status_online   BOOLEAN NOT NULL DEFAULT FALSE,
  criado_em       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 2. Máquinas e histórico de status (páginas Máquinas e Histórico) -----
CREATE TABLE maquinas (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  nome       VARCHAR(150) NOT NULL,               -- ex: 'MAQUINA 01'
  setor      VARCHAR(50)  NOT NULL,               -- ex: 'Setor B'
  status     ENUM('operando','manutencao','parada') NOT NULL DEFAULT 'operando',
  criado_em  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Uma linha para CADA mudança de status. A API grava, o app só lê.
CREATE TABLE historico_status (
  id           INT AUTO_INCREMENT PRIMARY KEY,
  maquina_id   INT NOT NULL,
  anterior     ENUM('operando','manutencao','parada') NULL,  -- NULL = status inicial
  novo         ENUM('operando','manutencao','parada') NOT NULL,
  alterado_por INT NULL,                           -- quem mudou (opcional)
  descricao    TEXT NULL,                          -- motivo (opcional)
  data_hora    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_hist_maquina FOREIGN KEY (maquina_id)
    REFERENCES maquinas(id) ON DELETE CASCADE,
  CONSTRAINT fk_hist_usuario FOREIGN KEY (alterado_por)
    REFERENCES usuarios(id) ON DELETE SET NULL,
  INDEX idx_hist_maquina (maquina_id, data_hora)
);

-- 3. Reuniões (páginas Reuniões, Calendário e card do Menu) -----------
CREATE TABLE reunioes (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  titulo     VARCHAR(150) NOT NULL,
  `local`    VARCHAR(150) NOT NULL DEFAULT '',
  link       TEXT NULL,                            -- link da videochamada (vazio = presencial)
  data_hora  DATETIME NOT NULL,
  criado_por INT NULL,
  criado_em  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_reuniao_usuario FOREIGN KEY (criado_por)
    REFERENCES usuarios(id) ON DELETE SET NULL,
  INDEX idx_reunioes_data (data_hora)
);

-- 4. Biblioteca de documentos -----------------------------------------
CREATE TABLE pastas_documentos (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  nome       VARCHAR(100) NOT NULL,
  criado_em  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE documentos (
  id             INT AUTO_INCREMENT PRIMARY KEY,
  pasta_id       INT NOT NULL,
  nome           VARCHAR(255) NOT NULL,            -- com extensão: 'manual.pdf'
  tamanho_bytes  BIGINT NOT NULL DEFAULT 0,
  arquivo_url    TEXT NOT NULL,
  enviado_por    INT NULL,
  criado_em      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_doc_pasta FOREIGN KEY (pasta_id)
    REFERENCES pastas_documentos(id) ON DELETE CASCADE,
  CONSTRAINT fk_doc_usuario FOREIGN KEY (enviado_por)
    REFERENCES usuarios(id) ON DELETE SET NULL,
  INDEX idx_doc_pasta (pasta_id, criado_em)
);

-- 5. Compartilhamento direto de arquivos entre usuários ---------------
CREATE TABLE compartilhamento_arquivos (
  id               INT AUTO_INCREMENT PRIMARY KEY,
  remetente_id     INT NOT NULL,
  destinatario_id  INT NOT NULL,
  nome_arquivo     VARCHAR(255) NOT NULL,
  arquivo_url      TEXT NOT NULL,
  tamanho          VARCHAR(20),
  descricao        TEXT,
  status           VARCHAR(50) NOT NULL DEFAULT 'Enviado',
  enviado_em       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_comp_remetente FOREIGN KEY (remetente_id)
    REFERENCES usuarios(id) ON DELETE CASCADE,
  CONSTRAINT fk_comp_destinatario FOREIGN KEY (destinatario_id)
    REFERENCES usuarios(id) ON DELETE CASCADE,
  INDEX idx_comp_destinatario (destinatario_id, enviado_em)
);

-- 6. Chat corporativo -------------------------------------------------
CREATE TABLE chat_mensagens (
  id              INT AUTO_INCREMENT PRIMARY KEY,
  remetente_id    INT NOT NULL,
  canal_ou_grupo  VARCHAR(100) NOT NULL,           -- ex: 'Ficha Técnica - Integral'
  conteudo        TEXT NOT NULL,
  enviado_em      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_chat_remetente FOREIGN KEY (remetente_id)
    REFERENCES usuarios(id) ON DELETE CASCADE,
  INDEX idx_chat_canal (canal_ou_grupo, enviado_em)
);

-- =====================================================================
-- DADOS INICIAIS
-- =====================================================================
INSERT INTO maquinas (nome, setor, status) VALUES
  ('MAQUINA 01', 'Setor A', 'operando'),
  ('MAQUINA 02', 'Setor C', 'parada'),
  ('MAQUINA 03', 'Setor B', 'manutencao');

-- "Status inicial" de cada máquina (aparece no Histórico)
INSERT INTO historico_status (maquina_id, anterior, novo)
  SELECT id, NULL, status FROM maquinas;

INSERT INTO pastas_documentos (nome) VALUES
  ('Fichas Técnicas'), ('Manuais'), ('Contratos'),
  ('Relatórios'), ('Procedimentos');

-- =====================================================================
-- O QUE MUDOU EM RELAÇÃO AO SCRIPT ORIGINAL
-- =====================================================================
-- maquinas.status         : 'Operando'/'Manutenção'/'Parada' -> ENUM minúsculo
--                           ('operando','manutencao','parada'), como o app envia.
-- historico_manutencao    : trocada por historico_status (anterior/novo/data_hora),
--                           que é o que a página Histórico mostra.
-- marcacoes               : REMOVIDA (o calendário do app mostra as reuniões).
-- reunioes                : data_reuniao + horario -> data_hora (um campo só);
--                           link_chamada -> link; adicionado `local`;
--                           removido descricao.
-- participantes_reuniao   : REMOVIDA (o app ainda não usa participantes).
-- documentos              : titulo -> nome; tamanho (texto) -> tamanho_bytes;
--                           removidos tipo e descricao (o tipo vem da extensão).
-- compartilhamento_arquivos: adicionado nome_arquivo.
-- chat_mensagens          : sem mudança de colunas (só um índice).
-- Chaves estrangeiras     : escritas no formato que o MySQL realmente cria
--                           (REFERENCES "solto" na coluna é ignorado pelo MySQL).
