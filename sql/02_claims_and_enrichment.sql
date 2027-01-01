
-- 02_claims_and_enrichment.sql
-- Combine inpatient and outpatient claims.

CREATE OR REPLACE TABLE claims AS

SELECT
    BeneID,
    ClaimID,
    Provider,
    ClaimStartDt,
    ClaimEndDt,
    InscClaimAmtReimbursed,
    DeductibleAmtPaid,
    AttendingPhysician,
    'IP' AS claim_type
FROM inpatient_claims

UNION ALL

SELECT
    BeneID,
    ClaimID,
    Provider,
    ClaimStartDt,
    ClaimEndDt,
    InscClaimAmtReimbursed,
    DeductibleAmtPaid,
    AttendingPhysician,
    'OP' AS claim_type
FROM outpatient_claims;


-- Attach beneficiary information to each claim.

CREATE OR REPLACE TABLE enriched_claims AS

SELECT
    c.*,
    b.DOB,
    b.DOD,
    b.Gender,
    b.Race,
    b.RenalDiseaseIndicator,
    b.State,
    b.County,
    b.ChronicCond_Alzheimer,
    b.ChronicCond_Heartfailure,
    b.ChronicCond_KidneyDisease,
    b.ChronicCond_Cancer,
    b.ChronicCond_ObstrPulmonary,
    b.ChronicCond_Depression,
    b.ChronicCond_Diabetes,
    b.ChronicCond_IschemicHeart,
    b.ChronicCond_Osteoporasis,
    b.ChronicCond_rheumatoidarthritis,
    b.ChronicCond_stroke
FROM claims c

LEFT JOIN beneficiaries b
    ON c.BeneID = b.BeneID;


-- Verify total claims.

SELECT
    claim_type,
    COUNT(*) AS total_claims
FROM claims
GROUP BY claim_type
ORDER BY claim_type;


-- Verify enriched claims.

SELECT
    COUNT(*) AS total_enriched_claims,
    COUNT(DISTINCT Provider) AS total_providers,
    COUNT(DISTINCT BeneID) AS total_beneficiaries
FROM enriched_claims;
