WITH payers AS (
    SELECT
        user_id,
        SUM(amount) AS historical_revenue,
        COUNT(*) AS successful_payments
    FROM {{ ref('stg_payments') }}
    WHERE payment_status = 'Succeeded'
    GROUP BY 1
),

subscribers AS (
    SELECT
        user_id,
        DATE_TRUNC('month', start_date) AS start_month,
        COALESCE(DATE_TRUNC('month', end_date), DATE '2026-10-01') AS end_month,
        DATE_DIFF(
            'month',
            DATE_TRUNC('month', start_date),
            COALESCE(DATE_TRUNC('month', end_date), DATE '2026-10-01')
        ) AS months_active,
        status
    FROM {{ ref('stg_subscriptions') }}
),

summary AS (
    SELECT
        user_id,
        p.historical_revenue,
        p.successful_payments,
        s.start_month,
        s.end_month,
        s.months_active,
        s.status
    FROM {{ ref('stg_users') }}
    LEFT JOIN payers p USING (user_id)
    LEFT JOIN subscribers s USING (user_id)
)

SELECT
    status,
    AVG(historical_revenue) AS avg_historical_revenue,
    APPROX_QUANTILE(historical_revenue, 0.5) AS median_historical_revenue,
    AVG(successful_payments) AS avg_successful_payments,
    APPROX_QUANTILE(successful_payments, 0.5) AS median_successful_payments,
    AVG(months_active) AS avg_months_active,
    APPROX_QUANTILE(months_active, 0.5) AS median_months_active
FROM summary
GROUP BY 1
HAVING status IS NOT NULL
ORDER BY 1

