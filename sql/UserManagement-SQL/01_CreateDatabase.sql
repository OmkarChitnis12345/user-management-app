-- ============================================================
--  SCRIPT 01 — Create Database
--  Run this FIRST in SQL Server Management Studio (SSMS)
--  Connect to: localhost or .\SQLEXPRESS or (localdb)\mssqllocaldb
-- ============================================================

USE master;
GO

-- Drop existing database if needed (comment out if you want to keep existing data)
-- IF EXISTS (SELECT name FROM sys.databases WHERE name = N'UserManagementDb')
--     DROP DATABASE UserManagementDb;
-- GO

-- Create the database only if it doesn't already exist
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = N'UserManagementDb')
BEGIN
    CREATE DATABASE UserManagementDb
        COLLATE SQL_Latin1_General_CP1_CI_AS;  -- Case-insensitive, accent-sensitive

    PRINT 'Database [UserManagementDb] created successfully.';
END
ELSE
BEGIN
    PRINT 'Database [UserManagementDb] already exists — skipping creation.';
END
GO

-- Switch to the new database
USE UserManagementDb;
GO

PRINT '✅ Done. Now run Script 02 to create the schema and tables.';
GO
