/*
===============================================================================
Silver quality checks
===============================================================================
Every query is written so that  "no rows returned = pass".
Run after:  EXEC silver.load_silver;
===============================================================================
*/
USE ClinicDW;
GO

-- 1. Primary keys are unique (should already be guaranteed by constraints)
SELECT patient_id, effective_date, COUNT(*) AS n
FROM silver.ehr_patient_versions GROUP BY patient_id, effective_date HAVING COUNT(*) > 1;

SELECT invoice_no, COUNT(*) AS n FROM silver.billing_invoices GROUP BY invoice_no HAVING COUNT(*) > 1;

-- 2. No unwanted spaces / non-standard casing in standardised text columns
SELECT 'patients' AS tbl, patient_id FROM silver.ehr_patient_versions
WHERE first_name <> TRIM(first_name) OR last_name <> TRIM(last_name) OR city <> TRIM(city);

-- 3. Only the allowed domain values survived standardisation
SELECT DISTINCT sex     FROM silver.ehr_patient_versions WHERE sex NOT IN ('Male', 'Female', 'n/a');
SELECT DISTINCT status  FROM silver.ehr_appointments     WHERE status NOT IN ('Completed', 'Cancelled', 'No-Show', 'Scheduled', 'Unknown');
SELECT DISTINCT city    FROM silver.ehr_patient_versions
WHERE city NOT IN ('Meknes', 'Fes', 'Casablanca', 'Rabat', 'Marrakech', 'Tangier', 'Agadir', 'Oujda', 'Unknown');
SELECT DISTINCT insurer_code FROM silver.ehr_patient_versions
WHERE insurer_code NOT IN ('CNSS', 'CNOPS', 'AXA', 'SAHAM', 'WAFA', 'NONE', 'UNKNOWN');

-- 4. Dates are in a sane range
SELECT patient_id, birth_date FROM silver.ehr_patient_versions
WHERE birth_date < '1900-01-02' OR birth_date > CAST(GETDATE() AS DATE);

SELECT appointment_id, appt_date FROM silver.ehr_appointments
WHERE appt_date < '2019-01-01' OR appt_date > '2027-12-31';

-- 5. Durations and amounts
SELECT appointment_id, duration_min FROM silver.ehr_appointments
WHERE duration_min IS NOT NULL AND duration_min NOT BETWEEN 5 AND 180;

SELECT invoice_no FROM silver.billing_invoices
WHERE gross_amount < 0 OR insurer_paid < 0 OR patient_due < 0;

-- 6. Reconciled invoices really reconcile
SELECT invoice_no, gross_amount, insurer_paid, patient_due FROM silver.billing_invoices
WHERE is_reconciled = 1 AND ABS(gross_amount - (insurer_paid + patient_due)) > 0.05;

-- 7. History is contiguous: no patient has two versions with the same effective date
--    and no version is a "non-change" of the previous one
WITH x AS (
    SELECT patient_id, city, insurer_code,
           LAG(city)         OVER (PARTITION BY patient_id ORDER BY effective_date) AS pc,
           LAG(insurer_code) OVER (PARTITION BY patient_id ORDER BY effective_date) AS pi
    FROM silver.ehr_patient_versions
)
SELECT * FROM x WHERE pc IS NOT NULL AND city = pc AND insurer_code = pi;

-- 8. Informational (NOT pass/fail): how much did we flag?
SELECT 'appointments flagged' AS metric,
       SUM(CASE WHEN dq_flags <> '' THEN 1 ELSE 0 END) AS flagged, COUNT(*) AS total
FROM silver.ehr_appointments
UNION ALL
SELECT 'invoices flagged', SUM(CASE WHEN dq_flags <> '' THEN 1 ELSE 0 END), COUNT(*) FROM silver.billing_invoices
UNION ALL
SELECT 'rejected rows', COUNT(*), NULL FROM silver.dq_rejects;
