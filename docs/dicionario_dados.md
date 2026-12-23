# Dicionário de dados

- [Gold](#gold)
- [Silver](#silver)

Prefixos usados: `fl_` é verdadeiro ou falso, `dt_` é data e hora, `qt_` é quantidade e `pct_` é percentual de 0 a 1.

## Gold

### Filtros principais

| Coluna | Verdadeiro quando |
| --- | --- |
| `fl_venda_valida` | O pedido tem item e o status não é `canceled` nem `unavailable` |
| `fl_periodo_analise` | A compra foi de janeiro de 2017 a agosto de 2018 |
| `fl_entrega_medida` | O status é `delivered` e há data de entrega |

Os resumos já usam só vendas válidas no período. Há três exceções:

- `resumo_mensal` traz todos os meses.
- `segmentacao_clientes` usa todas as vendas válidas.
- `retencao_clientes` usa as vendas válidas até agosto de 2018 de quem fez a primeira compra a partir de janeiro de 2017.

### fato_pedidos

Uma linha por pedido. Chave: `order_id`. Traz todos os pedidos da silver.

| Coluna | Tipo | Descrição |
| --- | --- | --- |
| `order_id` | STRING | Identificador do pedido |
| `customer_unique_id` | STRING | Identificador do cliente, igual em todas as compras dele |
| `order_status` | STRING | Status do pedido na origem |
| `cep_cliente` | STRING | Cinco primeiros dígitos do CEP |
| `cidade_cliente` | STRING | Cidade, em minúsculas e sem acento |
| `uf_cliente` | STRING | UF do cliente |
| `regiao_cliente` | STRING | Região do cliente |
| `latitude_cliente` | FLOAT64 | Latitude aproximada do CEP; vazia se o CEP não tem coordenada |
| `longitude_cliente` | FLOAT64 | Longitude aproximada do CEP; vazia se o CEP não tem coordenada |
| `dt_compra` | TIMESTAMP | Data e hora da compra |
| `mes_compra` | DATE | Primeiro dia do mês da compra |
| `dt_entrega` | TIMESTAMP | Entrega ao cliente |
| `dt_prazo` | TIMESTAMP | Prazo estimado de entrega |
| `qt_itens` | INT64 | Itens no pedido |
| `qt_vendedores` | INT64 | Vendedores diferentes no pedido |
| `valor_produtos` | NUMERIC | Soma dos preços, em reais |
| `valor_frete` | NUMERIC | Soma dos fretes, em reais |
| `valor_total` | NUMERIC | Produtos + frete |
| `valor_pago` | NUMERIC | Soma dos pagamentos |
| `meio_pagamento_principal` | STRING | Meio com o maior valor pago |
| `qt_parcelas` | INT64 | Maior número de parcelas entre os pagamentos |
| `dias_aprovacao` | FLOAT64 | Dias da compra à aprovação do pagamento |
| `dias_postagem` | FLOAT64 | Dias da aprovação à postagem |
| `dias_transporte` | FLOAT64 | Dias da postagem à entrega |
| `dias_compra_entrega` | INT64 | Dias da compra à entrega |
| `dias_vs_prazo` | INT64 | Dias entre prazo e entrega; positivo é atraso |
| `fl_atrasado` | BOOL | Entregue depois da data do prazo; vazio se não há data de entrega |
| `nota` | INT64 | Nota de 1 a 5 da última avaliação |
| `fl_venda_valida` | BOOL | Veja os filtros principais |
| `fl_periodo_analise` | BOOL | Veja os filtros principais |
| `fl_entrega_medida` | BOOL | Veja os filtros principais |
| `fl_datas_incoerentes` | BOOL | Datas de envio fora de ordem; nesse caso os dias de cada etapa ficam vazios |
| `dt_aprovacao` | TIMESTAMP | Aprovação do pagamento |
| `dt_postagem` | TIMESTAMP | Entrega à transportadora |
| `categoria_principal` | STRING | Categoria do item mais caro; `sem_categoria` se não houver |
| `valor_cartao_credito` | NUMERIC | Valor pago no crédito |
| `valor_boleto` | NUMERIC | Valor pago em boleto |
| `valor_voucher` | NUMERIC | Valor pago em voucher |
| `valor_cartao_debito` | NUMERIC | Valor pago no débito |
| `comentario` | STRING | Título e texto da última avaliação |
| `ano_compra` | INT64 | Ano da compra |
| `trimestre_compra` | STRING | Ano e trimestre, como `2017-T4` |
| `dia_semana` | STRING | De `1. Segunda` a `7. Domingo` |
| `hora_compra` | INT64 | Hora da compra, de 0 a 23 |
| `tipo_cliente` | STRING | `Novo` na primeira venda válida e `Recorrente` nas seguintes; vazio se a venda não é válida |
| `faixa_valor` | STRING | Faixa do `valor_total`, em 6 grupos. Pedido sem item cai na primeira |
| `fl_mais_de_3_parcelas` | BOOL | Mais de 3 parcelas |
| `fl_cancelado` | BOOL | Status `canceled` |
| `etapa_cancelamento` | STRING | Até onde o pedido cancelado chegou, em 4 etapas |
| `motivo_nota_baixa` | STRING | Motivo provável das notas 1 e 2, por palavras do comentário. É uma estimativa |

### fato_itens

Uma linha por item vendido. Chave: `order_id` + `order_item_id`.

Prazo e nota são do pedido e se repetem em cada item. Para tirar média deles, reduza antes a uma linha por pedido.

| Coluna | Tipo | Descrição |
| --- | --- | --- |
| `order_id` | STRING | Identificador do pedido |
| `order_item_id` | INT64 | Número do item no pedido |
| `product_id` | STRING | Identificador do produto |
| `categoria` | STRING | Categoria em português |
| `categoria_ingles` | STRING | Categoria em inglês |
| `peso_g` | INT64 | Peso do produto em gramas |
| `seller_id` | STRING | Identificador do vendedor |
| `cidade_vendedor` | STRING | Cidade do vendedor, obtida pelo CEP |
| `uf_vendedor` | STRING | UF do vendedor, obtida pelo CEP |
| `customer_unique_id` | STRING | Identificador do cliente |
| `uf_cliente` | STRING | UF do cliente |
| `regiao_cliente` | STRING | Região do cliente |
| `rota` | STRING | UF do vendedor e do cliente, como `SP > RJ` |
| `distancia_km` | FLOAT64 | Distância em linha reta entre os CEPs; vazia se falta coordenada |
| `dt_compra` | TIMESTAMP | Data e hora da compra |
| `mes_compra` | DATE | Primeiro dia do mês da compra |
| `valor_produto` | NUMERIC | Preço do item, em reais |
| `valor_frete` | NUMERIC | Frete do item, em reais |
| `valor_total` | NUMERIC | Produto + frete |
| `dias_compra_entrega` | INT64 | Do pedido: dias da compra à entrega |
| `dias_vs_prazo` | INT64 | Do pedido: positivo é atraso |
| `fl_atrasado` | BOOL | Do pedido: entregue depois do prazo |
| `nota` | INT64 | Do pedido: nota da última avaliação |
| `fl_venda_valida` | BOOL | Veja os filtros principais |
| `fl_periodo_analise` | BOOL | Veja os filtros principais |
| `fl_entrega_medida` | BOOL | Veja os filtros principais |
| `qt_fotos` | INT64 | Fotos no anúncio do produto |
| `ano_compra` | INT64 | Ano da compra |
| `trimestre_compra` | STRING | Ano e trimestre |
| `tipo_cliente` | STRING | `Novo` ou `Recorrente` |
| `meio_pagamento_principal` | STRING | Do pedido: meio com o maior valor pago |
| `qt_parcelas` | INT64 | Do pedido: maior número de parcelas |
| `fl_mais_de_3_parcelas` | BOOL | Do pedido: mais de 3 parcelas |

### segmentacao_clientes

Uma linha por cliente, com a análise RFM (recência, frequência e valor). Chave: `customer_unique_id`.

| Coluna | Tipo | Descrição |
| --- | --- | --- |
| `customer_unique_id` | STRING | Identificador do cliente |
| `uf_cliente` | STRING | UF na compra mais recente |
| `regiao_cliente` | STRING | Região na compra mais recente |
| `primeira_compra` | DATE | Data da primeira compra |
| `ultima_compra` | DATE | Data da última compra |
| `recencia_dias` | INT64 | Dias da última compra do cliente até a última compra da base |
| `frequencia` | INT64 | Número de pedidos |
| `valor_total` | NUMERIC | Total gasto, com frete |
| `nota_media` | FLOAT64 | Média das notas que o cliente deu |
| `fl_teve_atraso` | BOOL | Teve ao menos uma entrega atrasada |
| `fl_primeiro_pedido_atrasado` | BOOL | O primeiro pedido atrasou |
| `nota_primeiro_pedido` | INT64 | Nota do primeiro pedido |
| `categoria_primeiro_pedido` | STRING | Categoria principal do primeiro pedido |
| `categoria_segundo_pedido` | STRING | Categoria principal do segundo pedido |
| `fl_recomprou` | BOOL | Fez 2 pedidos ou mais |
| `dias_ate_segundo_pedido` | INT64 | Dias entre o 1º e o 2º pedido; 0 é o mesmo dia |
| `nota_recencia` | INT64 | De 1 a 5; 5 é quem comprou há menos tempo |
| `nota_valor` | INT64 | De 1 a 5; 5 é quem gastou mais |
| `fl_repetiu_categoria` | BOOL | O 2º pedido teve a mesma categoria principal do 1º |
| `segmento` | STRING | Grupo do cliente, em 6 segmentos |

### retencao_clientes

Uma linha por mês da primeira compra e meses decorridos. Mês sem recompra não gera linha.

| Coluna | Tipo | Descrição |
| --- | --- | --- |
| `mes_inicio_retencao` | DATE | Mês da primeira compra |
| `mes_desde_primeira` | INT64 | Meses decorridos; 0 é o próprio mês |
| `clientes_inicio_retencao` | INT64 | Clientes que começaram naquele mês |
| `clientes_ativos` | INT64 | Quantos deles compraram no mês observado |
| `pct_retencao` | FLOAT64 | Ativos divididos pelos que começaram |

### resumo_mensal

Uma linha por mês. Em gráficos, filtre `fl_periodo_analise`.

| Coluna | Tipo | Descrição |
| --- | --- | --- |
| `mes_compra` | DATE | Primeiro dia do mês |
| `fl_periodo_analise` | BOOL | Mês dentro do período de análise |
| `pedidos` | INT64 | Pedidos |
| `clientes` | INT64 | Clientes diferentes |
| `valor_produtos` | NUMERIC | Soma dos produtos |
| `valor_frete` | NUMERIC | Soma dos fretes |
| `valor_total` | NUMERIC | Produtos + frete |
| `ticket_medio` | NUMERIC | Valor total por pedido |
| `pedidos_entregues` | INT64 | Pedidos com entrega medida |
| `pedidos_atrasados` | INT64 | Entregues depois do prazo |
| `pct_atraso` | FLOAT64 | Atrasados sobre entregues |
| `dias_entrega_medio` | FLOAT64 | Média de dias da compra à entrega |
| `nota_media` | FLOAT64 | Média das notas |

### resumo_uf

Uma linha por UF do cliente. Chave: `uf_cliente`.

| Coluna | Tipo | Descrição |
| --- | --- | --- |
| `uf_cliente` | STRING | UF do cliente |
| `uf_iso` | STRING | UF no formato dos mapas do Looker Studio, como `BR-SP` |
| `regiao_cliente` | STRING | Região |
| `pedidos` | INT64 | Pedidos |
| `valor_total` | NUMERIC | Produtos + frete |
| `pct_valor_total` | NUMERIC | Participação no valor total |
| `ticket_medio` | NUMERIC | Valor total por pedido |
| `frete_medio` | NUMERIC | Frete por pedido |
| `pct_frete_sobre_produto` | NUMERIC | Frete dividido pelo valor dos produtos |
| `pedidos_entregues` | INT64 | Pedidos com entrega medida |
| `pedidos_atrasados` | INT64 | Entregues depois do prazo |
| `pct_atraso` | FLOAT64 | Atrasados sobre entregues |
| `dias_entrega_medio` | FLOAT64 | Média de dias da compra à entrega |
| `dias_entrega_p90` | INT64 | Prazo em que 90% dos pedidos chegam (aproximado) |
| `dias_postagem_medio` | FLOAT64 | Média de dias da aprovação à postagem |
| `dias_transporte_medio` | FLOAT64 | Média de dias da postagem à entrega |
| `nota_media` | FLOAT64 | Média das notas |

### resumo_categoria

Uma linha por categoria. Não some a coluna `pedidos`: um pedido com duas categorias conta nas duas.

| Coluna | Tipo | Descrição |
| --- | --- | --- |
| `categoria` | STRING | Categoria em português |
| `categoria_ingles` | STRING | Categoria em inglês |
| `pedidos` | INT64 | Pedidos com a categoria |
| `itens` | INT64 | Itens vendidos |
| `valor_total` | NUMERIC | Produtos + frete |
| `pct_valor_total` | NUMERIC | Participação no valor total |
| `preco_medio` | NUMERIC | Preço médio por item, sem frete |
| `pct_frete_sobre_produto` | NUMERIC | Frete dividido pelo valor dos produtos |
| `pct_atraso` | FLOAT64 | Atrasados sobre entregues |
| `dias_entrega_medio` | FLOAT64 | Média de dias da compra à entrega |
| `nota_media` | FLOAT64 | Média das notas |

### resumo_vendedor

Uma linha por vendedor. Chave: `seller_id`. Em rankings de nota ou atraso, filtre um mínimo de pedidos, como 50.

| Coluna | Tipo | Descrição |
| --- | --- | --- |
| `seller_id` | STRING | Identificador do vendedor |
| `cidade_vendedor` | STRING | Cidade, obtida pelo CEP |
| `uf_vendedor` | STRING | UF, obtida pelo CEP |
| `pedidos` | INT64 | Pedidos do vendedor. Não some: um pedido pode ter mais de um vendedor |
| `itens` | INT64 | Itens vendidos |
| `valor_total` | NUMERIC | Produtos + frete |
| `posicao_valor` | INT64 | Posição no ranking por valor total |
| `pct_atraso` | FLOAT64 | Atrasados sobre entregues |
| `dias_entrega_medio` | FLOAT64 | Média de dias da compra à entrega |
| `avaliacoes` | INT64 | Pedidos com nota |
| `nota_media` | FLOAT64 | Média das notas |
| `pct_nota_baixa` | FLOAT64 | Notas 1 e 2 sobre o total de notas |

### resumo_rota

Uma linha por UF de origem e de destino. Chave: `uf_vendedor` + `uf_cliente`. Não some a coluna `pedidos`.

| Coluna | Tipo | Descrição |
| --- | --- | --- |
| `rota` | STRING | Origem e destino, como `SP > RJ` |
| `uf_vendedor` | STRING | UF de origem |
| `uf_cliente` | STRING | UF de destino |
| `pedidos` | INT64 | Pedidos na rota |
| `valor_total` | NUMERIC | Produtos + frete |
| `distancia_media_km` | FLOAT64 | Distância média em linha reta |
| `frete_medio_por_item` | NUMERIC | Frete por item |
| `pct_frete_sobre_produto` | NUMERIC | Frete dividido pelo valor dos produtos |
| `pedidos_atrasados` | INT64 | Entregues depois do prazo |
| `pct_atraso` | FLOAT64 | Atrasados sobre entregues |
| `dias_entrega_medio` | FLOAT64 | Média de dias da compra à entrega |
| `nota_media` | FLOAT64 | Média das notas |

### resumo_pagamento

Uma linha por meio de pagamento e faixa de parcelas. Não some a coluna `pedidos`: um pedido pode usar mais de um meio.

| Coluna | Tipo | Descrição |
| --- | --- | --- |
| `meio_pagamento` | STRING | Meio de pagamento, como na origem |
| `faixa_parcelas` | STRING | Faixa de parcelas, em 5 grupos |
| `pedidos` | INT64 | Pedidos que usaram o meio |
| `valor_pago` | NUMERIC | Soma dos pagamentos |
| `pct_valor_pago` | NUMERIC | Participação no valor pago |
| `valor_medio_por_pedido` | NUMERIC | Valor pago por pedido |
| `valor_medio_parcela` | NUMERIC | Valor médio da parcela |

### resumo_atraso_nota

Uma linha por faixa de entrega em relação ao prazo. Só pedidos com entrega medida.

| Coluna | Tipo | Descrição |
| --- | --- | --- |
| `faixa_entrega` | STRING | Faixa de antecipação ou atraso, em 6 grupos |
| `fl_atrasado` | BOOL | A faixa é de atraso |
| `pedidos` | INT64 | Pedidos na faixa |
| `avaliacoes` | INT64 | Pedidos com nota |
| `nota_media` | FLOAT64 | Média das notas |
| `notas_1` | INT64 | Quantidade de notas 1 |
| `notas_2` | INT64 | Quantidade de notas 2 |
| `notas_3` | INT64 | Quantidade de notas 3 |
| `notas_4` | INT64 | Quantidade de notas 4 |
| `notas_5` | INT64 | Quantidade de notas 5 |
| `pct_nota_baixa` | FLOAT64 | Notas 1 e 2 sobre o total de notas |

## Silver

Os nomes são os da origem. Os textos vazios viram nulo em todas as tabelas.

### customers

Chave: `customer_id`, que muda a cada pedido. Para recompra, use `customer_unique_id`.

| Coluna | Tipo | Descrição |
| --- | --- | --- |
| `customer_id` | STRING | Identificador do cliente no pedido |
| `customer_unique_id` | STRING | Identificador do cliente em todas as compras |
| `customer_zip_code_prefix` | STRING | CEP com 5 dígitos |
| `customer_city` | STRING | Cidade, em minúsculas e sem acento |
| `customer_state` | STRING | UF |

### geolocation

Pontos originais, com vários por CEP. Não use em joins; prefira a `geolocation_cep`.

| Coluna | Tipo | Descrição |
| --- | --- | --- |
| `geolocation_zip_code_prefix` | STRING | CEP com 5 dígitos |
| `geolocation_lat` | FLOAT64 | Latitude |
| `geolocation_lng` | FLOAT64 | Longitude |
| `geolocation_city` | STRING | Cidade, em minúsculas e sem acento |
| `geolocation_state` | STRING | UF |

### geolocation_cep

Criada na silver. Uma linha por CEP, só com pontos dentro do Brasil. Chave: `zip_code_prefix`.

| Coluna | Tipo | Descrição |
| --- | --- | --- |
| `zip_code_prefix` | STRING | CEP com 5 dígitos |
| `latitude` | FLOAT64 | Mediana aproximada das latitudes |
| `longitude` | FLOAT64 | Mediana aproximada das longitudes |
| `city` | STRING | Cidade mais frequente |
| `state` | STRING | UF mais frequente |
| `qt_pontos` | INT64 | Pontos diferentes usados no cálculo |

### sellers

Chave: `seller_id`.

| Coluna | Tipo | Descrição |
| --- | --- | --- |
| `seller_id` | STRING | Identificador do vendedor |
| `seller_zip_code_prefix` | STRING | CEP com 5 dígitos |
| `seller_city` | STRING | Cidade obtida pelo CEP; se não houver, a digitada |
| `seller_state` | STRING | UF obtida pelo CEP; se não houver, a digitada |
| `seller_city_original` | STRING | Cidade como veio na origem |
| `seller_state_original` | STRING | UF como veio na origem |

### order_items

Chave: `order_id` + `order_item_id`.

| Coluna | Tipo | Descrição |
| --- | --- | --- |
| `order_id` | STRING | Identificador do pedido |
| `order_item_id` | INT64 | Número do item no pedido |
| `product_id` | STRING | Identificador do produto |
| `seller_id` | STRING | Identificador do vendedor |
| `shipping_limit_date` | TIMESTAMP | Data limite para o vendedor postar |
| `price` | NUMERIC | Preço, em reais |
| `freight_value` | NUMERIC | Frete, em reais |

### order_payments

Chave: `order_id` + `payment_sequential`.

| Coluna | Tipo | Descrição |
| --- | --- | --- |
| `order_id` | STRING | Identificador do pedido |
| `payment_sequential` | INT64 | Sequência do pagamento no pedido |
| `payment_type` | STRING | Meio de pagamento |
| `payment_installments` | INT64 | Parcelas; 0 na origem vira 1 |
| `payment_value` | NUMERIC | Valor, em reais |

### order_reviews

Chave: `review_id` + `order_id`. Para uma nota por pedido, filtre `fl_ultima_do_pedido`.

| Coluna | Tipo | Descrição |
| --- | --- | --- |
| `review_id` | STRING | Identificador da avaliação |
| `order_id` | STRING | Identificador do pedido |
| `review_score` | INT64 | Nota de 1 a 5 |
| `review_comment_title` | STRING | Título do comentário |
| `review_comment_message` | STRING | Texto do comentário |
| `review_creation_date` | TIMESTAMP | Envio da pesquisa ao cliente |
| `review_answer_timestamp` | TIMESTAMP | Resposta do cliente à pesquisa |
| `fl_ultima_do_pedido` | BOOL | É a avaliação mais recente do pedido |

### orders

Chave: `order_id`.

| Coluna | Tipo | Descrição |
| --- | --- | --- |
| `order_id` | STRING | Identificador do pedido |
| `customer_id` | STRING | Liga com `customers` |
| `order_status` | STRING | Status do pedido |
| `order_purchase_timestamp` | TIMESTAMP | Compra |
| `order_approved_at` | TIMESTAMP | Aprovação do pagamento |
| `order_delivered_carrier_date` | TIMESTAMP | Entrega à transportadora |
| `order_delivered_customer_date` | TIMESTAMP | Entrega ao cliente |
| `order_estimated_delivery_date` | TIMESTAMP | Prazo estimado |
| `mes_compra` | DATE | Primeiro dia do mês da compra |
| `dias_compra_entrega` | INT64 | Dias da compra à entrega |
| `dias_vs_prazo` | INT64 | Positivo é atraso |
| `fl_atrasado` | BOOL | Entregue depois da data do prazo |
| `fl_entregue_sem_data` | BOOL | Status `delivered` sem data de entrega |
| `fl_datas_incoerentes` | BOOL | Datas de envio fora de ordem |

### product_category_name_translation

Chave: `product_category_name`. Igual à origem, sem duas categorias. Para o nome em inglês, prefira a coluna da `products`.

| Coluna | Tipo | Descrição |
| --- | --- | --- |
| `product_category_name` | STRING | Categoria em português |
| `product_category_name_english` | STRING | Categoria em inglês |

### products

Chave: `product_id`.

| Coluna | Tipo | Descrição |
| --- | --- | --- |
| `product_id` | STRING | Identificador do produto |
| `product_category_name` | STRING | Categoria em português; `sem_categoria` se vazia |
| `product_name_lenght` | INT64 | Caracteres no nome (grafia da origem) |
| `product_description_lenght` | INT64 | Caracteres na descrição (grafia da origem) |
| `product_photos_qty` | INT64 | Fotos no anúncio |
| `product_weight_g` | INT64 | Peso em gramas; 0 na origem vira vazio |
| `product_length_cm` | INT64 | Comprimento |
| `product_height_cm` | INT64 | Altura |
| `product_width_cm` | INT64 | Largura |
| `product_category_name_english` | STRING | Categoria em inglês, com as duas que faltavam na tradução; `uncategorized` se vazia |
