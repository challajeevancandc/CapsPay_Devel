--------------------------------------------------------------------------------------------------------
----Rp_Report Scripts-----------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------

ALTER TABLE CapsPay.Rp_Report
ADD Valid_From DATETIME2
GO
 
ALTER TABLE CapsPay.Rp_Report
ADD Valid_To DATETIME2
GO

UPDATE CapsPay.Rp_Report SET Valid_From = '19000101 00:00:00.0000000', Valid_To = '99991231 23:59:59.9999999'
GO

ALTER TABLE CapsPay.Rp_Report
ALTER COLUMN Valid_From DATETIME2 NOT NULL
GO
 
ALTER TABLE CapsPay.Rp_Report
ALTER COLUMN Valid_To DATETIME2 NOT NULL
GO

ALTER TABLE CapsPay.Rp_Report
ADD PERIOD FOR SYSTEM_TIME (Valid_From, Valid_To)
GO

ALTER TABLE CapsPay.Rp_Report
SET(SYSTEM_VERSIONING = ON (HISTORY_TABLE = HIST.Rp_Report, DATA_CONSISTENCY_CHECK = ON))
GO

--------------------------------------------------------------------------------------------------------
----Rp_Report_Group_Detail_Project Scripts-----------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------
ALTER TABLE CapsPay.Rp_Report_Group_Detail_Project
ADD Valid_From DATETIME2
GO
 
ALTER TABLE CapsPay.Rp_Report_Group_Detail_Project
ADD Valid_To DATETIME2
GO

UPDATE CapsPay.Rp_Report_Group_Detail_Project SET Valid_From = '19000101 00:00:00.0000000', Valid_To = '99991231 23:59:59.9999999'
GO

ALTER TABLE CapsPay.Rp_Report_Group_Detail_Project
ALTER COLUMN Valid_From DATETIME2 NOT NULL
GO
 
ALTER TABLE CapsPay.Rp_Report_Group_Detail_Project
ALTER COLUMN Valid_To DATETIME2 NOT NULL
GO

ALTER TABLE CapsPay.Rp_Report_Group_Detail_Project
ADD PERIOD FOR SYSTEM_TIME (Valid_From, Valid_To)
GO

ALTER TABLE CapsPay.Rp_Report_Group_Detail_Project
SET(SYSTEM_VERSIONING = ON (HISTORY_TABLE = HIST.Rp_Report_Group_Detail_Project, DATA_CONSISTENCY_CHECK = ON))
GO
--------------------------------------------------------------------------------------------------------
----Rp_Report_Group_Detail Scripts-----------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------
ALTER TABLE CapsPay.Rp_Report_Group_Detail
ADD Valid_From DATETIME2
GO
 
ALTER TABLE CapsPay.Rp_Report_Group_Detail
ADD Valid_To DATETIME2
GO

UPDATE CapsPay.Rp_Report_Group_Detail SET Valid_From = '19000101 00:00:00.0000000', Valid_To = '99991231 23:59:59.9999999'
GO

ALTER TABLE CapsPay.Rp_Report_Group_Detail
ALTER COLUMN Valid_From DATETIME2 NOT NULL
GO
 
ALTER TABLE CapsPay.Rp_Report_Group_Detail
ALTER COLUMN Valid_To DATETIME2 NOT NULL
GO

ALTER TABLE CapsPay.Rp_Report_Group_Detail
ADD PERIOD FOR SYSTEM_TIME (Valid_From, Valid_To)
GO

ALTER TABLE CapsPay.Rp_Report_Group_Detail
SET(SYSTEM_VERSIONING = ON (HISTORY_TABLE = HIST.Rp_Report_Group_Detail, DATA_CONSISTENCY_CHECK = ON))
GO
--------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------
----Rp_Report_Group Scripts-----------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------
ALTER TABLE CapsPay.Rp_Report_Group
ADD Valid_From DATETIME2
GO
 
ALTER TABLE CapsPay.Rp_Report_Group
ADD Valid_To DATETIME2
GO

UPDATE CapsPay.Rp_Report_Group SET Valid_From = '19000101 00:00:00.0000000', Valid_To = '99991231 23:59:59.9999999'
GO

ALTER TABLE CapsPay.Rp_Report_Group
ALTER COLUMN Valid_From DATETIME2 NOT NULL
GO
 
ALTER TABLE CapsPay.Rp_Report_Group
ALTER COLUMN Valid_To DATETIME2 NOT NULL
GO

ALTER TABLE CapsPay.Rp_Report_Group
ADD PERIOD FOR SYSTEM_TIME (Valid_From, Valid_To)
GO

ALTER TABLE CapsPay.Rp_Report_Group
SET(SYSTEM_VERSIONING = ON (HISTORY_TABLE = HIST.Rp_Report_Group, DATA_CONSISTENCY_CHECK = ON))
GO
--------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------
----Rp_Param Scripts-----------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------
ALTER TABLE CapsPay.Rp_Param
ADD Valid_From DATETIME2
GO
 
ALTER TABLE CapsPay.Rp_Param
ADD Valid_To DATETIME2
GO

UPDATE CapsPay.Rp_Param SET Valid_From = '19000101 00:00:00.0000000', Valid_To = '99991231 23:59:59.9999999'
GO

ALTER TABLE CapsPay.Rp_Param
ALTER COLUMN Valid_From DATETIME2 NOT NULL
GO
 
ALTER TABLE CapsPay.Rp_Param
ALTER COLUMN Valid_To DATETIME2 NOT NULL
GO

ALTER TABLE CapsPay.Rp_Param
ADD PERIOD FOR SYSTEM_TIME (Valid_From, Valid_To)
GO

ALTER TABLE CapsPay.Rp_Param
SET(SYSTEM_VERSIONING = ON (HISTORY_TABLE = HIST.Rp_Param, DATA_CONSISTENCY_CHECK = ON))
GO
--------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------
----Rp_Report_Param Scripts-----------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------
ALTER TABLE CapsPay.Rp_Report_Param
ADD Valid_From DATETIME2
GO
 
ALTER TABLE CapsPay.Rp_Report_Param
ADD Valid_To DATETIME2
GO

UPDATE CapsPay.Rp_Report_Param SET Valid_From = '19000101 00:00:00.0000000', Valid_To = '99991231 23:59:59.9999999'
GO

ALTER TABLE CapsPay.Rp_Report_Param
ALTER COLUMN Valid_From DATETIME2 NOT NULL
GO
 
ALTER TABLE CapsPay.Rp_Report_Param
ALTER COLUMN Valid_To DATETIME2 NOT NULL
GO

ALTER TABLE CapsPay.Rp_Report_Param
ADD PERIOD FOR SYSTEM_TIME (Valid_From, Valid_To)
GO

ALTER TABLE CapsPay.Rp_Report_Param
SET(SYSTEM_VERSIONING = ON (HISTORY_TABLE = HIST.Rp_Report_Param, DATA_CONSISTENCY_CHECK = ON))
GO
--------------------------------------------------------------------------------------------------------