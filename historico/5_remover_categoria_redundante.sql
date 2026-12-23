-- Correção pontual da camada Silver.
-- Remove somente a tabela Silver redundante product_category_name.
-- Preserva as tabelas Bronze e silver.product_category_name_translation.
-- Configure a localização do job no BigQuery como southamerica-east1.

DROP TABLE IF EXISTS `tech-challenge-01-516921.silver.product_category_name`;
