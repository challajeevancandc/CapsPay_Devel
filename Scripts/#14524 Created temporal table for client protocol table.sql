--------------------------------------------------------------------------------------------------------
----Cl_Client_Protocol Scripts-----------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------
ALTER TABLE CapsPay.Cl_Client_Protocol
ADD Valid_From DATETIME2
GO
 
ALTER TABLE CapsPay.Cl_Client_Protocol
ADD Valid_To DATETIME2
GO

UPDATE CapsPay.Cl_Client_Protocol SET Valid_From = '19000101 00:00:00.0000000', Valid_To = '99991231 23:59:59.9999999'
GO

ALTER TABLE CapsPay.Cl_Client_Protocol
ALTER COLUMN Valid_From DATETIME2 NOT NULL
GO
 
ALTER TABLE CapsPay.Cl_Client_Protocol
ALTER COLUMN Valid_To DATETIME2 NOT NULL
GO

ALTER TABLE CapsPay.Cl_Client_Protocol
ADD PERIOD FOR SYSTEM_TIME (Valid_From, Valid_To)
GO

ALTER TABLE CapsPay.Cl_Client_Protocol
SET(SYSTEM_VERSIONING = ON (HISTORY_TABLE = HIST.Cl_Client_Protocol, DATA_CONSISTENCY_CHECK = ON))
GO



