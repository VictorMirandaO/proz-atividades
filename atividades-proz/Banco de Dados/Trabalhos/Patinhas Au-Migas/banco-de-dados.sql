--- 22-05-2026 09:18:21 SQLite
-- ==========================================
-- ETAPA 1: LIMPANDO O BANCO DE DADOS (DROP)
-- Desativamos as chaves estrangeiras temporariamente para evitar erros na exclusão
-- ==========================================
PRAGMA foreign_keys = OFF;

DROP TABLE IF EXISTS ITENS_VENDA;
DROP TABLE IF EXISTS AGENDAMENTOS;
DROP TABLE IF EXISTS VENDAS_PRODUTOS;
DROP TABLE IF EXISTS MOVIMENTACOES_ESTOQUE;
DROP TABLE IF EXISTS ASSINATURAS_MENSALIDADES;
DROP TABLE IF EXISTS PETS;
DROP TABLE IF EXISTS LOGS_AUDITORIA;
DROP TABLE IF EXISTS CLIENTES;
DROP TABLE IF EXISTS ESTOQUE_LOTES;
DROP TABLE IF EXISTS FUNCIONARIOS;
DROP TABLE IF EXISTS PRODUTOS;
DROP TABLE IF EXISTS PRECOS_FRANQUIAS;
DROP TABLE IF EXISTS CUSTOS_OPERACIONAIS;
DROP TABLE IF EXISTS FORNECEDORES;
DROP TABLE IF EXISTS SERVICOS;
DROP TABLE IF EXISTS PERFIS_ACESSO;
DROP TABLE IF EXISTS FRANQUIAS;

-- Reativamos a verificação de chaves estrangeiras
PRAGMA foreign_keys = ON;


-- ==========================================
-- ETAPA 2: CRIANDO AS TABELAS (DDL)
-- ==========================================

-- NÍVEL 0
CREATE TABLE FRANQUIAS (
    id_franquia INTEGER PRIMARY KEY AUTOINCREMENT,
    nome_unidade VARCHAR(100) NOT NULL,
    cnpj VARCHAR(20) NOT NULL,
    cidade VARCHAR(100) NOT NULL,
    estado CHAR(2) NOT NULL
);

CREATE TABLE PERFIS_ACESSO (
    id_perfil INTEGER PRIMARY KEY AUTOINCREMENT,
    nome_perfil VARCHAR(50) NOT NULL,
    permissoes TEXT NOT NULL
);

CREATE TABLE SERVICOS (
    id_servico INTEGER PRIMARY KEY AUTOINCREMENT,
    nome_servico VARCHAR(100) NOT NULL,
    categoria VARCHAR(50)
);

CREATE TABLE FORNECEDORES (
    id_fornecedor INTEGER PRIMARY KEY AUTOINCREMENT,
    nome_fornecedor VARCHAR(100) NOT NULL,
    cnpj VARCHAR(20) NOT NULL
);

-- NÍVEL 1
CREATE TABLE CUSTOS_OPERACIONAIS (
    id_custo INTEGER PRIMARY KEY AUTOINCREMENT,
    id_franquia INTEGER,
    descricao VARCHAR(255) NOT NULL,
    valor DECIMAL(10,2) NOT NULL,
    data_competencia DATE,
    FOREIGN KEY (id_franquia) REFERENCES FRANQUIAS(id_franquia)
);

CREATE TABLE PRECOS_FRANQUIAS (
    id_preco_franquia INTEGER PRIMARY KEY AUTOINCREMENT,
    id_franquia INTEGER,
    id_servico INTEGER,
    preco_local DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (id_franquia) REFERENCES FRANQUIAS(id_franquia),
    FOREIGN KEY (id_servico) REFERENCES SERVICOS(id_servico)
);

CREATE TABLE PRODUTOS (
    id_produto INTEGER PRIMARY KEY AUTOINCREMENT,
    id_fornecedor INTEGER,
    nome_produto VARCHAR(100) NOT NULL,
    e_medicamento BOOLEAN,
    FOREIGN KEY (id_fornecedor) REFERENCES FORNECEDORES(id_fornecedor)
);

-- NÍVEL 2
CREATE TABLE FUNCIONARIOS (
    id_funcionario INTEGER PRIMARY KEY AUTOINCREMENT,
    id_franquia INTEGER,
    id_perfil INTEGER,
    nome VARCHAR(100) NOT NULL,
    cargo VARCHAR(50),
    cpf VARCHAR(14),
    percentual_comissao DECIMAL(5,2),
    senha_hash VARCHAR(255),
    status_usuario VARCHAR(20),
    FOREIGN KEY (id_franquia) REFERENCES FRANQUIAS(id_franquia),
    FOREIGN KEY (id_perfil) REFERENCES PERFIS_ACESSO(id_perfil)
);

CREATE TABLE ESTOQUE_LOTES (
    id_lote INTEGER PRIMARY KEY AUTOINCREMENT,
    id_produto INTEGER,
    id_franquia INTEGER,
    numero_lote VARCHAR(50) NOT NULL,
    data_validade DATE,
    quantidade_atual INTEGER,
    custo_unitario DECIMAL(10,2),
    FOREIGN KEY (id_produto) REFERENCES PRODUTOS(id_produto),
    FOREIGN KEY (id_franquia) REFERENCES FRANQUIAS(id_franquia)
);

CREATE TABLE CLIENTES (
    id_cliente INTEGER PRIMARY KEY AUTOINCREMENT,
    id_franquia_cadastro INTEGER,
    nome_completo VARCHAR(150) NOT NULL,
    cpf VARCHAR(14) NOT NULL,
    telefone VARCHAR(20),
    email VARCHAR(100),
    consentimento_lgpd BOOLEAN,
    data_consentimento DATETIME,
    dados_anonimizados BOOLEAN,
    FOREIGN KEY (id_franquia_cadastro) REFERENCES FRANQUIAS(id_franquia)
);

-- NÍVEL 3
CREATE TABLE LOGS_AUDITORIA (
    id_log INTEGER PRIMARY KEY AUTOINCREMENT,
    id_funcionario INTEGER,
    tabela_afetada VARCHAR(50) NOT NULL,
    acao VARCHAR(50) NOT NULL,
    dados_antigos TEXT,
    dados_novos TEXT,
    data_hora DATETIME,
    ip_origem VARCHAR(45),
    FOREIGN KEY (id_funcionario) REFERENCES FUNCIONARIOS(id_funcionario)
);

CREATE TABLE PETS (
    id_pet INTEGER PRIMARY KEY AUTOINCREMENT,
    id_cliente INTEGER,
    nome VARCHAR(100) NOT NULL,
    especie VARCHAR(50),
    raca VARCHAR(50),
    data_nascimento DATE,
    FOREIGN KEY (id_cliente) REFERENCES CLIENTES(id_cliente)
);

CREATE TABLE ASSINATURAS_MENSALIDADES (
    id_assinatura INTEGER PRIMARY KEY AUTOINCREMENT,
    id_cliente INTEGER,
    id_franquia INTEGER,
    nome_plano VARCHAR(50) NOT NULL,
    valor_mensal DECIMAL(10,2) NOT NULL,
    status VARCHAR(20) NOT NULL,
    FOREIGN KEY (id_cliente) REFERENCES CLIENTES(id_cliente),
    FOREIGN KEY (id_franquia) REFERENCES FRANQUIAS(id_franquia)
);

CREATE TABLE MOVIMENTACOES_ESTOQUE (
    id_movimentacao INTEGER PRIMARY KEY AUTOINCREMENT,
    id_lote INTEGER,
    tipo VARCHAR(20) NOT NULL,
    quantidade INTEGER,
    data_movimentacao DATETIME,
    motivo VARCHAR(100),
    FOREIGN KEY (id_lote) REFERENCES ESTOQUE_LOTES(id_lote)
);

-- NÍVEL 4
CREATE TABLE VENDAS_PRODUTOS (
    id_venda INTEGER PRIMARY KEY AUTOINCREMENT,
    id_franquia INTEGER,
    id_cliente INTEGER,
    id_funcionario INTEGER,
    data_venda DATETIME NOT NULL,
    valor_total DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (id_franquia) REFERENCES FRANQUIAS(id_franquia),
    FOREIGN KEY (id_cliente) REFERENCES CLIENTES(id_cliente),
    FOREIGN KEY (id_funcionario) REFERENCES FUNCIONARIOS(id_funcionario)
);

CREATE TABLE AGENDAMENTOS (
    id_agendamento INTEGER PRIMARY KEY AUTOINCREMENT,
    id_franquia INTEGER,
    id_pet INTEGER,
    id_servico INTEGER,
    id_funcionario INTEGER,
    data_hora DATETIME NOT NULL,
    valor_cobrado DECIMAL(10,2),
    status VARCHAR(20),
    avaliacao_atendimento INTEGER,
    FOREIGN KEY (id_franquia) REFERENCES FRANQUIAS(id_franquia),
    FOREIGN KEY (id_pet) REFERENCES PETS(id_pet),
    FOREIGN KEY (id_servico) REFERENCES SERVICOS(id_servico),
    FOREIGN KEY (id_funcionario) REFERENCES FUNCIONARIOS(id_funcionario)
);

-- NÍVEL 5
CREATE TABLE ITENS_VENDA (
    id_item_venda INTEGER PRIMARY KEY AUTOINCREMENT,
    id_venda INTEGER,
    id_lote INTEGER,
    quantidade INTEGER NOT NULL,
    preco_unitario_pago DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (id_venda) REFERENCES VENDAS_PRODUTOS(id_venda),
    FOREIGN KEY (id_lote) REFERENCES ESTOQUE_LOTES(id_lote)
);


-- ==========================================
-- 1. TABELAS BASE (Sem chaves estrangeiras)
-- ==========================================

INSERT INTO FRANQUIAS (nome_unidade, cnpj, cidade, estado) 
VALUES 
    ('Matriz Centro', '12.345.678/0001-99', 'Belo Horizonte', 'MG'),
    ('Unidade Venda Nova', '12.345.678/0002-88', 'Belo Horizonte', 'MG'),
    ('Unidade Eldorado', '12.345.678/0003-77', 'Contagem', 'MG'),
    ('Unidade Centro Betim', '12.345.678/0004-66', 'Betim', 'MG');

INSERT INTO PERFIS_ACESSO (nome_perfil, permissoes) 
VALUES 
    ('Administrador', 'ALL'), 
    ('Veterinário', 'READ_PETS, WRITE_MEDICAL'), 
    ('Recepcionista', 'READ_CLIENTS, WRITE_AGENDA'),
    ('Gerente de Unidade', 'READ_ALL, WRITE_REPORTS'),
    ('Tosador/Banhista', 'READ_AGENDA');

INSERT INTO SERVICOS (nome_servico, categoria) 
VALUES 
    ('Banho e Tosa Completo', 'Estética'), 
    ('Consulta Veterinária Padrão', 'Saúde'),
    ('Tosa Higiênica', 'Estética'),
    ('Aplicação de Vacina V10', 'Saúde'),
    ('Exame de Sangue (Hemograma)', 'Saúde');

INSERT INTO FORNECEDORES (nome_fornecedor, cnpj) 
VALUES 
    ('Distribuidora VetPremium', '98.765.432/0001-11'),
    ('MinasVet Suprimentos', '87.654.321/0002-22'),
    ('Rações BH Atacadista', '76.543.210/0003-33');

-- ==========================================
-- 2. TABELAS INTERMEDIÁRIAS (Dependem das base)
-- ==========================================

INSERT INTO CUSTOS_OPERACIONAIS (id_franquia, descricao, valor, data_competencia)
VALUES 
    (1, 'Aluguel do imóvel - Matriz', 5000.00, '2026-05-01'),
    (1, 'Conta de Energia (Cemig)', 850.50, '2026-05-05'),
    (2, 'Aluguel do imóvel - Venda Nova', 3200.00, '2026-05-01'),
    (3, 'Conta de Água (Copasa) - Eldorado', 300.00, '2026-05-10'),
    (4, 'Internet Fibra Óptica', 120.00, '2026-05-15');

INSERT INTO PRECOS_FRANQUIAS (id_franquia, id_servico, preco_local)
VALUES 
    (1, 1, 80.00),
    (2, 1, 70.00),
    (3, 1, 75.00),
    (1, 2, 150.00),
    (4, 2, 120.00);

INSERT INTO PRODUTOS (id_fornecedor, nome_produto, e_medicamento) 
VALUES 
    (1, 'Antipulgas Max', 1),
    (2, 'Vacina V10 Importada', 1),
    (3, 'Ração Super Premium 15kg', 0),
    (1, 'Shampoo Hipoalergênico 500ml', 0);

INSERT INTO CLIENTES (id_franquia_cadastro, nome_completo, cpf, telefone, email, consentimento_lgpd, data_consentimento, dados_anonimizados)
VALUES 
    (1, 'Carlos Almeida', '111.222.333-44', '(31) 98888-7777', 'carlos@email.com', 1, '2026-05-20 10:00:00', 0),
    (2, 'Mariana Silva', '222.333.444-55', '(31) 97777-6666', 'mari.silva@email.com', 1, '2026-05-21 09:30:00', 0),
    (3, 'Roberto Costa', '333.444.555-66', '(31) 96666-5555', 'roberto.costa@email.com', 1, '2026-05-21 14:15:00', 0),
    (4, 'Fernanda Lima', '444.555.666-77', '(31) 95555-4444', 'nanda_lima@email.com', 1, '2026-05-22 08:00:00', 0),
    (1, 'Lucas Souza', '555.666.777-88', '(31) 94444-3333', 'lucas.sz@email.com', 1, '2026-05-22 10:20:00', 0);

INSERT INTO FUNCIONARIOS (id_franquia, id_perfil, nome, cargo, cpf, percentual_comissao, senha_hash, status_usuario)
VALUES 
    (1, 2, 'Dra. Ana Costa', 'Médica Veterinária', '555.666.777-88', 15.00, 'hash1234', 'Ativo'),
    (1, 3, 'Marcos Paulo', 'Recepcionista', '666.777.888-99', 0.00, 'hash5678', 'Ativo'),
    (2, 4, 'Juliana Alves', 'Gerente de Unidade', '777.888.999-00', 5.00, 'hash9012', 'Ativo'),
    (3, 2, 'Dr. Pedro Rocha', 'Médico Veterinário', '888.999.000-11', 15.00, 'hash3456', 'Ativo'),
    (1, 5, 'Roberto Santos', 'Banhista/Tosador', '999.000.111-22', 10.00, 'hash7890', 'Ativo');

INSERT INTO ESTOQUE_LOTES (id_produto, id_franquia, numero_lote, data_validade, quantidade_atual, custo_unitario)
VALUES 
    (1, 1, 'LOTE-2026-A', '2027-12-01', 50, 45.50),
    (2, 1, 'LOTE-VAC-01', '2026-10-15', 30, 80.00),
    (3, 3, 'LOTE-RAC-99', '2027-05-20', 20, 150.00),
    (4, 2, 'LOTE-SHP-55', '2028-01-10', 40, 25.00),
    (1, 4, 'LOTE-2026-B', '2027-12-01', 15, 45.50);

-- ==========================================
-- 3. TABELAS AVANÇADAS E OPERACIONAIS
-- ==========================================

INSERT INTO PETS (id_cliente, nome, especie, raca, data_nascimento)
VALUES 
    (1, 'Rex', 'Cachorro', 'Golden Retriever', '2020-03-15'),
    (2, 'Mia', 'Gato', 'Siamês', '2022-07-10'),
    (3, 'Thor', 'Cachorro', 'Pitbull', '2019-11-22'),
    (4, 'Luna', 'Cachorro', 'Poodle', '2021-05-05'),
    (5, 'Simba', 'Gato', 'SRD', '2023-01-12');

INSERT INTO ASSINATURAS_MENSALIDADES (id_cliente, id_franquia, nome_plano, valor_mensal, status)
VALUES 
    (1, 1, 'Plano Premium Banho Semanal', 250.00, 'Ativo'),
    (2, 2, 'Plano Saúde Preventiva', 120.00, 'Ativo');

INSERT INTO MOVIMENTACOES_ESTOQUE (id_lote, tipo, quantidade, data_movimentacao, motivo)
VALUES 
    (1, 'Entrada', 50, '2026-05-01 08:00:00', 'Compra com fornecedor Distribuidora VetPremium'),
    (1, 'Saida', 1, '2026-05-20 11:30:00', 'Venda realizada no caixa Matriz'),
    (2, 'Entrada', 30, '2026-05-05 14:00:00', 'Recebimento de lote de vacinas');

INSERT INTO LOGS_AUDITORIA (id_funcionario, tabela_afetada, acao, dados_antigos, dados_novos, data_hora, ip_origem)
VALUES 
    (1, 'CLIENTES', 'INSERT', NULL, 'Novo cliente: Carlos Almeida', '2026-05-20 10:05:00', '192.168.0.15'),
    (3, 'PRECOS_FRANQUIAS', 'UPDATE', 'Preço antigo: 65.00', 'Preço novo: 70.00', '2026-05-21 09:00:00', '192.168.1.50');

INSERT INTO AGENDAMENTOS (id_franquia, id_pet, id_servico, id_funcionario, data_hora, valor_cobrado, status, avaliacao_atendimento)
VALUES 
    (1, 1, 2, 1, '2026-05-22 14:00:00', 150.00, 'Concluído', 5),
    (1, 4, 1, 5, '2026-05-23 09:00:00', 80.00, 'Agendado', NULL),
    (3, 3, 4, 4, '2026-05-23 10:30:00', 120.00, 'Agendado', NULL),
    (2, 2, 2, 1, '2026-05-24 15:00:00', 150.00, 'Agendado', NULL);

INSERT INTO VENDAS_PRODUTOS (id_franquia, id_cliente, id_funcionario, data_venda, valor_total)
VALUES 
    (1, 1, 2, '2026-05-20 11:30:00', 65.00),
    (3, 3, 4, '2026-05-21 16:45:00', 250.00),
    (2, 2, 3, '2026-05-22 09:15:00', 45.00);

INSERT INTO ITENS_VENDA (id_venda, id_lote, quantidade, preco_unitario_pago)
VALUES 
    (1, 1, 1, 65.00),
    (2, 3, 1, 250.00),
    (3, 4, 1, 45.00),
    (3, 1, 1, 65.00);
-- ==========================================
-- ETAPA 4: LENDO OS DADOS (DQL / SELECT)
-- ==========================================

SELECT * FROM FRANQUIAS;
SELECT * FROM PERFIS_ACESSO;
SELECT * FROM SERVICOS;
SELECT * FROM FORNECEDORES;
SELECT * FROM CUSTOS_OPERACIONAIS;
SELECT * FROM PRECOS_FRANQUIAS;
SELECT * FROM PRODUTOS;
SELECT * FROM FUNCIONARIOS;
SELECT * FROM ESTOQUE_LOTES;
SELECT * FROM CLIENTES;
SELECT * FROM LOGS_AUDITORIA;
SELECT * FROM PETS;
SELECT * FROM ASSINATURAS_MENSALIDADES;
SELECT * FROM MOVIMENTACOES_ESTOQUE;
SELECT * FROM VENDAS_PRODUTOS;
SELECT * FROM AGENDAMENTOS;
SELECT * FROM ITENS_VENDA;


