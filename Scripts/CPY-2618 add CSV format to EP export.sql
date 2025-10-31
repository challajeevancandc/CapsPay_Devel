DECLARE @Report_Id BigInt;

IF EXISTS(SELECT 1 FROM CapsPay.Ax_Disk_Format WHERE Disk_Format = 'EP_CSV_2' AND Is_Deleted = 0)
	BEGIN
		PRINT 'Not adding: EP_CSV_2 already exists in Ax_Disk_Format';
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
				   ('EP_CSV_2'
				   ,0
				   ,0
				   ,getdate()
				   ,53042
				   ,'');
	END


IF EXISTS(SELECT 1 FROM CapsPay.rp_report WHERE report_code = 'TJ_COST_CODE_EXPORT_EP_CSV_2' AND Is_Deleted = 0)
BEGIN
	PRINT 'Not adding: EP_CSV_2 already exists in rp_report';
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
	select 'TJ_COST_CODE_EXPORT_EP_CSV_2'
			   ,'Cost Code Export (EP_CSV_2)'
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
			   ,GETDATE()
			   ,53042
			   ,0
			   ,NULL
			   ,1
			   ,0
			   ,'CSV'
			   ,'rp_cost_code_export_ep_csv_2';

			   SELECT @report_id = Report_Id FROM CapsPay.rp_report WHERE report_code = 'TJ_COST_CODE_EXPORT_EP_CSV_2' AND Is_Deleted = 0;
			   IF @Report_Id IS NOT NULL AND EXISTS (SELECT Report_Id FROM CapsPay.rp_report WHERE Report_Code = 'TJ_COST_CODE_EXPORT_EP_CSV_2' AND Is_Deleted = 0)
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
						   ,GETDATE()
						   ,53042
					FROM CapsPay.rp_report_param 
					WHERE Report_Id = (SELECT Report_Id FROM CapsPay.rp_report WHERE Report_Code = 'TJ_COST_CODE_EXPORT_EP_CSV_1' AND Is_Deleted = 0) AND Is_Deleted = 0;
			   END
	COMMIT;
END;
