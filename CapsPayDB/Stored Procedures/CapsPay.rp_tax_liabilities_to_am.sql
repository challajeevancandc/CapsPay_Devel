SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE  PROCEDURE [CapsPay].[rp_tax_liabilities_to_am] 
(
	@P_Invoice_Group_Id_From BIGINT
)
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;



/*


[CapsPay].[rp_tax_liabilities_to_am] 
(
	@P_Invoice_Group_Id_From VARCHAR(50) 

2014-03-28:
BEGIN
Replacment for view: vw_tax_liabilities
select from view run time: 18.7 seconds on cologtn-test
select from view run time --1: 3 min 36 secs on colomysqlprod
select from view run time --2: 40 secs on colomysqlprod
SELECT * FROM vw_tax_liabilities where Invoice_Group_Id = 11482;

-- 2014-03-28:  the original view is below --------------------------------------------------------------------------
ALTER VIEW vw_tax_liabilities 
AS 
  SELECT inv_grp.Invoice_Group_Id AS Invoice_Group_Id,
    tax.is_employee_tax AS is_employee_tax,
    tax_type.is_employer AS is_employer,tax_type.exp_gl_acct AS exp_gl_acct,
    tax_type.lia_gl_acct AS lia_gl_acct,tax_type.tax_type AS tax_type,
    SUM(tax.amount) AS item_amount 
  FROM (((ps_eor_tax tax join pr_tax_type tax_type on(((tax.Tax_Type_Id = tax_type.Tax_Type_Id) 
  AND (tax.Is_Deleted = 0) 
  AND (tax_type.Is_Deleted = 0)))) 
  JOIN ps_pay_sheet pay_sht on(((tax.Pay_Sheet_Id = pay_sht.Pay_Sheet_Id) 
  AND (pay_sht.Is_Deleted = 0)))) 
  JOIN pr_invoice_group inv_grp 
  ON (((pay_sht.Invoice_Group_Id = inv_grp.Invoice_Group_Id) 
  AND (inv_grp.Is_Deleted = 0)))) 
  WHERE (tax_type.is_employer = 1) 
  GROUP BY inv_grp.Invoice_Group_Id,tax_type.tax_type,tax.is_employee_tax,tax_type.is_employer,tax_type.lia_gl_acct;
-- ----------------------------------------------------------------------------------------------------------------
END

SPROC: rp_tax_liabilities_to_am
run time: 0.16 of one second

CALL rp_tax_liabilities_to_am (
                       11482
);

EXEC rp_tax_liabilities_to_am 104656;
EXEC CAPSPAY.rp_tax_liabilities_to_am 274221;
                       
*/           
--  -----------------------------------
--  Grab the keys
--  -----------------------------------
	----------------------------------------------------------------------------------------------------
	-- Temp tables
	IF object_id('tempdb..#tmpKeys') IS NOT NULL
		DROP TABLE   #tmpKeys
	----------------------------------------------------------------------------------------------------

   SELECT sheet.Pay_Sheet_Id, inv_grp.Invoice_Group_Id
   INTO #tmpKeys FROM CapsPay.pr_invoice_group inv_grp
   INNER JOIN CapsPay.pr_invoice inv
   ON inv_grp.Invoice_Group_Id = inv.Invoice_Group_Id
   AND inv.Is_Deleted = 0
   INNER JOIN CapsPay.pa_batch batch
   ON inv.Invoice_Id = batch.Invoice_Id
   AND batch.Is_Deleted = 0
   INNER JOIN CapsPay.pr_invoice inv2
   ON inv_grp.Invoice_Group_Id = inv2.Invoice_Group_Id
   AND inv2.Is_Deleted = 0
   INNER JOIN CapsPay.pa_batch batch2
   ON inv2.Invoice_Id = batch2.Invoice_Id
   AND batch2.Is_Deleted = 0
   INNER JOIN CapsPay.ps_pay_sheet sheet
   ON sheet.Invoice_Group_Id = inv_grp.Invoice_Group_Id
   AND inv_grp.Is_Deleted = 0
   INNER JOIN CapsPay.cl_project proj
   ON batch.Project_Id = proj.Project_Id
   AND proj.Is_Deleted = 0
   INNER JOIN CapsPay.cl_client cli
   ON proj.Client_Id = cli.Client_Id
   AND cli.Is_Deleted = 0
   INNER JOIN CapsPay.ax_office office
   ON batch.Office_Id = office.Office_Id
   AND office.Is_Deleted = 0
--   INNER JOIN CapsPay.pc_pay_card_gross pcGross
--   ON sheet.Pay_Sheet_Id = pcGross.Pay_Sheet_Id
--   AND pcGross.Is_Deleted = 0
   INNER JOIN CapsPay.tc_timecard_header tch on tch.Pay_Sheet_id = sheet.Pay_Sheet_id
	and tch.Is_Deleted = 0
   left JOIN CapsPay.em_project_employee proj_emp
   ON sheet.Project_Employee_Id = proj_emp.Project_Employee_Id
   AND proj_emp.Is_Deleted = 0
   left JOIN CapsPay.em_employee emp
   ON proj_emp.Employee_Id = emp.Employee_Id
   AND emp.Is_Deleted = 0
   INNER JOIN CapsPay.eo_eor_employee eor_emp
   ON sheet.Eor_Employee_Id = eor_emp.Eor_Employee_Id
   AND eor_emp.Is_Deleted = 0
   WHERE -- inv_grp.idEOR = peor AND
   inv_grp.Invoice_Group_Id = @P_Invoice_Group_Id_From
   AND inv_grp.Is_Deleted = 0
   GROUP BY sheet.Pay_Sheet_Id,inv_grp.Invoice_Group_Id
   

  SELECT   inv_grp.Invoice_Group_Id AS Invoice_Group_Id,
    tax.is_employee_tax AS is_employee_tax,
    tax_type.is_employer AS is_employer,tax_type.exp_gl_acct AS exp_gl_acct,
    tax_type.lia_gl_acct AS lia_gl_acct,tax_type.tax_type AS tax_type,
    SUM(tax.amount) AS item_amount
   FROM #tmpKeys JOIN CapsPay.ps_pay_sheet pay_sht ON  #tmpKeys.Pay_Sheet_Id = pay_sht.Pay_Sheet_Id
   AND pay_sht.Is_Deleted = 0
   JOIN CapsPay.pr_invoice_group inv_grp ON pay_sht.Invoice_Group_Id = inv_grp.Invoice_Group_Id
   AND inv_grp.Is_Deleted = 0
   JOIN CapsPay.tc_timecard_header tch on pay_sht.Pay_sheet_id = tch.pay_sheet_id
	and tch.Is_Deleted = 0
   JOIN  CapsPay.ps_eor_tax tax ON tax.Timecard_header_Id = tch.Timecard_Header_id
   AND tax.Is_Deleted = 0
   JOIN CapsPay.pr_tax_type tax_type ON tax.Tax_Type_Id = tax_type.Tax_Type_Id
   AND tax_type.Is_Deleted = 0
--  JOIN ps_pay_sheet pay_sht on(((tax.Pay_Sheet_Id = pay_sht.Pay_Sheet_Id) 
--  AND (pay_sht.Is_Deleted = 0)))) 
   WHERE tax_type.is_employer = 1
   GROUP BY inv_grp.Invoice_Group_Id,tax_type.tax_type,tax.is_employee_tax,tax_type.is_employer,
   tax_type.lia_gl_acct,tax_type.exp_gl_acct

	----------------------------------------------------------------------------------------------------
	-- Drop Temp tables
	IF object_id('tempdb..#tmpKeys') IS NOT NULL
		DROP TABLE   #tmpKeys
	----------------------------------------------------------------------------------------------------
  
END




GO
