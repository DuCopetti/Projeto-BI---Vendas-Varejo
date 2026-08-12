PRAGMA foreign_keys = ON; -- necessário rodar antes de aplicar as foreign_keys


-- criando as tabelas com as devidas restrições
CREATE TABLE lojas(
	loja_id INTEGER PRIMARY KEY,
	nome_loja TEXT NOT NULL,
	cidade TEXT NOT NULL,
	estado TEXT NOT NULL,
	regiao TEXT NOT NULL,
	data_abertura DATE NOT NULL
);

CREATE TABLE produtos(
	produto_id INTEGER PRIMARY KEY,
	nome_produto TEXT NOT NULL,
	categoria TEXT NOT NULL,
	custo_unitario REAL,
	preco_unitario REAL
);

CREATE TABLE clientes(
	cliente_id INTEGER PRIMARY KEY,
	nome_cliente TEXT NOT NULL,
	cidade TEXT NOT NULL,
	estado TEXT NOT NULL,
	regiao TEXT NOT NULL,
	segmento TEXT NOT NULL,
	data_cadastro DATE NOT NULL
);

CREATE TABLE vendas(
	pedido_id INTEGER PRIMARY KEY,
	data_pedido DATE NOT NULL,
	cliente_id INTEGER,
	produto_id INTEGER,
	loja_id INTEGER,
	quantidade INTEGER,
	preco_unitario_venda REAL,
	percentual_desconto REAL,
	forma_pagamento TEXT NOT NULL,
	status_pedido TEXT NOT NULL,
	FOREIGN KEY (cliente_id) REFERENCES clientes(cliente_id),
	FOREIGN KEY (loja_id) REFERENCES lojas(loja_id),
	FOREIGN KEY (produto_id) REFERENCES produtos(produto_id)
);

-- teste que verifica se há erro nos dados. O resultado do COUNT deve ser zero
SELECT COUNT(*) FROM vendas WHERE loja_id NOT IN (SELECT loja_id FROM lojas);
SELECT COUNT(*) FROM vendas WHERE produto_id NOT IN (SELECT produto_id FROM produtos);
SELECT COUNT(*) FROM vendas WHERE cliente_id NOT IN (SELECT cliente_id FROM clientes);



SELECT * FROM vendas;
SELECT * FROM clientes;
SELECT * FROM lojas;



-- categorias que mais vendem 
SELECT 
	categoria,
	ROUND(SUM(quantidade * v.preco_unitario_venda * (1 - percentual_desconto)), 2) Faturamento
FROM vendas v
INNER JOIN produtos p
ON v.produto_id = p.produto_id
WHERE v.status_pedido = 'Concluído' -- filtrando somente os pedidos concluidos
GROUP BY categoria
ORDER BY Faturamento DESC;


-- lojas que mais vendem
SELECT 
	l.nome_loja,
	ROUND(SUM(quantidade * v.preco_unitario_venda * (1 - percentual_desconto)), 2) Faturamento
FROM vendas v
INNER JOIN lojas l
ON v.loja_id = l.loja_id
WHERE v.status_pedido = 'Concluído'
GROUP BY nome_loja
ORDER BY Faturamento DESC;


-- clientes que mais compram
SELECT 	
	c.cliente_id,
	c.nome_cliente,
	SUM(v.quantidade) QtdeVendida
FROM vendas v
INNER JOIN clientes c
ON v.cliente_id = c.cliente_id 
WHERE v.status_pedido = 'Concluído'
GROUP BY c.cliente_id, nome_cliente
ORDER BY QtdeVendida DESC;



-- media de desconto dado por cada loja
SELECT
	l.nome_loja,
	ROUND(AVG(percentual_desconto) * 100, 2) MediaDescontoPct, -- calcula a média percentual do desconto dado
	ROUND(SUM(quantidade * preco_unitario_venda * percentual_desconto), 2) ValorTotalDescontado -- calcula o desconto total dado
FROM vendas v
INNER JOIN lojas l
ON v.loja_id  = l.loja_id  
WHERE v.status_pedido = 'Concluído'
GROUP BY l.nome_loja 
ORDER BY MediaDescontoPct DESC;


-- Media de desconto por categoria
SELECT 
	p.categoria,
	ROUND(AVG(v.percentual_desconto) * 100, 2) MediaDescontoPct,
	ROUND(SUM(v.quantidade * v.preco_unitario_venda * v.percentual_desconto), 2) ValorTotalDescontado
FROM vendas v
INNER JOIN produtos p
ON v.produto_id = p.produto_id 
WHERE v.status_pedido = 'Concluído'
GROUP BY p.categoria 
ORDER BY MediaDescontoPct DESC;



-- total de pedidos por categoria, total de pedidos devolvido/cancelado por categoria e a taxa de devolução por categoria
SELECT 	
	categoria,
	COUNT(*) TotalPedidos,
	SUM(CASE WHEN v.status_pedido IN ('Cancelado', 'Devolvido') THEN 1 ELSE 0 END) TotalDevolvidos, -- calcula o total de itens devolvidos por categoria
	ROUND(100.0 * SUM(CASE WHEN v.status_pedido IN ('Cancelado', 'Devolvido') THEN 1 ELSE 0 END) / COUNT(*), 2) TaxaDevolucaoPct -- calcula o percentual de devolucao
FROM vendas v
INNER JOIN produtos p
ON v.produto_id = p.produto_id 
GROUP BY categoria
ORDER BY TaxaDevolucaoPct DESC;


SELECT 	
	ROUND(SUM(quantidade * preco_unitario_venda * (1 - percentual_desconto )), 2) FaturamentoTotal,
	SUM(quantidade * preco_unitario_venda * (1 - percentual_desconto )) / COUNT(*) TicketMedio
FROM vendas
WHERE status_pedido = 'Concluído';

SELECT 
	SUM(quantidade) QtdeVendida
FROM vendas
WHERE status_pedido = 'Concluído';


-- top 10 clientes por faturamento
SELECT 
	nome_cliente,
	ROUND(SUM(quantidade * preco_unitario_venda * (1 - percentual_desconto )), 2) FaturamentoTotal
FROM vendas v
INNER JOIN clientes c
ON v.cliente_id  = c.cliente_id 
WHERE v.status_pedido = 'Concluído'
GROUP BY c.nome_cliente
ORDER BY FaturamentoTotal DESC
LIMIT 10;


-- faturamento perdido (pedidos cancelados/devolvidos)
SELECT
	ROUND(SUM(quantidade * preco_unitario_venda * (1 - percentual_desconto )), 2) FaturamentoTotalPerdido
FROM vendas v
WHERE status_pedido IN ('Devolvido', 'Cancelado');


-- formas de pagamento mais usadas
SELECT 
	v.forma_pagamento,
	COUNT(*) Qtde
FROM vendas v
--WHERE v.status_pedido = 'Concluído'
GROUP BY v.forma_pagamento ;


-- taxa de crescimento por região 24 x 25 e taxa de cresc
WITH faturamento_regiao AS(
	SELECT
	    l.regiao,
		SUM(CASE 
				WHEN STRFTIME('%Y', data_pedido) = '2024' THEN v.preco_unitario_venda * v.quantidade * (1 - v.percentual_desconto) 
				ELSE 0
			END) AS Faturamento24,
		SUM(CASE
				WHEN STRFTIME('%Y', data_pedido) = '2025' THEN v.preco_unitario_venda * v.quantidade * (1 - v.percentual_desconto) 
				ELSE 0
			END) AS Faturamento25
	FROM vendas v
	INNER JOIN lojas l
	ON v.loja_id = l.loja_id
	WHERE v.status_pedido = 'Concluído'
	GROUP BY l.regiao
)
SELECT
	regiao,
	Faturamento24,
	Faturamento25,
	ROUND((Faturamento25 - Faturamento24) / Faturamento24 * 100, 2) AS TaxaPctCresc
FROM faturamento_regiao
ORDER BY TaxaPCtCresc DESC;



WITH faturamento_mesAmes AS
(
	SELECT 
		l.regiao,
		strftime('%m', v.data_pedido) AS MesNum,
		CASE strftime('%m', v.data_pedido)
    		WHEN '01' THEN 'Jan' WHEN '02' THEN 'Fev' WHEN '03' THEN 'Mar'
    		WHEN '04' THEN 'Abr' WHEN '05' THEN 'Mai' WHEN '06' THEN 'Jun'
    		WHEN '07' THEN 'Jul' WHEN '08' THEN 'Ago' WHEN '09' THEN 'Set'
    		WHEN '10' THEN 'Out' WHEN '11' THEN 'Nov' WHEN '12' THEN 'Dez'
		END AS Mes,
		SUM(CASE 
				WHEN STRFTIME('%Y', data_pedido) = '2024' THEN v.preco_unitario_venda * v.quantidade * (1 - v.percentual_desconto) 
				ELSE 0
			END) Faturamento24,
		SUM(CASE
				WHEN STRFTIME('%Y', data_pedido) = '2025' THEN v.preco_unitario_venda * v.quantidade * (1 - v.percentual_desconto) 
				ELSE 0
			END) Faturamento25
	FROM vendas v
	INNER JOIN lojas l
	ON v.loja_id = l.loja_id 
	WHERE v.status_pedido = 'Concluído'
	GROUP BY l.regiao, STRFTIME('%m', v.data_pedido)
	ORDER BY MesNum
)
SELECT
	regiao,
	Mes,
	Faturamento24,
	Faturamento25,
	ROUND((Faturamento25 - Faturamento24) / Faturamento24 * 100, 2) AS TaxaPctCresc
FROM faturamento_mesAmes;