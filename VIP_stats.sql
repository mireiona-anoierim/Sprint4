WITH VIP_Stats AS (

  SELECT
    t.user_id,
    ROUND(SUM(t.amount), 2) AS total_gastat,
    COUNT(t.transaction_id) AS quantitat_transaccions,
    ROUND(AVG(t.amount), 2) AS tiquet_mitja,
    MAX(t.amount) AS compra_maxima

  FROM `sprint3-516309.sprint3_silver.transactions_clean` AS t

  GROUP BY t.user_id

  HAVING SUM(t.amount) > 500
)





SELECT
  u.user_id,
  CONCAT(u.name , " ", u.surname) as nom_complet,
  u.email,
  v.quantitat_transaccions as num_compres,
  v.tiquet_mitja as tiquet_mig,
  v.compra_maxima as max_compra,
  v.total_gastat,

FROM VIP_Stats AS v

JOIN `sprint3-516309.sprint3_silver.users_combined` AS u
  ON v.user_id = u.user_id

ORDER BY v.total_gastat DESC;



