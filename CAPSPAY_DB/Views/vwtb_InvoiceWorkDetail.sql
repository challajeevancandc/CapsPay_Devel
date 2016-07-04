SET Quoted_identifier ON

Go

SET Ansi_nulls ON

Go

CREATE VIEW [CapsPay].[vwtb_InvoiceWorkDetail]
AS
  SELECT Aa_Eor.accountmate_db AS accountmate_db,
         Ax_Product_Line.product_line AS product_line,
         Ax_Product_Line.acct_mask AS acct_mask,
         Pa_Batch.office_id AS Office_Id,
         Cl_Project.client_id AS Client_Id,
         Cl_Project.proj_name AS Proj_Name,
         Cl_Client.client_name AS Client_Name,
         Cl_Client.am_customer_num AS am_customer_num,
         Pr_Invoice_Group.invoice_group_id AS Invoice_Group_Id,
         Pa_Batch.batch_id AS Batch_Id,
         Pr_Invoice_Group.pay_date AS pay_date,
         Pr_Invoice.invoice_id AS Invoice_Id,
         Pr_Invoice.invoice_num AS invoice_num,
         Eo_Eor_Employee_Master.ssn AS SSN,
         Tc_Timecard_Gross.rev_mask AS rev_mask,
         Tc_Timecard_Gross.exp_mask AS exp_mask,
         Tc_Timecard_Gross.g_gross AS pay_amount,
         Pr_Invoice_Group.is_finalized AS is_finalized,
         Pr_Invoice_Group.is_checks_printed AS is_checks_printed,
         Pr_Invoice_Group.is_sent_to_accounting AS is_sent_to_accounting,
         Pr_Invoice_Group.updated_on AS update_datetime,
         DATEDIFF(Hour, Pr_Invoice_Group.updated_on, GETDATE()) AS hours_since_last_update,
         DATEDIFF(Minute, Pr_Invoice_Group.updated_on, GETDATE()) AS minutes_since_last_update,
         Pa_Batch.batch_description AS Batch_Description
  FROM   Capspay.Pr_Invoice_Group (Nolock)
  JOIN   Capspay.Pr_Invoice (Nolock) ON Pr_Invoice_Group.invoice_group_id = Pr_Invoice.invoice_group_id
                                        AND Pr_Invoice.is_deleted = 0
                                        AND Pr_Invoice_Group.is_deleted = 0
  JOIN   Capspay.Pa_Batch (Nolock) ON Pr_Invoice.invoice_id = Pa_Batch.invoice_id
                                      AND Pa_Batch.is_deleted = 0
  JOIN   Capspay.Ps_Pay_Sheet (Nolock) ON Ps_Pay_Sheet.invoice_group_id = Pr_Invoice_Group.invoice_group_id
                                          AND Ps_Pay_Sheet.is_deleted = 0
                                          AND Pr_Invoice_Group.is_deleted = 0
  JOIN   Capspay.Tc_Timecard_Header (Nolock) ON Tc_Timecard_Header.pay_sheet_id = Ps_Pay_Sheet.pay_sheet_id
                                                AND Tc_Timecard_Header.is_deleted = 0
  --  ON pa_batch.Batch_Id = tc_timecard_header.Batch_Id
  --and pa_batch.Is_Deleted = 0
  --and tc_timecard_header.Is_Deleted = 0
  -- left JOIN CapsPay.tc_timecard_day (NOLOCK)
  --ON tc_timecard_header.Timecard_Header_Id = tc_timecard_day.Timecard_Header_Id 
  JOIN   Capspay.Tc_Timecard_Gross (Nolock) ON Tc_Timecard_Gross.timecard_header_id = Tc_Timecard_Header.timecard_header_id
                                               --                                                        AND tc_timecard_gross.timecard_day_id = tc_timecard_day.timecard_day_id
                                               AND Tc_Timecard_Gross.is_deleted = 0
  JOIN   Capspay.Eo_Eor_Employee (Nolock) ON Tc_Timecard_Header.eor_employee_id = Eo_Eor_Employee.eor_employee_id
  JOIN   Capspay.Eo_Eor_Employee_Master ON Eo_Eor_Employee.eor_employee_master_id = Eo_Eor_Employee_Master.eor_employee_master_id
                                           AND Eo_Eor_Employee.is_deleted = 0
                                           AND Eo_Eor_Employee_Master.is_deleted = 0
  JOIN   Capspay.Cl_Project (Nolock) ON Cl_Project.project_id = Pa_Batch.project_id
  JOIN   Capspay.Cl_Client (Nolock) ON Cl_Client.client_id = Cl_Project.client_id
  JOIN   Capspay.Ax_Product_Line (Nolock) ON Ax_Product_Line.product_line_id = Cl_Client.product_line_id
  JOIN   Capspay.Aa_Eor (Nolock) ON Aa_Eor.eor_id = Cl_Client.eor_id
  JOIN   Capspay.Ax_Office (Nolock) ON Ax_Office.office_id = Pr_Invoice_Group.office_id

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
Go 
