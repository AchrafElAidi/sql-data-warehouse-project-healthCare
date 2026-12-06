/*
===============================================================================
Gold quality checks   ("no rows returned = pass" unless stated)
===============================================================================
*/
USE ClinicDW;
GO

-- 1. Surrogate keys are unique
SELECT patient_key, COUNT(*) FROM gold.dim_patients GROUP BY patient_key HAVING COUNT(*) > 1;
SELECT doctor_key,  COUNT(*) FROM gold.dim_doctors  GROUP BY doctor_key  HAVING COUNT(*) > 1;

-- 2. SCD2 integrity: exactly one current row per business key
SELECT patient_id, SUM(is_current) AS current_rows FROM gold.dim_patients
GROUP BY patient_id HAVING SUM(is_current) <> 1;
SELECT doctor_id, SUM(is_current) AS current_rows FROM gold.dim_doctors
GROUP BY doctor_id HAVING SUM(is_current) <> 1;

-- 3. SCD2 integrity: no overlapping validity ranges for the same patient / doctor
SELECT a.patient_id, a.valid_from, a.valid_to, b.valid_from AS other_from
FROM gold.dim_patients a
JOIN gold.dim_patients b
  ON a.patient_id = b.patient_id AND a.patient_key < b.patient_key
 AND a.valid_from <= b.valid_to AND b.valid_from <= a.valid_to;

SELECT a.doctor_id, a.valid_from, a.valid_to
FROM gold.dim_doctors a
JOIN gold.dim_doctors b
  ON a.doctor_id = b.doctor_id AND a.doctor_key < b.doctor_key
 AND a.valid_from <= b.valid_to AND b.valid_from <= a.valid_to;

-- 4. SCD2 integrity: no gaps (each version starts the day after the previous ends)
WITH x AS (
    SELECT patient_id, valid_from,
           LAG(valid_to) OVER (PARTITION BY patient_id ORDER BY valid_from) AS prev_to
    FROM gold.dim_patients WHERE patient_id <> -1
)
SELECT * FROM x WHERE prev_to IS NOT NULL AND DATEADD(DAY, 1, prev_to) <> valid_from;

-- 5. Fact grain: one row per appointment / invoice - joining to SCD2 dims must NOT fan out
SELECT appointment_id, COUNT(*) FROM gold.fact_appointments GROUP BY appointment_id HAVING COUNT(*) > 1;
SELECT invoice_no,     COUNT(*) FROM gold.fact_billing      GROUP BY invoice_no     HAVING COUNT(*) > 1;

-- 6. Row counts: facts must equal silver (nothing lost, nothing duplicated)
SELECT 'appointments' AS tbl,
       (SELECT COUNT(*) FROM silver.ehr_appointments) AS silver_rows,
       (SELECT COUNT(*) FROM gold.fact_appointments)  AS gold_rows
WHERE (SELECT COUNT(*) FROM silver.ehr_appointments) <> (SELECT COUNT(*) FROM gold.fact_appointments)
UNION ALL
SELECT 'invoices',
       (SELECT COUNT(*) FROM silver.billing_invoices),
       (SELECT COUNT(*) FROM gold.fact_billing)
WHERE (SELECT COUNT(*) FROM silver.billing_invoices) <> (SELECT COUNT(*) FROM gold.fact_billing);

-- 7. Every fact key exists in its dimension
SELECT f.appointment_id FROM gold.fact_appointments f
LEFT JOIN gold.dim_patients p ON p.patient_key = f.patient_key WHERE p.patient_key IS NULL;
SELECT f.appointment_id FROM gold.fact_appointments f
LEFT JOIN gold.dim_doctors d ON d.doctor_key = f.doctor_key WHERE d.doctor_key IS NULL;
SELECT f.appointment_id FROM gold.fact_appointments f
LEFT JOIN gold.dim_date dt ON dt.date_key = f.date_key WHERE dt.date_key IS NULL;

-- 8. Informational: how many facts landed on the Unknown member?
SELECT 'appointments -> unknown patient' AS metric, COUNT(*) AS n FROM gold.fact_appointments WHERE patient_key = -1
UNION ALL SELECT 'appointments -> unknown doctor',  COUNT(*) FROM gold.fact_appointments WHERE doctor_key  = -1
UNION ALL SELECT 'appointments -> unknown date',    COUNT(*) FROM gold.fact_appointments WHERE date_key    = -1
UNION ALL SELECT 'invoices -> unknown patient',     COUNT(*) FROM gold.fact_billing     WHERE patient_key = -1
UNION ALL SELECT 'invoices not reconciled',         COUNT(*) FROM gold.fact_billing     WHERE is_reconciled = 0;
