DECLARE @Report_Id BigInt;
--
-- TICKET #5006_5008_5009_5010_5011_5012_5014 add new Cost Code Export for NEED_JOB_SUM_OH export report
-- Deployment script:  copy parameters and options used in the NEED_JOB_SUM format
-- select * from capspay.rp_report where report_name like '%need%';
-- select * from capspay.ax_disk_format where is_deleted = 0
-- select * from capspay.rp_report_param where report_id= 949
-- update capspay.ax_disk_format set is_deleted = 1 where disk_format_id = 56
-- update capspay.rp_report set is_deleted = 1 where report_id = 1040
-- update capspay.rp_report_param set is_deleted = 1 where report_id = 1040
IF EXISTS(SELECT 1 FROM CapsPay.Ax_Disk_Format WHERE Disk_Format = 'NEED_OH_SUM' AND Is_Deleted = 0)
	BEGIN
		PRINT 'Not adding: NEED_OH_SUM already exists in Ax_Disk_Format';
	END
ELSE
	BEGIN
		INSERT INTO [CapsPay].[Ax_Disk_Format]
				   ([Disk_Format]
				   ,[Is_Deleted]
				   ,[Update_Count]
				   ,[Updated_On]
				   ,[Updated_By]
				   ,[Am_Customer_Num])
			 VALUES
				   ('NEED_OH_SUM'
				   ,0
				   ,0
				   ,'2018-06-07 01:02:03'
				   ,707
				   ,'');
	END




IF EXISTS(SELECT 1 FROM CapsPay.rp_report WHERE report_code = 'TJ_COST_CODE_EXPORT_NEED_OH_SUM' AND Is_Deleted = 0)
BEGIN
	PRINT 'Not adding: NEED_OH_SUM already exists in rp_report';
END
ELSE
BEGIN
	BEGIN TRANSACTION;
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
	select 'TJ_COST_CODE_EXPORT_NEED_OH_SUM'
			   ,'Cost Code Export (Need_OH_Sum)'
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
			   ,'2018-06-07 01:02:03.000'
			   ,707
			   ,0
			   ,NULL
			   ,3
			   ,0
			   ,'csv'
			   ,'rp_cost_code_export_need_oh_sum';

			   SELECT @report_id = Report_Id FROM CapsPay.rp_report WHERE report_code = 'TJ_COST_CODE_EXPORT_NEED_OH_SUM' AND Is_Deleted = 0;
			   IF @Report_Id IS NOT NULL AND EXISTS (SELECT Report_Id FROM CapsPay.rp_report WHERE Report_Code = 'TJ_COST_CODE_EXPORT_NEED_JOB_SUM' AND Is_Deleted = 0)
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
						   ,'2018-06-07 01:02:03'
						   ,707
					FROM CapsPay.rp_report_param 
					WHERE Report_Id = (SELECT Report_Id FROM CapsPay.rp_report WHERE Report_Code = 'TJ_COST_CODE_EXPORT_NEED_JOB_SUM' AND Is_Deleted = 0) AND Is_Deleted = 0;
			   END
	COMMIT;
END;


