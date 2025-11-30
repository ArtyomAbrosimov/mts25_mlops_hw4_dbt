{{
    config(
        materialized='table',
        tags=['marts']
    )
}}

WITH hourly_patterns AS (
    SELECT
        day_of_week,
        transaction_hour,
        COUNT(*) as total_transactions,
        countIf(target = 1) as fraud_transactions,
        SUM(amount) as total_amount,
        sumIf(amount, target = 1) as fraud_amount
    FROM {{ ref('stg_transactions') }}
    GROUP BY day_of_week, transaction_hour
)

SELECT
    CASE day_of_week
        WHEN 1 THEN 'Monday'
        WHEN 2 THEN 'Tuesday'
        WHEN 3 THEN 'Wednesday'
        WHEN 4 THEN 'Thursday'
        WHEN 5 THEN 'Friday'
        WHEN 6 THEN 'Saturday'
        WHEN 7 THEN 'Sunday'
    END as day_name,
    transaction_hour,
    total_transactions,
    fraud_transactions,
    total_amount,
    fraud_amount,
    fraud_transactions * 100.0 / total_transactions as fraud_rate,
    CASE
        WHEN fraud_transactions * 100.0 / total_transactions >
             AVG(fraud_transactions * 100.0 / total_transactions) OVER ()
        THEN 'HIGH_RISK'
        ELSE 'NORMAL'
    END as risk_level
FROM hourly_patterns
ORDER BY day_of_week, transaction_hour