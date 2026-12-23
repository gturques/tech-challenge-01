# Documento de domínio

## 1. Objetivo

Este repositório reúne os códigos e a documentação do Tech Challenge da Fase 1 da POSTECH (DTAT). O trabalho transforma os dados públicos de pedidos da Olist em um relatório executivo para investidores e acionistas do setor de e-commerce.

O repositório permite que outra pessoa entenda de onde vêm os números do relatório, refaça o tratamento e confira a qualidade dos dados.

## 2. Contexto de negócio

A Olist conecta lojistas a marketplaces no Brasil. A base tem cerca de 100 mil pedidos feitos entre 2016 e 2018, com dados reais e anonimizados.

Um pedido segue este caminho: compra, aprovação do pagamento, postagem pelo vendedor, entrega ao cliente e avaliação.

O relatório olha para esse caminho por quatro ângulos:

- **Vendas:** o que cresce, em quais categorias e regiões.
- **Logística:** quanto tempo a entrega leva e onde atrasa.
- **Clientes e pagamento:** como compram, como pagam e se voltam.
- **Satisfação:** que nota dão e o que pesa nas notas baixas.

## 3. Estrutura do repositório

| Pasta | Para que serve |
| --- | --- |
| `sql/` | Scripts finais, separados por camada |
| `docs/` | Documentação |
| `evidencias/` | Resultados das validações |
| `historico/` | Primeiros scripts da silver, só para consulta |
| `dashboard/` | Link e imagens do painel |
| `apresentacao/` | Links da apresentação e do vídeo |

## 4. Camadas de dados

| Camada | O que contém | Para quem |
| --- | --- | --- |
| Bronze | Dados da Olist como vieram, em texto | Quem precisa conferir a origem |
| Silver | Os mesmos dados com tipos corretos, padronizados e com problemas sinalizados | Quem trata e valida os dados |
| Gold | Tabelas de negócio: 2 fatos e 9 agregadas | Quem monta o painel e o relatório |

Bronze e silver mantêm os nomes da origem, em inglês. A gold usa termos de negócio em português.

## 5. Etapas do projeto

| Etapa | Entrega | Situação |
| --- | --- | --- |
| 1. Carga da bronze | Dados da Olist no BigQuery | Feita; falta incluir o script |
| 2. Tratamento da silver | Tabelas limpas e validadas | Aprovada |
| 3. Criação da gold | Tabelas de negócio validadas | Aprovada |
| 4. Painel | Looker Studio | A fazer |
| 5. Apresentação e vídeo | Relatório executivo e vídeo de até 5 minutos | A fazer |

Uma camada só avança para a próxima depois de aprovada na validação.

## 6. Glossário

| Termo | Significado neste projeto |
| --- | --- |
| Venda válida | Pedido com item que não foi cancelado nem ficou indisponível |
| Período de análise | Compras de janeiro de 2017 a agosto de 2018 |
| Valor vendido | Produtos + frete. É dos lojistas, não o faturamento da Olist |
| Ticket médio | Valor vendido dividido pelo número de pedidos |
| Atraso | Entrega em data posterior ao prazo estimado |
| Nota | Última avaliação do pedido, de 1 a 5 |
| Nota baixa | Nota 1 ou 2 |
| Cliente recorrente | Cliente a partir da segunda venda válida |
| Rota | Estado do vendedor para o estado do cliente |
| RFM | Classificação do cliente por recência, frequência e valor gasto |
| Retenção | Clientes que voltam a comprar nos meses seguintes à primeira compra |

## 7. Regras de negócio

1. Um cliente é identificado por `customer_unique_id`, porque o `customer_id` muda a cada pedido.
2. Cada pedido conta com uma só nota, a da avaliação mais recente.
3. Prazo e atraso consideram só pedidos entregues e com data de entrega.
4. Nenhuma linha é apagada na silver. Problemas são sinalizados.
5. A comparação entre anos usa janeiro a agosto de 2017 e de 2018, porque a base não cobre os anos inteiros.

## 8. O que a base não responde

- Carrinho abandonado, cartão recusado ou boleto vencido.
- Motivo do cancelamento. Só se sabe em que etapa o pedido parou.
- Visitas ao produto e taxa de conversão.
- Tempo de resposta da equipe ao cliente.

O motivo das notas baixas é uma estimativa, feita por palavras do comentário.

## 9. Como manter

- Ao mudar um script, rode a validação da camada e atualize o resultado em `evidencias/`.
- Ao criar ou renomear uma coluna, atualize o dicionário de dados.
- No BigQuery Sandbox, as tabelas expiram 60 dias depois de criadas. Os scripts deste repositório as recriam, desde que a bronze esteja carregada.

## 10. Onde aprofundar

- Como rodar e principais números: [`README.md`](../README.md)
- Decisões técnicas: [`docs/arquitetura.md`](arquitetura.md)
- Tabelas e colunas: [`docs/dicionario_dados.md`](dicionario_dados.md)
- Qualidade dos dados: [`docs/validacao_silver.md`](validacao_silver.md)
- Perguntas do relatório: [`docs/perguntas_relatorio_x_gold.md`](perguntas_relatorio_x_gold.md)
