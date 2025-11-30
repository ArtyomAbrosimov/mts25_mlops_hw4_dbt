{{
    config(
        materialized='table'
    )
}}

WITH daily_state AS (
    SELECT
        transaction_date,
        us_state,
        COUNT(*) as transaction_count,
        SUM(amount) as total_amount,
        AVG(amount) as avg_amount,
        quantile(0.95)(amount) as p95_amount,
        countIf(amount > 100) as large_transaction_count
    FROM {{ ref('stg_transactions') }}
    GROUP BY transaction_date, us_state
)

SELECT
    transaction_date,
    us_state,
    transaction_count,
    total_amount,
    avg_amount,
    p95_amount,
    large_transaction_count,
    large_transaction_count * 100.0 / transaction_count as large_transaction_percent
FROM daily_state