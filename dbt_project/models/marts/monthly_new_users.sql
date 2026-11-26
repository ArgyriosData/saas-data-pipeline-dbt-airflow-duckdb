SELECT
    DATE_TRUNC('month', signup_date) AS signup_month,
    COUNT(DISTINCT user_id) AS monthly_new_customers
FROM {{ ref('stg_users') }}
GROUP BY 1
ORDER BY 1 ASC
