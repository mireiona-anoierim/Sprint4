SELECT
  fecha,
  EXTRACT(YEAR FROM fecha) AS año,
  vendes_totals_dia AS vendes_del_dia,

ROUND (
  SUM(vendes_totals_dia) OVER (
    PARTITION BY EXTRACT(YEAR FROM fecha)
    ORDER BY fecha
    ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
  ),
2  
) AS vendes_acumulades

FROM
  `sprint3-516309.sprint3_gold.mv_daily_sales`

ORDER BY fecha;

