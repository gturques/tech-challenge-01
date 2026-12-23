-- Conferências da camada GOLD em UM resultado só. Rode depois de 01_criar_gold.sql.
-- Localização do job no BigQuery: southamerica-east1. Somente leitura: não altera nada.
--
-- COMO LER
--   * A primeira linha é o veredito: "GOLD APROVADA" ou quantas conferências falharam.
--   * Erros aparecem logo abaixo dela. OK = esperado e encontrado iguais.
--   * INFO são números para você conhecer e comparar. Não têm certo ou errado.

WITH conferencias AS (
  SELECT '1. Linhas' AS grupo, 'fato_pedidos = silver.orders' AS conferencia,
    CAST((SELECT COUNT(*) FROM `tech-challenge-01-516921.silver.orders`) AS NUMERIC) AS esperado,
    CAST((SELECT COUNT(*) FROM `tech-challenge-01-516921.gold.fato_pedidos`) AS NUMERIC) AS encontrado
  UNION ALL
  SELECT '1. Linhas', 'fato_itens = silver.order_items',
    CAST((SELECT COUNT(*) FROM `tech-challenge-01-516921.silver.order_items`) AS NUMERIC),
    CAST((SELECT COUNT(*) FROM `tech-challenge-01-516921.gold.fato_itens`) AS NUMERIC)
  UNION ALL
  SELECT '1. Linhas', 'segmentacao_clientes = clientes com venda válida',
    CAST((SELECT COUNT(DISTINCT customer_unique_id) FROM `tech-challenge-01-516921.gold.fato_pedidos` WHERE fl_venda_valida) AS NUMERIC),
    CAST((SELECT COUNT(*) FROM `tech-challenge-01-516921.gold.segmentacao_clientes`) AS NUMERIC)
  UNION ALL
  SELECT '2. Chave repetida ou nula', 'fato_pedidos (order_id)',
    CAST(0 AS NUMERIC),
    CAST((SELECT COUNT(*) FROM `tech-challenge-01-516921.gold.fato_pedidos`)
      - (SELECT COUNT(*) FROM (SELECT DISTINCT order_id FROM `tech-challenge-01-516921.gold.fato_pedidos` WHERE order_id IS NOT NULL)) AS NUMERIC)
  UNION ALL
  SELECT '2. Chave repetida ou nula', 'fato_itens (order_id + order_item_id)',
    CAST(0 AS NUMERIC),
    CAST((SELECT COUNT(*) FROM `tech-challenge-01-516921.gold.fato_itens`)
      - (SELECT COUNT(*) FROM (SELECT DISTINCT order_id, order_item_id FROM `tech-challenge-01-516921.gold.fato_itens` WHERE order_id IS NOT NULL AND order_item_id IS NOT NULL)) AS NUMERIC)
  UNION ALL
  SELECT '2. Chave repetida ou nula', 'resumo_mensal (mes_compra)',
    CAST(0 AS NUMERIC),
    CAST((SELECT COUNT(*) FROM `tech-challenge-01-516921.gold.resumo_mensal`)
      - (SELECT COUNT(*) FROM (SELECT DISTINCT mes_compra FROM `tech-challenge-01-516921.gold.resumo_mensal` WHERE mes_compra IS NOT NULL)) AS NUMERIC)
  UNION ALL
  SELECT '2. Chave repetida ou nula', 'resumo_uf (uf_cliente)',
    CAST(0 AS NUMERIC),
    CAST((SELECT COUNT(*) FROM `tech-challenge-01-516921.gold.resumo_uf`)
      - (SELECT COUNT(*) FROM (SELECT DISTINCT uf_cliente FROM `tech-challenge-01-516921.gold.resumo_uf` WHERE uf_cliente IS NOT NULL)) AS NUMERIC)
  UNION ALL
  SELECT '2. Chave repetida ou nula', 'resumo_categoria (categoria)',
    CAST(0 AS NUMERIC),
    CAST((SELECT COUNT(*) FROM `tech-challenge-01-516921.gold.resumo_categoria`)
      - (SELECT COUNT(*) FROM (SELECT DISTINCT categoria FROM `tech-challenge-01-516921.gold.resumo_categoria` WHERE categoria IS NOT NULL)) AS NUMERIC)
  UNION ALL
  SELECT '2. Chave repetida ou nula', 'resumo_vendedor (seller_id)',
    CAST(0 AS NUMERIC),
    CAST((SELECT COUNT(*) FROM `tech-challenge-01-516921.gold.resumo_vendedor`)
      - (SELECT COUNT(*) FROM (SELECT DISTINCT seller_id FROM `tech-challenge-01-516921.gold.resumo_vendedor` WHERE seller_id IS NOT NULL)) AS NUMERIC)
  UNION ALL
  SELECT '2. Chave repetida ou nula', 'resumo_rota (uf_vendedor + uf_cliente)',
    CAST(0 AS NUMERIC),
    CAST((SELECT COUNT(*) FROM `tech-challenge-01-516921.gold.resumo_rota`)
      - (SELECT COUNT(*) FROM (SELECT DISTINCT uf_vendedor, uf_cliente FROM `tech-challenge-01-516921.gold.resumo_rota` WHERE uf_vendedor IS NOT NULL AND uf_cliente IS NOT NULL)) AS NUMERIC)
  UNION ALL
  SELECT '2. Chave repetida ou nula', 'resumo_pagamento (meio_pagamento + faixa_parcelas)',
    CAST(0 AS NUMERIC),
    CAST((SELECT COUNT(*) FROM `tech-challenge-01-516921.gold.resumo_pagamento`)
      - (SELECT COUNT(*) FROM (SELECT DISTINCT meio_pagamento, faixa_parcelas FROM `tech-challenge-01-516921.gold.resumo_pagamento` WHERE meio_pagamento IS NOT NULL AND faixa_parcelas IS NOT NULL)) AS NUMERIC)
  UNION ALL
  SELECT '2. Chave repetida ou nula', 'resumo_atraso_nota (faixa_entrega)',
    CAST(0 AS NUMERIC),
    CAST((SELECT COUNT(*) FROM `tech-challenge-01-516921.gold.resumo_atraso_nota`)
      - (SELECT COUNT(*) FROM (SELECT DISTINCT faixa_entrega FROM `tech-challenge-01-516921.gold.resumo_atraso_nota` WHERE faixa_entrega IS NOT NULL)) AS NUMERIC)
  UNION ALL
  SELECT '2. Chave repetida ou nula', 'segmentacao_clientes (customer_unique_id)',
    CAST(0 AS NUMERIC),
    CAST((SELECT COUNT(*) FROM `tech-challenge-01-516921.gold.segmentacao_clientes`)
      - (SELECT COUNT(*) FROM (SELECT DISTINCT customer_unique_id FROM `tech-challenge-01-516921.gold.segmentacao_clientes` WHERE customer_unique_id IS NOT NULL)) AS NUMERIC)
  UNION ALL
  SELECT '2. Chave repetida ou nula', 'retencao_clientes (mes_inicio_retencao + mes_desde_primeira)',
    CAST(0 AS NUMERIC),
    CAST((SELECT COUNT(*) FROM `tech-challenge-01-516921.gold.retencao_clientes`)
      - (SELECT COUNT(*) FROM (SELECT DISTINCT mes_inicio_retencao, mes_desde_primeira FROM `tech-challenge-01-516921.gold.retencao_clientes` WHERE mes_inicio_retencao IS NOT NULL AND mes_desde_primeira IS NOT NULL)) AS NUMERIC)
  UNION ALL
  SELECT '3. Valores (R$)', 'produtos: fato_pedidos = silver',
    CAST((SELECT SUM(price) FROM `tech-challenge-01-516921.silver.order_items`) AS NUMERIC),
    CAST((SELECT SUM(valor_produtos) FROM `tech-challenge-01-516921.gold.fato_pedidos`) AS NUMERIC)
  UNION ALL
  SELECT '3. Valores (R$)', 'frete: fato_pedidos = silver',
    CAST((SELECT SUM(freight_value) FROM `tech-challenge-01-516921.silver.order_items`) AS NUMERIC),
    CAST((SELECT SUM(valor_frete) FROM `tech-challenge-01-516921.gold.fato_pedidos`) AS NUMERIC)
  UNION ALL
  SELECT '3. Valores (R$)', 'pagamentos: fato_pedidos = silver',
    CAST((SELECT SUM(payment_value) FROM `tech-challenge-01-516921.silver.order_payments`) AS NUMERIC),
    CAST((SELECT SUM(valor_pago) FROM `tech-challenge-01-516921.gold.fato_pedidos`) AS NUMERIC)
  UNION ALL
  SELECT '3. Valores (R$)', 'total: fato_itens = fato_pedidos',
    CAST((SELECT SUM(valor_total) FROM `tech-challenge-01-516921.gold.fato_pedidos`) AS NUMERIC),
    CAST((SELECT SUM(valor_total) FROM `tech-challenge-01-516921.gold.fato_itens`) AS NUMERIC)
  UNION ALL
  SELECT '3. Valores (R$)', 'total: resumo_mensal = vendas válidas',
    CAST((SELECT SUM(valor_total) FROM `tech-challenge-01-516921.gold.fato_pedidos` WHERE fl_venda_valida) AS NUMERIC),
    CAST((SELECT SUM(valor_total) FROM `tech-challenge-01-516921.gold.resumo_mensal`) AS NUMERIC)
  UNION ALL
  SELECT '3. Valores (R$)', 'total: segmentacao_clientes = vendas válidas',
    CAST((SELECT SUM(valor_total) FROM `tech-challenge-01-516921.gold.fato_pedidos` WHERE fl_venda_valida) AS NUMERIC),
    CAST((SELECT SUM(valor_total) FROM `tech-challenge-01-516921.gold.segmentacao_clientes`) AS NUMERIC)
  UNION ALL
  SELECT '3. Valores (R$)', 'total: resumo_uf = vendas do período',
    CAST((SELECT SUM(valor_total) FROM `tech-challenge-01-516921.gold.fato_pedidos` WHERE fl_venda_valida AND fl_periodo_analise) AS NUMERIC),
    CAST((SELECT SUM(valor_total) FROM `tech-challenge-01-516921.gold.resumo_uf`) AS NUMERIC)
  UNION ALL
  SELECT '3. Valores (R$)', 'total: resumo_categoria = vendas do período',
    CAST((SELECT SUM(valor_total) FROM `tech-challenge-01-516921.gold.fato_pedidos` WHERE fl_venda_valida AND fl_periodo_analise) AS NUMERIC),
    CAST((SELECT SUM(valor_total) FROM `tech-challenge-01-516921.gold.resumo_categoria`) AS NUMERIC)
  UNION ALL
  SELECT '3. Valores (R$)', 'total: resumo_vendedor = vendas do período',
    CAST((SELECT SUM(valor_total) FROM `tech-challenge-01-516921.gold.fato_pedidos` WHERE fl_venda_valida AND fl_periodo_analise) AS NUMERIC),
    CAST((SELECT SUM(valor_total) FROM `tech-challenge-01-516921.gold.resumo_vendedor`) AS NUMERIC)
  UNION ALL
  SELECT '3. Valores (R$)', 'total: resumo_rota = vendas do período',
    CAST((SELECT SUM(valor_total) FROM `tech-challenge-01-516921.gold.fato_pedidos` WHERE fl_venda_valida AND fl_periodo_analise) AS NUMERIC),
    CAST((SELECT SUM(valor_total) FROM `tech-challenge-01-516921.gold.resumo_rota`) AS NUMERIC)
  UNION ALL
  SELECT '3. Valores (R$)', 'pago: resumo_pagamento = vendas do período',
    CAST((SELECT SUM(valor_pago) FROM `tech-challenge-01-516921.gold.fato_pedidos` WHERE fl_venda_valida AND fl_periodo_analise) AS NUMERIC),
    CAST((SELECT SUM(valor_pago) FROM `tech-challenge-01-516921.gold.resumo_pagamento`) AS NUMERIC)
  UNION ALL
  SELECT '4. Contagens', 'pedidos: resumo_uf = vendas do período',
    CAST((SELECT COUNT(*) FROM `tech-challenge-01-516921.gold.fato_pedidos` WHERE fl_venda_valida AND fl_periodo_analise) AS NUMERIC),
    CAST((SELECT SUM(pedidos) FROM `tech-challenge-01-516921.gold.resumo_uf`) AS NUMERIC)
  UNION ALL
  SELECT '4. Contagens', 'pedidos: resumo_atraso_nota = entregas do período',
    CAST((SELECT COUNT(*) FROM `tech-challenge-01-516921.gold.fato_pedidos` WHERE fl_venda_valida AND fl_periodo_analise AND fl_entrega_medida) AS NUMERIC),
    CAST((SELECT SUM(pedidos) FROM `tech-challenge-01-516921.gold.resumo_atraso_nota`) AS NUMERIC)
  UNION ALL
  SELECT '4. Contagens', 'atrasados: resumo_uf = fato_pedidos',
    CAST((SELECT COUNT(*) FROM `tech-challenge-01-516921.gold.fato_pedidos` WHERE fl_venda_valida AND fl_periodo_analise AND fl_entrega_medida AND fl_atrasado) AS NUMERIC),
    CAST((SELECT SUM(pedidos_atrasados) FROM `tech-challenge-01-516921.gold.resumo_uf`) AS NUMERIC)
  UNION ALL
  SELECT '4. Contagens', 'meses no período de análise',
    CAST(20 AS NUMERIC),
    CAST((SELECT COUNT(*) FROM `tech-challenge-01-516921.gold.resumo_mensal` WHERE fl_periodo_analise) AS NUMERIC)
  UNION ALL
  SELECT '5. Conteúdo inválido', 'pedido sem cliente, UF, região ou mês',
    CAST(0 AS NUMERIC),
    CAST((SELECT COUNTIF(customer_unique_id IS NULL OR uf_cliente IS NULL OR regiao_cliente IS NULL OR mes_compra IS NULL) FROM `tech-challenge-01-516921.gold.fato_pedidos`) AS NUMERIC)
  UNION ALL
  SELECT '5. Conteúdo inválido', 'nota fora de 1 a 5',
    CAST(0 AS NUMERIC),
    CAST((SELECT COUNTIF(nota NOT BETWEEN 1 AND 5) FROM `tech-challenge-01-516921.gold.fato_pedidos`) AS NUMERIC)
  UNION ALL
  SELECT '5. Conteúdo inválido', 'valor negativo',
    CAST(0 AS NUMERIC),
    CAST((SELECT COUNTIF(valor_produtos < 0 OR valor_frete < 0 OR valor_pago < 0) FROM `tech-challenge-01-516921.gold.fato_pedidos`) AS NUMERIC)
  UNION ALL
  SELECT '5. Conteúdo inválido', 'entrega medida sem dias ou sem indicador de atraso',
    CAST(0 AS NUMERIC),
    CAST((SELECT COUNTIF(fl_entrega_medida AND (dias_compra_entrega IS NULL OR fl_atrasado IS NULL)) FROM `tech-challenge-01-516921.gold.fato_pedidos`) AS NUMERIC)
  UNION ALL
  SELECT '5. Conteúdo inválido', 'etapa de entrega negativa',
    CAST(0 AS NUMERIC),
    CAST((SELECT COUNTIF(dias_aprovacao < 0 OR dias_postagem < 0 OR dias_transporte < 0) FROM `tech-challenge-01-516921.gold.fato_pedidos`) AS NUMERIC)
  UNION ALL
  SELECT '5. Conteúdo inválido', 'item sem categoria em inglês, vendedor ou rota',
    CAST(0 AS NUMERIC),
    CAST((SELECT COUNTIF(categoria_ingles IS NULL OR uf_vendedor IS NULL OR rota IS NULL) FROM `tech-challenge-01-516921.gold.fato_itens`) AS NUMERIC)
  UNION ALL
  SELECT '5. Conteúdo inválido', 'distância acima de 4.500 km',
    CAST(0 AS NUMERIC),
    CAST((SELECT COUNTIF(distancia_km > 4500) FROM `tech-challenge-01-516921.gold.fato_itens`) AS NUMERIC)
  UNION ALL
  SELECT '5. Conteúdo inválido', 'retenção acima de 100% ou grupo sem mês 0',
    CAST(0 AS NUMERIC),
    CAST((SELECT COUNTIF(pct_retencao > 1 OR (mes_desde_primeira = 0 AND clientes_ativos != clientes_inicio_retencao)) FROM `tech-challenge-01-516921.gold.retencao_clientes`) AS NUMERIC)
  UNION ALL
  SELECT '3. Valores (R$)', 'meios de pagamento somados = valor pago',
    CAST((SELECT SUM(valor_pago) FROM `tech-challenge-01-516921.gold.fato_pedidos`) AS NUMERIC),
    CAST((SELECT SUM(valor_cartao_credito + valor_boleto + valor_voucher + valor_cartao_debito) FROM `tech-challenge-01-516921.gold.fato_pedidos`) AS NUMERIC)
  UNION ALL
  SELECT '4. Contagens', 'pedidos de cliente novo = clientes',
    CAST((SELECT COUNT(*) FROM `tech-challenge-01-516921.gold.segmentacao_clientes`) AS NUMERIC),
    CAST((SELECT COUNTIF(tipo_cliente = 'Novo') FROM `tech-challenge-01-516921.gold.fato_pedidos`) AS NUMERIC)
  UNION ALL
  SELECT '4. Contagens', 'clientes que recompraram = com dias até o 2º pedido',
    CAST((SELECT COUNTIF(frequencia >= 2) FROM `tech-challenge-01-516921.gold.segmentacao_clientes`) AS NUMERIC),
    CAST((SELECT COUNTIF(dias_ate_segundo_pedido >= 0) FROM `tech-challenge-01-516921.gold.segmentacao_clientes`) AS NUMERIC)
  UNION ALL
  SELECT '5. Conteúdo inválido', 'pedido sem dia, hora, faixa ou categoria',
    CAST(0 AS NUMERIC),
    CAST((SELECT COUNTIF(dia_semana IS NULL OR hora_compra IS NULL OR trimestre_compra IS NULL OR faixa_valor IS NULL OR categoria_principal IS NULL) FROM `tech-challenge-01-516921.gold.fato_pedidos`) AS NUMERIC)
  UNION ALL
  SELECT '5. Conteúdo inválido', 'cancelado sem etapa ou nota baixa sem motivo',
    CAST(0 AS NUMERIC),
    CAST((SELECT COUNTIF((fl_cancelado AND etapa_cancelamento IS NULL) OR (nota <= 2 AND motivo_nota_baixa IS NULL)) FROM `tech-challenge-01-516921.gold.fato_pedidos`) AS NUMERIC)
  UNION ALL
  SELECT '6. Números para conhecer', 'pedidos cancelados (%)',
    CAST(NULL AS NUMERIC),
    CAST((SELECT 100 * COUNTIF(fl_cancelado) / COUNT(*) FROM `tech-challenge-01-516921.gold.fato_pedidos`) AS NUMERIC)
  UNION ALL
  SELECT '6. Números para conhecer', 'valor pago em pedidos cancelados (R$)',
    CAST(NULL AS NUMERIC),
    CAST((SELECT SUM(valor_pago) FROM `tech-challenge-01-516921.gold.fato_pedidos` WHERE fl_cancelado) AS NUMERIC)
  UNION ALL
  SELECT '6. Números para conhecer', 'pedidos (vendas válidas do período)',
    CAST(NULL AS NUMERIC),
    CAST((SELECT COUNT(*) FROM `tech-challenge-01-516921.gold.fato_pedidos` WHERE fl_venda_valida AND fl_periodo_analise) AS NUMERIC)
  UNION ALL
  SELECT '6. Números para conhecer', 'valor total vendido (R$)',
    CAST(NULL AS NUMERIC),
    CAST((SELECT SUM(valor_total) FROM `tech-challenge-01-516921.gold.fato_pedidos` WHERE fl_venda_valida AND fl_periodo_analise) AS NUMERIC)
  UNION ALL
  SELECT '6. Números para conhecer', 'entregas com atraso (%)',
    CAST(NULL AS NUMERIC),
    CAST((SELECT 100 * COUNTIF(fl_atrasado) / COUNT(*) FROM `tech-challenge-01-516921.gold.fato_pedidos` WHERE fl_venda_valida AND fl_periodo_analise AND fl_entrega_medida) AS NUMERIC)
  UNION ALL
  SELECT '6. Números para conhecer', 'nota média no prazo',
    CAST(NULL AS NUMERIC),
    CAST((SELECT AVG(nota) FROM `tech-challenge-01-516921.gold.fato_pedidos` WHERE fl_venda_valida AND fl_periodo_analise AND fl_entrega_medida AND NOT fl_atrasado) AS NUMERIC)
  UNION ALL
  SELECT '6. Números para conhecer', 'nota média com atraso',
    CAST(NULL AS NUMERIC),
    CAST((SELECT AVG(nota) FROM `tech-challenge-01-516921.gold.fato_pedidos` WHERE fl_venda_valida AND fl_periodo_analise AND fl_entrega_medida AND fl_atrasado) AS NUMERIC)
  UNION ALL
  SELECT '6. Números para conhecer', 'clientes que compraram mais de uma vez (%)',
    CAST(NULL AS NUMERIC),
    CAST((SELECT 100 * COUNTIF(frequencia >= 2) / COUNT(*) FROM `tech-challenge-01-516921.gold.segmentacao_clientes`) AS NUMERIC)
  UNION ALL
  SELECT '6. Números para conhecer', 'itens sem distância (CEP fora da base de CEPs)',
    CAST(NULL AS NUMERIC),
    CAST((SELECT COUNTIF(distancia_km IS NULL) FROM `tech-challenge-01-516921.gold.fato_itens`) AS NUMERIC)
),
avaliadas AS (
  SELECT
    grupo,
    conferencia,
    ROUND(esperado, 2) AS esperado,
    ROUND(encontrado, 2) AS encontrado,
    CASE
      WHEN grupo = '6. Números para conhecer' THEN 'INFO'
      WHEN COALESCE(ABS(esperado - encontrado) < 0.01, FALSE) THEN 'OK'
      ELSE 'ERRO'
    END AS status
  FROM conferencias
),
resultado AS (
  SELECT
    0 AS ordem,
    IF(COUNTIF(status = 'ERRO') = 0, 'OK', 'ERRO') AS status,
    'VEREDITO' AS grupo,
    IF(COUNTIF(status = 'ERRO') = 0, 'GOLD APROVADA',
      CONCAT(CAST(COUNTIF(status = 'ERRO') AS STRING), ' conferência(s) com erro')) AS conferencia,
    CAST(COUNTIF(status != 'INFO') AS NUMERIC) AS esperado,
    CAST(COUNTIF(status = 'OK') AS NUMERIC) AS encontrado
  FROM avaliadas
  UNION ALL
  SELECT
    CASE status WHEN 'ERRO' THEN 1 WHEN 'OK' THEN 2 ELSE 3 END,
    status, grupo, conferencia, esperado, encontrado
  FROM avaliadas
)
SELECT status, grupo, conferencia, esperado, encontrado
FROM resultado
ORDER BY ordem, grupo, conferencia;
