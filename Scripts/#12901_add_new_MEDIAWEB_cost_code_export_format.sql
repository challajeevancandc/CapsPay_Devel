DECLARE @Report_Id BigInt;
--
-- TICKET #12901 add new Cost Code Export for MEDIAWEB format
--
-- Deployment script:  copy parameters and options used in the Telemax3 format
/*
select * from CapsPay.Ax_Disk_Format WHERE Disk_Format = 'MEDIAWEB' AND Is_Deleted = 0
select report_formats, report_code, report_name, sproc from CapsPay.rp_report WHERE report_code in ( 'TJ_COST_CODE_EXPORT_MEDIAWEB') AND Is_Deleted = 0
update CapsPay.rp_report_param set is_deleted = 1 WHERE report_id = 1077
*/

IF EXISTS(SELECT 1 FROM CapsPay.Ax_Disk_Format WHERE Disk_Format = 'MEDIAWEB' AND Is_Deleted = 0)
	BEGIN
		PRINT 'Not adding: MEDIAWEB already exists in Ax_Disk_Format';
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
				   ('MEDIAWEB'
				   ,0
				   ,0
				   ,'2022-03-08 01:02:03'
				   ,707
				   ,'');
	END


IF EXISTS(SELECT 1 FROM CapsPay.rp_report WHERE report_code = 'TJ_COST_CODE_EXPORT_MEDIAWEB' AND Is_Deleted = 0)
BEGIN
	PRINT 'Not adding: MEDIAWEB already exists in rp_report';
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
	select 'TJ_COST_CODE_EXPORT_MEDIAWEB'
			   ,'Cost Code Export (MEDIAWEB)'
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
			   ,'2022-03-09 01:02:03.000'
			   ,707
			   ,0
			   ,NULL
			   ,3
			   ,0
			   ,'MED'
			   ,'rp_cost_code_export_mediaweb';

			   SELECT @report_id = Report_Id FROM CapsPay.rp_report WHERE report_code = 'TJ_COST_CODE_EXPORT_MEDIAWEB' AND Is_Deleted = 0;
			   IF @Report_Id IS NOT NULL AND EXISTS (SELECT Report_Id FROM CapsPay.rp_report WHERE Report_Code = 'TJ_COST_CODE_EXPORT_MEDIAWEB' AND Is_Deleted = 0)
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
						   ,'2022-03-08 01:02:03'
						   ,707
					FROM CapsPay.rp_report_param 
					WHERE Report_Id = (SELECT Report_Id FROM CapsPay.rp_report WHERE Report_Code = 'TJ_COST_CODE_EXPORT_TELEMAX3' AND Is_Deleted = 0) AND Is_Deleted = 0;
			   END
	COMMIT;
END;
