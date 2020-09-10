DECLARE @Report_Id BigInt;
--
-- TICKET #8846 add new Interface for Equifax Wage Audit Report
--
-- Deployment script:  copy invoice date, invoice group parameters and options used in the TJ_INVC format
IF EXISTS(SELECT 1 FROM CapsPay.rp_report WHERE report_code = 'TJ_EQUIFAXWA' AND Is_Deleted = 0)
BEGIN
	PRINT 'Not adding: EQUIFAXWA already exists in rp_report';
	UPDATE [CapsPay].[rp_report] SET Report_Formats = 'TXT' WHERE Is_Deleted = 0 AND Report_Code = 'TJ_EQUIFAXWA';
END
ELSE
BEGIN
	INSERT INTO [CapsPay].[rp_report]
			   ([Report_Code]
			   ,[Report_Name]
			   ,[Is_Usercol]
			   ,[Is_Kodak_Report]
			   ,[Export_Dir]
			   ,[Child_Report_Code]
			   ,[Is_exportPDF]
			   ,[Is_Check]
			   ,[Is_Run_By_Invoice]
			   ,[Is_Run_By_Cpjn]
			   ,[Is_Generic_disk_export]
			   ,[Is_Deleted]
			   ,[Update_Count]
			   ,[Updated_On]
			   ,[Updated_By]
			   ,[Is_Crystal]
			   ,[File_Name]
			   ,[Output_File_Name_Style]
			   ,[Is_Database_Connection]
			   ,[Report_Formats]
			   ,[Sproc])
	select 'TJ_EQUIFAXWA'
			   ,'Equifax Wage Audit'
			   ,0
			   ,0
			   ,NULL
			   ,NULL
			   ,0
			   ,0
			   ,0
			   ,0
			   ,0
			   ,0
			   ,0
			   ,'2020-09-09 01:02:03.000'
			   ,707
			   ,0
			   ,NULL
			   ,3
			   ,0
			   ,'TXT'
			   ,'rp_equifax_msfff_uc_221';
END
SELECT @report_id = Report_Id FROM CapsPay.rp_report WHERE report_code = 'TJ_EQUIFAXWA' AND Is_Deleted = 0;
PRINT CONCAT('Report Id is: ', CONVERT(VARCHAR(MAX), @report_id));
IF @Report_Id IS NOT NULL 
AND NOT EXISTS (SELECT Report_Id FROM [CapsPay].[rp_report_param] WHERE Report_id = @Report_Id AND Is_Deleted = 0)
BEGIN
		   INSERT INTO [CapsPay].[rp_report_param]
						   ([Report_Id]
						   ,[Param_Id]
						   ,[Display_Order]
						   ,[Param_Code]
						   ,[Param_Prompt]
						   ,[Source_Sql]
						   ,[Default_Sql]
						   ,[Is_Required]
						   ,[Is_Ignore_If_Empty]
						   ,[Is_Deleted]
						   ,[Update_Count]
						   ,[Updated_On]
						   ,[Updated_By])
					SELECT
							@report_id
						   ,[Param_Id]
						   ,[Display_Order]
						   ,[Param_Code]
						   ,[Param_Prompt]
						   ,[Source_Sql]
						   ,[Default_Sql]
						   ,[Is_Required]
						   ,[Is_Ignore_If_Empty]
						   ,[Is_Deleted]
						   ,0
						   ,'2020-09-09 01:02:03'
						   ,707
					FROM CapsPay.rp_report_param 
					WHERE Report_Id = (SELECT Report_Id FROM CapsPay.rp_report WHERE Report_Code = 'TJ_INVC' AND Is_Deleted = 0) AND Is_Deleted = 0 AND Param_Id IN (8, 18);
END
ELSE
	PRINT 'Not adding:  EQUIFAXWA already exists in rp_report_param'



