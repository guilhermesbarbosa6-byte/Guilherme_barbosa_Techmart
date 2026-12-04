/* =====================================================================
   HOMOLOGAÇÃO TÉCNICA: TECHMART CORPORATE SYSTEMS (db_techmart)
   CANDIDATO(A): [Guilherme de Souza Barbosa]
   TURMA: [2 EM] | DATA: [09/12/2026]
   ARQUIVO: [Ex: 02_sprint2_dml.dql]
   ===================================================================== */

INSERT INTO tb_regioes (id_regiao, nome_regiao) VALUES 
(1, 'Sudeste'),
(2, 'Sul'),
(3, 'Nordeste');

INSERT INTO tb_filiais (id_filial, nome_filial, cidade, id_regiao) VALUES 
(10, 'TechMart SP Paulista', 'São Paulo', 1),
(20, 'TechMart RJ Copacabana', 'Rio de Janeiro', 1),
(30, 'TechMart PR Curitiba', 'Curitiba', 2),
(40, 'TechMart PE Recife', 'Recife', 3);

INSERT INTO tb_departamentos ( id_departamento, nome_departamento) VALUES
(1, 'TI & Inovação'),
(2, 'Comercial & Vendas'),
(3, 'Recursos Humanos'),
(4, 'Logística & Suprimentos');

INSERT INTO tb_colaboradores (id_colaborador, nome_colaborador, email_colaborador, cargo, salario, id_filial, id_supervisor) VALUES 
(1, 'Fernando silva','fernando@techmart.com', 'diretor geral', 12.000, 10, NULL),
(2, ' Roberto Costa ','roberto@techmart.com', 'Líder de TI', 8.500, 10, 1),
(3, 'Mariana Souza', 'mariana@techmart.com', 'Analista de Sistemas', 5.800, 10, 2),
(4, 'Lucas Oliveira', 'lucas@techmart.com' ,' Executivo de Vendas', 4.200, 10, 1),
(5, 'Camilla Rocha', 'camilla@techmart.com', 'Gerente Regional', 9.000, 20, 1),
(6, 'Gabriel Santos', 'gabriel@techmart.com', 'Vendedor Pleno', 3.400, 20, 5),
(7, 'Patricia Melo', 'patricia@techmart.com','  Analista de RH', 4.600, 30, 5),
(8, 'Diego Ferreira', 'diego@techmart.com',' Trainee Corporativo', 2.100, 40, 3);

INSERT INTO tb_clientes (id_cliente, nome_cliente, documento, tipo_cliente, cidade) VALUES 
(101, 'Alpha Tech Solutions SA', '11.222.333/0001-01', 'PJ', 'São Paulo'),
(102, 'Ana Beatriz Nogueira', '123.456.789-00','PF', 'São Paulo'),
(103, 'Carlos Eduardo Lopes', '234.567.890-11', 'PF', 'Rio de Janeiro'),
(104, ' SulVarejo Comércio LTDA', '44.555.666/0001-99', 'PJ', 'Curitiba'),
(105, 'Fernanda Vasconcelos', '345.678.901-22', 'PF', 'Belo Horizonte'),
(106, 'Nordeste Digital ME', '77.888.999/0001-55', 'PF', 'Recife');

INSERT INTO tb_categoria (id_categoria, nome_categoria) VALUES 
(1, 'Hardware & Notebooks'),
(2, 'Periféricos & Acessórios'),
(3, 'Redes & Servidores'),
(4, 'Mobiliário Corporativo');

INSERT INTO tb_produtos (id_produto, nome_produto, preco_unitario, qtd_estoque, id_categoria) VALUES 
(1001, 'Notebook Pro Workstation', 6.000, 20, 1),
(1002, 'SSD NVMe 1TB Ultra', 500.00, 40, 1),
(1003, 'Mouse Vertical Ergonômico', 200.00, 60, 2),
(1004, 'Teclado Mecânico RGB', 400.00, 35, 2),
(1005, 'Switch Gigabit 24 Portas ', 1.500, 12, 3),
(1006, ' Roteador Wi-Fi 6 Mes', 800.00, 25, 3);

INSERT INTO pedidos (id_pedido, data_pedido, id_cliente, id_filial, id_colaborador, valor_total) VALUES
(5001, '2026-10-01', 101, 10, 4, '13.000'),
(5002, '2026-10-03', 102, 10, 4, '600.00'),
(5003, '2026-10-05', 103, 20, 6, '3.000'),
(5004, '2026-10-10', 104, 30, 7, '1.600'),
(5005, '2026-10-12', 101, 10, 4, '1.500'),
(5006, '2026-10-15', NULL, 20, 6, '400.00');

INSERT INTO itens_pedidos (id_pedido, id_produto, qtd_venda, preco_unitario) VALUES
(5001, 1001, 2, '6.000'), 
(5001, 1002, 2, '500.00'), 
(5002, 1003, 1, '200.00'), 
(5002, 1004, 1, '400.00'), 
(5003, 1005, 2, '1.500'), 
(5004, 1006, 2, '800.00'), 
(5005, 1002, 3, '500.00'), 
(5006, 1003, 2, '200.00');

-- Parte 2.2: As 10 Demandas de Relatórios da Diretoria --

-- 1 Desempenho das Lojas: --

SELECT 
    f.nome_filial,
    COUNT(p.id_pedido) AS total_pedidos,
    SUM(p.valor_total) AS soma_faturada,
    AVG(p.valor_total) AS valor_medio_pedido
FROM tb_filiais f
LEFT JOIN pedidos p ON f.id_filial = p.id_filial
GROUP BY f.id_filial, f.nome_filial
ORDER BY soma_faturada DESC;

-- 2 Capital Parado em Estoque: --
SELECT 
    cat.nome_categoria,
    COUNT(pr.id_produto) AS produtos_diferentes,
    SUM(pr.preco_unitario * pr.qtd_estoque) AS valor_total_estoque
FROM tb_categoria cat
INNER JOIN tb_produtos pr ON cat.id_categoria = pr.id_categoria
GROUP BY cat.id_categoria, cat.nome_categoria
HAVING SUM(pr.preco_unitario * pr.qtd_estoque)  > 25000.00;

-- 3 Auditoria de Vendas Identificadas: --
SELECT
   p.id_pedido,
   p.data_pedido,
   c.nome_cliente AS nome_cliente,
   c.tipo_cliente,
   f.nome_filial,
   col.nome_colaborador AS nome_vendedor,
   p.valor_total
FROM pedidos p
INNER JOIN tb_clientes c ON p.id_cliente = c.id_cliente
INNER JOIN tb_filiais f ON p.id_filial = f.id_filial  
INNER JOIN tb_colaboradores col ON p.id_colaborador = col.id_colaborador;

-- 4 Custo de Pessoal por Área: -- 
SELECT 
   d.nome_departamento,
   COUNT(c.id_colaborador) AS qtd_funcionarios,
   COALESCE(SUM(c.salario), 0.00) AS custo_total_folha
FROM tb_departamentos d
LEFT JOIN 
    tb_colaboradores c ON d.id_departamento = c.id_departamento
GROUP BY d.id_departamento, d.nome_departamento
ORDER BY custo_total_folha DESC; 
    
-- 5 Revisão do Catálogo de Categorias: --
SELECT
    cat.nome_categoria,
    pr.nome_produto,
    pr.preco_unitario
FROM tb_produtos pr
RIGHT JOIN tb_categoria cat ON pr.id_categoria = cat.id_categoria;   

-- 6 Mapa de Liderança (Quem é chefe de quem): --
SELECT
  func.nome_colaborador AS nome_colaborador,
  func.cargo AS cargo,
  func. salario,
  sup.nome_colaborador AS nome_surpevisor,
  sup.cargo AS cargo_supervisor
FROM tb_colaboradores func
LEFT JOIN tb_colaboradores sup ON func.id_supervisor = sup.id_colaborador; 

-- 7  Salários Acima do Padrão da Empresa:  --
SELECT 
    c.nome_colaborador AS nome_colaborador,
    c.cargo,
    c.salario,
    f.nome_filial AS nome_filial
FROM tb_colaboradores c
INNER JOIN tb_filiais f ON c.id_filial = f.id_filial
WHERE c.salario > (
    SELECT AVG(salario) 
    FROM tb_colaboradores
);


-- 8 a Relatório 8a (Fidelização) --
SELECT 
    c.id_cliente AS codigo,
    c.nome_cliente AS nome,
    c.cidade
FROM tb_clientes c
WHERE EXISTS (
    SELECT 1 
    FROM pedidos p 
    WHERE p.id_cliente = c.id_cliente
);

-- 8 b Relatório 8b (Reativação): -- 
SELECT 
    c.id_cliente AS codigo,
    c.nome_completo AS nome,
    c.cidade
FROM tb_clientes c
WHERE NOT EXISTS (
    SELECT 1 
    FROM tb_pedidos p 
    WHERE p.id_cliente = c.id_cliente
);

-- 9 Mapeamento Geográfico Unificado: --
SELECT 
    nome_cliente AS nome_cliente,
    cidade,
    'Cliente' AS tipo_registro
FROM tb_clientes

UNION ALL

SELECT 
    nome_filial AS nome_filial,
    cidade,
    'Filial' AS tipo_registro
FROM tb_filiais;

-- 10 Premiação de Vendedores Destaque: --
WITH TotalVendasPorVendedor AS (
    SELECT 
        c.id_colaborador,
        c.nome_colaborador AS vendedor,
        SUM(p.valor_total) AS total_vendido
    FROM tb_colaboradores c
    INNER JOIN pedidos p ON c.id_colaborador = p.id_colaborador
    GROUP BY c.id_colaborador, c.nome_colaborador
)
SELECT 
    vendedor,
    total_vendido
FROM TotalVendasPorVendedor
WHERE total_vendido > (
    SELECT AVG(total_vendido) 
    FROM TotalVendasPorVendedor
);

