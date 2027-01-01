
-- 03_provider_features.sql
-- Create one row of features for each healthcare provider.

CREATE OR REPLACE TABLE provider_features AS

WITH provider_claim_summary AS (
    SELECT
        Provider,
        COUNT(*) AS total_claims,
        COUNT(DISTINCT BeneID) AS unique_beneficiaries,
        SUM(InscClaimAmtReimbursed) AS total_reimbursement
    FROM enriched_claims
    GROUP BY Provider
),

provider_age_summary AS (
    SELECT
        Provider,
        AVG(
            DATE_DIFF(
                'year',
                TRY_CAST(DOB AS DATE),
                DATE '2009-12-01'
            )
        ) AS average_beneficiary_age
    FROM enriched_claims
    WHERE DOB IS NOT NULL
    GROUP BY Provider
),

provider_behaviour_summary AS (
    SELECT
        Provider,

        AVG(CASE WHEN claim_type = 'IP' THEN 1.0 ELSE 0 END)
            AS share_inpatient,

        COALESCE(
            AVG(CASE WHEN claim_type = 'IP'
                THEN InscClaimAmtReimbursed END), 0
        ) AS avg_ip_claim_amt,

        COALESCE(
            AVG(CASE WHEN claim_type = 'OP'
                THEN InscClaimAmtReimbursed END), 0
        ) AS avg_op_claim_amt,

        MAX(InscClaimAmtReimbursed) AS max_claim_amt,

        COUNT(DISTINCT AttendingPhysician) AS n_physicians,

        AVG(DATE_DIFF('day', ClaimStartDt, ClaimEndDt))
            AS avg_claim_days,

        AVG(
            CASE
                WHEN TRY_CAST(DOD AS DATE) IS NOT NULL
                 AND ClaimStartDt > TRY_CAST(DOD AS DATE)
                THEN 1.0
                ELSE 0
            END
        ) AS share_after_death,

        AVG(
            (
                (ChronicCond_Alzheimer = 1)::INT +
                (ChronicCond_Heartfailure = 1)::INT +
                (ChronicCond_KidneyDisease = 1)::INT +
                (ChronicCond_Cancer = 1)::INT +
                (ChronicCond_ObstrPulmonary = 1)::INT +
                (ChronicCond_Depression = 1)::INT +
                (ChronicCond_Diabetes = 1)::INT +
                (ChronicCond_IschemicHeart = 1)::INT +
                (ChronicCond_Osteoporasis = 1)::INT +
                (ChronicCond_rheumatoidarthritis = 1)::INT +
                (ChronicCond_stroke = 1)::INT
            )
        ) AS avg_chronic_cnt,

        AVG(TRY_CAST(DeductibleAmtPaid AS DOUBLE))
            AS avg_deductible

    FROM enriched_claims
    GROUP BY Provider
),

provider_additional_features AS (
    WITH provider_summary AS (
        SELECT
            Provider,
            COUNT(*) AS total_claims,
            COUNT(DISTINCT BeneID) AS unique_beneficiaries,
            AVG(InscClaimAmtReimbursed) AS avg_claim_amt
        FROM enriched_claims
        GROUP BY Provider
    ),

    repeated_claims AS (
        SELECT
            Provider,
            SUM(claim_count - 1) AS same_day_repeat_claims
        FROM (
            SELECT
                Provider,
                BeneID,
                ClaimStartDt,
                COUNT(*) AS claim_count
            FROM enriched_claims
            GROUP BY Provider, BeneID, ClaimStartDt
            HAVING COUNT(*) > 1
        ) repeated
        GROUP BY Provider
    )

    SELECT
        ps.Provider,

        ps.total_claims * 1.0
            / ps.unique_beneficiaries AS claims_per_bene,

        COALESCE(rc.same_day_repeat_claims, 0) * 1.0
            / ps.total_claims AS same_day_repeat_rate,

        ps.avg_claim_amt

    FROM provider_summary ps
    LEFT JOIN repeated_claims rc
        ON ps.Provider = rc.Provider
)

SELECT
    pcs.Provider,
    pcs.total_claims,
    pcs.unique_beneficiaries,
    pcs.total_reimbursement,

    pas.average_beneficiary_age,

    pbs.share_inpatient,
    pbs.avg_ip_claim_amt,
    pbs.avg_op_claim_amt,
    pbs.max_claim_amt,
    pbs.n_physicians,
    pbs.avg_claim_days,
    pbs.share_after_death,
    pbs.avg_chronic_cnt,
    pbs.avg_deductible,

    pl.PotentialFraud,

    paf.claims_per_bene,
    paf.same_day_repeat_rate,
    paf.avg_claim_amt,

    pcs.total_claims * 1.0
        / NULLIF(pbs.n_physicians, 0) AS claims_per_physician

FROM provider_claim_summary pcs

LEFT JOIN provider_age_summary pas
    ON pcs.Provider = pas.Provider

LEFT JOIN provider_behaviour_summary pbs
    ON pcs.Provider = pbs.Provider

LEFT JOIN provider_additional_features paf
    ON pcs.Provider = paf.Provider

LEFT JOIN provider_labels pl
    ON pcs.Provider = pl.Provider;


-- Verify the provider-level feature table.

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT Provider) AS unique_providers,
    COUNT(*) - COUNT(DISTINCT Provider) AS duplicate_providers,
    COUNT(*) FILTER (WHERE PotentialFraud IS NULL) AS missing_labels
FROM provider_features;
