{{
    config(
        materialized='table'
    )
}}

WITH state_stats AS (
    SELECT
        us_state,
        COUNT(*) as transaction_count,
        countIf(target = 1) as fraud_count,
        COUNT(DISTINCT name_1, name_2) as unique_customers,
        COUNT(DISTINCT merch) as unique_merchants,
        SUM(amount) as total_amount,
        sumIf(amount, target = 1) as fraud_amount
    FROM {{ ref('stg_transactions') }}
    GROUP BY us_state
)

SELECT
    us_state,
    transaction_count,
    fraud_count,
    unique_customers,
    unique_merchants,
    total_amount,
    fraud_amount,
    fraud_count * 100.0 / transaction_count as fraud_rate
FROM state_stats
ORDER BY fraud_rate DESC