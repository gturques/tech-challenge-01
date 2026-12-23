# Validação da camada silver - Olist

Execução no BigQuery em 22/12/2026. Resultado completo em [`evidencias/resultado_validacao_silver_2026-12-22.csv`](../evidencias/resultado_validacao_silver_2026-12-22.csv).

## Resultado

**SILVER APROVADA.** A validação executada no BigQuery em 22/12/2026 fez 54 conferências: 48 OK, 6 alertas e nenhum erro. A camada silver está liberada para a construção da gold.

| Grupo de conferência | O que garante | Conferências | OK | Alertas | Erros |
| --- | --- | --- | --- | --- | --- |
| 1. Contagem | Nenhuma linha se perdeu ou se multiplicou entre bronze e silver | 9 | 9 | 0 | 0 |
| 2. Conversão | Nenhum valor virou nulo ao mudar de tipo | 6 | 6 | 0 | 0 |
| 3. Chave | Cada linha tem identificação única e preenchida | 9 | 9 | 0 | 0 |
| 4. Relacionamento | Itens, pagamentos, avaliações e pedidos encontram seus pares | 6 | 6 | 0 | 0 |
| 5. Domínio | Os valores estão dentro do que é possível ou esperado | 18 | 18 | 0 | 0 |
| 6. Alerta conhecido | Particularidades da origem ficam medidas e visíveis | 6 | 0 | 6 | 0 |
| **Total** |  | **54** | **48** | **6** | **0** |

**Erro** indica falha no tratamento e bloqueia a gold. **Alerta** indica uma particularidade que já veio nos arquivos da Olist e não bloqueia.

## Alertas: particularidades da origem

Os seis alertas vêm dos próprios arquivos da Olist, não do tratamento. Nenhuma linha foi apagada por causa deles.

As ocorrências da tabela são do resultado no BigQuery em 22/12/2026. Os detalhamentos da lista abaixo dela foram medidos na cópia pública da base Olist.

| Alerta | Tabela | Ocorrências | Tratamento na silver | Cuidado na gold |
| --- | --- | --- | --- | --- |
| Datas de envio fora de ordem | orders | 1.382 pedidos (1,4%) | Marcados em `fl_datas_incoerentes` | Excluir ao medir tempo de cada etapa |
| Produto sem categoria | products | 610 produtos (1,9%) | Categoria `sem_categoria` | Manter na receita; mostrar como grupo à parte |
| Avaliação antiga do mesmo pedido | order\_reviews | 551 avaliações (0,6%) | A mais recente fica em `fl_ultima_do_pedido` | Filtrar a última para ter uma nota por pedido |
| CEP do cliente sem coordenada | orders | 279 pedidos (0,3%) | Mantidos; cidade e UF continuam preenchidas | Usar LEFT JOIN com `geolocation_cep` |
| Coordenada fora do Brasil | geolocation | 31 pontos (menos de 0,01%) | Fora da `geolocation_cep` | Usar sempre a `geolocation_cep` em mapas |
| Entregue sem data de entrega | orders | 8 pedidos | Marcados em `fl_entregue_sem_data` | Não entram no cálculo de prazo e atraso |

### O que significa cada um

- **Datas de envio fora de ordem.** A postagem aparece antes da aprovação do pagamento em 1.359 pedidos e antes da compra em 166. Em 23, a entrega aparece antes da postagem. Um pedido pode estar em mais de um caso. A base não informa o motivo.
- **Produto sem categoria.** Esses produtos chegaram também sem tamanho de nome, tamanho de descrição e quantidade de fotos. Eles somam 1.603 itens vendidos e cerca de R$ 179,5 mil, ou 1,3% da receita de produtos.
- **Avaliação antiga do mesmo pedido.** Há 547 pedidos com mais de uma avaliação. Sem o filtro, eles pesam mais de uma vez na nota média.
- **CEP do cliente sem coordenada.** O CEP não tem ponto válido no arquivo de geolocalização. A cópia pública tem 280 casos, um a mais que o BigQuery, em 159 CEPs. O Distrito Federal concentra 171 deles, então um mapa por coordenada mostra menos pedidos ali do que existem.
- **Coordenada fora do Brasil.** São 31 pontos fora dos limites de latitude e longitude do país. Fernando de Noronha está dentro do limite usado. Um único ponto desses distorce a posição média de um CEP.
- **Entregue sem data de entrega.** O status diz entregue, mas a data está vazia. O pedido conta na receita, mas não há como saber se atrasou.

## Conferências realizadas

Cada conferência conta as linhas que descumprem a regra. Zero ocorrências significa OK.

### Contagem, conversão, chave e relacionamento

| Tabela | Linhas iguais à bronze | Conversão de tipo sem perda | Chave única e preenchida | Relacionamentos conferidos |
| --- | --- | --- | --- | --- |
| customers | OK | Só texto | `customer_id` | Não se aplica |
| geolocation | OK | OK (latitude, longitude) | Não se aplica: CEP se repete na origem | Não se aplica |
| geolocation\_cep | Não se aplica: criada na silver | Não se aplica | `zip_code_prefix` | Não se aplica |
| sellers | OK | Só texto | `seller_id` | Não se aplica |
| products | OK | OK (7 medidas e contagens) | `product_id` | Não se aplica |
| product\_category\_name\_translation | OK | Só texto | `product_category_name` | Não se aplica |
| orders | OK | OK (5 datas) | `order_id` | Cliente |
| order\_items | OK | OK (número do item, prazo, preço, frete) | `order_id` + `order_item_id` | Pedido, produto e vendedor |
| order\_payments | OK | OK (sequência, parcelas, valor) | `order_id` + `payment_sequential` | Pedido |
| order\_reviews | OK | OK (nota e 2 datas) | `review_id` + `order_id` | Pedido |

As 9 chaves e os 6 relacionamentos listados voltaram OK.

### Domínio

| Tabela | Regras conferidas, todas OK |
| --- | --- |
| customers | CEP com 5 dígitos; UF entre as 27 siglas |
| sellers | CEP com 5 dígitos; UF entre as 27 siglas |
| geolocation | UF entre as 27 siglas |
| geolocation\_cep | Coordenada, cidade e UF preenchidas |
| products | Medidas não negativas; categoria com nome em português e inglês |
| orders | Status conhecido; datas de compra e prazo preenchidas; aprovação e entrega nunca antes da compra |
| order\_items | Preço e frete preenchidos e não negativos |
| order\_payments | Valor preenchido e não negativo; parcelas a partir de 1; sequência a partir de 1; tipo de pagamento conhecido |
| order\_reviews | Nota de 1 a 5; exatamente uma avaliação marcada como última por pedido |

## Como reproduzir

1. Carregar os arquivos da Olist no dataset `bronze` do projeto `tech-challenge-01-516921`, com todas as colunas como texto.
2. Executar [`sql/02_silver/01_recriar_silver.sql`](../sql/02_silver/01_recriar_silver.sql), que refaz a silver inteira a partir da bronze.
3. Executar [`sql/02_silver/02_validar_silver.sql`](../sql/02_silver/02_validar_silver.sql), que só lê os dados e devolve as 54 conferências em um resultado.
4. Seguir para a gold apenas se `resultado_geral` trouxer SILVER APROVADA.

Os dois scripts rodam na localização `southamerica-east1`.

### Ajustes que a validação não mostra

Três correções alteram o valor original e por isso ficam registradas aqui:

- Pagamento com 0 parcelas passou a 1 parcela (2 registros na cópia pública).
- Produto com peso 0 ficou com peso vazio (4 produtos na cópia pública).
- Cidade e UF do vendedor vêm do CEP. O texto digitado continua em `seller_city_original` e `seller_state_original`.

### Limite da validação

As conferências garantem estrutura e coerência dos dados, não a veracidade do que a origem informou. Itens e pagamentos também não foram conciliados. Na cópia pública, 323 pedidos têm diferença acima de R$ 0,05 entre itens mais frete e o valor pago.
