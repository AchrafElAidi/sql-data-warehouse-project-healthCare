/*
===============================================================================
DDL Script: Create Silver Tables
===============================================================================
Script Purpose:
    This script creates tables in the 'silver' schema, dropping existing tables
    if they already exist.
      Run this script to re-define the DDL structure of 'silver' Tables
===============================================================================
*/
IF OBJECT_ID('silver.billing_insurers', 'U') IS NOT NULL
    DROP TABLE silver.billing_insurers;
GO

create table silver.billing_insurers (
       insurer_code nvarchar(50)
      ,insurer_name nvarchar(50)
      ,coverage_rate decimal(3,2)
      ,dwh_create_date    DATETIME2 DEFAULT GETDATE()
);
go

IF OBJECT_ID('silver.billing_invoices', 'U') IS NOT NULL
    DROP TABLE silver.billing_invoices;
GO

create table silver.billing_invoices (
       invoice_no nvarchar(50)
      ,appointment_id nvarchar(50)
      ,patient_ref nvarchar(50)
      ,insurer_code nvarchar(50)
      ,gross_amount float
      ,insurer_paid float
      ,patient_due float
      ,payment_status nvarchar(50)
      ,invoice_date date
      ,dwh_create_date    DATETIME2 DEFAULT GETDATE()
);
go

IF OBJECT_ID('silver.ehr_appointments', 'U') IS NOT NULL
    DROP TABLE silver.ehr_appointments;
GO

create table silver.ehr_appointments (
       appointment_id nvarchar(50)
      ,patient_ref nvarchar(50)
      ,doctor_key int
      ,appt_date date
      ,appt_time time
      ,appt_type nvarchar(50)
      ,status nvarchar(50)
      ,duration_min int
      ,notes nvarchar(50)
      ,dwh_create_date    DATETIME2 DEFAULT GETDATE()
);
go

IF OBJECT_ID('silver.ehr_patients', 'U') IS NOT NULL
    DROP TABLE silver.ehr_patients;
GO

create table silver.ehr_patients (
       patient_ref nvarchar(50)
      ,first_name nvarchar(50)
      ,last_name nvarchar(50)
      ,sex nvarchar(50)
      ,date_of_birth date
      ,phone int
      ,city nvarchar(50)
      ,insurer_code nvarchar(50)
      ,record_updated_on date
      ,remarks nvarchar(50)
      ,dwh_create_date    DATETIME2 DEFAULT GETDATE()
);
go

IF OBJECT_ID('silver.hr_departments', 'U') IS NOT NULL
    DROP TABLE silver.hr_departments;
GO

create table silver.hr_departments (
       dept_id int 
      ,dept_name nvarchar(50)
      ,location nvarchar(50)
      ,dwh_create_date    DATETIME2 DEFAULT GETDATE()
);
go

IF OBJECT_ID('silver.hr_doctors', 'U') IS NOT NULL
    DROP TABLE silver.hr_doctors;
GO

create table silver.hr_doctors (
       doctor_key int
      ,first_name nvarchar(50)
      ,last_name nvarchar(50)
      ,dept_id int
      ,effective_from date
      ,employment_type nvarchar(50)
      ,phone int
      ,status_note nvarchar(50)
      ,dwh_create_date    DATETIME2 DEFAULT GETDATE()
);
go