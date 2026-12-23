# Painel

**A fazer:** incluir o link do Looker Studio e as imagens do painel.

## Como conectar

Use três tabelas da gold: `fato_pedidos`, `fato_itens` e `segmentacao_clientes`. As demais são resumos prontos, opcionais.

- **Vendas:** filtre `fl_venda_valida` e `fl_periodo_analise` como verdadeiros.
- **Prazo e atraso:** acrescente `fl_entrega_medida` como verdadeiro.
- **Cancelamento:** não use `fl_venda_valida`, porque ele retira os cancelados.
- **Nota e atraso:** calcule a partir da `fato_pedidos`. Na `fato_itens` esses valores se repetem a cada item do pedido.
- **Percentuais:** vão de 0 a 1. Formate como porcentagem.
- **Resumos:** já vêm calculados, então um filtro de período não os recalcula.

A coluna de cada pergunta está em [Perguntas do relatório x gold](../docs/perguntas_relatorio_x_gold.md).
