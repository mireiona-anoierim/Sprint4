
CREATE MATERIALIZED VIEW 
  `sprint3-516309.sprint3_gold.mv_daily_sales` AS 

SELECT 
  DATE(t.timestamp) AS fecha,
  sum(t.amount) AS vendes_totals_dia

FROM `sprint3-516309.sprint3_gold.fact_transactions_optimized` AS t

GROUP BY
  fecha;


select *
from sprint3_gold.mv_daily_sales
order by fecha;

