SELECT
  COUNT(*) AS total_files,
  COUNTIF(p.product_id IS NULL) AS productes_sense_match
FROM `sprint3-516309.sprint3_gold.dim_transactions_flat` AS f
LEFT JOIN `sprint3-516309.sprint3_silver.products_clean` AS p
  ON f.product_id = p.product_id;