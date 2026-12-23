-- Validação consolidada das tabelas de categorias.
-- Configure a localização do job no BigQuery como southamerica-east1.
-- Retorna uma única linha com métricas, exemplos de diferenças e análise automática.

WITH
pt_en AS (
  SELECT product_category_name, product_category_name_english
  FROM `tech-challenge-01-516921.silver.product_category_name`
),
translation AS (
  SELECT product_category_name, product_category_name_english
  FROM `tech-challenge-01-516921.silver.product_category_name_translation`
),
pt_en_distinct AS (
  SELECT DISTINCT product_category_name, product_category_name_english FROM pt_en
),
translation_distinct AS (
  SELECT DISTINCT product_category_name, product_category_name_english FROM translation
),
only_pt_en AS (
  SELECT * FROM pt_en_distinct
  EXCEPT DISTINCT
  SELECT * FROM translation_distinct
),
only_translation AS (
  SELECT * FROM translation_distinct
  EXCEPT DISTINCT
  SELECT * FROM pt_en_distinct
),
pt_en_duplicate_names AS (
  SELECT product_category_name, COUNT(*) AS occurrences
  FROM pt_en
  GROUP BY product_category_name
  HAVING COUNT(*) > 1
),
translation_duplicate_names AS (
  SELECT product_category_name, COUNT(*) AS occurrences
  FROM translation
  GROUP BY product_category_name
  HAVING COUNT(*) > 1
),
metrics AS (
  SELECT
    (SELECT COUNT(*) FROM pt_en) AS linhas_product_category_name,
    (SELECT COUNT(*) FROM translation) AS linhas_translation,
    (SELECT COUNT(*) FROM pt_en_distinct) AS pares_distintos_product_category_name,
    (SELECT COUNT(*) FROM translation_distinct) AS pares_distintos_translation,
    (SELECT COUNT(*) FROM only_pt_en) AS pares_ausentes_na_translation,
    (SELECT COUNT(*) FROM only_translation) AS pares_ausentes_na_product_category_name,
    (SELECT COUNTIF(product_category_name IS NULL) FROM pt_en) AS pt_nulo_product_category_name,
    (SELECT COUNTIF(product_category_name_english IS NULL) FROM pt_en) AS en_nulo_product_category_name,
    (SELECT COUNTIF(product_category_name IS NULL) FROM translation) AS pt_nulo_translation,
    (SELECT COUNTIF(product_category_name_english IS NULL) FROM translation) AS en_nulo_translation,
    (SELECT COUNT(*) FROM pt_en_duplicate_names) AS nomes_pt_duplicados_product_category_name,
    (SELECT COUNT(*) FROM translation_duplicate_names) AS nomes_pt_duplicados_translation
)
SELECT
  *,
  pares_ausentes_na_translation + pares_ausentes_na_product_category_name AS total_pares_divergentes,
  ARRAY(
    SELECT AS STRUCT product_category_name, product_category_name_english
    FROM only_pt_en
    ORDER BY product_category_name
    LIMIT 20
  ) AS exemplos_so_em_product_category_name,
  ARRAY(
    SELECT AS STRUCT product_category_name, product_category_name_english
    FROM only_translation
    ORDER BY product_category_name
    LIMIT 20
  ) AS exemplos_so_em_translation,
  ARRAY(
    SELECT AS STRUCT 'product_category_name' AS tabela, product_category_name, occurrences
    FROM pt_en_duplicate_names
    UNION ALL
    SELECT AS STRUCT 'product_category_name_translation' AS tabela, product_category_name, occurrences
    FROM translation_duplicate_names
    ORDER BY tabela, product_category_name
    LIMIT 40
  ) AS exemplos_de_nomes_duplicados,
  CASE
    WHEN pares_ausentes_na_translation = 0
      AND pares_ausentes_na_product_category_name = 0
      AND linhas_product_category_name = linhas_translation
      AND nomes_pt_duplicados_product_category_name = 0
      AND nomes_pt_duplicados_translation = 0
      AND pt_nulo_product_category_name = 0
      AND en_nulo_product_category_name = 0
      AND pt_nulo_translation = 0
      AND en_nulo_translation = 0
      THEN 'As tabelas têm os mesmos pares, sem nomes repetidos ou nulos. Pode-se escolher uma como referência e documentar a outra como equivalente.'
    WHEN pares_ausentes_na_translation = 0
      AND pares_ausentes_na_product_category_name = 0
      THEN 'Os pares de categorias são equivalentes, mas há duplicidades, nulos ou diferença de contagem. Inspecione esses pontos antes de escolher a tabela de referência.'
    ELSE 'As tabelas têm diferenças de conteúdo. Revise os exemplos retornados e confirme a origem antes de escolher ou consolidar uma tabela.'
  END AS analise_sugerida
FROM metrics;
