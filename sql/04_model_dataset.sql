-- 04_model_dataset.sql
-- Prepare the final dataset for machine learning.

CREATE OR REPLACE TABLE model_dataset AS

SELECT
    Provider,

    total_claims,
    unique_beneficiaries,
    total_reimbursement,
    average_beneficiary_age,

    share_inpatient,
    avg_ip_claim_amt,
    avg_op_claim_amt,
    max_claim_amt,
    n_physicians,
    avg_claim_days,
    share_after_death,
    avg_chronic_cnt,
    COALESCE(
    avg_deductible,
    (SELECT MEDIAN(avg_deductible) FROM provider_features)
    ) AS avg_deductible,

    claims_per_bene,
    same_day_repeat_rate,
    avg_claim_amt,
    claims_per_physician,

   CASE
        WHEN PotentialFraud = TRUE THEN 1
        WHEN PotentialFraud = FALSE THEN 0
        ELSE NULL
    END AS PotentialFraud

FROM provider_features
ORDER BY Provider;


-- Verify the modelling dataset.

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT Provider) AS unique_providers,
    SUM(PotentialFraud) AS fraud_label_count
FROM model_dataset;