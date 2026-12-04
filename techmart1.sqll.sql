CREATE DATABASE IF NOT EXISTS db_techmart1;
USE db_techmart1;

-- 1. Tabela Regiões
CREATE TABLE regioes (
    id_regiao INT PRIMARY KEY AUTO_INCREMENT,
    nome_regiao VARCHAR(50) NOT NULL UNIQUE
);

-- 2. Tabela Filiais
CREATE TABLE filiais (
    id_filial INT PRIMARY KEY,
    nome_filial VARCHAR(100) NOT NULL,
    cidade VARCHAR(50),
    id_regiao INT,
    FOREIGN KEY (id_regiao) REFERENCES regioes(id_regiao)
);

-- 3. Tabela Colaboradores
CREATE TABLE colaboradores (
    id_colaborador INT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    cargo VARCHAR(50),
    salario DECIMAL(10, 2),
    id_filial INT,
    id_supervisor INT,
    FOREIGN KEY (id_filial) REFERENCES filiais(id_filial),
    FOREIGN KEY (id_supervisor) REFERENCES colaboradores(id_colaborador)
);

-- 4. Tabela Clientes
CREATE TABLE clientes (
    id_cliente INT PRIMARY KEY,
    nome_cliente VARCHAR(100) NOT NULL,
    tipo_cliente VARCHAR(20),
    cidade VARCHAR(50)
);

-- 5. Tabela Categorias
CREATE TABLE categorias (
    id_categoria INT PRIMARY KEY,
    nome_categoria VARCHAR(50) NOT NULL
);

-- 6. Tabela Produtos
CREATE TABLE produtos (
    id_produto INT PRIMARY KEY,
    nome_produto VARCHAR(100) NOT NULL,
    preco_unitario DECIMAL(10, 2),
    id_categoria INT,
    FOREIGN KEY (id_categoria) REFERENCES categorias(id_categoria)
);

-- 7. Tabela Vendas
CREATE TABLE vendas (
    id_venda INT PRIMARY KEY,
    data_venda DATE,
    id_cliente INT NULL,
    id_filial INT,
    id_colaborador INT,
    valor_total DECIMAL(10, 2),
    FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente),
    FOREIGN KEY (id_filial) REFERENCES filiais(id_filial),
    FOREIGN KEY (id_colaborador) REFERENCES colaboradores(id_colaborador)
);

USE db_techmart;

-- 1. Regiões
INSERT INTO regioes (id_regiao, nome_regiao) VALUES 
(1, 'Sudeste'),
(2, 'Sul'),
(3, 'Nordeste');

-- 2. Filiais
INSERT INTO filiais (id_filial, nome_filial, cidade, id_regiao) VALUES 
(10, 'TechMart SP Centro', 'São Paulo', 1),
(20, 'TechMart RJ Beira Mar', 'Rio de Janeiro', 1),
(30, 'TechMart Curitiba Batel', 'Curitiba', 2),
(40, 'TechMart Recife Antigo', 'Recife', 3);

-- 3. Colaboradores (inseridos respeitando a hierarquia de supervisores)
INSERT INTO colaboradores (id_colaborador, nome, cargo, salario, id_filial, id_supervisor) VALUES 
(1, 'Ricardo Alves', 'Gerente Regional', 9500.00, 10, NULL),
(2, 'Vanessa Lima', 'Supervisora de Loja', 6000.00, 10, 1),
(3, 'Bruno Castro', 'Vendedor Senior', 3800.00, 10, 2),
(4, 'Camila Souza', 'Vendedora', 3100.00, 20, 1),
(5, 'Diego Martins', 'Vendedor', 2900.00, 30, NULL),
(6, 'Helena Ramos', 'Trainee', 1800.00, 40, 4);

-- 4. Clientes
INSERT INTO clientes (id_cliente, nome_cliente, tipo_cliente, cidade) VALUES 
(501, 'Empresa Alfa LTDA', 'PJ', 'São Paulo'),
(502, 'Joana Prado', 'PF', 'São Paulo'),
(503, 'Marcos Vinicius', 'PF', 'Rio de Janeiro'),
(504, 'Tech Solution SA', 'PJ', 'Curitiba'),
(505, 'Luciana Mendes', 'PF', 'Belo Horizonte');

-- 5. Categorias
INSERT INTO categorias (id_categoria, nome_categoria) VALUES 
(1, 'Informática'),
(2, 'Eletrodomésticos'),
(3, 'Alimentos'),
(4, 'Decoração');

-- 6. Produtos
INSERT INTO produtos (id_produto, nome_produto, preco_unitario, id_categoria) VALUES 
(1001, 'Notebook Gamer', 4500.00, 1),
(1002, 'Mouse Sem Fio', 120.00, 1),
(1003, 'Geladeira Frost Free', 3200.00, 2),
(1004, 'Cafeteira Elétrica', 250.00, 2),
(1005, 'Arroz 5kg', 28.00, 3);

-- 7. Vendas
INSERT INTO vendas (id_venda, data_venda, id_cliente, id_filial, id_colaborador, valor_total) VALUES 
(9001, '2024-08-01', 501, 10, 3, 4620.00),
(9002, '2024-08-03', 502, 10, 3, 120.00),
(9003, '2024-08-05', 503, 20, 4, 3200.00),
(9004, '2024-08-10', 504, 30, 5, 250.00),
(9005, '2024-08-12', 501, 10, 2, 4500.00),
(9006, '2024-08-15', NULL, 10, 3, 56.00);

-- 1. [Agrupamento & Média]: Salário médio e quantidade de colaboradores por filial
SELECT 
    f.nome_filial,
    COUNT(c.id_colaborador) AS qtd_colaboradores,
    ROUND(AVG(c.salario), 2) AS salario_medio
FROM filiais f
LEFT JOIN colaboradores c ON f.id_filial = c.id_filial
GROUP BY f.id_filial, f.nome_filial
ORDER BY salario_medio DESC;

-- 2. [Filtro Agregado - HAVING]: Filiais com faturamento superior a R$ 4.000,00
SELECT 
    f.nome_filial,
    SUM(v.valor_total) AS faturamento_total
FROM filiais f
INNER JOIN vendas v ON f.id_filial = v.id_filial
GROUP BY f.id_filial, f.nome_filial
HAVING SUM(v.valor_total) > 4000.00;

-- 3. [INNER JOIN]: Detalhes da venda com filial e colaborador
SELECT 
    v.id_venda,
    v.data_venda,
    v.valor_total,
    f.nome_filial,
    c.nome AS nome_colaborador
FROM vendas v
INNER JOIN filiais f ON v.id_filial = f.id_filial
INNER JOIN colaboradores c ON v.id_colaborador = c.id_colaborador;

-- 4. [LEFT JOIN]: Todos os clientes e soma de suas compras (incluindo quem não comprou)
SELECT 
    cl.id_cliente,
    cl.nome_cliente,
    COALESCE(SUM(v.valor_total), 0.00) AS total_compras
FROM clientes cl
LEFT JOIN vendas v ON cl.id_cliente = v.id_cliente
GROUP BY cl.id_cliente, cl.nome_cliente;

-- 5. [RIGHT JOIN]: Todas as categorias e seus respectivos produtos
SELECT 
    cat.nome_categoria,
    p.nome_produto,
    p.preco_unitario
FROM produtos p
RIGHT JOIN categorias cat ON p.id_categoria = cat.id_categoria;

-- 6. [SELF JOIN]: Colaboradores e seus supervisores diretos
SELECT 
    c.nome AS colaborador,
    c.cargo,
    c.salario,
    s.nome AS supervisor
FROM colaboradores c
LEFT JOIN colaboradores s ON c.id_supervisor = s.id_colaborador;

-- 7. [Subconsulta Escalar]: Colaboradores com salário acima da média da empresa
SELECT 
    nome,
    cargo,
    salario
FROM colaboradores
WHERE salario > (SELECT AVG(salario) FROM colaboradores);

-- 8. [Subconsulta com NOT EXISTS]: Clientes que nunca realizaram compras
SELECT 
    cl.id_cliente,
    cl.nome_cliente,
    cl.cidade
FROM clientes cl
WHERE NOT EXISTS (
    SELECT 1 
    FROM vendas v 
    WHERE v.id_cliente = cl.id_cliente
);

-- 9. [União de Dados - UNION ALL]: Relatório unificado de contatos (Clientes e Filiais)
SELECT 
    nome_cliente AS nome,
    cidade,
    'Cliente' AS tipo_registro
FROM clientes
UNION ALL
SELECT 
    nome_filial AS nome,
    cidade,
    'Filial' AS tipo_registro
FROM filiais;

-- 10. [Desafio Avançado - CTE + JOIN]: Colaboradores com faturamento > R$ 4.000,00
WITH FaturamentoColaborador AS (
    SELECT 
        id_colaborador,
        SUM(valor_total) AS total_faturado
    FROM vendas
    GROUP BY id_colaborador
)
SELECT 
    c.nome AS nome_colaborador,
    c.cargo,
    f.nome_filial,
    fc.total_faturado
FROM FaturamentoColaborador fc
INNER JOIN colaboradores c ON fc.id_colaborador = c.id_colaborador
INNER JOIN filiais f ON c.id_filial = f.id_filial
WHERE fc.total_faturado > 4000.00;

