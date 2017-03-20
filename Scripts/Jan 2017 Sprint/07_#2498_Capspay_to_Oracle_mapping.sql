-- ticket #2498: Capspay to Oracle mapping

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' AND TABLE_NAME = 'Cl_Client' AND COLUMN_NAME = 'CC_ProdCo')
	ALTER TABLE CapsPay.Cl_Client ADD CC_ProdCo BIGINT NULL;

IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' AND TABLE_NAME = 'Cl_Project' AND COLUMN_NAME = 'CC_Project')
	ALTER TABLE CapsPay.Cl_Project ADD CC_Project BIGINT NULL;

GO

IF EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_SCHEMA = 'dbo' AND TABLE_NAME = 'TCA Hierarchy')
BEGIN
	UPDATE CapsPay.cl_client
		SET cl_client.CC_ProdCo = tca.[Oracle assigned Prodco Number]
	FROM CapsPay.cl_client
	JOIN [dbo].[TCA Hierarchy] tca on cl_client.Client_Id = tca.[Client ID]
	WHERE cl_client.Is_Deleted = 0;

	UPDATE CapsPay.cl_project
		SET cl_project.CC_Project = tca.[Oracle assigned Project Number]
	FROM CapsPay.cl_project
	JOIN [dbo].[TCA Hierarchy] tca on cl_project.Project_Id = tca.[idProject]
	WHERE cl_project.Is_Deleted = 0;
END
GO


