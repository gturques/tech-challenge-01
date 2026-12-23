# Bronze

Cópia dos arquivos da Olist no BigQuery, com todas as colunas como `STRING`. A conversão de tipo fica para a silver.

> **Reconstrução.** A primeira carga foi feita pelo grupo por upload dos CSVs, e o procedimento não foi guardado. Estes scripts foram escritos depois, a partir dos arquivos originais, para que a carga possa ser refeita.

## Passo a passo

1. Baixe os arquivos da [Olist no Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) e descompacte.
2. Rode [`01_criar_bronze.sql`](01_criar_bronze.sql). Ele cria as tabelas que ainda não existem.
3. Carregue os 9 CSVs por linha de comando ou pelo console, como descrito abaixo.
4. Rode [`02_conferir_bronze.sql`](02_conferir_bronze.sql). As 9 linhas devem vir com `OK`.

### Carga por linha de comando

Rode na pasta dos CSVs, em um terminal com o `bq` instalado ou no Cloud Shell. **O `--replace` apaga o conteúdo atual de cada tabela** antes de carregar, o que evita linhas duplicadas.

```bash
while read -r tabela arquivo; do
  bq --location=southamerica-east1 load \
    --replace \
    --source_format=CSV \
    --skip_leading_rows=1 \
    --allow_quoted_newlines \
    "tech-challenge-01-516921:bronze.$tabela" "$arquivo.csv" < /dev/null
done <<'LISTA'
customers olist_customers_dataset
geolocation olist_geolocation_dataset
order_items olist_order_items_dataset
order_payments olist_order_payments_dataset
order_reviews olist_order_reviews_dataset
orders olist_orders_dataset
product_category_name_translation product_category_name_translation
products olist_products_dataset
sellers olist_sellers_dataset
LISTA
```

### Carga pelo console

O console aceita arquivos locais de até 100 MB, e o maior deles tem 61 MB. Repita para cada arquivo:

1. No dataset `bronze`, clique em **Criar tabela** e escolha **Upload** como origem, no formato CSV.
2. Informe o nome da tabela conforme a lista abaixo.
3. Em **Esquema**, deixe a detecção automática desligada e cadastre as colunas do `01_criar_bronze.sql`, todas como `STRING`. A detecção automática mudaria os tipos.
4. Nas opções avançadas, escolha substituir a tabela, pule 1 linha de cabeçalho e permita quebras de linha entre aspas.

A última opção é indispensável na `order_reviews`: 3.852 avaliações têm quebra de linha no comentário.

## Tabelas

| Tabela | Arquivo | Linhas |
| --- | --- | --- |
| `customers` | `olist_customers_dataset.csv` | 99.441 |
| `geolocation` | `olist_geolocation_dataset.csv` | 1.000.163 |
| `order_items` | `olist_order_items_dataset.csv` | 112.650 |
| `order_payments` | `olist_order_payments_dataset.csv` | 103.886 |
| `order_reviews` | `olist_order_reviews_dataset.csv` | 99.224 |
| `orders` | `olist_orders_dataset.csv` | 99.441 |
| `product_category_name_translation` | `product_category_name_translation.csv` | 71 |
| `products` | `olist_products_dataset.csv` | 32.951 |
| `sellers` | `olist_sellers_dataset.csv` | 3.095 |

As grafias `product_name_lenght` e `product_description_lenght` vêm da origem e foram mantidas.

Uma décima tabela, `product_category_name`, foi carregada antes com o mesmo conteúdo da `product_category_name_translation`. Os scripts finais não a usam.
