CREATE OR REPLACE VIEW 
`sprint3-516309.sprint3_gold.campanya_marketing` AS

SELECT
  u.user_id,
  CONCAT(u.name, ' ', u.surname) AS usuari,
  u.email,
  t.transaction_id,
  t.amount AS compra,
  DATE(t.timestamp) AS fecha
FROM
  `sprint3-516309.sprint3_silver.transactions_clean` AS t
JOIN
  `sprint3-516309.sprint3_silver.users_combined` AS u
ON
  t.user_id = u.user_id;


SELECT *
FROM `sprint3-516309.sprint3_gold.campanya_marketing`;