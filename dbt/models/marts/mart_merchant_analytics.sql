{{
    config(
        materialized='table',
        tags=['marts']
    )
}}

WITH merchant_stats AS (
    SELECT
        merch as merchant_name,
        COUNT(*) as transaction_count,
        countIf(target = 1) as fraud_count,
        SUM(amount) as total_amount,
        AVG(amount) as avg_transaction_amount,
        COUNT(DISTINCT name_1, name_2) as unique_customers,
        COUNT(DISTINCT cat_id) as unique_categories
    FROM {{ ref('stg_transactions') }}
    GROUP BY merch
),

merchant_risk_analysis AS (
    SELECT
        merchant_name,
        transaction_count,
        fraud_count,
        total_amount,
        avg_transaction_amount,
        unique_customers,
        unique_categories,
        fraud_count * 100.0 / transaction_count as fraud_rate,
        total_amount / transaction_count as revenue_per_transaction,
        CASE
            WHEN fraud_count * 100.0 / transaction_count > 8 THEN 'HIGH_RISK'
            WHEN fraud_count * 100.0 / transaction_count > 4 THEN 'MEDIUM_RISK'
            ELSE 'LOW_RISK'
        END as risk_flag,
        CASE
            WHEN avg_transaction_amount > 200 AND fraud_count * 100.0 / transaction_count > 5 THEN 'SUSPICIOUS'
            ELSE 'NORMAL'
        END as suspicious_flag
    FROM merchant_stats
    WHERE transaction_count >= 10  -- исключаем мерчантов с малым количеством транзакций
)

SELECT
    merchant_name,
    transaction_count,
    fraud_count,
    total_amount,
    avg_transaction_amount,
    unique_customers,
    unique_categories,
    fraud_rate,
    revenue_per_transaction,
    risk_flag,
    suspicious_flag
FROM merchant_risk_analysis
ORDER BY fraud_rate DESC, total_amount DESC