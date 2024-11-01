
--------------------------------------------------------------------------------------------------------
----Zip_Codes Scripts-----------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------
ALTER TABLE CapsPay.Zip_Codes
ADD Valid_From DATETIME2
GO
 
ALTER TABLE CapsPay.Zip_Codes
ADD Valid_To DATETIME2
GO

UPDATE CapsPay.Zip_Codes SET Valid_From = '19000101 00:00:00.0000000', Valid_To = '99991231 23:59:59.9999999'
GO

ALTER TABLE CapsPay.Zip_Codes
ALTER COLUMN Valid_From DATETIME2 NOT NULL
GO
 
ALTER TABLE CapsPay.Zip_Codes
ALTER COLUMN Valid_To DATETIME2 NOT NULL
GO

ALTER TABLE CapsPay.Zip_Codes
ADD PERIOD FOR SYSTEM_TIME (Valid_From, Valid_To)
GO

ALTER TABLE CapsPay.Zip_Codes
SET(SYSTEM_VERSIONING = ON (HISTORY_TABLE = HIST.Zip_Codes, DATA_CONSISTENCY_CHECK = ON))
GO
--------------------------------------------------------------------------------------------------------

--------------------------------------------------------------------------------------------------------
