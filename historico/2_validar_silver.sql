-- Validações iniciais da camada Silver Olist.
-- Configure a localização do job no BigQuery como southamerica-east1.
-- Consultas somente leitura: executam-se em sequência e retornam resultados separados.

-- 1) Comparação de quantidade de linhas entre Bronze e Silver.
SELECT 'customers' AS tabela,
  (SELECT COUNT(*) FROM `tech-challenge-01-516921.bronze.customers`) AS linhas_bronze,
  (SELECT COUNT(*) FROM `tech-challenge-01-516921.silver.customers`) AS linhas_silver
UNION ALL SELECT 'geolocation',
  (SELECT COUNT(*) FROM `tech-challenge-01-516921.bronze.geolocation`),
  (SELECT COUNT(*) FROM `tech-challenge-01-516921.silver.geolocation`)
UNION ALL SELECT 'order_items',
  (SELECT COUNT(*) FROM `tech-challenge-01-516921.bronze.order_items`),
  (SELECT COUNT(*) FROM `tech-challenge-01-516921.silver.order_items`)
UNION ALL SELECT 'order_payments',
  (SELECT COUNT(*) FROM `tech-challenge-01-516921.bronze.order_payments`),
  (SELECT COUNT(*) FROM `tech-challenge-01-516921.silver.order_payments`)
UNION ALL SELECT 'order_reviews',
  (SELECT COUNT(*) FROM `tech-challenge-01-516921.bronze.order_reviews`),
  (SELECT COUNT(*) FROM `tech-challenge-01-516921.silver.order_reviews`)
UNION ALL SELECT 'orders',
  (SELECT COUNT(*) FROM `tech-challenge-01-516921.bronze.orders`),
  (SELECT COUNT(*) FROM `tech-challenge-01-516921.silver.orders`)
UNION ALL SELECT 'product_category_name',
  (SELECT COUNT(*) FROM `tech-challenge-01-516921.bronze.product_category_name`),
  (SELECT COUNT(*) FROM `tech-challenge-01-516921.silver.product_category_name`)
UNION ALL SELECT 'product_category_name_translation',
  (SELECT COUNT(*) FROM `tech-challenge-01-516921.bronze.product_category_name_translation`),
  (SELECT COUNT(*) FROM `tech-challenge-01-516921.silver.product_category_name_translation`)
UNION ALL SELECT 'products',
  (SELECT COUNT(*) FROM `tech-challenge-01-516921.bronze.products`),
  (SELECT COUNT(*) FROM `tech-challenge-01-516921.silver.products`)
UNION ALL SELECT 'sellers',
  (SELECT COUNT(*) FROM `tech-challenge-01-516921.bronze.sellers`),
  (SELECT COUNT(*) FROM `tech-challenge-01-516921.silver.sellers`)
ORDER BY tabela;

-- 2) Campos de chave vazios ou nulos na Silver.
SELECT 'customers.customer_id' AS campo, COUNTIF(customer_id IS NULL) AS nulos
FROM `tech-challenge-01-516921.silver.customers`
UNION ALL SELECT 'geolocation.geolocation_zip_code_prefix', COUNTIF(geolocation_zip_code_prefix IS NULL)
FROM `tech-challenge-01-516921.silver.geolocation`
UNION ALL SELECT 'order_items.order_id', COUNTIF(order_id IS NULL)
FROM `tech-challenge-01-516921.silver.order_items`
UNION ALL SELECT 'order_items.order_item_id', COUNTIF(order_item_id IS NULL)
FROM `tech-challenge-01-516921.silver.order_items`
UNION ALL SELECT 'order_payments.order_id', COUNTIF(order_id IS NULL)
FROM `tech-challenge-01-516921.silver.order_payments`
UNION ALL SELECT 'order_reviews.review_id', COUNTIF(review_id IS NULL)
FROM `tech-challenge-01-516921.silver.order_reviews`
UNION ALL SELECT 'orders.order_id', COUNTIF(order_id IS NULL)
FROM `tech-challenge-01-516921.silver.orders`
UNION ALL SELECT 'products.product_id', COUNTIF(product_id IS NULL)
FROM `tech-challenge-01-516921.silver.products`
UNION ALL SELECT 'sellers.seller_id', COUNTIF(seller_id IS NULL)
FROM `tech-challenge-01-516921.silver.sellers`
ORDER BY campo;

-- 3) Possíveis falhas de conversão.
-- Testa diretamente os valores bronze com as mesmas regras de conversão da Silver.
SELECT 'geolocation.latitude' AS campo,
  COUNTIF(NULLIF(TRIM(geolocation_lat), '') IS NOT NULL AND SAFE_CAST(TRIM(geolocation_lat) AS FLOAT64) IS NULL) AS conversoes_falhas
FROM `tech-challenge-01-516921.bronze.geolocation`
UNION ALL SELECT 'geolocation.longitude',
  COUNTIF(NULLIF(TRIM(geolocation_lng), '') IS NOT NULL AND SAFE_CAST(TRIM(geolocation_lng) AS FLOAT64) IS NULL)
FROM `tech-challenge-01-516921.bronze.geolocation`
UNION ALL SELECT 'order_items.order_item_id',
  COUNTIF(NULLIF(TRIM(order_item_id), '') IS NOT NULL AND SAFE_CAST(TRIM(order_item_id) AS INT64) IS NULL)
FROM `tech-challenge-01-516921.bronze.order_items`
UNION ALL SELECT 'order_items.shipping_limit_date',
  COUNTIF(NULLIF(TRIM(shipping_limit_date), '') IS NOT NULL AND SAFE_CAST(TRIM(shipping_limit_date) AS TIMESTAMP) IS NULL)
FROM `tech-challenge-01-516921.bronze.order_items`
UNION ALL SELECT 'order_items.price',
  COUNTIF(NULLIF(TRIM(price), '') IS NOT NULL AND SAFE_CAST(TRIM(price) AS NUMERIC) IS NULL)
FROM `tech-challenge-01-516921.bronze.order_items`
UNION ALL SELECT 'order_items.freight_value',
  COUNTIF(NULLIF(TRIM(freight_value), '') IS NOT NULL AND SAFE_CAST(TRIM(freight_value) AS NUMERIC) IS NULL)
FROM `tech-challenge-01-516921.bronze.order_items`
UNION ALL SELECT 'order_payments.payment_sequential',
  COUNTIF(NULLIF(TRIM(payment_sequential), '') IS NOT NULL AND SAFE_CAST(TRIM(payment_sequential) AS INT64) IS NULL)
FROM `tech-challenge-01-516921.bronze.order_payments`
UNION ALL SELECT 'order_payments.payment_installments',
  COUNTIF(NULLIF(TRIM(payment_installments), '') IS NOT NULL AND SAFE_CAST(TRIM(payment_installments) AS INT64) IS NULL)
FROM `tech-challenge-01-516921.bronze.order_payments`
UNION ALL SELECT 'order_payments.payment_value',
  COUNTIF(NULLIF(TRIM(payment_value), '') IS NOT NULL AND SAFE_CAST(TRIM(payment_value) AS NUMERIC) IS NULL)
FROM `tech-challenge-01-516921.bronze.order_payments`
UNION ALL SELECT 'order_reviews.review_score',
  COUNTIF(NULLIF(TRIM(review_score), '') IS NOT NULL AND SAFE_CAST(TRIM(review_score) AS INT64) IS NULL)
FROM `tech-challenge-01-516921.bronze.order_reviews`
UNION ALL SELECT 'order_reviews.review_creation_date',
  COUNTIF(NULLIF(TRIM(review_creation_date), '') IS NOT NULL AND SAFE_CAST(TRIM(review_creation_date) AS TIMESTAMP) IS NULL)
FROM `tech-challenge-01-516921.bronze.order_reviews`
UNION ALL SELECT 'order_reviews.review_answer_timestamp',
  COUNTIF(NULLIF(TRIM(review_answer_timestamp), '') IS NOT NULL AND SAFE_CAST(TRIM(review_answer_timestamp) AS TIMESTAMP) IS NULL)
FROM `tech-challenge-01-516921.bronze.order_reviews`
UNION ALL SELECT 'orders.order_purchase_timestamp',
  COUNTIF(NULLIF(TRIM(order_purchase_timestamp), '') IS NOT NULL AND SAFE_CAST(TRIM(order_purchase_timestamp) AS TIMESTAMP) IS NULL)
FROM `tech-challenge-01-516921.bronze.orders`
UNION ALL SELECT 'orders.order_approved_at',
  COUNTIF(NULLIF(TRIM(order_approved_at), '') IS NOT NULL AND SAFE_CAST(TRIM(order_approved_at) AS TIMESTAMP) IS NULL)
FROM `tech-challenge-01-516921.bronze.orders`
UNION ALL SELECT 'orders.order_delivered_carrier_date',
  COUNTIF(NULLIF(TRIM(order_delivered_carrier_date), '') IS NOT NULL AND SAFE_CAST(TRIM(order_delivered_carrier_date) AS TIMESTAMP) IS NULL)
FROM `tech-challenge-01-516921.bronze.orders`
UNION ALL SELECT 'orders.order_delivered_customer_date',
  COUNTIF(NULLIF(TRIM(order_delivered_customer_date), '') IS NOT NULL AND SAFE_CAST(TRIM(order_delivered_customer_date) AS TIMESTAMP) IS NULL)
FROM `tech-challenge-01-516921.bronze.orders`
UNION ALL SELECT 'orders.order_estimated_delivery_date',
  COUNTIF(NULLIF(TRIM(order_estimated_delivery_date), '') IS NOT NULL AND SAFE_CAST(TRIM(order_estimated_delivery_date) AS TIMESTAMP) IS NULL)
FROM `tech-challenge-01-516921.bronze.orders`
UNION ALL SELECT 'products.product_name_lenght',
  COUNTIF(NULLIF(TRIM(product_name_lenght), '') IS NOT NULL AND SAFE_CAST(TRIM(product_name_lenght) AS INT64) IS NULL)
FROM `tech-challenge-01-516921.bronze.products`
UNION ALL SELECT 'products.product_description_lenght',
  COUNTIF(NULLIF(TRIM(product_description_lenght), '') IS NOT NULL AND SAFE_CAST(TRIM(product_description_lenght) AS INT64) IS NULL)
FROM `tech-challenge-01-516921.bronze.products`
UNION ALL SELECT 'products.product_photos_qty',
  COUNTIF(NULLIF(TRIM(product_photos_qty), '') IS NOT NULL AND SAFE_CAST(TRIM(product_photos_qty) AS INT64) IS NULL)
FROM `tech-challenge-01-516921.bronze.products`
UNION ALL SELECT 'products.product_weight_g',
  COUNTIF(NULLIF(TRIM(product_weight_g), '') IS NOT NULL AND SAFE_CAST(TRIM(product_weight_g) AS INT64) IS NULL)
FROM `tech-challenge-01-516921.bronze.products`
UNION ALL SELECT 'products.product_length_cm',
  COUNTIF(NULLIF(TRIM(product_length_cm), '') IS NOT NULL AND SAFE_CAST(TRIM(product_length_cm) AS INT64) IS NULL)
FROM `tech-challenge-01-516921.bronze.products`
UNION ALL SELECT 'products.product_height_cm',
  COUNTIF(NULLIF(TRIM(product_height_cm), '') IS NOT NULL AND SAFE_CAST(TRIM(product_height_cm) AS INT64) IS NULL)
FROM `tech-challenge-01-516921.bronze.products`
UNION ALL SELECT 'products.product_width_cm',
  COUNTIF(NULLIF(TRIM(product_width_cm), '') IS NOT NULL AND SAFE_CAST(TRIM(product_width_cm) AS INT64) IS NULL)
FROM `tech-challenge-01-516921.bronze.products`
ORDER BY campo;

-- 4) Duplicidades em chaves candidatas. Resultados esperados: zero linhas.
SELECT order_id, order_item_id, COUNT(*) AS ocorrencias
FROM `tech-challenge-01-516921.silver.order_items`
GROUP BY order_id, order_item_id
HAVING COUNT(*) > 1
ORDER BY ocorrencias DESC;

SELECT order_id, payment_sequential, COUNT(*) AS ocorrencias
FROM `tech-challenge-01-516921.silver.order_payments`
GROUP BY order_id, payment_sequential
HAVING COUNT(*) > 1
ORDER BY ocorrencias DESC;

SELECT review_id, COUNT(*) AS ocorrencias
FROM `tech-challenge-01-516921.silver.order_reviews`
GROUP BY review_id
HAVING COUNT(*) > 1
ORDER BY ocorrencias DESC;

SELECT order_id, COUNT(*) AS ocorrencias
FROM `tech-challenge-01-516921.silver.orders`
GROUP BY order_id
HAVING COUNT(*) > 1
ORDER BY ocorrencias DESC;

SELECT product_id, COUNT(*) AS ocorrencias
FROM `tech-challenge-01-516921.silver.products`
GROUP BY product_id
HAVING COUNT(*) > 1
ORDER BY ocorrencias DESC;

SELECT seller_id, COUNT(*) AS ocorrencias
FROM `tech-challenge-01-516921.silver.sellers`
GROUP BY seller_id
HAVING COUNT(*) > 1
ORDER BY ocorrencias DESC;
