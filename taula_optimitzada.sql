CREATE OR REPLACE TABLE
  `sprint3-516309.sprint3_gold.fact_transactions_optimized`

PARTITION BY DATE(timestamp)
CLUSTER BY business_id

AS

SELECT *
FROM
  `sprint3-516309.sprint3_silver.transactions_recent`;