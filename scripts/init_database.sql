/*
===============================================================================
Create Database and Schemas
===============================================================================
Creates HealthCareWarehouse with three layers: bronze (raw), silver (clean), gold (business).
WARNING: drops and recreates HealthCareWarehouse if it already exists.
===============================================================================
*/
USE master;
GO

IF EXISTS (SELECT 1 FROM sys.databases WHERE name = 'HealthCareWarehouse')
BEGIN
    ALTER DATABASE HealthCareWarehouse SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE HealthCareWarehouse;
END;
GO

CREATE DATABASE HealthCareWarehouse;
GO

USE HealthCareWarehouse;
GO

CREATE SCHEMA bronze;
GO
CREATE SCHEMA silver;
GO
CREATE SCHEMA gold;
GO
