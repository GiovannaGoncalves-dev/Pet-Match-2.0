-- ============================================================================
-- PetMatch - Dados Iniciais de Teste (Seed TOPSIS)
-- Execute após rodar database/PetMatch_TOPSIS.sql
-- ============================================================================

USE PetMatch;

-- ----------------------------------------------------------------------------
-- 1. Catálogo oficial dos critérios TOPSIS (soma dos pesos padrão = 1.00)
-- ----------------------------------------------------------------------------
INSERT INTO criterios_topsis (codigo, nome, descricao, tipo_criterio, escala_min, escala_max, peso_padrao)
VALUES
  ('PORTE',         'Compatibilidade de Porte',  'Aderência do porte do pet ao espaço/preferência do tutor (1 a 5).',      'CB', 1, 5, 0.20),
  ('ENERGIA',       'Compatibilidade de Energia','Aderência do nível de energia do pet à rotina do tutor (1 a 5).',       'CB', 1, 5, 0.20),
  ('SOCIABILIDADE', 'Sociabilidade',             'Facilidade de convívio com crianças, visitas e outros animais (1 a 5).','CB', 1, 5, 0.20),
  ('INDEPENDENCIA', 'Independência',             'Capacidade de ficar bem sozinho durante parte do dia (1 a 5).',         'CB', 1, 5, 0.15),
  ('CUSTO',         'Custo de Manutenção',       'Estimativa de gasto mensal com alimentação e cuidados (1 a 5).',        'CC', 1, 5, 0.15),
  ('SAUDE',         'Prontidão Clínica / Saúde', 'Protocolo de vacinação, castração e vermifugação (1 a 5).',             'CB', 1, 5, 0.10);

-- ----------------------------------------------------------------------------
-- 2. Anunciantes de exemplo
-- ----------------------------------------------------------------------------
INSERT INTO anunciantes (nome, tipo_perfil, email, senha, telefone_whatsapp, cidade, chave_pix, rede_social)
VALUES
  ('ONG Patinhas Felizes', 'ONG', 'contato@patinhasfelizes.org', '123456', '5511999990001', 'São Paulo', 'contato@patinhasfelizes.org', '@patinhasfelizes'),
  ('Ana Protetora Independente', 'Protetor', 'ana.protetora@email.com', '123456', '5511988880002', 'Campinas', '11988880002', '@anaprotetora');

-- ----------------------------------------------------------------------------
-- 3. Adotantes de exemplo
-- ----------------------------------------------------------------------------
INSERT INTO adotantes (nome, email, senha, telefone, cidade, tipo_preferido)
VALUES
  ('Carlos Eduardo', 'carlos@email.com', '123456', '11977770001', 'São Paulo', 'Cachorro'),
  ('Mariana Silva', 'mariana@email.com', '123456', '19966660002', 'Campinas', 'Gato');

-- ----------------------------------------------------------------------------
-- 4. Perfis de Preferência (Vetor de Pesos W do questionário)
-- ----------------------------------------------------------------------------
INSERT INTO perfil_preferencias (
  id_adotante, especie_preferida, tipo_moradia, possui_outros_animais, possui_criancas,
  aceita_necessidades_especiais, preferencia_porte, preferencia_energia,
  peso_porte, peso_energia, peso_sociabilidade, peso_independencia, peso_custo, peso_saude
)
VALUES
  -- Carlos mora em apartamento, tem criança e valoriza sociabilidade e baixo custo
  (1, 'Cachorro', 'Apartamento', FALSE, TRUE, TRUE, 2, 2, 0.25, 0.15, 0.25, 0.10, 0.15, 0.10),
  -- Mariana mora em apartamento, trabalha fora e valoriza independência e calma
  (2, 'Gato', 'Apartamento', FALSE, FALSE, TRUE, 1, 2, 0.15, 0.20, 0.15, 0.25, 0.15, 0.10);

-- ----------------------------------------------------------------------------
-- 5. Pets de exemplo com atributos quantitativos TOPSIS (1 a 5)
-- ----------------------------------------------------------------------------
INSERT INTO pets (
  id_anunciante, nome, especie, porte, sexo, idade, temperamento, cidade,
  foto_url, historia_resgate, vacinado, castrado, vermifugado, necessidades_especiais, status,
  escala_porte, nivel_energia, sociabilidade, independencia, custo_manutencao, indice_saude
)
VALUES
  (
    1, 'Thor', 'Cachorro', 'Pequeno', 'Macho', '2 anos', 'Dócil e calmo', 'São Paulo',
    'assets/img/uploads/thor.jpg',
    'Resgatado próximo a um parque após abandono. Muito carinhoso com crianças.',
    TRUE, TRUE, TRUE, 'Nenhuma', 'Disponível',
    2, 2, 5, 3, 2, 5
  ),
  (
    1, 'Rex', 'Cachorro', 'Grande', 'Macho', '1 ano', 'Agitado e protetor', 'São Paulo',
    'assets/img/uploads/rex.jpg',
    'Resgatado em área rural. Precisa de bastante espaço e passeios diários.',
    TRUE, FALSE, TRUE, 'Nenhuma', 'Disponível',
    5, 5, 3, 2, 4, 3
  ),
  (
    2, 'Luna', 'Gato', 'Pequeno', 'Fêmea', '1 ano', 'Calma e independente', 'Campinas',
    'assets/img/uploads/luna.jpg',
    'Encontrada ainda filhote em uma caixa. Adora lugares tranquilos e ensolarados.',
    TRUE, TRUE, TRUE, 'Nenhuma', 'Disponível',
    1, 2, 4, 5, 1, 5
  );

-- ----------------------------------------------------------------------------
-- 6. Favoritos e Solicitações de exemplo
-- ----------------------------------------------------------------------------
INSERT INTO favoritos (id_adotante, id_pet)
VALUES
  (1, 1),
  (2, 3);

INSERT INTO solicitacoes_adocao (
  id_pet, id_adotante, tipo_moradia, possui_outros_animais,
  mensagem_interesse, status_solicitacao, data_solicitacao
)
VALUES
  (1, 1, 'Apartamento', FALSE, 'Temos telas nas janelas e muita disponibilidade para cuidar do Thor.', 'Em Análise', CURDATE());
