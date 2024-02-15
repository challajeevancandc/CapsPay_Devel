DECLARE @Report_Id BigInt;
--
----TKT 17929: QUICKBOOKS 9 CSV format only
--
-- Deployment script:  copy parameters and options used in QUICKBOOKS 8
--select * from CapsPay.Ax_Disk_Format WHERE Disk_Format like 'QUICKBOOKS%' AND Is_Deleted = 0
--select * from capspay.rp_report where report_name like '%Quickbooks%' AND Is_Deleted = 0


IF EXISTS(SELECT 1 FROM CapsPay.Ax_Disk_Format WHERE Disk_Format = 'QUICKBOOKS_CSV_2' AND Is_Deleted = 0)
	BEGIN
		PRINT 'Not adding: QUICKBOOKS_CSV_2 already exists in Ax_Disk_Format';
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
				   ('QUICKBOOKS_CSV_2'
				   ,0
				   ,0
				   ,getdate()
				   ,47069
				   ,'');
	END

IF EXISTS(select * from capspay.rp_report where report_name = 'Cost Code Export (Quickbooks_CSV_2)' AND Is_Deleted = 0)
BEGIN
	PRINT 'Not adding: Quickbooks_CSV_2 already exists in rp_report';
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
	select 'TJ_COST_CODE_EXPORT_QUICKBOOKS_CSV_2'
			   ,'Cost Code Export (Quickbooks_CSV_2)'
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
			   ,47069
			   ,0
			   ,NULL
			   ,3
			   ,0
			   ,'CSV'
			   ,'rp_cost_code_export_quickbooks9';


			   SELECT @Report_Id = Report_Id FROM CapsPay.rp_report WHERE report_code = 'TJ_COST_CODE_EXPORT_QUICKBOOKS_CSV_2' AND Is_Deleted = 0;
			   IF @Report_Id IS NOT NULL AND EXISTS (SELECT Report_Id FROM CapsPay.rp_report WHERE Report_Code = 'TJ_COST_CODE_EXPORT_QUICKBOOKS_CSV_2' AND Is_Deleted = 0)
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
						   ,47069
					FROM CapsPay.rp_report_param 
					WHERE Report_Id =  (SELECT Report_Id FROM CapsPay.rp_report WHERE Report_Code = 'TJ_COST_CODE_EXPORT_QUICKBOOKS_CSV' AND Is_Deleted = 0)
			   END

			   --select * FROM CapsPay.rp_report WHERE report_name = 'Cost Code Export (Quickbooks_CSV)' AND Is_Deleted = 0;
			   --select * from CapsPay.Rp_Param  where Param_id = 98  --invoice_number
	COMMIT;
END;