-- Recriação inicial da camada Silver a partir da Bronze Olist.
-- Configure a localização do job no BigQuery como southamerica-east1.
-- SAFE_CAST preserva a execução diante de valores inválidos, convertendo-os em NULL.

CREATE SCHEMA IF NOT EXISTS `tech-challenge-01-516921.silver`
OPTIONS(location = 'southamerica-east1');

CREATE OR REPLACE TABLE
  `tech-challenge-01-516921.silver.orders` AS
SELECT
  -- IDs ficam como texto
  NULLIF(TRIM(order_id), '') AS order_id,
  NULLIF(TRIM(customer_id), '') AS customer_id,

  -- Limpeza e padronização de texto
  LOWER(NULLIF(TRIM(order_status), '')) AS order_status,

  -- Texto para data e hora
  SAFE_CAST(NULLIF(TRIM(order_purchase_timestamp), '') AS TIMESTAMP)
    AS order_purchase_timestamp,

  SAFE_CAST(NULLIF(TRIM(order_approved_at), '') AS TIMESTAMP)
    AS order_approved_at,

  SAFE_CAST(NULLIF(TRIM(order_delivered_carrier_date), '') AS TIMESTAMP)
    AS order_delivered_carrier_date,

  SAFE_CAST(NULLIF(TRIM(order_delivered_customer_date), '') AS TIMESTAMP)
    AS order_delivered_customer_date,

  SAFE_CAST(NULLIF(TRIM(order_estimated_delivery_date), '') AS TIMESTAMP)
    AS order_estimated_delivery_date

FROM `tech-challenge-01-516921.bronze.orders`;

CREATE OR REPLACE TABLE `tech-challenge-01-516921.silver.customers` AS
SELECT
  NULLIF(TRIM(customer_id), '') AS customer_id,
  NULLIF(TRIM(customer_unique_id), '') AS customer_unique_id,
  NULLIF(TRIM(customer_zip_code_prefix), '') AS customer_zip_code_prefix,
  NULLIF(TRIM(customer_city), '') AS customer_city,
  UPPER(NULLIF(TRIM(customer_state), '')) AS customer_state
FROM `tech-challenge-01-516921.bronze.customers`;

CREATE OR REPLACE TABLE `tech-challenge-01-516921.silver.geolocation` AS
SELECT
  NULLIF(TRIM(geolocation_zip_code_prefix), '') AS geolocation_zip_code_prefix,
  SAFE_CAST(NULLIF(TRIM(geolocation_lat), '') AS FLOAT64) AS geolocation_lat,
  SAFE_CAST(NULLIF(TRIM(geolocation_lng), '') AS FLOAT64) AS geolocation_lng,
  NULLIF(TRIM(geolocation_city), '') AS geolocation_city,
  UPPER(NULLIF(TRIM(geolocation_state), '')) AS geolocation_state
FROM `tech-challenge-01-516921.bronze.geolocation`;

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
  SAFE_CAST(NULLIF(TRIM(payment_installments), '') AS INT64) AS payment_installments,
  SAFE_CAST(NULLIF(TRIM(payment_value), '') AS NUMERIC) AS payment_value
FROM `tech-challenge-01-516921.bronze.order_payments`;

CREATE OR REPLACE TABLE `tech-challenge-01-516921.silver.order_reviews` AS
SELECT
  NULLIF(TRIM(review_id), '') AS review_id,
  NULLIF(TRIM(order_id), '') AS order_id,
  SAFE_CAST(NULLIF(TRIM(review_score), '') AS INT64) AS review_score,
  NULLIF(TRIM(review_comment_title), '') AS review_comment_title,
  NULLIF(TRIM(review_comment_message), '') AS review_comment_message,
  SAFE_CAST(NULLIF(TRIM(review_creation_date), '') AS TIMESTAMP) AS review_creation_date,
  SAFE_CAST(NULLIF(TRIM(review_answer_timestamp), '') AS TIMESTAMP) AS review_answer_timestamp
FROM `tech-challenge-01-516921.bronze.order_reviews`;

CREATE OR REPLACE TABLE `tech-challenge-01-516921.silver.orders` AS
SELECT
  NULLIF(TRIM(order_id), '') AS order_id,
  NULLIF(TRIM(customer_id), '') AS customer_id,
  LOWER(NULLIF(TRIM(order_status), '')) AS order_status,
  SAFE_CAST(NULLIF(TRIM(order_purchase_timestamp), '') AS TIMESTAMP) AS order_purchase_timestamp,
  SAFE_CAST(NULLIF(TRIM(order_approved_at), '') AS TIMESTAMP) AS order_approved_at,
  SAFE_CAST(NULLIF(TRIM(order_delivered_carrier_date), '') AS TIMESTAMP) AS order_delivered_carrier_date,
  SAFE_CAST(NULLIF(TRIM(order_delivered_customer_date), '') AS TIMESTAMP) AS order_delivered_customer_date,
  SAFE_CAST(NULLIF(TRIM(order_estimated_delivery_date), '') AS TIMESTAMP) AS order_estimated_delivery_date
FROM `tech-challenge-01-516921.bronze.orders`;

CREATE OR REPLACE TABLE `tech-challenge-01-516921.silver.product_category_name` AS
SELECT
  NULLIF(TRIM(product_category_name), '') AS product_category_name,
  NULLIF(TRIM(product_category_name_english), '') AS product_category_name_english
FROM `tech-challenge-01-516921.bronze.product_category_name`;

CREATE OR REPLACE TABLE `tech-challenge-01-516921.silver.product_category_name_translation` AS
SELECT
  NULLIF(TRIM(product_category_name), '') AS product_category_name,
  NULLIF(TRIM(product_category_name_english), '') AS product_category_name_english
FROM `tech-challenge-01-516921.bronze.product_category_name_translation`;

CREATE OR REPLACE TABLE `tech-challenge-01-516921.silver.products` AS
SELECT
  NULLIF(TRIM(product_id), '') AS product_id,
  NULLIF(TRIM(product_category_name), '') AS product_category_name,
  SAFE_CAST(NULLIF(TRIM(product_name_lenght), '') AS INT64) AS product_name_lenght,
  SAFE_CAST(NULLIF(TRIM(product_description_lenght), '') AS INT64) AS product_description_lenght,
  SAFE_CAST(NULLIF(TRIM(product_photos_qty), '') AS INT64) AS product_photos_qty,
  SAFE_CAST(NULLIF(TRIM(product_weight_g), '') AS INT64) AS product_weight_g,
  SAFE_CAST(NULLIF(TRIM(product_length_cm), '') AS INT64) AS product_length_cm,
  SAFE_CAST(NULLIF(TRIM(product_height_cm), '') AS INT64) AS product_height_cm,
  SAFE_CAST(NULLIF(TRIM(product_width_cm), '') AS INT64) AS product_width_cm
FROM `tech-challenge-01-516921.bronze.products`;

CREATE OR REPLACE TABLE `tech-challenge-01-516921.silver.sellers` AS
SELECT
  NULLIF(TRIM(seller_id), '') AS seller_id,
  NULLIF(TRIM(seller_zip_code_prefix), '') AS seller_zip_code_prefix,
  NULLIF(TRIM(seller_city), '') AS seller_city,
  UPPER(NULLIF(TRIM(seller_state), '')) AS seller_state
FROM `tech-challenge-01-516921.bronze.sellers`;
