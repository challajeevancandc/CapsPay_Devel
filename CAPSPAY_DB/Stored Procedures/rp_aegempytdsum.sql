SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE CapsPay.[rp_aegempytdsum] @P_Client_Id       VARCHAR(MAX),
                                        @P_Project_Id      VARCHAR(MAX),
                                        @P_Invoice_Group_From VARCHAR(50),
                                        @P_Invoice_Group_To   VARCHAR(50),
                                        @P_Invoice_From      VARCHAR(50),
                                        @P_Invoice_To        VARCHAR(50),
                                        @P_SSN_From          VARCHAR(50),
                                        @P_SSN_To            VARCHAR(50),
                                        @P_Invoice_Date_From  VARCHAR(50),
                                        @P_Invoice_Date_To    VARCHAR(50),
                                        @P_Aggregate_By       VARCHAR(50),
                                        @P_Print_Params       SMALLINT,
                                        @P_Eor               BIGINT,
                                        @P_User_Id            BIGINT
AS
   

  BEGIN
   SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
        
      -- --------------------------------------------------------------------------------
      -- Development
      DECLARE @ParamStr VARCHAR(8000) --VARBINARY(8000)
      DECLARE @UserName VARCHAR(100) --VARBINARY(8000)
      DECLARE @EOR VARCHAR(45) --VARBINARY(8000)
      DECLARE @Logo_Path VARCHAR(200) --VARBINARY(8000)
      DECLARE @Report_Title VARCHAR(20) --VARBINARY(8000)
      DECLARE @P_Year VARCHAR(10) --VARBINARY(8000)
      DECLARE @RowNumber VARCHAR(1) --VARBINARY(8000)
      DECLARE @idPay_Sheet VARCHAR(1) --VARBINARY(8000)
	  DECLARE @Sql NVARCHAR(MAX)

      IF isnull(CONVERT(VARCHAR, @P_Eor), '') = '' -- running from CR, not Application
        BEGIN
            SET @P_Client_Id = NULL
            SET @P_Project_Id = NULL
            SET @P_Invoice_Group_From = 610
            SET @P_Invoice_Group_To = 610
            SET @P_Invoice_From = NULL
            SET @P_Invoice_To = NULL
            SET @P_Invoice_Date_From = NULL
            SET @P_Invoice_Date_To = NULL
            SET @P_SSN_From = NULL
            SET @P_SSN_To = NULL
            SET @P_Aggregate_By = 'Invoice'
            SET @P_Eor = 1
            SET @P_User_Id = 8
            SET @P_Print_Params = 1
        END
	  --  ---------------------------
	  --  Parameter Temp Tables
	  --  ---------------------------
	  IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

	  IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

	  CREATE TABLE #tmp_project_id
	    (
	       project_id INT
	    )
	  IF @P_Project_Id IS NOT NULL
      
	  BEGIN

	  SET @Sql='INSERT INTO #tmp_project_id Select '
	           + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

	  EXEC sp_executesql
	    @Sql
		END

	  CREATE TABLE #tmp_client_id
	    (
	       client_id INT
	    )
	  IF @P_Client_Id IS NOT NULL
      
	  BEGIN

	  SET @Sql='INSERT INTO #tmp_client_id Select '
	           + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

	  EXEC sp_executesql
	    @Sql
		END
      --  ---------------------------
      --  check parameters
      --  ---------------------------
      --  default to 'Invoice' ** hard-coded to Invoice in AM
      IF @P_Aggregate_By IS NULL
        SET @P_Aggregate_By = 'Invoice'

      --
      --  Parameter/criteria string
      --
      SET @ParamStr = ''

	  IF @P_Client_Id IS NOT NULL
		SET @ParamStr = concat(@ParamStr, 'Client #: ', (SELECT     CONVERT(VARCHAR(Max), clc.am_customer_num) + ', '
                                     FROM      CapsPay.cl_client clc
									 INNER JOIN #tmp_Client_id	on clc.Client_Id = #tmp_Client_id.Client_Id
                                     FOR Xml Path('')))

      IF @P_Project_Id IS NOT NULL
            SET @ParamStr = concat(@ParamStr, 'Job #: ', (select (SELECT     CONVERT(VARCHAR(Max), clp.proj_name) + ', '
                                     FROM      CapsPay.cl_Project clp
									 INNER JOIN #tmp_project_id	on clp.Project_Id = #tmp_project_id.project_id
                                     FOR Xml Path('')) as project_name))

      IF @P_Invoice_Group_From IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Invoice Group: ', @P_Invoice_Group_From)

            IF @P_Invoice_Group_To IS NOT NULL
               AND @P_Invoice_Group_To != @P_Invoice_Group_From
              SET @ParamStr = concat(@ParamStr, ' to ', @P_Invoice_To, ';    ')
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ')
        END

      IF @P_Invoice_From IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Invoice: ', @P_Invoice_From)

            IF @P_Invoice_To IS NOT NULL
               AND @P_Invoice_To != @P_Invoice_From
              SET @ParamStr = concat(@ParamStr, ' to ', @P_Invoice_To, ';    ')
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ')
        END

      IF @P_SSN_From IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Employee Number: ', @P_SSN_From)

            IF @P_SSN_To IS NOT NULL
               AND @P_SSN_To != @P_SSN_From
              SET @ParamStr = concat(@ParamStr, ' to ', @P_SSN_To, ';    ')
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ')
        END

      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Invoice Date: ', format(CONVERT(DATE, @P_Invoice_Date_From), 'MM/dd/yyyy'))

            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              SET @ParamStr = concat(@ParamStr, ' to ', format(CONVERT(DATE, @P_Invoice_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ')
        END

      IF @P_Aggregate_By IS NOT NULL
        SET @ParamStr = concat(@ParamStr, 'Aggregate By: ', @P_Aggregate_By, ';    ')

      --
      --  Variables/Temp tables 
      --
      SET @UserName = (SELECT concat(isnull((usr.first_Name), ''), ' ', isnull((usr.last_name), ''))
                            FROM   CapsPay.Sys_Security_User usr
                            WHERE  usr.Security_User_Id = @P_User_Id)
      SET @EOR = (SELECT corp_name
                       FROM   CapsPay.Aa_Eor
                       WHERE  Eor_Id = @P_Eor
                              )
      SET @Logo_Path = (SELECT isnull(logo_path, 'CAPSUniversalLogo.jpg')
                             FROM   CapsPay.Aa_Eor
                             WHERE  Eor_Id = @P_Eor
                                    )
      SET @Report_Title = 'EMPLOYEE YTD SUMMARY'
	  

      --  need to set the year
      --  default to current year (if no dates)
      IF isnull(@P_Invoice_Date_From, '') = ''
        SET @P_Year = (SELECT DATEPART(yy,GETDATE())) --YEAR(CAST(CONVERT(VARCHAR, GETDATE(), 10) AS DATE)))
      ELSE
	   SET @P_Year = (SELECT DATEPART(yy,@P_Invoice_Date_From))

      --  over-ride if invoice or batch entered
      IF isnull(@P_Invoice_From, '') != ''
        SET @P_Year = (SELECT DISTINCT
                                  YEAR(prig.pay_date)
                           FROM   CapsPay.Pr_Invoice_Group prig
                                  INNER JOIN CapsPay.Pr_Invoice pri ON prig.Invoice_Group_Id = pri.Invoice_Group_Id
                                                               AND pri.Is_Deleted = 0
                                                               AND prig.Is_Deleted = 0
                                  INNER JOIN CapsPay.Pa_Batch pab ON pri.Invoice_Id = pab.Invoice_Id
                                                             AND pab.Is_Deleted = 0
                           WHERE  pri.invoice_num = @P_Invoice_From)

      IF OBJECT_ID('tempdb..#tmpKey') IS NOT NULL
        DROP TABLE #tmpKey

      IF OBJECT_ID('tempdb..#tmpKey2') IS NOT NULL
        DROP TABLE #tmpKey2

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpKeys

      IF OBJECT_ID('tempdb..#tmpKeysEE') IS NOT NULL
        DROP TABLE #tmpKeysEE

      IF OBJECT_ID('tempdb..#tmpTx') IS NOT NULL
        DROP TABLE #tmpTx

      IF OBJECT_ID('tempdb..#tmpTx2') IS NOT NULL
        DROP TABLE #tmpTx2

      IF OBJECT_ID('tempdb..#tmpCTab') IS NOT NULL
        DROP TABLE #tmpCTab

      IF OBJECT_ID('tempdb..#tmpClientRptTotals') IS NOT NULL
        DROP TABLE #tmpClientRptTotals

      IF OBJECT_ID('tempdb..#tmpRegister') IS NOT NULL
        DROP TABLE #tmpRegister

     IF OBJECT_ID('tempdb..#tmpPayments') IS NOT NULL
        DROP TABLE tmpPayments

      IF OBJECT_ID('tempdb..#tmpInvoice') IS NOT NULL
        DROP TABLE #tmpInvoice

      IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport

      --  -----------------------------------
      --  temp tables and variables
      --  -----------------------------------
      SET @RowNumber = 1
      SET @idPay_Sheet = 0

      CREATE TABLE #tmpCTab
        (
           idtable              BIGINT IDENTITY,
           idClient             BIGINT,
           ideor_employee       BIGINT,
           rowNum               BIGINT,
           pay_type_code        VARCHAR(50),
           pay_sort_order       VARCHAR(10),
           pay_cost_code        VARCHAR(100),
           pay_work_state       VARCHAR(20),
           pay_units            DECIMAL(10, 4),
           pay_rate             DECIMAL(10, 4),
           pay_amount           DECIMAL(10, 2),
           pay_taxable_gross    DECIMAL(10, 2),
           pay_nontaxable_gross DECIMAL(10, 2),
           pay_taxable_units    DECIMAL(10, 2),
           pay_nontaxable_units DECIMAL(10, 2),
           ded_type_code        VARCHAR(50),
           ded_cost_code        VARCHAR(100),
           ded_amount           DECIMAL(10, 2),
           tax_ded_type_code    VARCHAR(50),
           tax_ded_cost_code    VARCHAR(100),
           tax_ded_amount       DECIMAL(10, 2),
           fr_type_code         VARCHAR(200),
           fr_cost_code         VARCHAR(100),
           fr_amount            DECIMAL(10, 2),
           PRIMARY KEY(idtable)
        )

      CREATE TABLE #tmpTx
        (
           idtable              BIGINT IDENTITY,
           idClient             BIGINT,
           ideor_employee       BIGINT,
           tx_type              VARCHAR(10),
           tx_order             BIGINT,
           rowNum               BIGINT NULL,
           tx_item              VARCHAR(100),
           work_state           VARCHAR(20),
           tx_units             DECIMAL(10, 4),
           tx_rate              DECIMAL(10, 4),
           sort_order           VARCHAR(50),--SMALLINT,
           cost_code            VARCHAR(100),
           tx_amount            DECIMAL(10, 2),
           min_work_date        DATE,
           max_work_date        DATE,
           pay_taxable_gross    DECIMAL(10, 2),
           pay_nontaxable_gross DECIMAL(10, 2),
           pay_taxable_units    DECIMAL(10, 2),
           pay_nontaxable_units DECIMAL(10, 2),
           PRIMARY KEY(idtable)
        )

      --  -----------------------------------
      --  Grab the keys
      --  -----------------------------------
      SELECT DISTINCT inv_grp.Client_Id			AS idClient,
             inv_grp.Invoice_Group_Id	AS idInvoice_group,
			 sheet.Pay_Sheet_Id			AS idpay_sheet,
             sheet.Eor_Employee_Id		AS ideor_employee
      INTO   #tmpKey
      FROM   CapsPay.Pr_Invoice_Group inv_grp
             INNER JOIN CapsPay.Pr_Invoice inv				ON inv_grp.Invoice_Group_Id = inv.Invoice_Group_Id
															AND inv.Is_Deleted = 0
             INNER JOIN CapsPay.Pa_Batch batch				ON inv.Invoice_Id = batch.Invoice_Id
															AND batch.Is_Deleted = 0
             --  capture all invoices/batches when a single invoice number/batch is supplied            
             INNER JOIN CapsPay.Pr_Invoice inv2				ON inv_grp.Invoice_Group_Id = inv2.Invoice_Group_Id
															AND inv2.Is_Deleted = 0
             INNER JOIN CapsPay.Pa_Batch batch2				ON inv2.Invoice_Id = batch2.Invoice_Id
															AND batch2.Is_Deleted = 0
             INNER JOIN CapsPay.Ps_Pay_Sheet sheet			ON sheet.Invoice_Group_Id = inv_grp.Invoice_Group_Id
															AND inv_grp.Is_Deleted = 0
             INNER JOIN CapsPay.Tc_Timecard_Header tcHeader ON sheet.Pay_Sheet_Id = tcHeader.Pay_Sheet_Id
															AND tcHeader.Is_Deleted = 0
             INNER JOIN CapsPay.Cl_Project proj				ON inv_grp.Project_Id = proj.Project_Id
             INNER JOIN CapsPay.Cl_Client cli				ON inv_grp.Client_Id = cli.Client_Id
             INNER JOIN CapsPay.Eo_Eor_Employee eor_emp		ON sheet.Eor_Employee_Id = eor_emp.Eor_Employee_Id
			 INNER JOIN CapsPay.Eo_Eor_Employee_Master mast	ON eor_emp.Eor_Employee_Master_Id = mast.Eor_Employee_Master_Id
             LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd ON proj.Client_Prod_Job_Num_Id = cliProd.Client_Prod_Job_Num_Id
      WHERE  inv_grp.Eor_Id = @P_Eor
             AND (@P_Invoice_Group_From IS NULL
                   OR (inv_grp.Invoice_Group_Id >= @P_Invoice_Group_From
                       AND inv_grp.Invoice_Group_Id <= @P_Invoice_Group_To))
             AND (@P_Invoice_From IS NULL
                   OR (inv.invoice_num >= @P_Invoice_From
                       AND inv.invoice_num <= @P_Invoice_To))
             AND (@P_SSN_From IS NULL
                   OR (mast.SSN >= @P_SSN_From
                       AND mast.SSN <= @P_SSN_To))
             AND ( @P_Client_Id IS NULL
                              OR (cli.Client_Id IN (SELECT *
                                                       FROM   #tmp_client_id)) )
             AND ( @P_Project_Id IS NULL
                              OR (proj.Project_Id IN (SELECT *
                                                       FROM   #tmp_project_id)) )
             AND (@P_Invoice_Date_From IS NULL
                   OR (inv_grp.pay_date >= @P_Invoice_Date_From
                       AND inv_grp.pay_date <= @P_Invoice_Date_To))
             AND inv_grp.is_finalized = 1
             AND inv_grp.Is_Deleted = 0

      
      
      SELECT idClient,
             ideor_employee
      INTO   #tmpKeysEE
      FROM   #tmpKey
      GROUP BY
        idClient,
        ideor_employee

      SELECT DISTINCT prig.Client_Id			AS idClient,
             NULL					AS idInvoice_group,
             pps.Eor_Employee_Id	AS ideor_employee,
             pps.Pay_Sheet_Id		AS idpay_sheet
      INTO   #tmpKeys
      FROM   #tmpKeysEE
             INNER JOIN CapsPay.Pr_Invoice_Group prig	ON #tmpKeysEE.idClient = prig.Client_Id
														AND prig.Is_Deleted = 0
             INNER JOIN CapsPay.Ps_Pay_Sheet pps		ON prig.Invoice_Group_Id = pps.Invoice_Group_Id
														AND #tmpKeysEE.ideor_employee = pps.Eor_Employee_Id
														AND pps.Is_Deleted = 0
      WHERE  pps.pay_year = @P_Year
             AND prig.is_finalized = 1

      --  --------------------------------------------------------
      --  Transaction Detail
      --  --------------------------------------------------------
      --  -------------------------------
      --  Gross pay
      --  -------------------------------
      INSERT INTO #tmpTx
                  (idClient,
                   ideor_employee,
                   tx_type,
                   tx_item,
                   work_state,
                   tx_units,
                   tx_rate,
                   sort_order,
                   tx_amount,
                   min_work_date,
                   max_work_date,
                   pay_taxable_gross,
                   pay_nontaxable_gross,
                   pay_taxable_units,
                   pay_nontaxable_units)
      SELECT idClient,
             ideor_employee,
             'PAY' AS tx_type,
             description AS tx_item,
             work_state,
             SUM(pay_units) AS tx_units,
             calc_rate AS tx_rate,
             isnull(MAX(sort_order), MAX(pay_type)) AS pay_sort,
             SUM(pay_amount) AS tx_amount,
             MIN(work_start_date) AS min_work_date,
             MAX(work_end_date) AS max_work_date,
             SUM(CASE
                   WHEN isnull(is_taxable, 1) = 1 THEN
                     pay_amount
                   ELSE
                     0
                 END) AS pay_taxable_gross,
             SUM(CASE
                   WHEN isnull(is_taxable, 1) = 0 THEN
                     pay_amount
                   ELSE
                     0
                 END) AS pay_nontaxable_gross,
             SUM(CASE
                   WHEN isnull(is_taxable, 1) = 1 THEN
                     pay_units
                   ELSE
                     0
                 END) AS pay_taxable_units,
             SUM(CASE
                   WHEN isnull(Is_Taxable, 1) = 0 THEN
                     pay_units
                   ELSE
                     0
                 END) AS pay_nontaxable_units
	  FROM
	  (
	  SELECT
			#tmpKeys.idClient,
             #tmpKeys.ideor_employee,
             'PAY' AS tx_type,
             pt.description,
             tcGross.work_state,
             tcGross.G_Hours				AS pay_units,
             tcGross.G_Calc_Pay_Rate		AS calc_rate,
			 pt.Sort_Order,
			 pt.Pay_Type,
             tcGross.G_Gross				AS pay_amount,
             tcGross.work_start_date		AS work_start_date,
             tcGross.work_end_date			AS work_end_date,
			 pt.Is_Taxable
      FROM   #tmpKeys
             INNER JOIN CapsPay.Tc_Timecard_Header tcHed	ON #tmpKeys.idpay_sheet = tcHed.Pay_Sheet_Id
															AND tcHed.Is_Deleted = 0
			 INNER JOIN CapsPay.Tc_Timecard_Gross tcGross	ON tcHed.Timecard_Header_Id = tcGross.Timecard_header_Id
															AND tcGross.Is_Deleted = 0
             LEFT JOIN CapsPay.Pr_Pay_Type pt				ON tcGross.Pay_Type_Id = pt.Pay_Type_Id
	  UNION ALL
	  SELECT
			#tmpKeys.idClient,
             #tmpKeys.ideor_employee,
             'PAY' AS tx_type,
             pt.description,
             expense.work_state,
             expense.Expense_Quantity		AS pay_units,
             expense.expense_rate			AS calc_rate,
			 pt.Sort_Order,
			 pt.Pay_Type,
             expense.Expense_Amount			AS pay_amount,
             expense.Expense_Date			AS work_start_date,
             expense.Expense_Date			AS work_end_date,
			 pt.Is_Taxable
      FROM   #tmpKeys
             INNER JOIN CapsPay.Tc_Timecard_Header tcHed	ON #tmpKeys.idpay_sheet = tcHed.Pay_Sheet_Id
															AND tcHed.Is_Deleted = 0
			 INNER JOIN CapsPay.tc_expense expense			ON tcHed.Timecard_Header_Id = expense.Timecard_header_Id
															AND expense.Is_Deleted = 0
             LEFT JOIN CapsPay.Pr_Pay_Type pt				ON expense.Pay_Type_Id = pt.Pay_Type_Id
	  UNION ALL
	  SELECT
			#tmpKeys.idClient,
             #tmpKeys.ideor_employee,
             'PAY' AS tx_type,
             pt.description,
             other.work_state,
             other.Other_Pay_Quantity		AS pay_units,
             other.Other_Pay_Rate			AS calc_rate,
			 pt.Sort_Order,
			 pt.Pay_Type,
             other.Other_Pay_Total_Gross	AS pay_amount,
             other.Other_Pay_Date			AS work_start_date,
             other.Other_Pay_Date			AS work_end_date,
			 pt.Is_Taxable
      FROM   #tmpKeys
             INNER JOIN CapsPay.Tc_Timecard_Header tcHed	ON #tmpKeys.idpay_sheet = tcHed.Pay_Sheet_Id
															AND tcHed.Is_Deleted = 0
			 INNER JOIN CapsPay.Tc_Other_Pay other			ON tcHed.Timecard_Header_Id = other.Timecard_header_Id
															AND other.Is_Deleted = 0
             LEFT JOIN CapsPay.Pr_Pay_Type pt				ON other.Pay_Type_Id = pt.Pay_Type_Id
	  )zz
      GROUP  BY
        idClient,
        ideor_employee,
        description,
        work_state,
        calc_rate

		
      --  -------------------------------
      --  Employee Deductions
      --  -------------------------------
      --  
      --  Deductions - employee tax
      --  
      INSERT INTO #tmpTx
                  (idClient,
                   ideor_employee,
                   tx_type,
                   tx_item,
                   sort_order,
                   tx_amount)
      SELECT #tmpKeys.idClient,
             #tmpKeys.ideor_employee,
             'DEDTAX',
             CASE
               WHEN isnull(taxType.tax_type, '') LIKE '%FIT%' THEN
                 'FED W/H'
               WHEN isnull(taxType.tax_type, '') LIKE '%-FICA%' THEN
                 'FICA EE'
               WHEN isnull(taxType.tax_type, '') LIKE '%-MEDI%' THEN
                 'MEDI EE'
               WHEN isnull(taxType.tax_type, '') LIKE '%-SIT%' THEN
                 concat('STATE W/H (', emp_tax.state, ')')
               WHEN isnull(taxType.tax_type, '') LIKE '%-SDI%' THEN
                 concat('SDI (',emp_tax.state, ')')
               WHEN taxType.is_local = 1
                    AND isnull(taxType.tax_type, '') LIKE '%-CITY-%' THEN
                 concat(isnull(sul.loc_code, SUBSTRING(taxType.description, 1, 10)), '- LOCAL W/H')
               ELSE
                 concat(emp_tax.state, '-', COALESCE(sul.loc_code, taxType.description))
             END AS tx_item,
             CONCAT(CASE WHEN taxType.is_fed = 1 THEN 'Aa-' 
			 WHEN taxType.is_state = 1 THEN 'Ab-' 
			 WHEN taxType.is_local = 1 THEN 'Ac-' END ,isnull((taxType.sort_order), '')) AS tax_sort,
             SUM(isnull(emp_tax.amount, 0))
      FROM   #tmpKeys
			 INNER JOIN CapsPay.Tc_Timecard_Header tched	ON #tmpKeys.idpay_sheet = tched.Pay_Sheet_Id
															AND tched.Is_Deleted = 0
             INNER JOIN CapsPay.Ps_Eor_Tax emp_tax			ON tched.Timecard_Header_Id = emp_tax.Timecard_Header_Id
															AND emp_tax.is_employee_tax = 1
															AND emp_tax.Is_Deleted = 0
             INNER JOIN CapsPay.Pr_Tax_Type taxType			ON emp_tax.Tax_Type_Id = taxType.Tax_Type_Id
															AND taxType.Is_Deleted = 0
             LEFT JOIN CapsPay.Su_Location sul				ON sul.geocode = emp_tax.geocode
      GROUP  BY
        #tmpKeys.idClient,
        #tmpKeys.ideor_employee,
        CASE
          WHEN isnull((taxType.tax_type), '') LIKE '%FIT%' THEN
            'FED W/H'
          WHEN isnull((taxType.tax_type), '') LIKE '%-FICA%' THEN
            'FICA EE'
          WHEN isnull((taxType.tax_type), '') LIKE '%-MEDI%' THEN
            'MEDI EE'
          WHEN isnull((taxType.tax_type), '') LIKE '%-SIT%' THEN
            concat('STATE W/H (', emp_tax.state, ')')
          WHEN isnull((taxType.tax_type), '') LIKE '%-SDI%' THEN
            concat('SDI (', emp_tax.state, ')')
          WHEN taxType.is_local = 1
               AND isnull((taxType.tax_type), '') LIKE '%-CITY-%' THEN
            CONCAT(isnull(sul.loc_code, SUBSTRING(taxType.description, 1, 10))
            , '- LOCAL W/H')
          ELSE
            CONCAT(emp_tax.state , '-'
            , COALESCE(sul.loc_code, taxType.description))
        END
		     ,CONCAT(CASE WHEN taxType.is_fed = 1 THEN 'Aa-' 
			 WHEN taxType.is_state = 1 THEN 'Ab-' 
			 WHEN taxType.is_local = 1 THEN 'Ac-' END ,isnull((taxType.sort_order), ''))

	  --  
      --  Deductions - regular
      --
      INSERT INTO #tmpTx
                  (idClient,
                   ideor_employee,
                   tx_type,
                   tx_item,
                    sort_order,
                   tx_amount)
      SELECT #tmpKeys.idClient,
             #tmpKeys.ideor_employee,
             'DED',
             ded_type.description,
             'B',--    ded_type.sort_order,
             SUM(isnull(ded.amount, 0))
      FROM   #tmpKeys
             INNER JOIN CapsPay.Tc_Timecard_Header tcHed	ON #tmpKeys.idpay_sheet = tcHed.Pay_Sheet_Id
															AND tcHed.Is_Deleted = 0
             INNER JOIN CapsPay.Tc_Timecard_Deduction ded	ON tcHed.Timecard_Header_Id = ded.Timecard_Header_Id
															AND ded.Is_Deleted = 0
															AND ded.is_not_taken = 0
             INNER JOIN CapsPay.Pr_Deduction_Type ded_type	ON ded.Deduction_Type_Id = ded_type.Deduction_Type_Id
      GROUP  BY
        #tmpKeys.idClient,
        #tmpKeys.ideor_employee,
        ded_type.description

      --  
      --  Deductions - garnishments
      --
      INSERT INTO #tmpTx
                  (idClient,
                   ideor_employee,
                   tx_type,
                   tx_item,
                   sort_order,
                   tx_amount)
      SELECT #tmpKeys.idClient,
             #tmpKeys.ideor_employee,
             'DED' AS tx_type,
             garnType.garnishment_type,
             'C' AS sort_order,
             SUM(isnull(garn.amount, 0)) AS tx_amount
      FROM   #tmpKeys
             INNER JOIN CapsPay.Ps_Deduction garn					ON #tmpKeys.idpay_sheet = garn.Pay_Sheet_Id
																	AND garn.Is_Deleted = 0
             INNER JOIN CapsPay.Eo_Eor_Employee_Garnishment eo_garn ON garn.Eor_Employee_Garnishment_Id = eo_garn.Eor_Employee_Garnishment_Id
			 INNER JOIN CapsPay.Pr_Garnishment_Type garnType		on eo_garn.Garnishment_Type_Id = garnType.Garnishment_Type_Id
      GROUP  BY
        #tmpKeys.idClient,
        #tmpKeys.ideor_employee,
        garnType.garnishment_type

		
      --  
      --  Deductions - trusts
      --
      INSERT INTO #tmpTx
                  (idClient,
                   ideor_employee,
                   tx_type,
                   tx_item,
                   sort_order,
                   tx_amount)
      SELECT #tmpKeys.idClient,
             #tmpKeys.ideor_employee,
             'DED' AS tx_type,
             COALESCE(vendor.vendor_name, 'Trust Fund'),
             'D' AS sort_order,
             SUM(isnull(trust.amount, 0)) AS tx_amount
      FROM   #tmpKeys
             INNER JOIN CapsPay.Ps_Deduction trust			ON #tmpKeys.idpay_sheet = trust.Pay_Sheet_Id
															AND trust.Is_Deleted = 0
             INNER JOIN CapsPay.Eo_Eor_Employee_Minor_Trust_Fund eo_trust ON trust.Eor_Employee_Minor_Trust_Fund_Id = eo_trust.Eor_Employee_Minor_Trust_Fund_Id
             LEFT JOIN CapsPay.Pr_Vendor vendor ON eo_trust.Pr_Vendor_Id = vendor.Pr_Vendor_Id
      GROUP  BY
        #tmpKeys.idClient,
        #tmpKeys.ideor_employee,
        vendor.vendor_name

		
      -- -------------------------------------
      --  Employer fringes
      -- ------------------------------------
      --
      --  Taxes
      --
      INSERT INTO #tmpTx
                  (idClient,
                   ideor_employee,
                   tx_type,
                   tx_item,
                   sort_order,
                   tx_amount)
      SELECT #tmpKeys.idClient,
             #tmpKeys.ideor_employee,
             'FR',
             CASE
               WHEN isnull(taxType.tax_type, '') LIKE '%ER_FICA%' THEN
                 'FICA ER'
               WHEN isnull(taxType.tax_type, '') LIKE '%ER_MEDI%' THEN
                 'MEDI ER'
               WHEN isnull(taxType.tax_type, '') LIKE '%ER_FUTA%' THEN
                 'FUI'
               WHEN isnull(taxType.tax_type, '') LIKE '%ER_SUTA%' THEN
                 concat('SUI-', COALESCE(billing.work_state, SUBSTRING(taxType.description, 1, 10)))
               WHEN taxType.is_local = 1
                    AND isnull(taxType.tax_type, '') LIKE '%-CITY-%' THEN
                 concat(taxType.description, '- LOCAL W/H')
               ELSE
                 concat(billing.state, '-', taxType.description)
             END AS tx_item,
             CONCAT(CASE WHEN taxType.is_fed = 1 THEN 'Aa-'
			  WHEN taxType.is_state = 1 THEN 'Ab-' 
			  WHEN taxType.is_local = 1 THEN 'Ac-' 
			  END , isnull(taxType.sort_order, '')) AS tax_sort,
             SUM(isnull(billing.amount, 0))
      FROM   #tmpKeys
             INNER JOIN CapsPay.Tc_Timecard_Header tcHeader ON #tmpKeys.idpay_sheet = tcHeader.Pay_Sheet_Id
															AND tcHeader.Is_Deleted = 0
             INNER JOIN CapsPay.Tc_Timecard_Billing_Tax billing ON tcHeader.Timecard_Header_Id = billing.Timecard_Header_Id
																AND billing.Is_Deleted = 0
             INNER JOIN CapsPay.Pr_Tax_Type taxType				ON billing.Tax_Type_Id = taxType.Tax_Type_Id
																AND taxType.is_employer = 1
      GROUP  BY
        #tmpKeys.idClient,
        #tmpKeys.ideor_employee,
        CONCAT(CASE WHEN taxType.is_fed = 1 THEN 'Aa-' 
		WHEN taxType.is_state = 1 THEN 'Ab-' 
		WHEN taxType.is_local = 1 THEN 'Ac-' END, isnull((taxType.sort_order), '')),

        CASE
          WHEN isnull((taxType.tax_type), '') LIKE '%ER_FICA%' THEN
            'FICA ER'
          WHEN isnull((taxType.tax_type), '') LIKE '%ER_MEDI%' THEN
            'MEDI ER'
          WHEN isnull((taxType.tax_type), '') LIKE '%ER_FUTA%' THEN
            'FUI'
          WHEN isnull((taxType.tax_type), '') LIKE '%ER_SUTA%' THEN
            CONCAT('SUI-'
            , COALESCE(billing.work_state, SUBSTRING(taxType.description, 1, 10)))
          WHEN taxType.is_local = 1
               AND isnull((taxType.tax_type), '') LIKE '%-CITY-%' THEN
            concat(taxType.description, '- LOCAL W/H')
          ELSE
            concat(billing.state, '-', taxType.description)
        END
		,CONCAT(CASE WHEN taxType.is_fed = 1 THEN 'Aa-'
			  WHEN taxType.is_state = 1 THEN 'Ab-' 
			  WHEN taxType.is_local = 1 THEN 'Ac-' 
			  END , isnull(taxType.sort_order, ''))


      -- 
      --  Union Fringes
      --
      INSERT INTO #tmpTx
                  (idClient,
                   ideor_employee,
                   tx_type,
                   tx_item,
                   sort_order,
                   tx_amount)
      SELECT #tmpKeys.idClient,
             #tmpKeys.ideor_employee,
             'FR',
             isnull((frType.fringe_sub_type), ''),
             concat('B', frType.print_order) AS pw_order,
             SUM(isnull(billing.fringe_amount, 0))
      FROM   #tmpKeys
             INNER JOIN CapsPay.Tc_Timecard_Header tcHeader ON #tmpKeys.idpay_sheet = tcHeader.Pay_Sheet_Id
															AND tcHeader.Is_Deleted = 0
             INNER JOIN CapsPay.Tc_Fringe billing			ON tcHeader.Timecard_Header_Id = billing.Timecard_Header_Id
															AND billing.Is_Deleted = 0
             INNER JOIN CapsPay.Fr_Fringe_Line frLine		ON billing.Fr_Fringe_Line_Id = frLine.Fr_Fringe_Line_Id
															AND frLine.Is_Bill_To_Client = 1
             INNER JOIN CapsPay.Fr_Fringe_Type frType		ON frLine.Fr_Fringe_Type_Id = frType.Fr_Fringe_Type_Id
      WHERE  frType.is_holiday = 0
             AND frType.is_vacation = 0
      GROUP  BY
        #tmpKeys.idClient,
        #tmpKeys.ideor_employee,
        concat('B', frType.print_order),
        isnull((frType.fringe_sub_type), '')
		
      --
      --  W/C 
      --
      INSERT INTO #tmpTx
                  (idClient,
                   ideor_employee,
                   tx_type,
                   tx_item,
                   sort_order,
                   tx_amount)
      SELECT #tmpKeys.idClient,
             #tmpKeys.ideor_employee,
             'FR',
             CASE
               WHEN isnull((billing.work_state), '') != '' THEN
                 CONCAT(billing.description , ' - ', billing.work_state)
               ELSE
                 billing.description
             END AS tx_item,
             'D' AS fee_sort,
             SUM(isnull(billing.amount, 0))
      FROM   #tmpKeys
             INNER JOIN CapsPay.Tc_Timecard_Header tcHeader		ON #tmpKeys.idpay_sheet = tcHeader.Pay_Sheet_Id
																AND tcHeader.Is_Deleted = 0
             INNER JOIN CapsPay.Tc_Timecard_Billing_Workers_Comp billing ON tcHeader.Timecard_Header_Id = billing.Timecard_Header_Id
																		 AND billing.Is_Deleted = 0
      GROUP  BY
        #tmpKeys.idClient,
        #tmpKeys.ideor_employee,
        CASE
               WHEN isnull((billing.work_state), '') != '' THEN
                 CONCAT(billing.description , ' - ', billing.work_state)
               ELSE
                 billing.description
             END
	 
	  --
      --  Fees
      --
      INSERT INTO #tmpTx
                  (idClient,
                   ideor_employee,
                   tx_type,
                   tx_item,
                   sort_order,
                   tx_amount)
      SELECT #tmpKeys.idClient,
             #tmpKeys.ideor_employee,
             'FR',
             CASE
               WHEN isnull((billing.work_state), '') != '' THEN
                 CONCAT(billing.description , ' - ', billing.work_state)
               ELSE
                 billing.description
             END AS tx_item,
             'D' AS fee_sort,
             SUM(isnull(billing.amount, 0))
      FROM   #tmpKeys
             INNER JOIN CapsPay.Tc_Timecard_Header tcHeader		ON #tmpKeys.idpay_sheet = tcHeader.Pay_Sheet_Id
																AND tcHeader.Is_Deleted = 0
             INNER JOIN CapsPay.Tc_Timecard_Billing_Fee billing ON tcHeader.Timecard_Header_Id = billing.Timecard_Header_Id
																AND billing.Is_Deleted = 0
      GROUP  BY
        #tmpKeys.idClient,
        #tmpKeys.ideor_employee,
        CASE
               WHEN isnull((billing.work_state), '') != '' THEN
                 CONCAT(billing.description , ' - ', billing.work_state)
               ELSE
                 billing.description
             END


      -- 
      --  Non-wage compensation
      -- 
      INSERT INTO #tmpTx
                  (idClient,
                   ideor_employee,
                   tx_type,
                   tx_item,
                   sort_order,
                   tx_amount)
      SELECT #tmpKeys.idClient,
             #tmpKeys.ideor_employee,
             'FR',
             CASE
               WHEN isnull((billing.work_state), '') != '' THEN
                 CONCAT(dedType.description , ' - '
            , billing.work_state)
               ELSE
                 dedType.description
             END AS tx_item,
             'E' AS sort_order,
             SUM(isnull(billing.amount, 0))
      FROM   #tmpKeys
             INNER JOIN CapsPay.Tc_Timecard_Header tcHeader				ON #tmpKeys.idpay_sheet = tcHeader.Pay_Sheet_Id
																		AND tcHeader.Is_Deleted = 0
             INNER JOIN CapsPay.Tc_Timecard_Billing_Deduction billing	ON tcHeader.Timecard_Header_Id = billing.Timecard_Header_Id
																		AND billing.Is_Deleted = 0
             INNER JOIN CapsPay.Pr_Deduction_Type dedType				ON billing.Deduction_Type_Id = dedType.Deduction_Type_Id      
      GROUP  BY
        #tmpKeys.idClient,
        #tmpKeys.ideor_employee,
        CASE
          WHEN isnull((billing.work_state), '') != '' THEN
            CONCAT(dedType.description , ' - '
            , billing.work_state)
          ELSE
            dedType.description
        END

      --  ---------------------------
      --  Summary Data
      --  ---------------------------
      --
      --  Invoice work dates
      --
	  
      SELECT idInvoice_group,
             MIN(work_start_date) AS inv_min_work_date,
             MAX(Work_End_Date) AS inv_max_work_date
      INTO   #tmpInvoice
	  FROM
	  (
	  SELECT
			 #tmpKey.idInvoice_group
			 ,MIN(tcGross.work_start_date)	AS work_start_date
			 ,MAX(tcGross.work_end_date)	AS work_end_date
      FROM   #tmpKey
	  INNER JOIN	CapsPay.Ps_Pay_Sheet sheet				ON #tmpKey.idInvoice_group = sheet.Invoice_Group_Id
															AND sheet.Is_Deleted = 0
	  INNER JOIN	CapsPay.Tc_Timecard_Header tcHed		ON sheet.Pay_Sheet_Id = tched.Pay_Sheet_Id
															AND tched.Is_Deleted = 0
	  INNER JOIN	CapsPay.Tc_Timecard_Gross tcgross		ON tched.Timecard_Header_id = tcGross.Timecard_Header_Id
															AND tcGross.Is_Deleted = 0
	  GROUP BY
			#tmpKey.idInvoice_group
	  UNION ALL
	  SELECT
			 #tmpKey.idInvoice_group
			 ,MIN(expense.Expense_Date)	AS work_start_date
			 ,MAX(expense.Expense_Date)	AS work_end_date
      FROM   #tmpKey
	  INNER JOIN	CapsPay.Ps_Pay_Sheet sheet				ON #tmpKey.idInvoice_group = sheet.Invoice_Group_Id
															AND sheet.Is_Deleted = 0
	  INNER JOIN	CapsPay.Tc_Timecard_Header tcHed		ON sheet.Pay_Sheet_Id = tched.Pay_Sheet_Id
															AND tched.Is_Deleted = 0
	  INNER JOIN	CapsPay.Tc_Expense expense				ON tched.Timecard_Header_id = expense.Timecard_Header_Id
															AND expense.Is_Deleted = 0
	  GROUP BY
			#tmpKey.idInvoice_group
	  UNION ALL
	  SELECT
			 #tmpKey.idInvoice_group
			 ,MIN(other.Other_Pay_Date)	AS work_start_date
			 ,MAX(other.Other_Pay_Date)	AS work_end_date
      FROM   #tmpKey
	  INNER JOIN	CapsPay.Ps_Pay_Sheet sheet				ON #tmpKey.idInvoice_group = sheet.Invoice_Group_Id
															AND sheet.Is_Deleted = 0
	  INNER JOIN	CapsPay.Tc_Timecard_Header tcHed		ON sheet.Pay_Sheet_Id = tched.Pay_Sheet_Id
															AND tched.Is_Deleted = 0
	  INNER JOIN	CapsPay.Tc_Other_Pay other				ON tched.Timecard_Header_id = other.Timecard_Header_Id
															AND other.Is_Deleted = 0
      GROUP BY
			#tmpKey.idInvoice_group)zz
	  GROUP  BY
			idInvoice_group

      --
      --  report summary (REPTOT)
      --
      SELECT idClient,
             0 AS ideor_employee,
             tx_type,
             tx_item,
             SUM(tx_units) AS tx_units,
             sort_order,
             SUM(tx_amount) AS tx_amount,
             MIN(min_work_date) AS min_work_date,
             MAX(max_work_date) AS max_work_date,
             SUM(pay_taxable_gross) AS pay_taxable_gross,
             SUM(pay_nontaxable_gross) AS pay_nontaxable_gross,
             SUM(pay_taxable_units) AS pay_taxable_units,
             SUM(pay_nontaxable_units) AS pay_nontaxable_units
      INTO   #tmpClientRptTotals
      FROM   #tmpTx
      GROUP  BY
        idClient,
        tx_type,
        sort_order,
        tx_item
		
      INSERT #tmpTx
             (idClient,
              ideor_employee,
              tx_type,
              tx_item,
              tx_units,
              sort_order,
              tx_amount,
              min_work_date,
              max_work_date,
              pay_taxable_gross,
              pay_nontaxable_gross,
              pay_taxable_units,
              pay_nontaxable_units)
      SELECT idClient,
             ideor_employee,
             tx_type,
             tx_item,
             tx_units,
             sort_order,
             tx_amount,
             min_work_date,
             max_work_date,
             pay_taxable_gross,
             pay_nontaxable_gross,
             pay_taxable_units,
             pay_nontaxable_units
      FROM   #tmpClientRptTotals
      ORDER  BY
        idClient,
        tx_type,
        sort_order,
        tx_item
      
      --  ------------------------------
      --  cross-tab
      --  -----------------------------  
      --  remove rows with 0 amount
      DELETE FROM #tmpTx
      WHERE  tx_amount = 0
	  
      --
      --  work-around for issue with referencing temp table more than once in same query: clone the table
      --
      -- INSERT INTO tmpTx2
      SELECT *
      INTO   #tmpTx2
      FROM   #tmpTx

      --
      --  create a sequence number within the pay sheet
      --
	  UPDATE #tmpTx 
  SET rowNum = (SELECT COUNT(*) FROM #tmpTx2 t2 
			WHERE t2.idClient = #tmpTx.idClient
        AND t2.ideor_employee = #tmpTx.ideor_employee
        AND t2.tx_type = #tmpTx.tx_type
        AND t2.idtable <= #tmpTx.idtable);


	  UPDATE #tmpTx2
    SET 	rowNum = (SELECT COUNT(*) FROM #tmpTx t2 
			WHERE t2.idClient = #tmpTx2.idClient
        AND t2.ideor_employee = #tmpTx2.ideor_employee
        AND t2.tx_type = #tmpTx2.tx_type
				AND t2.idtable <= #tmpTx2.idtable);

	  --
      --  create cross-tab result set (Pay, Ded, Tax and Billing items side-by-side)
      --
      INSERT #tmpCTab
             (idClient,
              ideor_employee,
              rowNum)
      SELECT t1.idClient,
             t1.ideor_employee,
             COALESCE(t1.rowNum, t2.rowNum) AS sequence
      FROM   #tmpTx t1
             LEFT JOIN #tmpTx2 t2 ON t1.idClient = t2.idClient
                                     AND t1.ideor_employee = t2.ideor_employee
                                     AND t1.rowNum = t2.rowNum
      GROUP  BY
        t1.idClient,
        t1.ideor_employee,
        COALESCE(t1.rowNum, t2.rowNum)

      UPDATE #tmpCTab
      SET    pay_type_code = t1.tx_item,
             pay_work_state = t1.work_state,
             pay_units = t1.tx_units,
             pay_rate = t1.tx_rate,
             pay_amount = t1.tx_amount,
             pay_taxable_gross = t1.pay_taxable_gross,
             pay_nontaxable_gross = t1.pay_nontaxable_gross,
             pay_taxable_units = t1.pay_taxable_units,
             pay_nontaxable_units = t1.pay_nontaxable_units
      FROM   #tmpCTab tr,
             #tmpTx t1
      WHERE  tr.idClient = t1.idClient
             AND tr.ideor_employee = t1.ideor_employee
             AND tr.rowNum = t1.rowNum
             AND t1.tx_type = 'PAY'

  
  UPDATE #tmpCTab
  SET ded_type_code = t1.tx_item,
   ded_amount = t1.tx_amount
  FROM #tmpCTab, #tmpTx t1
  WHERE #tmpCTab.idclient = t1.idclient
   AND #tmpCTab.ideor_employee = t1.ideor_employee
   AND #tmpCTab.rownum = t1.rownum
   AND t1.tx_type = 'DED';

  
  UPDATE #tmpCTab
  SET tax_ded_type_code = t1.tx_item,
   tax_ded_amount = t1.tx_amount
  FROM #tmpCTab, #tmpTx t1
  WHERE #tmpCTab.idclient = t1.idclient
   AND #tmpCTab.ideor_employee = t1.ideor_employee
   AND #tmpCTab.rownum = t1.rownum
   AND t1.tx_type = 'DEDTAX';

  UPDATE #tmpCTab
  SET fr_type_code = t1.tx_item,
   fr_amount = t1.tx_amount
  FROM #tmpCTab, #tmpTx t1
  WHERE #tmpCTab.idclient = t1.idclient
   AND #tmpCTab.ideor_employee = t1.ideor_employee
   AND #tmpCTab.rownum = t1.rownum
   AND t1.tx_type = 'FR';

      --  ---------------------------------
      --  employee info for selected Invoice(s)
      --  ---------------------------------
	  
      SELECT distinct idClient,
             idInvoice_group,
			 idpay_sheet,
             ideor_employee
      INTO   #tmpKey2
      FROM   #tmpKey

	  
      SELECT DISTINCT inv_grp.Client_id AS idClient,
             sheet.Eor_Employee_Id AS ideor_Employee,
             'DETAIL' AS crectype,
             STUFF((SELECT DISTINCT
                           concat(',', tt3.invoice_num)
                    FROM  #tmpKey tt0
					INNER JOIN CapsPay.Ps_Pay_Sheet tt1 ON tt0.idInvoice_group = tt1.Invoice_Group_Id
					                                 AND tt1.Is_Deleted = 0
					INNER JOIN CapsPay.Pr_Invoice_Group tt2 ON tt1.Invoice_Group_Id = tt2.Invoice_Group_Id
					                                       AND tt2.Is_Deleted = 0
					INNER JOIN CapsPay.Pr_Invoice tt3 ON tt2.Invoice_Group_Id = tt3.Invoice_Group_Id
                                          AND tt3.Is_Deleted = 0
                    WHERE  sheet.Eor_Employee_Id = tt1.Eor_Employee_Id
					ORDER BY concat(',', tt3.invoice_num)
                    FOR XML PATH('')), 1, 1, '') 
					 AS caggregate,
             proj.job_number AS cjobno,
             STUFF((SELECT DISTINCT
                           concat(',', pb1.Batch_id)
                    FROM #tmpKey ttk
					 INNER JOIN CapsPay.Ps_Pay_Sheet pps ON ttk.idInvoice_group = pps.Invoice_Group_Id
					                                  AND pps.Is_Deleted = 0
					 INNER JOIN CapsPay.Pr_Invoice_Group prig ON pps.Invoice_Group_Id = prig.Invoice_Group_Id
					                                        AND prig.Is_Deleted = 0
					 INNER JOIN CapsPay.Pr_Invoice pri ON prig.Invoice_Group_Id = pri.Invoice_Group_Id
					                              AND pri.Is_Deleted = 0
					 INNER JOIN Capspay.Pa_Batch pb1 ON pri.Invoice_Id = pb1.Invoice_Id
                                          AND pb1.Is_Deleted = 0
                    WHERE  sheet.Eor_Employee_Id = pps.Eor_Employee_Id
                           AND pb1.Is_Deleted = 0
                    ORDER  BY
                     concat(',', pb1.Batch_Id)
                    FOR XML PATH('')), 1, 1, '')
					
					 AS cinvtrans,
             inv_grp.pay_date AS dinvoice,
             inv_min_work_date AS dinvworkstart,
             inv_max_work_date AS dinvworkend,
             cli.client_name AS ccompany,
             proj.proj_name AS cjobname,
             '' AS cpono,
             contType.contract_type AS cjobprod,
             mast.SSN AS cssn,
             mast.SSN AS cempno,
             CONCAT((ISNULL(CONCAT(mast.last_name , ', '), '')), ISNULL((mast.first_name), ''), (ISNULL(CONCAT(' ', mast.middle_initial), ''))) AS cempname,
             ISNULL((loan_out.fed_id), '') AS cfedid,
             loan_out.corp_name AS cempyco,
             CONCAT(ISNULL((eor_emp_addr.Addr_Line_1), '') , 
			 (CASE WHEN (ISNULL((eor_emp_addr.Addr_Line_2), '') = '') THEN ', ' ELSE CONCAT(' ' , eor_emp_addr.Addr_Line_2 , ', ') END) , 
			  ISNULL((eor_emp_addr.city), '') , ', ' ,
			  ISNULL((eor_emp_addr.state), '') , ' ' , 
			  ISNULL((eor_emp_addr.zip), '') , ' ' ,
             (CASE WHEN ( isnull(eor_emp_addr.country, 'US') = 'US') THEN '' ELSE eor_emp_addr.country END)) AS caddr1,
             '' AS caddr2,
             '' AS ccity,
             '' AS cstate,
             '' AS czip,
             mast.home_venue AS chomevenue,
             mast.home_department AS chomedept,
             '' AS cemppaytype,
             eor_emp.Eor_Hire_Date AS dHireDate,
             w4lu.description AS cmarry,
             concat(isnull((eor_emp_addr.state), ''), ' - ', isnull((CapsPay.fn_w4_state_tax_info(eor_emp.Eor_Employee_Id, eor_emp_addr.state, eor_emp_addr.effective_date)), '')) AS
             cmarryst,
             CAST(w4_fed.num_allowances AS CHAR) AS nfallow,
             0 AS nsallow,
             @Logo_Path AS logo_path,
             @UserName AS AM_cReportUser,
             @EOR AS AM_cCompany,
             @Report_Title AS AM_cTitle,
             CASE
               WHEN @P_Print_Params = 1 THEN
                 @ParamStr
               ELSE
                 ''
             END AS paramStr
      INTO   #tmpRegister	  
	  FROM   #tmpKey2
             INNER JOIN CapsPay.Ps_Pay_Sheet sheet					ON #tmpKey2.idpay_sheet = sheet.Pay_Sheet_Id
																	AND sheet.Is_Deleted = 0
             INNER JOIN CapsPay.Pr_Invoice_Group inv_grp			ON sheet.Invoice_Group_Id = inv_grp.Invoice_Group_Id
																	AND inv_grp.Is_Deleted = 0
             INNER JOIN CapsPay.Cl_Project proj						ON inv_grp.Project_Id = proj.Project_Id                                           
             INNER JOIN CapsPay.Cl_Client cli						ON proj.Client_Id = cli.Client_Id                                         
             LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd		ON proj.Client_Prod_Job_Num_Id = cliProd.Client_Prod_Job_Num_Id                                           
             INNER JOIN CapsPay.Eo_Eor_Employee eor_emp				ON sheet.Eor_Employee_Id = eor_emp.Eor_Employee_Id
			 INNER JOIN CapsPay.Eo_Eor_Employee_Master mast			ON eor_emp.Eor_Employee_Master_Id = mast.Eor_Employee_Master_Id
             LEFT JOIN CapsPay.Ax_Agent agent						ON eor_emp.Agent_Id = agent.Agent_Id
             INNER JOIN #tmpInvoice									ON inv_grp.Invoice_Group_Id = #tmpInvoice.idInvoice_group
             LEFT JOIN CapsPay.Aa_Employee_Type emp_type			ON eor_emp.Employee_Type_Id = emp_type.Employee_Type_Id
             LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp loan_out		ON sheet.Eor_Loan_Out_Corp_Id = loan_out.Eor_Loan_Out_Corp_Id
             LEFT JOIN CapsPay.Eo_Eor_Employee_W4_Fed w4_fed		ON sheet.Eor_Employee_W4_Fed_Id = w4_fed.Eor_Employee_W4_Fed_Id
             LEFT JOIN CapsPay.Eo_Eor_Employee_Address eor_emp_addr ON sheet.Eor_Employee_Id = eor_emp_addr.Eor_Employee_Address_Id
																	AND eor_emp_addr.Is_Latest = 1
			 INNER JOIN CapsPay.Hg_Contract_Type contType			ON proj.Contract_Type_Id = contType.Contract_Type_Id
             --  W4 State
             LEFT JOIN(SELECT ps.Pay_Sheet_Id AS idpay_sheet,
                              MAX(w4_state_max.Eor_Employee_Id) AS ideor_employee,
                              MAX(w4_state_max.effective_date) AS max_effective_date
                       FROM   #tmpKey2
                              INNER JOIN CapsPay.Ps_Pay_Sheet ps						ON #tmpKey2.idpay_sheet = ps.Pay_Sheet_Id
																						AND ps.Is_Deleted = 0
                              INNER JOIN CapsPay.Eo_Eor_Employee_W4_State w4_state_max	ON ps.Eor_Employee_Id = w4_state_max.Eor_Employee_Id
                       WHERE  w4_state_max.Is_Deleted = 0
                              AND CONVERT(DATE, w4_state_max.effective_date) <= ps.pay_date
                       GROUP  BY
                        ps.Pay_Sheet_Id) w4_state_effective			ON sheet.Pay_Sheet_Id = w4_state_effective.idPay_sheet
             LEFT JOIN CapsPay.Eo_Eor_Employee_W4_State w4_state	ON sheet.Pay_Sheet_Id = w4_state_effective.idPay_sheet
																	AND w4_state_effective.ideor_employee = w4_state.Eor_Employee_Id
																	AND w4_state_effective.max_effective_date = w4_state.effective_date
																	AND w4_state.Is_Deleted = 0
             LEFT JOIN CapsPay.Su_Lookup w4lu						ON w4lu.lookup_name = 'FED_FILING_STATUS'
																	AND w4lu.value = w4_fed.filing_status


      --  -------------------------
      --  final resultset
      --  -------------------------
      --  
      --  output table
      --  
      CREATE TABLE #treport
        (
           idClient       BIGINT,
           ideor_employee BIGINT,
           crectype       VARCHAR(10),
           caggregate     VARCHAR(MAX) NULL,
           cjobno         VARCHAR(20) NULL,
           cinvtrans      VARCHAR(MAX) NULL,
           dinvoice       DATETIME NULL,
           dinvworkstart  DATETIME NULL,
           dinvworkend    DATETIME NULL,
           ccompany       VARCHAR(100) NULL,
           cjobname       VARCHAR(50) NULL,
           cpono          VARCHAR(20) NULL,
           cjobprod       VARCHAR(30) NULL,
           cssn           VARCHAR(11) NULL,
           cempno         VARCHAR(11) NULL,
           cempname       VARCHAR(50) NULL,
           cfedid         VARCHAR(11),
           cempyco        VARCHAR(50),
           caddr1         VARCHAR(250),
           caddr2         VARCHAR(50),
           ccity          VARCHAR(50),
           cstate         VARCHAR(50),
           czip           VARCHAR(50),
           chomevenue     VARCHAR(55),
           chomedept      VARCHAR(55),
           cemppaytype    VARCHAR(50),
           dHireDate      DATETIME NULL,
           cmarry         VARCHAR(50),
           cmarryst       VARCHAR(50),
           nfallow        VARCHAR(5),
           nsallow        SMALLINT,
           rowNum         INT,
           cpaydesc       VARCHAR(50),
           nunits         NUMERIC(16, 4),
           nrate          NUMERIC(16, 4),
           npaid          NUMERIC(16, 2),
           cdedudesc      VARCHAR(40),
           ndedtrfamt     NUMERIC(16, 2),
           cemptax        VARCHAR(40),
           nemptaxamt     NUMERIC(16, 2),
           cemprtax       VARCHAR(200),
           nemprtaxamt    NUMERIC(16, 2),
           AM_cReportUser VARCHAR(50),
           AM_cCompany    VARCHAR(100),
           AM_cTitle      VARCHAR(50),
           paramStr       VARCHAR(255)
        )
		
      --  
      --  Employee summary
      --  
      INSERT #treport
      SELECT #tmpRegister.idClient,
             #tmpRegister.ideor_employee,
             crectype,
             caggregate,
             cjobno,
             cinvtrans,
             dinvoice,
             dinvworkstart,
             dinvworkend,
             ccompany,
             cjobname,
             cpono,
             cjobprod,
             cssn,
             cempno,
             cempname,
             cfedid,
             cempyco,
             caddr1,
             caddr2,
             ccity,
             cstate,
             czip,
             chomevenue,
             chomedept,
             cemppaytype,
             dHireDate,
             cmarry,
             cmarryst,
             nfallow,
             nsallow,
             #tmpCTab.rowNum,
             #tmpCTab.pay_type_code AS cpaydesc,
             #tmpCTab.pay_units AS nunits,
             #tmpCTab.pay_rate AS nrate,
             #tmpCTab.pay_amount AS npaid,
             #tmpCTab.ded_type_code AS cdedudesc,
             #tmpCTab.ded_amount AS ndedtrfamt,
             #tmpCTab.tax_ded_type_code AS cemptax,
             #tmpCTab.tax_ded_amount AS nemptaxamt,
             #tmpCTab.fr_type_code AS cemprtax,
             #tmpCTab.fr_amount AS nemprtaxamt,
             AM_cReportUser,
             AM_cCompany,
             AM_cTitle,
             paramStr
      FROM   #tmpRegister
             LEFT JOIN #tmpCTab ON #tmpRegister.idClient = #tmpCTab.idClient
                                   AND #tmpRegister.ideor_employee = #tmpCTab.ideor_employee

	  
      --  
      --  REPTOT (Report Totals)
      --  
      INSERT #treport
             (
			  idClient,
              ideor_employee,
              crectype,
              caggregate,
              rowNum,
              cpaydesc,
              nunits,
              nrate,
              npaid,
              cdedudesc,
              ndedtrfamt,
              cemptax,
              nemptaxamt,
              cemprtax,
             nemprtaxamt,
              AM_cReportUser,
              AM_cCompany,
              AM_cTitle,
              paramStr
			  )
      SELECT
			 MAX(#tmpRegister.idClient) AS idClient,
             MAX(#tmpCTab.ideor_employee) AS ideor_employee,
             'REPTOT' AS crectype,
             MAX(caggregate) AS caggregate,
             #tmpCTab.rowNum,
             MAX(#tmpCTab.pay_type_code) AS cpaydesc,
             MAX(#tmpCTab.pay_units) AS nunits,
             MAX(#tmpCTab.pay_rate) AS nrate,
             MAX(#tmpCTab.pay_amount) AS npaid,
             MAX(#tmpCTab.ded_type_code) AS cdedudesc,
             MAX(#tmpCTab.ded_amount) AS ndedtrfamt,
             MAX(#tmpCTab.tax_ded_type_code) AS cemptax,
             MAX(#tmpCTab.tax_ded_amount) AS nemptaxamt,
             MAX(#tmpCTab.fr_type_code) AS cemprtax,
             MAX(#tmpCTab.fr_amount) AS nemprtaxamt,
             MAX(AM_cReportUser) AS AM_cReportUser,
             MAX(AM_cCompany) AS AM_cCompany,
             MAX(AM_cTitle) AS AM_cTitle,
             MAX(paramStr) AS paramStr
      FROM   #tmpRegister
             INNER JOIN #tmpCTab ON #tmpRegister.idClient = #tmpCTab.idClient
                                    AND #tmpCTab.ideor_employee = 0
      GROUP  BY
        #tmpCTab.idClient,
        #tmpCTab.rowNum

	SELECT  idClient,      
		ideor_employee,
		crectype,      
		caggregate,   
		cjobno,        
		cinvtrans,     
		dinvoice,      
		dinvworkstart, 
		dinvworkend,   
		ccompany,      
		cjobname,     
		cpono,         
		cjobprod,      
		cssn,          
		cempno,       
		cempname,      
		cfedid,        
		cempyco,      
		caddr1,        
		caddr2,       
		ccity,       
		cstate,       
		czip,          
		chomevenue,    
		chomedept,     
		cemppaytype,   
		dHireDate,     
		cmarry,        
		cmarryst,      
		nfallow,       
		nsallow,       
		rowNum,        
		cpaydesc,      
		nunits,        
		nrate,         
		npaid,         
		cdedudesc,     
		ndedtrfamt,    
		cemptax,       
		nemptaxamt,    
		cemprtax,      
		nemprtaxamt,   
		AM_cReportUser,
		AM_cCompany,   
		AM_cTitle,    
		paramStr      

      FROM   #treport
      ORDER  BY
        caggregate,
        crectype,
        cempname,
        rowNum

      --  ------------------------------
      --  cleanup
      --  ------------------------------
      IF OBJECT_ID('tempdb..#tmpKey') IS NOT NULL
        DROP TABLE #tmpKey

      IF OBJECT_ID('tempdb..#tmpKey2') IS NOT NULL
        DROP TABLE #tmpKey2

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpKeys

      IF OBJECT_ID('tempdb..#tmpKeysEE') IS NOT NULL
        DROP TABLE #tmpKeysEE

      IF OBJECT_ID('tempdb..#tmpTx') IS NOT NULL
        DROP TABLE #tmpTx

      IF OBJECT_ID('tempdb..#tmpTx2') IS NOT NULL
        DROP TABLE #tmpTx2

      IF OBJECT_ID('tempdb..#tmpCTab') IS NOT NULL
        DROP TABLE #tmpCTab

      IF OBJECT_ID('tempdb..#tmpClientRptTotals') IS NOT NULL
        DROP TABLE #tmpClientRptTotals

      IF OBJECT_ID('tempdb..#tmpRegister') IS NOT NULL
        DROP TABLE #tmpRegister

      IF OBJECT_ID('tempdb..#tmpInvoice') IS NOT NULL
        DROP TABLE #tmpInvoice

      IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport

	  IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

	  IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id
END
















