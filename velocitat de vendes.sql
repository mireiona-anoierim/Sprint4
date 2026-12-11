WITH velocitat_de_vendes AS (
  SELECT
    fecha AS Data,
    vendes_totals_dia,
    LAG(vendes_totals_dia) OVER (ORDER BY fecha) AS Vendes_Ahir
  FROM
    `sprint3-516309.sprint3_gold.mv_daily_sales`
)

SELECT
  Data,
  vendes_totals_dia AS Vendes_Avui,
  Vendes_Ahir,
  ROUND(
    SAFE_DIVIDE(vendes_totals_dia - Vendes_Ahir, Vendes_Ahir) * 100,
    2
  ) AS Diff_Percentual
FROM
  velocitat_de_vendes
ORDER BY
  Data;