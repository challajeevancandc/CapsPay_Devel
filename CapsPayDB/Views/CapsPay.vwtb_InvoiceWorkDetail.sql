SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW [CapsPay].[vwtb_InvoiceWorkDetail] 
AS 
/*
	test: 
		select SUM(pay_amount) from capspay.[vwtb_InvoiceWorkDetail] where invoice_group_id = 278158   ;
		select * from capspay.[vwtb_InvoiceWorkDetail] where invoice_group_id = 27815   ;
		select sum(pay_amount) from capspay.[vwtb_InvoiceWorkDetail] where invoice_group_ID = 271799    ;
	select * from capsuniv..gltrsn where cinterfund = '271799' ORDER by cacctid;
	income is negative
	expense is positive
	select * from capsuniv..gltrsn where dtrs >= '2016-09-17' and  cname in ('rp_work_detail_to_am:rev', 'rp_work_detail_to_am:exp')
	order by dtrs, cinterfund, cacctid;
	select * from capsuniv..gltrsn where cinterfund = '271799' ORDER by cacctid;
	SELECT newid(), invoice_group_id, '0001',  rev_mask, invoice_num, am_customer_num, 'US', CONVERT(CHAR(4), YEAR(pay_date)) AS cyear,
	CONVERT(char(2), MONTH(pay_date)) AS cpdno, '' as cstatus, 'TJ' AS csource,
	idinvoice_ as  FROM [EL-DB-01\CAPSPAY].[Caps_Pay_Payroll_Prod].capspay.[vwtb_InvoiceWorkDetail] where invoice_group_ID = 271799    ;



*/
SELECT
  aa_eor.accountmate_db                  AS accountmate_db,
  ax_product_line.product_line           AS product_line,
  ax_product_line.acct_mask              AS acct_mask,
  pa_batch.Office_id                      AS Office_Id,
  cl_project.Client_Id                    AS Client_Id,
  cl_project.Proj_Name                   AS Proj_Name,
  cl_client.Client_Name                  AS Client_Name,
  cl_client.am_customer_num              AS am_customer_num,
  pr_invoice_group.Invoice_group_id       AS Invoice_Group_Id,
  pa_batch.Batch_id                       AS Batch_Id,
  pr_invoice_group.pay_date              AS pay_date,
  pr_invoice.Invoice_Id                   AS Invoice_Id,
  pr_invoice.invoice_num                 AS invoice_num,
  eo_eor_employee_master.SSN                    AS SSN,
  tc_timecard_gross.rev_mask             AS rev_mask,
  tc_timecard_gross.exp_mask             AS exp_mask,
  CONVERT(DECIMAL(20, 2), tc_timecard_gross.g_gross)           AS pay_amount,
  pr_invoice_group.is_finalized          AS is_finalized,
  pr_invoice_group.is_checks_printed     AS is_checks_printed,
  pr_invoice_group.is_sent_to_accounting AS is_sent_to_accounting,
  pr_invoice_group.updated_on       AS update_datetime,
  DATEDIFF(HOUR, pr_invoice_group.updated_on,GETDATE()) AS hours_since_last_update,
  DATEDIFF(MINUTE,pr_invoice_group.updated_on,GETDATE()) AS minutes_since_last_update,
  pa_batch.Batch_Description             AS Batch_Description
FROM  [CapsPay].tc_timecard_header (NOLOCK)
            JOIN [CapsPay].tc_timecard_gross
              ON tc_timecard_header.timecard_header_id = tc_timecard_gross.timecard_header_id
           JOIN [CapsPay].pa_batch (NOLOCK)
             ON tc_timecard_header.Batch_id = pa_batch.Batch_id
          JOIN [CapsPay].pr_invoice (NOLOCK)
            ON pr_invoice.Invoice_id = pa_batch.Invoice_id
         JOIN [CapsPay].pr_invoice_group (NOLOCK)
           ON pr_invoice.Invoice_group_id = pr_invoice_group.Invoice_group_id
        JOIN [CapsPay].eo_eor_employee (NOLOCK)
          ON tc_timecard_header.eor_employee_id = eo_eor_employee.eor_employee_id
        JOIN [CapsPay].eo_eor_employee_master (NOLOCK)
          ON eo_eor_employee.eor_employee_master_id = eo_eor_employee_master.eor_employee_master_id
       JOIN [CapsPay].cl_project (NOLOCK)
         ON cl_project.Project_id = pa_batch.Project_id
      JOIN [CapsPay].cl_client (NOLOCK)
        ON cl_client.Client_id = cl_project.Client_id
     LEFT JOIN [CapsPay].ax_product_line (NOLOCK)
       ON ax_product_line.Product_line_id = cl_client.product_line_id
    JOIN [CapsPay].aa_eor (NOLOCK)
      ON aa_eor.eor_id = cl_client.eor_id
   LEFT JOIN [CapsPay].ax_office (NOLOCK)
     ON ax_office.Office_id = pr_invoice_group.Office_id
WHERE (pr_invoice_group.is_finalized = 1)
       AND (pr_invoice_group.is_checks_printed = 1)
       AND (pr_invoice_group.Is_Deleted = 0)
       AND (pr_invoice.Is_Deleted = 0)
       AND (pa_batch.Is_Deleted = 0)
       AND (tc_timecard_header.Is_Deleted = 0)
       AND (tc_timecard_gross.Is_Deleted = 0)
       AND (cl_client.Is_Deleted = 0)
       AND (cl_project.Is_Deleted = 0)
       AND (ax_product_line.Is_Deleted = 0)
       AND (aa_eor.Is_deleted = 0)
       AND (ax_office.Is_Deleted = 0)
       AND (eo_eor_employee.Is_Deleted = 0)
UNION ALL
SELECT
  aa_eor.accountmate_db                  AS accountmate_db,
  ax_product_line.product_line           AS product_line,
  ax_product_line.acct_mask              AS acct_mask,
  pa_batch.Office_id                      AS Office_Id,
  cl_project.Client_Id                    AS Client_Id,
  cl_project.Proj_Name                   AS Proj_Name,
  cl_client.Client_Name                  AS Client_Name,
  cl_client.am_customer_num              AS am_customer_num,
  pr_invoice_group.Invoice_group_id       AS Invoice_Group_Id,
  pa_batch.Batch_id                       AS Batch_Id,
  pr_invoice_group.pay_date              AS pay_date,
  pr_invoice.Invoice_Id                   AS Invoice_Id,
  pr_invoice.invoice_num                 AS invoice_num,
  eo_eor_employee_master.SSN                    AS SSN,
  tc_other_pay.rev_mask             AS rev_mask,
  tc_other_pay.exp_mask             AS exp_mask,
  CONVERT(DECIMAL(20, 2), tc_other_pay.Other_Pay_Total_Gross)           AS pay_amount,
  pr_invoice_group.is_finalized          AS is_finalized,
  pr_invoice_group.is_checks_printed     AS is_checks_printed,
  pr_invoice_group.is_sent_to_accounting AS is_sent_to_accounting,
  pr_invoice_group.updated_on       AS update_datetime,
  DATEDIFF(HOUR, pr_invoice_group.updated_on,GETDATE()) AS hours_since_last_update,
  DATEDIFF(MINUTE,pr_invoice_group.updated_on,GETDATE()) AS minutes_since_last_update,
  pa_batch.Batch_Description             AS Batch_Description
FROM  [CapsPay].tc_timecard_header (NOLOCK)
            JOIN [CapsPay].tc_other_pay
              ON tc_timecard_header.timecard_header_id = tc_other_pay.timecard_header_id
           JOIN [CapsPay].pa_batch (NOLOCK)
             ON tc_timecard_header.Batch_id = pa_batch.Batch_id
          JOIN [CapsPay].pr_invoice (NOLOCK)
            ON pr_invoice.Invoice_id = pa_batch.Invoice_id
         JOIN [CapsPay].pr_invoice_group (NOLOCK)
           ON pr_invoice.Invoice_group_id = pr_invoice_group.Invoice_group_id
        JOIN [CapsPay].eo_eor_employee (NOLOCK)
          ON tc_timecard_header.eor_employee_id = eo_eor_employee.eor_employee_id
        JOIN [CapsPay].eo_eor_employee_master (NOLOCK)
          ON eo_eor_employee.eor_employee_master_id = eo_eor_employee_master.eor_employee_master_id
       JOIN [CapsPay].cl_project (NOLOCK)
         ON cl_project.Project_id = pa_batch.Project_id
      JOIN [CapsPay].cl_client (NOLOCK)
        ON cl_client.Client_id = cl_project.Client_id
     LEFT JOIN [CapsPay].ax_product_line (NOLOCK)
       ON ax_product_line.Product_line_id = cl_client.product_line_id
    JOIN [CapsPay].aa_eor (NOLOCK)
      ON aa_eor.eor_id = cl_client.eor_id
   LEFT JOIN [CapsPay].ax_office (NOLOCK)
     ON ax_office.Office_id = pr_invoice_group.Office_id
WHERE (pr_invoice_group.is_finalized = 1)
       AND (pr_invoice_group.is_checks_printed = 1)
       AND (pr_invoice_group.Is_Deleted = 0)
       AND (pr_invoice.Is_Deleted = 0)
       AND (pa_batch.Is_Deleted = 0)
       AND (tc_timecard_header.Is_Deleted = 0)
       AND (tc_other_pay.Is_Deleted = 0)
       AND (cl_client.Is_Deleted = 0)
       AND (cl_project.Is_Deleted = 0)
       AND (ax_product_line.Is_Deleted = 0)
       AND (aa_eor.Is_deleted = 0)
       AND (ax_office.Is_Deleted = 0)
       AND (eo_eor_employee.Is_Deleted = 0)
UNION ALL
SELECT
  aa_eor.accountmate_db                  AS accountmate_db,
  ax_product_line.product_line           AS product_line,
  ax_product_line.acct_mask              AS acct_mask,
  pa_batch.Office_id                      AS Office_Id,
  cl_project.Client_Id                    AS Client_Id,
  cl_project.Proj_Name                   AS Proj_Name,
  cl_client.Client_Name                  AS Client_Name,
  cl_client.am_customer_num              AS am_customer_num,
  pr_invoice_group.Invoice_group_id       AS Invoice_Group_Id,
  pa_batch.Batch_id                       AS Batch_Id,
  pr_invoice_group.pay_date              AS pay_date,
  pr_invoice.Invoice_Id                   AS Invoice_Id,
  pr_invoice.invoice_num                 AS invoice_num,
  eo_eor_employee_master.SSN                    AS SSN,
  tc_expense.rev_mask             AS rev_mask,
  tc_expense.exp_mask             AS exp_mask,
  CONVERT(DECIMAL(20, 2), tc_expense.Expense_Amount)           AS pay_amount,
  pr_invoice_group.is_finalized          AS is_finalized,
  pr_invoice_group.is_checks_printed     AS is_checks_printed,
  pr_invoice_group.is_sent_to_accounting AS is_sent_to_accounting,
  pr_invoice_group.updated_on       AS update_datetime,
  DATEDIFF(HOUR, pr_invoice_group.updated_on,GETDATE()) AS hours_since_last_update,
  DATEDIFF(MINUTE,pr_invoice_group.updated_on,GETDATE()) AS minutes_since_last_update,
  pa_batch.Batch_Description             AS Batch_Description
FROM  [CapsPay].tc_timecard_header (NOLOCK)
            JOIN [CapsPay].tc_expense
              ON tc_timecard_header.timecard_header_id = tc_expense.timecard_header_id
           JOIN [CapsPay].pa_batch (NOLOCK)
             ON tc_timecard_header.Batch_id = pa_batch.Batch_id
          JOIN [CapsPay].pr_invoice (NOLOCK)
            ON pr_invoice.Invoice_id = pa_batch.Invoice_id
         JOIN [CapsPay].pr_invoice_group (NOLOCK)
           ON pr_invoice.Invoice_group_id = pr_invoice_group.Invoice_group_id
        JOIN [CapsPay].eo_eor_employee (NOLOCK)
          ON tc_timecard_header.eor_employee_id = eo_eor_employee.eor_employee_id
        JOIN [CapsPay].eo_eor_employee_master (NOLOCK)
          ON eo_eor_employee.eor_employee_master_id = eo_eor_employee_master.eor_employee_master_id
       JOIN [CapsPay].cl_project (NOLOCK)
         ON cl_project.Project_id = pa_batch.Project_id
      JOIN [CapsPay].cl_client (NOLOCK)
        ON cl_client.Client_id = cl_project.Client_id
     LEFT JOIN [CapsPay].ax_product_line (NOLOCK)
       ON ax_product_line.Product_line_id = cl_client.product_line_id
    JOIN [CapsPay].aa_eor (NOLOCK)
      ON aa_eor.eor_id = cl_client.eor_id
   LEFT JOIN [CapsPay].ax_office (NOLOCK)
     ON ax_office.Office_id = pr_invoice_group.Office_id
WHERE (pr_invoice_group.is_finalized = 1)
       AND (pr_invoice_group.is_checks_printed = 1)
       AND (pr_invoice_group.Is_Deleted = 0)
       AND (pr_invoice.Is_Deleted = 0)
       AND (pa_batch.Is_Deleted = 0)
       AND (tc_timecard_header.Is_Deleted = 0)
       AND (tc_expense.Is_Deleted = 0)
       AND (cl_client.Is_Deleted = 0)
       AND (cl_project.Is_Deleted = 0)
       AND (ax_product_line.Is_Deleted = 0)
       AND (aa_eor.Is_deleted = 0)
       AND (ax_office.Is_Deleted = 0)
       AND (eo_eor_employee.Is_Deleted = 0)

GO
