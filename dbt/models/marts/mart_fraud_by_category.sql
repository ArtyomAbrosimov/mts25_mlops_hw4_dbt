{{
    config(
        materialized='table'
    )
}}

WITH category_stats AS (
    SELECT
        cat_id,
        COUNT(*) as transaction_count,
        countIf(target = 1) as fraud_count,
        SUM(amount) as total_amount,
        sumIf(amount, target = 1) as fraud_amount
    FROM {{ ref('stg_transactions') }}
    GROUP BY cat_id
)

SELECT
    cat_id,
    transaction_count,
    fraud_count,
    total_amount,
    fraud_amount,
    fraud_count * 100.0 / transaction_count as fraud_rate
FROM category_stats
ORDER BY fraud_rate DESC