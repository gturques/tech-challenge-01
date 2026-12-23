# Arquitetura e decisões

## Visão geral

```mermaid
flowchart LR
  A[CSVs da Olist] --> B[bronze<br/>dados originais em texto]
  B --> C[silver<br/>tipos, limpeza e sinalização]
  C --> V1{Validação<br/>54 conferências}
  V1 --> D[gold<br/>2 fatos e 9 agregadas]
  D --> V2{Validação<br/>42 conferências}
  V2 --> E[Looker Studio<br/>a fazer]
```

| Item | Definição |
| --- | --- |
| Plataforma | BigQuery, em modo Sandbox |
| Projeto | `tech-challenge-01-516921` |
| Região | `southamerica-east1` |
| Datasets | `bronze`, `silver`, `gold` |

O script [`historico/6_backup_silver.sql`](../historico/6_backup_silver.sql) copia a primeira versão da silver para o dataset `silver_backup`, que não faz parte do fluxo.

## Camadas

**Bronze.** Cópia fiel dos arquivos da Olist, com todas as colunas como texto. O [passo a passo da carga](../sql/01_bronze/README.md) foi reconstruído a partir dos arquivos originais.

**Silver.** Mesmos dados com tipo correto, texto padronizado e problemas sinalizados. Nenhuma linha é apagada. Acrescenta a `geolocation_cep`, com uma linha por CEP.

**Gold.** Tabelas de negócio prontas para o painel, criadas a partir da silver.

## Modelo da gold

É um modelo desnormalizado, com duas tabelas fato e nove agregadas. Não é um star schema: cliente, produto, vendedor e data são colunas das fatos, não dimensões separadas.

```mermaid
erDiagram
  segmentacao_clientes ||--o{ fato_pedidos : customer_unique_id
  fato_pedidos ||--o{ fato_itens : order_id
```

As oito agregadas restantes são lidas sozinhas, sem join. Nem todo pedido tem par na `segmentacao_clientes`, que só considera vendas válidas. As ligações do diagrama são lógicas: o BigQuery não tem essas chaves declaradas.

## Decisões

| Decisão | Motivo |
| --- | --- |
| Gold desnormalizada, sem dimensões | O Looker Studio funciona melhor com tabelas largas e poucos joins, e o volume é pequeno |
| Duas fatos, por pedido e por item | Pagamento, nota e prazo são do pedido; produto e vendedor são do item. Uma tabela só duplicaria valores |
| Somar itens e pagamentos por pedido antes do join | Evita multiplicar valores |
| Uma linha por CEP na `geolocation_cep` | A `geolocation` tem cerca de 1 milhão de linhas e repete o CEP, o que multiplicaria pedidos no join |
| Sinalizar em vez de apagar | Os totais continuam batendo com a origem, e cada análise escolhe o filtro |
| Uma avaliação por pedido, a mais recente | Há pedidos com mais de uma avaliação |
| Período de análise de jan/2017 a ago/2018 | As pontas têm poucos pedidos e distorcem os gráficos |
| Recompra e RFM por `customer_unique_id` | O `customer_id` muda a cada pedido |
| Manter só a `product_category_name_translation` | A `product_category_name` tinha o mesmo conteúdo |
| Tabelas sem partição | No Sandbox, partições de 2016 a 2018 expirariam, e o volume não justifica |
| Bronze e silver em inglês, gold em português | As primeiras preservam os nomes da fonte; a gold usa termos de negócio. Chaves como `order_id` ficam em inglês para ligar com a silver |

## Limites conhecidos

- **Expiração:** no Sandbox, as tabelas somem 60 dias depois de criadas.
- **Motivo da nota baixa:** `motivo_nota_baixa` é uma estimativa por palavras do comentário.
- **Cancelamento:** a base mostra em que etapa o pedido parou, não o motivo.
- **Itens x pagamentos:** as duas somas não foram conciliadas pedido a pedido.
- **Seis alertas da origem:** estão explicados na [validação da silver](validacao_silver.md).
