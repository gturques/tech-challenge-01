-- Criação das 9 tabelas da camada BRONZE, vazias. Rode antes de carregar os CSVs (passo a passo no README.md desta pasta).
-- Localização do job no BigQuery: southamerica-east1.
--
-- RECONSTRUÇÃO: escrito depois da carga original, a partir dos cabeçalhos dos CSVs da Olist e dos nomes de
-- tabela usados pela silver. Não é o procedimento que o grupo usou na primeira carga.
--
-- Todas as colunas são STRING: a bronze guarda o dado como veio, e a conversão de tipo é feita na silver.
-- CREATE TABLE IF NOT EXISTS: se a tabela já existe, nada muda. Este script não apaga dados.

CREATE SCHEMA IF NOT EXISTS `tech-challenge-01-516921.bronze`
OPTIONS(location = 'southamerica-east1');

-- Arquivo: olist_customers_dataset.csv
CREATE TABLE IF NOT EXISTS `tech-challenge-01-516921.bronze.customers` (
  customer_id STRING,
  customer_unique_id STRING,
  customer_zip_code_prefix STRING,
  customer_city STRING,
  customer_state STRING
);

-- Arquivo: olist_geolocation_dataset.csv
CREATE TABLE IF NOT EXISTS `tech-challenge-01-516921.bronze.geolocation` (
  geolocation_zip_code_prefix STRING,
  geolocation_lat STRING,
  geolocation_lng STRING,
  geolocation_city STRING,
  geolocation_state STRING
);

-- Arquivo: olist_order_items_dataset.csv
CREATE TABLE IF NOT EXISTS `tech-challenge-01-516921.bronze.order_items` (
  order_id STRING,
  order_item_id STRING,
  product_id STRING,
  seller_id STRING,
  shipping_limit_date STRING,
  price STRING,
  freight_value STRING
);

-- Arquivo: olist_order_payments_dataset.csv
CREATE TABLE IF NOT EXISTS `tech-challenge-01-516921.bronze.order_payments` (
  order_id STRING,
  payment_sequential STRING,
  payment_type STRING,
  payment_installments STRING,
  payment_value STRING
);

-- Arquivo: olist_order_reviews_dataset.csv
CREATE TABLE IF NOT EXISTS `tech-challenge-01-516921.bronze.order_reviews` (
  review_id STRING,
  order_id STRING,
  review_score STRING,
  review_comment_title STRING,
  review_comment_message STRING,
  review_creation_date STRING,
  review_answer_timestamp STRING
);

-- Arquivo: olist_orders_dataset.csv
CREATE TABLE IF NOT EXISTS `tech-challenge-01-516921.bronze.orders` (
  order_id STRING,
  customer_id STRING,
  order_status STRING,
  order_purchase_timestamp STRING,
  order_approved_at STRING,
  order_delivered_carrier_date STRING,
  order_delivered_customer_date STRING,
  order_estimated_delivery_date STRING
);

-- Arquivo: product_category_name_translation.csv
CREATE TABLE IF NOT EXISTS `tech-challenge-01-516921.bronze.product_category_name_translation` (
  product_category_name STRING,
  product_category_name_english STRING
);

-- Arquivo: olist_products_dataset.csv
CREATE TABLE IF NOT EXISTS `tech-challenge-01-516921.bronze.products` (
  product_id STRING,
  product_category_name STRING,
  product_name_lenght STRING,
  product_description_lenght STRING,
  product_photos_qty STRING,
  product_weight_g STRING,
  product_length_cm STRING,
  product_height_cm STRING,
  product_width_cm STRING
);

-- Arquivo: olist_sellers_dataset.csv
CREATE TABLE IF NOT EXISTS `tech-challenge-01-516921.bronze.sellers` (
  seller_id STRING,
  seller_zip_code_prefix STRING,
  seller_city STRING,
  seller_state STRING
);
