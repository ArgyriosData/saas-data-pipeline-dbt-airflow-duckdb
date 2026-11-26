SELECT
    event_id,
    user_id,
    event_timestamp,
    event_name,
    session_id
FROM {{ source('raw', 'events') }}
