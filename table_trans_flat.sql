
-- Nivell 3, Exercici 1 

CREATE TABLE IF NOT EXISTS
  `sprint3-516309.sprint3_gold.dim_transactions_flat` AS

SELECT
  t.transaction_id,
  t.timestamp,
  t.amount AS total_ticket,
  product_id,
  p.name AS product_name,
  p.price AS product_price
FROM
  `sprint3-516309.sprint3_silver.transactions_clean` AS t
CROSS JOIN UNNEST(t.product_ids) AS product_id
JOIN
  `sprint3-516309.sprint3_silver.products_clean` AS p
  ON product_id = p.product_id;



-- Nivell 3, Exercici 2A 

CREATE OR REPLACE TABLE
  `sprint3-516309.sprint3_gold.dim_transactions_flat` AS

SELECT
  t.transaction_id,
  t.timestamp,
  t.amount AS total_ticket,
  product_id,
  p.name AS product_name,
  
  p.price AS product_unit_price,
  `sprint3-516309.sprint3_gold.calculate_tax`(p.price)
    AS product_price_tax_inc

FROM `sprint3-516309.sprint3_silver.transactions_clean` AS t

CROSS JOIN UNNEST(t.product_ids) AS product_id

JOIN `sprint3-516309.sprint3_silver.products_clean` AS p
 
  ON product_id = p.product_id;



