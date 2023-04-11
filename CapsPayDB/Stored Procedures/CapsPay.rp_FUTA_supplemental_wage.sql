SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
select ig.eor_id, ig.Invoice_Group_Id, ps.Check_Number, tax.tax_type, tt.Description, tax.Amount, tax.Amount_Calculated_On, tax.Taxable_Amount
from capspay.pr_invoice_group ig (nolock)
join capspay.ps_pay_sheet ps (nolock)
on ig.invoice_group_id = ps.invoice_group_id
and ig.is_deleted = 0
and year(ps.pay_date) = 2022
join capspay.tc_timecard_header tch (nolock)
on ps.pay_sheet_id = tch.pay_sheet_id
and tch.is_deleted = 0
join capspay.ps_eor_tax tax (nolock)
on tax.Timecard_Header_Id = tch.Timecard_Header_Id
and tax.is_deleted = 0
join capspay.pr_tax_type tt (nolock)
on tax.tax_type_id = tt.Tax_Type_Id
where tt.tax_type LIKE '%ER_FUTA-SUP%'
and (tax.Amount != 0 or tax.Amount_Calculated_On != 0)
*/

create  PROCEDURE [CapsPay].[rp_futa_supplemental_wage] 
(
-- declare
    @pCorp VARCHAR(50)='1',
    @pCountry VARCHAR(50),
    @pClient_from VARCHAR(50),
    @pClient_to VARCHAR(50),
    @pProject_from VARCHAR(50),
    @pProject_to VARCHAR(50),
    @pSSN_from VARCHAR(50),
    @pSSN_to VARCHAR(50),
    @pCheckDate_from VARCHAR(50)='2022-01-01',
    @pCheckDate_to VARCHAR(50)='2022-12-31',
    @pQuarter CHAR(1),
    @pYear CHAR(4)='2022',
    @pRadioButton2 SMALLINT=1, -- Include Supplemental FUTA? (0 = default)
	@pEmployeeTypeRB VARCHAR(50),
	@pAggregateBy VARCHAR(50)='Check',   -- Check, Employee, Employee with Check
    @pShowAdjustment SMALLINT=1,    -- 0 - exclude, 1 - include (default), 2 - adjustments only, 3 - break out adjustments
    @pRadioButton SMALLINT, -- show payment comments (0 = default)
    @pPrintParams SMALLINT,
    @peor BIGINT=1,
    @pUserId BIGINT =707
)
AS sproc:
BEGIN
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
-- This procedure was converted on Wed Feb 18 17:51:51 2015 using Ispirer SQLWays 6.0 Build 2631 64bit Licensed to CAPS Payroll - David Lee - US (Professional License, Ispirer SQLWays 6.0 MySQL to MSSQLServer Database Migration Tool, 200 GB, 3000 Tables, 175000 LOC, 12 Months, 20150815).
 
-- --------------------------------------------------------------------------------
-- Target DB:   CAPS_PAY_PAYROLL
--
-- Description: Returns federal tax deposit data, by EOR, for a range of date parameters
--
-- Params:      see above. ** At a minimum, Year is required (either by Check Date or Year param)**
--
-- Test:       
/*
EXEC capspay.rp_FUTA_supplemental_wage
	1, -- @pCorp VARCHAR(50),
    NULL, -- @pCountry VARCHAR(50),
    null, -- @pClient_from VARCHAR(50),
    null, -- @pClient_to VARCHAR(50),
    NULL, -- @pProject_from VARCHAR(50),
    NULL, -- @pProject_to VARCHAR(50),
    NULL, -- @pSSN_from VARCHAR(50),
    NULL, -- @pSSN_to VARCHAR(50),
    '2022-01-01', -- @pCheckDate_from VARCHAR(50),
    '2022-12-31', -- @pCheckDate_to VARCHAR(50),
    NULL, -- @pQuarter CHAR(1),
    '2022', -- @pYear CHAR(4),
    1, -- @pRadioButton2 SMALLINT, -- Include Supplemental FUTA? (0 = default)
	NULL, -- @pEmployeeTypeRB VARCHAR(50),
	'Check', -- @pAggregateBy VARCHAR(50),   -- Check, Employee, Employee with Check
    NULL, -- @pShowAdjustment SMALLINT,    -- 0 - exclude, 1 - include (default), 2 - adjustments only, 3 - break out adjustments
    NULL, -- @pRadioButton SMALLINT, -- show payment comments (0 = default)
    1, -- @pPrintParams SMALLINT,
    1, -- @peor BIGINT,
    707 -- @pUserId BIGINT 
*/
--
-- History:	010/07/2014 - Bharath Pulusu
--          		Created SP
--				
-- --------------------------------------------------------------------------------
--
   DECLARE @SWGV_is_1042 VARCHAR(8000)
   DECLARE @SWGV_errorStr VARCHAR(8000)
   DECLARE @SWGV_pay_period_q VARCHAR(8000)
   DECLARE @SWGV_includeComments VARCHAR(8000)
   DECLARE @SWGV_is_includeSUPFUTA VARCHAR(8000)
   DECLARE @SWGV_paramStr VARCHAR(8000)
   DECLARE @SWGV_username VARCHAR(8000)
   DECLARE @SWGV_reportTitle VARCHAR(8000)
   
IF object_id('tempdb..#treport') IS NOT NULL
      DROP TABLE #treport

IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
      DROP TABLE   #tmpKeys

IF OBJECT_ID('tempdb..#tmpKeysPS') IS NOT NULL
      DROP TABLE   #tmpKeysPS

IF OBJECT_ID('tempdb..#tmpChk') IS NOT NULL
      DROP TABLE   #tmpChk

IF OBJECT_ID('tempdb..#tmpTax') IS NOT NULL
      DROP TABLE   #tmpTax

IF OBJECT_ID('tempdb..#tmpKeys2') IS NOT NULL
      DROP TABLE   #tmpKeys2

IF OBJECT_ID('tempdb..#tmpPSTax') IS NOT NULL
      DROP TABLE   #tmpPSTax

IF OBJECT_ID('tempdb..#tmpTaxAgg') IS NOT NULL
      DROP TABLE   #tmpTaxAgg

   CREATE TABLE #treport 
   (
      eor_id  BIGINT,
      eor_employee_id  BIGINT,
      crectype  VARCHAR(10),
      employee_type  VARCHAR(5),
      Pay_sheet_id  BIGINT,
      country  VARCHAR(20),
      pay_year_month  INT,
      client_name  VARCHAR(100),
      project_name  VARCHAR(75),
      SSN  VARCHAR(15),
      SSN_masked  VARCHAR(15),
      payee VARCHAR(75),
      last_name  VARCHAR(50),
      first_name  VARCHAR(50),
      birth_date  DATE,
      address1  VARCHAR(50),
      address2  VARCHAR(50),
      city  VARCHAR(50),
      state  VARCHAR(2),
      zip  VARCHAR(10),
      phone1  VARCHAR(20),
	
    -- fed_id VARCHAR(20),
    -- corp_name VARCHAR(150),
    
      cchkno  VARCHAR(20),
      is_void  SMALLINT,
      is_negative  SMALLINT,
      is_adjustment  SMALLINT,
      nfwtgross  DECIMAL(20,2),
      nfwttaxable  DECIMAL(20,2),
      nfwt  DECIMAL(20,2),
      nficagross  DECIMAL(20,2),
      nficaERtaxable  DECIMAL(20,2),
      nficaER  DECIMAL(20,2),
      nficaEEtaxable  DECIMAL(20,2),
      nficaEE  DECIMAL(20,2),
      nmedigross  DECIMAL(20,2),
      nmediEEtaxable  DECIMAL(20,2),
      nmediEE  DECIMAL(20,2),
      nmedi2gross  DECIMAL(20,2),
      nmedi2EEtaxable  DECIMAL(20,2),
      nmedi2EE  DECIMAL(20,2),
      nmediERtaxable  DECIMAL(20,2),
      nmediER  DECIMAL(20,2),
      nfutagross  DECIMAL(20,2),
      nfutataxable  DECIMAL(20,2),
      nfuta  DECIMAL(20,2),
      other_heading  VARCHAR(100),
      nothergross  DECIMAL(20,2),
      nothertaxable  DECIMAL(20,2),
      nother  DECIMAL(20,2),
      dcheck  DATETIME,
      check_status  CHAR(1),
    -- tax payment related
      tax_year_month  INT,
      pmt_year_month  INT,
      liability_date  DATE,
      payment_comment  VARCHAR(255),
      AM_cReportUser  VARCHAR(50),
      AM_cCompany  VARCHAR(50),
      AM_cTitle  VARCHAR(50),
      paramStr  VARCHAR(255)
   )
    
   IF @peor IS NULL
   BEGIN
      SELECT * FROM #treport
      RETURN
   END

-- Development
   IF ISNULL(CONVERT(VARCHAR,@peor),'') = '' -- running from CR, not Application
   BEGIN
      SET @pCorp = '57'  -- set to 57 when finished Dev - used for faster 'Database Verify'    
      SET @pCountry = NULL
      SET @pClient_from = NULL
      SET @pClient_to = NULL
      SET @pProject_from = NULL
      SET @pProject_to = NULL
      SET @pSSN_from = '100581804'
      SET @pSSN_to = '100581804'
      SET @pCheckDate_from = NULL
      SET @pCheckDate_to = NULL
      SET @pQuarter = 5
      SET @pYear = 2013
      SET @pEmployeeTypeRB = 'All'
      SET @pAggregateBy = 'Employee with Check'
      SET @pShowAdjustment = 1    -- 0 - exclude, 1 - include (default), 2 - adjustments only
      SET @pUserId = 8
   END
    
--  -----------------------------------
--  check for valid parameters/set defaults
--  -----------------------------------
   IF @pCountry IS NULL
      SET @pCountry = 'US'

   SET @SWGV_is_1042 = CAST(0 AS VARCHAR(MAX))
   IF @pCountry = '1042'
   BEGIN
      SET @SWGV_is_1042 = CAST(1 AS VARCHAR(MAX))
      SET @pCountry = 'US'
   END

--  if year is null, set to current year
   IF @pYear IS NULL
      SET @pYear = YEAR(GETDATE())

--  if dates entered, set year and don't allow cross year
   IF @pCheckDate_from IS NOT NULL
      IF YEAR(@pCheckDate_from) <> YEAR(@pCheckDate_to)
         SET @SWGV_errorStr = 'Dates must not span years' 
   ELSE
      SET @pYear = YEAR(@pCheckDate_from)
    

--  check quarter and year, and pay_period_q
   IF @pQuarter = '5'
      SET @pQuarter = NULL

   SET @SWGV_pay_period_q = CAST(NULL AS VARCHAR(MAX))
   IF ISNULL(CONVERT(VARCHAR,@pQuarter),'') != ''
      SET @SWGV_pay_period_q = CAST(CAST(@pYear  AS  CHAR(4))+RIGHT(REPLICATE('0', 2) + LEFT(CAST(@pQuarter  AS  CHAR(2)), 2), 2) AS VARCHAR(MAX))

   IF @pAggregateBy IS NULL
      SET @pAggregateBy = 'Check'

   IF @pShowAdjustment IS NULL
      SET @pShowAdjustment = 1 -- include

   SET @SWGV_includeComments = CAST(ISNULL(@pRadioButton,0) AS VARCHAR(MAX))
--	supplemental FUTA
   SET @SWGV_is_includeSUPFUTA = CAST(0 AS VARCHAR(MAX))
   IF ISNULL(@pRadioButton2,0) = 1
      SET @SWGV_is_includeSUPFUTA = CAST(1 AS VARCHAR(MAX)) -- include

--  -----------------------------------
--  Parameter/criteria string
--  -----------------------------------
   SET @SWGV_paramStr = ''
   IF @pCorp IS NOT NULL 
      SET @SWGV_paramStr = CONCAT(@SWGV_paramStr,'Corp: ',(SELECT  corp_name  FROM  Capspay.aa_eor  WHERE  eor_id  =  @pCorp), ';    ') 
   IF @pCountry IS NOT NULL 
      SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Country: ',@pCountry, ';    ') 
   IF @pClient_from IS NOT NULL 
   BEGIN
      SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Client: ',@pClient_from) 
      IF @pClient_to IS NOT NULL AND @pClient_to != @pClient_from 
         SET @SWGV_paramStr = CONCAT(@SWGV_paramStr,' to ',@pClient_to, ';    ') 
   ELSE 
      SET @SWGV_paramStr = CONCAT(@SWGV_paramStr,';    ') 
   END 
   IF @pProject_from IS NOT NULL 
   BEGIN
      SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Project: ',@pProject_from) 
      IF @pProject_to IS NOT NULL AND @pProject_to != @pProject_from 
         SET @SWGV_paramStr = CONCAT(@SWGV_paramStr,' to ',@pProject_to, ';    ') 
   ELSE 
      SET @SWGV_paramStr = CONCAT(@SWGV_paramStr,';    ') 
   END 
   IF @pSSN_from IS NOT NULL 
   BEGIN
      SET @SWGV_paramStr =CONCAT( @SWGV_paramStr,'SSN: ',@pSSN_from) 
      IF @pSSN_to IS NOT NULL AND @pSSN_to != @pSSN_from 
         SET @SWGV_paramStr =CONCAT(@SWGV_paramStr,' to ',@pSSN_to, ';    ') 
   ELSE 
      SET @SWGV_paramStr =CONCAT(@SWGV_paramStr,';    ') 
   END 
   IF @pCheckDate_from IS NOT NULL 
   BEGIN
      SET @SWGV_paramStr = CONCAT(@SWGV_paramStr,'Check Date: ',FORMAT(CAST(@pCheckDate_from AS DATE),'MM/dd/yyyy')) 
      IF @pCheckDate_to IS NOT NULL AND @pCheckDate_to != @pCheckDate_from 
         SET @SWGV_paramStr = CONCAT(@SWGV_paramStr,' to ',FORMAT(CAST(@pCheckDate_to AS DATE),'MM/dd/yyyy'), ';    ')
   ELSE 
      SET @SWGV_paramStr =CONCAT(@SWGV_paramStr,';    ') 
   END 
   SET @SWGV_paramStr =CONCAT(@SWGV_paramStr, 'Quarter: ',CASE  WHEN  @pQuarter  IS  NULL
	 THEN  'Full Year' 
	 ELSE  @pQuarter   END, ';    ' )
   IF @pYear IS NOT NULL 
      SET @SWGV_paramStr = CONCAT(@SWGV_paramStr,'Year: ',@pYear, ';    ') 
   IF @pRadioButton2 IS NOT NULL 
      SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Include Supplemental FUTA?: ',(CASE  @pRadioButton2  WHEN  0  THEN  'Exclude'  WHEN  1  THEN  'Include'  END), ';    ') 
   IF @pEmployeeTypeRB IS NOT NULL 
      SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Employee Type: ',@pEmployeeTypeRB, ';    ') 
   IF @pAggregateBy IS NOT NULL 
      SET @SWGV_paramStr = CONCAT(@SWGV_paramStr,'Aggregate By: ',@pAggregateBy, ';    ' ) 
   IF @pShowAdjustment IS NOT NULL 
      SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Adjustments: ',(CASE  @pShowAdjustment  WHEN  0  THEN  'Exclude'  WHEN  1  THEN  'Include'  WHEN  2  THEN  'Adjustments only'  END)+ ';    ') 
   SET @SWGV_username = (SELECT CONCAT(ISNULL(usr.first_Name, ''),' ',ISNULL(usr.last_name, '')) FROM Capspay.sys_security_user usr WHERE usr.Security_user_id = @pUserId) 
   SET @SWGV_reportTitle = CASE  WHEN  @pCountry  =  'US'
	 THEN (CASE  WHEN  @SWGV_is_1042  =  1
	 THEN  '1042 - ' 
	 ELSE  ''   END) 
	 ELSE  @pCountry+ ' - '   END+ 'FUTA Supplemental Wage Report' 
--  -----------------------------------
--  Temp tables 
--  -----------------------------------

   CREATE TABLE #tmpKeys 
   (
      eor_id  BIGINT,
      Invoice_group_id  BIGINT,
      Pay_sheet_id  BIGINT,
      check_number  INT,
      Timecard_Header_Id  BIGINT,
      Pay_sheet_reprint_id  BIGINT,
      pay_year_month  INT,
      employee_type  VARCHAR(20),
      total_gross  DECIMAL(20,2),
      is_void  SMALLINT DEFAULT 0,
      is_negative  SMALLINT DEFAULT 0,
      is_adjustment  SMALLINT DEFAULT 0
   )

   CREATE TABLE #tmpKeysPS 
   (
      Pay_sheet_id  BIGINT,
      check_number  INT,
      employee_type  VARCHAR(20),
      is_adjustment  SMALLINT DEFAULT 0,
      PRIMARY KEY(Pay_sheet_Id)
    
   )

   CREATE TABLE #tmpChk 
   (
      Pay_sheet_id  BIGINT,
      payment_status  VARCHAR(20),
      is_negative  SMALLINT DEFAULT 0,
      check_number  VARCHAR(1000)
    
   )

   CREATE TABLE #tmpTax 
   (
      table_id  BIGINT IDENTITY,
      eor_id  BIGINT,
      Invoice_group_id  BIGINT,
      country  VARCHAR(20),
      pay_year_month  INT,
      Pay_sheet_id  BIGINT,
      total_gross  DECIMAL(20,2),
      is_void  SMALLINT DEFAULT 0,
      is_negative  SMALLINT DEFAULT 0,
      Tax_type_id  BIGINT,
      tax_code  VARCHAR(10),
      tax_code_heading  VARCHAR(100),
      tax_taxable  DECIMAL(20,2),
      tax_gross  DECIMAL(20,2),
      tax_amount  DECIMAL(20,2),
      PRIMARY KEY(table_id)
    
    
   )
--  -----------------------------------
--  Grab all the keys
--  -----------------------------------
   INSERT INTO #tmpKeys(eor_id,
    Invoice_group_id,
    Pay_sheet_id,
	check_number,
	Pay_sheet_reprint_id,
	pay_year_month,
    employee_type,
    total_gross,
    is_negative,
	Timecard_Header_Id)
   SELECT inv_grp.eor_id,
	inv.Invoice_group_id,
    sheet.pay_sheet_id,
	sheet.check_number,
    sheet.Pay_Sheet_Reprint_Id,
    eor_tax.pay_year_month,
	CASE WHEN MAX(emp_type.employee_type) = 'CORP'
   THEN 'CORP'
   ELSE 'W2'  END AS employee_type,
    0 AS total_gross,
   CASE WHEN ISNULL(payCard.is_void_check, 0) > 0 OR ISNULL(payCard.is_negative_adjustment, 0) > 0 THEN 1 ELSE 0 END AS is_negative,
   tcHeader.Timecard_Header_Id
   FROM CapsPay.pr_invoice_group inv_grp
   INNER JOIN CapsPay.pr_invoice inv
   ON inv_grp.Invoice_group_id = inv.Invoice_group_id
   AND inv.is_deleted = 0
   INNER JOIN CapsPay.ps_pay_sheet sheet
   ON inv_grp.Invoice_group_id = sheet.Invoice_group_id
   AND sheet.Is_Deleted = 0
   INNER JOIN CapsPay.tc_timecard_header tcHeader
   ON sheet.pay_sheet_id = tcHeader.pay_sheet_id
   AND tcHeader.Is_Deleted = 0
   INNER JOIN CapsPay.Tc_Timecard_Header_Adjustment payCard
   ON tcHeader.Timecard_header_id = payCard.Timecard_header_id
   AND payCard.Is_Deleted = 0
   INNER JOIN CapsPay.ps_eor_tax eor_tax
   ON tcHeader.Timecard_Header_Id = eor_tax.Timecard_Header_Id
   AND eor_tax.Is_Deleted = 0
   INNER JOIN CapsPay.pa_batch batch
   ON tcHeader.Batch_id = batch.Batch_Id
   AND batch.Is_Deleted = 0
   INNER JOIN CapsPay.eo_eor_employee eor_emp
   ON tcHeader.eor_employee_id = eor_emp.eor_employee_id
   INNER JOIN CapsPay.eo_eor_employee_master eem
   ON eem.Eor_Employee_Master_Id = eor_emp.eor_employee_master_id
   INNER JOIN CapsPay.aa_employee_type emp_type
   ON sheet.employee_type_id = emp_type.Employee_type_id
   AND emp_type.Is_Deleted = 0
   INNER JOIN CapsPay.cl_client cli
   ON inv_grp.Client_id = cli.Client_id
   AND cli.Is_Deleted = 0
   INNER JOIN CapsPay.cl_project proj
   ON batch.Project_id = proj.Project_id
   AND proj.Is_Deleted = 0
   WHERE inv_grp.eor_id = ISNULL(@pCorp,inv_grp.eor_id)
   AND (@pClient_from IS NULL OR (cli.client_name >= @pClient_from AND cli.client_name <= @pClient_to))
   AND (@pProject_from IS NULL OR (proj.proj_name >= @pProject_from AND proj.proj_name <= @pProject_to))
   AND (@pSSN_from IS NULL OR (eem.SSN >= @pSSN_from AND eem.SSN <= @pSSN_to))
   AND (@pCheckDate_from IS NULL OR (sheet.pay_date >= @pCheckDate_from AND sheet.pay_date <= @pCheckDate_to))
   AND (@SWGV_pay_period_q IS NULL OR (
            (CAST(LEFT(eor_tax.pay_year_month,4)  AS  CHAR(4))+RIGHT(REPLICATE('0', 2) + LEFT(CAST(FLOOR((CONVERT(DECIMAL, (RIGHT(eor_tax.pay_year_month,2) -1))/3)+1)  AS  CHAR(2)), 2), 2) = @SWGV_pay_period_q)))
   AND LEFT(eor_tax.pay_year_month,4) = @pYear
   AND eor_tax.country = @pCountry 
--    AND (
		-- (@is_1042 = 0 AND NOT(eor_tax.tax_type LIKE '--FIT-CORP--'))
		-- OR
		-- (@is_1042 = 1 AND (eor_tax.tax_type LIKE '--FIT-CORP--'))
		-- )
   AND eor_tax.tax_type LIKE '%ER_FUTA-SUP%'
   AND (ISNULL(@pEmployeeTypeRB,'All') = 'All'
   OR (
			(@pEmployeeTypeRB = 'Corp' AND emp_type.employee_type = 'CORP')
   OR
			(@pEmployeeTypeRB = 'W2' AND emp_type.employee_type != 'CORP')))
   AND inv_grp.is_sent_to_accounting = 1
   AND (
        (@pShowAdjustment = 0 AND batch.Batch_Type != 'Adjustment')  -- exclude adjustments 
   OR
        (@pShowAdjustment = 2 AND batch.Batch_Type = 'Adjustment')   -- adjustments only
   OR
        (@pShowAdjustment IN(1,3)) -- include (default)
        )
   AND inv_grp.Is_Deleted = 0
   GROUP BY inv_grp.Invoice_group_id,sheet.pay_sheet_id,
   CASE WHEN ISNULL(payCard.is_void_check, 0) > 0 OR ISNULL(payCard.is_negative_adjustment, 0) > 0 THEN 1 ELSE 0 END,
   inv_grp.eor_id,inv.Invoice_group_id,
   sheet.check_number,sheet.Pay_sheet_reprint_id,eor_tax.pay_year_month, tcHeader.Timecard_Header_Id
   
 -- ORDER BY NULL
 -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.

--
--	pay sheet keys table
--
INSERT #tmpKeysPS(Pay_sheet_id, check_number, employee_type, is_adjustment)
   SELECT Pay_sheet_id,
	check_number,
	employee_type,
	MAX(is_negative) AS is_adjustment
   FROM #tmpKeys
   GROUP BY Pay_sheet_id,check_number,employee_type
   -- select * from #tmpKeysPS
 -- ORDER BY NULL
 -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.

--
--	checks
--
INSERT #tmpChk
   SELECT #tmpKeysPS.Pay_sheet_id,
	payment_status,
	CASE WHEN ISNULL(payCard.is_void_check, 0) > 0 OR ISNULL(payCard.is_negative_adjustment, 0) > 0 THEN 1 ELSE 0 END AS is_negative,
	ISNULL(MAX(CAST(payment.check_number AS VARCHAR(30))),'N/A')/* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT ISNULL(payment.check_number,'N/A') ORDER BY ISNULL(payment.check_number,'N/A'))*/ AS check_number
   FROM #tmpKeysPS
   LEFT JOIN CapsPay.ps_pay_sheet sheetReissue
   ON #tmpKeysPS.Pay_sheet_Id = sheetReissue.Pay_sheet_reprint_id
   AND sheetReissue.Is_Deleted = 0
   INNER JOIN CapsPay.ps_payment payment
   ON COALESCE(sheetReissue.pay_sheet_id,#tmpKeysPS.Pay_sheet_id) = payment.Pay_sheet_id
   AND payment.Is_Deleted = 0
   LEFT JOIN Capspay.Tc_Timecard_Header_Adjustment payCard
   ON payment.Timecard_Header_Void_Id = payCard.Timecard_Header_Id
   AND payCard.Is_Deleted = 0
   GROUP BY #tmpKeysPS.Pay_sheet_id,
   CASE WHEN ISNULL(payCard.is_void_check, 0) > 0 OR ISNULL(payCard.is_negative_adjustment, 0) > 0 THEN 1 ELSE 0 END,
   payment_status
   
 -- ORDER BY NULL
 -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.

--  -----------------------------------
--  Gross wages
--  -----------------------------------
UPDATE #tmpKeys SET total_gross = tg.total_gross,is_adjustment = tg.is_adjustment FROM #tmpKeys
   INNER JOIN(SELECT #tmpKeysPS.Pay_sheet_id,
			is_adjustment,
			CASE WHEN ISNULL(payCard.is_void_check, 0) > 0 OR ISNULL(payCard.is_negative_adjustment, 0) > 0 THEN 1 ELSE 0 END AS is_negative,
			SUM(ISNULL(pcGross.Total_Gross,0)) AS total_gross
   FROM #tmpKeysPS
   INNER JOIN CapsPay.tc_timecard_header pcGross
   ON #tmpKeysPS.Pay_sheet_id = pcGross.Pay_sheet_id
   AND pcGross.Is_Deleted = 0
   INNER JOIN Capspay.Tc_Timecard_Header_Adjustment payCard
   ON pcGross.Timecard_Header_Id = payCard.timecard_header_id
   AND payCard.Is_Deleted = 0
   GROUP BY #tmpKeysPS.Pay_sheet_id,
   CASE WHEN ISNULL(payCard.is_void_check, 0) > 0 OR ISNULL(payCard.is_negative_adjustment, 0) > 0 THEN 1 ELSE 0 END,
   is_adjustment
		
-- ORDER BY NULL
-- You may not use ORDER BY clause in subqueries in MSSQL.
) tg
   ON #tmpKeys.pay_sheet_id = tg.Pay_sheet_id
   AND #tmpKeys.is_negative = tg.is_negative
--
--	duplicate keys table
--

   SELECT TOP 0 * INTO #tmpKeys2 FROM #tmpKeys
   INSERT #tmpKeys2 SELECT * FROM #tmpKeys
--  -----------------------------------
--  EOR tax (EE and ER)
--  -----------------------------------

   SELECT eor_tax.Timecard_Header_Id,
   #tmpkeysps.Pay_sheet_id,
	eor_tax.country,
	eor_tax.pay_year_month,
	CASE WHEN ISNULL(payCard.is_void_check, 0) > 0 OR ISNULL(payCard.is_negative_adjustment, 0) > 0 THEN 1 ELSE 0 END AS is_negative,	
	eor_tax.tax_type_id,
	ISNULL(CONVERT(VARCHAR,taxType.tax_type),'') AS tax_type,
	CASE WHEN ISNULL(CONVERT(VARCHAR,taxType.tax_type),'') LIKE '%ER_FUTA-SUP%' THEN 'ER_FUTA-SUP'
		-- WHEN IFNULL(taxType.tax_type,'') LIKE '---FICA--' THEN 'EE_FICA'
		-- WHEN IFNULL(taxType.tax_type,'') LIKE '---MEDI---' THEN 'EE_MEDI'
		-- WHEN IFNULL(taxType.tax_type,'') LIKE '---MEDI2--' THEN 'EE_MEDI2'
		-- WHEN IFNULL(taxType.tax_type,'') LIKE '---ER_FICA--' THEN 'ER_FICA'
		-- WHEN IFNULL(taxType.tax_type,'') LIKE '---ER_MEDI--' THEN 'ER_MEDI'
		-- WHEN IFNULL(taxType.tax_type,'') LIKE '---ER_FUTA--' THEN 'ER_FUTA'
   ELSE 'OTHER'
   END AS tax_code,
	CASE WHEN MAX(#tmpKeysPS.employee_type) != 'W2' THEN
      CASE  WHEN  ISNULL(CONVERT(VARCHAR,taxType.tax_type),'')  LIKE  '%ER_FUTA-SUP%'  THEN  'ER_FUTA-SUP'
				-- WHEN IFNULL(taxType.tax_type,'') LIKE '---FICA--' THEN 'EE_FICA'
				-- WHEN IFNULL(taxType.tax_type,'') LIKE '---MEDI---' THEN 'EE_MEDI'
				-- WHEN IFNULL(taxType.tax_type,'') LIKE '---MEDI2--' THEN 'EE_MEDI2'
				-- WHEN IFNULL(taxType.tax_type,'') LIKE '---ER_FICA--' THEN 'ER_FICA'
				-- WHEN IFNULL(taxType.tax_type,'') LIKE '---ER_MEDI--' THEN 'ER_MEDI'
				-- WHEN IFNULL(taxType.tax_type,'') LIKE '---ER_FUTA--' THEN 'ER_FUTA'
				 ELSE  'OTHER'
			 END+
			'('+MAX(#tmpKeysPS.employee_type)+')'
   ELSE 'OTHER'
   END AS tax_code_heading,
	SUM(CONVERT(INT,CASE WHEN ISNULL(CONVERT(VARCHAR,taxType.tax_type),'') LIKE '%-ER_FUTA-SUP%'
   THEN 0
   ELSE ISNULL(eor_tax.amount_calculated_on,0)  END)) AS tax_taxable,
	0 AS tax_gross,
	SUM(ISNULL(eor_tax.amount,0)) AS tax_amount
   INTO #tmpPSTax 
   FROM #tmpKeysPS
   INNER JOIN Capspay.ps_eor_tax eor_tax
   ON #tmpKeysPS.Pay_sheet_id = eor_tax.Timecard_Header_Id
   AND eor_tax.Is_Deleted = 0
   INNER JOIN Capspay.pr_tax_type taxType
   ON eor_tax.tax_type_id = taxType.tax_type_id
   AND taxType.is_fed = 1
   AND taxType.Is_Deleted = 0
   LEFT JOIN capspay.Tc_Timecard_Header_Adjustment payCard
   ON eor_tax.Timecard_Header_Void_Id = payCard.Timecard_Header_Id
   AND payCard.Is_Deleted = 0
   WHERE eor_tax.country = @pCountry
   AND (@SWGV_is_1042 = 1 AND (eor_tax.tax_type LIKE '%-ER_FUTA-SUP%'))
   AND (@SWGV_is_includeSUPFUTA = 1 OR (ISNULL(CONVERT(VARCHAR,taxType.tax_type),'') LIKE '%-ER_FUTA-SUP%'))
   GROUP BY #tmpKeysPS.Pay_sheet_id,
   CASE WHEN ISNULL(payCard.is_void_check, 0) > 0 OR ISNULL(payCard.is_negative_adjustment, 0) > 0 THEN 1 ELSE 0 END,
   taxType.tax_type,eor_tax.timecard_header_id,eor_tax.country,
   eor_tax.pay_year_month,eor_tax.tax_type_id
   
 -- ORDER BY NULL
 -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.

--
--	aggregate			
--
INSERT INTO #tmpTax(eor_id,
    Invoice_group_id,
	country,
    pay_year_month,
    Pay_sheet_id,
    total_gross,
    is_negative,
    Tax_type_id,
    tax_code,
	tax_code_heading,
    tax_taxable,
    tax_gross,
    tax_amount)
   SELECT #tmpKeys.eor_id,
	#tmpKeys.Invoice_group_id,
	taxes.country,
	taxes.pay_year_month,
    #tmpKeys.pay_sheet_id,
    #tmpKeys.total_gross,
	taxes.is_negative,
    taxes.Tax_type_id,
	taxes.tax_code,
	taxes.tax_code_heading,
    taxes.tax_taxable,
    (CASE WHEN taxes.tax_type LIKE '%-ER_FUTA-SUP%'
   THEN 0
   ELSE ISNULL(#tmpKeys.total_gross,0)  END) AS tax_gross,     
--    sum(IF(IFNULL(taxType.tax_type,'') LIKE '---ER_FUTA-SUP--',0,IFNULL(tmpKeys.total_gross,0))) AS tax_gross,     
--    SUM(IF(IFNULL(taxType.tax_type,'') LIKE '---ER_FUTA-SUP--',0,IFNULL(eor_tax.taxable,0))) AS tax_gross,     
    taxes.tax_amount
   FROM #tmpKeys
   INNER JOIN #tmpPSTax taxes
   ON #tmpKeys.Pay_sheet_id = taxes.Pay_sheet_id
   AND #tmpKeys.is_negative = taxes.is_negative
  -- select * from #tmpkeys 
 -- ORDER BY NULL
 -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.

--
--	aggregate taxes
--

   SELECT #tmpTax.Pay_sheet_id,
	is_negative,
	country,
	pay_year_month,
-- 	SUM(CASE WHEN tax_code = 'FWT' THEN IFNULL(tax_gross,0) ELSE 0 END) AS FWT_gross,
-- 	SUM(CASE WHEN tax_code = 'EE_FICA' THEN IFNULL(tax_gross,0) ELSE 0 END) AS FICA_gross,
-- 	SUM(CASE WHEN tax_code = 'EE_MEDI' THEN IFNULL(tax_gross,0) ELSE 0 END) AS MEDI_gross,
-- 	SUM(CASE WHEN tax_code = 'EE_MEDI' THEN IFNULL(tax_gross,0) ELSE 0 END) AS MEDI2_gross,
 	SUM(CASE WHEN tax_code = 'ER_FUTA' THEN ISNULL(tax_gross,0) ELSE 0 END) AS FUTA_gross,
 	SUM(CASE WHEN tax_code = 'OTHER' THEN ISNULL(tax_gross,0) ELSE 0 END) AS OTHER_gross,
-- 	
-- 	SUM(CASE WHEN tax_code = 'FWT' THEN IFNULL(tax_taxable,0) ELSE 0 END) AS FWT_taxable,
-- 	SUM(CASE WHEN tax_code = 'EE_FICA' THEN IFNULL(tax_taxable,0) ELSE 0 END) AS FICA_EE_taxable,
-- 	SUM(CASE WHEN tax_code = 'EE_MEDI' THEN IFNULL(tax_taxable,0) ELSE 0 END) AS MEDI_EE_taxable,
-- 	SUM(CASE WHEN tax_code = 'EE_MEDI2' THEN IFNULL(tax_taxable,0) ELSE 0 END) AS MEDI2_EE_taxable,
-- 	SUM(CASE WHEN tax_code = 'ER_FICA' THEN IFNULL(tax_taxable,0) ELSE 0 END) AS FICA_ER_taxable,
-- 	SUM(CASE WHEN tax_code = 'ER_MEDI' THEN IFNULL(tax_taxable,0) ELSE 0 END) AS MEDI_ER_taxable,
 	SUM(CASE WHEN tax_code = 'ER_FUTA' THEN ISNULL(tax_taxable,0) ELSE 0 END) AS FUTA_taxable,
 	SUM(CASE WHEN tax_code = 'OTHER' THEN ISNULL(tax_taxable,0) ELSE 0 END) AS OTHER_taxable,
-- 	
-- 	SUM(CASE WHEN tax_code = 'FWT' THEN IFNULL(tax_amount,0) ELSE 0 END) AS FWT,
-- 	SUM(CASE WHEN tax_code = 'ER_MEDI' THEN IFNULL(tax_amount,0) ELSE 0 END) AS ER_MEDI,
-- 	SUM(CASE WHEN tax_code = 'ER_FICA' THEN IFNULL(tax_amount,0) ELSE 0 END) AS ER_FICA,
-- 	SUM(CASE WHEN tax_code = 'EE_MEDI' THEN IFNULL(tax_amount,0) ELSE 0 END) AS EE_MEDI,
-- 	SUM(CASE WHEN tax_code = 'EE_MEDI2' THEN IFNULL(tax_amount,0) ELSE 0 END) AS EE_MEDI2,
-- 	SUM(CASE WHEN tax_code = 'EE_FICA' THEN IFNULL(tax_amount,0) ELSE 0 END) AS EE_FICA,
 	SUM(CASE WHEN tax_code = 'ER_FUTA' THEN ISNULL(tax_amount,0) ELSE 0 END) AS FUTA,
 	SUM(CASE WHEN tax_code = 'OTHER' THEN ISNULL(tax_amount,0) ELSE 0 END) AS OTHER,
	tax_code_heading
   INTO #tmpTaxAgg FROM #tmpTax
   GROUP BY #tmpTax.Pay_sheet_id,is_negative,country,pay_year_month,tax_code_heading
   -- select * from #tmptax
 -- ORDER BY NULL
 -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.

-- ALTER TABLE tmpTaxAgg
-- ADD INDEX ix_idPay_sheet(idPay_sheet);
--  -----------------------------------
--  Aggregated results ('01-chkdtl', '04-adjdtl')
--  -----------------------------------

INSERT #treport(
    eor_id,
	eor_employee_id,
    crectype,
    employee_type,
    Pay_sheet_id,
	country,
    pay_year_month,
    client_name,
    project_name,
    SSN,
    SSN_masked,
    payee,
	birth_date,
	phone1,
    --fed_id,
    --corp_name,
    cchkno,
    is_void,
    is_negative,
	is_adjustment,
    --nfwtgross,
    --nfwttaxable,
    --nfwt,
    --nficagross,
    --nficaERtaxable,
    --nficaER,
    --nficaEEtaxable,
    --nficaEE,
    --nmedigross,
    --nmediEEtaxable,
    --nmediEE,
    --nmedi2gross,
    --nmedi2EEtaxable,
    --nmedi2EE,
    --nmediERtaxable,
    --nmediER,
    nfutagross,
    nfutataxable,
    nfuta,
    other_heading,
    nothergross,
    nothertaxable,
    nother,
    dcheck,
    check_status,
    AM_cReportUser,
    AM_cCompany,
    AM_cTitle,
    paramStr)
   SELECT eor.eor_id,
	eor_emp.eor_employee_id,
    CASE WHEN @pShowAdjustment = 2
   THEN '04-adjdtl'
   ELSE '01-chkdtl'  END AS crectype,
    MAX(#tmpKeys.employee_type),
    #tmpKeys.pay_sheet_id,
	ISNULL(taxes.country,'US') AS country,
	taxes.pay_year_month,
    cli.client_name AS client_name,
    proj.proj_name AS project_name,
    CASE WHEN LEN(ISNULL((MAX(eem.SSN)),'')) > 8
   THEN STUFF((STUFF(MAX(eem.SSN),4,0,'-')),7,0,'-')
   ELSE MAX(eem.SSN)
   END AS SSN,
    'xxx-xx-'+ SUBSTRING(MAX(eem.SSN), 6, 4) AS SSN_masked,
    (
        ISNULL((MAX(eem.last_name)+ ', '), '')
        )+
        ISNULL((MAX(eem.first_name)), '')+(
        ISNULL((' '+ MAX(eem.middle_initial)), '')
        ) AS payee,
	eem.birth_date AS birth_date,
	eem.phone1 AS phone1,
	
    -- loan_out.fed_id,
    -- loan_out.corp_name,
    COALESCE(CASE WHEN @pShowAdjustment = 3
   THEN MAX(payment.check_number)
   ELSE MAX(#tmpKeys.check_number)  END,MAX(#tmpKeys.check_number)) AS cchkno,
    #tmpKeys.is_void,
    MAX(#tmpKeys.is_negative),
	#tmpKeys.is_adjustment,    
    
-- 	   SUM(IFNULL(FWT_gross,0)) AS nfwtgross,
--     SUM(IFNULL(FWT_taxable,0)) AS nfwttaxable,
--     SUM(IFNULL(FWT,0)) AS nfwt,
--     
--     SUM(IFNULL(FICA_gross,0)) AS nficagross,
--     SUM(IFNULL(FICA_ER_taxable,0)) AS nficaERtaxable,
--     SUM(IFNULL(ER_FICA,0)) AS nficaER,  
--     SUM(IFNULL(FICA_EE_taxable,0)) AS nficaEEtaxable,
--     SUM(IFNULL(EE_FICA,0)) AS nficaEE,  
--     
--     SUM(IFNULL(MEDI_gross,0)) AS nmedigross,
--     SUM(IFNULL(MEDI_EE_taxable,0)) AS nmediEEtaxable,
--     SUM(IFNULL(EE_MEDI,0)) AS nmediEE,  
--     SUM(IFNULL(MEDI2_gross,0)) AS nmedi2gross,
--     SUM(IFNULL(MEDI2_EE_taxable,0)) AS nmedi2EEtaxable,
--     SUM(IFNULL(EE_MEDI2,0)) AS nmedi2EE,  
--     SUM(IFNULL(MEDI_ER_taxable,0)) AS nmediERtaxable,
--     SUM(IFNULL(ER_MEDI,0)) AS nmediER,
    
    SUM(CONVERT(INT,ISNULL(FUTA_gross,0))) AS nfutagross,
    SUM(CONVERT(INT,ISNULL(FUTA_taxable,0))) AS nfutataxable,
    SUM(CONVERT(INT,ISNULL(FUTA,0))) AS nfuta,
	tax_code_heading,
    SUM(CONVERT(INT,ISNULL(OTHER_gross,0))) AS nothergross,
    SUM(CONVERT(INT,ISNULL(OTHER_taxable,0))) AS nothertaxable,
    SUM(CONVERT(INT,ISNULL(OTHER,0))) AS nother,
    sheet.pay_date AS dcheck,
    payment.payment_status AS check_status,
    @SWGV_username AS AM_cReportUser,
	eor.corp_name AS AM_cCompany,
    @SWGV_reportTitle AS AM_cTitle,
    CASE WHEN @pPrintParams = 1 THEN @SWGV_paramStr ELSE '' END
   FROM #tmpKeys
   INNER JOIN Capspay.ps_pay_sheet sheet
   ON #tmpKeys.pay_sheet_id = sheet.pay_sheet_id
   AND sheet.Is_Deleted = 0
   INNER JOIN Capspay.pr_invoice_group inv_grp
   ON sheet.Invoice_group_id = inv_grp.Invoice_group_id
   AND 0 = inv_grp.Is_Deleted
   INNER JOIN Capspay.aa_eor eor
   ON inv_grp.eor_id = eor.eor_id
   AND eor.Is_Deleted = 0
   INNER JOIN capspay.pr_invoice inv
   on inv_grp.Invoice_Group_Id = inv.Invoice_Group_Id
   and inv.is_deleted = 0
   join capspay.pa_batch ba 
   on inv.invoice_id = ba.invoice_id
   and ba.is_deleted = 0
   INNER JOIN Capspay.cl_client cli
   ON inv_grp.Client_id = cli.Client_id
   AND cli.Is_Deleted = 0
   INNER JOIN Capspay.cl_project proj
   ON ba.Project_id = proj.Project_id
   AND proj.Is_Deleted = 0
   INNER JOIN Capspay.eo_eor_employee eor_emp
   ON sheet.eor_employee_id = eor_emp.eor_employee_id
   INNER JOIN Capspay.eo_eor_employee_master eem
   ON eor_emp.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id
   LEFT JOIN #tmpTaxAgg taxes
   ON #tmpKeys.pay_sheet_id = taxes.Pay_sheet_id
   AND #tmpKeys.is_negative = taxes.is_negative
    -- LEFT JOIN eo_eor_loan_out_corp loan_out
       --  ON sheet.ideor_loan_out_corp = loan_out.ideor_loan_out_corp
          --  AND loan_out.Is_Deleted = 0
   LEFT JOIN #tmpChk payment
   ON #tmpKeys.pay_sheet_id = payment.Pay_sheet_id
   AND #tmpKeys.is_negative = payment.is_negative
   GROUP BY eor.eor_id,taxes.country,
   --CASE WHEN @pAggregateBy = 'Corp'
   --THEN ''
   --ELSE #tmpKeys.employee_type  END,CASE WHEN @pShowAdjustment = 2
   --THEN '04-adjdtl'
   --ELSE '01-chkdtl'  END,CASE WHEN @pAggregateBy = 'Check' THEN cchkno
   --WHEN @pAggregateBy = 'Employee' THEN eor_emp.SSN
   --WHEN @pAggregateBy = 'Employee with Check' THEN eor_emp.SSN
   --WHEN @pAggregateBy = 'Corp' THEN AM_cCompany
   --WHEN @pAggregateBy = 'Employee Type' THEN #tmpKeys.employee_type
   --ELSE cchkno
   --END,
   --CASE WHEN @pAggregateBy = 'Check' OR @pAggregateBy = 'Employee with Check' THEN cchkno ELSE '' END,CASE WHEN @pAggregateBy = 'Check' OR @pAggregateBy = 'Employee with Check' AND @pShowAdjustment = 3 THEN #tmpKeys.is_negative ELSE 0 END,
   eor_emp.eor_employee_id,#tmpKeys.Pay_sheet_id,
   taxes.pay_year_month,cli.client_name,proj.proj_name, eem.Birth_Date,
   eem.phone1,#tmpKeys.is_void,#tmpKeys.is_adjustment,tax_code_heading,
   sheet.pay_date,payment.payment_status,eor.corp_name
   --@SWGV_username,
   --@SWGV_reportTitle
   
 -- ORDER BY NULL
 -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
UPDATE #treport SET address1 = taddr.Addr_Line_1, 
	address2 = taddr.Addr_Line_2,
	city = taddr.city,
   state = taddr.state,zip = taddr.zip FROM #treport
   LEFT JOIN Capspay.eo_eor_employee_address taddr
   ON #treport.eor_employee_id = taddr.eor_employee_id
   and taddr.is_latest = 1
   and taddr.addr_type = 'P'
   WHERE taddr.effective_date =(SELECT MAX(effective_date) FROM Capspay.eo_eor_employee_address WHERE eor_employee_id = #treport.eor_employee_id AND effective_date <= GETDATE() AND is_deleted = 0 AND addr_type = 'P') 
--  -----------------------------------
--  add in payments	(02-941dtl and 03-940dtl)
--  -----------------------------------
--	map pay Y/M to pmt Y/M
   IF object_id('tempdb..#tmpQtr') IS NOT NULL
      DROP TABLE   #tmpQtr
   
      SELECT pay_year_month,
	--CAST(@pYear  AS  CHAR(4))+RIGHT(REPLICATE('0', 2) + LEFT(((QUARTER(LEFT(CAST(pay_year_month  AS  CHAR(6)),4)+'-'+RIGHT(CAST(pay_year_month  AS  CHAR(6)),2)+'-'+'01'))*3), 2), 2)
	  NULL AS pmt_year_month
      INTO #tmpQtr FROM(SELECT DISTINCT pay_year_month FROM #tmpTax) t1
   
   IF object_id('tempdb..#tmpSum') IS NOT NULL
      DROP TABLE   #tmpSum
   
   SELECT #tmpKeys.eor_id,
	#tmpTax.country,
	#tmpQtr.pmt_year_month,
	#tmpTax.Tax_type_id
   INTO #tmpSum FROM #tmpKeys
   INNER JOIN #tmpTax
   ON #tmpKeys.pay_sheet_id = #tmpTax.Pay_sheet_id
   INNER JOIN #tmpQtr
   ON #tmpTax.pay_year_month = #tmpQtr.pay_year_month
   GROUP BY #tmpKeys.eor_id,#tmpTax.country,#tmpQtr.pmt_year_month,#tmpTax.Tax_type_id
		
   INSERT #treport(eor_id,
    country,
    employee_type,
     crectype,
	tax_year_month,
	pmt_year_month,
	liability_date,
	payment_comment,
    cchkno,
    --nfwt,
    --nficaER,
    --nficaEE,
    --nmediEE,
    --nmedi2EE,
    --nmediER,
    nfuta,
    nother,
    dcheck,
    AM_cReportUser,
    AM_cCompany,
    AM_cTitle,
    paramStr)
   SELECT
   #tmpSum.eor_id,
    #tmpSum.country,
    'ZZ' AS employee_type,
    '02-paydtl' AS crectype,
    -- CASE WHEN IFNULL(taxType.tax_type,'') LIKE '---ER_FUTA--' then '03-940dtl' else '02-941dtl' end AS crectype,
	taxPaid.tax_year_month,
	taxPaid.pmt_year_month,
	taxPaid.liability_date,
	CASE WHEN @SWGV_includeComments = 1
   THEN ISNULL(CONVERT(VARCHAR,MAX(taxPaid.payment_comment)),'')
   ELSE ''  END AS payment_comment,
    taxPaid.check_number AS cchkno,
	-- SUM(CASE WHEN IFNULL(taxType.tax_type,'') LIKE '--FIT--' THEN IFNULL(taxPaid.amount,0) ELSE 0 END) AS FWT,
-- SUM(CASE WHEN IFNULL(taxType.tax_type,'') LIKE '---ER_FICA--' THEN IFNULL(taxPaid.amount,0) ELSE 0 END) AS ER_FICA,
-- SUM(CASE WHEN IFNULL(taxType.tax_type,'') LIKE '---FICA--' THEN IFNULL(taxPaid.amount,0) ELSE 0 END) AS EE_FICA,
-- SUM(CASE WHEN IFNULL(taxType.tax_type,'') LIKE '---MEDI---' THEN IFNULL(taxPaid.amount,0) ELSE 0 END) AS EE_MEDI,
-- SUM(CASE WHEN IFNULL(taxType.tax_type,'') LIKE '---MEDI2--' THEN IFNULL(taxPaid.amount,0) ELSE 0 END) AS EE_MEDI2,
-- SUM(CASE WHEN IFNULL(taxType.tax_type,'') LIKE '---ER_MEDI--' THEN IFNULL(taxPaid.amount,0) ELSE 0 END) AS ER_MEDI,
   SUM(CASE WHEN ISNULL(CONVERT(VARCHAR,taxType.tax_type),'') LIKE '%-ER_FUTA%' THEN ISNULL(taxPaid.amount,0) ELSE 0 END) AS FUTA,
   SUM(CASE WHEN
		(
	-- 		IFNULL(taxType.tax_type,'') NOT LIKE '--FIT--' AND 
	-- 		IFNULL(taxType.tax_type,'') NOT LIKE '---ER_FICA--' AND
	-- 		IFNULL(taxType.tax_type,'') NOT LIKE '---FICA--' AND
	-- 		IFNULL(taxType.tax_type,'') NOT LIKE '---MEDI---' AND
	-- 		IFNULL(taxType.tax_type,'') NOT LIKE '---MEDI2--' AND
	-- 		IFNULL(taxType.tax_type,'') NOT LIKE '---ER_MEDI--' AND
			ISNULL(CONVERT(VARCHAR,taxType.tax_type),'') NOT LIKE '%-ER_FUTA%') THEN ISNULL(taxPaid.amount,0) ELSE 0 END) AS OTHER,
    taxPaid.check_date AS dcheck,
    @SWGV_username AS AM_cReportUser,
	eor.corp_name AS AM_cCompany,
    @SWGV_reportTitle AS AM_cTitle,
    CASE WHEN @pPrintParams = 1 THEN @SWGV_paramStr ELSE '' END
   FROM #tmpSum
   INNER JOIN Capspay.aa_eor eor
   ON #tmpSum.eor_id = eor.eor_id
   AND eor.Is_Deleted = 0
   INNER JOIN Capspay.Pr_Tax_Payment taxPaid
   ON #tmpSum.eor_id = taxPaid.eor_id
   AND #tmpSum.Tax_type_id = taxPaid.Tax_type_id
   AND #tmpSum.pmt_year_month = taxPaid.pmt_year_month
   AND taxPaid.Is_Deleted = 0
   INNER JOIN Capspay.pr_tax_type taxType
   ON taxPaid.Tax_type_id = taxType.tax_type_id
   AND taxType.is_fed = 1
   GROUP BY #tmpSum.eor_id,#tmpSum.country,taxPaid.check_number,taxPaid.tax_year_month,
   taxPaid.pmt_year_month,taxPaid.liability_date,taxPaid.check_number,
   taxPaid.check_date,eor.corp_name
   --,@SWGV_username,@SWGV_reportTitle
   
 -- ORDER BY NULL
 -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.

--	
--	payment totals ("02-paytot")
--	
IF object_id('tempdb..#tmpDtl') IS NOT NULL
      DROP TABLE   #tmpDtl

   SELECT * INTO #tmpDtl FROM #treport
   INSERT #treport(eor_id,
    country,
    employee_type,
    crectype,
    --nfwtgross,
    --nfwttaxable,
    --nfwt,
    --nficagross,
    --nficaERtaxable,
    --nficaER,
    --nficaEEtaxable,
    --nficaEE,
    --nmedigross,
    --nmediEEtaxable,
    --nmediEE,
    --nmedi2gross,
    --nmedi2EEtaxable,
    --nmedi2EE,
    --nmediERtaxable,
    --nmediER,
    nfutagross,
    nfutataxable,
    nfuta,
    other_heading,
    nothergross,
    nothertaxable,
    nother,
    AM_cReportUser,
    AM_cCompany,
    AM_cTitle,
    paramStr)
   SELECT #tmpDtl.eor_id,
    #tmpDtl.country,
    CASE WHEN #tmpDtl.crectype = '01-chkdtl'
   THEN #tmpDtl.employee_type
   ELSE 'ZZ'  END,
    '02-paytot' AS crectype,
--     SUM(IFNULL(nficaER,0)) AS nficaER,  
--     SUM(IFNULL(nficaEEtaxable,0)) AS nficaEEtaxable,
--     SUM(IFNULL(nficaEE,0)) AS nficaEE,  
--     
--     SUM(IFNULL(nmedigross,0)) AS nmedigross,
--     SUM(IFNULL(nmediEEtaxable,0)) AS nmediEEtaxable,
--     SUM(IFNULL(nmediEE,0)) AS nmediEE,  
--     SUM(IFNULL(nmedi2gross,0)) AS nmedi2gross,
--     SUM(IFNULL(nmedi2EEtaxable,0)) AS nmedi2EEtaxable,
--     SUM(IFNULL(nmedi2EE,0)) AS nmedi2EE,  
--     SUM(IFNULL(nmediERtaxable,0)) AS nmediERtaxable,
--     SUM(IFNULL(nmediER,0)) AS nmediER,
--     
	SUM(ISNULL(nfutagross,0)) AS nfutagross,
	SUM(ISNULL(nfutataxable,0)) AS nfutataxable,
	SUM(ISNULL(nfuta,0)) AS nfuta,
	other_heading,
	SUM(ISNULL(nothergross,0)) AS nothergross,
	SUM(ISNULL(nothertaxable,0)) AS nothertaxable,
	SUM(ISNULL(nother,0)) AS nother,
    #tmpDtl.AM_cReportUser,
	#tmpDtl.AM_cCompany,
    #tmpDtl.AM_cTitle,
    CASE WHEN @pPrintParams = 1 THEN @SWGV_paramStr ELSE '' END
   FROM #tmpDtl
   WHERE #tmpDtl.employee_type = 'ZZ'
   GROUP BY #tmpDtl.eor_id,#tmpDtl.country,CASE WHEN #tmpDtl.crectype = '01-chkdtl'
   THEN #tmpDtl.employee_type
   ELSE 'ZZ'  END,other_heading,#tmpDtl.AM_cReportUser,
   #tmpDtl.AM_cCompany,#tmpDtl.AM_cTitle
   
 -- ORDER BY NULL
 -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.

--  -----------------------------------
--  final sorted resultset
--  -----------------------------------
SELECT * FROM #treport
   ORDER BY country,AM_cCompany,CASE employee_type WHEN 'W2' THEN 1 ELSE 2 END,employee_type,
   crectype,CASE WHEN @pShowAdjustment = 2
   THEN Pay_sheet_id
   ELSE 0  END,
   CASE WHEN @pAggregateBy = 'Check' THEN cchkno
   ELSE SSN
   END,CASE WHEN @pAggregateBy = 'Employee' OR @pAggregateBy = 'Employee with Check' THEN dcheck
   ELSE cchkno
   END,cchkno,dcheck,
   is_negative DESC,nfwtgross
END
GO