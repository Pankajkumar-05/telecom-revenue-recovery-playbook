-- ============================================================
-- Telecom Churn + CLV Project
-- SQL Analytics Layer — 5 Business Queries
-- Author: Pankaj | Tools: PostgreSQL / SQLite
-- ============================================================

-- QUERY 1: Revenue at Risk by CLV Segment
SELECT
    clv_segment,
    COUNT(*)                                        AS customer_count,
    ROUND(AVG(clv_inr), 2)                         AS avg_clv_inr,
    ROUND(SUM(rar_inr), 2)                         AS total_revenue_at_risk,
    ROUND(AVG(churn_prob_band) * 100, 1)           AS avg_churn_pct,
    ROUND(AVG(monthly_inr), 2)                     AS avg_monthly_inr
FROM telco_enriched
GROUP BY clv_segment
ORDER BY total_revenue_at_risk DESC;

-- ─────────────────────────────────────────────────────────────

-- QUERY 2: Churn Rate by Contract Type × Tenure Band
SELECT
    contract,
    tenure_band,
    COUNT(*)                                              AS customers,
    SUM(churn_binary)                                     AS churned,
    ROUND(100.0 * SUM(churn_binary) / COUNT(*), 1)       AS churn_rate_pct,
    ROUND(SUM(rar_inr), 0)                                AS revenue_at_risk_inr
FROM telco_enriched
GROUP BY contract, tenure_band
ORDER BY churn_rate_pct DESC;

-- ─────────────────────────────────────────────────────────────

-- QUERY 3: Service Bundle Embedding Effect (with RANK)
SELECT
    service_count,
    COUNT(*)                                              AS customers,
    ROUND(100.0 * SUM(churn_binary) / COUNT(*), 1)       AS churn_rate_pct,
    ROUND(AVG(monthly_inr), 2)                            AS avg_monthly_inr,
    ROUND(AVG(clv_inr), 2)                                AS avg_clv_inr,
    RANK() OVER (
        ORDER BY SUM(churn_binary) * 1.0 / COUNT(*)
    )                                                     AS retention_rank
FROM telco_enriched
GROUP BY service_count
ORDER BY service_count;

-- ─────────────────────────────────────────────────────────────

-- QUERY 4: Retention Budget Optimiser
-- Which customers are worth a 15% discount offer?
-- Net Retention Value = (CLV × Churn_Prob × 40% response) − Discount Cost
WITH retention_calc AS (
    SELECT
        customer_id,
        clv_segment,
        clv_inr,
        monthly_inr,
        churn_prob_band,
        (clv_inr * churn_prob_band)              AS expected_loss_inr,
        (monthly_inr * 0.15 * 12)                AS discount_cost_yr_inr,
        (clv_inr * churn_prob_band * 0.40)
            - (monthly_inr * 0.15 * 12)          AS net_retention_value_inr
    FROM telco_enriched
)
SELECT
    clv_segment,
    COUNT(*)                                      AS customers_targeted,
    ROUND(SUM(discount_cost_yr_inr), 0)           AS total_discount_cost,
    ROUND(SUM(expected_loss_inr * 0.40), 0)       AS expected_revenue_saved,
    ROUND(
        (SUM(expected_loss_inr * 0.40) - SUM(discount_cost_yr_inr))
        / NULLIF(SUM(discount_cost_yr_inr), 0) * 100
    , 1)                                          AS net_roi_pct
FROM retention_calc
WHERE net_retention_value_inr > 0
GROUP BY clv_segment
ORDER BY expected_revenue_saved DESC;

-- ─────────────────────────────────────────────────────────────

-- QUERY 5: Payment Method Risk Profile
SELECT
    payment_method,
    COUNT(*)                                              AS customers,
    ROUND(100.0 * SUM(churn_binary) / COUNT(*), 1)       AS churn_rate_pct,
    ROUND(AVG(monthly_inr), 2)                            AS avg_bill_inr,
    ROUND(SUM(rar_inr), 0)                                AS total_at_risk_inr,
    RANK() OVER (
        ORDER BY SUM(churn_binary) * 1.0 / COUNT(*) DESC
    )                                                     AS risk_rank
FROM telco_enriched
GROUP BY payment_method
ORDER BY churn_rate_pct DESC;
