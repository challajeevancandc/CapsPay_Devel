IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_SCHEMA = 'CapsPay' AND TABLE_NAME = 'Aa_Tca_Hierarchy')
BEGIN
	PRINT 'Error: Table Does Not Exist [CapsPay].[Aa_Tca_Hierarchy]'
END
ELSE
BEGIN
	IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' AND TABLE_NAME = 'Aa_Tca_Hierarchy' AND COLUMN_NAME = 'Production_Company_Name')
		ALTER TABLE [CapsPay].[Aa_Tca_Hierarchy] ADD Production_Company_Name VARCHAR(100) NOT NULL DEFAULT ''
	ELSE
		PRINT 'Column already exists on table:  [CapsPay].[Aa_Tca_Hierarchy]: [Production_Company_Name]'
	IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' AND TABLE_NAME = 'Aa_Tca_Hierarchy' AND COLUMN_NAME = 'Producer_Name')
		ALTER TABLE [CapsPay].[Aa_Tca_Hierarchy] ADD Producer_Name VARCHAR(100) NOT NULL DEFAULT ''
	ELSE
		PRINT 'Column already exists on table:  [CapsPay].[Aa_Tca_Hierarchy]: [Producer_Name]'
	IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' AND TABLE_NAME = 'Aa_Tca_Hierarchy' AND COLUMN_NAME = 'Producer_Number')
		ALTER TABLE [CapsPay].[Aa_Tca_Hierarchy] ADD Producer_Number BIGINT NOT NULL DEFAULT 0
	ELSE
		PRINT 'Column already exists on table:  [CapsPay].[Aa_Tca_Hierarchy]: [Producer_Number]'
	IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' AND TABLE_NAME = 'Aa_Tca_Hierarchy' AND COLUMN_NAME = 'Major_Client_Name')
		ALTER TABLE [CapsPay].[Aa_Tca_Hierarchy] ADD Major_Client_Name VARCHAR(100) NOT NULL DEFAULT ''
	ELSE
		PRINT 'Column already exists on table:  [CapsPay].[Aa_Tca_Hierarchy]: [Major_Client_Name]'
	IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' AND TABLE_NAME = 'Aa_Tca_Hierarchy' AND COLUMN_NAME = 'Major_Client_Number')
		ALTER TABLE [CapsPay].[Aa_Tca_Hierarchy] ADD Major_Client_Number BIGINT NOT NULL DEFAULT 0
	ELSE
		PRINT 'Column already exists on table:  [CapsPay].[Aa_Tca_Hierarchy]: [Major_Client_Number]'
	IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE name='IX_CC_ProdCo' AND object_id = OBJECT_ID('[CapsPay].[Aa_Tca_Hierarchy]'))
		CREATE INDEX IX_CC_ProdCo ON [CapsPay].[Aa_Tca_Hierarchy] (CC_ProdCo);
	ELSE
		PRINT 'Index IX_CC_ProdCo already exists on table:  [CapsPay].[Aa_Tca_Hierarchy]: [CC_ProdCo]'
END


