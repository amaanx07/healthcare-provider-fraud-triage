
-- 01_load_data.sql
-- Load the four training datasets into DuckDB.

CREATE OR REPLACE TABLE provider_labels AS
SELECT *
FROM read_csv_auto(
    'data/Train-1542865627584.csv',
    header = TRUE
);

CREATE OR REPLACE TABLE beneficiaries AS
SELECT *
FROM read_csv_auto(
    'data/Train_Beneficiarydata-1542865627584.csv',
    header = TRUE
);

CREATE OR REPLACE TABLE inpatient_claims AS
SELECT *
FROM read_csv_auto(
    'data/Train_Inpatientdata-1542865627584.csv',
    header = TRUE
);

CREATE OR REPLACE TABLE outpatient_claims AS
SELECT *
FROM read_csv_auto(
    'data/Train_Outpatientdata-1542865627584.csv',
    header = TRUE
);

-- Verify that all four tables were loaded.
SELECT 'provider_labels' AS table_name, COUNT(*) AS total_rows
FROM provider_labels
UNION ALL
SELECT 'beneficiaries', COUNT(*)
FROM beneficiaries
UNION ALL
SELECT 'inpatient_claims', COUNT(*)
FROM inpatient_claims
UNION ALL
SELECT 'outpatient_claims', COUNT(*)
FROM outpatient_claims;
