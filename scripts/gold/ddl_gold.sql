/*
===============================================================================
DDL Script: Create Gold Views
===============================================================================
Script Purpose:
    This script creates views for the Gold layer in the data warehouse.
    The Gold layer represents the final dimension and fact tables (Star Schema)

    Each view performs transformations and combines data from the Silver layer
    to produce a clean, enriched, and business-ready dataset.

Usage:
    - These views can be queried directly for analytics and reporting.
===============================================================================
*/

-- =============================================================================
-- Create Dimension: gold.dim_invoices
-- =============================================================================
if OBJECT_ID('gold.dim_invoices' , 'V') is not null
    drop view gold.dim_invoices;
go

create view gold.dim_invoices as 
    select
           ROW_NUMBER() OVER(ORDER BY invoice_no) as invoice_key
          ,inv.invoice_no as invoice_number
          ,app.appointment_id as appointment_id
          ,app.appt_date as appointment_date
          ,app.appt_time as appointment_time
          ,app.appt_type as appointment_type
          ,app.duration_min as appointment_duration_by_minute
          ,app.status as appointment_status
          ,pa.patient_ref as patient_reference
          ,pa.first_name as patient_first_name
          ,pa.last_name as patient_last_name
          ,pa.phone as patient_phone
          ,pa.sex as patient_sex
          ,pa.date_of_birth as patient_birthdate
          ,ins.insurer_code as insurer_code
          ,ins.coverage_rate as insurer_coverage_rate
          ,inv.gross_amount as invoice_gross_amount
          ,inv.insurer_paid as invoice_insurer_paid
          ,inv.patient_due as invoice_patient_due
          ,inv.payment_status as invoice_payment_status
          ,inv.invoice_date as invoice_date
    from silver.billing_invoices inv
     join silver.ehr_patients pa on pa.patient_ref = inv.patient_ref
     join silver.ehr_appointments app on app.appointment_id = inv.appointment_id
     join silver.billing_insurers ins on ins.insurer_code = inv.insurer_code;
go


-- =============================================================================
-- Create Dimension: gold.dim_appointments
-- =============================================================================
if OBJECT_ID('gold.dim_appointments' , 'V') is not null
    drop view gold.dim_appointments;
go

create view gold.dim_appointments as
select 
       ROW_NUMBER() over(order by app.appointment_id) as appointment_key
      ,app.appointment_id as appointment_id
      ,pa.patient_ref as patient_reference
      ,pa.first_name as patient_first_name
      ,pa.last_name as patient_last_name
      ,pa.sex as patient_sex
      ,pa.date_of_birth as patient_birthdate
      ,pa.phone as patient_phone
      ,pa.city as patient_city
      ,pa.insurer_code as patient_insurer_code
      ,doc.doctor_key as doctor_key
      ,doc.first_name as doctor_first_name
      ,doc.last_name as doctor_last_name
      ,doc.dept_id as doctor_department_id
      ,doc.phone as doctor_phone
      ,app.appt_date as appointment_date
      ,app.appt_time as appointment_time
      ,app.appt_type as appointment_type
      ,app.status as appointment_status
      ,app.duration_min as appointment_duration_by_minute
      ,app.notes as appointment_notes
from silver.ehr_appointments app
join silver.ehr_patients pa on pa.patient_ref = app.patient_ref
join silver.hr_doctors doc on doc.doctor_key = app.doctor_key;
go

-- =============================================================================
-- Create Dimension: gold.dim_doctors
-- =============================================================================
if OBJECT_ID('gold.dim_doctors' , 'V') is not null
    drop view gold.dim_doctors;
go

create view gold.dim_doctors as
select
       ROW_NUMBER() over(order by doc.doctor_key) as doctor_id
      ,doc.doctor_key  as doctor_key
      ,doc.first_name as doctor_first_name
      ,doc.last_name as doctor_last_name
      ,dep.dept_name as department_name
      ,dep.location as department_location
      ,doc.effective_from as doctor_effective_from_this_date
      ,doc.employment_type as doctor_employment_type
      ,doc.phone as doctor_phone
      ,doc.status_note as doctor_status_note
from silver.hr_doctors doc
join silver.hr_departments dep on dep.dept_id = doc.dept_id