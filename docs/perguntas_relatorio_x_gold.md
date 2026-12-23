# Perguntas do relatório x camada gold

Mapa de cada pergunta do relatório executivo para a tabela e a coluna da gold que a responde.

A gold responde à maior parte das perguntas do relatório com três tabelas: `fato_pedidos`, `fato_itens` e `segmentacao_clientes`. Quatro perguntas não têm dado na base da Olist e precisam sair ou mudar.

> **As prévias não são resultado final.** Elas vêm do teste com uma cópia pública da base, e os valores em reais são só de produtos, sem frete, salvo indicação. Confirme cada número no BigQuery antes de levar ao slide.
>
> Já confirmados no BigQuery em 22/12/2026: 97.905 pedidos, 6,79% de atraso, nota 4,29 no prazo e 2,27 com atraso, 3,04% de clientes com recompra, 0,63% de cancelamento e R$ 143.255,60 pagos em pedidos cancelados. Fonte: [`resultado_validacao_gold_2026-12-22.csv`](../evidencias/resultado_validacao_gold_2026-12-22.csv).

## O que o grupo precisa trocar

Quatro perguntas não têm dado na base:

| Pergunta | Por que não dá | O que usar no lugar |
| --- | --- | --- |
| Carrinho abandonado, cartão recusado, boleto vencido | A base só tem pedidos já feitos, sem tentativas de pagamento | Pedidos cancelados antes da aprovação do pagamento: 141, sendo 14 com boleto |
| Extravio ou avaria no caminho | O motivo do cancelamento não é registrado | Pedidos cancelados depois do envio: 69 |
| Conversão por quantidade de fotos | Não há visitas ao produto | Itens vendidos por produto, conforme o número de fotos |
| Tempo de resposta da equipe ao cliente | A data de resposta da avaliação é de quando o cliente respondeu à pesquisa | Tirar a pergunta |

Duas comparações exigem cuidado:

- **Ano a ano:** 2016 tem só 293 vendas válidas, e 2018 termina em agosto. Compare janeiro a agosto de 2017 com janeiro a agosto de 2018.
- **Calendário sazonal:** as datas comemorativas não estão na base. O grupo precisa trazer essa lista de fora, o que também atende à dica do enunciado de usar dados externos.

## Slide 1: resumo

O crescimento veio do volume de pedidos, não do ticket.

| Pergunta | Responde? | Onde | Prévia |
| --- | --- | --- | --- |
| Faturamento, pedidos e ticket por ano | Sim | `fato_pedidos`: `ano_compra`, `valor_total` | Jan a ago: 22.562 pedidos em 2017 e 53.530 em 2018 (+137%) |
| % no prazo | Sim | `fato_pedidos`: `fl_atrasado`, com `fl_entrega_medida` | 93,2% |
| Nota do review | Sim | `fato_pedidos`: `nota` | 4,29 no prazo e 2,27 com atraso |
| Ritmo mensal e meses fortes | Sim | `resumo_mensal` | Pico em novembro de 2017; o dia 24/11 (Black Friday) teve 1.166 pedidos |
| Volume ou ticket, por trimestre | Sim | `fato_pedidos`: `trimestre_compra` | Valor de produtos por pedido, jan a ago: R$ 136,55 em 2017 e R$ 137,14 em 2018 |
| Ação imediata | Análise do grupo | `resumo_uf`, `resumo_rota` | Entregas com atraso: 12,1% no RJ e 4,5% em SP |

## Slide 2: performance comercial

Relógios e beleza ganharam espaço; `cool_stuff` foi a categoria que mais perdeu.

| Pergunta | Responde? | Onde | Prévia |
| --- | --- | --- | --- |
| Categorias que cresceram ou perderam relevância | Sim | `fato_itens`: `categoria`, `ano_compra`, `valor_produto` | Participação, jan a ago de 2017 para 2018: `relogios_presentes` de 6,7% para 9,6%; `cool_stuff` de 6,9% para 3,1% |
| Ranking por faturamento | Sim | `resumo_categoria` ou `fato_itens` | 1º `beleza_saude`, 2º `relogios_presentes`, 3º `cama_mesa_banho` |
| Categorias que elevam o ticket | Sim | `resumo_categoria`: `preco_medio` | Preço médio: `relogios_presentes` R$ 200; `cama_mesa_banho` R$ 93 |
| Menor ticket, maior volume? | Sim | `resumo_categoria`: `preco_medio` e `itens` | Relação quase nula entre as categorias |
| Mais fotos, mais vendas? | Em parte | `fato_itens`: `qt_fotos` | Quase igual: 3,4 itens por produto com 1 foto e 3,6 com 5 fotos |

## Slide 3: comportamento do consumidor

Só 3% dos clientes compraram mais de uma vez, então recompra é a principal lacuna a explicar.

| Pergunta | Responde? | Onde | Prévia |
| --- | --- | --- | --- |
| Clientes novos e recorrentes | Sim | `fato_pedidos`: `tipo_cliente` | 3.212 dos 97.905 pedidos são de recorrentes; gastam R$ 123 por pedido, contra R$ 138 dos novos |
| Dia da semana e horário | Sim | `fato_pedidos`: `dia_semana`, `hora_compra` | Segunda é o dia mais forte e sábado o mais fraco; pico às 16h |
| Tempo entre o 1º e o 2º pedido | Sim | `segmentacao_clientes`: `dias_ate_segundo_pedido` | Mediana de 75 dias, sem contar 2º pedido no mesmo dia |
| Repete a categoria? | Sim | `segmentacao_clientes`: `fl_repetiu_categoria` | 39% repetem, sem contar 2º pedido no mesmo dia |
| Quem teve atraso ou deu nota baixa volta? | Sim | `segmentacao_clientes`: `fl_primeiro_pedido_atrasado`, `nota_primeiro_pedido` | Voltam 1,5% após atraso e 2,2% sem atraso; 1,7% após nota 1 ou 2 e 2,2% após nota 3 a 5 |
| Taxa de cancelamento | Sim | `fato_pedidos`: `fl_cancelado` | 0,63% (625 de 99.441 pedidos) |
| Receita perdida | Sim | `fato_pedidos`: `valor_pago` com `fl_cancelado` | R$ 143 mil |
| Cancelamento após o pagamento | Sim | `fato_pedidos`: `etapa_cancelamento` | 484 pedidos, sendo 409 antes do envio |

Trinta por cento dos segundos pedidos foram feitos no mesmo dia do primeiro. Para falar de quem voltou, filtre `dias_ate_segundo_pedido` maior que zero.

Para cancelamento, não use o filtro `fl_venda_valida`, porque ele retira os cancelados.

## Slide 4: pagamento

A partir de R$ 200, a maioria das compras no cartão passa de 3 parcelas.

| Pergunta | Responde? | Onde | Prévia |
| --- | --- | --- | --- |
| Valor a partir do qual parcela acima de 3x | Sim | `fato_pedidos`: `faixa_valor`, `fl_mais_de_3_parcelas` | 39% de R$ 100 a 200; 62% de R$ 200 a 500; 86% acima de R$ 1.000 |
| Participação de cada meio | Sim | `fato_pedidos`: `valor_cartao_credito`, `valor_boleto`, `valor_voucher`, `valor_cartao_debito` | Crédito 78,5%, boleto 18,0%, voucher 2,2%, débito 1,4% |
| Parcelas longas e itens caros | Sim | `fato_pedidos` ou `fato_itens`: `qt_parcelas` | Relação positiva moderada (correlação de 0,37) |
| Categorias com poucas ou muitas parcelas | Sim | `fato_pedidos`: `categoria_principal`, `fl_mais_de_3_parcelas` | Acima de 3x: `relogios_presentes` 53%, `moveis_escritorio` 53%, `eletronicos` 14% |
| A busca por mais parcelas aumentou? | Sim | `fato_pedidos`: `ano_compra`, `fl_mais_de_3_parcelas` | Caiu: de 43% em 2017 para 34% em 2018, de jan a ago |
| Abandono do boleto | Não | Sem dado de boleto não pago | Veja a troca sugerida no início |

Nas perguntas de parcelamento, filtre `valor_cartao_credito` maior que zero. A pergunta das 3 parcelas aparece nos slides 3 e 4; a sugestão é deixar só aqui.

## Slides 5 e 6: satisfação e plano de ação

Não receber o produto, ou receber com atraso, é o motivo mais citado nas notas 1 e 2.

| Pergunta | Responde? | Onde | Prévia |
| --- | --- | --- | --- |
| No prazo x atrasados | Sim | `fato_pedidos` ou `resumo_atraso_nota` | 93,2% no prazo e 6,8% atrasados |
| Motivos das notas baixas | Em parte | `fato_pedidos`: `motivo_nota_baixa` | Das 13.454 notas 1 e 2: 4.177 por entrega, 1.981 por produto errado ou incompleto, 970 por defeito ou qualidade |
| Tempo de resposta da equipe | Não | Sem dado | Tirar a pergunta |
| Plano de ação | Análise do grupo | `resumo_rota`, `resumo_vendedor`, `resumo_categoria` | Começar pelas rotas com mais atraso, como SP para RJ (14,2%) |

O motivo é uma aproximação feita por palavras do comentário. Das notas baixas, 3.296 não têm comentário e 2.427 caíram em “Outros”. Leia uma amostra antes de levar ao slide.
