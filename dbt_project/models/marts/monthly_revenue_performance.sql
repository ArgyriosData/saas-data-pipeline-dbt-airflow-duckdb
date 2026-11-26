WITH base AS (
    SELECT
        DATE_TRUNC('month', payment_date) AS payment_month,
        SUM(amount) AS monthly_revenue
    FROM {{ ref('stg_payments') }}
    WHERE payment_status = 'Succeeded'
    GROUP BY 1
)

SELECT
    *,
    SUM(monthly_revenue) OVER (
        ORDER BY payment_month
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_revenue,

    monthly_revenue - LAG(monthly_revenue) OVER (
        ORDER BY payment_month
    ) AS mom_revenue_change,

    ROUND(
        (
            (monthly_revenue - LAG(monthly_revenue) OVER (ORDER BY payment_month))
            / NULLIF(LAG(monthly_revenue) OVER (ORDER BY payment_month), 0)
        ) * 100,
        2
    ) AS mom_revenue_growth

FROM base
