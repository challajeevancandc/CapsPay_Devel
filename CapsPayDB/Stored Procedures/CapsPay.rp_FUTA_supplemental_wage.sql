SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE  PROCEDURE [dbo].[rp_FUTA_supplemental_wage] 
    @pCorp VARCHAR(50),
    @pCountry VARCHAR(50),
    @pClient_from VARCHAR(50),
    @pClient_to VARCHAR(50),
    @pProject_from VARCHAR(50),
    @pProject_to VARCHAR(50),
    @pSSN_from VARCHAR(50),
    @pSSN_to VARCHAR(50),
    @pCheckDate_from VARCHAR(50),
    @pCheckDate_to VARCHAR(50),
    @pQuarter CHAR(1),
    @pYear CHAR(4),
    @pRadioButton2 SMALLINT, -- Include Supplemental FUTA? (0 = default)
	@pEmployeeTypeRB VARCHAR(50),
	@pAggregateBy VARCHAR(50),   -- Check, Employee, Employee with Check
    @pShowAdjustment SMALLINT,    -- 0 - exclude, 1 - include (default), 2 - adjustments only, 3 - break out adjustments
    @pRadioButton SMALLINT, -- show payment comments (0 = default)
    @pPrintParams SMALLINT,
    @peor BIGINT,
    @pUserId BIGINT 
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
EXEC rp_FUTA_supplemental_wage
	1, -- @pCorp VARCHAR(50),
    NULL, -- @pCountry VARCHAR(50),
    'SMUG01', -- @pClient_from VARCHAR(50),
    'SMUG01', -- @pClient_to VARCHAR(50),
    NULL, -- @pProject_from VARCHAR(50),
    NULL, -- @pProject_to VARCHAR(50),
    NULL, -- @pSSN_from VARCHAR(50),
    NULL, -- @pSSN_to VARCHAR(50),
    '2014-01-01', -- @pCheckDate_from VARCHAR(50),
    '2014-01-10', -- @pCheckDate_to VARCHAR(50),
    NULL, -- @pQuarter CHAR(1),
    NULL, -- @pYear CHAR(4),
    NULL, -- @pRadioButton2 SMALLINT, -- Include Supplemental FUTA? (0 = default)
	NULL, -- @pEmployeeTypeRB VARCHAR(50),
	NULL, -- @pAggregateBy VARCHAR(50),   -- Check, Employee, Employee with Check
    NULL, -- @pShowAdjustment SMALLINT,    -- 0 - exclude, 1 - include (default), 2 - adjustments only, 3 - break out adjustments
    NULL, -- @pRadioButton SMALLINT, -- show payment comments (0 = default)
    1, -- @pPrintParams SMALLINT,
    1, -- @peor BIGINT,
    6737 -- @pUserId BIGINT 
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
      ideor  BIGINT,
      ideor_employee  BIGINT,
      crectype  VARCHAR(10),
      employee_type  VARCHAR(5),
      idPay_sheet  BIGINT,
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
      SET @SWGV_paramStr = CONCAT(@SWGV_paramStr,'Corp: ',(SELECT  corp_name  FROM  aa_eor  WHERE  ideor  =  @pCorp), ';    ') 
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
   SET @SWGV_username = (SELECT CONCAT(ISNULL(usr.first_Name, ''),' ',ISNULL(usr.last_name, '')) FROM sys_security_user usr WHERE usr.idSecurity_user = @pUserId) 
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
      ideor  BIGINT,
      idInvoice_group  BIGINT,
      idPay_sheet  BIGINT,
      check_number  INT,
      idPay_card  BIGINT,
      idPay_sheet_reprint  BIGINT,
      pay_year_month  INT,
      employee_type  VARCHAR(20),
      total_gross  DECIMAL(20,2),
      is_void  SMALLINT DEFAULT 0,
      is_negative  SMALLINT DEFAULT 0,
      is_adjustment  SMALLINT DEFAULT 0
   )

   CREATE TABLE #tmpKeysPS 
   (
      idPay_sheet  BIGINT,
      check_number  INT,
      employee_type  VARCHAR(20),
      is_adjustment  SMALLINT DEFAULT 0,
      PRIMARY KEY(idPay_sheet)
    
   )

   CREATE TABLE #tmpChk 
   (
      idPay_sheet  BIGINT,
      payment_status  VARCHAR(20),
      is_negative  SMALLINT DEFAULT 0,
      check_number  VARCHAR(1000)
    
   )

   CREATE TABLE #tmpTax 
   (
      idtable  BIGINT IDENTITY,
      ideor  BIGINT,
      idInvoice_group  BIGINT,
      country  VARCHAR(20),
      pay_year_month  INT,
      idPay_sheet  BIGINT,
      total_gross  DECIMAL(20,2),
      is_void  SMALLINT DEFAULT 0,
      is_negative  SMALLINT DEFAULT 0,
      idTax_type  BIGINT,
      tax_code  VARCHAR(10),
      tax_code_heading  VARCHAR(100),
      tax_taxable  DECIMAL(20,2),
      tax_gross  DECIMAL(20,2),
      tax_amount  DECIMAL(20,2),
      PRIMARY KEY(idtable)
    
    
   )
--  -----------------------------------
--  Grab all the keys
--  -----------------------------------
   INSERT INTO #tmpKeys(ideor,
    idInvoice_group,
    idPay_sheet,
	check_number,
	idPay_sheet_reprint,
	pay_year_month,
    employee_type,
    total_gross,
    is_negative)
   SELECT inv_grp.ideor,
	inv.idInvoice_group,
    sheet.idpay_sheet,
	sheet.check_number,
    sheet.idPay_sheet_reprint,
    eor_tax.pay_year_month,
	CASE WHEN MAX(emp_type.employee_type) = 'CORP'
   THEN 'CORP'
   ELSE 'W2'  END AS employee_type,
    0 AS total_gross,
	ISNULL(dbo.GREATEST(payCard.is_void_check,payCard.is_negative_adjustment),
   0) AS is_negative
   FROM pr_invoice_group inv_grp
   INNER JOIN pr_invoice inv
   ON inv_grp.idInvoice_group = inv.idInvoice_group
   AND inv.deleted = 0
   INNER JOIN ps_pay_sheet sheet
   ON inv_grp.idInvoice_group = sheet.idInvoice_group
   AND sheet.deleted = 0
   INNER JOIN ps_eor_tax eor_tax
   ON sheet.idpay_sheet = eor_tax.idPay_sheet
   AND eor_tax.Deleted = 0
   INNER JOIN tc_timecard_header tcHeader
   ON sheet.idpay_sheet = tcHeader.idpay_sheet
   AND tcHeader.deleted = 0
   INNER JOIN pc_pay_card payCard
   ON tcHeader.idTimecard_header = payCard.idTimecard_header
   AND payCard.Deleted = 0
   INNER JOIN pa_batch batch
   ON payCard.idBatch = batch.idBatch
   AND batch.Deleted = 0
   INNER JOIN eo_eor_employee eor_emp
   ON sheet.ideor_employee = eor_emp.ideor_employee
   INNER JOIN aa_employee_type emp_type
   ON sheet.idemployee_type = emp_type.idEmployee_type
   AND emp_type.Deleted = 0
   INNER JOIN cl_client cli
   ON inv_grp.idClient = cli.idClient
   AND cli.Deleted = 0
   INNER JOIN cl_project proj
   ON inv_grp.idProject = proj.idProject
   AND proj.Deleted = 0
   WHERE inv_grp.ideor = ISNULL(@pCorp,inv_grp.ideor)
   AND (@pClient_from IS NULL OR (cli.client_name >= @pClient_from AND cli.client_name <= @pClient_to))
   AND (@pProject_from IS NULL OR (proj.proj_name >= @pProject_from AND proj.proj_name <= @pProject_to))
   AND (@pSSN_from IS NULL OR (eor_emp.SSN >= @pSSN_from AND eor_emp.SSN <= @pSSN_to))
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
   AND inv_grp.deleted = 0
   GROUP BY inv_grp.idInvoice_group,sheet.idpay_sheet,ISNULL(dbo.GREATEST(payCard.is_void_check,payCard.is_negative_adjustment),
   0),inv_grp.ideor,inv.idInvoice_group,
   sheet.check_number,sheet.idPay_sheet_reprint,eor_tax.pay_year_month
   
 -- ORDER BY NULL
 -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.

--
--	pay sheet keys table
--
INSERT #tmpKeysPS(idPay_sheet, check_number, employee_type, is_adjustment)
   SELECT idPay_sheet,
	check_number,
	employee_type,
	MAX(is_negative) AS is_adjustment
   FROM #tmpKeys
   GROUP BY idPay_sheet,check_number,employee_type
   
 -- ORDER BY NULL
 -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.

--
--	checks
--
INSERT #tmpChk
   SELECT #tmpKeysPS.idPay_sheet,
	payment_status,
	ISNULL(dbo.GREATEST(payCard.is_void_check,payCard.is_negative_adjustment),
   0) AS is_negative,

	ISNULL(MAX(CAST(payment.check_number AS VARCHAR(30))),'N/A')/* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT ISNULL(payment.check_number,'N/A') ORDER BY ISNULL(payment.check_number,'N/A'))*/ AS check_number
   FROM #tmpKeysPS
   LEFT JOIN ps_pay_sheet sheetReissue
   ON #tmpKeysPS.idPay_sheet = sheetReissue.idPay_sheet_reprint
   AND sheetReissue.deleted = 0
   INNER JOIN ps_payment payment
   ON COALESCE(sheetReissue.idpay_sheet,#tmpKeysPS.idPay_sheet) = payment.idPay_sheet
   AND payment.Deleted = 0
   LEFT JOIN pc_pay_card payCard
   ON payment.idPay_card_void = payCard.idPay_card
   AND payCard.Deleted = 0
   GROUP BY #tmpKeysPS.idPay_sheet,ISNULL(dbo.GREATEST(payCard.is_void_check,payCard.is_negative_adjustment),
   0),payment_status
   
 -- ORDER BY NULL
 -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.

--  -----------------------------------
--  Gross wages
--  -----------------------------------
UPDATE #tmpKeys SET total_gross = tg.total_gross,is_adjustment = tg.is_adjustment FROM #tmpKeys
   INNER JOIN(SELECT #tmpKeysPS.idPay_sheet,
			is_adjustment,
			ISNULL(dbo.GREATEST(payCard.is_void_check,payCard.is_negative_adjustment),
   0) AS is_negative,
			SUM(ISNULL(pcGross.pay_amount,0)) AS total_gross
   FROM #tmpKeysPS
   INNER JOIN pc_pay_card_gross pcGross
   ON #tmpKeysPS.idPay_sheet = pcGross.idPay_sheet
   AND pcGross.deleted = 0
   INNER JOIN pc_pay_card payCard
   ON pcGross.idPay_card = payCard.idPay_card
   AND payCard.Deleted = 0
   GROUP BY #tmpKeysPS.idPay_sheet,ISNULL(dbo.GREATEST(payCard.is_void_check,payCard.is_negative_adjustment),
   0),is_adjustment
		
-- ORDER BY NULL
-- You may not use ORDER BY clause in subqueries in MSSQL.
) tg
   ON #tmpKeys.idpay_sheet = tg.idPay_sheet
   AND #tmpKeys.is_negative = tg.is_negative
--
--	duplicate keys table
--

   SELECT TOP 0 * INTO #tmpKeys2 FROM #tmpKeys
   INSERT #tmpKeys2 SELECT * FROM #tmpKeys
--  -----------------------------------
--  EOR tax (EE and ER)
--  -----------------------------------

   SELECT eor_tax.idPay_sheet,
	eor_tax.country,
	eor_tax.pay_year_month,
	ISNULL(dbo.GREATEST(payCard.is_void_check,payCard.is_negative_adjustment),
   0) AS is_negative,
	eor_tax.idtax_type,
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
   ELSE ISNULL(eor_tax.calculated_on,0)  END)) AS tax_taxable,
	0 AS tax_gross,
	SUM(ISNULL(eor_tax.amount,0)) AS tax_amount
   INTO #tmpPSTax FROM #tmpKeysPS
   INNER JOIN ps_eor_tax eor_tax
   ON #tmpKeysPS.idPay_sheet = eor_tax.idPay_sheet
   AND eor_tax.Deleted = 0
   INNER JOIN pr_tax_type taxType
   ON eor_tax.idtax_type = taxType.idtax_type
   AND taxType.is_fed = 1
   AND taxType.deleted = 0
   LEFT JOIN pc_pay_card payCard
   ON eor_tax.idPay_card_void = payCard.idPay_card
   AND payCard.Deleted = 0
   WHERE eor_tax.country = @pCountry
   AND (@SWGV_is_1042 = 1 AND (eor_tax.tax_type LIKE '%-ER_FUTA-SUP%'))
   AND (@SWGV_is_includeSUPFUTA = 1 OR (ISNULL(CONVERT(VARCHAR,taxType.tax_type),'') LIKE '%-ER_FUTA-SUP%'))
   GROUP BY #tmpKeysPS.idPay_sheet,ISNULL(dbo.GREATEST(payCard.is_void_check,payCard.is_negative_adjustment),
   0),taxType.tax_type,eor_tax.idPay_sheet,eor_tax.country,
   eor_tax.pay_year_month,eor_tax.idtax_type
   
 -- ORDER BY NULL
 -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.

--
--	aggregate			
--
INSERT INTO #tmpTax(ideor,
    idInvoice_group,
	country,
    pay_year_month,
    idPay_sheet,
    total_gross,
    is_negative,
    idTax_type,
    tax_code,
	tax_code_heading,
    tax_taxable,
    tax_gross,
    tax_amount)
   SELECT #tmpKeys.ideor,
	#tmpKeys.idInvoice_group,
	taxes.country,
	taxes.pay_year_month,
    #tmpKeys.idpay_sheet,
    #tmpKeys.total_gross,
	taxes.is_negative,
    taxes.idTax_type,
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
   ON #tmpKeys.idpay_sheet = taxes.idPay_sheet
   AND #tmpKeys.is_negative = taxes.is_negative
   
 -- ORDER BY NULL
 -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.

--
--	aggregate taxes
--

   SELECT #tmpTax.idPay_sheet,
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
   GROUP BY #tmpTax.idPay_sheet,is_negative,country,pay_year_month,tax_code_heading
   
 -- ORDER BY NULL
 -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.

-- ALTER TABLE tmpTaxAgg
-- ADD INDEX ix_idPay_sheet(idPay_sheet);
--  -----------------------------------
--  Aggregated results ('01-chkdtl', '04-adjdtl')
--  -----------------------------------
INSERT #treport(
    ideor,
	ideor_employee,
    crectype,
    employee_type,
    idPay_sheet,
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
   SELECT eor.ideor,
	eor_emp.ideor_employee,
    CASE WHEN @pShowAdjustment = 2
   THEN '04-adjdtl'
   ELSE '01-chkdtl'  END AS crectype,
    MAX(#tmpKeys.employee_type),
    #tmpKeys.idpay_sheet,
	ISNULL(taxes.country,'US') AS country,
	taxes.pay_year_month,
    cli.client_name AS client_name,
    proj.proj_name AS project_name,
    CASE WHEN LEN(ISNULL((MAX(eor_emp.SSN)),'')) > 8
   THEN STUFF((STUFF(MAX(eor_emp.SSN),4,0,'-')),7,0,'-')
   ELSE MAX(eor_emp.SSN)
   END AS SSN,
    'xxx-xx-'+ SUBSTRING(MAX(eor_emp.SSN), 6, 4) AS SSN_masked,
    (
        ISNULL((MAX(eor_emp.last_name)+ ', '), '')
        )+
        ISNULL((MAX(eor_emp.first_name)), '')+(
        ISNULL((' '+ MAX(eor_emp.middle_initial)), '')
        ) AS payee,
	eor_emp.birth_date AS birth_date,
	eor_emp.phone1 AS phone1,
	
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
   INNER JOIN ps_pay_sheet sheet
   ON #tmpKeys.idpay_sheet = sheet.idpay_sheet
   AND sheet.deleted = 0
   INNER JOIN pr_invoice_group inv_grp
   ON sheet.idInvoice_group = inv_grp.idInvoice_group
   AND 0 = inv_grp.deleted
   INNER JOIN aa_eor eor
   ON inv_grp.ideor = eor.ideor
   AND eor.deleted = 0
   INNER JOIN cl_client cli
   ON inv_grp.idClient = cli.idClient
   AND cli.Deleted = 0
   INNER JOIN cl_project proj
   ON inv_grp.idProject = proj.idProject
   AND proj.Deleted = 0
   INNER JOIN eo_eor_employee eor_emp
   ON sheet.ideor_employee = eor_emp.ideor_employee
   LEFT JOIN #tmpTaxAgg taxes
   ON #tmpKeys.idpay_sheet = taxes.idPay_sheet
   AND #tmpKeys.is_negative = taxes.is_negative
    -- LEFT JOIN eo_eor_loan_out_corp loan_out
       --  ON sheet.ideor_loan_out_corp = loan_out.ideor_loan_out_corp
          --  AND loan_out.Deleted = 0
   LEFT JOIN #tmpChk payment
   ON #tmpKeys.idpay_sheet = payment.idPay_sheet
   AND #tmpKeys.is_negative = payment.is_negative
   GROUP BY eor.ideor,taxes.country,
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
   eor_emp.ideor_employee,#tmpKeys.idPay_sheet,
   taxes.pay_year_month,cli.client_name,proj.proj_name,eor_emp.birth_date,
   eor_emp.phone1,#tmpKeys.is_void,#tmpKeys.is_adjustment,tax_code_heading,
   sheet.pay_date,payment.payment_status,eor.corp_name
   --@SWGV_username,
   --@SWGV_reportTitle
   
 -- ORDER BY NULL
 -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
UPDATE #treport SET address1 = taddr.address_1,address2 = taddr.address_2,city = taddr.city,
   state = taddr.state,zip = taddr.zip FROM #treport
   LEFT JOIN eo_eor_employee_address taddr
   ON #treport.ideor_employee = taddr.ideor_employee WHERE taddr.effective_date =(SELECT MAX(effective_date) FROM eo_eor_employee_address WHERE ideor_employee = #treport.ideor_employee AND effective_date <= GETDATE() AND deleted = 0 AND address_type = 'P') 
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
   
   SELECT #tmpKeys.ideor,
	#tmpTax.country,
	#tmpQtr.pmt_year_month,
	#tmpTax.idTax_type
   INTO #tmpSum FROM #tmpKeys
   INNER JOIN #tmpTax
   ON #tmpKeys.idpay_sheet = #tmpTax.idPay_sheet
   INNER JOIN #tmpQtr
   ON #tmpTax.pay_year_month = #tmpQtr.pay_year_month
   GROUP BY #tmpKeys.ideor,#tmpTax.country,#tmpQtr.pmt_year_month,#tmpTax.idTax_type
		
   INSERT #treport(ideor,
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
   #tmpSum.ideor,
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
   INNER JOIN aa_eor eor
   ON #tmpSum.ideor = eor.ideor
   AND eor.deleted = 0
   INNER JOIN pr_tax_payment taxPaid
   ON #tmpSum.ideor = taxPaid.ideor
   AND #tmpSum.idTax_type = taxPaid.idTax_type
   AND #tmpSum.pmt_year_month = taxPaid.pmt_year_month
   AND taxPaid.Deleted = 0
   INNER JOIN pr_tax_type taxType
   ON taxPaid.idTax_type = taxType.idtax_type
   AND taxType.is_fed = 1
   GROUP BY #tmpSum.ideor,#tmpSum.country,taxPaid.check_number,taxPaid.tax_year_month,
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
   INSERT #treport(ideor,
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
   SELECT #tmpDtl.ideor,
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
   GROUP BY #tmpDtl.ideor,#tmpDtl.country,CASE WHEN #tmpDtl.crectype = '01-chkdtl'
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
   THEN idPay_sheet
   ELSE 0  END,
   CASE WHEN @pAggregateBy = 'Check' THEN cchkno
   ELSE SSN
   END,CASE WHEN @pAggregateBy = 'Employee' OR @pAggregateBy = 'Employee with Check' THEN dcheck
   ELSE cchkno
   END,cchkno,dcheck,
   is_negative DESC,nfwtgross
END















GO
GRANT EXECUTE ON  [dbo].[rp_FUTA_supplemental_wage] TO [db_executor]
GO
