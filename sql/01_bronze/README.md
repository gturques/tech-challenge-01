# Bronze

**Pendente:** o script ou o procedimento de carga da bronze ainda não está neste repositório. Quem fez a carga deve acrescentá-lo aqui.

O que os scripts da silver esperam encontrar no dataset `bronze`:

- Os dados originais da Olist, sem tratamento.
- Todas as colunas como `STRING`.
- Nomes de coluna iguais aos da origem, inclusive as grafias `product_name_lenght` e `product_description_lenght`.

| Tabela | Conteúdo |
| --- | --- |
| `customers` | Clientes por pedido |
| `geolocation` | Coordenadas por CEP |
| `order_items` | Itens dos pedidos |
| `order_payments` | Pagamentos |
| `order_reviews` | Avaliações |
| `orders` | Pedidos |
| `product_category_name_translation` | Nomes das categorias em inglês |
| `products` | Produtos |
| `sellers` | Vendedores |

Uma décima tabela, `product_category_name`, foi carregada antes com o mesmo conteúdo da `product_category_name_translation`. Os scripts finais não a usam.
