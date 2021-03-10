DECLARE @Report_Id BigInt;
--
-- TICKET #10622 add new workers comp export report
-- select * from capspay.rp_report where report_code like '%wci%' report_code = 'TJ_WCEXPORT'; update capspay.rp_report set is_deleted = 1 where report_id = 1068
-- Deployment script:  copy invoice date, invoice group parameters and options used in the TJ_INVC format
IF EXISTS(SELECT 1 FROM CapsPay.rp_report WHERE report_code = 'TJ_WCEXPORT' AND Is_Deleted = 0)
BEGIN
	PRINT 'Not adding: wc_export already exists in rp_report';
	UPDATE [CapsPay].[rp_report] SET Report_Formats = 'CSV,TXT' WHERE Is_Deleted = 0 AND Report_Code = 'TJ_WCEXPORT';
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
	select 'TJ_WCEXPORT'
			   ,'Workers Comp Export'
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
			   ,'2021-03-05 01:02:03.000'
			   ,707
			   ,0
			   ,NULL
			   ,3
			   ,0
			   ,'CSV,TXT'
			   ,'rp_workers_comp_export';
END
SELECT @report_id = Report_Id FROM CapsPay.rp_report WHERE report_code = 'TJ_WCEXPORT' AND Is_Deleted = 0;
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
						   ,'2021-03-05 01:02:03'
						   ,707
					FROM CapsPay.rp_report_param 
					WHERE Report_Id = (SELECT Report_Id FROM CapsPay.rp_report WHERE Report_Code = 'TJ_WCIVSGRS' AND Is_Deleted = 0) AND Is_Deleted = 0;
END
ELSE
	PRINT 'Not adding:  TJ_WCEXPORT already exists in rp_report_param'



