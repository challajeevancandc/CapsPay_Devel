DECLARE @Report_Id BigInt;
--  select * from capspay.rp_report where is_deleted = 0 and report_name like '%mpip%'
-- update capspay.rp_report set is_deleted = 1 where report_id = 1076
-- SELECT * from capspay.rp_report_param where is_deleted = 0 order by 1 desc;
-- update capspay.rp_report_param set is_deleted = 1 where report_param_id in (11439, 11438, 11437, 11436, 11435, 11434, 11433, 11432, 11431, 11430, 11429)
-- TICKET #10182 add new MPIPHP Export for 2022
--
-- Deployment script:  copy parameters and options used in the Telemax3 format


IF EXISTS(SELECT 1 FROM CapsPay.rp_report WHERE report_code = 'TJ_MPIPHP_2022' AND Is_Deleted = 0)
BEGIN
	PRINT 'Not adding: MPIPHP_2022 already exists in rp_report';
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
	select 'TJ_MPIPHP_2022'
			   ,'MPIPHP Export (2022)'
			   ,0
			   ,0
			   ,'MPIPHP'
			   ,NULL
			   ,0
			   ,0
			   ,0
			   ,0
			   ,0
			   ,0
			   ,0
			   ,'2021-10-15 01:02:03.000'
			   ,707
			   ,0
			   ,NULL
			   ,0
			   ,0
			   ,'TXT,CSV'
			   ,'rp_mpiphp_2022';

			   SELECT @report_id = Report_Id FROM CapsPay.rp_report WHERE report_code = 'TJ_MPIPHP_2022' AND Is_Deleted = 0;
			   IF @Report_Id IS NOT NULL AND EXISTS (SELECT Report_Id FROM CapsPay.rp_report WHERE Report_Code = 'TJ_MPIPHP_2022' AND Is_Deleted = 0)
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
						   ,'2021-10-15 01:02:03'
						   ,707
					FROM CapsPay.rp_report_param 
					WHERE Report_Id = (SELECT Report_Id FROM CapsPay.rp_report WHERE Report_Code = 'TJ_MPIPHP' AND Is_Deleted = 0) AND Is_Deleted = 0;
			   END
	COMMIT;
END;
