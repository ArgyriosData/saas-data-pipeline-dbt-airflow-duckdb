WITH base AS (
    SELECT * AS month
    FROM generate_series(
        DATE '2025-01-01',
        DATE '2026-10-01',
        INTERVAL '1 month'
    )
),

summary AS (
    SELECT
        user_id,
        month,
        start_date,
        end_date,
        CASE
            WHEN month = DATE_TRUNC('month', start_date) THEN 'new'
            WHEN start_date < month
                 AND DATE_TRUNC('month', end_date) = month THEN 'cancelled'
            WHEN start_date < month
                 AND (end_date IS NULL OR DATE_TRUNC('month', end_date) > month) THEN 'active'
            ELSE 'not'
        END AS status
    FROM base
    CROSS JOIN {{ ref('stg_subscriptions') }} s
    WHERE month >= DATE_TRUNC('month', start_date)
      AND (
          end_date IS NULL
          OR month <= DATE_TRUNC('month', end_date)
      )
),

transposed AS (
    PIVOT summary
    ON status IN ('new', 'active', 'cancelled')
    USING COUNT(DISTINCT user_id)
    GROUP BY month
)

SELECT
    *,
    ROUND(
        100.0 * cancelled / NULLIF(active + cancelled, 0),
        2
    ) AS churn
FROM transposed
ORDER BY 1

