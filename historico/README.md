# Histórico

Primeira versão da silver, guardada para mostrar a evolução do trabalho. Os números seguem a ordem em que os scripts foram executados.

**Não rode estes scripts de novo.** O 1 desfaz a silver atual, e o 2 e o 3 dependem de uma tabela que o 5 remove. Use os de [`sql/`](../sql).

| Script | O que fazia | Situação |
| --- | --- | --- |
| `1_recriar_silver.sql` | Criava a silver com tipos e limpeza de texto | Substituído por `sql/02_silver/01_recriar_silver.sql` |
| `2_validar_silver.sql` | Conferia contagens, chaves e nulos | Substituído por `sql/02_silver/02_validar_silver.sql` |
| `3_validar_categorias.sql` | Comparava as duas tabelas de categoria | Cumpriu o papel: elas eram iguais |
| `4_validar_regras_dominio.sql` | Conferia notas, valores e outras regras | Substituído por `sql/02_silver/02_validar_silver.sql` |
| `5_remover_categoria_redundante.sql` | Removia a `silver.product_category_name` | Desnecessário: o script atual não cria a tabela |
| `6_backup_silver.sql` | Copiava a silver para `silver_backup` antes da troca | Só fazia sentido antes da troca |
