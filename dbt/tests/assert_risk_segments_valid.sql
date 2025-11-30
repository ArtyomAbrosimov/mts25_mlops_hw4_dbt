SELECT *
FROM {{ ref('mart_customer_risk_profile') }}
WHERE risk_segment NOT IN ('HIGH', 'MEDIUM', 'LOW')