CREATE TABLE `sprint3_siler.transactions_recent` AS

select * 
EXCEPT(timestamp),

SELECT CURRENT_TIMESTAMP() + 1






FROM `sprint3-516309.sprint3_silver.transactions_clean`;
