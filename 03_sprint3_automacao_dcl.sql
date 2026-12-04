/* =====================================================================
   HOMOLOGAÇÃO TÉCNICA: TECHMART CORPORATE SYSTEMS (db_techmart)
   CANDIDATO(A): [Guilherme de Souza Barbosa]
   TURMA: [2 EM] | DATA: [09/12/2026]
   ARQUIVO: [Ex: 03_sprint3_automacao_dcl]
   ===================================================================== */


USE db_techmart
-- 3.1 -- 
--  1 Campanha Promocional Automatizada --


DELIMITER //

-- Cria o procedimento armazenado (rotina) com o nome exigido
CREATE PROCEDURE sp_aplicar_desconto_categoria (
    IN p_id_tb_categoria INT,        -- Parâmetro de entrada: recebe o ID da categoria que terá desconto
    IN p_percentual DECIMAL(5,2)     -- Parâmetro de entrada: recebe a porcentagem do desconto (ex: 15.50)
)
BEGIN
    -- Cria uma variável interna para guardar o número de produtos que tiveram o preço alterado
    DECLARE v_qtd_afetada INT;

    -- TRAVA DE SEGURANÇA: verifica se o desconto é menor ou igual a 0, ou maior que 50%
    IF p_percentual <= 0 OR p_percentual > 50 THEN
        
        -- Interrompe a execução e dispara um erro personalizado no banco de dados
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erro: o desconto deve ser maior que 0% e no maximo 50%.';
        
    ELSE
        -- Se o desconto for válido, atualiza a tabela de produtos
        UPDATE tb_produtos 
        -- Calcula o novo preço subtraindo o valor do desconto sobre o preço atual
        SET preco = preco - (preco * (p_percentual / 100))
        -- Filtra para alterar apenas os produtos que pertencem à categoria informada
        WHERE tb_categoria_id = p_id_tb_categoria;

        -- A função ROW_COUNT() pega quantas linhas o UPDATE acima alterou e guarda na variável
        SET v_qtd_afetada = ROW_COUNT();

        -- Registra a operação no livro de auditoria (ajuste o nome exato da tabela e das colunas)
        INSERT INTO log_aditoria_operações (descricao, qtd_afetada)
        VALUES ('Desconto aplicado por categoria', v_qtd_afetada);
        
   
    END IF;

END //

DELIMITER ;

-- 2 Campanha Promocional Automatizada --
DELIMITER //

CREATE FUNCTION fn_classificar_fidelidade_cliente (
    p_total_gasto DECIMAL(10,2) -- Recebe o valor total que o cliente gastou
) 
RETURNS VARCHAR(30) -- Define que a resposta da função será um texto de até 30 letras
DETERMINISTIC        -- Indica ao MySQL que o mesmo valor de entrada sempre gera o mesmo resultado
BEGIN
    -- Cria uma variável para guardar o texto do selo
    DECLARE v_classificacao VARCHAR(30);

    -- Verifica as faixas de valor da maior para a menor
    IF p_total_gasto > 10000.00 THEN
        SET v_classificacao = 'DIAMANTE';
        
    ELSEIF p_total_gasto >= 2000.00 THEN
        SET v_classificacao = 'OURO';
        
    ELSEIF p_total_gasto >= 1.00 THEN
        SET v_classificacao = 'PRATA';
        
    ELSE
        -- Cai aqui se o valor for 0, negativo ou nulo (NULL)
        SET v_classificacao = 'PROSPECT (SEM COMPRAS)';
    END IF;

    -- Devolve o selo final para quem chamou a função
    RETURN v_classificacao;
END //

DELIMITER ;

-- 3.2 Blindagem Reativa de Estoque e Faturamento -- 

-- 1 Barreira Contra Furo de Estoque (Antes de registrar o item vendido --
DELIMITER //

CREATE TRIGGER trg_itens_pedidos_item
BEFORE INSERT ON itens_pedidos
FOR EACH ROW
BEGIN
    DECLARE v_estoque_atual INT;
    DECLARE v_preco_oficial DECIMAL(10,2);

    SELECT qtd_estoque, preco_unitario 
    INTO v_estoque_atual, v_preco_oficial
    FROM tb_produtos
    WHERE id_produto = NEW.id_produto;

    IF NEW.qtd_venda > v_estoque_atual THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erro: Quantidade solicitada maior que o estoque disponivel.';
    END IF;

    IF NEW.preco_unitario IS NULL OR NEW.preco_unitario <= 0 THEN
        SET NEW.preco_unitario = v_preco_oficial;
    END IF;
END //

DELIMITER ;


-- 2  Baixa de Prateleira, Atualização da Conta e Auditoria -- 
DELIMITER //

CREATE TRIGGER trg_apos_inserir_item
AFTER INSERT ON itens_pedidos
FOR EACH ROW
BEGIN
    UPDATE tb_produtos
    SET qtd_estoque = qtd_estoque - NEW.qtd_venda
    WHERE id_produto = NEW.id_produto;

    UPDATE pedidos
    SET valor_total = COALESCE(valor_total, 0) + (NEW.qtd_venda * NEW.preco_unitario)
    WHERE id_pedido = NEW.id_pedido;

    INSERT INTO log_aditoria_operações (tipo_operação, descricao)
    VALUES ('VENDA / BAIXA', CONCAT('Baixa de ', NEW.qtd_venda, ' un. - Pedido ID: ', NEW.id_pedido));
END //

DELIMITER ;



-- 3. Devolução de Mercadoria e Estorno --

DELIMITER //

CREATE TRIGGER trg_apos_deletar_item
AFTER DELETE ON itens_pedidos
FOR EACH ROW
BEGIN
    UPDATE tb_produtos
    SET qtd_estoque = qtd_estoque + OLD.qtd_venda
    WHERE id_produto = OLD.id_produto;

    UPDATE pedidos
    SET valor_total = valor_total - (OLD.qtd_venda * OLD.preco_unitario)
    WHERE id_pedido = OLD.id_pedido;

    INSERT INTO log_aditoria_operações (tipo_operação, descricao)
    VALUES ('ESTORNO', CONCAT('Devolucao de ', OLD.qtd_venda, ' un. - Pedido ID: ', OLD.id_pedido));
END //

DELIMITER ;


-- 3.3 Perfis de Acesso e Segurança da Informação  --

-- 1. Administrador do Banco --
CREATE USER 'admin_dba'@'localhost' IDENTIFIED BY 'Dba@Tech2026';

GRANT ALL PRIVILEGES ON db_techmart.* TO 'admin_dba'@'localhost' WITH GRANT OPTION;

-- 2 Gerente Comercial --

CREATE USER 'gerente_comercial'@'localhost' IDENTIFIED BY 'Gerente@2026';

-- Permite consultar todas as tabelas do banco
GRANT SELECT ON db_techmart.* TO 'gerente_comercial'@'localhost';

-- Permite alterar dados na tabela de produtos
GRANT UPDATE ON db_techmart.tb_produtos TO 'gerente_comercial'@'localhost';

-- Permite executar a procedure de desconto e a function de fidelidade
GRANT EXECUTE ON PROCEDURE db_techmart.sp_aplicar_desconto_categoria TO 'gerente_comercial'@'localhost';
GRANT EXECUTE ON FUNCTION db_techmart.fn_classificar_fidelidade_cliente TO 'gerente_comercial'@'localhost';

-- 3. Operador de Caixa --
CREATE USER 'operador_pdv'@'localhost' IDENTIFIED BY 'Pdv@2026';

-- Só pode visualizar produtos e clientes
GRANT SELECT ON db_techmart.tb_produtos TO 'operador_pdv'@'localhost';
GRANT SELECT ON db_techmart.tb_clientes TO 'operador_pdv'@'localhost';

-- Pode visualizar e cadastrar pedidos e itens de pedido
GRANT SELECT, INSERT ON db_techmart.pedidos TO 'operador_pdv'@'localhost';
GRANT SELECT, INSERT ON db_techmart.itens_pedidos TO 'operador_pdv'@'localhost';

-- 4. Ajuste de Auditoria  --

REVOKE UPDATE ON db_techmart.tb_produtos FROM 'gerente_comercial'@'localhost';

-- Atualiza os privilégios na memória do servidor MySQL
FLUSH PRIVILEGES;

-- TESTES 3.4 --

DROP DATABASE db_techmart;

USE db_techmart;

-- 1. Comprova que as tabelas e os dados voltaram
SELECT * FROM tb_produtos;

-- 2. Comprova que a Function voltou funcionando
SELECT fn_classificar_fidelidade_cliente(5000.00) AS teste_fidelidade;

-- 3. Comprova que a Procedure e as Triggers estão cadastradas no banco
SHOW PROCEDURE STATUS WHERE Db = 'db_techmart';
SHOW TRIGGERS FROM db_techmart;







