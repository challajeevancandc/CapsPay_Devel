SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

CREATE  PROCEDURE [CapsPay].[rp_register_to_am2] (
    @P_Office_Id_From INT = NULL,
    @P_Client_Name_From VARCHAR(100) = NULL,
    @P_Client_Name_To VARCHAR(100) = NULL,
    @P_Proj_Name_From VARCHAR(45) = NULL,
    @P_Proj_Name_To VARCHAR(45) = NULL,
    @P_Job_Number_From VARCHAR(20) = NULL,
    @P_Job_Number_To VARCHAR(20) = NULL,
    @P_Invoice_Group_Id_From INT = NULL,
    @P_Invoice_Group_Id_To INT = NULL,
    @P_Invoice_Num_From BIGINT = NULL,
    @P_Invoice_Num_To BIGINT = NULL,
    @P_Batch_Id_From BIGINT = NULL,
    @P_Batch_Id_To BIGINT = NULL,
    @P_Ssn_From VARCHAR(10) = NULL,
    @P_Ssn_To VARCHAR(10) = NULL,
    @P_Invoice_Date_From DATE = NULL,
    @P_Invoice_Date_To DATE = NULL,
    @P_Work_Start_Date_From DATE = NULL,
    @P_Work_Start_Date_To DATE = NULL,
    @P_Check_Date_From DATE = NULL,
    @P_Check_Date_To DATE = NULL,
    @P_Aggregate_By VARCHAR(50) = NULL,
    @P_Order_By VARCHAR(50) = NULL,
    @P_Eor_Id TINYINT = NULL,
    @P_User_Id INT = NULL
    )
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	/*

DECLARE @RC int
DECLARE @P_Office_Id_From int
DECLARE @P_Client_Name_From varchar(100)
DECLARE @P_Client_Name_To varchar(100)
DECLARE @P_Proj_Name_From varchar(45)
DECLARE @P_Proj_Name_To varchar(45)
DECLARE @P_Job_Number_From varchar(20)
DECLARE @P_Job_Number_To varchar(20)
DECLARE @P_Invoice_Group_Id_From int = 290020
DECLARE @P_Invoice_Group_Id_To int = 290020
DECLARE @P_Invoice_Num_From bigint
DECLARE @P_Invoice_Num_To bigint
DECLARE @P_Batch_Id_From bigint
DECLARE @P_Batch_Id_To bigint
DECLARE @P_Ssn_From varchar(10)
DECLARE @P_Ssn_To varchar(10)
DECLARE @P_Invoice_Date_From date
DECLARE @P_Invoice_Date_To date
DECLARE @P_Work_Start_Date_From date
DECLARE @P_Work_Start_Date_To date
DECLARE @P_Check_Date_From date
DECLARE @P_Check_Date_To date
DECLARE @P_Aggregate_By varchar(50) = 'Invoice'
DECLARE @P_Order_By varchar(50) = 'SSN'
DECLARE @P_Eor_Id tinyint = 1
DECLARE @P_User_Id int = 707


EXECUTE @RC = [CapsPay].[rp_register_to_am2] 
   @P_Office_Id_From
  ,@P_Client_Name_From
  ,@P_Client_Name_To
  ,@P_Proj_Name_From
  ,@P_Proj_Name_To
  ,@P_Job_Number_From
  ,@P_Job_Number_To
  ,@P_Invoice_Group_Id_From
  ,@P_Invoice_Group_Id_To
  ,@P_Invoice_Num_From
  ,@P_Invoice_Num_To
  ,@P_Batch_Id_From
  ,@P_Batch_Id_To
  ,@P_Ssn_From
  ,@P_Ssn_To
  ,@P_Invoice_Date_From
  ,@P_Invoice_Date_To
  ,@P_Work_Start_Date_From
  ,@P_Work_Start_Date_To
  ,@P_Check_Date_From
  ,@P_Check_Date_To
  ,@P_Aggregate_By
  ,@P_Order_By
  ,@P_Eor_Id
  ,@P_User_Id
GO

	*/
	----------------------------------------------------------------------------------------------------
	-- Temp tables   
	IF object_id('tempdb..#tmpKeys') IS NOT NULL
		DROP TABLE   #tmpKeys
	IF object_id('tempdb..#tmpTx') IS NOT NULL
		DROP TABLE   #tmpTx
	IF object_id('tempdb..#tmpCTab') IS NOT NULL
		DROP TABLE   #tmpCTab
	IF object_id('tempdb..#tmpPayments') IS NOT NULL
		DROP TABLE   #tmpPayments
	----------------------------------------------------------------------------------------------------

CREATE TABLE #tmpCTab (
    idtable BIGINT IDENTITY (1, 1) NOT NULL,
    Invoice_Group_Id BIGINT NOT NULL,
    Pay_Sheet_Id BIGINT NOT NULL,
    pay_type_order VARCHAR(10),
    pay_type_code VARCHAR(50),
    work_state VARCHAR(20),
    pay_units DECIMAL(10,4),
    pay_rate DECIMAL(10,4),
    pay_gross DECIMAL(10,2),
    pay_taxable_gross DECIMAL(10,2),
    pay_nontaxable_gross DECIMAL(10,2),
    pay_taxable_units DECIMAL(10,2),
    pay_nontaxable_units DECIMAL(10,2),   
    ded_type_code VARCHAR(50),
    ded_units DECIMAL(10,4),
    ded_rate DECIMAL(10,4),
    ded_gross DECIMAL(10,2),
	  rev_mask CHAR(30),
	  exp_mask CHAR(30),
	  rev_mask_corp CHAR(30),
	  exp_mask_corp CHAR(30),
    gl_acct_deduction CHAR(30),
    tax_state CHAR(4),
    Tax_Type_Id INT,
    lia_gl_acct CHAR(30),
	  rev_gl_acct CHAR(30),
    exp_gl_acct CHAR(30),
	PRIMARY KEY (idtable)
    );

CREATE TABLE #tmpTx (
    idtable BIGINT IDENTITY (1, 1) NOT NULL,
    Invoice_Group_Id BIGINT NOT NULL,
    Pay_Sheet_Id BIGINT,
    tx_type VARCHAR(10),
    pay_type_code VARCHAR(50),
    work_state VARCHAR(20),
    pay_units DECIMAL(10,4),
    pay_rate DECIMAL(10,4),
    sort_order VARCHAR(20), 
    pay_gross DECIMAL(10,2),
    pay_taxable_gross DECIMAL(10,2),
    pay_nontaxable_gross DECIMAL(10,2),
    pay_taxable_units DECIMAL(10,2),
    pay_nontaxable_units DECIMAL(10,2),
    ded_type_code VARCHAR(50),
    ded_units DECIMAL(10,4),
    ded_rate DECIMAL(10,4),
    ded_gross DECIMAL(10,2),
	  rev_mask CHAR(30),
	  exp_mask CHAR(30),
	  rev_mask_corp CHAR(30),
	  exp_mask_corp CHAR(30),
    gl_acct_deduction CHAR(30),
    tax_state CHAR(4),
    Tax_Type_Id INT,
    lia_gl_acct CHAR(30),
	  rev_gl_acct CHAR(30),
    exp_gl_acct CHAR(30),
    PRIMARY KEY (idtable)
    );
    



SELECT sheet.Pay_Sheet_Id, inv_grp.Invoice_Group_Id
INTO #tmpKeys
FROM CapsPay.pr_invoice_group inv_grp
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
            AND sheet.Is_Deleted = 0
    INNER JOIN CapsPay.cl_project proj
        ON batch.Project_Id = proj.Project_Id
            AND proj.Is_Deleted = 0
    INNER JOIN CapsPay.cl_client cli
        ON proj.Client_Id = cli.Client_Id
            AND cli.Is_Deleted = 0
    INNER JOIN CapsPay.ax_office office
        ON batch.Office_Id = office.Office_Id
            AND office.Is_Deleted = 0
    INNER JOIN CapsPay.Tc_Timecard_Header tch on tch.Pay_Sheet_Id = sheet.Pay_Sheet_Id
		AND tch.Is_Deleted = 0
	INNER JOIN Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
												AND tcd.is_deleted = 0
	INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
												AND tcg.timecard_day_id = tcd.timecard_day_id
											AND tcg.is_deleted = 0
    --LEFT JOIN CapsPay.em_project_employee proj_emp
    --    ON sheet.Project_Employee_Id = proj_emp.Project_Employee_Id
    --        AND proj_emp.Is_Deleted = 0
    --LEFT JOIN CapsPay.em_employee emp
    --    ON proj_emp.Employee_Id = emp.Employee_Id
    --        AND emp.Is_Deleted = 0
    INNER JOIN CapsPay.eo_eor_employee eor_emp
        ON sheet.Eor_Employee_Id = eor_emp.Eor_Employee_Id
            AND eor_emp.Is_Deleted = 0
	LEFT JOIN  CapsPay.Eo_Eor_Employee_Master ON eor_emp.eor_employee_master_id = Eo_Eor_Employee_Master.eor_employee_master_id
WHERE 
    (@P_Invoice_Group_Id_From IS NULL OR (inv_grp.Invoice_Group_Id >= @P_Invoice_Group_Id_From AND inv_grp.Invoice_Group_Id <= @P_Invoice_Group_Id_To))
    AND (@P_Invoice_Num_From IS NULL OR (inv.invoice_num >= @P_Invoice_Num_From AND inv.invoice_num <= @P_Invoice_Num_To))
    AND (@P_Batch_Id_From IS NULL OR (batch.Batch_Id >= @P_Batch_Id_From AND batch.Batch_Id <= @P_Batch_Id_To))
    AND (@P_Ssn_From IS NULL OR (Eo_Eor_Employee_Master.SSN >= @P_Ssn_From AND Eo_Eor_Employee_Master.SSN <= @P_Ssn_To))
    AND (@P_Office_Id_From IS NULL OR (office.Process_Center_Name = @P_Office_Id_From))
    AND (@P_Client_Name_From IS NULL OR (cli.Client_Name >= @P_Client_Name_From AND cli.Client_Name <= @P_Client_Name_To))
    AND (@P_Proj_Name_From IS NULL OR (proj.Proj_Name >= @P_Proj_Name_From AND proj.Proj_Name <= @P_Proj_Name_To))
    AND (@P_Job_Number_From IS NULL OR (proj.job_number >= @P_Job_Number_From AND proj.job_number <= @P_Job_Number_To))
    AND (@P_Invoice_Date_From IS NULL OR (inv_grp.pay_date >= @P_Invoice_Date_From AND inv_grp.pay_date <= @P_Invoice_Date_To))
    AND (@P_Work_Start_Date_From IS NULL OR (tcg.work_start_date >= @P_Work_Start_Date_From AND tcg.work_start_date <= @P_Work_Start_Date_To))
    AND (@P_Check_Date_From IS NULL OR (sheet.pay_date >= @P_Check_Date_From AND sheet.pay_date <= @P_Check_Date_To))
    AND inv_grp.Is_Deleted = 0
GROUP BY sheet.Pay_Sheet_Id, inv_grp.Invoice_Group_Id
;


INSERT INTO #tmpTx (
    Invoice_Group_Id,
    Pay_Sheet_Id,
    ded_type_code,
    pay_type_code,
    pay_units,
    pay_rate,
    sort_order,
    ded_gross,
    pay_taxable_gross,
    pay_nontaxable_gross,
    pay_taxable_units,
    pay_nontaxable_units,
	  rev_mask,
	  exp_mask,
	  rev_mask_corp,
	  exp_mask_corp,
    gl_acct_deduction,
    tax_state,
    Tax_Type_Id,
    lia_gl_acct,
	  rev_gl_acct,
    exp_gl_acct
    )
SELECT 
    #tmpKeys.Invoice_Group_Id,
    sheet.Pay_Sheet_Id,
    'DED' AS ded_type_code,
    LEFT(ISNULL(tax_type.description, SPACE(50)), 50) AS pay_type_code,
    0 AS pay_units,
    0 AS pay_rate,
    LEFT(ISNULL(tax_type.sort_order, SPACE(20)), 20) AS sort_order,
    SUM(ISNULL(emp_tax.amount,0)) AS ded_gross,
    0 AS taxable_gross,
    0 AS nontaxable_gross,
    0 AS taxable_units,
    0 AS nontaxable_units,
	'0000-00-00' AS rev_mask,
	'0000-00-00' AS exp_mask,
	'0000-00-00' AS rev_mask_corp,
	'0000-00-00' AS exp_mask_corp,
    '0000-00-00' AS gl_acct_deduction,
    tax_type.state AS tax_state,
    emp_tax.Tax_Type_Id,
    tax_type.lia_gl_acct,
    tax_type.rev_gl_acct,
    tax_type.exp_gl_acct
FROM #tmpKeys
    INNER JOIN CapsPay.ps_pay_sheet sheet
        ON #tmpKeys.Pay_Sheet_Id = sheet.Pay_Sheet_Id
            AND sheet.Is_Deleted = 0
	INNER JOIN CapsPay.tc_timecard_header tch on sheet.pay_sheet_id = tch.pay_sheet_id
		and tch.Is_Deleted = 0
    INNER JOIN CapsPay.ps_eor_tax emp_tax
        ON tch.Timecard_header_id = emp_tax.timecard_header_id
            AND emp_tax.is_employee_tax = 1
            AND emp_tax.Is_Deleted = 0
    INNER JOIN CapsPay.pr_tax_type tax_type
        ON emp_tax.Tax_Type_Id = tax_type.Tax_Type_Id
            AND tax_type.Is_Deleted = 0
GROUP BY sheet.Pay_Sheet_Id,
    #tmpKeys.Invoice_Group_Id,
--    ded_type_code,
    sort_order,
    tax_type.description, 
    tax_type.state,
    emp_tax.Tax_Type_Id,
    tax_type.lia_gl_acct,
    tax_type.rev_gl_acct,
    tax_type.exp_gl_acct
ORDER BY Pay_Sheet_Id,
    sort_order,
    tax_type.description;
    

SELECT 
    tch.Invoice_Group_Id,
    tch.Pay_Sheet_Id,
    ded_type.deduction_type AS ded_type_code,
    ded_type.description AS pay_type_code,
    SPACE(20) AS work_state,
    0 AS pay_units,
    0 AS pay_rate,
    ded_type.short_description AS sort_order,
    ISNULL(ded.amount,0) AS ded_gross,
    0 AS pay_taxable_gross,
    0 AS pay_nontaxable_gross,
    0 AS pay_taxable_units,
    0 AS pay_nontaxable_units,
	'0000-00-00' AS rev_mask,
	'0000-00-00' AS exp_mask,
	'0000-00-00' AS rev_mask_corp,
	'0000-00-00' AS exp_mask_corp,
    ded_type.gl_acct AS gl_acct_deduction,
    SPACE(5) AS tax_state,
    ded_type.Deduction_Type_Id AS Tax_Type_Id,
    ded_type.gl_acct AS lia_gl_acct,
    ded_type.gl_acct AS rev_gl_acct,
    ded_type.gl_acct AS exp_gl_acct
INTO #tmpTx2
FROM CapsPay.tc_timecard_deduction ded
JOIN
(
SELECT tch.Timecard_Header_Id, #tmpKeys.Invoice_Group_Id, #tmpKeys.Pay_Sheet_Id
FROM #tmpKeys JOIN
  CapsPay.tc_timecard_header tch ON #tmpKeys.Pay_Sheet_Id = tch.Pay_Sheet_Id
  AND tch.Is_Deleted = 0
--INNER JOIN
--  CapsPay.pc_pay_card pcd ON tch.Timecard_Header_Id = pcd.Timecard_Header_Id
--  AND       tch.Is_Deleted = 0
--  AND       pcd.Is_Deleted = 0
) tch
ON ded.Timecard_Header_Id = tch.Timecard_Header_Id
AND        ded.is_not_taken = 0 AND
            ded.Is_Deleted = 0
    INNER JOIN CapsPay.pr_deduction_type ded_type
        ON ded.Deduction_Type_Id = ded_type.Deduction_Type_Id;



INSERT INTO #tmpTx (
    Invoice_Group_Id,
    Pay_Sheet_Id,
    ded_type_code,
    pay_type_code,
    pay_units,
    pay_rate,
    sort_order,
    ded_gross,
    pay_taxable_gross,
    pay_nontaxable_gross,
    pay_taxable_units,
    pay_nontaxable_units,
	  rev_mask,
	  exp_mask,
	  rev_mask_corp,
	  exp_mask_corp,
    gl_acct_deduction)
SELECT 
    #tmpKeys.Invoice_Group_Id,
    #tmpKeys.Pay_Sheet_Id,  
    'DED' AS ded_type_code,
    CONCAT(ISNULL(pr_garnishment_type.garnishment_type, ''), 
        ISNULL(CONCAT(' - ',
        COALESCE(
            CASE WHEN (eo_garn.case_identifier = '') THEN  NULL ELSE eo_garn.case_identifier END , 
            CASE WHEN (eo_garn.order_identifier = '') THEN NULL ELSE eo_garn.order_identifier END,
            CASE WHEN (eo_garn.identifier = '') THEN NULL ELSE eo_garn.identifier END
        )),''))
    AS pay_type_code,    
    0 AS pay_units,
    0 AS pay_rate,
    100000 AS sort_order,
    SUM(ISNULL(garn.amount,0)) AS ded_gross,
    0 AS taxable_gross,
    0 AS nontaxable_gross,
    0 AS taxable_units,
    0 AS nontaxable_units,
	'0000-00-00' AS rev_mask,
	'0000-00-00' AS exp_mask,
	'0000-00-00' AS rev_mask_corp,
	'0000-00-00' AS exp_mask_corp,
 pr_garnishment_type.gl_acct AS gl_acct_deduction
FROM #tmpKeys  
    INNER JOIN CapsPay.ps_pay_sheet sheet
        ON #tmpKeys.Pay_Sheet_Id = sheet.Pay_Sheet_Id
            AND sheet.Is_Deleted = 0
    INNER JOIN CapsPay.ps_deduction garn
        ON sheet.Pay_Sheet_Id = garn.Pay_Sheet_Id
            AND garn.Is_Deleted = 0
    INNER JOIN CapsPay.eo_eor_employee_garnishment eo_garn
        ON garn.Eor_Employee_garnishment_id = eo_garn.Eor_Employee_garnishment_id
	--INNER JOIN CapsPay.tc_timecard_header tch on tch.Pay_Sheet_Id = sheet.Pay_Sheet_Id
	--	AND tch.Is_Deleted = 0
	--	and sheet.Is_Deleted = 0
    LEFT JOIN CapsPay.pr_garnishment_type ON eo_garn.garnishment_type_id = pr_garnishment_type.garnishment_type_id
GROUP BY #tmpKeys.Pay_Sheet_Id,
    #tmpKeys.Invoice_Group_Id,
    pr_garnishment_type.garnishment_type, 
	eo_garn.case_identifier, 
	eo_garn.order_identifier,
	eo_garn.identifier,
	pr_garnishment_type.gl_acct
ORDER BY #tmpKeys.Pay_Sheet_Id,
    sort_order,
    pay_type_code;




INSERT INTO #tmpTx (
    Invoice_Group_Id,
    Pay_Sheet_Id,
    ded_type_code,
    pay_type_code,
    pay_units,
    pay_rate,
    sort_order,
    ded_gross,
    pay_taxable_gross,
    pay_nontaxable_gross,
    pay_taxable_units,
    pay_nontaxable_units,
	  rev_mask,
	  exp_mask,
	  rev_mask_corp,
	  exp_mask_corp,
    gl_acct_deduction)
select 
    #tmpKeys.Invoice_Group_Id,
    #tmpKeys.Pay_Sheet_Id,  
    'DED' AS Tx_type,
    'Garnishment Credit' AS Pay_type_code,
    0 AS Pay_units,
    0 AS Pay_rate,
    100000 AS Sort_order,
    SUM(isnull(-garn_credit.amount, 0)) AS Pay_gross,
    0 AS taxable_gross,
    0 AS nontaxable_gross,
    0 AS taxable_units,
    0 AS nontaxable_units,
	'0000-00-00' AS rev_mask,
	'0000-00-00' AS exp_mask,
	'0000-00-00' AS rev_mask_corp,
	'0000-00-00' AS exp_mask_corp,
	pr_garnishment_type.gl_acct AS gl_acct_deduction
FROM #tmpKeys  
INNER JOIN CapsPay.ps_pay_sheet sheet
    ON #tmpKeys.Pay_Sheet_Id = sheet.Pay_Sheet_Id
        AND sheet.Is_Deleted = 0
join capspay.Eo_Eor_Employee_Garnishment_Credit garn_credit on sheet.pay_sheet_id = garn_credit.Pay_Sheet_Id	
	and garn_credit.is_deleted = 0
and garn_credit.is_deleted = 0
INNER JOIN CapsPay.eo_eor_employee_garnishment eo_garn
    ON garn_credit.Eor_Employee_garnishment_id = eo_garn.Eor_Employee_garnishment_id
LEFT JOIN CapsPay.pr_garnishment_type ON eo_garn.garnishment_type_id = pr_garnishment_type.garnishment_type_id
GROUP BY #tmpKeys.Pay_Sheet_Id,
    #tmpKeys.Invoice_Group_Id,
    pr_garnishment_type.garnishment_type, 
	eo_garn.case_identifier, 
	eo_garn.order_identifier,
	eo_garn.identifier,
	pr_garnishment_type.gl_acct
ORDER BY #tmpKeys.Pay_Sheet_Id,
    sort_order,
    pay_type_code;

INSERT INTO #tmpTx (
    Invoice_Group_Id,
    Pay_Sheet_Id,
    ded_type_code,
    pay_type_code,
    pay_units,
    pay_rate,
    sort_order,
    ded_gross,
    pay_taxable_gross,
    pay_nontaxable_gross,
    pay_taxable_units,
    pay_nontaxable_units,
	rev_mask,
	exp_mask,
	rev_mask_corp,
	exp_mask_corp,
    gl_acct_deduction)
SELECT 
    #tmpKeys.Invoice_Group_Id,
    sheet.Pay_Sheet_Id,
    'DED' AS ded_type_code,
    COALESCE('Trust Fund', vendor.vendor_name) AS payment_type,
    0 AS pay_units,
    0 AS pay_rate,
    1000000 AS sort_order,

    SUM(ISNULL(trust.amount,0)) AS ded_gross,
    0 AS taxable_gross,
    0 AS nontaxable_gross,
    0 AS taxable_units,
    0 AS nontaxable_units,
	'0000-00-00' AS rev_mask,
	'0000-00-00' AS exp_mask,
	'0000-00-00' AS rev_mask_corp,
	'0000-00-00' AS exp_mask_corp,
    gl.gl_acct AS gl_acct_deduction
FROM #tmpKeys
    INNER JOIN CapsPay.ps_pay_sheet sheet
        ON #tmpKeys.Pay_Sheet_Id = sheet.Pay_Sheet_Id
            AND sheet.Is_Deleted = 0
    INNER JOIN CapsPay.ps_deduction trust
        ON sheet.Pay_Sheet_Id = trust.Pay_Sheet_Id
            AND trust.Is_Deleted = 0
    INNER JOIN CapsPay.eo_eor_employee_minor_trust_fund eo_trust
        ON trust.Eor_Employee_minor_trust_fund_id = eo_trust.Eor_Employee_minor_trust_fund_id
            AND eo_trust.Is_Deleted = 0
    LEFT JOIN CapsPay.pr_vendor vendor
        ON eo_trust.Pr_Vendor_Id = vendor.Pr_Vendor_Id
            AND vendor.Is_Deleted = 0
    LEFT JOIN CapsPay.su_minor_trust gl ON  eo_trust.state = gl.state
GROUP BY sheet.Pay_Sheet_Id,
    #tmpKeys.Invoice_Group_Id,
    gl.gl_acct
ORDER BY Pay_Sheet_Id,
    sort_order,
    payment_type,
    gl.gl_acct;

  INSERT INTO #tmpTx (Invoice_Group_Id, Pay_Sheet_Id, ded_type_code, pay_type_code, work_state, pay_units, pay_rate, sort_order, ded_gross, pay_taxable_gross, pay_nontaxable_gross, pay_taxable_units, pay_nontaxable_units, rev_mask, exp_mask, rev_mask_corp, exp_mask_corp, gl_acct_deduction, tax_state, Tax_Type_Id, lia_gl_acct, rev_gl_acct, exp_gl_acct)
  SELECT Invoice_Group_Id, Pay_Sheet_Id, ded_type_code, pay_type_code, work_state, pay_units, pay_rate, sort_order, ded_gross, pay_taxable_gross, pay_nontaxable_gross, pay_taxable_units, pay_nontaxable_units, rev_mask, exp_mask, rev_mask_corp, exp_mask_corp, gl_acct_deduction, tax_state, Tax_Type_Id, lia_gl_acct, rev_gl_acct, exp_gl_acct
  FROM #tmpTx2;
  
  SELECT * FROM #tmpTx WHERE ded_gross != 0 OR pay_nontaxable_gross != 0 OR pay_nontaxable_gross != 0 ORDER BY pay_type_code, ded_type_code, idtable;

	----------------------------------------------------------------------------------------------------
	-- Drop Temp tables   
	IF object_id('tempdb..#tmpKeys') IS NOT NULL
		DROP TABLE   #tmpKeys
	IF object_id('tempdb..#tmpTx') IS NOT NULL
		DROP TABLE   #tmpTx
	IF object_id('tempdb..#tmpCTab') IS NOT NULL
		DROP TABLE   #tmpCTab
	----------------------------------------------------------------------------------------------------
   
END



GO
