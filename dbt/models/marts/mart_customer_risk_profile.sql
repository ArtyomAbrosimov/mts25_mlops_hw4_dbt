{{
    config(
        materialized='table',
        tags=['marts']
    )
}}

WITH customer_stats AS (
    SELECT
        name_1,
        name_2,
        COUNT(*) as transaction_count,
        countIf(target = 1) as fraud_count,
        SUM(amount) as total_amount,
        AVG(amount) as avg_amount,
        MAX(amount) as max_amount
    FROM {{ ref('stg_transactions') }}
    GROUP BY name_1, name_2
),

customer_risk_segmentation AS (
    SELECT
        name_1,
        name_2,
        transaction_count,
        fraud_count,
        total_amount,
        avg_amount,
        max_amount,
        fraud_count * 100.0 / transaction_count as fraud_rate,
        CASE
            WHEN fraud_count * 100.0 / transaction_count > 10 THEN 'HIGH'
            WHEN fraud_count * 100.0 / transaction_count > 5 THEN 'MEDIUM'
            ELSE 'LOW'
        END as risk_segment
    FROM customer_stats
)

SELECT
    name_1 as first_name,
    name_2 as last_name,
    transaction_count,
    fraud_count,
    total_amount,
    avg_amount,
    max_amount,
    fraud_rate,
    risk_segment
FROM customer_risk_segmentation
ORDER BY fraud_rate DESC