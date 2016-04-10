--Change the database name acccordingly in the script before running
USE [Caps_Pay_Payroll_Dev]
GO
ALTER DATABASE caps_pay_payroll_DEV SET RECOVERY SIMPLE;
CHECKPOINT;
DBCC SHRINKDATABASE(caps_pay_payroll_DEV,NOTRUNCATE)
GO
DBCC SHRINKDATABASE(caps_pay_payroll_DEV,TRUNCATEONLY)
GO