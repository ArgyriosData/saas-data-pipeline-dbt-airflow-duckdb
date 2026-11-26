WITH base AS (
    SELECT
        user_id,
        DATE_TRUNC('month', event_timestamp) AS activity_month
    FROM {{ ref('stg_events') }}
    WHERE event_name = 'session_started'
)

SELECT
    activity_month,
    COUNT(DISTINCT user_id) AS mau
FROM base
GROUP BY 1
ORDER BY 1 ASC
