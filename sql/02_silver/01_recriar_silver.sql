-- Recriação da camada SILVER a partir da BRONZE Olist.
-- Evolução do historico/1_recriar_silver.sql: mesmas tabelas e mesmos nomes de coluna, com colunas novas no fim.
-- Localização do job no BigQuery: southamerica-east1.
--
-- ATENÇÃO: substitui as tabelas atuais de `silver`. Tudo é refeito a partir da `bronze`.
--
-- O QUE MUDOU em relação ao script do histórico
--  * orders aparece uma vez só (estava criada duas vezes) e ganhou prazo, atraso e flags.
--  * product_category_name não é mais criada, pois foi removida por redundância.
--  * CEP completado para 5 dígitos em customers, sellers e geolocation.
--  * geolocation_cep é nova: 1 linha por CEP. Use ESTA nos joins, não a geolocation.
--  * sellers usa cidade e UF do CEP; o que foi digitado fica nas colunas _original.
--  * order_reviews marca a última avaliação de cada pedido.
--  * products traz a categoria em inglês e trata categoria vazia e peso 0.
--  * order_payments troca parcela 0 por 1.
-- Nenhuma linha é apagada: problema vira flag e o filtro fica para a gold.

CREATE SCHEMA IF NOT EXISTS `tech-challenge-01-516921.silver`
OPTIONS(location = 'southamerica-east1');

-- customer_id muda a cada pedido. Para recompra e RFM, use customer_unique_id.
CREATE OR REPLACE TABLE `tech-challenge-01-516921.silver.customers` AS
SELECT
  NULLIF(TRIM(customer_id), '') AS customer_id,
  NULLIF(TRIM(customer_unique_id), '') AS customer_unique_id,
  LPAD(NULLIF(TRIM(customer_zip_code_prefix), ''), 5, '0') AS customer_zip_code_prefix,
  NULLIF(TRIM(REGEXP_REPLACE(NORMALIZE(LOWER(customer_city), NFD), r'\p{M}', '')), '') AS customer_city,
  UPPER(NULLIF(TRIM(customer_state), '')) AS customer_state
FROM `tech-challenge-01-516921.bronze.customers`;

CREATE OR REPLACE TABLE `tech-challenge-01-516921.silver.geolocation` AS
SELECT
  LPAD(NULLIF(TRIM(geolocation_zip_code_prefix), ''), 5, '0') AS geolocation_zip_code_prefix,
  SAFE_CAST(NULLIF(TRIM(geolocation_lat), '') AS FLOAT64) AS geolocation_lat,
  SAFE_CAST(NULLIF(TRIM(geolocation_lng), '') AS FLOAT64) AS geolocation_lng,
  NULLIF(TRIM(REGEXP_REPLACE(NORMALIZE(LOWER(geolocation_city), NFD), r'\p{M}', '')), '') AS geolocation_city,
  UPPER(NULLIF(TRIM(geolocation_state), '')) AS geolocation_state
FROM `tech-challenge-01-516921.bronze.geolocation`;

-- 1 linha por CEP: mediana das coordenadas dentro do Brasil, cidade e UF mais frequentes.
-- O limite leste (-32.30) inclui Fernando de Noronha.
CREATE OR REPLACE TABLE `tech-challenge-01-516921.silver.geolocation_cep` AS
WITH no_brasil AS (
  SELECT DISTINCT
    geolocation_zip_code_prefix AS zip_code_prefix,
    geolocation_lat AS lat,
    geolocation_lng AS lng,
    geolocation_city AS city,
    geolocation_state AS state
  FROM `tech-challenge-01-516921.silver.geolocation`
  WHERE geolocation_lat BETWEEN -33.75 AND 5.27
    AND geolocation_lng BETWEEN -73.99 AND -32.30
),
coordenada AS (
  SELECT
    zip_code_prefix,
    APPROX_QUANTILES(lat, 2)[OFFSET(1)] AS latitude,
    APPROX_QUANTILES(lng, 2)[OFFSET(1)] AS longitude,
    COUNT(*) AS qt_pontos
  FROM no_brasil
  GROUP BY zip_code_prefix
),
local_mais_comum AS (
  SELECT zip_code_prefix, city, state
  FROM no_brasil
  GROUP BY zip_code_prefix, city, state
  QUALIFY ROW_NUMBER() OVER (
    PARTITION BY zip_code_prefix ORDER BY COUNT(*) DESC, city, state) = 1
)
SELECT c.zip_code_prefix, c.latitude, c.longitude, l.city, l.state, c.qt_pontos
FROM coordenada AS c
JOIN local_mais_comum AS l ON l.zip_code_prefix = c.zip_code_prefix;

CREATE OR REPLACE TABLE `tech-challenge-01-516921.silver.sellers` AS
WITH tipada AS (
  SELECT
    NULLIF(TRIM(seller_id), '') AS seller_id,
    LPAD(NULLIF(TRIM(seller_zip_code_prefix), ''), 5, '0') AS seller_zip_code_prefix,
    NULLIF(TRIM(seller_city), '') AS seller_city,
    UPPER(NULLIF(TRIM(seller_state), '')) AS seller_state
  FROM `tech-challenge-01-516921.bronze.sellers`
)
SELECT
  s.seller_id,
  s.seller_zip_code_prefix,
  COALESCE(g.city, TRIM(REGEXP_REPLACE(NORMALIZE(LOWER(s.seller_city), NFD), r'\p{M}', ''))) AS seller_city,
  COALESCE(g.state, s.seller_state) AS seller_state,
  s.seller_city AS seller_city_original,
  s.seller_state AS seller_state_original
FROM tipada AS s
LEFT JOIN `tech-challenge-01-516921.silver.geolocation_cep` AS g
  ON g.zip_code_prefix = s.seller_zip_code_prefix;

CREATE OR REPLACE TABLE `tech-challenge-01-516921.silver.order_items` AS
SELECT
  NULLIF(TRIM(order_id), '') AS order_id,
  SAFE_CAST(NULLIF(TRIM(order_item_id), '') AS INT64) AS order_item_id,
  NULLIF(TRIM(product_id), '') AS product_id,
  NULLIF(TRIM(seller_id), '') AS seller_id,
  SAFE_CAST(NULLIF(TRIM(shipping_limit_date), '') AS TIMESTAMP) AS shipping_limit_date,
  SAFE_CAST(NULLIF(TRIM(price), '') AS NUMERIC) AS price,
  SAFE_CAST(NULLIF(TRIM(freight_value), '') AS NUMERIC) AS freight_value
FROM `tech-challenge-01-516921.bronze.order_items`;

CREATE OR REPLACE TABLE `tech-challenge-01-516921.silver.order_payments` AS
SELECT
  NULLIF(TRIM(order_id), '') AS order_id,
  SAFE_CAST(NULLIF(TRIM(payment_sequential), '') AS INT64) AS payment_sequential,
  LOWER(NULLIF(TRIM(payment_type), '')) AS payment_type,
  GREATEST(SAFE_CAST(NULLIF(TRIM(payment_installments), '') AS INT64), 1) AS payment_installments,
  SAFE_CAST(NULLIF(TRIM(payment_value), '') AS NUMERIC) AS payment_value
FROM `tech-challenge-01-516921.bronze.order_payments`;

-- Chave: review_id + order_id. Para 1 nota por pedido, filtre fl_ultima_do_pedido.
CREATE OR REPLACE TABLE `tech-challenge-01-516921.silver.order_reviews` AS
WITH tipada AS (
SELECT
  NULLIF(TRIM(review_id), '') AS review_id,
  NULLIF(TRIM(order_id), '') AS order_id,
  SAFE_CAST(NULLIF(TRIM(review_score), '') AS INT64) AS review_score,
  NULLIF(TRIM(review_comment_title), '') AS review_comment_title,
  NULLIF(TRIM(review_comment_message), '') AS review_comment_message,
  SAFE_CAST(NULLIF(TRIM(review_creation_date), '') AS TIMESTAMP) AS review_creation_date,
  SAFE_CAST(NULLIF(TRIM(review_answer_timestamp), '') AS TIMESTAMP) AS review_answer_timestamp
FROM `tech-challenge-01-516921.bronze.order_reviews`
)
SELECT
  *,
  ROW_NUMBER() OVER (
    PARTITION BY order_id ORDER BY review_answer_timestamp DESC, review_id) = 1 AS fl_ultima_do_pedido
FROM tipada;

-- Atraso compara só a data: o prazo estimado vem sempre com hora 00:00:00.
CREATE OR REPLACE TABLE `tech-challenge-01-516921.silver.orders` AS
WITH tipada AS (
SELECT
  NULLIF(TRIM(order_id), '') AS order_id,
  NULLIF(TRIM(customer_id), '') AS customer_id,
  LOWER(NULLIF(TRIM(order_status), '')) AS order_status,
  SAFE_CAST(NULLIF(TRIM(order_purchase_timestamp), '') AS TIMESTAMP) AS order_purchase_timestamp,
  SAFE_CAST(NULLIF(TRIM(order_approved_at), '') AS TIMESTAMP) AS order_approved_at,
  SAFE_CAST(NULLIF(TRIM(order_delivered_carrier_date), '') AS TIMESTAMP) AS order_delivered_carrier_date,
  SAFE_CAST(NULLIF(TRIM(order_delivered_customer_date), '') AS TIMESTAMP) AS order_delivered_customer_date,
  SAFE_CAST(NULLIF(TRIM(order_estimated_delivery_date), '') AS TIMESTAMP) AS order_estimated_delivery_date
FROM `tech-challenge-01-516921.bronze.orders`
)
SELECT
  *,
  DATE_TRUNC(DATE(order_purchase_timestamp), MONTH) AS mes_compra,
  DATE_DIFF(DATE(order_delivered_customer_date), DATE(order_purchase_timestamp), DAY) AS dias_compra_entrega,
  DATE_DIFF(DATE(order_delivered_customer_date), DATE(order_estimated_delivery_date), DAY) AS dias_vs_prazo,
  DATE(order_delivered_customer_date) > DATE(order_estimated_delivery_date) AS fl_atrasado,
  COALESCE(order_status = 'delivered', FALSE)
    AND order_delivered_customer_date IS NULL AS fl_entregue_sem_data,
  COALESCE(order_delivered_carrier_date < order_purchase_timestamp, FALSE)
    OR COALESCE(order_delivered_carrier_date < order_approved_at, FALSE)
    OR COALESCE(order_delivered_customer_date < order_delivered_carrier_date, FALSE) AS fl_datas_incoerentes
FROM tipada;

CREATE OR REPLACE TABLE `tech-challenge-01-516921.silver.product_category_name_translation` AS
SELECT
  NULLIF(TRIM(product_category_name), '') AS product_category_name,
  NULLIF(TRIM(product_category_name_english), '') AS product_category_name_english
FROM `tech-challenge-01-516921.bronze.product_category_name_translation`;

CREATE OR REPLACE TABLE `tech-challenge-01-516921.silver.products` AS
WITH tipada AS (
SELECT
  NULLIF(TRIM(product_id), '') AS product_id,
  NULLIF(TRIM(product_category_name), '') AS product_category_name,
  SAFE_CAST(NULLIF(TRIM(product_name_lenght), '') AS INT64) AS product_name_lenght,
  SAFE_CAST(NULLIF(TRIM(product_description_lenght), '') AS INT64) AS product_description_lenght,
  SAFE_CAST(NULLIF(TRIM(product_photos_qty), '') AS INT64) AS product_photos_qty,
  NULLIF(SAFE_CAST(NULLIF(TRIM(product_weight_g), '') AS INT64), 0) AS product_weight_g,
  SAFE_CAST(NULLIF(TRIM(product_length_cm), '') AS INT64) AS product_length_cm,
  SAFE_CAST(NULLIF(TRIM(product_height_cm), '') AS INT64) AS product_height_cm,
  SAFE_CAST(NULLIF(TRIM(product_width_cm), '') AS INT64) AS product_width_cm
FROM `tech-challenge-01-516921.bronze.products`
)
SELECT
  p.* REPLACE (COALESCE(p.product_category_name, 'sem_categoria') AS product_category_name),
  CASE
    WHEN p.product_category_name IS NULL THEN 'uncategorized'
    WHEN p.product_category_name = 'pc_gamer' THEN 'pc_gamer'
    WHEN p.product_category_name = 'portateis_cozinha_e_preparadores_de_alimentos'
      THEN 'portable_kitchen_food_preparers'
    ELSE t.product_category_name_english
  END AS product_category_name_english
FROM tipada AS p
LEFT JOIN `tech-challenge-01-516921.silver.product_category_name_translation` AS t
  ON t.product_category_name = p.product_category_name;
