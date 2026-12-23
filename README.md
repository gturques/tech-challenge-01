# Tech Challenge Fase 1: e-commerce Olist

Projeto da POSTECH (DTAT, Fase 1). O objetivo é transformar os dados públicos de pedidos da Olist em um relatório executivo para investidores, com foco em desempenho comercial, logística e satisfação do cliente.

Os dados passam por três camadas no BigQuery (bronze, silver e gold), com uma validação em SQL ao fim da silver e da gold.

## Situação

| Etapa | Situação |
| --- | --- |
| Bronze | Carregada no BigQuery. O [passo a passo da carga](sql/01_bronze/README.md) foi reconstruído depois |
| Silver | Aprovada em 22/12/2026: 54 conferências, 48 OK, 6 alertas conhecidos, nenhum erro |
| Gold | Aprovada em 22/12/2026: 42 de 42 conferências |
| Painel no Looker Studio | [A fazer](dashboard/README.md) |
| Apresentação e vídeo | [A fazer](apresentacao/README.md) |

## Principais números

Vendas válidas de janeiro de 2017 a agosto de 2018, exceto onde indicado.

| Indicador | Valor |
| --- | --- |
| Valor vendido (produtos + frete) | R$ 15.683.706,74 |
| Pedidos | 97.905 |
| Ticket médio | R$ 160,19 |
| Entregas com atraso | 6,79% |
| Nota média no prazo | 4,29 |
| Nota média com atraso | 2,27 |
| Clientes que compraram mais de uma vez (base toda) | 3,04% |
| Pedidos cancelados (base toda) | 0,63% |
| Valor pago em pedidos cancelados (base toda) | R$ 143.255,60 |

O valor vendido é dos lojistas, não o faturamento da Olist. Pedidos atrasados têm nota bem menor, mas os dados mostram associação, não prova de causa.

Fonte: [resultado da validação da gold](evidencias/resultado_validacao_gold_2026-12-22.csv). O ticket médio é o valor vendido dividido pelos pedidos.

## Como reproduzir

Todos os scripts usam o projeto `tech-challenge-01-516921` e a região `southamerica-east1`. Para rodar em outro projeto, substitua esse nome nos arquivos.

1. Baixe os arquivos da [Olist no Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) e siga o [passo a passo da bronze](sql/01_bronze/README.md) para criar, carregar e conferir as tabelas. Se a bronze já está carregada, pule este passo.
2. Rode [`sql/02_silver/01_recriar_silver.sql`](sql/02_silver/01_recriar_silver.sql).
3. Rode [`sql/02_silver/02_validar_silver.sql`](sql/02_silver/02_validar_silver.sql). Siga só se `resultado_geral` for `SILVER APROVADA`.
4. Rode [`sql/03_gold/01_criar_gold.sql`](sql/03_gold/01_criar_gold.sql).
5. Rode [`sql/03_gold/02_validar_gold.sql`](sql/03_gold/02_validar_gold.sql). A primeira linha deve dizer `GOLD APROVADA`.

Os scripts de criação da silver e da gold substituem as tabelas existentes e podem ser rodados de novo. O da bronze só cria as que faltam. Os de validação só leem os dados.

> **Prazo:** o projeto está no BigQuery Sandbox, onde as tabelas expiram 60 dias depois de criadas. As de 22/12/2026 somem por volta de 20/02/2027. Depois disso, é preciso recarregar a bronze e repetir os passos.

## Estrutura

| Pasta | Conteúdo |
| --- | --- |
| [`sql/`](sql) | Scripts finais, separados por camada e numerados na ordem de execução |
| [`docs/`](docs) | Documentação do projeto |
| [`evidencias/`](evidencias) | Resultados das validações exportados do BigQuery |
| [`historico/`](historico) | Primeiros scripts da silver. Não rodar de novo |
| [`dashboard/`](dashboard) | Link e imagens do painel |
| [`apresentacao/`](apresentacao) | Links da apresentação e do vídeo |

## Documentação

- [Documento de domínio](docs/dominio.md)
- [Arquitetura e decisões](docs/arquitetura.md)
- [Dicionário de dados](docs/dicionario_dados.md)
- [Validação da silver](docs/validacao_silver.md)
- [Perguntas do relatório x gold](docs/perguntas_relatorio_x_gold.md)

## Integrantes

| Nome | Função |
| --- | --- |
| Estevao Marco | Analista de Dados |
| Gabriel Ferreira | Infraestrutura |
| Giselle Turques | Administrador de Banco de Dados |
| Camila Fontes | Analista de Dados |
| Fernanda Mendes | Comercial |
