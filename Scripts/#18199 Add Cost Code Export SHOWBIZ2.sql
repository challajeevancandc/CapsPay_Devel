DECLARE @Report_Id BigInt;
--
-- TICKET #18199 add new Cost Code Export for Showbiz format 2
--
-- Deployment script:  copy parameters and options used in the Agillink format
/*
select ig.eor_id, inv.invoice_num, ig.invoice_group_id, cli.am_customer_num, df.disk_format
from capspay.pr_invoice_group ig
join capspay.pr_invoice inv
on ig.invoice_group_id = inv.invoice_group_id
and ig.is_deleted = 0
and inv.is_deleted = 0
and ig.is_sent_to_accounting = 1
and ig.pay_date between '2023-01-01' and '2023-01-31'
join capspay.cl_client cli
on ig.client_id = cli.client_id
join capspay.ax_disk_format df
on cli.disk_format_id = df.disk_format_id

SELECT * FROM CapsPay.Ax_Disk_Format WHERE Disk_Format like '%SHWBIZ%' AND Is_Deleted = 0
SELECT * FROM CapsPay.rp_report WHERE report_code like 'TJ_COST_CODE_EXPORT_SHWBIZ%' AND Is_Deleted = 0
SELECT * FROM Capspay.rp_report_param where report_id in (1063, 1115)
*/
IF EXISTS(SELECT 1 FROM CapsPay.Ax_Disk_Format WHERE Disk_Format = 'SHWBIZ2' AND Is_Deleted = 0)
	BEGIN
		PRINT 'Not adding: SHWBIZ2 already exists in Ax_Disk_Format';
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
				   ('SHWBIZ2'
				   ,0
				   ,0
				   ,getdate()
				   ,47069
				   ,'');
	END


IF EXISTS(SELECT 1 FROM CapsPay.rp_report WHERE report_code = 'TJ_COST_CODE_EXPORT_SHWBIZ2' AND Is_Deleted = 0)
BEGIN
	PRINT 'Not adding: SHWBIZ2 already exists in rp_report';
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
	select 'TJ_COST_CODE_EXPORT_SHWBIZ2'
			   ,'Cost Code Export (SHWBIZ2)'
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
			   ,'rp_cost_code_export_shwbiz2';

			   SELECT @report_id = Report_Id FROM CapsPay.rp_report WHERE report_code = 'TJ_COST_CODE_EXPORT_SHWBIZ2' AND Is_Deleted = 0;
			   IF @Report_Id IS NOT NULL AND EXISTS (SELECT Report_Id FROM CapsPay.rp_report WHERE Report_Code = 'TJ_COST_CODE_EXPORT_SHWBIZ2' AND Is_Deleted = 0)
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
						   ,47069
					FROM CapsPay.rp_report_param 
					WHERE Report_Id = (SELECT Report_Id FROM CapsPay.rp_report WHERE Report_Code = 'TJ_COST_CODE_EXPORT_SHWBIZ' AND Is_Deleted = 0) AND Is_Deleted = 0;
			   END
	COMMIT;
END;
