-- cria o dataset silver_backup e copia todas as tabelas da silver, sem alterar as originais
SET @@location = 'southamerica-east1';

CREATE SCHEMA IF NOT EXISTS `tech-challenge-01-516921.silver_backup`
OPTIONS (location = 'southamerica-east1');

FOR t IN (
  SELECT table_name
  FROM `tech-challenge-01-516921.silver.INFORMATION_SCHEMA.TABLES`
  WHERE table_type = 'BASE TABLE'
)
DO
  EXECUTE IMMEDIATE FORMAT(
    'CREATE TABLE `tech-challenge-01-516921.silver_backup.%s` COPY `tech-challenge-01-516921.silver.%s`',
    t.table_name, t.table_name
  );
END FOR;



-- confira se as linhas batem. A coluna ok deve vir true em todas
SELECT s.table_id, s.row_count AS silver, b.row_count AS backup,
       IFNULL(s.row_count = b.row_count, FALSE) AS ok
FROM `tech-challenge-01-516921.silver.__TABLES__` s
LEFT JOIN `tech-challenge-01-516921.silver_backup.__TABLES__` b USING (table_id)
WHERE s.type = 1
ORDER BY s.table_id;
