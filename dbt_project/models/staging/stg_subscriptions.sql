SELECT
    subscription_id,
    user_id,
    plan,
    start_date,
    end_date,
    status,
    monthly_price
FROM {{ source('raw', 'subscriptions') }}
