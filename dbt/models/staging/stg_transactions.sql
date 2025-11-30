{{
    config(
        materialized='view',
        tags=['staging']
    )
}}

SELECT
    transaction_time,
    merch,
    cat_id,
    amount,
    name_1,
    name_2,
    gender,
    us_state,
    lat,
    lon,
    merchant_lat,
    merchant_lon,
    target,
    {{ amount_bucket('amount') }} as amount_bucket,
    toDate(transaction_time) as transaction_date,
    toHour(transaction_time) as transaction_hour,
    toDayOfWeek(transaction_time) as day_of_week
FROM {{ source('transactions_db', 'transactions') }}
WHERE amount >= 0