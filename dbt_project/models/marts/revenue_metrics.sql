WITH revenue AS (
    SELECT
        user_id,
        SUM(amount) AS revenue
    FROM {{ ref('stg_payments') }}
    WHERE payment_status = 'Succeeded'
    GROUP BY 1
),

payers AS (
    SELECT
        COUNT(DISTINCT user_id) AS payers
    FROM revenue
),

total_revenue AS (
    SELECT
        SUM(revenue) AS total_revenue
    FROM revenue
),

users_total AS (
    SELECT
        COUNT(DISTINCT user_id) AS users
    FROM {{ ref('stg_users') }}
)

SELECT
    *,
    ROUND(total_revenue / NULLIF(payers, 0), 2) AS ARPPU,
    ROUND(total_revenue / NULLIF(users, 0), 2) AS ARPU
FROM total_revenue
CROSS JOIN payers
CROSS JOIN users_total

