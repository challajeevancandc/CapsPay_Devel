
--------------------------------------------------------------------------------------------------------
----Sick_Time_Accrual_Rule Scripts-----------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------
ALTER TABLE CapsPay.Sick_Time_Accrual_Rule
ADD Valid_From DATETIME2
GO
 
ALTER TABLE CapsPay.Sick_Time_Accrual_Rule
ADD Valid_To DATETIME2
GO

UPDATE CapsPay.Sick_Time_Accrual_Rule SET Valid_From = '19000101 00:00:00.0000000', Valid_To = '99991231 23:59:59.9999999'
GO

ALTER TABLE CapsPay.Sick_Time_Accrual_Rule
ALTER COLUMN Valid_From DATETIME2 NOT NULL
GO
 
ALTER TABLE CapsPay.Sick_Time_Accrual_Rule
ALTER COLUMN Valid_To DATETIME2 NOT NULL
GO

ALTER TABLE CapsPay.Sick_Time_Accrual_Rule
ADD PERIOD FOR SYSTEM_TIME (Valid_From, Valid_To)
GO

ALTER TABLE CapsPay.Sick_Time_Accrual_Rule
SET(SYSTEM_VERSIONING = ON (HISTORY_TABLE = HIST.Sick_Time_Accrual_Rule, DATA_CONSISTENCY_CHECK = ON))
GO
--------------------------------------------------------------------------------------------------------

--------------------------------------------------------------------------------------------------------
----Sick_Time_City_Zip_Code_Mapping Scripts-----------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------
ALTER TABLE CapsPay.Sick_Time_City_Zip_Code_Mapping
ADD Valid_From DATETIME2
GO
 
ALTER TABLE CapsPay.Sick_Time_City_Zip_Code_Mapping
ADD Valid_To DATETIME2
GO

UPDATE CapsPay.Sick_Time_City_Zip_Code_Mapping SET Valid_From = '19000101 00:00:00.0000000', Valid_To = '99991231 23:59:59.9999999'
GO

ALTER TABLE CapsPay.Sick_Time_City_Zip_Code_Mapping
ALTER COLUMN Valid_From DATETIME2 NOT NULL
GO
 
ALTER TABLE CapsPay.Sick_Time_City_Zip_Code_Mapping
ALTER COLUMN Valid_To DATETIME2 NOT NULL
GO

ALTER TABLE CapsPay.Sick_Time_City_Zip_Code_Mapping
ADD PERIOD FOR SYSTEM_TIME (Valid_From, Valid_To)
GO

ALTER TABLE CapsPay.Sick_Time_City_Zip_Code_Mapping
SET(SYSTEM_VERSIONING = ON (HISTORY_TABLE = HIST.Sick_Time_City_Zip_Code_Mapping, DATA_CONSISTENCY_CHECK = ON))
GO
--------------------------------------------------------------------------------------------------------

--------------------------------------------------------------------------------------------------------
----Client_Sick_Time_Accrual_Rule Scripts-----------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------
ALTER TABLE CapsPay.Client_Sick_Time_Accrual_Rule
ADD Valid_From DATETIME2
GO
 
ALTER TABLE CapsPay.Client_Sick_Time_Accrual_Rule
ADD Valid_To DATETIME2
GO

UPDATE CapsPay.Client_Sick_Time_Accrual_Rule SET Valid_From = '19000101 00:00:00.0000000', Valid_To = '99991231 23:59:59.9999999'
GO

ALTER TABLE CapsPay.Client_Sick_Time_Accrual_Rule
ALTER COLUMN Valid_From DATETIME2 NOT NULL
GO
 
ALTER TABLE CapsPay.Client_Sick_Time_Accrual_Rule
ALTER COLUMN Valid_To DATETIME2 NOT NULL
GO

ALTER TABLE CapsPay.Client_Sick_Time_Accrual_Rule
ADD PERIOD FOR SYSTEM_TIME (Valid_From, Valid_To)
GO

ALTER TABLE CapsPay.Client_Sick_Time_Accrual_Rule
SET(SYSTEM_VERSIONING = ON (HISTORY_TABLE = HIST.Client_Sick_Time_Accrual_Rule, DATA_CONSISTENCY_CHECK = ON))
GO
--------------------------------------------------------------------------------------------------------


--------------------------------------------------------------------------------------------------------
----Pool_Sick_Time_Accrual_Rule Scripts-----------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------
ALTER TABLE CapsPay.Pool_Sick_Time_Accrual_Rule
ADD Valid_From DATETIME2
GO
 
ALTER TABLE CapsPay.Pool_Sick_Time_Accrual_Rule
ADD Valid_To DATETIME2
GO

UPDATE CapsPay.Pool_Sick_Time_Accrual_Rule SET Valid_From = '19000101 00:00:00.0000000', Valid_To = '99991231 23:59:59.9999999'
GO

ALTER TABLE CapsPay.Pool_Sick_Time_Accrual_Rule
ALTER COLUMN Valid_From DATETIME2 NOT NULL
GO
 
ALTER TABLE CapsPay.Pool_Sick_Time_Accrual_Rule
ALTER COLUMN Valid_To DATETIME2 NOT NULL
GO

ALTER TABLE CapsPay.Pool_Sick_Time_Accrual_Rule
ADD PERIOD FOR SYSTEM_TIME (Valid_From, Valid_To)
GO

ALTER TABLE CapsPay.Pool_Sick_Time_Accrual_Rule
SET(SYSTEM_VERSIONING = ON (HISTORY_TABLE = HIST.Pool_Sick_Time_Accrual_Rule, DATA_CONSISTENCY_CHECK = ON))
GO
--------------------------------------------------------------------------------------------------------

--------------------------------------------------------------------------------------------------------
----Client_Employee_Sick_Time_Accrual Scripts-----------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------
ALTER TABLE CapsPay.Client_Employee_Sick_Time_Accrual
ADD Valid_From DATETIME2
GO
 
ALTER TABLE CapsPay.Client_Employee_Sick_Time_Accrual
ADD Valid_To DATETIME2
GO

UPDATE CapsPay.Client_Employee_Sick_Time_Accrual SET Valid_From = '19000101 00:00:00.0000000', Valid_To = '99991231 23:59:59.9999999'
GO

ALTER TABLE CapsPay.Client_Employee_Sick_Time_Accrual
ALTER COLUMN Valid_From DATETIME2 NOT NULL
GO
 
ALTER TABLE CapsPay.Client_Employee_Sick_Time_Accrual
ALTER COLUMN Valid_To DATETIME2 NOT NULL
GO

ALTER TABLE CapsPay.Client_Employee_Sick_Time_Accrual
ADD PERIOD FOR SYSTEM_TIME (Valid_From, Valid_To)
GO

ALTER TABLE CapsPay.Client_Employee_Sick_Time_Accrual
SET(SYSTEM_VERSIONING = ON (HISTORY_TABLE = HIST.Client_Employee_Sick_Time_Accrual, DATA_CONSISTENCY_CHECK = ON))
GO
--------------------------------------------------------------------------------------------------------
