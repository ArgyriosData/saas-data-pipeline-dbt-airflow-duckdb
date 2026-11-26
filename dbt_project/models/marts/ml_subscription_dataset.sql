WITH user_activity AS (

    SELECT
        u.user_id,

        DATE_DIFF(
            'day',
            u.signup_date,
            CURRENT_DATE
        ) AS customer_tenure_days,

        COUNT(e.event_id) AS total_events,

        COUNT(DISTINCT e.session_id) AS total_sessions,

        COUNT(DISTINCT CAST(e.event_timestamp AS DATE))
            AS active_days,

        DATE_DIFF(
            'day',
            MAX(CAST(e.event_timestamp AS DATE)),
            u.signup_date + INTERVAL '30 days'
        ) AS days_since_last_event,

        COUNT(*) FILTER (
            WHERE e.event_name = 'project_created'
        ) AS total_projects_created

    FROM {{ ref('stg_users') }} u

    LEFT JOIN {{ ref('stg_events') }} e
        ON u.user_id = e.user_id
        AND e.event_timestamp >= u.signup_date
        AND e.event_timestamp < u.signup_date + INTERVAL '30 days'

    GROUP BY
        u.user_id,
        u.signup_date
),

subscription_status AS (

    SELECT
        user_id,
        1 AS target_subscribed

    FROM {{ ref('stg_subscriptions') }}

    GROUP BY user_id
)

SELECT
    ua.user_id,
    ua.customer_tenure_days,
    ua.total_events,
    ua.total_sessions,
    ua.active_days,

    COALESCE(ua.days_since_last_event, 30)
        AS days_since_last_event,

    ua.total_projects_created,

    ROUND(
        ua.total_events * 1.0
        / NULLIF(ua.total_sessions, 0),
        2
    ) AS avg_events_per_session,

    COALESCE(ss.target_subscribed, 0) AS target_subscribed

FROM user_activity ua

LEFT JOIN subscription_status ss
    ON ua.user_id = ss.user_id

WHERE ua.customer_tenure_days >= 30

ORDER BY ua.user_id
