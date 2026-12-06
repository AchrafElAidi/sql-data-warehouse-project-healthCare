/*
===============================================================================
Stored Procedure: Load Silver Layer (Bronze -> Silver)
===============================================================================
Script Purpose:
    This stored procedure performs the ETL (Extract, Transform, Load) process to
    populate the 'silver' schema tables from the 'bronze' schema.
    Actions Performed:
        - Truncates Silver tables.
        - Inserts transformed and cleansed data from Bronze into Silver tables.

Parameters:
    None.
      This stored procedure does not accept any parameters or return any values.

Usage Example:
    EXEC Silver.load_silver;
===============================================================================
*/

CREATE OR ALTER PROCEDURE silver.load_silver AS
BEGIN
    DECLARE @start_time DATETIME, @end_time DATETIME, @batch_start_time DATETIME, @batch_end_time DATETIME;
    BEGIN TRY
        SET @batch_start_time = GETDATE();
        PRINT '================================================';
        PRINT 'Loading Silver Layer';
        PRINT '================================================';

        PRINT '------------------------------------------------';
        PRINT 'Loading BILLING Tables';
        PRINT '------------------------------------------------';

        -- Loading silver.billing_insurers
        SET @start_time = GETDATE();
        PRINT '>> Truncating Table: silver.billing_insurers';
        TRUNCATE TABLE silver.billing_insurers;
        PRINT '>> Inserting Data Into: silver.billing_insurers';
        INSERT INTO silver.billing_insurers (
           insurer_code
          ,insurer_name
          ,coverage_rate
        )
        select insurer_code , insurer_name , coverage_rate
        from (select 
	        trim(insurer_code) insurer_code,
	        trim(insurer_name) insurer_name,
	        case 
		        when cast(replace(replace(replace(coverage_rate , '"' , '') , '%' ,'') ,',','.') as float) > 1 
		        then cast(replace(replace(replace(coverage_rate , '"' , '') , '%' ,'') ,',','.') as float) / 100
		        else cast(replace(replace(replace(coverage_rate , '"' , '') , '%' ,'') ,',','.') as float)
	        end coverage_rate,
            ROW_NUMBER() over(partition by trim(insurer_code) order by insurer_name) ranking
        from bronze.billing_insurers) t
        where ranking = 1;

        SET @end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';

        -- Loading silver.billing_invoices
        SET @start_time = GETDATE();
        PRINT '>> Truncating Table: silver.billing_invoices';
        TRUNCATE TABLE silver.billing_invoices;
        PRINT '>> Inserting Data Into: silver.billing_invoices';
        INSERT INTO silver.billing_invoices (
           invoice_no
          ,appointment_id
          ,patient_ref
          ,insurer_code
          ,gross_amount
          ,insurer_paid
          ,patient_due
          ,payment_status
          ,invoice_date
        )
        select 
                   invoice_no
                  ,appointment_id
                  ,case
                        when upper(patient_ref) like 'P-%' then upper(patient_ref)
                        when upper(patient_ref) like 'P0%' then upper(stuff(patient_ref,2,0,'-'))
                        when upper(patient_ref) like 'PAT%' then upper(replace(patient_ref,'AT','-'))
                        else null
                   end patient_ref
                  ,case
                        when replace(insurer_code , '.' , '') not in (select distinct insurer_code from bronze.billing_insurers) then null
                        else replace(insurer_code , '.' , '')
                   end insurer_code
                  ,ABS(TRY_CAST(
                        TRIM(REPLACE(REPLACE(REPLACE(gross_amount, '"', ''), '$', ''), 'MAD', ''))
                        AS decimal(18,2)
                    )) AS gross_amount
                  ,ABS(TRY_CAST(
                        TRIM(REPLACE(REPLACE(REPLACE(insurer_paid, '"', ''), '$', ''), 'MAD', ''))
                        AS decimal(18,2)
                    )) AS insurer_paid
                  ,ABS(TRY_CAST(
                        TRIM(REPLACE(REPLACE(REPLACE(patient_due, '"', ''), '$', ''), 'MAD', ''))
                        AS decimal(18,2)
                    )) AS patient_due
                  ,case
                        when upper(payment_status) like '%PAID%' then 'Paid'
                        when upper(payment_status) like '%REJECTED%' then 'Rejected'
                        when upper(payment_status) like '%PENDING%' then 'Pending'
                        when upper(payment_status) like '%PARTIAL%' then 'Partial'
                        when upper(payment_status) like '%WRITTEN%' then 'Written Off'
                        else 'N/A'
                   end payment_status
                  ,try_cast(stuff(stuff(right(replace(replace(replace(invoice_date , '/',''),'.',''),'-','') ,8) ,3,0,'-') ,6,0,'-') as date) invoice_date
            from bronze.billing_invoices;

        SET @end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';

        PRINT '------------------------------------------------';
        PRINT 'Loading EHR Tables';
        PRINT '------------------------------------------------';
        -- Loading ehr_appointments
        SET @start_time = GETDATE();
        PRINT '>> Truncating Table: silver.ehr_appointments';
        TRUNCATE TABLE silver.ehr_appointments;
        PRINT '>> Inserting Data Into: silver.ehr_appointments';
        INSERT INTO silver.ehr_appointments (
               appointment_id
              ,patient_ref
              ,doctor_key
              ,appt_date
              ,appt_time
              ,appt_type
              ,status
              ,duration_min
              ,notes
        )
       select
               appointment_id
              ,case
                    when upper(patient_ref) like 'P-%' then upper(patient_ref)
                    when upper(patient_ref) like 'P0%' then upper(stuff(patient_ref,2,0,'-'))
                    when upper(patient_ref) like 'PAT%' then upper(replace(patient_ref,'AT','-'))
                    else null
               end patient_ref
              ,right(doctor_key,3) doctor_key
              ,try_cast(replace(replace(replace(appt_date,'-',''),'/',''),'.','') as date) appt_date
              ,TRY_CONVERT(time, stuff(left(appt_time , 5),3,1,':')) appt_time
              ,lower(trim(appt_type)) appt_type
              ,case
                    when lower(trim(status)) like 'no%' or lower(trim(status)) is null then null
                    when lower(trim(status)) like 'don%' or lower(trim(status)) like 'comple%' then 'COMPLETED'
                    when lower(trim(status)) like 'can%' then 'CANCELED'
                    else upper(trim(status))
               end status
              ,case
                    when abs(duration_min) <1 or abs(duration_min) >720 then null
                    else abs(duration_min)
               end duration_min
              ,upper(notes) notes
        from bronze.ehr_appointments;

        SET @end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';


        -- Loading ehr_patients
        SET @start_time = GETDATE();
        PRINT '>> Truncating Table: silver.ehr_patients';
        TRUNCATE TABLE silver.ehr_patients;
        PRINT '>> Inserting Data Into: silver.ehr_patients';
        INSERT INTO silver.ehr_patients (
           patient_ref
          ,first_name
          ,last_name
          ,sex
          ,date_of_birth
          ,phone
          ,city
          ,insurer_code
          ,record_updated_on
          ,remarks
        )
        select
               case
                    when upper(patient_ref) like 'P-%' then upper(patient_ref)
                    when upper(patient_ref) like 'P0%' then upper(stuff(patient_ref,2,0,'-'))
                    when upper(patient_ref) like 'PAT%' then upper(replace(patient_ref,'AT','-'))
                    else null
               end patient_ref
              ,trim(first_name) first_name
              ,trim(last_name) last_name
              ,case
                    when lower(trim(sex)) like 'w%' or lower(trim(sex)) like 'f%' then 'Female'
                    when lower(trim(sex)) like 'm%' or lower(trim(sex)) like 'h%' then 'Male'
                    else 'N/A'
               end sex
              ,case
               when try_cast(replace(replace(date_of_birth,'.','-'),'/','-') as date)
                     > dateadd(year, -18, cast(getdate() as date))
                    then null
                else try_cast(replace(replace(date_of_birth,'.','-'),'/','-') as date)
               end as date_of_birth
              ,case 
		            when replace(replace(replace(replace(phone,' ',''),'-',''),'(',''),')','') like '0[67]________' then replace(replace(replace(replace(phone,' ',''),'-',''),'(',''),')','')
		            when replace(replace(replace(replace(phone,' ',''),'-',''),'(',''),')','') like '[67]________' then concat('0',replace(replace(replace(replace(phone,' ',''),'-',''),'(',''),')',''))
		            when replace(replace(replace(replace(phone,' ',''),'-',''),'(',''),')','') like '+212[67]________' then stuff(replace(replace(replace(replace(phone,' ',''),'-',''),'(',''),')',''),1,4,0)
		            else null
	            end phone
              ,case
		            when lower(trim(city)) like 'mar%' then 'Marrakech'
		            when lower(trim(city)) like 'mek%' then 'Meknes'
		            when lower(trim(city)) like 'f%' then 'Fes'
		            when lower(trim(city)) like 'rab%' then 'Rabat'
		            when lower(trim(city)) like 'tan%' then 'Tanger'
		            when lower(trim(city)) like 'cas%' then 'Casablanca'
		            when lower(trim(city)) like 'aga%' then 'Agadir'
		            when lower(trim(city)) like 'ouj%' then 'Oujda'
		            else 'N/A'
	            end city
              ,case
		            when trim(replace(insurer_code,'.','')) in (select insurer_code from bronze.billing_insurers) then upper(trim(replace(insurer_code,'.','')))
		            else null
	            end insurer_code
              ,coalesce(
			        TRY_CONVERT(date , record_updated_on , 3),	
			        TRY_CONVERT(date , record_updated_on , 4),	
			        TRY_CONVERT(date , record_updated_on , 5),	
			        TRY_CONVERT(date , record_updated_on , 103),	
			        TRY_CONVERT(date , record_updated_on , 104),	
			        TRY_CONVERT(date , record_updated_on , 105),
			        TRY_CONVERT(date , record_updated_on , 23),
			        TRY_CONVERT(date , record_updated_on , 111),
			        TRY_CONVERT(date , record_updated_on , 102),
			        TRY_CONVERT(date , record_updated_on , 112)
		        ) record_updated_on
              ,upper(trim(remarks)) remarks
        from bronze.ehr_patients;

        SET @end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';

        PRINT '------------------------------------------------';
        PRINT 'Loading HR Tables';
        PRINT '------------------------------------------------';
        -- Loading hr_departments
        SET @start_time = GETDATE();
        PRINT '>> Truncating Table: silver.hr_departments';
        TRUNCATE TABLE silver.hr_departments;
        PRINT '>> Inserting Data Into: silver.hr_departments';
        INSERT INTO silver.hr_departments (
           dept_id
          ,dept_name
          ,location
        )
        select 
	        dept_id,
	        trim(dept_name) dept_name ,
	        case
		        when location = 'a' then 'Buiding A'
		        when location = 'b' then 'Buiding B'
		        when location = 'c' then 'Buiding C'
		        else location
	        end location
        from bronze.hr_departments;
                SET @end_time = GETDATE();
                PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
                PRINT '>> -------------';

                -- Loading hr_doctors
                SET @start_time = GETDATE();
                PRINT '>> Truncating Table: silver.hr_doctors';
                TRUNCATE TABLE silver.hr_doctors;
                PRINT '>> Inserting Data Into: silver.hr_doctors';
                INSERT INTO silver.hr_doctors (
                   doctor_key
                  ,first_name
                  ,last_name
                  ,dept_id
                  ,effective_from
                  ,employment_type
                  ,phone
                  ,status_note
                )
                select 
               right(doctor_key,3) doctor_key
              ,case
		            when lower(TRIM(first_name)) like 'dr%' or lower(TRIM(first_name)) like 'pr%' then trim(substring(trim(first_name) , 4 , len(trim(first_name))))
		            else trim(first_name)
	            end first_name
              ,trim(last_name) last_name
              ,dept_id
              ,coalesce(
			        TRY_CONVERT(date , effective_from , 3),	
			        TRY_CONVERT(date , effective_from , 4),	
			        TRY_CONVERT(date , effective_from , 5),	
			        TRY_CONVERT(date , effective_from , 103),	
			        TRY_CONVERT(date , effective_from , 104),	
			        TRY_CONVERT(date , effective_from , 105),
			        TRY_CONVERT(date , effective_from , 23),
			        TRY_CONVERT(date , effective_from , 111),
			        TRY_CONVERT(date , effective_from , 102),
			        TRY_CONVERT(date , effective_from , 112)
		        ) effective_from
              ,case
			        when employment_type like 'f%' then 'Full-time'
			        when employment_type like 'p%' then 'Part-time'
			        else employment_type
		        end employment_type
              ,case 
		            when replace(replace(replace(replace(phone,' ',''),'-',''),'(',''),')','') like '0[67]________' then replace(replace(replace(replace(phone,' ',''),'-',''),'(',''),')','')
		            when replace(replace(replace(replace(phone,' ',''),'-',''),'(',''),')','') like '[67]________' then concat('0',replace(replace(replace(replace(phone,' ',''),'-',''),'(',''),')',''))
		            when replace(replace(replace(replace(phone,' ',''),'-',''),'(',''),')','') like '+212[67]________' then stuff(replace(replace(replace(replace(phone,' ',''),'-',''),'(',''),')',''),1,4,0)
		            else null
	            end phone
              ,status_note
        from bronze.hr_doctors;
        SET @end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';


        SET @batch_end_time = GETDATE();
        PRINT '=========================================='
        PRINT 'Loading Silver Layer is Completed';
        PRINT '   - Total Load Duration: ' + CAST(DATEDIFF(SECOND, @batch_start_time, @batch_end_time) AS NVARCHAR) + ' seconds';
        PRINT '=========================================='

    END TRY
    BEGIN CATCH
        PRINT '=========================================='
        PRINT 'ERROR OCCURRED DURING LOADING SILVER LAYER'
        PRINT 'Error Message: ' + ERROR_MESSAGE();
        PRINT 'Error Number: ' + CAST (ERROR_NUMBER() AS NVARCHAR);
        PRINT 'Error State: ' + CAST (ERROR_STATE() AS NVARCHAR);
        PRINT '=========================================='
    END CATCH
END
