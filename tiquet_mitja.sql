WITH tiquet_mitja AS (
  
  SELECT *,
    ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY fecha, transaction_id) AS m
  FROM `sprint3-516309.sprint3_gold.campanya_marketing`
  WHERE declined = 0 #afegit p2p
  QUALIFY m <= 3
)

SELECT
  user_id,
  usuari,
  email,
  MAX(IF(m = 3, fecha, NULL)) AS data_tercera_compra,
  MAX(IF(m = 3, compra, NULL)) AS import_tercera_compra,
  ROUND(AVG(compra), 2) AS mitjana_primeres_tres_compres

FROM tiquet_mitja
GROUP BY user_id, usuari, email
HAVING COUNT(*) = 3;