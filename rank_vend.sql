
SELECT
  product_id,
  product_name,
  COUNT(*) AS recompte_productes

FROM `sprint3-516309.sprint3_gold.dim_transactions_flat`

GROUP BY product_id, product_name
ORDER BY recompte_productes DESC
LIMIT 5;




-- versió descartada

SELECT
product_name,
count(product_id) as recompte_productes

FROM `sprint3-516309.sprint3_gold.dim_transactions_flat` 

GROUP BY product_name,product_id
ORDER BY recompte_productes DESC
Limit 5;
