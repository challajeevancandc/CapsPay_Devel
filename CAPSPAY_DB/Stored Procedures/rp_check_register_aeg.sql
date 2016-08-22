SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[rp_check_register_aeg] @P_Office            VARCHAR(50),
                                              @P_Client_Id       VARCHAR(MAX),
                                              @P_Project_Id      VARCHAR(MAX),
                                              @P_CPJob_From        VARCHAR(50),
                                              @P_CPJob_To          VARCHAR(50),
                                              @P_Job_From          VARCHAR(50),
                                              @P_Job_To            VARCHAR(50),
                                              @P_Invoice_Group_From VARCHAR(50),
                                              @P_Invoice_Group_To   VARCHAR(50),
                                              @P_Invoice_From      VARCHAR(50),
                                              @P_Invoice_To        VARCHAR(50),
                                              @P_Batch_From        VARCHAR(50),
                                              @P_Batch_To          VARCHAR(50),
                                              @P_SSN_From          VARCHAR(50),
                                              @P_SSN_To            VARCHAR(50),
                                              @P_Invoice_Date_From  VARCHAR(50),
                                              @P_Invoice_Date_To    VARCHAR(50),
                                              @P_Work_Date_From     VARCHAR(50),
                                              @P_Work_Date_To       VARCHAR(50),
                                              @P_Check_Date_From    VARCHAR(50),
                                              @P_Check_Date_To      VARCHAR(50),
                                              @P_Aggregate_By       VARCHAR(50),
                                              @P_Order_By           VARCHAR(50),
                                              @P_Print_Params       SMALLINT,
                                              @P_Eor               BIGINT,
                                              @P_User_Id            BIGINT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      -- --------------------------------------------------------------------------------
      -- Target DB:   CAPS_PAY_PAYROLL
      --
      -- Description: Returns payroll check register data for AEG clients
      --
      -- Params:      see above
      --
      -- Test:       
  /*
  		  rp_check_register_aeg 
  		NULL, -- pOffice           
  		NULL, -- pClient_from      
  		NULL, -- pClient_to        
  		NULL, -- pProject_from     
  		NULL, -- pProject_to       
  		NULL, -- pCPJob_from       
  		NULL, -- pCPJob_to         
  		NULL, -- pJob_from         
  		NULL, -- pJob_to           
  		NULL, -- pInvoiceGroup_from
  		NULL, -- pInvoiceGroup_to  
  		'1000498489', -- pInvoice_from  
  		'1000498489', -- pInvoice_to    
  		NULL, -- pBatch_from       
  		NULL, -- pBatch_to         
  		NULL, -- pSSN_from         
  		NULL, -- pSSN_to           
  		NULL, -- pInvoiceDate_from 
  		NULL, -- pInvoiceDate_to   
  		NULL, -- pWorkDate_from    
  		NULL, -- pWorkDate_to      
  		NULL, -- pCheckDate_from   
  		NULL, -- pCheckDate_to     
  		NULL, -- pAggregateBy      
  		NULL, -- pOrderBy          
  		1, -- pPrintParams  
  		1, -- peor          
  		6737 -- pUserId     
    */

      -- Development
      DECLARE @ParamStr VARCHAR(8000);
      DECLARE @Idoffice VARCHAR(8);
      DECLARE @SWGV_username VARCHAR(100);
      DECLARE @Eor VARCHAR(45);
      DECLARE @Logo_Path VARCHAR(200);
      DECLARE @ReportTitle VARCHAR(23);
      DECLARE @RowNumber VARCHAR(10);
      DECLARE @idPay_Sheet VARCHAR(10);
	  DECLARE @Sql VARCHAR(MAX); 

      IF isnull(CONVERT(VARCHAR, @P_Eor), '') = '' -- running from CR, not Application
        BEGIN
            SET @P_Office = NULL;
            SET @P_Client_Id = NULL;
            SET @P_Project_Id = NULL;
            SET @P_CPJob_From = NULL;
            SET @P_CPJob_To = NULL;
            SET @P_Job_From = NULL;
            SET @P_Job_To = NULL;
            SET @P_Invoice_Group_From = NULL;
            SET @P_Invoice_Group_To = NULL;
            SET @P_Invoice_From = '1000498489';
            SET @P_Invoice_To = '1000498489';
            SET @P_Batch_From = NULL;
            SET @P_Batch_To = NULL;
            SET @P_Invoice_Date_From = NULL;
            SET @P_Invoice_Date_To = NULL;
            SET @P_Work_Date_From = NULL;
            SET @P_Work_Date_To = NULL;
            SET @P_SSN_From = NULL;
            SET @P_SSN_To = NULL;
            SET @P_Aggregate_By = 'Invoice';
            SET @P_Eor = 1;
            SET @P_User_Id = 8;
            SET @P_Print_Params = 1;
        END;

      --  ---------------------------
      --  check parameters
      --  ---------------------------
      --  default to 'Invoice' ** hard-coded to Invoice in AM
      IF @P_Aggregate_By IS NULL
        SET @P_Aggregate_By = 'Invoice';

      --
      --  Parameter/criteria string
      --
      SET @ParamStr = '';

      --
      --  Variables/Temp tables 
      --
      SET @Idoffice = (SELECT Office_Id
                            FROM   CapsPay.Ax_Office
                            WHERE  Process_Center_Name = @P_Office
                                   AND Is_Deleted = 0);
      SET @SWGV_username = (SELECT concat(usr.first_Name, ' ', usr.last_name)
                            FROM   CapsPay.Sys_Security_User usr
                            WHERE  usr.Security_User_Id = @P_User_Id);
      SET @Eor = (SELECT corp_name
                       FROM   CapsPay.Aa_Eor
                       WHERE  Eor_Id = @P_Eor
                              AND Is_Deleted = 0);
      SET @Logo_Path = (SELECT isnull(logo_path, 'CAPSUniversalLogo.jpg')
                             FROM   CapsPay.Aa_Eor
                             WHERE  Eor_Id = @P_Eor
                                    AND Is_Deleted = 0);
      SET @ReportTitle = 'EMPLOYEE CHECK REGISTER';
      --  -----------------------------------
      --  temp tables and variables
      --  -----------------------------------
      SET @RowNumber = 1;
      SET @idPay_Sheet = 0;

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpKeys;

      IF OBJECT_ID('tempdb..#tmpTx') IS NOT NULL
        DROP TABLE #tmpTx;

      IF OBJECT_ID('tempdb..#tmpTx2') IS NOT NULL
        DROP TABLE #tmpTx2;

      IF OBJECT_ID('tempdb..#tmpCTab') IS NOT NULL
        DROP TABLE #tmpCTab;

      IF OBJECT_ID('tempdb..#tmpRegister') IS NOT NULL
        DROP TABLE #tmpRegister;

      IF OBJECT_ID('tempdb..#tmpPayments') IS NOT NULL
        DROP TABLE #tmpPayments;

      IF OBJECT_ID('tempdb..#tmpInvoice') IS NOT NULL
        DROP TABLE #tmpInvoice;

      IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport;

      IF OBJECT_ID('tempdb..#tmpChkSeq') IS NOT NULL
        DROP TABLE #tmpChkSeq;

      IF OBJECT_ID('tempdb..#tmpCTab') IS NOT NULL
        DROP TABLE #tmpCTab;

	  IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE tmp_client_id;

	  IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id;

	  -- --------------------------------------
	  -- Find Clients and projects
	  -- --------------------------------------
	  CREATE TABLE #tmp_client_id
	    (
	       client_id INT
	    )

	  SET @Sql='INSERT INTO #tmp_client_id Select '
	           + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

	  EXEC sp_executesql
	    @Sql

	  CREATE TABLE #tmp_project_id
	    (
	       project_id INT
	    )

	  SET @Sql='INSERT INTO #tmp_project_id Select '
	           + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

	  EXEC sp_executesql
	    @Sql

      CREATE TABLE #tmpCTab
        (
           idtable              BIGINT IDENTITY,
           idPay_sheet          BIGINT NOT NULL,
           rowNum               BIGINT,
           pay_type_code        VARCHAR(200),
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
           ded_type_code        VARCHAR(200),
           ded_cost_code        VARCHAR(100),
           ded_amount           DECIMAL(10, 2),
           tax_ded_type_code    VARCHAR(255),
           tax_ded_cost_code    VARCHAR(100),
           tax_ded_amount       DECIMAL(10, 2),
           fr_type_code         VARCHAR(255),
           fr_cost_code         VARCHAR(100),
           fr_amount            DECIMAL(10, 2),
           PRIMARY KEY( idtable )
        );

      CREATE TABLE #tmpTx
        (
           idtable              BIGINT IDENTITY,
           idInvoice_group      BIGINT,
           idPay_sheet          BIGINT,
           idPay_sheet_dummy    BIGINT,
           tx_type              VARCHAR(10),
           tx_order             BIGINT,
           rowNum               BIGINT NULL,
           tx_item              VARCHAR(255),
           work_state           VARCHAR(20),
           tx_units             DECIMAL(10, 4),
           tx_rate              DECIMAL(10, 4),
           sort_order           BIGINT,
           cost_code            VARCHAR(100),
           tx_amount            DECIMAL(10, 2),
           min_work_date        DATETIME,
           max_work_date        DATETIME,
           pay_taxable_gross    DECIMAL(10, 2),
           pay_nontaxable_gross DECIMAL(10, 2),
           pay_taxable_units    DECIMAL(10, 2),
           pay_nontaxable_units DECIMAL(10, 2),
           PRIMARY KEY( idtable )
        );

      --  -----------------------------------
      --  Grab the keys
      --  -----------------------------------
      SELECT inv_grp.Invoice_Group_Id,
             sheet.Pay_Sheet_id,
             CapsPay.fn_paysheet_days_worked(sheet.Pay_Sheet_id) AS work_days,
             COALESCE(MAX(sheet.pay_frequency), MAX(tcHeader.pay_freq)) AS pay_freq
      INTO   #tmpKeys
      FROM   CapsPay.Pr_Invoice_Group inv_grp
             INNER JOIN CapsPay.Pr_Invoice inv ON inv_grp.Invoice_Group_Id = inv.Invoice_Group_Id
                                          AND inv.Is_Deleted = 0
             INNER JOIN CapsPay.Pa_Batch batch ON inv.Invoice_Id = batch.Invoice_Id
                                          AND batch.Is_Deleted = 0
             INNER JOIN CapsPay.Pr_Invoice inv2 ON inv_grp.Invoice_Group_Id = inv2.Invoice_Group_Id
                                           AND inv2.Is_Deleted = 0
             INNER JOIN CapsPay.Pa_Batch batch2 ON inv2.Invoice_Id = batch2.Invoice_Id
                                           AND batch2.Is_Deleted = 0
             INNER JOIN CapsPay.Ps_Pay_Sheet sheet ON sheet.Invoice_Group_Id = inv_grp.Invoice_Group_Id
                                              AND sheet.Is_Deleted= 0
             INNER JOIN CapsPay.Tc_Timecard_Header tcHeader ON sheet.Pay_Sheet_Id = tcHeader.Pay_Sheet_Id
                                                       AND tcHeader.Is_Deleted = 0
             INNER JOIN CapsPay.Cl_Project proj ON inv_grp.Project_Id = proj.Project_Id
             INNER JOIN CapsPay.Cl_Client cli ON inv_grp.Client_Id = cli.Client_Id
             INNER JOIN CapsPay.Eo_Eor_Employee eor_emp ON sheet.Eor_Employee_Id = eor_emp.Eor_Employee_Id
			 INNER JOIN CapsPay.Eo_Eor_Employee_Master mast		on eor_emp.Eor_Employee_Master_Id = mast.Eor_Employee_Master_Id
             LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd ON proj.Client_Prod_Job_Num_Id = cliProd.Client_Prod_Job_Num_Id
                                                         AND cliProd.Is_Deleted = 0
      WHERE  inv_grp.Eor_Id = @P_Eor
             AND (@P_Invoice_Group_From IS NULL
                   OR (inv_grp.Invoice_Group_Id >= @P_Invoice_Group_From
                       AND inv_grp.Invoice_Group_Id <= @P_Invoice_Group_To))
             AND (@P_Office IS NULL
                   OR (batch.Office_Id = @Idoffice))
             AND (@P_Invoice_From IS NULL
                   OR (inv.invoice_num >= @P_Invoice_From
                       AND inv.invoice_num <= @P_Invoice_To))
             AND (@P_Batch_From IS NULL
                   OR (batch.Batch_Id >= @P_Batch_From
                       AND batch.Batch_Id <= @P_Batch_To))
             AND (@P_SSN_From IS NULL
                   OR (mast.SSN >= @P_SSN_From
                       AND mast.SSN <= @P_SSN_To))
             AND (@P_Client_Id IS NULL
                                   OR (cli.client_id IN (SELECT *
                                                       FROM   #tmp_client_id)))
                             AND (@P_Project_Id IS NULL
                                  OR (Proj.project_id IN (SELECT *
                                                          FROM   #tmp_project_id)))
             AND (@P_CPJob_From IS NULL
                   OR (cliProd.prod_job_num >= @P_CPJob_From
                       AND cliProd.prod_job_num <= @P_CPJob_To))
             AND (@P_Job_From IS NULL
                   OR (proj.job_number >= @P_Job_From
                       AND proj.job_number <= @P_Job_To))
             AND (@P_Invoice_Date_From IS NULL
                   OR (inv_grp.pay_date >= @P_Invoice_Date_From
                       AND inv_grp.pay_date <= @P_Invoice_Date_To))
             AND (@P_Work_Date_From IS NULL
                   OR (tcHeader.Start_Of_Week >= @P_Work_Date_From
                       AND tcHeader.Start_Of_Week <= @P_Work_Date_To))
             AND (@P_Check_Date_From IS NULL
                   OR (sheet.pay_date >= @P_Check_Date_From
                       AND sheet.pay_date <= @P_Check_Date_To))
             AND inv_grp.Is_Deleted = 0
      GROUP  BY
        inv_grp.Invoice_Group_Id,
        sheet.Pay_Sheet_Id;

      --  --------------------------------------------------------
      --  Transaction Detail
      --  --------------------------------------------------------
      --  -------------------------------
      --  Gross pay
      --  -------------------------------
      INSERT INTO #tmpTx
                  (idInvoice_group,
                   idPay_sheet,
                   tx_type,
                   tx_item,
                   work_state,
                   tx_units,
                   tx_rate,
                   sort_order,
                   cost_code,
                   tx_amount,
                   min_work_date,
                   max_work_date,
                   pay_taxable_gross,
                   pay_nontaxable_gross,
                   pay_taxable_units,
                   pay_nontaxable_units)
      SELECT Invoice_Group_Id,
             Pay_Sheet_Id,
             'PAY' AS tx_type,
             description AS tx_item,
             MAX(work_state) as work_state,
             SUM(pay_units) AS tx_units,
             calc_rate AS tx_rate,
             MAX(sort_order),
             '' AS cost_code,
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
                   WHEN isnull(is_taxable, 1) = 0 THEN
                     pay_units
                   ELSE
                     0
                 END) AS pay_nontaxable_units
      FROM   
			(SELECT	#tmpKeys.Invoice_Group_Id,
					#tmpKeys.Pay_Sheet_Id,
					payType.is_Taxable,
					tcgross.G_Calc_Pay_Rate as calc_rate,
					tcGross.g_hours as pay_units,
					tcgross.G_Gross as pay_amount,
					tcgross.Work_Start_Date,
					tcgross.Work_End_Date,
					tcgross.Work_State,
					payType.Description,
					paytype.Sort_Order		
		FROM #tmpKeys
             INNER JOIN CapsPay.Tc_Timecard_Header tcHed on #tmpKeys.Pay_Sheet_Id = tcHed.Pay_Sheet_Id
														and tcHed.Is_Deleted = 0
			 INNER JOIN CapsPay.Tc_Timecard_Gross tcGross	on tcHed.Timecard_Header_Id = tcGross.Timecard_Header_Id
															and tcGross.Is_Deleted = 0
             LEFT JOIN CapsPay.Pr_Pay_Type payType			on tcGross.Pay_Type_Id = payType.Pay_Type_Id
		UNION ALL
			SELECT	#tmpKeys.Invoice_Group_Id,
					#tmpKeys.Pay_Sheet_Id,
					payType.is_Taxable,
					expense.expense_rate as calc_rate,
					'1' as pay_units,
					expense.Expense_Amount as pay_amount,
					expense.Expense_date AS Work_Start_Date,
					expense.Expense_Date  AS Work_End_Date,
					'' AS Work_State,
					payType.Description,
					paytype.Sort_Order		
		FROM #tmpKeys
             INNER JOIN CapsPay.Tc_Timecard_Header tcHed on #tmpKeys.Pay_Sheet_Id = tcHed.Pay_Sheet_Id
														and tcHed.Is_Deleted = 0
			 INNER JOIN CapsPay.Tc_Expense expense	on tcHed.Timecard_Header_Id = expense.Timecard_Header_Id
															and expense.Is_Deleted = 0
             LEFT JOIN CapsPay.Pr_Pay_Type payType			on expense.Pay_Type_Id = payType.Pay_Type_Id
		UNION ALL
			SELECT	#tmpKeys.Invoice_Group_Id,
					#tmpKeys.Pay_Sheet_Id,
					payType.is_Taxable,
					other.Other_Pay_Rate as calc_rate,
					'1' as pay_units,
					other.Other_Pay_Total_Gross as pay_amount,
					other.Other_Pay_Date AS Work_Start_Date,
					other.Other_Pay_Date  AS Work_End_Date,
					'' AS Work_State,
					payType.Description,
					paytype.Sort_Order		
		FROM #tmpKeys
             INNER JOIN CapsPay.Tc_Timecard_Header tcHed on #tmpKeys.Pay_Sheet_Id = tcHed.Pay_Sheet_Id
														and tcHed.Is_Deleted = 0
			 INNER JOIN CapsPay.Tc_Other_Pay other	on tcHed.Timecard_Header_Id = other.Timecard_Header_Id
															and other.Is_Deleted = 0
             LEFT JOIN CapsPay.Pr_Pay_Type payType			on other.Pay_Type_Id = payType.Pay_Type_Id)zz
      GROUP  BY
			Invoice_Group_Id,
             Pay_Sheet_Id,
             description,
             work_state,
             calc_rate;

      --  -------------------------------
      --  Employee Deductions
      --  -------------------------------
      --  
      --  Deductions - employee tax
      --  
      INSERT INTO #tmpTx
                  (idInvoice_group,
                   idPay_sheet,
                   tx_type,
                   tx_item,
                   sort_order,
                   tx_amount)
      SELECT #tmpKeys.Invoice_Group_Id,
             #tmpKeys.Pay_Sheet_Id,
             'DEDTAX',
             CASE
               WHEN isnull((emp_tax.state), '') != '' THEN
                 concat(taxType.description, ' - ', emp_tax.state)
               ELSE
                 taxType.description
             END AS tx_item,
             taxType.sort_order,
             SUM(isnull(emp_tax.amount, 0))
      FROM   #tmpKeys
			 INNER JOIN CapsPay.Tc_Timecard_Header tcHed	on #tmpKeys.Pay_Sheet_Id = tcHed.Pay_Sheet_Id
             INNER JOIN CapsPay.Ps_Eor_Tax emp_tax ON tcHed.Timecard_Header_Id = emp_tax.Timecard_Header_Id
                                              AND emp_tax.is_employee_tax = 1
                                              AND emp_tax.Is_Deleted = 0
             INNER JOIN CapsPay.Pr_Tax_Type taxType ON emp_tax.Tax_Type_Id = taxType.Tax_Type_Id
      GROUP  BY
        #tmpKeys.Pay_Sheet_Id,
        CASE
          WHEN isnull((emp_tax.state), '') != '' THEN
            concat(taxType.description, ' - ', emp_tax.state)
          ELSE
            taxType.description
        END,
        #tmpKeys.Invoice_Group_Id,
        taxType.sort_order;

      --  
      --  Deductions - regular
      --
      INSERT INTO #tmpTx
                  (idInvoice_group,
                   idPay_sheet,
                   tx_type,
                   tx_item,
                   sort_order,
                   tx_amount)
      SELECT MAX(#tmpKeys.Invoice_Group_Id),
             #tmpKeys.Pay_Sheet_Id,
             'DED',
             ded_type.description,
             20000,
             SUM(isnull(ded.amount, 0))
      FROM   #tmpKeys
             INNER JOIN CapsPay.Tc_Timecard_Header tcHeader ON #tmpKeys.Pay_Sheet_Id = tcHeader.Pay_Sheet_Id
                                                       AND tcHeader.Is_Deleted = 0
             INNER JOIN CapsPay.Tc_Timecard_Deduction ded ON tcHeader.Timecard_Header_Id = ded.Timecard_Header_Id
                                                     AND ded.Is_Deleted = 0
                                                     AND ded.is_not_taken = 0
             INNER JOIN CapsPay.Pr_Deduction_Type ded_type ON ded.Deduction_Type_Id = ded_type.Deduction_Type_Id
      GROUP  BY
        #tmpKeys.Pay_Sheet_Id,
        ded_type.description;

      --  
      --  Deductions - garnishments
      --
      INSERT INTO #tmpTx
                  (idInvoice_group,
                   idPay_sheet,
                   tx_type,
                   tx_item,
                   sort_order,
                   tx_amount)
      SELECT #tmpKeys.Invoice_Group_Id,
             #tmpKeys.Pay_Sheet_Id,
             'DED' AS tx_type,
             concat(gType.garnishment_type, isnull(CONVERT(VARCHAR, ' - ' + COALESCE(CASE WHEN MAX(eo_garn.case_identifier) = '' THEN NULL ELSE MAX(eo_garn.case_identifier) END, CASE WHEN
                                                                      MAX(eo_garn.order_identifier) = '' THEN NULL ELSE
                                                                                                              MAX(eo_garn.order_identifier)
                                                                                                              END, CASE WHEN MAX(eo_garn.identifier) = '' THEN NULL ELSE MAX(eo_garn.identifier) END)),
                                              ''
                                              ))
             AS
             garnishment_type,
             30000 AS sort_order,
             SUM(isnull(garn.amount, 0)) AS tx_amount
      FROM   #tmpKeys
             INNER JOIN CapsPay.Ps_Deduction garn ON #tmpKeys.Pay_Sheet_Id = garn.Pay_Sheet_Id
                                             AND garn.Is_Deleted = 0
             INNER JOIN CapsPay.Eo_Eor_Employee_Garnishment eo_garn ON garn.Eor_Employee_Garnishment_Id = eo_garn.Eor_Employee_Garnishment_Id
			 INNER JOIN CapsPay.Pr_Garnishment_Type gType on eo_garn.Garnishment_Type_Id = gType.Garnishment_Type_Id
      GROUP  BY
		#tmpKeys.Invoice_Group_Id,
        #tmpKeys.Pay_Sheet_Id,
        gType.garnishment_type;

      --  
      --  Deductions - trusts
      --
      INSERT INTO #tmpTx
                  (idInvoice_group,
                   idPay_sheet,
                   tx_type,
                   tx_item,
                   sort_order,
                   tx_amount)
      SELECT #tmpKeys.Invoice_Group_Id,
             #tmpKeys.Pay_Sheet_Id,
             'DED' AS tx_type,
             COALESCE(vendor.vendor_name, 'Trust Fund'),
             400000 AS sort_order,
             SUM(isnull(trust.amount, 0)) AS tx_amount
      FROM   #tmpKeys
             INNER JOIN CapsPay.Ps_Deduction trust ON #tmpKeys.Pay_Sheet_Id = trust.Pay_Sheet_Id
                                              AND trust.Is_Deleted = 0
             INNER JOIN CapsPay.Eo_Eor_Employee_Minor_Trust_Fund eo_trust ON trust.Eor_Employee_Minor_Trust_Fund_Id = eo_trust.Eor_Employee_Minor_Trust_Fund_Id
             LEFT JOIN CapsPay.Pr_Vendor vendor ON eo_trust.Pr_Vendor_Id = vendor.Pr_Vendor_Id
      GROUP  BY
		#tmpKeys.Invoice_Group_Id,
        #tmpKeys.Pay_Sheet_Id,
        vendor.vendor_name;

      -- -------------------------------------
      --  Employer fringes
      -- ------------------------------------
      -- 
      --  Non-wage compensation
      -- 
      INSERT INTO #tmpTx
                  (idInvoice_group,
                   idPay_sheet,
                   tx_type,
                   tx_item,
                   sort_order,
                   cost_code,
                   tx_amount)
      SELECT #tmpKeys.Invoice_Group_Id,
             #tmpKeys.Pay_Sheet_Id,
             'FR',
             CASE
               WHEN isnull(CONVERT(VARCHAR, billing.work_state), '') != '' THEN
                 concat(dedType.description, ' - ', billing.work_state)
               ELSE
                 dedType.description
             END AS tx_item,
             1 AS sort_order,
             '' AS cost_code,
             SUM(isnull(billing.amount, 0))
      FROM   #tmpKeys
             INNER JOIN CapsPay.Tc_Timecard_Header tcHeader ON #tmpKeys.Pay_Sheet_Id = tcHeader.Pay_Sheet_Id
                                                       AND tcHeader.Is_Deleted = 0
             INNER JOIN CapsPay.Tc_Timecard_Billing_Deduction billing ON tcHeader.Timecard_Header_Id = billing.Timecard_Header_Id
                                                       AND billing.Is_Deleted = 0
             INNER JOIN Capspay.Pr_Deduction_Type dedType ON billing.Deduction_Type_Id = dedType.Deduction_Type_Id
      GROUP  BY
		#tmpKeys.Invoice_Group_Id,
        #tmpKeys.Pay_Sheet_Id,
        CASE
          WHEN isnull(CONVERT(VARCHAR, billing.work_state), '') != '' THEN
            concat(dedType.description, ' - ', billing.work_state)
          ELSE
            dedType.description
        END;

      --
      --  Taxes
      --
      INSERT INTO #tmpTx
                  (idInvoice_group,
                   idPay_sheet,
                   tx_type,
                   tx_item,
                   sort_order,
                   cost_code,
                   tx_amount)
      SELECT #tmpKeys.Invoice_Group_Id,
             #tmpKeys.Pay_Sheet_Id,
             'FR',
             CASE
               WHEN isnull(CONVERT(VARCHAR, billing.work_state), '') != '' THEN
                 concat(taxType.description, ' - ', billing.work_state)
               ELSE
                 taxType.description
             END AS tx_item,
             taxType.sort_order,
             '' AS cost_code,
             SUM(isnull(billing.amount, 0))
      FROM   #tmpKeys
             INNER JOIN CapsPay.Tc_Timecard_Header tcHeader ON #tmpKeys.Pay_Sheet_Id = tcHeader.Pay_Sheet_Id
                                                       AND tcHeader.Is_Deleted = 0
             INNER JOIN CapsPay.Tc_Timecard_Billing_Tax billing ON tcHeader.Timecard_Header_Id = billing.Timecard_Header_Id
                                                       AND billing.Is_Deleted = 0
             INNER JOIN CapsPay.Pr_Tax_Type taxType ON billing.Tax_Type_Id = taxType.Tax_Type_Id
                                               AND taxType.is_employer = 1
      GROUP  BY
		#tmpKeys.Invoice_Group_Id,
        #tmpKeys.Pay_Sheet_Id,
        taxType.sort_order,
        CASE
          WHEN isnull(CONVERT(VARCHAR, billing.work_state), '') != '' THEN
            concat(taxType.description, ' - ', billing.work_state)
          ELSE
            taxType.description
        END;


      -- 
      --  Union Fringes
      --
      INSERT INTO #tmpTx
                  (idInvoice_group,
                   idPay_sheet,
                   tx_type,
                   tx_item,
                   sort_order,
                   cost_code,
                   tx_amount)
      SELECT #tmpKeys.Invoice_Group_Id,
             #tmpKeys.Pay_Sheet_Id,
             'FR',
             isnull(CONVERT(VARCHAR, frType.fringe_sub_type), ''),
             MAX(frType.print_order),
             '' AS cost_code,
             SUM(isnull(billing.fringe_amount, 0))
      FROM   #tmpKeys
             INNER JOIN CapsPay.Tc_Timecard_Header tcHeader ON #tmpKeys.Pay_Sheet_Id = tcHeader.Pay_Sheet_Id
                                                       AND tcHeader.Is_Deleted = 0
             INNER JOIN CapsPay.Tc_Fringe billing ON tcHeader.Timecard_Header_Id = billing.Timecard_Header_Id
                                             AND billing.Is_Deleted = 0
             INNER JOIN CapsPay.Fr_Fringe_Line frLine ON billing.Fr_Fringe_Line_Id = frLine.Fr_Fringe_Line_Id
                                                 AND frLine.Is_Bill_To_Client = 1
             INNER JOIN CapsPay.Fr_Fringe_Type frType ON frLine.Fr_Fringe_Type_Id = frType.Fr_Fringe_Type_Id
      WHERE  frType.is_holiday = 0
             AND frType.is_vacation = 0
      GROUP  BY
		#tmpKeys.Invoice_Group_Id,
        #tmpKeys.Pay_Sheet_Id,
        isnull(CONVERT(VARCHAR, frType.fringe_sub_type), '');

      --
      --  Fees
      --
      INSERT INTO #tmpTx
                  (idInvoice_group,
                   idPay_sheet,
                   tx_type,
                   tx_item,
                   sort_order,
                   cost_code,
                   tx_amount)
      SELECT #tmpKeys.Invoice_Group_Id,
             #tmpKeys.Pay_Sheet_Id,
             'FR',
             CASE
               WHEN isnull(CONVERT(VARCHAR, billing.work_state), '') != '' THEN
                 concat(billing.description, ' - ', billing.work_state)
               ELSE
                 billing.description
             END AS tx_item,
             9999,
             '' AS cost_code,
             SUM(isnull(billing.amount, 0))
      FROM   #tmpKeys
             INNER JOIN CapsPay.Tc_Timecard_Header tcHeader ON #tmpKeys.Pay_Sheet_Id = tcHeader.Pay_Sheet_Id
                                                       AND tcHeader.Is_Deleted = 0
             INNER JOIN CapsPay.Tc_Timecard_Billing_Fee billing ON tcHeader.Timecard_Header_Id = billing.Timecard_Header_Id
                                                       AND billing.Is_Deleted = 0
      GROUP  BY
		#tmpKeys.Invoice_Group_Id,
        #tmpKeys.Pay_Sheet_Id,
        CASE
          WHEN isnull(CONVERT(VARCHAR, billing.work_state), '') != '' THEN
            concat(billing.description, ' - ', billing.work_state)
          ELSE
            billing.description
        END;

      --
      --  WC
      --
      INSERT INTO #tmpTx
                  (idInvoice_group,
                   idPay_sheet,
                   tx_type,
                   tx_item,
                   sort_order,
                   cost_code,
                   tx_amount)
      SELECT #tmpKeys.Invoice_Group_Id,
             #tmpKeys.Pay_Sheet_Id,
             'FR',
             CASE
               WHEN isnull(CONVERT(VARCHAR, billing.work_state), '') != '' THEN
                 concat(billing.description, ' - ', billing.work_state)
               ELSE
                 billing.description
             END AS tx_item,
             9999,
             '' AS cost_code,
             SUM(isnull(billing.amount, 0))
      FROM   #tmpKeys
             INNER JOIN CapsPay.Tc_Timecard_Header tcHeader ON #tmpKeys.Pay_Sheet_Id = tcHeader.Pay_Sheet_Id
                                                       AND tcHeader.Is_Deleted = 0
             INNER JOIN CapsPay.Tc_Timecard_Billing_Workers_Comp billing ON tcHeader.Timecard_Header_Id = billing.Timecard_Header_Id
                                                       AND billing.Is_Deleted = 0
      GROUP  BY
		#tmpKeys.Invoice_Group_Id,
        #tmpKeys.Pay_Sheet_Id,
        CASE
          WHEN isnull(CONVERT(VARCHAR, billing.work_state), '') != '' THEN
            concat(billing.description, ' - ', billing.work_state)
          ELSE
            billing.description
        END;


      --
      --  Invoice work dates
      --
      SELECT idInvoice_group,
             MIN(min_work_date) AS inv_min_work_date,
             MAX(max_work_date) AS inv_max_work_date
      INTO   #tmpInvoice
      FROM   #tmpTx
      GROUP  BY
        idInvoice_group;


      --  ------------------------------
      --  cross-tab
      --  -----------------------------  
      --  remove rows with 0 amount
      DELETE FROM #tmpTx
      WHERE  tx_amount = 0;


      UPDATE #tmpTx
      SET    rowNum = t2.rowNumber
      FROM   #tmpTx t1
             INNER JOIN(SELECT row_number()
                                 OVER(
                                   PARTITION BY idPay_sheet, tx_type
                                   ORDER BY idtable) rowNumber,
                               idPay_sheet,
                               tx_type,
                               idtable
                        FROM   #tmpTx) t2 ON t1.idPay_sheet = t2.idPay_sheet
                                             AND t1.tx_type = t2.tx_type
                                             AND t1.idtable = t2.idtable;

      SELECT *
      INTO   #tmpTx2
      FROM   #tmpTx;

      --
      --  create cross-tab result set (Pay, Ded, Tax and Billing items side-by-side)
      --
      INSERT INTO #tmpCTab
                  (idPay_sheet,
                   rowNum)
      SELECT t1.idPay_sheet,
             COALESCE(t1.rowNum, t2.rowNum) AS sequence
      FROM   #tmpTx t1
             LEFT JOIN #tmpTx2 t2 ON t1.idPay_sheet = t2.idPay_sheet
                                     AND t1.rowNum = t2.rowNum
      GROUP  BY
        t1.idPay_sheet,
        COALESCE(t1.rowNum, t2.rowNum);

      UPDATE #tmpCTab
      SET    pay_type_code = t1.tx_item,
             pay_work_state = t1.work_state,
             pay_cost_code = t1.cost_code,
             pay_units = t1.tx_units,
             pay_rate = t1.tx_rate,
             pay_amount = t1.tx_amount,
             pay_taxable_gross = t1.pay_taxable_gross,
             pay_nontaxable_gross = t1.pay_nontaxable_gross,
             pay_taxable_units = t1.pay_taxable_units,
             pay_nontaxable_units = t1.pay_nontaxable_units
      FROM   #tmpCTab tr,
             #tmpTx t1
      WHERE  tr.idPay_sheet = t1.idPay_sheet
             AND tr.rowNum = t1.rowNum
             AND t1.tx_type = 'PAY';

      UPDATE #tmpCTab
      SET    DED_TYPE_CODE = T1.TX_ITEM,
             DED_COST_CODE = T1.COST_CODE,
             DED_AMOUNT = T1.TX_AMOUNT
      FROM   #tmpCTab TR,
             #tmpTx T1
      WHERE  TR.IDPAY_SHEET = T1.IDPAY_SHEET
             AND tr.rowNum = t1.rowNum
             AND T1.TX_TYPE = 'DED';

      UPDATE #tmpCTab
      SET    TAX_DED_TYPE_CODE = T1.TX_ITEM,
             TAX_DED_COST_CODE = T1.COST_CODE,
             TAX_DED_AMOUNT = T1.TX_AMOUNT
      FROM   #tmpCTab TR,
             #tmpTx T1
      WHERE  TR.IDPAY_SHEET = T1.IDPAY_SHEET
             AND TR.ROWNUM = T1.ROWNUM
             AND T1.TX_TYPE = 'DEDTAX';

      UPDATE #tmpCTab
      SET    FR_TYPE_CODE = T1.TX_ITEM,
             FR_COST_CODE = T1.COST_CODE,
             FR_AMOUNT = T1.TX_AMOUNT
      FROM   #tmpCTab TR,
             #tmpTx T1
      WHERE  TR.IDPAY_SHEET = T1.IDPAY_SHEET
             AND TR.ROWNUM = T1.ROWNUM
             AND T1.TX_TYPE = 'FR';

      --  ---------------------------------
      --  pay sheet header data
      --  ---------------------------------
      --  first payment for each pay_sheet
      SELECT #tmpKeys.Pay_Sheet_Id AS idpay_sheet,
             MIN(isnull(payment_number, 1)) AS payment_number
      INTO   #tmpChkSeq
      FROM   #tmpKeys
             INNER JOIN CapsPay.Ps_Payment payment ON #tmpKeys.Pay_Sheet_Id = payment.Pay_Sheet_Id
                                              AND payment.Is_Deleted = 0
      GROUP  BY
        #tmpKeys.Pay_Sheet_Id;

      SELECT sheet.Pay_Sheet_Id,
             CASE
               WHEN isnull(@P_Aggregate_By, 'Invoice') = 'Invoice' THEN
                 CAST(MAX(inv_grp.Invoice_Group_Id) AS CHAR)
               WHEN @P_Aggregate_By = 'Job' THEN
                 MAX(proj.job_number)
               WHEN @P_Aggregate_By = 'Employee' THEN
                 MAX(mast.ssn)
               ELSE
                 CAST(MAX(inv_grp.Invoice_Group_Id) AS CHAR)
             END AS aggregate_by,
             'detail' AS crectype,
             STUFF((SELECT DISTINCT
                           concat(',', inv1.invoice_num)
                    FROM   CapsPay.Pr_Invoice inv1
                    WHERE  MAX(inv_grp.Invoice_Group_Id) = inv1.Invoice_Group_Id
                           AND inv1.Is_Deleted = 0
                    ORDER  BY
                     concat(',', inv1.invoice_num)
                    FOR XML PATH( '' )), 1, 1, '') AS caggregate,
             MAX(proj.job_number) AS cjobno,
             STUFF((SELECT DISTINCT
                           concat(',', batch1.Batch_Id)
                    FROM   CapsPay.Pa_Batch batch1
                    WHERE  MAX(inv.Invoice_Id) = batch1.Invoice_Id
                           AND batch1.Is_Deleted = 0
                    ORDER  BY
                     concat(',', batch1.Batch_Id)
                    FOR XML PATH( '' )), 1, 1, '') AS cinvtrans,
             MAX(inv_grp.pay_date) AS dinvoice,
             MIN(inv_min_work_date) AS dinvworkstart,
             MAX(inv_max_work_date) AS dinvworkend,
             CASE
               WHEN isnull((MAX(clAddr.production_company)), '') != '' THEN
                 MAX(clAddr.production_company)
               ELSE
                 MAX(cli.client_name)
             END AS ccompany,
             MAX(proj.proj_name) AS cjobname,
             CASE
               WHEN(@P_Aggregate_By = 'Invoice'
                     OR @P_Aggregate_By = 'Job') THEN
                 MAX(cliProd.prod_job_num)
               ELSE
                 ''
             END AS cpono,
             CASE
               WHEN(@P_Aggregate_By = 'Invoice'
                     OR @P_Aggregate_By = 'Job') THEN
                 MAX(cliProd.description)
               ELSE
                 ''
             END AS cjobprod,
             MAX(mast.SSN) AS cssn,
             MAX(mast.SSN) AS cempno,
             concat(isnull(concat(MAX(mast.Last_Name), ', '), ''), isnull(MAX(mast.first_name), ''), (isnull(concat(' ', MAX(mast.middle_initial)), ''))) AS cempname,
             isnull(CONVERT(VARCHAR, MAX(loan_out.fed_id)), '') AS cfedid,
             MAX(loan_out.corp_name) AS cempyco,
             STUFF((SELECT DISTINCT
                           concat(',', unionlocal1.union_id)
                    FROM   CapsPay.Ax_Union_Local unionlocal1
                    WHERE  MAX(tcHed.Union_Local_Id) = unionlocal1.Union_Local_Id
                           AND unionlocal1.Is_Deleted = 0
                    FOR XML PATH( '' )), 1, 1, '') AS cunionno,
             REPLACE(STUFF((SELECT DISTINCT
                                   concat(',', ultable.description)
                            FROM   CapsPay.Ax_Union_Local ultable
                            WHERE  ultable.Union_Local_Id = MAX(unionlocal.Union_Local_Id)
                                   AND ultable.Is_Deleted = 0
                            FOR XML PATH( '' )), 1, 1, ''), '&amp;', '&') AS cunionname,
             MIN(pcGross.work_start_date) AS dworkstart,
             MAX(pcGross.work_end_date) AS dworkend,
             CASE
               WHEN(@P_Aggregate_By = 'Invoice'
                     OR @P_Aggregate_By = 'Job') THEN
                 MAX(cliProd.prod_job_num)
               ELSE
                 ''
             END AS ccustprdno,
             CASE
               WHEN(@P_Aggregate_By = 'Invoice'
                     OR @P_Aggregate_By = 'Job') THEN
                 MAX(cliProd.description)
               ELSE
                 ''
             END AS cprddesc,
             concat(isnull(CONVERT(VARCHAR, MAX(eor_emp_addr.Addr_Line_1)), ''), (CASE
                                                                                  WHEN(isnull(MAX(eor_emp_addr.Addr_Line_2), '') = '') THEN
                                                                                    ', '
                                                                                  ELSE
                                                                                    concat(' ', MAX(eor_emp_addr.Addr_Line_2), ', ')
                                                                                END), isnull(MAX(eor_emp_addr.city), ''), ', ', isnull(MAX(eor_emp_addr.state), ''), ' ',
             isnull(MAX(eor_emp_addr.zip), ''),
             ' ', (
             CASE
             WHEN(isnull(MAX(eor_emp_addr.country), 'US') = 'US') THEN
               ''
             ELSE
               MAX(eor_emp_addr.country)
             END)) AS caddr1,
             '' AS caddr2,
             '' AS ccity,
             '' AS cstate,
             '' AS czip,
             MAX(mast.home_venue) AS chomevenue,
             MAX(mast.home_department) AS chomedept,
             '' AS cemppaytype,
             MAX(eor_emp.Eor_Hire_Date) AS dHireDate,
             MAX(w4lu.description) AS cmarry,
             isnull(CONVERT(VARCHAR, CapsPay.fn_w4_state_tax_info(MAX(eor_emp.Eor_Employee_Id), MAX(eor_emp_addr.state), MAX(eor_emp_addr.effective_date))), '') AS cmarryst,
             MAX(w4_fed.num_allowances) AS nfallow,
             0 AS nsallow,
             REPLACE(STUFF((SELECT DISTINCT
                                   concat(',', concat(hg.occ_code, '-', hg.description))
                            FROM   #tmpKeys keys
                                   INNER JOIN CapsPay.Ps_Pay_Sheet sheet2 ON keys.Pay_Sheet_Id = sheet2.Pay_Sheet_Id
                                                                     AND sheet2.Is_Deleted = 0
                                   INNER JOIN CapsPay.Pr_Invoice_Group inv_grp2 ON sheet2.Invoice_Group_Id = inv_grp2.Invoice_Group_Id
                                                                           AND inv_grp2.Is_Deleted = 0
                                   INNER JOIN Capspay.Pr_Invoice inv2 ON inv_grp2.Invoice_Group_Id = inv2.Invoice_Group_Id
                                                                 AND inv2.Is_Deleted = 0
                                   INNER JOIN CapsPay.Pa_Batch batch2 ON inv2.Invoice_Id = batch2.Invoice_Id
                                                                 AND batch2.Is_Deleted = 0
                                   INNER JOIN CapsPay.Cl_Project proj2 ON inv_grp2.Project_Id = proj2.Project_Id
                                   INNER JOIN CapsPay.Cl_Client cli2 ON inv_grp2.Client_Id = cli2.Client_Id
								   INNER JOIN CapsPay.Tc_Timecard_Header tcHed	on batch2.batch_id = tcHed.Batch_Id
																AND tcHed.Is_Deleted = 0
                                   INNER JOIN CapsPay.Tc_Timecard_Gross pcGross2 ON tcHed.Timecard_Header_Id = pcGross2.Timecard_Header_Id
                                                                            AND pcGross2.Is_Deleted = 0
								   INNER JOIN CapsPay.Hg_Schedule_Occupation hg on pcGross2.Schedule_Occupation_Id = hg.Schedule_Occupation_Id
                            WHERE  sheet.Pay_Sheet_Id = sheet2.Pay_Sheet_Id
                            FOR XML PATH( '' )), 1, 1, ''), '&amp;', '&') AS cperfdesc,
             MAX(#tmpKeys.pay_freq) AS cpayperiod,
             STUFF((SELECT DISTINCT
                           concat(',', tcGross.work_state)
                    FROM   CapsPay.Tc_Timecard_Header tcHed 
					INNER JOIN CapsPay.Tc_timecard_Gross tcGross on tched.Timecard_Header_Id = tcGross.Timecard_Header_Id
																	and tcGross.Is_Deleted = 0
                    WHERE  MAX(sheet.Pay_Sheet_Id) = tcHed.Pay_Sheet_Id
                           AND tcHed.Is_Deleted = 0
                    FOR XML PATH( '' )), 1, 1, '') AS cworkstate,
             CAST('' AS CHAR(40)) AS cchkno,
             sheet.Pay_Sheet_Id AS ctrsno,
             '' AS cbankno,
             MAX(sheet.pay_date) AS dcheck,
             CAST(0 AS DECIMAL(20, 2)) AS nchkamt,
             CAST(0 AS DECIMAL(20, 2)) AS nepamt,
             CAST(0 AS BIGINT) AS payment_number,
             CAST('' AS CHAR(1)) AS payment_type,
             CAST('' AS CHAR(1)) AS check_status,
             MAX(#tmpKeys.work_days) AS cdatestr,
             isnull(MAX(CAST(eor_emp.is_pay_to_agent as SMALLINT)), 0) AS lpayagent,
             MAX(agent.agent_num) AS cagentno,
             MAX(agent.agent_name) AS agent_name,
             concat(isnull(MAX(agent.Addr_Line_1), ''), (CASE
                                                        WHEN(isnull(MAX(agent.Addr_Line_2), '') = '') THEN
                                                          ', '
                                                        ELSE
                                                          concat(' ', MAX(agent.Addr_Line_2), ', ')
                                                      END), isnull(MAX(agent.city), ''), ', ', isnull(MAX(agent.state), ''), ' ', isnull(MAX(agent.zip), ''), ' ', (
             CASE
               WHEN(isnull(MAX(agent.country), 'US') = 'US') THEN
                 ''
               ELSE
                 MAX(agent.country)
             END)) AS agent_caddr1,
             '' AS agent_caddr2,
             '' AS agent_ccity,
             '' AS agent_cstate,
             '' AS agent_czip,
             '' AS agent_chomevenue,
             @Logo_Path AS logo_path,
             @SWGV_username AS AM_cReportUser,
             @Eor AS AM_cCompany,
             @ReportTitle AS AM_cTitle,
             CASE
               WHEN @P_Print_Params = 1 THEN
                 @ParamStr
               ELSE
                 ''
             END AS paramStr
      INTO   #tmpRegister
      FROM   #tmpKeys
             INNER JOIN CapsPay.Ps_Pay_Sheet sheet ON #tmpKeys.Pay_Sheet_Id = sheet.Pay_Sheet_Id
                                              AND sheet.Is_Deleted = 0
             INNER JOIN CapsPay.Pr_Invoice_Group inv_grp ON sheet.Invoice_Group_Id = inv_grp.Invoice_Group_Id
                                                    AND inv_grp.Is_Deleted = 0
             INNER JOIN CapsPay.Pr_Invoice inv ON inv_grp.Invoice_Group_Id = inv.Invoice_Group_Id
                                          AND inv.Is_Deleted = 0
             INNER JOIN CapsPay.Pa_Batch batch ON inv.Invoice_Id = batch.Invoice_Id
                                          AND batch.Is_Deleted = 0
             INNER JOIN CapsPay.Cl_Project proj ON inv_grp.Project_Id = proj.Project_Id
             INNER JOIN CapsPay.Cl_Client cli ON inv_grp.Client_Id = cli.Client_Id
             LEFT JOIN CapsPay.Cl_Client_Billing_Contact clAddr ON cli.Client_Id = clAddr.Client_Id
                                                           AND clAddr.addr_type = 'P'
                                                           AND clAddr.Is_Deleted = 0
             LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd ON proj.Client_Prod_Job_Num_Id = cliProd.Client_Prod_Job_Num_Id
			 INNER JOIN (
							select tcHed.Pay_Sheet_Id
									,tcGross.work_start_date
									,tcGross.Work_End_Date
							FROM #tmpKeys
							INNER JOIN CapsPay.Tc_Timecard_Header tcHed			on #tmpKeys.Pay_Sheet_Id = tcHed.Pay_Sheet_Id
																				and tcHed.Is_Deleted = 0
							INNER JOIN CapsPay.Tc_Timecard_Gross tcGross		on tcHed.Timecard_Header_Id = tcGross.Timecard_Header_Id
																				and tcGross.Is_Deleted = 0
						    UNION ALL
						    select tcHed.Pay_Sheet_Id
									,expense.Expense_Date as work_start_date
									,expense.Expense_Date as work_end_date
							FROM #tmpKeys
							INNER JOIN CapsPay.Tc_Timecard_Header tcHed			on #tmpKeys.Pay_Sheet_Id = tcHed.Pay_Sheet_Id
																				and tcHed.Is_Deleted = 0
							INNER JOIN CapsPay.Tc_Expense expense		on tcHed.Timecard_Header_Id = expense.Timecard_Header_Id
																				and expense.Is_Deleted = 0
							UNION ALL
						    select tcHed.Pay_Sheet_Id
									,other.Other_Pay_Date as work_start_date
									,other.Other_Pay_Date as work_end_date
							FROM #tmpKeys
							INNER JOIN CapsPay.Tc_Timecard_Header tcHed			on #tmpKeys.Pay_Sheet_Id = tcHed.Pay_Sheet_Id
																				and tcHed.Is_Deleted = 0
							INNER JOIN CapsPay.Tc_Other_Pay other		on tcHed.Timecard_Header_Id = other.Timecard_Header_Id
																				and other.Is_Deleted = 0
						)pcGross			on sheet.Pay_Sheet_Id = pcGross.Pay_Sheet_Id
             INNER JOIN CapsPay.Em_Project_Employee proj_emp ON sheet.Project_Employee_Id = proj_emp.Project_Employee_Id
             INNER JOIN CapsPay.Em_Employee emp ON proj_emp.Employee_Id = emp.Employee_Id
             INNER JOIN CapsPay.Eo_Eor_Employee eor_emp ON sheet.Eor_Employee_Id = eor_emp.Eor_Employee_Id
			 INNER JOIN CapsPay.Eo_Eor_Employee_Master mast		on eor_emp.Eor_Employee_Master_Id = mast.Eor_Employee_Master_Id
             LEFT JOIN CapsPay.Ax_Agent agent ON eor_emp.Agent_Id = agent.Agent_Id
             INNER JOIN #tmpInvoice ON inv_grp.Invoice_Group_Id = #tmpInvoice.idInvoice_group
             LEFT JOIN CapsPay.Aa_Employee_Type emp_type ON eor_emp.Employee_Type_Id = emp_type.Employee_Type_Id
                                                    AND emp_type.Is_Deleted = 0
             LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp loan_out ON sheet.Eor_Loan_Out_Corp_Id = loan_out.Eor_Loan_Out_Corp_Id
                                                        AND loan_out.Is_Deleted = 0
             LEFT JOIN CapsPay.Eo_Eor_Employee_W4_Fed w4_fed ON sheet.Eor_Employee_W4_Fed_Id = w4_fed.Eor_Employee_W4_Fed_Id
             LEFT JOIN(SELECT ps.Pay_Sheet_Id,
                              w4_state_max.Eor_Employee_Id,
                              MAX(w4_state_max.effective_date) AS max_effective_date
                       FROM   CapsPay.Ps_Pay_Sheet ps
                              INNER JOIN Capspay.Eo_Eor_Employee_W4_State w4_state_max ON ps.Eor_Employee_Id = w4_state_max.Eor_Employee_Id
                       WHERE  w4_state_max.Is_Deleted = 0
                              AND CONVERT(DATE, w4_state_max.effective_date) <= ps.pay_date
                       GROUP  BY
							  ps.Pay_Sheet_Id,
                              w4_state_max.Eor_Employee_Id) w4_state_effective ON sheet.Pay_Sheet_Id = w4_state_effective.Pay_Sheet_Id
             LEFT JOIN CapsPay.Eo_Eor_Employee_W4_State w4_state ON sheet.Pay_Sheet_Id = w4_state_effective.Pay_Sheet_Id
                                                            AND w4_state_effective.Eor_Employee_Id = w4_state.Eor_Employee_Id
                                                            AND w4_state_effective.max_effective_date = w4_state.effective_date
             LEFT JOIN CapsPay.Eo_Eor_Employee_Address eor_emp_addr ON sheet.Eor_Employee_Address_Res_Id = eor_emp_addr.Eor_Employee_Address_Id
             LEFT JOIN CapsPay.Su_Lookup w4lu ON w4lu.lookup_name = 'FED_FILING_STATUS'
                                         AND w4lu.value = w4_fed.filing_status
			 INNER JOIN CapsPay.Tc_Timecard_Header tcHed	on batch.Batch_Id = tcHed.Batch_Id	
															and tcHed.Is_Deleted = 0
             LEFT JOIN Capspay.Ax_Union_Local unionlocal ON tcHed.Union_Local_Id = unionlocal.Union_Local_Id
                                                    AND unionlocal.Is_Deleted = 0
      GROUP  BY
        sheet.Pay_Sheet_Id
		;

      --  
      --  payments (much better perf. as a separate update)
      --
      UPDATE #tmpRegister
      SET    payment_number = isnull(payment.payment_number, 1),
             payment_type = payment.payment_type,
             cchkno = concat('', isnull(CAST(payment.check_number AS VARCHAR(30)), 'N/A')),
             check_status = payment.payment_status,
             nchkamt = CASE
                         WHEN payment.payment_type = 'C' THEN
                           payment.amount
                         ELSE
                           0
                       END
      FROM   #tmpRegister reg
             INNER JOIN #tmpChkSeq ON reg.Pay_Sheet_Id = #tmpChkSeq.idPay_sheet
             INNER JOIN CapsPay.Ps_Payment payment ON reg.Pay_Sheet_Id = payment.Pay_Sheet_Id
                                              AND #tmpChkSeq.payment_number = payment.payment_number
                                              AND payment.Is_Deleted = 0;

      --  SUM up Direct Deposits
      UPDATE #tmpRegister
      SET    nepamt = payment.amount
      FROM   #tmpRegister reg
             INNER JOIN(SELECT #tmpKeys.Pay_Sheet_Id,
                               SUM(isnull(amount, 0)) AS amount
                        FROM   #tmpKeys
                               INNER JOIN CapsPay.Ps_Payment pp ON #tmpKeys.Pay_Sheet_Id = pp.Pay_Sheet_Id
                                                           AND pp.Is_Deleted = 0
                        WHERE  pp.payment_type = 'D'
                        GROUP  BY
                         #tmpKeys.Pay_Sheet_Id) payment ON reg.Pay_Sheet_Id = payment.Pay_Sheet_Id;

      --  
      --  additional checks
      --
      SELECT #tmpRegister.Pay_Sheet_Id AS idpay_sheet,
             aggregate_by,
             caggregate,
             cempno,
             cempname,
             dinvoice,
             payment.payment_number,
             payment.payment_type,
             concat('', isnull(CAST(payment.check_number AS VARCHAR(30)), 'N/A')) AS cchkno,
             payment.payment_status AS check_status,
             payment.amount AS nchkamt,
             crectype,
             cfedid,
             caddr1,
             caddr2,
             ccity,
             cstate,
             czip,
             cemppaytype,
             dHireDate,
             cmarry,
             cmarryst,
             nfallow,
             nsallow,
             cperfdesc,
             cpayperiod,
             cworkstate,
             ctrsno,
             cbankno,
             dcheck,
             nepamt,
             cdatestr,
             lpayagent,
             cagentno,
             agent_name,
             agent_caddr1,
             agent_caddr2,
             agent_ccity,
             agent_cstate,
             agent_czip,
             agent_chomevenue,
             AM_cReportUser,
             AM_cCompany,
             AM_cTitle,
             paramStr
      INTO   #tmpPayments
      FROM   #tmpRegister
             INNER JOIN CapsPay.Ps_Payment payment ON #tmpRegister.Pay_Sheet_Id = payment.Pay_Sheet_Id
                                              AND payment.Is_Deleted = 0
      WHERE  concat('', isnull(CAST(payment.check_number AS VARCHAR(30)), 'N/A')) != #tmpRegister.cchkno
             AND payment.payment_type != 'D';

      INSERT INTO #tmpRegister
                  (Pay_Sheet_Id,
                   aggregate_by,
                   caggregate,
                   cempno,
                   cempname,
                   dinvoice,
                   payment_number,
                   payment_type,
                   cchkno,
                   check_status,
                   nchkamt,
                   crectype,
                   cfedid,
                   caddr1,
                   caddr2,
                   ccity,
                   cstate,
                   czip,
                   cemppaytype,
                   dHireDate,
                   cmarry,
                   cmarryst,
                   nfallow,
                   nsallow,
                   cperfdesc,
                   cpayperiod,
                   cworkstate,
                   ctrsno,
                   cbankno,
                   dcheck,
                   nepamt,
                   cdatestr,
                   lpayagent,
                   cagentno,
                   agent_name,
                   agent_caddr1,
                   agent_caddr2,
                   agent_ccity,
                   agent_cstate,
                   agent_czip,
                   agent_chomevenue,
                   AM_cReportUser,
                   AM_cCompany,
                   AM_cTitle,
                   paramStr)
      SELECT idPay_sheet,
             aggregate_by,
             caggregate,
             cempno,
             cempname,
             dinvoice,
             payment_number,
             payment_type,
             cchkno,
             check_status,
             nchkamt,
             crectype,
             cfedid,
             caddr1,
             caddr2,
             ccity,
             cstate,
             czip,
             cemppaytype,
             dHireDate,
             cmarry,
             cmarryst,
             nfallow,
             nsallow,
             cperfdesc,
             cpayperiod,
             cworkstate,
             ctrsno,
             cbankno,
             dcheck,
             nepamt,
             cdatestr,
             lpayagent,
             cagentno,
             agent_name,
             agent_caddr1,
             agent_caddr2,
             agent_ccity,
             agent_cstate,
             agent_czip,
             agent_chomevenue,
             AM_cReportUser,
             AM_cCompany,
             AM_cTitle,
             paramStr
      FROM   #tmpPayments;
	
      --  -------------------------
      --  final resultset
      --  -------------------------
      --  
      --  output table
      --  
      CREATE TABLE #treport
        (
           idPay_sheet      BIGINT,
           aggregate_by     VARCHAR(50),
           crectype         VARCHAR(10) NULL,
           caggregate       VARCHAR(50) NULL,
           cjobno           VARCHAR(20) NULL,
           cinvtrans        VARCHAR(500) NULL,
           dinvoice         DATETIME NULL,
           dinvworkstart    DATETIME NULL,
           dinvworkend      DATETIME NULL,
           ccompany         VARCHAR(100) NULL,
           cjobname         VARCHAR(50) NULL,
           cpono            VARCHAR(20) NULL,
           cjobprod         VARCHAR(30) NULL,
           cssn             VARCHAR(11) NULL,
           cempno           VARCHAR(11) NULL,
           cempname         VARCHAR(50) NULL,
           cfedid           VARCHAR(11) NULL,
           cempyco          VARCHAR(50) NULL,
           cunionno         VARCHAR(20) NULL,
           cunionname       VARCHAR(150) NULL,
           dworkstart       DATETIME NULL,
           dworkend         DATETIME NULL,
           ccustprdno       VARCHAR(20),
           cprddesc         VARCHAR(200),
           caddr1           VARCHAR(250),
           caddr2           VARCHAR(50),
           ccity            VARCHAR(50),
           cstate           VARCHAR(50),
           czip             VARCHAR(50),
           chomevenue       VARCHAR(55),
           chomedept        VARCHAR(55),
           cemppaytype      VARCHAR(50),
           dHireDate        DATETIME NULL,
           cmarry           VARCHAR(50),
           cmarryst         VARCHAR(50),
           nfallow          SMALLINT,
           nsallow          SMALLINT,
           cperfdesc        VARCHAR(200),
           cpayperiod       VARCHAR(2),
           cworkstate       VARCHAR(20) NULL,
           cchkno           VARCHAR(10),
           payment_number   INT,
           ctrsno           VARCHAR(10),
           cbankno          VARCHAR(10),
           dcheck           DATETIME,
           nnetamt          NUMERIC(16, 2),
           nchkamt          NUMERIC(16, 2),
           nepamt           NUMERIC(16, 2),
           rowNum           INT,
           cpaydesc         VARCHAR(50),
           work_state       VARCHAR(20),
           nunits           NUMERIC(16, 4),
           ntaxunits        NUMERIC(16, 2),
           nntaxunits       NUMERIC(16, 2),
           nrate            NUMERIC(16, 4),
           npaid            NUMERIC(16, 2),
           cdedudesc        VARCHAR(40),
           ndedtrfamt       NUMERIC(16, 2),
           cemptax          VARCHAR(100),
           nemptaxamt       NUMERIC(16, 2),
           cemprtax         VARCHAR(100),
           nemprtaxamt      NUMERIC(16, 2),
           nswt             NUMERIC(16, 2),
           nothtax          NUMERIC(16, 2),
           nothntax         NUMERIC(16, 2),
           ntotdedamt       NUMERIC(16, 2),
           cdatestr         VARCHAR(500),
           lpayagent        SMALLINT,
           cagentno         VARCHAR(20),
           agent_name       VARCHAR(50),
           agent_caddr1     VARCHAR(250),
           agent_caddr2     VARCHAR(50),
           agent_ccity      VARCHAR(50),
           agent_cstate     VARCHAR(50),
           agent_czip       VARCHAR(10),
           agent_chomevenue VARCHAR(50),
           CheckCountLive   INT,
           CheckCountDD     INT,
           CheckCountMixed  INT,
           -- additional columns for AM variables
           AM_cReportUser   VARCHAR(50),
           AM_cCompany      VARCHAR(100),
           AM_cTitle        VARCHAR(50),
           paramStr         VARCHAR(255)
        );

      INSERT INTO #treport
      SELECT #tmpRegister.Pay_Sheet_Id AS idPay_sheet,
             aggregate_by,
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
             cunionno,
             cunionname,
             dworkstart,
             dworkend,
             ccustprdno,
             cprddesc,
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
             cperfdesc,
             cpayperiod,
             cworkstate,
             cchkno,
             #tmpRegister.payment_number,
             ctrsno,
             cbankno,
             dcheck,
             CAST((isnull(nchkamt, 0) + isnull(nepamt, 0)) AS DECIMAL(20, 2)) AS nnetamt,
             nchkamt,
             nepamt,
             #tmpCTab.rowNum,
             #tmpCTab.pay_type_code AS cpaydesc,
             #tmpCTab.pay_work_state,
             #tmpCTab.pay_units AS nunits,
             #tmpCTab.pay_taxable_units AS ntaxunits,
             #tmpCTab.pay_nontaxable_units AS nntaxunits,
             #tmpCTab.pay_rate AS nrate,
             #tmpCTab.pay_amount AS npaid,
             #tmpCTab.ded_type_code AS cdedudesc,
             #tmpCTab.ded_amount AS ndedtrfamt,
             #tmpCTab.tax_ded_type_code AS cemptax,
             #tmpCTab.tax_ded_amount AS nemptaxamt,
             #tmpCTab.fr_type_code AS cemprtax,
             #tmpCTab.fr_amount AS nemprtaxamt,
             NULL AS nswt,
             #tmpCTab.pay_taxable_gross AS nothtax,
             #tmpCTab.pay_nontaxable_gross AS nothntax,
             NULL AS ntotdedamt,
             cdatestr,
             lpayagent,
             cagentno,
             agent_name,
             agent_caddr1,
             agent_caddr2,
             agent_ccity,
             agent_cstate,
             agent_czip,
             agent_chomevenue,
             CASE
               WHEN(#tmpCTab.rowNum = 1
                    AND (isnull(nepamt, 0) = 0)) THEN
                 1
               ELSE
                 0
             END AS CheckCountLive,
             CASE
               WHEN(#tmpCTab.rowNum = 1
                    AND (isnull(nepamt, 0) != 0
                         AND isnull(nchkamt, 0) = 0)) THEN
                 1
               ELSE
                 0
             END AS CheckCountDD,
             CASE
               WHEN(#tmpCTab.rowNum = 1
                    AND (isnull(nepamt, 0) != 0
                         AND isnull(nchkamt, 0) != 0)) THEN
                 1
               ELSE
                 0
             END AS CheckCountMixed,
             AM_cReportUser,
             AM_cCompany,
             AM_cTitle,
             paramStr
      FROM   #tmpRegister
             INNER JOIN #tmpChkSeq ON #tmpRegister.Pay_Sheet_Id = #tmpChkSeq.idPay_sheet
             LEFT JOIN #tmpCTab ON #tmpRegister.Pay_Sheet_Id = #tmpCTab.idPay_sheet
                                   AND #tmpRegister.payment_number = #tmpChkSeq.payment_number;


      SELECT *
      FROM   #treport
      ORDER  BY
        caggregate,
        CASE
          WHEN isnull(@P_Order_By, 'Check') = 'Check' THEN
            cchkno
          WHEN @P_Order_By = 'Employee Number' THEN
            cssn
          ELSE
            cempname
        END,
        dcheck,
        idPay_sheet,
        payment_number,
        rowNum;

      --  ------------------------------
      --  cleanup
      --  ------------------------------
      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpKeys;

      IF OBJECT_ID('tempdb..#tmpTx') IS NOT NULL
        DROP TABLE #tmpTx;

      IF OBJECT_ID('tempdb..#tmpTx2') IS NOT NULL
        DROP TABLE #tmpTx2;

      IF OBJECT_ID('tempdb..#tmpCTab') IS NOT NULL
        DROP TABLE #tmpCTab;

      IF OBJECT_ID('tempdb..#tmpRegister') IS NOT NULL
        DROP TABLE #tmpRegister;

      IF OBJECT_ID('tempdb..#tmpPayments') IS NOT NULL
        DROP TABLE #tmpPayments;

      IF OBJECT_ID('tempdb..#tmpInvoice') IS NOT NULL
        DROP TABLE #tmpInvoice;

      IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport;
		
      IF OBJECT_ID('tempdb..#tmpChkSeq') IS NOT NULL
        DROP TABLE #tmpChkSeq;

      IF OBJECT_ID('tempdb..#tmpCTab') IS NOT NULL
        DROP TABLE #tmpCTab;
  END; 
GO
