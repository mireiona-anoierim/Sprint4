SELECT *
FROM `sprint3-516309.sprint3_gold.fact_transactions_optimized` 
WHERE DATE(timestamp) BETWEEN DATE '2026-11-06' AND DATE '2026-12-06';
