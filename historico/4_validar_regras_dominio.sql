-- Validação consolidada de regras de domínio da Silver Olist.
-- Configure a localização do job no BigQuery como southamerica-east1.
-- Retorna uma linha por regra, com quantidade de violações e até cinco exemplos.
-- Regras são verificações; nenhuma linha é alterada ou removida.

WITH checks AS (
  SELECT
    'review_score' AS regra,
    'Nota preenchida deve estar entre 1 e 5.' AS criterio,
    COUNTIF(review_score IS NOT NULL AND review_score NOT BETWEEN 1 AND 5) AS ocorrencias,
    ARRAY(
      SELECT TO_JSON_STRING(STRUCT(review_id, order_id, review_score))
      FROM `tech-challenge-01-516921.silver.order_reviews`
      WHERE review_score IS NOT NULL AND review_score NOT BETWEEN 1 AND 5
      LIMIT 5
    ) AS exemplos
  FROM `tech-challenge-01-516921.silver.order_reviews`

  UNION ALL
  SELECT 'order_items.price', 'Preço preenchido deve ser maior ou igual a zero.',
    COUNTIF(price < 0),
    ARRAY(SELECT TO_JSON_STRING(STRUCT(order_id, order_item_id, price))
      FROM `tech-challenge-01-516921.silver.order_items` WHERE price < 0 LIMIT 5)
  FROM `tech-challenge-01-516921.silver.order_items`

  UNION ALL
  SELECT 'order_items.freight_value', 'Frete preenchido deve ser maior ou igual a zero.',
    COUNTIF(freight_value < 0),
    ARRAY(SELECT TO_JSON_STRING(STRUCT(order_id, order_item_id, freight_value))
      FROM `tech-challenge-01-516921.silver.order_items` WHERE freight_value < 0 LIMIT 5)
  FROM `tech-challenge-01-516921.silver.order_items`

  UNION ALL
  SELECT 'order_payments.payment_value', 'Valor de pagamento preenchido deve ser maior ou igual a zero.',
    COUNTIF(payment_value < 0),
    ARRAY(SELECT TO_JSON_STRING(STRUCT(order_id, payment_sequential, payment_value))
      FROM `tech-challenge-01-516921.silver.order_payments` WHERE payment_value < 0 LIMIT 5)
  FROM `tech-challenge-01-516921.silver.order_payments`

  UNION ALL
  SELECT 'order_payments.payment_installments', 'Parcelas preenchidas devem ser maiores que zero.',
    COUNTIF(payment_installments IS NOT NULL AND payment_installments <= 0),
    ARRAY(SELECT TO_JSON_STRING(STRUCT(order_id, payment_installments))
      FROM `tech-challenge-01-516921.silver.order_payments`
      WHERE payment_installments IS NOT NULL AND payment_installments <= 0 LIMIT 5)
  FROM `tech-challenge-01-516921.silver.order_payments`

  UNION ALL
  SELECT 'order_payments.payment_sequential', 'Sequência preenchida deve ser maior que zero.',
    COUNTIF(payment_sequential IS NOT NULL AND payment_sequential <= 0),
    ARRAY(SELECT TO_JSON_STRING(STRUCT(order_id, payment_sequential))
      FROM `tech-challenge-01-516921.silver.order_payments`
      WHERE payment_sequential IS NOT NULL AND payment_sequential <= 0 LIMIT 5)
  FROM `tech-challenge-01-516921.silver.order_payments`

  UNION ALL
  SELECT 'geolocation.latitude', 'Latitude deve estar entre -90 e 90.',
    COUNTIF(geolocation_lat IS NOT NULL AND (geolocation_lat < -90 OR geolocation_lat > 90)),
    ARRAY(SELECT TO_JSON_STRING(STRUCT(geolocation_zip_code_prefix, geolocation_lat, geolocation_lng))
      FROM `tech-challenge-01-516921.silver.geolocation`
      WHERE geolocation_lat IS NOT NULL AND (geolocation_lat < -90 OR geolocation_lat > 90) LIMIT 5)
  FROM `tech-challenge-01-516921.silver.geolocation`

  UNION ALL
  SELECT 'geolocation.longitude', 'Longitude deve estar entre -180 e 180.',
    COUNTIF(geolocation_lng IS NOT NULL AND (geolocation_lng < -180 OR geolocation_lng > 180)),
    ARRAY(SELECT TO_JSON_STRING(STRUCT(geolocation_zip_code_prefix, geolocation_lat, geolocation_lng))
      FROM `tech-challenge-01-516921.silver.geolocation`
      WHERE geolocation_lng IS NOT NULL AND (geolocation_lng < -180 OR geolocation_lng > 180) LIMIT 5)
  FROM `tech-challenge-01-516921.silver.geolocation`

  UNION ALL
  SELECT 'products.contagens_medidas', 'Comprimentos, quantidade de fotos, peso e dimensões preenchidos devem ser não negativos.',
    COUNTIF(product_name_lenght < 0 OR product_description_lenght < 0 OR product_photos_qty < 0
      OR product_weight_g < 0 OR product_length_cm < 0 OR product_height_cm < 0 OR product_width_cm < 0),
    ARRAY(SELECT TO_JSON_STRING(STRUCT(product_id, product_name_lenght, product_description_lenght,
        product_photos_qty, product_weight_g, product_length_cm, product_height_cm, product_width_cm))
      FROM `tech-challenge-01-516921.silver.products`
      WHERE product_name_lenght < 0 OR product_description_lenght < 0 OR product_photos_qty < 0
        OR product_weight_g < 0 OR product_length_cm < 0 OR product_height_cm < 0 OR product_width_cm < 0
      LIMIT 5)
  FROM `tech-challenge-01-516921.silver.products`

  UNION ALL
  SELECT 'orders.order_status', 'Status deve pertencer ao domínio conhecido do dataset Olist.',
    COUNTIF(order_status IS NOT NULL AND order_status NOT IN
      ('created', 'approved', 'invoiced', 'processing', 'shipped', 'delivered', 'unavailable', 'canceled')),
    ARRAY(SELECT TO_JSON_STRING(STRUCT(order_id, order_status))
      FROM `tech-challenge-01-516921.silver.orders`
      WHERE order_status IS NOT NULL AND order_status NOT IN
        ('created', 'approved', 'invoiced', 'processing', 'shipped', 'delivered', 'unavailable', 'canceled')
      LIMIT 5)
  FROM `tech-challenge-01-516921.silver.orders`

  UNION ALL
  SELECT 'order_payments.payment_type', 'Tipo deve pertencer ao domínio conhecido do dataset Olist.',
    COUNTIF(payment_type IS NOT NULL AND payment_type NOT IN
      ('credit_card', 'boleto', 'voucher', 'debit_card', 'not_defined')),
    ARRAY(SELECT TO_JSON_STRING(STRUCT(order_id, payment_type))
      FROM `tech-challenge-01-516921.silver.order_payments`
      WHERE payment_type IS NOT NULL AND payment_type NOT IN
        ('credit_card', 'boleto', 'voucher', 'debit_card', 'not_defined')
      LIMIT 5)
  FROM `tech-challenge-01-516921.silver.order_payments`

  UNION ALL
  SELECT 'customers.customer_state', 'UF deve ser uma das 27 siglas brasileiras.',
    COUNTIF(customer_state IS NOT NULL AND customer_state NOT IN
      ('AC','AL','AM','AP','BA','CE','DF','ES','GO','MA','MG','MS','MT','PA','PB','PE','PI','PR','RJ','RN','RO','RR','RS','SC','SE','SP','TO')),
    ARRAY(SELECT TO_JSON_STRING(STRUCT(customer_id, customer_state))
      FROM `tech-challenge-01-516921.silver.customers`
      WHERE customer_state IS NOT NULL AND customer_state NOT IN
        ('AC','AL','AM','AP','BA','CE','DF','ES','GO','MA','MG','MS','MT','PA','PB','PE','PI','PR','RJ','RN','RO','RR','RS','SC','SE','SP','TO')
      LIMIT 5)
  FROM `tech-challenge-01-516921.silver.customers`

  UNION ALL
  SELECT 'sellers.seller_state', 'UF deve ser uma das 27 siglas brasileiras.',
    COUNTIF(seller_state IS NOT NULL AND seller_state NOT IN
      ('AC','AL','AM','AP','BA','CE','DF','ES','GO','MA','MG','MS','MT','PA','PB','PE','PI','PR','RJ','RN','RO','RR','RS','SC','SE','SP','TO')),
    ARRAY(SELECT TO_JSON_STRING(STRUCT(seller_id, seller_state))
      FROM `tech-challenge-01-516921.silver.sellers`
      WHERE seller_state IS NOT NULL AND seller_state NOT IN
        ('AC','AL','AM','AP','BA','CE','DF','ES','GO','MA','MG','MS','MT','PA','PB','PE','PI','PR','RJ','RN','RO','RR','RS','SC','SE','SP','TO')
      LIMIT 5)
  FROM `tech-challenge-01-516921.silver.sellers`

  UNION ALL
  SELECT 'geolocation.geolocation_state', 'UF deve ser uma das 27 siglas brasileiras.',
    COUNTIF(geolocation_state IS NOT NULL AND geolocation_state NOT IN
      ('AC','AL','AM','AP','BA','CE','DF','ES','GO','MA','MG','MS','MT','PA','PB','PE','PI','PR','RJ','RN','RO','RR','RS','SC','SE','SP','TO')),
    ARRAY(SELECT TO_JSON_STRING(STRUCT(geolocation_zip_code_prefix, geolocation_state))
      FROM `tech-challenge-01-516921.silver.geolocation`
      WHERE geolocation_state IS NOT NULL AND geolocation_state NOT IN
        ('AC','AL','AM','AP','BA','CE','DF','ES','GO','MA','MG','MS','MT','PA','PB','PE','PI','PR','RJ','RN','RO','RR','RS','SC','SE','SP','TO')
      LIMIT 5)
  FROM `tech-challenge-01-516921.silver.geolocation`

  UNION ALL
  SELECT 'orders.date_order_approved', 'Alerta: aprovação não deve anteceder a compra quando ambas as datas existem.',
    COUNTIF(order_approved_at < order_purchase_timestamp),
    ARRAY(SELECT TO_JSON_STRING(STRUCT(order_id, order_purchase_timestamp, order_approved_at))
      FROM `tech-challenge-01-516921.silver.orders`
      WHERE order_approved_at < order_purchase_timestamp LIMIT 5)
  FROM `tech-challenge-01-516921.silver.orders`

  UNION ALL
  SELECT 'orders.date_delivery_before_purchase', 'Alerta: entrega ao cliente não deve anteceder a compra quando ambas as datas existem.',
    COUNTIF(order_delivered_customer_date < order_purchase_timestamp),
    ARRAY(SELECT TO_JSON_STRING(STRUCT(order_id, order_purchase_timestamp, order_delivered_customer_date))
      FROM `tech-challenge-01-516921.silver.orders`
      WHERE order_delivered_customer_date < order_purchase_timestamp LIMIT 5)
  FROM `tech-challenge-01-516921.silver.orders`
)
SELECT
  regra,
  criterio,
  ocorrencias,
  IF(ocorrencias = 0, 'OK', 'REVISAR') AS resultado,
  exemplos
FROM checks
ORDER BY IF(ocorrencias = 0, 1, 0), regra;
