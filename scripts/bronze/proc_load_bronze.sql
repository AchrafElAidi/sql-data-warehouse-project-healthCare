/*
===============================================================================
Stored Procedure: Load Bronze Layer (Source -> Bronze)
===============================================================================
Script Purpose:
    This stored procedure loads data into the 'bronze' schema from external CSV files.
    It performs the following actions:
    - Truncates the bronze tables before loading data.
    - Uses the `BULK INSERT` command to load data from csv Files to bronze tables.

Parameters:
    None.
      This stored procedure does not accept any parameters or return any values.

Usage Example:
    EXEC bronze.load_bronze;

Note:
    The BULK INSERT paths point to 'C:\Users\HP\Desktop\data-engineering\SQL\sql-data-warehouse-project-main\sql-data-warehouse-project-healthCare\datasets'.
    Change them to the folder where you saved the datasets.
===============================================================================
*/
CREATE OR ALTER PROCEDURE bronze.load_bronze
AS
BEGIN
    DECLARE @start_time AS DATETIME, @end_time AS DATETIME, @batch_start_time AS DATETIME, @batch_end_time AS DATETIME;
    BEGIN TRY
        SET @batch_start_time = GETDATE();
        PRINT '================================================';
        PRINT 'Loading Bronze Layer';
        PRINT '================================================';
        PRINT '================================================';
        PRINT 'Loading billing Tables';
        PRINT '================================================';
        -- 1
        SET @start_time = getdate();
        PRINT 'Truncating table : bronze.billing_insurers';
        TRUNCATE TABLE bronze.billing_insurers;
        PRINT 'Inserting into table : bronze.billing_insurers';
        BULK INSERT bronze.billing_insurers FROM 'C:\Users\HP\Desktop\data-engineering\SQL\sql-data-warehouse-project-main\sql-data-warehouse-project-healthCare\datasets\source_billing\insurers.csv'
            WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', TABLOCK);
        SET @end_time = GETDATE();
        PRINT 'load duration : ' + CAST (datediff(second, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';
        -- 2
        SET @start_time = getdate();
        PRINT 'Truncating table : bronze.billing_invoices';
        TRUNCATE TABLE bronze.billing_invoices;
        PRINT 'Inserting into table : bronze.billing_invoices';
        BULK INSERT bronze.billing_invoices FROM 'C:\Users\HP\Desktop\data-engineering\SQL\sql-data-warehouse-project-main\sql-data-warehouse-project-healthCare\datasets\source_billing\invoices.csv'
            WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', TABLOCK);
        SET @end_time = GETDATE();
        PRINT 'load duration : ' + CAST (datediff(second, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';
        -- 3
        SET @start_time = getdate();
        PRINT 'Truncating table : bronze.ehr_appointments';
        TRUNCATE TABLE bronze.ehr_appointments;
        PRINT 'Inserting into table : bronze.ehr_appointments';
        BULK INSERT bronze.ehr_appointments FROM 'C:\Users\HP\Desktop\data-engineering\SQL\sql-data-warehouse-project-main\sql-data-warehouse-project-healthCare\datasets\source_ehr\appointments.csv'
            WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', TABLOCK);
        SET @end_time = GETDATE();
        PRINT 'load duration : ' + CAST (datediff(second, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';
        -- 4
        SET @start_time = getdate();
        PRINT 'Truncating table : bronze.ehr_patients';
        TRUNCATE TABLE bronze.ehr_patients;
        PRINT 'Inserting into table : bronze.ehr_patients';
        BULK INSERT bronze.ehr_patients FROM 'C:\Users\HP\Desktop\data-engineering\SQL\sql-data-warehouse-project-main\sql-data-warehouse-project-healthCare\datasets\source_ehr\patients.csv'
            WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', TABLOCK);
        SET @end_time = GETDATE();
        PRINT 'load duration : ' + CAST (datediff(second, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';
        -- 5
        SET @start_time = getdate();
        PRINT 'Truncating table : bronze.hr_departments';
        TRUNCATE TABLE bronze.hr_departments;
        PRINT 'Inserting into table : bronze.hr_departments';
        BULK INSERT bronze.hr_departments FROM 'C:\Users\HP\Desktop\data-engineering\SQL\sql-data-warehouse-project-main\sql-data-warehouse-project-healthCare\datasets\source_hr\departments.csv'
            WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', TABLOCK);
        SET @end_time = GETDATE();
        PRINT 'load duration : ' + CAST (datediff(second, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';
        -- 6
        SET @start_time = getdate();
        PRINT 'Truncating table : bronze.hr_doctors';
        TRUNCATE TABLE bronze.hr_doctors;
        PRINT 'Inserting into table : bronze.hr_doctors';
        BULK INSERT bronze.hr_doctors FROM 'C:\Users\HP\Desktop\data-engineering\SQL\sql-data-warehouse-project-main\sql-data-warehouse-project-healthCare\datasets\source_hr\doctors.csv'
            WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', TABLOCK);
        SET @end_time = GETDATE();
        PRINT 'load duration : ' + CAST (datediff(second, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';
        SET @batch_end_time = GETDATE();
        PRINT '==========================================';
        PRINT 'Loading bronze layer is Completed';
        PRINT 'Totale Loading Duration : ' + CAST (datediff(second, @batch_start_time, @batch_end_time) AS NVARCHAR) + ' seconds';
        PRINT '==========================================';
    END TRY
    BEGIN CATCH
        PRINT '==========================================';
        PRINT 'error occured during loading bronze layer';
        PRINT 'error message : ' + error.message();
        PRINT 'error number : ' + CAST (error.number() AS NVARCHAR);
        PRINT 'error state : ' + CAST (error.state() AS NVARCHAR);
        PRINT '==========================================';
    END CATCH
END