-- ============================================================================
-- PetMatch - Script DDL do Banco de Dados (Adaptado para o Método TOPSIS)
-- Referência metodológica: Hwang & Yoon (1981); Teles (2016)
-- Compatível com MySQL 8.0 e MySQL Workbench (Reverse Engineer)
-- ============================================================================

CREATE DATABASE IF NOT EXISTS PetMatch
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE PetMatch;

-- ----------------------------------------------------------------------------
-- 1. Anunciantes (ONGs, Protetores Independentes e Empresas)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS anunciantes (
  id_anunciante INT PRIMARY KEY AUTO_INCREMENT,
  nome VARCHAR(100) NOT NULL,
  tipo_perfil VARCHAR(30) NOT NULL,          -- 'ONG', 'Protetor' ou 'Empresa'
  email VARCHAR(100) NOT NULL UNIQUE,
  senha VARCHAR(255) NOT NULL,
  telefone_whatsapp VARCHAR(20) NOT NULL,
  cidade VARCHAR(80) NOT NULL,
  chave_pix VARCHAR(100),
  rede_social VARCHAR(100)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 2. Adotantes (Pessoas interessadas em adotar)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS adotantes (
  id_adotante INT PRIMARY KEY AUTO_INCREMENT,
  nome VARCHAR(100) NOT NULL,
  email VARCHAR(100) NOT NULL UNIQUE,
  senha VARCHAR(255) NOT NULL,
  telefone VARCHAR(20) NOT NULL,
  cidade VARCHAR(80) NOT NULL,
  tipo_preferido VARCHAR(50)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 3. Critérios do Método TOPSIS (Catálogo de critérios CB = Benefício / CC = Custo)
--    Baseado nos Passos 2 e 3 de Teles (2016)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS criterios_topsis (
  id_criterio INT PRIMARY KEY AUTO_INCREMENT,
  codigo VARCHAR(30) NOT NULL UNIQUE,        -- Ex.: 'PORTE', 'ENERGIA', 'SOCIABILIDADE', 'INDEPENDENCIA', 'CUSTO', 'SAUDE'
  nome VARCHAR(80) NOT NULL,
  descricao VARCHAR(255),
  tipo_criterio ENUM('CB', 'CC') NOT NULL,   -- CB = Benefício (maior é melhor) | CC = Custo (menor é melhor)
  escala_min TINYINT NOT NULL DEFAULT 1,
  escala_max TINYINT NOT NULL DEFAULT 5,
  peso_padrao DECIMAL(4,2) NOT NULL,
  ativo BOOLEAN NOT NULL DEFAULT TRUE,

  CONSTRAINT chk_criterio_escala CHECK (escala_min >= 1 AND escala_max > escala_min),
  CONSTRAINT chk_criterio_peso CHECK (peso_padrao >= 0.00 AND peso_padrao <= 1.00)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 4. Perfil de Preferências do Adotante (Restrições + Vetor de Pesos W)
--    Relação 1:1 com adotantes (preenchida em questionario-perfil.jsp)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS perfil_preferencias (
  id_preferencia INT PRIMARY KEY AUTO_INCREMENT,
  id_adotante INT NOT NULL UNIQUE,

  -- Restrições / filtros eliminatórios do adotante
  especie_preferida VARCHAR(50),             -- 'Cachorro', 'Gato' ou NULL (qualquer)
  tipo_moradia VARCHAR(50) NOT NULL,         -- 'Apartamento', 'Casa sem quintal', 'Casa com quintal'
  possui_outros_animais BOOLEAN NOT NULL DEFAULT FALSE,
  possui_criancas BOOLEAN NOT NULL DEFAULT FALSE,
  aceita_necessidades_especiais BOOLEAN NOT NULL DEFAULT TRUE,

  -- Preferências alvo do adotante (escala 1 a 5)
  preferencia_porte TINYINT NOT NULL DEFAULT 3,        -- 1=Mini/Pequeno .. 5=Grande/Gigante
  preferencia_energia TINYINT NOT NULL DEFAULT 3,      -- 1=Muito calmo .. 5=Muito agitado

  -- Vetor de Pesos W do Método TOPSIS (importância de cada critério: 0.00 a 1.00)
  peso_porte DECIMAL(4,2) NOT NULL DEFAULT 0.20,
  peso_energia DECIMAL(4,2) NOT NULL DEFAULT 0.20,
  peso_sociabilidade DECIMAL(4,2) NOT NULL DEFAULT 0.20,
  peso_independencia DECIMAL(4,2) NOT NULL DEFAULT 0.15,
  peso_custo DECIMAL(4,2) NOT NULL DEFAULT 0.15,
  peso_saude DECIMAL(4,2) NOT NULL DEFAULT 0.10,

  atualizado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

  CONSTRAINT fk_preferencias_adotante
    FOREIGN KEY (id_adotante) REFERENCES adotantes(id_adotante)
    ON DELETE CASCADE,
  CONSTRAINT chk_pref_porte CHECK (preferencia_porte BETWEEN 1 AND 5),
  CONSTRAINT chk_pref_energia CHECK (preferencia_energia BETWEEN 1 AND 5),
  CONSTRAINT chk_peso_porte CHECK (peso_porte BETWEEN 0.00 AND 1.00),
  CONSTRAINT chk_peso_energia CHECK (peso_energia BETWEEN 0.00 AND 1.00),
  CONSTRAINT chk_peso_sociabilidade CHECK (peso_sociabilidade BETWEEN 0.00 AND 1.00),
  CONSTRAINT chk_peso_independencia CHECK (peso_independencia BETWEEN 0.00 AND 1.00),
  CONSTRAINT chk_peso_custo CHECK (peso_custo BETWEEN 0.00 AND 1.00),
  CONSTRAINT chk_peso_saude CHECK (peso_saude BETWEEN 0.00 AND 1.00)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 5. Pets (Dados descritivos, saúde, status + matriz de decisão TOPSIS 1 a 5)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS pets (
  id_pet INT PRIMARY KEY AUTO_INCREMENT,
  id_anunciante INT NOT NULL,
  nome VARCHAR(100) NOT NULL,
  especie VARCHAR(50) NOT NULL,              -- Cachorro, Gato, etc.
  porte VARCHAR(20) NOT NULL,                -- Pequeno, Médio, Grande
  sexo VARCHAR(10) NOT NULL,                 -- Macho, Fêmea
  idade VARCHAR(30),                         -- Ex.: '2 anos', 'Filhote'
  temperamento VARCHAR(100),                 -- Ex.: 'Dócil, calmo'
  cidade VARCHAR(80) NOT NULL,
  foto_url VARCHAR(255),
  historia_resgate TEXT,
  vacinado BOOLEAN NOT NULL DEFAULT FALSE,
  castrado BOOLEAN NOT NULL DEFAULT FALSE,
  vermifugado BOOLEAN NOT NULL DEFAULT FALSE,
  necessidades_especiais VARCHAR(255),
  status VARCHAR(20) NOT NULL DEFAULT 'Disponível', -- 'Disponível', 'Em Análise', 'Adotado'

  -- Atributos quantitativos (escala 1 a 5) para a Matriz de Decisão do TOPSIS
  escala_porte TINYINT NOT NULL DEFAULT 3,            -- 1=Muito pequeno .. 5=Grande/Gigante
  nivel_energia TINYINT NOT NULL DEFAULT 3,           -- 1=Muito calmo .. 5=Muito agitado
  sociabilidade TINYINT NOT NULL DEFAULT 3,           -- 1=Reservado .. 5=Muito sociável (CB)
  independencia TINYINT NOT NULL DEFAULT 3,           -- 1=Dependente .. 5=Independente (CB)
  custo_manutencao TINYINT NOT NULL DEFAULT 3,        -- 1=Baixo custo .. 5=Alto custo (CC)
  indice_saude TINYINT NOT NULL DEFAULT 1,            -- 1=Sem protocolo .. 5=Vacinado+Castrado+Vermifugado (CB)

  INDEX idx_pets_anunciante (id_anunciante),
  INDEX idx_pets_busca (especie, status, cidade),

  CONSTRAINT fk_pets_anunciante
    FOREIGN KEY (id_anunciante) REFERENCES anunciantes(id_anunciante)
    ON DELETE CASCADE,
  CONSTRAINT chk_pet_porte CHECK (escala_porte BETWEEN 1 AND 5),
  CONSTRAINT chk_pet_energia CHECK (nivel_energia BETWEEN 1 AND 5),
  CONSTRAINT chk_pet_sociabilidade CHECK (sociabilidade BETWEEN 1 AND 5),
  CONSTRAINT chk_pet_independencia CHECK (independencia BETWEEN 1 AND 5),
  CONSTRAINT chk_pet_custo CHECK (custo_manutencao BETWEEN 1 AND 5),
  CONSTRAINT chk_pet_saude CHECK (indice_saude BETWEEN 1 AND 5)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 6. Histórico de Ranking TOPSIS (Resultados dos Passos 6, 7 e 8 de Teles, 2016)
--    Armazena d+, d-, Pr (Ci) e % de Match para auditoria e exibição (PetRanqueado)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS historico_ranking_topsis (
  id_ranking INT PRIMARY KEY AUTO_INCREMENT,
  id_adotante INT NOT NULL,
  id_pet INT NOT NULL,
  distancia_positiva DECIMAL(8,5) NOT NULL,   -- d+ (distância euclidiana até A+)
  distancia_negativa DECIMAL(8,5) NOT NULL,   -- d- (distância euclidiana até A-)
  proximidade_relativa DECIMAL(6,5) NOT NULL, -- Pr / Ci = d- / (d+ + d-), entre 0 e 1
  percentual_match DECIMAL(5,2) NOT NULL,     -- Ci * 100 (ex.: 72.84%)
  posicao_ranking INT NOT NULL,               -- 1º, 2º, 3º...
  calculado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

  INDEX idx_ranking_adotante_data (id_adotante, calculado_em),
  INDEX idx_ranking_pet (id_pet),

  CONSTRAINT fk_ranking_adotante
    FOREIGN KEY (id_adotante) REFERENCES adotantes(id_adotante)
    ON DELETE CASCADE,
  CONSTRAINT fk_ranking_pet
    FOREIGN KEY (id_pet) REFERENCES pets(id_pet)
    ON DELETE CASCADE,
  CONSTRAINT chk_ranking_pr CHECK (proximidade_relativa BETWEEN 0.00000 AND 1.00000),
  CONSTRAINT chk_ranking_match CHECK (percentual_match BETWEEN 0.00 AND 100.00),
  CONSTRAINT chk_ranking_pos CHECK (posicao_ranking >= 1)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 7. Solicitações de Adoção (Formulário de interesse e acompanhamento)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS solicitacoes_adocao (
  id_solicitacao INT PRIMARY KEY AUTO_INCREMENT,
  id_pet INT NOT NULL,
  id_adotante INT NOT NULL,
  tipo_moradia VARCHAR(50) NOT NULL,         -- Casa, Apartamento, etc.
  possui_outros_animais BOOLEAN NOT NULL DEFAULT FALSE,
  mensagem_interesse TEXT,
  status_solicitacao VARCHAR(30) NOT NULL DEFAULT 'Em Análise', -- 'Enviada', 'Em Análise', 'Aprovada', 'Recusada'
  data_solicitacao DATE NOT NULL,

  INDEX idx_solicitacoes_pet (id_pet),
  INDEX idx_solicitacoes_adotante (id_adotante),

  CONSTRAINT fk_solicitacoes_pet
    FOREIGN KEY (id_pet) REFERENCES pets(id_pet)
    ON DELETE CASCADE,
  CONSTRAINT fk_solicitacoes_adotante
    FOREIGN KEY (id_adotante) REFERENCES adotantes(id_adotante)
    ON DELETE CASCADE
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 8. Lista de Favoritos (Pets salvos pelo adotante)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS favoritos (
  id_favorito INT PRIMARY KEY AUTO_INCREMENT,
  id_adotante INT NOT NULL,
  id_pet INT NOT NULL,

  CONSTRAINT uk_favoritos_adotante_pet UNIQUE (id_adotante, id_pet),
  INDEX idx_favoritos_pet (id_pet),

  CONSTRAINT fk_favoritos_adotante
    FOREIGN KEY (id_adotante) REFERENCES adotantes(id_adotante)
    ON DELETE CASCADE,
  CONSTRAINT fk_favoritos_pet
    FOREIGN KEY (id_pet) REFERENCES pets(id_pet)
    ON DELETE CASCADE
) ENGINE=InnoDB;
