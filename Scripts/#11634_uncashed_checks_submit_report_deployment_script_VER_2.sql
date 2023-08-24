DECLARE @Report_Id BigInt;
--
----TKT 11634: Unclaimed Property - Example - Uncashed Checks.xlsx
--
-- Deployment script:  copy parameters and options used in ACC_CHECK_REGISTER_BANK

IF EXISTS(select * from capspay.rp_report where report_name = 'Uncashed Checks' AND Is_Deleted = 0)
BEGIN
	PRINT 'Not adding: Uncashed Checks already exists in rp_report';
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
	select 'ACC_UNCASHED_CHECKS'
			   ,'Uncashed Checks'
			   ,0
			   ,0
			   ,''
			   ,NULL
			   ,0
			   ,0
			   ,0
			   ,0
			   ,0
			   ,0
			   ,0
			   ,GETDATE()
			   ,707
			   ,0
			   ,NULL
			   ,3
			   ,0
			   ,'CSV'
			   ,'rp_uncashed_checks';

			   SELECT @report_id = Report_Id FROM CapsPay.rp_report WHERE report_code = 'ACC_UNCASHED_CHECKS' AND Is_Deleted = 0;
			   IF @Report_Id IS NOT NULL AND EXISTS (SELECT Report_Id FROM CapsPay.rp_report WHERE Report_Code = 'ACC_UNCASHED_CHECKS' AND Is_Deleted = 0)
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
							@Report_Id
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
						   ,GETDATE()
						   ,707
					FROM CapsPay.rp_report_param 
					WHERE Report_Id =  (SELECT Report_Id FROM CapsPay.rp_report WHERE Report_Code = 'ACC_CHECK_REGISTER_BANK' AND Is_Deleted = 0 
						AND Param_Id NOT IN (67,12,70,16)) AND Is_Deleted = 0;
					--ORDER BY Display_Order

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
							@Report_Id
						   ,[Param_Id] -- 21	pShowSSN	Show full SSN
						   ,43
						   ,[Param_Code]
						   ,[Param_Prompt]
						   ,[Source_Sql]
						   ,[Default_Sql]
						   ,[Is_Required]
						   ,[Is_Ignore_If_Empty]
						   ,[Is_Deleted]
						   ,0
						   ,GETDATE()
						   ,46606
					FROM CapsPay.rp_report_param 
					where Report_Id=871 and Param_Id = 21

					delete CapsPay.rp_report_param where Report_Param_Id = 11660
			   END
	COMMIT;
END;

--Delete from  CapsPay.rp_report_p  where Report_Id =1096
--select * from capspay.rp_report where report_name = 'Payroll Check Register (Bank)'