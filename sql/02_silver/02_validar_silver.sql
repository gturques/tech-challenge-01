-- Validação consolidada da camada SILVER: UMA consulta, UM resultado. Rode depois de 01_recriar_silver.sql.
-- Localização do job no BigQuery: southamerica-east1. Somente leitura.
-- Substitui os scripts 2 e 4 da pasta historico.
--
-- COMO LER
--  * resultado_geral: SILVER APROVADA = pode seguir para a gold.
--  * ERRO: precisa corrigir antes da gold. Aparece no topo.
--  * ALERTA: característica conhecida da origem, já tratada ou sinalizada. Não bloqueia.
--  * OK: nenhuma ocorrência.

WITH
b_customers AS (
  SELECT
    COUNT(*) AS linhas
  FROM `tech-challenge-01-516921.bronze.customers`
),
s_customers AS (
  SELECT
    COUNT(*) AS linhas,
    COUNT(*) - COUNT(DISTINCT customer_id) AS dup,
    COUNTIF(NOT COALESCE(REGEXP_CONTAINS(customer_zip_code_prefix, r'^[0-9]{5}$'), FALSE)) AS cep,
    COUNTIF(customer_state IS NULL OR customer_state NOT IN ('AC','AL','AM','AP','BA','CE','DF','ES','GO','MA','MG','MS','MT','PA','PB','PE','PI','PR','RJ','RN','RO','RR','RS','SC','SE','SP','TO')) AS uf
  FROM `tech-challenge-01-516921.silver.customers`
),
b_geolocation AS (
  SELECT
    COUNT(*) AS linhas,
    COUNTIF(TRIM(geolocation_lat) != '' AND SAFE_CAST(TRIM(geolocation_lat) AS FLOAT64) IS NULL)
      + COUNTIF(TRIM(geolocation_lng) != '' AND SAFE_CAST(TRIM(geolocation_lng) AS FLOAT64) IS NULL) AS conv
  FROM `tech-challenge-01-516921.bronze.geolocation`
),
s_geolocation AS (
  SELECT
    COUNT(*) AS linhas,
    COUNTIF(geolocation_state IS NULL OR geolocation_state NOT IN ('AC','AL','AM','AP','BA','CE','DF','ES','GO','MA','MG','MS','MT','PA','PB','PE','PI','PR','RJ','RN','RO','RR','RS','SC','SE','SP','TO')) AS uf,
    COUNTIF(geolocation_lat NOT BETWEEN -33.75 AND 5.27 OR geolocation_lng NOT BETWEEN -73.99 AND -32.30) AS fora
  FROM `tech-challenge-01-516921.silver.geolocation`
),
s_geolocation_cep AS (
  SELECT
    COUNT(*) AS linhas,
    COUNT(*) - COUNT(DISTINCT zip_code_prefix) AS dup,
    COUNTIF(latitude IS NULL OR longitude IS NULL OR city IS NULL OR state IS NULL) AS nul
  FROM `tech-challenge-01-516921.silver.geolocation_cep`
),
b_sellers AS (
  SELECT
    COUNT(*) AS linhas
  FROM `tech-challenge-01-516921.bronze.sellers`
),
s_sellers AS (
  SELECT
    COUNT(*) AS linhas,
    COUNT(*) - COUNT(DISTINCT seller_id) AS dup,
    COUNTIF(NOT COALESCE(REGEXP_CONTAINS(seller_zip_code_prefix, r'^[0-9]{5}$'), FALSE)) AS cep,
    COUNTIF(seller_state IS NULL OR seller_state NOT IN ('AC','AL','AM','AP','BA','CE','DF','ES','GO','MA','MG','MS','MT','PA','PB','PE','PI','PR','RJ','RN','RO','RR','RS','SC','SE','SP','TO')) AS uf
  FROM `tech-challenge-01-516921.silver.sellers`
),
b_products AS (
  SELECT
    COUNT(*) AS linhas,
    COUNTIF(TRIM(product_name_lenght) != '' AND SAFE_CAST(TRIM(product_name_lenght) AS INT64) IS NULL)
      + COUNTIF(TRIM(product_description_lenght) != '' AND SAFE_CAST(TRIM(product_description_lenght) AS INT64) IS NULL)
      + COUNTIF(TRIM(product_photos_qty) != '' AND SAFE_CAST(TRIM(product_photos_qty) AS INT64) IS NULL)
      + COUNTIF(TRIM(product_weight_g) != '' AND SAFE_CAST(TRIM(product_weight_g) AS INT64) IS NULL)
      + COUNTIF(TRIM(product_length_cm) != '' AND SAFE_CAST(TRIM(product_length_cm) AS INT64) IS NULL)
      + COUNTIF(TRIM(product_height_cm) != '' AND SAFE_CAST(TRIM(product_height_cm) AS INT64) IS NULL)
      + COUNTIF(TRIM(product_width_cm) != '' AND SAFE_CAST(TRIM(product_width_cm) AS INT64) IS NULL) AS conv
  FROM `tech-challenge-01-516921.bronze.products`
),
s_products AS (
  SELECT
    COUNT(*) AS linhas,
    COUNT(*) - COUNT(DISTINCT product_id) AS dup,
    COUNTIF(product_name_lenght < 0 OR product_description_lenght < 0 OR product_photos_qty < 0 OR product_weight_g < 0 OR product_length_cm < 0 OR product_height_cm < 0 OR product_width_cm < 0) AS neg,
    COUNTIF(product_category_name IS NULL OR product_category_name_english IS NULL) AS cat,
    COUNTIF(product_category_name = 'sem_categoria') AS sem
  FROM `tech-challenge-01-516921.silver.products`
),
b_product_category_name_translation AS (
  SELECT
    COUNT(*) AS linhas
  FROM `tech-challenge-01-516921.bronze.product_category_name_translation`
),
s_product_category_name_translation AS (
  SELECT
    COUNT(*) AS linhas,
    COUNT(*) - COUNT(DISTINCT product_category_name) AS dup
  FROM `tech-challenge-01-516921.silver.product_category_name_translation`
),
b_orders AS (
  SELECT
    COUNT(*) AS linhas,
    COUNTIF(TRIM(order_purchase_timestamp) != '' AND SAFE_CAST(TRIM(order_purchase_timestamp) AS TIMESTAMP) IS NULL)
      + COUNTIF(TRIM(order_approved_at) != '' AND SAFE_CAST(TRIM(order_approved_at) AS TIMESTAMP) IS NULL)
      + COUNTIF(TRIM(order_delivered_carrier_date) != '' AND SAFE_CAST(TRIM(order_delivered_carrier_date) AS TIMESTAMP) IS NULL)
      + COUNTIF(TRIM(order_delivered_customer_date) != '' AND SAFE_CAST(TRIM(order_delivered_customer_date) AS TIMESTAMP) IS NULL)
      + COUNTIF(TRIM(order_estimated_delivery_date) != '' AND SAFE_CAST(TRIM(order_estimated_delivery_date) AS TIMESTAMP) IS NULL) AS conv
  FROM `tech-challenge-01-516921.bronze.orders`
),
s_orders AS (
  SELECT
    COUNT(*) AS linhas,
    COUNT(*) - COUNT(DISTINCT o.order_id) AS dup,
    COUNTIF(c.customer_id IS NULL) AS orf,
    COUNTIF(o.order_status IS NULL OR o.order_status NOT IN
      ('created','approved','invoiced','processing','shipped','delivered','unavailable','canceled')) AS st,
    COUNTIF(o.order_purchase_timestamp IS NULL OR o.order_estimated_delivery_date IS NULL) AS dt,
    COUNTIF(o.order_approved_at < o.order_purchase_timestamp OR o.order_delivered_customer_date < o.order_purchase_timestamp) AS ant,
    COUNTIF(o.fl_datas_incoerentes) AS inc,
    COUNTIF(o.fl_entregue_sem_data) AS sem,
    COUNTIF(c.customer_id IS NOT NULL AND g.zip_code_prefix IS NULL) AS geo
  FROM `tech-challenge-01-516921.silver.orders` AS o
  LEFT JOIN `tech-challenge-01-516921.silver.customers` AS c ON c.customer_id = o.customer_id
  LEFT JOIN `tech-challenge-01-516921.silver.geolocation_cep` AS g ON g.zip_code_prefix = c.customer_zip_code_prefix
),
b_order_items AS (
  SELECT
    COUNT(*) AS linhas,
    COUNTIF(TRIM(order_item_id) != '' AND SAFE_CAST(TRIM(order_item_id) AS INT64) IS NULL)
      + COUNTIF(TRIM(shipping_limit_date) != '' AND SAFE_CAST(TRIM(shipping_limit_date) AS TIMESTAMP) IS NULL)
      + COUNTIF(TRIM(price) != '' AND SAFE_CAST(TRIM(price) AS NUMERIC) IS NULL)
      + COUNTIF(TRIM(freight_value) != '' AND SAFE_CAST(TRIM(freight_value) AS NUMERIC) IS NULL) AS conv
  FROM `tech-challenge-01-516921.bronze.order_items`
),
s_order_items AS (
  SELECT
    COUNT(*) AS linhas,
    COUNT(*) - COUNT(DISTINCT CONCAT(i.order_id, '-', CAST(i.order_item_id AS STRING))) AS dup,
    COUNTIF(o.order_id IS NULL) AS orfo,
    COUNTIF(p.product_id IS NULL) AS orfp,
    COUNTIF(v.seller_id IS NULL) AS orfs,
    COUNTIF(i.price IS NULL OR i.price < 0 OR i.freight_value IS NULL OR i.freight_value < 0) AS neg
  FROM `tech-challenge-01-516921.silver.order_items` AS i
  LEFT JOIN `tech-challenge-01-516921.silver.orders` AS o ON o.order_id = i.order_id
  LEFT JOIN `tech-challenge-01-516921.silver.products` AS p ON p.product_id = i.product_id
  LEFT JOIN `tech-challenge-01-516921.silver.sellers` AS v ON v.seller_id = i.seller_id
),
b_order_payments AS (
  SELECT
    COUNT(*) AS linhas,
    COUNTIF(TRIM(payment_sequential) != '' AND SAFE_CAST(TRIM(payment_sequential) AS INT64) IS NULL)
      + COUNTIF(TRIM(payment_installments) != '' AND SAFE_CAST(TRIM(payment_installments) AS INT64) IS NULL)
      + COUNTIF(TRIM(payment_value) != '' AND SAFE_CAST(TRIM(payment_value) AS NUMERIC) IS NULL) AS conv
  FROM `tech-challenge-01-516921.bronze.order_payments`
),
s_order_payments AS (
  SELECT
    COUNT(*) AS linhas,
    COUNT(*) - COUNT(DISTINCT CONCAT(p.order_id, '-', CAST(p.payment_sequential AS STRING))) AS dup,
    COUNTIF(o.order_id IS NULL) AS orf,
    COUNTIF(p.payment_value IS NULL OR p.payment_value < 0) AS neg,
    COUNTIF(p.payment_installments IS NULL OR p.payment_installments < 1) AS par,
    COUNTIF(p.payment_sequential IS NULL OR p.payment_sequential < 1) AS seq,
    COUNTIF(p.payment_type IS NULL OR p.payment_type NOT IN
      ('credit_card','boleto','voucher','debit_card','not_defined')) AS tip
  FROM `tech-challenge-01-516921.silver.order_payments` AS p
  LEFT JOIN `tech-challenge-01-516921.silver.orders` AS o ON o.order_id = p.order_id
),
b_order_reviews AS (
  SELECT
    COUNT(*) AS linhas,
    COUNTIF(TRIM(review_score) != '' AND SAFE_CAST(TRIM(review_score) AS INT64) IS NULL)
      + COUNTIF(TRIM(review_creation_date) != '' AND SAFE_CAST(TRIM(review_creation_date) AS TIMESTAMP) IS NULL)
      + COUNTIF(TRIM(review_answer_timestamp) != '' AND SAFE_CAST(TRIM(review_answer_timestamp) AS TIMESTAMP) IS NULL) AS conv
  FROM `tech-challenge-01-516921.bronze.order_reviews`
),
s_order_reviews AS (
  SELECT
    COUNT(*) AS linhas,
    COUNT(*) - COUNT(DISTINCT CONCAT(r.review_id, '-', r.order_id)) AS dup,
    COUNTIF(o.order_id IS NULL) AS orf,
    COUNTIF(r.review_score IS NULL OR r.review_score NOT BETWEEN 1 AND 5) AS nota,
    ABS(COUNT(DISTINCT r.order_id) - COUNTIF(r.fl_ultima_do_pedido)) AS ult,
    COUNTIF(NOT r.fl_ultima_do_pedido) AS ant
  FROM `tech-challenge-01-516921.silver.order_reviews` AS r
  LEFT JOIN `tech-challenge-01-516921.silver.orders` AS o ON o.order_id = r.order_id
),
testes AS (
  SELECT 'customers' AS tabela, t.grupo, t.teste, t.ocorrencias, t.se_houver
  FROM b_customers AS b CROSS JOIN s_customers AS s
  CROSS JOIN UNNEST([
    STRUCT('1 Contagem' AS grupo, 'linhas iguais na bronze e na silver' AS teste, ABS(b.linhas - s.linhas) AS ocorrencias, 'ERRO' AS se_houver),
    STRUCT('3 Chave', 'customer_id nulo ou repetido', s.dup, 'ERRO'),
    STRUCT('5 Dominio', 'CEP fora de 5 digitos', s.cep, 'ERRO'),
    STRUCT('5 Dominio', 'UF invalida', s.uf, 'ERRO')
  ]) AS t
  UNION ALL
  SELECT 'geolocation' AS tabela, t.grupo, t.teste, t.ocorrencias, t.se_houver
  FROM b_geolocation AS b CROSS JOIN s_geolocation AS s
  CROSS JOIN UNNEST([
    STRUCT('1 Contagem' AS grupo, 'linhas iguais na bronze e na silver' AS teste, ABS(b.linhas - s.linhas) AS ocorrencias, 'ERRO' AS se_houver),
    STRUCT('2 Conversao', 'valores perdidos na conversao de tipo', b.conv, 'ERRO'),
    STRUCT('5 Dominio', 'UF invalida', s.uf, 'ERRO'),
    STRUCT('6 Alerta conhecido', 'coordenada fora do Brasil (excluida da geolocation_cep)', s.fora, 'ALERTA')
  ]) AS t
  UNION ALL
  SELECT 'geolocation_cep' AS tabela, t.grupo, t.teste, t.ocorrencias, t.se_houver
  FROM s_geolocation_cep AS s
  CROSS JOIN UNNEST([
    STRUCT('3 Chave' AS grupo, 'CEP nulo ou repetido' AS teste, s.dup AS ocorrencias, 'ERRO' AS se_houver),
    STRUCT('5 Dominio', 'CEP sem coordenada, cidade ou UF', s.nul, 'ERRO')
  ]) AS t
  UNION ALL
  SELECT 'sellers' AS tabela, t.grupo, t.teste, t.ocorrencias, t.se_houver
  FROM b_sellers AS b CROSS JOIN s_sellers AS s
  CROSS JOIN UNNEST([
    STRUCT('1 Contagem' AS grupo, 'linhas iguais na bronze e na silver' AS teste, ABS(b.linhas - s.linhas) AS ocorrencias, 'ERRO' AS se_houver),
    STRUCT('3 Chave', 'seller_id nulo ou repetido', s.dup, 'ERRO'),
    STRUCT('5 Dominio', 'CEP fora de 5 digitos', s.cep, 'ERRO'),
    STRUCT('5 Dominio', 'UF invalida', s.uf, 'ERRO')
  ]) AS t
  UNION ALL
  SELECT 'products' AS tabela, t.grupo, t.teste, t.ocorrencias, t.se_houver
  FROM b_products AS b CROSS JOIN s_products AS s
  CROSS JOIN UNNEST([
    STRUCT('1 Contagem' AS grupo, 'linhas iguais na bronze e na silver' AS teste, ABS(b.linhas - s.linhas) AS ocorrencias, 'ERRO' AS se_houver),
    STRUCT('2 Conversao', 'valores perdidos na conversao de tipo', b.conv, 'ERRO'),
    STRUCT('3 Chave', 'product_id nulo ou repetido', s.dup, 'ERRO'),
    STRUCT('5 Dominio', 'medida negativa', s.neg, 'ERRO'),
    STRUCT('5 Dominio', 'categoria sem nome em portugues ou ingles', s.cat, 'ERRO'),
    STRUCT('6 Alerta conhecido', 'produto sem categoria na origem', s.sem, 'ALERTA')
  ]) AS t
  UNION ALL
  SELECT 'product_category_name_translation' AS tabela, t.grupo, t.teste, t.ocorrencias, t.se_houver
  FROM b_product_category_name_translation AS b CROSS JOIN s_product_category_name_translation AS s
  CROSS JOIN UNNEST([
    STRUCT('1 Contagem' AS grupo, 'linhas iguais na bronze e na silver' AS teste, ABS(b.linhas - s.linhas) AS ocorrencias, 'ERRO' AS se_houver),
    STRUCT('3 Chave', 'categoria nula ou repetida', s.dup, 'ERRO')
  ]) AS t
  UNION ALL
  SELECT 'orders' AS tabela, t.grupo, t.teste, t.ocorrencias, t.se_houver
  FROM b_orders AS b CROSS JOIN s_orders AS s
  CROSS JOIN UNNEST([
    STRUCT('1 Contagem' AS grupo, 'linhas iguais na bronze e na silver' AS teste, ABS(b.linhas - s.linhas) AS ocorrencias, 'ERRO' AS se_houver),
    STRUCT('2 Conversao', 'valores perdidos na conversao de tipo', b.conv, 'ERRO'),
    STRUCT('3 Chave', 'order_id nulo ou repetido', s.dup, 'ERRO'),
    STRUCT('4 Relacionamento', 'pedido sem cliente', s.orf, 'ERRO'),
    STRUCT('5 Dominio', 'status desconhecido', s.st, 'ERRO'),
    STRUCT('5 Dominio', 'sem data de compra ou de prazo', s.dt, 'ERRO'),
    STRUCT('5 Dominio', 'aprovacao ou entrega antes da compra', s.ant, 'ERRO'),
    STRUCT('6 Alerta conhecido', 'datas de envio fora de ordem (fl_datas_incoerentes)', s.inc, 'ALERTA'),
    STRUCT('6 Alerta conhecido', 'entregue sem data (fl_entregue_sem_data)', s.sem, 'ALERTA'),
    STRUCT('6 Alerta conhecido', 'CEP do cliente sem coordenada', s.geo, 'ALERTA')
  ]) AS t
  UNION ALL
  SELECT 'order_items' AS tabela, t.grupo, t.teste, t.ocorrencias, t.se_houver
  FROM b_order_items AS b CROSS JOIN s_order_items AS s
  CROSS JOIN UNNEST([
    STRUCT('1 Contagem' AS grupo, 'linhas iguais na bronze e na silver' AS teste, ABS(b.linhas - s.linhas) AS ocorrencias, 'ERRO' AS se_houver),
    STRUCT('2 Conversao', 'valores perdidos na conversao de tipo', b.conv, 'ERRO'),
    STRUCT('3 Chave', 'order_id + order_item_id nulo ou repetido', s.dup, 'ERRO'),
    STRUCT('4 Relacionamento', 'item sem pedido', s.orfo, 'ERRO'),
    STRUCT('4 Relacionamento', 'item sem produto', s.orfp, 'ERRO'),
    STRUCT('4 Relacionamento', 'item sem vendedor', s.orfs, 'ERRO'),
    STRUCT('5 Dominio', 'preco ou frete vazio ou negativo', s.neg, 'ERRO')
  ]) AS t
  UNION ALL
  SELECT 'order_payments' AS tabela, t.grupo, t.teste, t.ocorrencias, t.se_houver
  FROM b_order_payments AS b CROSS JOIN s_order_payments AS s
  CROSS JOIN UNNEST([
    STRUCT('1 Contagem' AS grupo, 'linhas iguais na bronze e na silver' AS teste, ABS(b.linhas - s.linhas) AS ocorrencias, 'ERRO' AS se_houver),
    STRUCT('2 Conversao', 'valores perdidos na conversao de tipo', b.conv, 'ERRO'),
    STRUCT('3 Chave', 'order_id + payment_sequential nulo ou repetido', s.dup, 'ERRO'),
    STRUCT('4 Relacionamento', 'pagamento sem pedido', s.orf, 'ERRO'),
    STRUCT('5 Dominio', 'valor vazio ou negativo', s.neg, 'ERRO'),
    STRUCT('5 Dominio', 'parcelas menor que 1', s.par, 'ERRO'),
    STRUCT('5 Dominio', 'sequencia menor que 1', s.seq, 'ERRO'),
    STRUCT('5 Dominio', 'tipo de pagamento desconhecido', s.tip, 'ERRO')
  ]) AS t
  UNION ALL
  SELECT 'order_reviews' AS tabela, t.grupo, t.teste, t.ocorrencias, t.se_houver
  FROM b_order_reviews AS b CROSS JOIN s_order_reviews AS s
  CROSS JOIN UNNEST([
    STRUCT('1 Contagem' AS grupo, 'linhas iguais na bronze e na silver' AS teste, ABS(b.linhas - s.linhas) AS ocorrencias, 'ERRO' AS se_houver),
    STRUCT('2 Conversao', 'valores perdidos na conversao de tipo', b.conv, 'ERRO'),
    STRUCT('3 Chave', 'review_id + order_id nulo ou repetido', s.dup, 'ERRO'),
    STRUCT('4 Relacionamento', 'avaliacao sem pedido', s.orf, 'ERRO'),
    STRUCT('5 Dominio', 'nota fora de 1 a 5', s.nota, 'ERRO'),
    STRUCT('5 Dominio', 'pedido sem exatamente uma avaliacao marcada como ultima', s.ult, 'ERRO'),
    STRUCT('6 Alerta conhecido', 'avaliacao antiga do mesmo pedido (filtre fl_ultima_do_pedido)', s.ant, 'ALERTA')
  ]) AS t
)
SELECT
  IF(COUNTIF(ocorrencias > 0 AND se_houver = 'ERRO') OVER () = 0,
    'SILVER APROVADA', 'SILVER COM ERROS') AS resultado_geral,
  IF(ocorrencias = 0, 'OK', se_houver) AS status,
  tabela,
  grupo,
  teste,
  ocorrencias
FROM testes
ORDER BY
  CASE WHEN ocorrencias = 0 THEN 3 WHEN se_houver = 'ERRO' THEN 1 ELSE 2 END,
  grupo, tabela, teste;
