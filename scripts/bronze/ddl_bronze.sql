/*
===============================================================================
Bronze layer: raw landing tables
===============================================================================
Every column is NVARCHAR so that NOTHING is rejected on load. All typing and
cleaning happens in silver. Column names mirror the source CSV headers.
===============================================================================
*/
USE HealthCareWarehouse;
GO

-- ---------- EHR (clinical system) ----------
IF OBJECT_ID('bronze.ehr_patients', 'U') IS NOT NULL DROP TABLE bronze.ehr_patients;
CREATE TABLE bronze.ehr_patients (
    patient_ref        NVARCHAR(200),
    first_name         NVARCHAR(200),
    last_name          NVARCHAR(200),
    sex                NVARCHAR(200),
    date_of_birth      NVARCHAR(200),
    phone              NVARCHAR(200),
    city               NVARCHAR(200),
    insurer_code       NVARCHAR(200),
    record_updated_on  NVARCHAR(200),
    remarks            NVARCHAR(200)
);
GO

IF OBJECT_ID('bronze.ehr_appointments', 'U') IS NOT NULL DROP TABLE bronze.ehr_appointments;
CREATE TABLE bronze.ehr_appointments (
    appointment_id  NVARCHAR(200),
    patient_ref     NVARCHAR(200),
    doctor_key      NVARCHAR(200),
    appt_date       NVARCHAR(200),
    appt_time       NVARCHAR(200),
    appt_type       NVARCHAR(200),
    status          NVARCHAR(200),
    duration_min    NVARCHAR(200),
    notes           NVARCHAR(200)
);
GO

-- ---------- Billing (finance system) ----------
IF OBJECT_ID('bronze.billing_invoices', 'U') IS NOT NULL DROP TABLE bronze.billing_invoices;
CREATE TABLE bronze.billing_invoices (
    invoice_no      NVARCHAR(200),
    appointment_id  NVARCHAR(200),
    patient_ref     NVARCHAR(200),
    insurer_code    NVARCHAR(200),
    gross_amount    NVARCHAR(200),
    insurer_paid    NVARCHAR(200),
    patient_due     NVARCHAR(200),
    payment_status  NVARCHAR(200),
    invoice_date    NVARCHAR(200)
);
GO

IF OBJECT_ID('bronze.billing_insurers', 'U') IS NOT NULL DROP TABLE bronze.billing_insurers;
CREATE TABLE bronze.billing_insurers (
    insurer_code   NVARCHAR(200),
    insurer_name   NVARCHAR(200),
    coverage_rate  NVARCHAR(200)
);
GO

-- ---------- HR ----------
IF OBJECT_ID('bronze.hr_doctors', 'U') IS NOT NULL DROP TABLE bronze.hr_doctors;
CREATE TABLE bronze.hr_doctors (
    doctor_key       NVARCHAR(200),
    first_name       NVARCHAR(200),
    last_name        NVARCHAR(200),
    dept_id          NVARCHAR(200),
    effective_from   NVARCHAR(200),
    employment_type  NVARCHAR(200),
    phone            NVARCHAR(200),
    status_note      NVARCHAR(200)
);
GO

IF OBJECT_ID('bronze.hr_departments', 'U') IS NOT NULL DROP TABLE bronze.hr_departments;
CREATE TABLE bronze.hr_departments (
    dept_id    NVARCHAR(200),
    dept_name  NVARCHAR(200),
    location   NVARCHAR(200)
);
GO
