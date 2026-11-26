SELECT
    payment_id,
    subscription_id,
    user_id,
    payment_date,
    amount,
    currency,
    payment_status
FROM {{ source('raw', 'payments') }}
