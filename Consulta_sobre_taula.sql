select date(timestamp), country
from `sprint3-516309.sprint3_silver.companies_clean` c
left join `sprint3-516309.sprint3_silver.transactions_clean` t
on t.business_id = c.company_id
WHERE date(timestamp) = '2022-04-12' 
AND c.country = 'Germany' 


