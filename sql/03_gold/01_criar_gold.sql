-- Criação da camada GOLD a partir da SILVER. Rode depois de sql/02_silver, com a silver aprovada.
-- Localização do job no BigQuery: southamerica-east1.
-- Pode rodar quantas vezes quiser: cada tabela é recriada do zero. Bronze e silver não são alteradas.
--
-- TABELAS
--   Base (detalhe)
--     fato_pedidos          1 linha por pedido: valores, prazos, pagamento e nota
--     fato_itens            1 linha por item: produto, categoria, vendedor, rota e distância
--   Prontas para gráfico
--     resumo_mensal         evolução de pedidos, receita, ticket, atraso e nota
--     resumo_uf             vendas e entrega por UF do cliente (mapa)
--     resumo_categoria      vendas, atraso e nota por categoria
--     resumo_vendedor       ranking de vendedores
--     resumo_rota           UF do vendedor -> UF do cliente: frete, prazo e atraso
--     resumo_pagamento      meio de pagamento e faixa de parcelas
--     resumo_atraso_nota    nota do cliente por faixa de atraso
--     segmentacao_clientes  1 linha por cliente: análise RFM (recência, frequência, valor) e segmento
--     retencao_clientes     retenção mensal por mês da primeira compra
--
-- REGRAS (valem para todas as tabelas)
--   * fl_venda_valida: pedido com item e status diferente de canceled e unavailable.
--   * fl_periodo_analise: compra de jan/2017 a ago/2018. As pontas têm poucos pedidos e distorcem gráficos.
--   * fl_entrega_medida: status delivered com data de entrega. É a base de prazo e atraso.
--   * valor_total = produtos + frete. É o valor vendido pelos lojistas, não o faturamento da Olist.
--   * Os resumos usam só venda válida no período. Exceções: resumo_mensal traz todos os meses
--     (filtre fl_periodo_analise) e segmentacao_clientes usa todas as vendas válidas.
--   * Percentuais vão de 0 a 1: formate como % na ferramenta de gráfico.
--
-- SEM PARTIÇÃO, DE PROPÓSITO: no Sandbox a partição expira em 60 dias contados da data dela, então
-- particionar por data de compra (2016 a 2018) faria as linhas sumirem. O volume também não justifica.

CREATE SCHEMA IF NOT EXISTS `tech-challenge-01-516921.gold`
OPTIONS(location = 'southamerica-east1');

-- Itens e pagamentos são somados por pedido ANTES do join, para não multiplicar valores.
CREATE OR REPLACE TABLE `tech-challenge-01-516921.gold.fato_pedidos`
OPTIONS(description = '1 linha por pedido. Chave: order_id. Todos os pedidos da silver, com flags para filtrar.')
AS
WITH itens AS (
  SELECT
    order_id,
    COUNT(*) AS qt_itens,
    COUNT(DISTINCT seller_id) AS qt_vendedores,
    SUM(price) AS valor_produtos,
    SUM(freight_value) AS valor_frete
  FROM `tech-challenge-01-516921.silver.order_items`
  GROUP BY order_id
),
pagamentos AS (
  SELECT
    order_id,
    SUM(payment_value) AS valor_pago,
    MAX(payment_installments) AS qt_parcelas,
    SUM(IF(payment_type = 'credit_card', payment_value, 0)) AS valor_cartao_credito,
    SUM(IF(payment_type = 'boleto', payment_value, 0)) AS valor_boleto,
    SUM(IF(payment_type = 'voucher', payment_value, 0)) AS valor_voucher,
    SUM(IF(payment_type = 'debit_card', payment_value, 0)) AS valor_cartao_debito
  FROM `tech-challenge-01-516921.silver.order_payments`
  GROUP BY order_id
),
pagamento_principal AS (
  SELECT order_id, payment_type
  FROM `tech-challenge-01-516921.silver.order_payments`
  WHERE order_id IS NOT NULL
  QUALIFY ROW_NUMBER() OVER (
    PARTITION BY order_id ORDER BY payment_value DESC, payment_sequential) = 1
),
avaliacao AS (
  SELECT
    order_id,
    review_score,
    NULLIF(TRIM(CONCAT(COALESCE(review_comment_title, ''), ' ', COALESCE(review_comment_message, ''))), '') AS comentario
  FROM `tech-challenge-01-516921.silver.order_reviews`
  WHERE fl_ultima_do_pedido
),
-- Categoria do item mais caro do pedido.
categoria_do_pedido AS (
  SELECT i.order_id, pr.product_category_name AS categoria_principal
  FROM `tech-challenge-01-516921.silver.order_items` AS i
  LEFT JOIN `tech-challenge-01-516921.silver.products` AS pr ON pr.product_id = i.product_id
  WHERE i.order_id IS NOT NULL
  QUALIFY ROW_NUMBER() OVER (PARTITION BY i.order_id ORDER BY i.price DESC, i.order_item_id) = 1
),
base AS (
SELECT
  o.order_id,
  c.customer_unique_id,
  o.order_status,
  -- cliente
  c.customer_zip_code_prefix AS cep_cliente,
  c.customer_city AS cidade_cliente,
  c.customer_state AS uf_cliente,
  CASE
    WHEN c.customer_state IN ('AC', 'AM', 'AP', 'PA', 'RO', 'RR', 'TO') THEN 'Norte'
    WHEN c.customer_state IN ('AL', 'BA', 'CE', 'MA', 'PB', 'PE', 'PI', 'RN', 'SE') THEN 'Nordeste'
    WHEN c.customer_state IN ('DF', 'GO', 'MS', 'MT') THEN 'Centro-Oeste'
    WHEN c.customer_state IN ('ES', 'MG', 'RJ', 'SP') THEN 'Sudeste'
    WHEN c.customer_state IN ('PR', 'RS', 'SC') THEN 'Sul'
  END AS regiao_cliente,
  g.latitude AS latitude_cliente,
  g.longitude AS longitude_cliente,
  -- datas
  o.order_purchase_timestamp AS dt_compra,
  o.mes_compra,
  o.order_delivered_customer_date AS dt_entrega,
  o.order_estimated_delivery_date AS dt_prazo,
  -- valores
  COALESCE(i.qt_itens, 0) AS qt_itens,
  COALESCE(i.qt_vendedores, 0) AS qt_vendedores,
  COALESCE(i.valor_produtos, 0) AS valor_produtos,
  COALESCE(i.valor_frete, 0) AS valor_frete,
  COALESCE(i.valor_produtos, 0) + COALESCE(i.valor_frete, 0) AS valor_total,
  COALESCE(p.valor_pago, 0) AS valor_pago,
  pp.payment_type AS meio_pagamento_principal,
  p.qt_parcelas,
  -- prazos: as etapas ficam nulas quando as datas estão fora de ordem
  IF(o.fl_datas_incoerentes, NULL,
    TIMESTAMP_DIFF(o.order_approved_at, o.order_purchase_timestamp, HOUR) / 24) AS dias_aprovacao,
  IF(o.fl_datas_incoerentes, NULL,
    TIMESTAMP_DIFF(o.order_delivered_carrier_date, o.order_approved_at, HOUR) / 24) AS dias_postagem,
  IF(o.fl_datas_incoerentes, NULL,
    TIMESTAMP_DIFF(o.order_delivered_customer_date, o.order_delivered_carrier_date, HOUR) / 24) AS dias_transporte,
  o.dias_compra_entrega,
  o.dias_vs_prazo,
  o.fl_atrasado,
  -- satisfação
  a.review_score AS nota,
  -- filtros
  COALESCE(o.order_status NOT IN ('canceled', 'unavailable'), FALSE)
    AND i.order_id IS NOT NULL AS fl_venda_valida,
  COALESCE(o.mes_compra BETWEEN DATE '2017-01-01' AND DATE '2018-08-01', FALSE) AS fl_periodo_analise,
  COALESCE(o.order_status = 'delivered', FALSE)
    AND o.order_delivered_customer_date IS NOT NULL AS fl_entrega_medida,
  o.fl_datas_incoerentes,
  -- colunas para as perguntas do relatório
  o.order_approved_at AS dt_aprovacao,
  o.order_delivered_carrier_date AS dt_postagem,
  COALESCE(cat.categoria_principal, 'sem_categoria') AS categoria_principal,
  COALESCE(p.valor_cartao_credito, 0) AS valor_cartao_credito,
  COALESCE(p.valor_boleto, 0) AS valor_boleto,
  COALESCE(p.valor_voucher, 0) AS valor_voucher,
  COALESCE(p.valor_cartao_debito, 0) AS valor_cartao_debito,
  a.comentario,
  REGEXP_REPLACE(NORMALIZE(LOWER(a.comentario), NFD), r'\p{M}', '') AS comentario_limpo
FROM `tech-challenge-01-516921.silver.orders` AS o
LEFT JOIN `tech-challenge-01-516921.silver.customers` AS c ON c.customer_id = o.customer_id
LEFT JOIN `tech-challenge-01-516921.silver.geolocation_cep` AS g
  ON g.zip_code_prefix = c.customer_zip_code_prefix
LEFT JOIN itens AS i ON i.order_id = o.order_id
LEFT JOIN pagamentos AS p ON p.order_id = o.order_id
LEFT JOIN pagamento_principal AS pp ON pp.order_id = o.order_id
LEFT JOIN avaliacao AS a ON a.order_id = o.order_id
LEFT JOIN categoria_do_pedido AS cat ON cat.order_id = o.order_id
)
SELECT
  * EXCEPT (comentario_limpo),
  -- calendário
  EXTRACT(YEAR FROM dt_compra) AS ano_compra,
  CONCAT(CAST(EXTRACT(YEAR FROM dt_compra) AS STRING), '-T', CAST(EXTRACT(QUARTER FROM dt_compra) AS STRING)) AS trimestre_compra,
  CASE EXTRACT(DAYOFWEEK FROM dt_compra)
    WHEN 1 THEN '7. Domingo'
    WHEN 2 THEN '1. Segunda'
    WHEN 3 THEN '2. Terça'
    WHEN 4 THEN '3. Quarta'
    WHEN 5 THEN '4. Quinta'
    WHEN 6 THEN '5. Sexta'
    WHEN 7 THEN '6. Sábado'
  END AS dia_semana,
  EXTRACT(HOUR FROM dt_compra) AS hora_compra,
  -- cliente novo ou recorrente: conta só vendas válidas, em ordem de data
  CASE
    WHEN NOT fl_venda_valida THEN NULL
    WHEN ROW_NUMBER() OVER (
      PARTITION BY customer_unique_id, fl_venda_valida ORDER BY dt_compra, order_id) = 1 THEN 'Novo'
    ELSE 'Recorrente'
  END AS tipo_cliente,
  -- faixas
  CASE
    WHEN valor_total < 50 THEN '1. Até R$ 50'
    WHEN valor_total < 100 THEN '2. R$ 50 a 100'
    WHEN valor_total < 200 THEN '3. R$ 100 a 200'
    WHEN valor_total < 500 THEN '4. R$ 200 a 500'
    WHEN valor_total < 1000 THEN '5. R$ 500 a 1.000'
    ELSE '6. R$ 1.000 ou mais'
  END AS faixa_valor,
  qt_parcelas > 3 AS fl_mais_de_3_parcelas,
  -- cancelamento: a base diz em que etapa parou, mas não o motivo
  COALESCE(order_status = 'canceled', FALSE) AS fl_cancelado,
  CASE
    WHEN order_status != 'canceled' THEN NULL
    WHEN dt_entrega IS NOT NULL THEN '4. Depois da entrega'
    WHEN dt_postagem IS NOT NULL THEN '3. Depois do envio'
    WHEN dt_aprovacao IS NOT NULL THEN '2. Pago, antes do envio'
    ELSE '1. Antes da aprovação do pagamento'
  END AS etapa_cancelamento,
  -- motivo da nota baixa (1 ou 2), por palavras do comentário. É uma aproximação: vale a primeira regra que bate.
  CASE
    WHEN nota IS NULL OR nota > 2 THEN NULL
    WHEN comentario_limpo IS NULL THEN '6. Sem comentário'
    WHEN REGEXP_CONTAINS(comentario_limpo,
      r'errad|diferente|trocad|faltand|faltou|incomplet|outro produto|(recebi|veio|chegou|entregaram) (so|apenas|somente)|(so|apenas|somente) (recebi|veio|chegou)')
      THEN '2. Produto errado ou incompleto'
    WHEN REGEXP_CONTAINS(comentario_limpo,
      r'nao (foi |me |o |havia |tinha )?(receb|cheg|entreg|veio)|ainda nao|atras|demor|aguard|cade |prazo|extravi')
      THEN '1. Não chegou ou atrasou'
    WHEN REGEXP_CONTAINS(comentario_limpo,
      r'defeit|quebr|qualidade|ruim|rasg|danific|nao funcion|estrag|fragil|falsific')
      THEN '3. Defeito ou baixa qualidade'
    WHEN REGEXP_CONTAINS(comentario_limpo,
      r'atendimento|devol|troca|reembols|estorn|cancel|contato|resposta|nota fiscal')
      THEN '4. Atendimento, troca ou estorno'
    ELSE '5. Outros'
  END AS motivo_nota_baixa
FROM base;

-- Prazo, atraso e nota são do PEDIDO e se repetem em cada item. Não tire média deles aqui sem antes
-- reduzir a 1 linha por pedido (veja como resumo_categoria faz).
CREATE OR REPLACE TABLE `tech-challenge-01-516921.gold.fato_itens`
OPTIONS(description = '1 linha por item vendido. Chave: order_id + order_item_id. Prazo e nota são do pedido e se repetem.')
AS
SELECT
  i.order_id,
  i.order_item_id,
  i.product_id,
  COALESCE(pr.product_category_name, 'sem_categoria') AS categoria,
  pr.product_category_name_english AS categoria_ingles,
  pr.product_weight_g AS peso_g,
  i.seller_id,
  s.seller_city AS cidade_vendedor,
  s.seller_state AS uf_vendedor,
  f.customer_unique_id,
  f.uf_cliente,
  f.regiao_cliente,
  CONCAT(s.seller_state, ' > ', f.uf_cliente) AS rota,
  ST_DISTANCE(
    ST_GEOGPOINT(gs.longitude, gs.latitude),
    ST_GEOGPOINT(f.longitude_cliente, f.latitude_cliente)) / 1000 AS distancia_km,
  f.dt_compra,
  f.mes_compra,
  i.price AS valor_produto,
  i.freight_value AS valor_frete,
  i.price + i.freight_value AS valor_total,
  f.dias_compra_entrega,
  f.dias_vs_prazo,
  f.fl_atrasado,
  f.nota,
  f.fl_venda_valida,
  f.fl_periodo_analise,
  f.fl_entrega_medida,
  -- colunas para as perguntas do relatório
  pr.product_photos_qty AS qt_fotos,
  f.ano_compra,
  f.trimestre_compra,
  f.tipo_cliente,
  f.meio_pagamento_principal,
  f.qt_parcelas,
  f.fl_mais_de_3_parcelas
FROM `tech-challenge-01-516921.silver.order_items` AS i
JOIN `tech-challenge-01-516921.gold.fato_pedidos` AS f ON f.order_id = i.order_id
LEFT JOIN `tech-challenge-01-516921.silver.products` AS pr ON pr.product_id = i.product_id
LEFT JOIN `tech-challenge-01-516921.silver.sellers` AS s ON s.seller_id = i.seller_id
LEFT JOIN `tech-challenge-01-516921.silver.geolocation_cep` AS gs
  ON gs.zip_code_prefix = s.seller_zip_code_prefix;

CREATE OR REPLACE TABLE `tech-challenge-01-516921.gold.resumo_mensal`
OPTIONS(description = '1 linha por mês de compra, só vendas válidas. Em gráficos, filtre fl_periodo_analise.')
AS
SELECT
  mes_compra,
  LOGICAL_AND(fl_periodo_analise) AS fl_periodo_analise,
  COUNT(*) AS pedidos,
  COUNT(DISTINCT customer_unique_id) AS clientes,
  SUM(valor_produtos) AS valor_produtos,
  SUM(valor_frete) AS valor_frete,
  SUM(valor_total) AS valor_total,
  SAFE_DIVIDE(SUM(valor_total), COUNT(*)) AS ticket_medio,
  COUNTIF(fl_entrega_medida) AS pedidos_entregues,
  COUNTIF(fl_entrega_medida AND fl_atrasado) AS pedidos_atrasados,
  SAFE_DIVIDE(COUNTIF(fl_entrega_medida AND fl_atrasado), COUNTIF(fl_entrega_medida)) AS pct_atraso,
  AVG(IF(fl_entrega_medida, dias_compra_entrega, NULL)) AS dias_entrega_medio,
  AVG(nota) AS nota_media
FROM `tech-challenge-01-516921.gold.fato_pedidos`
WHERE fl_venda_valida
GROUP BY mes_compra;

-- uf_iso (BR-SP) é o formato que os mapas do Looker Studio reconhecem.
CREATE OR REPLACE TABLE `tech-challenge-01-516921.gold.resumo_uf`
OPTIONS(description = '1 linha por UF do cliente. Vendas válidas de jan/2017 a ago/2018.')
AS
SELECT
  uf_cliente,
  CONCAT('BR-', uf_cliente) AS uf_iso,
  regiao_cliente,
  COUNT(*) AS pedidos,
  SUM(valor_total) AS valor_total,
  SAFE_DIVIDE(SUM(valor_total), SUM(SUM(valor_total)) OVER ()) AS pct_valor_total,
  SAFE_DIVIDE(SUM(valor_total), COUNT(*)) AS ticket_medio,
  SAFE_DIVIDE(SUM(valor_frete), COUNT(*)) AS frete_medio,
  SAFE_DIVIDE(SUM(valor_frete), SUM(valor_produtos)) AS pct_frete_sobre_produto,
  COUNTIF(fl_entrega_medida) AS pedidos_entregues,
  COUNTIF(fl_entrega_medida AND fl_atrasado) AS pedidos_atrasados,
  SAFE_DIVIDE(COUNTIF(fl_entrega_medida AND fl_atrasado), COUNTIF(fl_entrega_medida)) AS pct_atraso,
  AVG(IF(fl_entrega_medida, dias_compra_entrega, NULL)) AS dias_entrega_medio,
  APPROX_QUANTILES(IF(fl_entrega_medida, dias_compra_entrega, NULL), 100)[OFFSET(90)] AS dias_entrega_p90,
  AVG(dias_postagem) AS dias_postagem_medio,
  AVG(dias_transporte) AS dias_transporte_medio,
  AVG(nota) AS nota_media
FROM `tech-challenge-01-516921.gold.fato_pedidos`
WHERE fl_venda_valida AND fl_periodo_analise
GROUP BY uf_cliente, regiao_cliente;

-- Primeiro 1 linha por pedido + categoria, para pedido com vários itens não pesar mais na nota.
-- Pedido com 2 categorias conta nas duas: não some a coluna pedidos.
CREATE OR REPLACE TABLE `tech-challenge-01-516921.gold.resumo_categoria`
OPTIONS(description = '1 linha por categoria. Não some a coluna pedidos: pedido com 2 categorias conta em ambas.')
AS
WITH pedido_categoria AS (
  SELECT
    order_id,
    categoria,
    categoria_ingles,
    COUNT(*) AS qt_itens,
    SUM(valor_produto) AS valor_produtos,
    SUM(valor_frete) AS valor_frete,
    SUM(valor_total) AS valor_total,
    MAX(nota) AS nota,
    MAX(dias_compra_entrega) AS dias_compra_entrega,
    LOGICAL_OR(fl_entrega_medida) AS fl_entrega_medida,
    LOGICAL_OR(fl_atrasado) AS fl_atrasado
  FROM `tech-challenge-01-516921.gold.fato_itens`
  WHERE fl_venda_valida AND fl_periodo_analise
  GROUP BY order_id, categoria, categoria_ingles
)
SELECT
  categoria,
  categoria_ingles,
  COUNT(*) AS pedidos,
  SUM(qt_itens) AS itens,
  SUM(valor_total) AS valor_total,
  SAFE_DIVIDE(SUM(valor_total), SUM(SUM(valor_total)) OVER ()) AS pct_valor_total,
  SAFE_DIVIDE(SUM(valor_produtos), SUM(qt_itens)) AS preco_medio,
  SAFE_DIVIDE(SUM(valor_frete), SUM(valor_produtos)) AS pct_frete_sobre_produto,
  SAFE_DIVIDE(COUNTIF(fl_entrega_medida AND fl_atrasado), COUNTIF(fl_entrega_medida)) AS pct_atraso,
  AVG(IF(fl_entrega_medida, dias_compra_entrega, NULL)) AS dias_entrega_medio,
  AVG(nota) AS nota_media
FROM pedido_categoria
GROUP BY categoria, categoria_ingles;

-- Para ranking de qualidade, filtre um mínimo de pedidos (ex.: pedidos >= 50).
CREATE OR REPLACE TABLE `tech-challenge-01-516921.gold.resumo_vendedor`
OPTIONS(description = '1 linha por vendedor. Em rankings de nota ou atraso, filtre um mínimo de pedidos.')
AS
WITH pedido_vendedor AS (
  SELECT
    order_id,
    seller_id,
    cidade_vendedor,
    uf_vendedor,
    COUNT(*) AS qt_itens,
    SUM(valor_total) AS valor_total,
    MAX(nota) AS nota,
    MAX(dias_compra_entrega) AS dias_compra_entrega,
    LOGICAL_OR(fl_entrega_medida) AS fl_entrega_medida,
    LOGICAL_OR(fl_atrasado) AS fl_atrasado
  FROM `tech-challenge-01-516921.gold.fato_itens`
  WHERE fl_venda_valida AND fl_periodo_analise
  GROUP BY order_id, seller_id, cidade_vendedor, uf_vendedor
)
SELECT
  seller_id,
  cidade_vendedor,
  uf_vendedor,
  COUNT(*) AS pedidos,
  SUM(qt_itens) AS itens,
  SUM(valor_total) AS valor_total,
  RANK() OVER (ORDER BY SUM(valor_total) DESC) AS posicao_valor,
  SAFE_DIVIDE(COUNTIF(fl_entrega_medida AND fl_atrasado), COUNTIF(fl_entrega_medida)) AS pct_atraso,
  AVG(IF(fl_entrega_medida, dias_compra_entrega, NULL)) AS dias_entrega_medio,
  COUNT(nota) AS avaliacoes,
  AVG(nota) AS nota_media,
  SAFE_DIVIDE(COUNTIF(nota <= 2), COUNT(nota)) AS pct_nota_baixa
FROM pedido_vendedor
GROUP BY seller_id, cidade_vendedor, uf_vendedor;

CREATE OR REPLACE TABLE `tech-challenge-01-516921.gold.resumo_rota`
OPTIONS(description = '1 linha por rota (UF do vendedor + UF do cliente). Não some a coluna pedidos.')
AS
WITH pedido_rota AS (
  SELECT
    order_id,
    uf_vendedor,
    uf_cliente,
    rota,
    COUNT(*) AS qt_itens,
    SUM(valor_produto) AS valor_produtos,
    SUM(valor_frete) AS valor_frete,
    SUM(valor_total) AS valor_total,
    AVG(distancia_km) AS distancia_km,
    MAX(nota) AS nota,
    MAX(dias_compra_entrega) AS dias_compra_entrega,
    LOGICAL_OR(fl_entrega_medida) AS fl_entrega_medida,
    LOGICAL_OR(fl_atrasado) AS fl_atrasado
  FROM `tech-challenge-01-516921.gold.fato_itens`
  WHERE fl_venda_valida AND fl_periodo_analise
  GROUP BY order_id, uf_vendedor, uf_cliente, rota
)
SELECT
  rota,
  uf_vendedor,
  uf_cliente,
  COUNT(*) AS pedidos,
  SUM(valor_total) AS valor_total,
  AVG(distancia_km) AS distancia_media_km,
  SAFE_DIVIDE(SUM(valor_frete), SUM(qt_itens)) AS frete_medio_por_item,
  SAFE_DIVIDE(SUM(valor_frete), SUM(valor_produtos)) AS pct_frete_sobre_produto,
  COUNTIF(fl_entrega_medida AND fl_atrasado) AS pedidos_atrasados,
  SAFE_DIVIDE(COUNTIF(fl_entrega_medida AND fl_atrasado), COUNTIF(fl_entrega_medida)) AS pct_atraso,
  AVG(IF(fl_entrega_medida, dias_compra_entrega, NULL)) AS dias_entrega_medio,
  AVG(nota) AS nota_media
FROM pedido_rota
GROUP BY rota, uf_vendedor, uf_cliente;

-- Um pedido pode usar mais de um meio (ex.: voucher + cartão): não some a coluna pedidos.
CREATE OR REPLACE TABLE `tech-challenge-01-516921.gold.resumo_pagamento`
OPTIONS(description = '1 linha por meio de pagamento e faixa de parcelas. Não some a coluna pedidos.')
AS
WITH pagamento AS (
  SELECT
    p.order_id,
    p.payment_type AS meio_pagamento,
    CASE
      WHEN p.payment_installments = 1 THEN '1. À vista'
      WHEN p.payment_installments <= 3 THEN '2. 2 a 3 parcelas'
      WHEN p.payment_installments <= 6 THEN '3. 4 a 6 parcelas'
      WHEN p.payment_installments <= 10 THEN '4. 7 a 10 parcelas'
      ELSE '5. Mais de 10 parcelas'
    END AS faixa_parcelas,
    p.payment_installments,
    p.payment_value
  FROM `tech-challenge-01-516921.silver.order_payments` AS p
  JOIN `tech-challenge-01-516921.gold.fato_pedidos` AS f ON f.order_id = p.order_id
  WHERE f.fl_venda_valida AND f.fl_periodo_analise
)
SELECT
  meio_pagamento,
  faixa_parcelas,
  COUNT(DISTINCT order_id) AS pedidos,
  SUM(payment_value) AS valor_pago,
  SAFE_DIVIDE(SUM(payment_value), SUM(SUM(payment_value)) OVER ()) AS pct_valor_pago,
  SAFE_DIVIDE(SUM(payment_value), COUNT(DISTINCT order_id)) AS valor_medio_por_pedido,
  AVG(payment_value / payment_installments) AS valor_medio_parcela
FROM pagamento
GROUP BY meio_pagamento, faixa_parcelas;

CREATE OR REPLACE TABLE `tech-challenge-01-516921.gold.resumo_atraso_nota`
OPTIONS(description = '1 linha por faixa de entrega em relação ao prazo, com a nota do cliente. Só pedidos entregues.')
AS
WITH faixas AS (
  SELECT
    CASE
      WHEN dias_vs_prazo <= -15 THEN '1. 15+ dias antes do prazo'
      WHEN dias_vs_prazo <= -8 THEN '2. 8 a 14 dias antes'
      WHEN dias_vs_prazo <= 0 THEN '3. 0 a 7 dias antes'
      WHEN dias_vs_prazo <= 3 THEN '4. 1 a 3 dias de atraso'
      WHEN dias_vs_prazo <= 7 THEN '5. 4 a 7 dias de atraso'
      ELSE '6. 8+ dias de atraso'
    END AS faixa_entrega,
    fl_atrasado,
    nota
  FROM `tech-challenge-01-516921.gold.fato_pedidos`
  WHERE fl_venda_valida AND fl_periodo_analise AND fl_entrega_medida
)
SELECT
  faixa_entrega,
  fl_atrasado,
  COUNT(*) AS pedidos,
  COUNT(nota) AS avaliacoes,
  AVG(nota) AS nota_media,
  COUNTIF(nota = 1) AS notas_1,
  COUNTIF(nota = 2) AS notas_2,
  COUNTIF(nota = 3) AS notas_3,
  COUNTIF(nota = 4) AS notas_4,
  COUNTIF(nota = 5) AS notas_5,
  SAFE_DIVIDE(COUNTIF(nota <= 2), COUNT(nota)) AS pct_nota_baixa
FROM faixas
GROUP BY faixa_entrega, fl_atrasado;

-- Quase todos os clientes compraram uma vez só, então dividir a frequência em 5 grupos iguais não separa
-- ninguém. Recência e valor usam quintis (5 = melhor); a frequência usa a contagem real.
CREATE OR REPLACE TABLE `tech-challenge-01-516921.gold.segmentacao_clientes`
OPTIONS(description = 'Análise RFM: 1 linha por cliente (customer_unique_id), com todas as vendas válidas. Recência contada até a última compra da base.')
AS
WITH vendas AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY customer_unique_id ORDER BY dt_compra DESC, order_id) AS ordem_recente,
    ROW_NUMBER() OVER (PARTITION BY customer_unique_id ORDER BY dt_compra, order_id) AS ordem_compra,
    MAX(DATE(dt_compra)) OVER () AS data_referencia
  FROM `tech-challenge-01-516921.gold.fato_pedidos`
  WHERE fl_venda_valida
),
cliente AS (
  SELECT
    customer_unique_id,
    MAX(IF(ordem_recente = 1, uf_cliente, NULL)) AS uf_cliente,
    MAX(IF(ordem_recente = 1, regiao_cliente, NULL)) AS regiao_cliente,
    MIN(DATE(dt_compra)) AS primeira_compra,
    MAX(DATE(dt_compra)) AS ultima_compra,
    DATE_DIFF(MAX(data_referencia), MAX(DATE(dt_compra)), DAY) AS recencia_dias,
    COUNT(*) AS frequencia,
    SUM(valor_total) AS valor_total,
    AVG(nota) AS nota_media,
    COALESCE(LOGICAL_OR(fl_entrega_medida AND fl_atrasado), FALSE) AS fl_teve_atraso,
    -- do primeiro para o segundo pedido
    LOGICAL_OR(ordem_compra = 1 AND fl_entrega_medida AND fl_atrasado) AS fl_primeiro_pedido_atrasado,
    MAX(IF(ordem_compra = 1, nota, NULL)) AS nota_primeiro_pedido,
    MAX(IF(ordem_compra = 1, categoria_principal, NULL)) AS categoria_primeiro_pedido,
    MAX(IF(ordem_compra = 2, categoria_principal, NULL)) AS categoria_segundo_pedido,
    COUNT(*) >= 2 AS fl_recomprou,
    DATE_DIFF(MAX(IF(ordem_compra = 2, DATE(dt_compra), NULL)), MIN(DATE(dt_compra)), DAY) AS dias_ate_segundo_pedido
  FROM vendas
  GROUP BY customer_unique_id
),
pontuado AS (
  SELECT
    *,
    NTILE(5) OVER (ORDER BY recencia_dias DESC, customer_unique_id) AS nota_recencia,
    NTILE(5) OVER (ORDER BY valor_total, customer_unique_id) AS nota_valor
  FROM cliente
)
SELECT
  *,
  categoria_primeiro_pedido = categoria_segundo_pedido AS fl_repetiu_categoria,
  CASE
    WHEN frequencia >= 2 AND nota_recencia >= 3 THEN '1. Recorrente ativo'
    WHEN frequencia >= 2 THEN '2. Recorrente em risco'
    WHEN nota_recencia >= 3 AND nota_valor >= 4 THEN '3. Compra única recente, alto valor'
    WHEN nota_recencia >= 3 THEN '4. Compra única recente'
    WHEN nota_valor >= 4 THEN '5. Compra única antiga, alto valor'
    ELSE '6. Compra única antiga'
  END AS segmento
FROM pontuado;

-- mes_desde_primeira = 0 é o mês da primeira compra (sempre 100%). Grupos recentes têm menos meses para observar.
CREATE OR REPLACE TABLE `tech-challenge-01-516921.gold.retencao_clientes`
OPTIONS(description = '1 linha por mês da primeira compra + meses decorridos. Mês sem recompra não gera linha.')
AS
WITH compras AS (
  SELECT DISTINCT
    customer_unique_id,
    mes_compra,
    MIN(mes_compra) OVER (PARTITION BY customer_unique_id) AS mes_inicio_retencao
  FROM `tech-challenge-01-516921.gold.fato_pedidos`
  WHERE fl_venda_valida
),
ativos AS (
  SELECT
    mes_inicio_retencao,
    DATE_DIFF(mes_compra, mes_inicio_retencao, MONTH) AS mes_desde_primeira,
    COUNT(*) AS clientes_ativos
  FROM compras
  WHERE mes_inicio_retencao BETWEEN DATE '2017-01-01' AND DATE '2018-08-01'
    AND mes_compra <= DATE '2018-08-01'
  GROUP BY mes_inicio_retencao, mes_desde_primeira
)
SELECT
  mes_inicio_retencao,
  mes_desde_primeira,
  MAX(clientes_ativos) OVER (PARTITION BY mes_inicio_retencao) AS clientes_inicio_retencao,
  clientes_ativos,
  SAFE_DIVIDE(clientes_ativos, MAX(clientes_ativos) OVER (PARTITION BY mes_inicio_retencao)) AS pct_retencao
FROM ativos;
