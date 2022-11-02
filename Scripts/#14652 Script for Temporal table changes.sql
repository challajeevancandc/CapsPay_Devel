--------------------------------------------------------------------------------------------------------
----Pr_Garnishment_Type Scripts-----------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------
ALTER TABLE CapsPay.Pr_Garnishment_Type
ADD Valid_From DATETIME2
GO
 
ALTER TABLE CapsPay.Pr_Garnishment_Type
ADD Valid_To DATETIME2
GO

UPDATE CapsPay.Pr_Garnishment_Type SET Valid_From = '19000101 00:00:00.0000000', Valid_To = '99991231 23:59:59.9999999'
GO

ALTER TABLE CapsPay.Pr_Garnishment_Type
ALTER COLUMN Valid_From DATETIME2 NOT NULL
GO
 
ALTER TABLE CapsPay.Pr_Garnishment_Type
ALTER COLUMN Valid_To DATETIME2 NOT NULL
GO

ALTER TABLE CapsPay.Pr_Garnishment_Type
ADD PERIOD FOR SYSTEM_TIME (Valid_From, Valid_To)
GO

ALTER TABLE CapsPay.Pr_Garnishment_Type
SET(SYSTEM_VERSIONING = ON (HISTORY_TABLE = HIST.Pr_Garnishment_Type, DATA_CONSISTENCY_CHECK = ON))
GO
--------------------------------------------------------------------------------------------------------

--------------------------------------------------------------------------------------------------------
----Eo_Eor_Employee_Garnishment Scripts-----------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------
ALTER TABLE CapsPay.Eo_Eor_Employee_Garnishment
ADD Valid_From DATETIME2
GO
 
ALTER TABLE CapsPay.Eo_Eor_Employee_Garnishment
ADD Valid_To DATETIME2
GO

UPDATE CapsPay.Eo_Eor_Employee_Garnishment SET Valid_From = '19000101 00:00:00.0000000', Valid_To = '99991231 23:59:59.9999999'
GO

ALTER TABLE CapsPay.Eo_Eor_Employee_Garnishment
ALTER COLUMN Valid_From DATETIME2 NOT NULL
GO
 
ALTER TABLE CapsPay.Eo_Eor_Employee_Garnishment
ALTER COLUMN Valid_To DATETIME2 NOT NULL
GO

ALTER TABLE CapsPay.Eo_Eor_Employee_Garnishment
ADD PERIOD FOR SYSTEM_TIME (Valid_From, Valid_To)
GO

ALTER TABLE CapsPay.Eo_Eor_Employee_Garnishment
SET(SYSTEM_VERSIONING = ON (HISTORY_TABLE = HIST.Eo_Eor_Employee_Garnishment, DATA_CONSISTENCY_CHECK = ON))
GO