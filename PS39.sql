--Q1 -----------------------------------------------------------------------------------------------------------------------
/*
Q1. Customer Purchase Frequency — 10 Marks 

For every customer, calculate: 
 Customer name 
 Total number of invoices 
 Average number of days between consecutive purchases 
 First purchase date 
 Most recent purchase date 

Display customers with at least 2 invoices. 
Tables: customer, invoice
*/

WITH purchase_history AS (
    SELECT
        c.customer_id,
        c.first_name || ' ' || c.last_name AS customer_name,
        i.invoice_id,
        i.invoice_date,
		
        LAG(i.invoice_date) OVER (
            PARTITION BY c.customer_id
            ORDER BY i.invoice_date
        ) AS previous_purchase_date
		
    FROM customer c
    JOIN invoice i
        ON c.customer_id = i.customer_id
),

customer_summary AS (
    SELECT
        customer_id,
        customer_name,
        COUNT(invoice_id) AS total_invoices,
        ROUND(AVG(EXTRACT(EPOCH FROM (invoice_date - previous_purchase_date)) / 86400)::numeric,2) AS avg_days_between_purchases,
        MIN(invoice_date) AS first_purchase_date,
        MAX(invoice_date) AS most_recent_purchase_date
    FROM purchase_history
    GROUP BY customer_id, customer_name
    HAVING COUNT(invoice_id) >= 2
)

SELECT *
FROM customer_summary
ORDER BY customer_id;

-- Q2 -----------------------------------------------------------------------------------------------------------------------
