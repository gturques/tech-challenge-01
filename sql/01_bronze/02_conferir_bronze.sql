-- Confere a carga da BRONZE: linhas de cada tabela x linhas do CSV original. Somente leitura.
-- Localização do job no BigQuery: southamerica-east1. Todas as linhas devem vir com status OK.
-- Os valores esperados foram contados nos arquivos da Olist, sem o cabeçalho.

WITH contagem AS (
  SELECT 'customers' AS tabela, 99441 AS esperado, (SELECT COUNT(*) FROM `tech-challenge-01-516921.bronze.customers`) AS encontrado
  UNION ALL
  SELECT 'geolocation', 1000163, (SELECT COUNT(*) FROM `tech-challenge-01-516921.bronze.geolocation`)
  UNION ALL
  SELECT 'order_items', 112650, (SELECT COUNT(*) FROM `tech-challenge-01-516921.bronze.order_items`)
  UNION ALL
  SELECT 'order_payments', 103886, (SELECT COUNT(*) FROM `tech-challenge-01-516921.bronze.order_payments`)
  UNION ALL
  SELECT 'order_reviews', 99224, (SELECT COUNT(*) FROM `tech-challenge-01-516921.bronze.order_reviews`)
  UNION ALL
  SELECT 'orders', 99441, (SELECT COUNT(*) FROM `tech-challenge-01-516921.bronze.orders`)
  UNION ALL
  SELECT 'product_category_name_translation', 71, (SELECT COUNT(*) FROM `tech-challenge-01-516921.bronze.product_category_name_translation`)
  UNION ALL
  SELECT 'products', 32951, (SELECT COUNT(*) FROM `tech-challenge-01-516921.bronze.products`)
  UNION ALL
  SELECT 'sellers', 3095, (SELECT COUNT(*) FROM `tech-challenge-01-516921.bronze.sellers`)
)
SELECT IF(esperado = encontrado, 'OK', 'ERRO') AS status, tabela, esperado, encontrado
FROM contagem
ORDER BY status, tabela;
