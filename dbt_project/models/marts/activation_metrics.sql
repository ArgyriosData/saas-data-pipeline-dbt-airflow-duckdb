WITH base AS (
    SELECT
        user_id,
        event_timestamp,
        ROW_NUMBER() OVER (
            PARTITION BY user_id
            ORDER BY event_timestamp ASC
        ) AS event_rank
    FROM {{ ref('stg_events') }}
    WHERE event_name = 'project_created'
),

first AS (
    SELECT
        user_id,
        event_timestamp AS first_project_time
    FROM base
    WHERE event_rank = 1
),

sign_ups AS (
    SELECT
        user_id,
        event_timestamp AS registration_time
    FROM {{ ref('stg_events') }}
    WHERE event_name = 'signup'
),

summary AS (
    SELECT
        *,
        DATEDIFF('day', registration_time, first_project_time) AS time_to_activation
    FROM sign_ups
    JOIN first USING (user_id)
)

SELECT
    AVG(time_to_activation) AS average_time_to_activation,
    APPROX_QUANTILE(time_to_activation, 0.5) AS median_time_to_activation
FROM summary

