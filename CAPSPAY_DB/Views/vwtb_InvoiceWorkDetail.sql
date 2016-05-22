SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [CapsPay].[vwtb_InvoiceWorkDetail] 
AS 
/*


	test: 
		SELECT * FROM CapsPay.vwtb_InvoiceWorkDetail WHERE Invoice_Group_Id = 192583;

*/
SELECT
  aa_eor.accountmate_db                  AS accountmate_db,
  ax_product_line.product_line           AS product_line,
  ax_product_line.acct_mask              AS acct_mask,
  pa_batch.Office_Id                      AS Office_Id,
  cl_project.Client_Id                    AS Client_Id,
  cl_project.Proj_Name                   AS Proj_Name,
  cl_client.Client_Name                  AS Client_Name,
  cl_client.am_customer_num              AS am_customer_num,
  pr_invoice_group.Invoice_Group_Id       AS Invoice_Group_Id,
  pa_batch.Batch_Id                       AS Batch_Id,
  pr_invoice_group.pay_date              AS pay_date,
  pr_invoice.Invoice_Id                   AS Invoice_Id,
  pr_invoice.invoice_num                 AS invoice_num,
  eo_eor_employee_master.SSN                    AS SSN,
  tc_timecard_gross.rev_mask             AS rev_mask,
  tc_timecard_gross.exp_mask             AS exp_mask,
  tc_timecard_gross.g_gross           AS pay_amount,
  pr_invoice_group.is_finalized          AS is_finalized,
  pr_invoice_group.is_checks_printed     AS is_checks_printed,
  pr_invoice_group.is_sent_to_accounting AS is_sent_to_accounting,
  pr_invoice_group.updated_on       AS update_datetime,
  DATEDIFF(HOUR, pr_invoice_group.updated_on,GETDATE()) AS hours_since_last_update,
  DATEDIFF(MINUTE,pr_invoice_group.updated_on,GETDATE()) AS minutes_since_last_update,
  pa_batch.Batch_Description             AS Batch_Description
FROM  CapsPay.pr_invoice_group  (NOLOCK)
          JOIN CapsPay.pr_invoice  (NOLOCK)
            ON pr_invoice_group.Invoice_Group_Id = pr_invoice.Invoice_Group_Id
				and pr_invoice.Is_Deleted = 0
				and pr_invoice_group.Is_Deleted = 0
           JOIN CapsPay.pa_batch  (NOLOCK)
             ON pr_invoice.Invoice_Id = pa_batch.Invoice_Id
				and pa_batch.is_Deleted = 0
		  join CapsPay.ps_pay_sheet (NOLOCK)
			ON ps_pay_sheet.invoice_group_id = pr_invoice_group.invoice_group_id	
				and ps_pay_sheet.Is_Deleted = 0
				and pr_invoice_group.Is_Deleted = 0
		  JOIN CapsPay.tc_timecard_header (NOLOCK)
			on tc_timecard_header.Pay_Sheet_id = ps_pay_sheet.pay_sheet_id
			and tc_timecard_header.is_deleted = 0
		  --  ON pa_batch.Batch_Id = tc_timecard_header.Batch_Id
				--and pa_batch.Is_Deleted = 0
				--and tc_timecard_header.Is_Deleted = 0
		 -- left JOIN CapsPay.tc_timecard_day (NOLOCK)
			--ON tc_timecard_header.Timecard_Header_Id = tc_timecard_day.Timecard_Header_Id 
          JOIN CapsPay.tc_timecard_gross  (NOLOCK)
			ON tc_timecard_gross.timecard_header_id = Tc_Timecard_Header.timecard_header_id
--                                                        AND tc_timecard_gross.timecard_day_id = tc_timecard_day.timecard_day_id
                                                        AND tc_timecard_gross.is_deleted = 0
        JOIN CapsPay.eo_eor_employee  (NOLOCK)
          ON tc_timecard_header.Eor_Employee_Id = eo_eor_employee.Eor_Employee_Id
		JOIN  CapsPay.Eo_Eor_Employee_Master ON Eo_Eor_Employee.eor_employee_master_id = Eo_Eor_Employee_Master.eor_employee_master_id
			AND eo_eor_employee.Is_Deleted = 0
			AND eo_eor_employee_master.is_Deleted = 0
       JOIN CapsPay.cl_project  (NOLOCK)
         ON cl_project.Project_Id = pa_batch.Project_Id
      JOIN CapsPay.cl_client  (NOLOCK)
        ON cl_client.Client_Id = cl_project.Client_Id
     JOIN CapsPay.ax_product_line  (NOLOCK)
       ON ax_product_line.Product_Line_Id = cl_client.Product_Line_Id
    JOIN CapsPay.aa_eor  (NOLOCK)
      ON aa_eor.Eor_Id = cl_client.Eor_Id
  JOIN CapsPay.ax_office  (NOLOCK)
     ON ax_office.Office_Id = pr_invoice_group.Office_Id
--WHERE pr_invoice_group.is_finalized = 1
--       AND pr_invoice_group.is_checks_printed = 1
--       AND pr_invoice_group.Is_Deleted = 0
--       AND pr_invoice.Is_Deleted = 0
--       AND pa_batch.Is_Deleted = 0
--       AND tc_timecard_header.Is_Deleted = 0
--       AND tc_timecard_gross.Is_Deleted = 0
--       AND cl_client.Is_Deleted = 0
--       AND cl_project.Is_Deleted = 0
--       AND ax_product_line.Is_Deleted = 0
--       AND aa_eor.Is_Deleted = 0
--       AND ax_office.Is_Deleted = 0
--       AND eo_eor_employee.Is_Deleted = 0;

GO
