DECLARE @Report_Id BigInt;
--
-- TICKET #4918 add new Export for Los Angeles Football Club (wotc) export report
--
-- Deployment script:  copy parameters and options used in the LAFCWOTC format
-- update capspay.rp_report set is_deleted = 1 where report_id = 1037;
-- update capspay.rp_report_param set is_deleted = 1 where report_id = 1037;
-- select * from capspay.rp_report where report_code like '%wotc%' and is_deleted = 0
-- SELECT Report_Id FROM CapsPay.rp_report WHERE report_code = 'TJ_EXPORT_LAFCWOTC' AND Is_Deleted = 0;
-- select * from capspay.rp_report_param where report_id = 1038;

IF EXISTS(SELECT 1 FROM CapsPay.rp_report WHERE report_code = 'TJ_EXPORT_LAFCWOTC' AND Is_Deleted = 0)
BEGIN
	PRINT 'Not adding: LAFCWOTC already exists in rp_report';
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
	select 'TJ_EXPORT_LAFCWOTC'
			   ,'Los Angeles Football Club WOTC Export (LAFCWOTC)'
			   ,0
			   ,0
			   ,'CLIENTDISK'
			   ,NULL
			   ,0
			   ,0
			   ,0
			   ,0
			   ,0
			   ,0
			   ,0
			   ,'2018-05-29 01:02:03.000'
			   ,707
			   ,0
			   ,NULL
			   ,3
			   ,0
			   ,'wotc'
			   ,'rp_wotc_tax_credit_company';
END
SELECT @report_id = Report_Id FROM CapsPay.rp_report WHERE report_code = 'TJ_EXPORT_LAFCWOTC' AND Is_Deleted = 0;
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
						   ,'2018-05-29 01:02:03'
						   ,707
					FROM CapsPay.rp_report_param 
					WHERE Report_Id = (SELECT Report_Id FROM CapsPay.rp_report WHERE Report_Code = 'TJ_COST_CODE_EXPORT_TELEMAX4' AND Is_Deleted = 0) AND Is_Deleted = 0;
END
ELSE
	PRINT 'Not adding:  LAFCWOTC already exists in rp_report_param'



