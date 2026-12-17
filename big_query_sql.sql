

-- ============================================================================
-- NIVELL 1 — ENTORN I INGESTA HÍBRIDA
-- ============================================================================

-- ------------------------------------------------------------------------
-- Exercici 1 — Consulta sobre taula no optimitzada (diagnòstic)
-- ------------------------------------------------------------------------
select date(timestamp), country
from `sprint3-516309.sprint3_silver.companies_clean` c
left join `sprint3-516309.sprint3_silver.transactions_clean` t
on t.business_id = c.company_id
WHERE date(timestamp) = '2022-04-12' 
AND c.country = 'Germany';


-- ------------------------------------------------------------------------
-- Exercici 2, pas 1 — Generació de dades recents (mocking data)
-- ------------------------------------------------------------------------
CREATE TABLE `sprint3_silver.transactions_recent` AS

select 

* EXCEPT(timestamp),

 TIMESTAMP_SUB(
    CURRENT_TIMESTAMP(),
    INTERVAL CAST(RAND() * 50 AS INT64) DAY
  ) AS timestamp


FROM `sprint3-516309.sprint3_silver.transactions_clean`;

select *
from `sprint3_silver.transactions_recent`;


-- ------------------------------------------------------------------------
-- Exercici 2, pas 2 — Taula optimitzada (partitioning i clustering)
-- ------------------------------------------------------------------------
CREATE OR REPLACE TABLE
  `sprint3-516309.sprint3_gold.fact_transactions_optimized`

PARTITION BY DATE(timestamp)
CLUSTER BY business_id

AS

SELECT *
FROM
  `sprint3-516309.sprint3_silver.transactions_recent`;


-- ------------------------------------------------------------------------
-- Exercici 3, consulta A — Benchmark sobre taula no optimitzada
-- ------------------------------------------------------------------------
SELECT * 
FROM `sprint3-516309.sprint3_silver.transactions_recent` 
WHERE DATE(timestamp) BETWEEN DATE '2026-11-06' and  DATE '2026-12-06';


-- ------------------------------------------------------------------------
-- Exercici 3, consulta B — Benchmark sobre taula optimitzada
-- ------------------------------------------------------------------------
SELECT *
FROM `sprint3-516309.sprint3_gold.fact_transactions_optimized` 
WHERE DATE(timestamp) BETWEEN DATE '2026-11-06' AND DATE '2026-12-06';


-- ------------------------------------------------------------------------
-- Exercici 4 — Vista materialitzada de vendes diàries
-- ------------------------------------------------------------------------
CREATE MATERIALIZED VIEW 
  `sprint3-516309.sprint3_gold.mv_daily_sales` AS 

SELECT 
  DATE(t.timestamp) AS fecha,
  sum(t.amount) AS vendes_totals_dia

FROM `sprint3-516309.sprint3_gold.fact_transactions_optimized` AS t
WHERE declined = 0

GROUP BY
  fecha;


select *
from sprint3_gold.mv_daily_sales
order by fecha;


-- ============================================================================
-- NIVELL 2 — SQL ANALÍTIC AVANÇAT
-- ============================================================================

-- ------------------------------------------------------------------------
-- Exercici 1 — Perfilat de clients VIP
-- ------------------------------------------------------------------------
WITH VIP_Stats AS (

  SELECT
    t.user_id,
    SUM(t.amount) AS total_gastat,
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


-- ------------------------------------------------------------------------
-- Exercici 2 — Anàlisi de tendències (window functions)
-- ------------------------------------------------------------------------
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


-- ------------------------------------------------------------------------
-- Exercici 3 — Totals acumulats (running totals)
-- ------------------------------------------------------------------------
SELECT
  fecha as data,
  round(vendes_totals_dia,2) AS vendes_del_dia,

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

ORDER BY data;



-- ------------------------------------------------------------------------
-- Exercici 4, extra — Creació de la vista campanya_marketing
-- ------------------------------------------------------------------------
CREATE OR REPLACE VIEW 
`sprint3-516309.sprint3_gold.campanya_marketing` AS

SELECT
  u.user_id,
  CONCAT(u.name, ' ', u.surname) AS usuari,
  u.email,
  t.transaction_id,
  t.amount AS compra,
  t.declined,
  DATE(t.timestamp) AS fecha

FROM
  `sprint3-516309.sprint3_silver.transactions_clean` AS t
JOIN
  `sprint3-516309.sprint3_silver.users_combined` AS u
ON
  t.user_id = u.user_id;


SELECT *
FROM `sprint3-516309.sprint3_gold.campanya_marketing`

-- ------------------------------------------------------------------------
-- Exercici 4 — Tercera compra i tiquet mitjà
-- ------------------------------------------------------------------------

WITH tiquet_mitja AS (
  
  SELECT *,
    ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY fecha, transaction_id) AS m
  FROM `sprint3-516309.sprint3_gold.campanya_marketing`
  WHERE declined = 0 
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


-- ============================================================================
-- NIVELL 3 — ANALYTICS ENGINEERING (ARRAYS I AUTOMATITZACIÓ)
-- ============================================================================

-- ------------------------------------------------------------------------
-- Exercici 1 — Desanidament i aplanament: creació inicial de dim_transactions_flat
-- ------------------------------------------------------------------------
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


-- ------------------------------------------------------------------------
-- Exercici 1, extra — Comprovació de productes sense correspondència
-- ------------------------------------------------------------------------
SELECT
  COUNT(*) AS total_files,
  COUNTIF(p.product_id IS NULL) AS productes_sense_match
FROM `sprint3-516309.sprint3_gold.dim_transactions_flat` AS f
LEFT JOIN `sprint3-516309.sprint3_silver.products_clean` AS p
  ON f.product_id = p.product_id;


-- ------------------------------------------------------------------------
-- Exercici 2 — Rànquing de vendes (top 5)
-- ------------------------------------------------------------------------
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


-- ------------------------------------------------------------------------
-- Exercici 3.1 — User Defined Function calculate_tax
-- ------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION 
`sprint3-516309.sprint3_gold.calculate_tax`(amount FLOAT64) RETURNS FLOAT64 AS (
  amount * 1.21
)


-- ------------------------------------------------------------------------
-- Exercici 3.2A — Actualització de dim_transactions_flat amb calculate_tax
-- ------------------------------------------------------------------------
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
