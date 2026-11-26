SELECT
    user_id,
    signup_date,
    country,
    acquisition_channel,
    device_type
FROM {{ source('raw', 'users') }}
