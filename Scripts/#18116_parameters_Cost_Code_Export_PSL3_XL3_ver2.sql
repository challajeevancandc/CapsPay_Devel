DECLARE @Report_Id BigInt;

--
-- TICKET #18116 add new Cost Code Export for PSL3_XL3 format
--
-- Deployment script:  copy parameters and options used in the TJ_COST_CODE_EXPORT_PSL3_XL format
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



*/
--Delete CapsPay.Ax_Disk_Format WHERE Disk_Format = 'PSL3_XL3'
IF EXISTS(SELECT 1 FROM CapsPay.Ax_Disk_Format WHERE Disk_Format = 'PSL3_XL3' AND Is_Deleted = 0)
	BEGIN
		PRINT 'Not adding: PSL3_XL3 already exists in Disk_Format';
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
				   ('PSL3_XL3'
				   ,0
				   ,0
				   ,getdate()
				   ,46606
				   ,'');
	END

--delete CapsPay.rp_report WHERE report_code = 'TJ_COST_CODE_EXPORT_PSL3_XL3' 
IF EXISTS(SELECT 1 FROM CapsPay.rp_report WHERE report_code = 'TJ_COST_CODE_EXPORT_PSL3_XL3' AND Is_Deleted = 0)
BEGIN
	PRINT 'Not adding: PSL3_XL3 already exists in rp_report';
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
	select 'TJ_COST_CODE_EXPORT_PSL3_XL3'
			   ,'Cost Code Export (PSL3_XL3)'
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
			   ,46606
			   ,0
			   ,NULL
			   ,3
			   ,0
			   ,'CSV'
			   ,'rp_cost_code_export_psl3_xl3';

--delete CapsPay.rp_report_param  WHERE Report_Id IN (SELECT Report_Id FROM CapsPay.rp_report WHERE Report_Code = 'TJ_COST_CODE_EXPORT_PSL3_XL3' AND Is_Deleted = 0) 
			   SELECT @report_id = Report_Id FROM CapsPay.rp_report WHERE report_code = 'TJ_COST_CODE_EXPORT_PSL3_XL3' AND Is_Deleted = 0;
			   IF @Report_Id IS NOT NULL AND EXISTS (SELECT Report_Id FROM CapsPay.rp_report WHERE Report_Code = 'TJ_COST_CODE_EXPORT_PSL3_XL3' AND Is_Deleted = 0)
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
						   ,707
					FROM CapsPay.rp_report_param 
					WHERE Report_Id = (SELECT Report_Id FROM CapsPay.rp_report WHERE Report_Code = 'TJ_COST_CODE_EXPORT_PSL3_XL2' AND Is_Deleted = 0) AND Is_Deleted = 0;
			   END
	COMMIT;
END;
