CREATE PROCEDURE [CapsPay].[rp_ar_ach_direct_debit_by_batch]
( 
        @P_Start_Date DATE = NULL, 
        @P_End_Date DATE = NULL, 
        @P_Invoice_Payment_Batch_Id BIGINT = NULL, 
        @P_Eor_Id INT = NULL 
) 
AS 
BEGIN 
-- exec capspay.rp_ar_ach_direct_debit_by_batch        @P_Start_Date = '2019-06-20', @P_End_Date='2019-06-20', @P_Invoice_Payment_Batch_Id  = null, @P_Eor_Id  = null
-- exec capspay.rp_ar_ach_direct_debit_by_batch        @P_Start_Date = '2023-04-20', @P_End_Date='2023-04-20', @P_Invoice_Payment_Batch_Id  = 3705646, @P_Eor_Id  = null
-- exec capspay.rp_ar_ach_direct_debit_by_batch        @P_Start_Date =null, @P_End_Date=null, @P_Invoice_Payment_Batch_Id  = 3705649, @P_Eor_Id  = null
-- exec capspay.rp_ar_ach_direct_debit_by_batch        @P_Start_Date = NULL, @P_End_Date = NULL, @P_Invoice_Payment_Batch_Id  = 3701699, @P_Eor_Id  = null
SELECT  max(legal_name) legal_name
        ,max(cli.cc_prodco) cc_prodco
        ,max(proj.cc_project ) cc_project
        ,max(REPLACE(cli.client_name, '"', '')) AS production_name 
        ,max(REPLACE(proj.proj_name, '"', '')) AS project_title 
        ,inv.Invoice_Num 
        ,invoice_date 
        ,inv.Payment_Due_On 
        ,inv.Credit_Terms 
        ,inv.Amount 
        ,arb.Invoice_Payment_Batch_Id 
        ,arb.Batch_Total 
        ,arb.Total_Invoices_Paid 
        ,arb.Batch_File_Name 
FROM ( 
        SELECT distinct eor.Legal_Name 
                ,inv.invoice_num 
                ,ig.pay_date AS invoice_date 
                ,inv.payment_due_on 
                ,inv.credit_terms 
                ,p.Amount 
                ,inv.invoice_id 
                ,p.Invoice_Payment_Batch_Id 
        FROM capspay.pr_invoice_group ig (NOLOCK) 
        JOIN capspay.Pr_Invoice inv  (NOLOCK) ON ig.invoice_group_id = inv.invoice_group_id 
                AND inv.is_deleted = 0 
                AND ig.is_deleted = 0 
				-- and inv.Invoice_Num = 1001176082
        JOIN capspay.pr_invoice_payment p  (NOLOCK) ON inv.invoice_id = p.invoice_id 
                AND ig.is_deleted = 0 
                AND p.is_deleted = 0 
        JOIN capspay.aa_eor eor  (NOLOCK) ON eor.eor_id = ig.eor_id 
                AND eor.is_deleted = 0 
                AND (@P_Eor_Id IS NULL OR ig.eor_id = @P_Eor_Id) 
        ) inv 
JOIN capspay.pa_batch ba (NOLOCK) ON inv.invoice_id = ba.invoice_id 
        AND ba.is_deleted = 0 
JOIN capspay.cl_project proj (NOLOCK) ON ba.project_id = proj.project_id 
        AND proj.is_deleted = 0 
JOIN capspay.cl_client cli  (NOLOCK) ON proj.client_id = cli.client_id 
        AND cli.is_deleted = 0 
JOIN capspay.pr_invoice_payment_batch arb  (NOLOCK) ON inv.Invoice_Payment_Batch_Id = arb.Invoice_Payment_Batch_Id 
        AND arb.Is_Deleted = 0 
        AND (@P_Invoice_Payment_Batch_Id IS NULL OR arb.Invoice_Payment_Batch_Id = @P_Invoice_Payment_Batch_Id) 
WHERE (@P_Start_Date IS NULL OR arb.Batch_Processed_On BETWEEN @P_Start_Date AND @P_End_Date) 
group by inv.Invoice_Num 
        ,invoice_date 
        ,inv.Payment_Due_On 
        ,inv.Credit_Terms 
        ,inv.Amount 
        ,arb.Invoice_Payment_Batch_Id 
        ,arb.Batch_Total 
        ,arb.Total_Invoices_Paid 
        ,arb.Batch_File_Name 
ORDER BY arb.Invoice_Payment_Batch_Id 
        ,arb.Batch_File_Name 
        ,production_name 
        ,project_title 
        ,invoice_num 
END 


