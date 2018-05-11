IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' AND TABLE_NAME = 'Vi_Interface_Timecard' AND COLUMN_NAME = 'Alternate_Employee_ID')
	BEGIN
		ALTER TABLE [CapsPay].[Vi_Interface_Timecard] ADD [Alternate_Employee_ID] VARCHAR(20) NULL
	END
ELSE
	BEGIN
		PRINT 'Message: Column Not Added'
		PRINT 'TABLE [CapsPay].[Vi_Interface_Timecard] COLUMN ALREADY EXISTS: [Alternate_Employee_ID]'
	END


IF NOT EXISTS(SELECT 1
FROM sys.indexes 
WHERE name='IX_Vi_Interface_Timecard_Alternate_Employee_Id' AND object_id = OBJECT_ID('CapsPay.Vi_Interface_Timecard'))
BEGIN
	CREATE INDEX IX_Vi_Interface_Timecard_Alternate_Employee_Id ON [CapsPay].[Vi_Interface_Timecard] (Alternate_Employee_ID)
END
ELSE
	BEGIN
		PRINT 'Message: Index Not Added'
		PRINT 'INDEX exists:  IX_Vi_Interface_Timecard_Alternate_Employee_Id on TABLE [CapsPay].[Vi_Interface_Timecard]'
	END


