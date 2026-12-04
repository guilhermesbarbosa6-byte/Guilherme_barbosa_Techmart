/* =====================================================================
   HOMOLOGAÇÃO TÉCNICA: TECHMART CORPORATE SYSTEMS (db_techmart)
   CANDIDATO(A): [Guilherme de Souza Barbosa]
   TURMA: [2 EM] | DATA: [09/12/2026]
   ARQUIVO: [Ex: 01_sprint1_ddl.sql]
   ===================================================================== */
   
-- Exclusão tabela antiga --
DROP DATABASE IF EXISTS db_techmart;

-- Criação da tabela --    
CREATE DATABASE db_techmart;
USE db_techmart;

CREATE TABLE IF NOT EXISTS tb_regioes (
id_regiao INT PRIMARY KEY AUTO_INCREMENT,
nome_regiao VARCHAR(100) NOT NULL
);

CREATE TABLE IF NOT EXISTS tb_filiais (
id_filial INT PRIMARY KEY,
nome_filial VARCHAR(100) NOT NULL,
cidade VARCHAR(50),
id_regiao INT,
FOREIGN KEY (id_regiao) REFERENCES  tb_regioes (id_regiao) );

CREATE TABLE IF NOT EXISTS tb_departamentos (
id_departamento INT PRIMARY KEY,
nome_departamento VARCHAR(100) NOT NULL
);

CREATE TABLE IF NOT EXISTS tb_colaboradores (
id_colaborador INT PRIMARY KEY,
nome_colaborador VARCHAR(100) NOT NULL,
email_colaborador VARCHAR(50),
cargo VARCHAR(50),
salario DECIMAL (10, 2),
id_filial INT,
id_supervisor INT,
id_departamento INT,
FOREIGN KEY (id_filial) REFERENCES tb_filiais (id_filial),
FOREIGN KEY (id_supervisor) REFERENCES tb_colaboradores (id_colaborador),
FOREIGN KEY (id_departamento) REFERENCES tb_departamentos (id_departamento)
);

-- select * from tb_clientes;

CREATE TABLE IF NOT EXISTS tb_clientes (
id_cliente INT PRIMARY KEY,
nome_cliente VARCHAR(100) NOT NULL,
documento VARCHAR (18) UNIQUE,
tipo_cliente VARCHAR(20) CHECK (tipo_cliente IN ('PF', 'PJ')),
cidade VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS tb_categoria (
id_categoria INT PRIMARY KEY,
nome_categoria VARCHAR(50) NOT NULL
);

SELECT * FROM categoria;

CREATE TABLE IF NOT EXISTS tb_produtos (
id_produto INT PRIMARY KEY,
nome_produto VARCHAR(100) NOT NULL,
preco_unitario DECIMAL(10, 2),
qtd_estoque INT DEFAULT 0,
id_categoria INT,
FOREIGN KEY (id_categoria) REFERENCES tb_categoria(id_categoria)
);

CREATE TABLE pedidos (
    id_pedido INT PRIMARY KEY,
    data_pedido DATE,
    id_cliente INT NULL,
    id_filial INT,
    id_colaborador INT,
    valor_total DECIMAL(10, 2),
    FOREIGN KEY (id_cliente) REFERENCES tb_clientes(id_cliente),
    FOREIGN KEY (id_filial) REFERENCES tb_filiais(id_filial),
    FOREIGN KEY (id_colaborador) REFERENCES tb_colaboradores(id_colaborador)
);

CREATE TABLE itens_pedidos (
    id_pedido INT,
    id_produto INT,
    qtd_venda INT NOT NULL,
	preco_unitario DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (id_pedido) REFERENCES pedidos(id_pedido),
    FOREIGN KEY (id_produto) REFERENCES tb_produtos(id_produto)
    );
    
 CREATE TABLE log_aditoria_operações (
 id_log INT PRIMARY KEY AUTO_INCREMENT,
 data_categoria DATETIME DEFAULT CURRENT_TIMESTAMP,
 tipo_operação VARCHAR(20),
 descricao VARCHAR(100),
 usuario VARCHAR(50) DEFAULT 'SISTEMA AUTO'
 );
 
    
    



