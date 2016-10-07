SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[rp_check_register_aeg] @Poffice            VARCHAR(50),
                                                  @Pclient_From       VARCHAR(50),
                                                  @Pclient_To         VARCHAR(50),
                                                  @Pproject_From      VARCHAR(50),
                                                  @Pproject_To        VARCHAR(50),
                                                  @Pcpjob_From        VARCHAR(50),
                                                  @Pcpjob_To          VARCHAR(50),
                                                  @Pjob_From          VARCHAR(50),
                                                  @Pjob_To            VARCHAR(50),
                                                  @Pinvoicegroup_From VARCHAR(50),
                                                  @Pinvoicegroup_To   VARCHAR(50),
                                                  @Pinvoice_From      VARCHAR(50),
                                                  @Pinvoice_To        VARCHAR(50),
                                                  @Pbatch_From        VARCHAR(50),
                                                  @Pbatch_To          VARCHAR(50),
                                                  @Pssn_From          VARCHAR(50),
                                                  @Pssn_To            VARCHAR(50),
                                                  @Pinvoicedate_From  VARCHAR(50),
                                                  @Pinvoicedate_To    VARCHAR(50),
                                                  @Pworkdate_From     VARCHAR(50),
                                                  @Pworkdate_To       VARCHAR(50),
                                                  @Pcheckdate_From    VARCHAR(50),
                                                  @Pcheckdate_To      VARCHAR(50),
                                                  @Paggregateby       VARCHAR(50),
                                                  @Porderby           VARCHAR(50),
                                                  @Pprintparams       SMALLINT,
                                                  @Peor               BIGINT,
                                                  @Puserid            BIGINT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    
      DECLARE @Paramstr VARCHAR(8000);
      DECLARE @Idoffice VARCHAR(8);
      DECLARE @Swgv_Username VARCHAR(100);
      DECLARE @Eor VARCHAR(45);
      DECLARE @Logo_Path VARCHAR(200);
      DECLARE @Reporttitle VARCHAR(23);
      DECLARE @Rownumber VARCHAR(10);
      DECLARE @Idpay_Sheet VARCHAR(10);
      DECLARE @Sql NVARCHAR(MAX);

      IF ISNULL(CONVERT(VARCHAR, @Peor), '') = '' -- running from CR, not Application
        BEGIN
            SET @Poffice = NULL;
            SET @Pclient_From = NULL;
            SET @Pproject_From = NULL;
            SET @Pcpjob_From = NULL;
            SET @Pjob_From = NULL;
            SET @Pinvoicegroup_From = NULL;
            SET @Pinvoicegroup_To = NULL;
            SET @Pinvoice_From = '1000498489';
            SET @Pinvoice_To = '1000498489';
            SET @Pbatch_From = NULL;
            SET @Pbatch_To = NULL;
            SET @Pinvoicedate_From = NULL;
            SET @Pinvoicedate_To = NULL;
            SET @Pworkdate_From = NULL;
            SET @Pworkdate_To = NULL;
            SET @Pssn_From = NULL;
            SET @Pssn_To = NULL;
            SET @Paggregateby = 'Invoice';
            SET @Peor = 1;
            SET @Puserid = 8;
            SET @Pprintparams = 1;
        END;                                                

	   --Handling empty string and zeoroes
        IF @Poffice = ''
            SET @Poffice = NULL;
        IF @Pclient_From = ''
            SET @Pclient_From = NULL;
        IF @Pclient_To = ''
            SET @Pclient_To = NULL;
        IF @Pproject_From = ''
            SET @Pproject_From = NULL;
        IF @Pproject_To = ''
            SET @Pproject_To = NULL;
        IF @Pcpjob_From = ''
            SET @Pcpjob_From = NULL;
        IF @Pcpjob_To = ''
            SET @Pcpjob_To = NULL;
        IF @Pjob_From = ''
            SET @Pjob_From = NULL;
        IF @Pjob_To = ''
            SET @Pjob_To = NULL;
        IF @Pinvoicegroup_From = ''
            SET @Pinvoicegroup_From = NULL;
        IF @Pinvoicegroup_To = ''
            SET @Pinvoicegroup_To = NULL;
        IF @Pinvoice_From = ''
            SET @Pinvoice_From = NULL;
        IF @Pinvoice_To = ''
            SET @Pinvoice_To = NULL;
        IF @Pbatch_From = ''
            SET @Pbatch_From = NULL;
        IF @Pbatch_To = ''
            SET @Pbatch_To = NULL;
        IF @Pssn_From = ''
            SET @Pssn_From = NULL;
        IF @Pssn_To = ''
            SET @Pssn_To = NULL;
        IF @Pinvoicedate_From = ''
            SET @Pinvoicedate_From = NULL;
        IF @Pinvoicedate_To = ''
            SET @Pinvoicedate_To = NULL;
        IF @Pworkdate_From = ''
            SET @Pworkdate_From = NULL;
        IF @Pworkdate_To = ''
            SET @Pworkdate_To = NULL;
        IF @Pcheckdate_From = ''
            SET @Pcheckdate_From = NULL;
        IF @Pcheckdate_To = ''
            SET @Pcheckdate_To = NULL;

	   --Handling empty to parameter
	   IF @Pinvoicegroup_To IS NULL SET @Pinvoicegroup_To = @Pinvoicegroup_From
	   IF @Pinvoice_To IS NULL SET @Pinvoice_To = @Pinvoice_From
	   IF @Pbatch_To IS NULL SET @Pbatch_To = @Pbatch_From
	   IF @Pssn_To IS NULL SET @Pssn_To = @Pssn_From  


      --  check parameters
      --  default to 'Invoice' ** hard-coded to Invoice in AM
      IF @Paggregateby IS NULL
        SET @Paggregateby = 'Invoice';

      --
      --  Parameter/criteria string
      --
      SET @Paramstr = '';
      --
      --  Variables/Temp tables 
      --
      SET @Idoffice = (SELECT office_id
                       FROM   Capspay.Ax_Office
                       WHERE  process_center_name = @Poffice
                              AND is_deleted = 0);
      SET @Swgv_Username = (SELECT CONCAT(usr.first_name, ' ', usr.last_name)
                            FROM   Capspay.Sys_Security_User usr
                            WHERE  usr.security_user_id = @Puserid);
      SET @Eor = (SELECT corp_name
                  FROM   Capspay.Aa_Eor
                  WHERE  eor_id = @Peor
                         AND is_deleted = 0);
      SET @Logo_Path = (SELECT ISNULL(logo_path, 'CAPSUniversalLogo.jpg')
                        FROM   Capspay.Aa_Eor
                        WHERE  eor_id = @Peor
                               AND is_deleted = 0);
      SET @Reporttitle = 'EMPLOYEE CHECK REGISTER';
      --  -----------------------------------
      --  temp tables and variables
      --  -----------------------------------
      SET @Rownumber = 1;
      SET @Idpay_Sheet = 0;

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys;

      IF OBJECT_ID('tempdb..#tmpTx') IS NOT NULL
        DROP TABLE #tmptx;

      IF OBJECT_ID('tempdb..#tmpTx2') IS NOT NULL
        DROP TABLE #tmptx2;

      IF OBJECT_ID('tempdb..#tmpCTab') IS NOT NULL
        DROP TABLE #tmpctab;

      IF OBJECT_ID('tempdb..#tmpRegister') IS NOT NULL
        DROP TABLE #tmpregister;

      IF OBJECT_ID('tempdb..#tmpPayments') IS NOT NULL
        DROP TABLE #tmppayments;

      IF OBJECT_ID('tempdb..#tmpInvoice') IS NOT NULL
        DROP TABLE #tmpinvoice;

      IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport;

      IF OBJECT_ID('tempdb..#tmpChkSeq') IS NOT NULL
        DROP TABLE #tmpchkseq;

      IF OBJECT_ID('tempdb..#tmpCTab') IS NOT NULL
        DROP TABLE #tmpctab;

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id;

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
               + REPLACE(@Pclient_From, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        )

      SET @Sql='INSERT INTO #tmp_project_id Select '
               + REPLACE(@Pproject_From, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_client_prod_job_num_id
        (
           client_prod_job_num_id VARCHAR(15)
        )

      SET @Sql='INSERT INTO #tmp_client_prod_job_num_id Select '
               + REPLACE(@Pcpjob_From, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_project_job_num
        (
           project_job_num INT
        )

      SET @Sql='INSERT INTO #tmp_project_job_num Select '
               + REPLACE(@Pjob_From, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmpctab
        (
           idtable              BIGINT IDENTITY,
           idpay_sheet          BIGINT NOT NULL,
           rownum               BIGINT,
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

      CREATE TABLE #tmptx
        (
           idtable              BIGINT IDENTITY,
           idinvoice_group      BIGINT,
           idpay_sheet          BIGINT,
           idpay_sheet_dummy    BIGINT,
           tx_type              VARCHAR(10),
           tx_order             BIGINT,
           rownum               BIGINT NULL,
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
      SELECT     inv_grp.invoice_group_id,
                 sheet.pay_sheet_id,
                 Capspay.fn_paysheet_days_worked(sheet.pay_sheet_id) AS work_days,
                 COALESCE(MAX(sheet.pay_frequency), MAX(tcHeader.pay_freq)) AS pay_freq
      INTO       #tmpkeys
      FROM       Capspay.Pr_Invoice_Group inv_grp
      INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv2 ON inv_grp.invoice_group_id = inv2.invoice_group_id
                                            AND inv2.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch batch2 ON inv2.invoice_id = batch2.invoice_id
                                            AND batch2.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.invoice_group_id = inv_grp.invoice_group_id
                                               AND sheet.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON sheet.pay_sheet_id = tcHeader.pay_sheet_id
                                                        AND tcHeader.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON inv_grp.project_id = proj.project_id
      INNER JOIN Capspay.Cl_Client cli ON inv_grp.client_id = cli.client_id
      INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON sheet.eor_employee_id = eor_emp.eor_employee_id
      INNER JOIN Capspay.Eo_Eor_Employee_Master mast ON eor_emp.eor_employee_master_id = mast.eor_employee_master_id
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON proj.client_prod_job_num_id = cliProd.client_prod_job_num_id
                                                           AND cliProd.is_deleted = 0
      WHERE      inv_grp.eor_id = @Peor
                 AND (@Pinvoicegroup_From IS NULL
                       OR (inv_grp.invoice_group_id >= @Pinvoicegroup_From
                           AND inv_grp.invoice_group_id <= @Pinvoicegroup_To))
                 AND (@Poffice IS NULL
                       OR (batch.office_id = @Idoffice))
                 AND (@Pinvoice_From IS NULL
                       OR (inv.invoice_num >= @Pinvoice_From
                           AND inv.invoice_num <= @Pinvoice_To))
                 AND (@Pbatch_From IS NULL
                       OR (batch.batch_id >= @Pbatch_From
                           AND batch.batch_id <= @Pbatch_To))
                 AND (@Pssn_From IS NULL
                       OR (mast.ssn = @Pssn_From
                           AND mast.ssn = @Pssn_To))
                 AND (@Pclient_From IS NULL
                       OR (cli.client_id IN (SELECT *
                                             FROM   #tmp_client_id)))
                 AND (@Pproject_From IS NULL
                       OR (Proj.project_id IN (SELECT *
                                               FROM   #tmp_project_id)))
                 AND (@Pcpjob_From IS NULL
                       OR (cliProd.prod_job_num IN (SELECT client_prod_job_num_id
                                                    FROM   #tmp_client_prod_job_num_id)))
                 AND (@Pjob_From IS NULL
                       OR (proj.job_number IN (SELECT project_job_num
                                               FROM   #tmp_project_job_num)))
                 AND (@Pinvoicedate_From IS NULL
                       OR (inv_grp.pay_date >= @Pinvoicedate_From
                           AND inv_grp.pay_date <= @Pinvoicedate_To))
                 AND (@Pworkdate_From IS NULL
                       OR (tcHeader.start_of_week >= @Pworkdate_From
                           AND tcHeader.start_of_week <= @Pworkdate_To))
                 AND (@Pcheckdate_From IS NULL
                       OR (sheet.pay_date >= @Pcheckdate_From
                           AND sheet.pay_date <= @Pcheckdate_To))
                 AND inv_grp.is_deleted = 0
      GROUP      BY
        inv_grp.invoice_group_id,
        sheet.pay_sheet_id;

      --  --------------------------------------------------------
      --  Transaction Detail
      --  --------------------------------------------------------
      --  -------------------------------
      --  Gross pay
      --  -------------------------------
      INSERT INTO #tmptx
                  (idinvoice_group,
                   idpay_sheet,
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
      SELECT invoice_group_id,
             pay_sheet_id,
             'PAY' AS tx_type,
             description AS tx_item,
             MAX(work_state) AS work_state,
             SUM(pay_units) AS tx_units,
             calc_rate AS tx_rate,
             MAX(sort_order),
             '' AS cost_code,
             SUM(pay_amount) AS tx_amount,
             MIN(work_start_date) AS min_work_date,
             MAX(work_end_date) AS max_work_date,
             SUM(CASE
                   WHEN ISNULL(is_taxable, 1) = 1 THEN
                     pay_amount
                   ELSE
                     0
                 END) AS pay_taxable_gross,
             SUM(CASE
                   WHEN ISNULL(is_taxable, 1) = 0 THEN
                     pay_amount
                   ELSE
                     0
                 END) AS pay_nontaxable_gross,
             SUM(CASE
                   WHEN ISNULL(is_taxable, 1) = 1 THEN
                     pay_units
                   ELSE
                     0
                 END) AS pay_taxable_units,
             SUM(CASE
                   WHEN ISNULL(is_taxable, 1) = 0 THEN
                     pay_units
                   ELSE
                     0
                 END) AS pay_nontaxable_units
      FROM   (SELECT     #tmpkeys.invoice_group_id,
                         #tmpkeys.pay_sheet_id,
                         payType.is_taxable,
                         tcgross.g_calc_pay_rate AS calc_rate,
                         tcGross.g_hours AS pay_units,
                         tcgross.g_gross AS pay_amount,
                         tcgross.work_start_date,
                         tcgross.work_end_date,
                         tcgross.work_state,
                         payType.description,
                         paytype.sort_order
              FROM       #tmpkeys
              INNER JOIN Capspay.Tc_Timecard_Header tcHed ON #tmpkeys.pay_sheet_id = tcHed.pay_sheet_id
                                                             AND tcHed.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Gross tcGross ON tcHed.timecard_header_id = tcGross.timecard_header_id
                                                              AND tcGross.is_deleted = 0
              LEFT JOIN  Capspay.Pr_Pay_Type payType ON tcGross.pay_type_id = payType.pay_type_id
              UNION ALL
              SELECT     #tmpkeys.invoice_group_id,
                         #tmpkeys.pay_sheet_id,
                         payType.is_taxable,
                         expense.expense_rate AS calc_rate,
                         '1' AS pay_units,
                         expense.expense_amount AS pay_amount,
                         expense.expense_date AS Work_Start_Date,
                         expense.expense_date AS Work_End_Date,
                         '' AS Work_State,
                         payType.description,
                         paytype.sort_order
              FROM       #tmpkeys
              INNER JOIN Capspay.Tc_Timecard_Header tcHed ON #tmpkeys.pay_sheet_id = tcHed.pay_sheet_id
                                                             AND tcHed.is_deleted = 0
              INNER JOIN Capspay.Tc_Expense expense ON tcHed.timecard_header_id = expense.timecard_header_id
                                                       AND expense.is_deleted = 0
              LEFT JOIN  Capspay.Pr_Pay_Type payType ON expense.pay_type_id = payType.pay_type_id
              UNION ALL
              SELECT     #tmpkeys.invoice_group_id,
                         #tmpkeys.pay_sheet_id,
                         payType.is_taxable,
                         other.other_pay_rate AS calc_rate,
                         '1' AS pay_units,
                         other.other_pay_total_gross AS pay_amount,
                         other.other_pay_date AS Work_Start_Date,
                         other.other_pay_date AS Work_End_Date,
                         '' AS Work_State,
                         payType.description,
                         paytype.sort_order
              FROM       #tmpkeys
              INNER JOIN Capspay.Tc_Timecard_Header tcHed ON #tmpkeys.pay_sheet_id = tcHed.pay_sheet_id
                                                             AND tcHed.is_deleted = 0
              INNER JOIN Capspay.Tc_Other_Pay other ON tcHed.timecard_header_id = other.timecard_header_id
                                                       AND other.is_deleted = 0
              LEFT JOIN  Capspay.Pr_Pay_Type payType ON other.pay_type_id = payType.pay_type_id)zz
      GROUP  BY
        invoice_group_id,
        pay_sheet_id,
        description,
        work_state,
        calc_rate;

      --  -------------------------------
      --  Employee Deductions
      --  -------------------------------
      --  
      --  Deductions - employee tax
      --  
      INSERT INTO #tmptx
                  (idinvoice_group,
                   idpay_sheet,
                   tx_type,
                   tx_item,
                   sort_order,
                   tx_amount)
      SELECT     #tmpkeys.invoice_group_id,
                 #tmpkeys.pay_sheet_id,
                 'DEDTAX',
                 CASE
                   WHEN ISNULL((emp_tax.state), '') != '' THEN
                     CONCAT(taxType.description, ' - ', emp_tax.state)
                   ELSE
                     taxType.description
                 END AS tx_item,
                 taxType.sort_order,
                 SUM(ISNULL(emp_tax.amount, 0))
      FROM       #tmpkeys
      INNER JOIN Capspay.Tc_Timecard_Header tcHed ON #tmpkeys.pay_sheet_id = tcHed.pay_sheet_id
      INNER JOIN Capspay.Ps_Eor_Tax emp_tax ON tcHed.timecard_header_id = emp_tax.timecard_header_id
                                               AND emp_tax.is_employee_tax = 1
                                               AND emp_tax.is_deleted = 0
      INNER JOIN Capspay.Pr_Tax_Type taxType ON emp_tax.tax_type_id = taxType.tax_type_id
      GROUP      BY
        #tmpkeys.pay_sheet_id,
        CASE
          WHEN ISNULL((emp_tax.state), '') != '' THEN
            CONCAT(taxType.description, ' - ', emp_tax.state)
          ELSE
            taxType.description
        END,
        #tmpkeys.invoice_group_id,
        taxType.sort_order;

      --  
      --  Deductions - regular
      --
      INSERT INTO #tmptx
                  (idinvoice_group,
                   idpay_sheet,
                   tx_type,
                   tx_item,
                   sort_order,
                   tx_amount)
      SELECT     MAX(#tmpkeys.invoice_group_id),
                 #tmpkeys.pay_sheet_id,
                 'DED',
                 ded_type.description,
                 20000,
                 SUM(ISNULL(ded.amount, 0))
      FROM       #tmpkeys
      INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON #tmpkeys.pay_sheet_id = tcHeader.pay_sheet_id
                                                        AND tcHeader.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Deduction ded ON tcHeader.timecard_header_id = ded.timecard_header_id
                                                      AND ded.is_deleted = 0
                                                      AND ded.is_not_taken = 0
      INNER JOIN Capspay.Pr_Deduction_Type ded_type ON ded.deduction_type_id = ded_type.deduction_type_id
      GROUP      BY
        #tmpkeys.pay_sheet_id,
        ded_type.description;

      --  
      --  Deductions - garnishments
      --
      INSERT INTO #tmptx
                  (idinvoice_group,
                   idpay_sheet,
                   tx_type,
                   tx_item,
                   sort_order,
                   tx_amount)
      SELECT     #tmpkeys.invoice_group_id,
                 #tmpkeys.pay_sheet_id,
                 'DED' AS tx_type,
                 CONCAT(gType.garnishment_type, ISNULL(CONVERT(VARCHAR, ' - ' + COALESCE(CASE WHEN MAX(eo_garn.case_identifier) = '' THEN NULL ELSE MAX(eo_garn.case_identifier) END, CASE WHEN
                                                                        MAX(eo_garn.order_identifier) = '' THEN NULL ELSE
                                                                                                              MAX(eo_garn.order_identifier)
                                                                                                              END, CASE WHEN MAX(eo_garn.identifier) = '' THEN NULL ELSE MAX(eo_garn.identifier) END)),
                                                ''
                                                ))
                 AS
                 garnishment_type,
                 30000 AS sort_order,
                 SUM(ISNULL(garn.amount, 0)) AS tx_amount
      FROM       #tmpkeys
      INNER JOIN Capspay.Ps_Deduction garn ON #tmpkeys.pay_sheet_id = garn.pay_sheet_id
                                              AND garn.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Garnishment eo_garn ON garn.eor_employee_garnishment_id = eo_garn.eor_employee_garnishment_id
      INNER JOIN Capspay.Pr_Garnishment_Type gType ON eo_garn.garnishment_type_id = gType.garnishment_type_id
      GROUP      BY
        #tmpkeys.invoice_group_id,
        #tmpkeys.pay_sheet_id,
        gType.garnishment_type;

      --  
      --  Deductions - trusts
      --
      INSERT INTO #tmptx
                  (idinvoice_group,
                   idpay_sheet,
                   tx_type,
                   tx_item,
                   sort_order,
                   tx_amount)
      SELECT     #tmpkeys.invoice_group_id,
                 #tmpkeys.pay_sheet_id,
                 'DED' AS tx_type,
                 COALESCE(vendor.vendor_name, 'Trust Fund'),
                 400000 AS sort_order,
                 SUM(ISNULL(trust.amount, 0)) AS tx_amount
      FROM       #tmpkeys
      INNER JOIN Capspay.Ps_Deduction trust ON #tmpkeys.pay_sheet_id = trust.pay_sheet_id
                                               AND trust.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Minor_Trust_Fund eo_trust ON trust.eor_employee_minor_trust_fund_id = eo_trust.eor_employee_minor_trust_fund_id
      LEFT JOIN  Capspay.Pr_Vendor vendor ON eo_trust.pr_vendor_id = vendor.pr_vendor_id
      GROUP      BY
        #tmpkeys.invoice_group_id,
        #tmpkeys.pay_sheet_id,
        vendor.vendor_name;

      -- -------------------------------------
      --  Employer fringes
      -- ------------------------------------
      -- 
      --  Non-wage compensation
      -- 
      INSERT INTO #tmptx
                  (idinvoice_group,
                   idpay_sheet,
                   tx_type,
                   tx_item,
                   sort_order,
                   cost_code,
                   tx_amount)
      SELECT     #tmpkeys.invoice_group_id,
                 #tmpkeys.pay_sheet_id,
                 'FR',
                 CASE
                   WHEN ISNULL(CONVERT(VARCHAR, billing.work_state), '') != '' THEN
                     CONCAT(dedType.description, ' - ', billing.work_state)
                   ELSE
                     dedType.description
                 END AS tx_item,
                 1 AS sort_order,
                 '' AS cost_code,
                 SUM(ISNULL(billing.amount, 0))
      FROM       #tmpkeys
      INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON #tmpkeys.pay_sheet_id = tcHeader.pay_sheet_id
                                                        AND tcHeader.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Billing_Deduction billing ON tcHeader.timecard_header_id = billing.timecard_header_id
                                                                  AND billing.is_deleted = 0
      INNER JOIN Capspay.Pr_Deduction_Type dedType ON billing.deduction_type_id = dedType.deduction_type_id
      GROUP      BY
        #tmpkeys.invoice_group_id,
        #tmpkeys.pay_sheet_id,
        CASE
          WHEN ISNULL(CONVERT(VARCHAR, billing.work_state), '') != '' THEN
            CONCAT(dedType.description, ' - ', billing.work_state)
          ELSE
            dedType.description
        END;

      --
      --  Taxes
      --
      INSERT INTO #tmptx
                  (idinvoice_group,
                   idpay_sheet,
                   tx_type,
                   tx_item,
                   sort_order,
                   cost_code,
                   tx_amount)
      SELECT     #tmpkeys.invoice_group_id,
                 #tmpkeys.pay_sheet_id,
                 'FR',
                 CASE
                   WHEN ISNULL(CONVERT(VARCHAR, billing.work_state), '') != '' THEN
                     CONCAT(taxType.description, ' - ', billing.work_state)
                   ELSE
                     taxType.description
                 END AS tx_item,
                 taxType.sort_order,
                 '' AS cost_code,
                 SUM(ISNULL(billing.amount, 0))
      FROM       #tmpkeys
      INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON #tmpkeys.pay_sheet_id = tcHeader.pay_sheet_id
                                                        AND tcHeader.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Billing_Tax billing ON tcHeader.timecard_header_id = billing.timecard_header_id
                                                            AND billing.is_deleted = 0
      INNER JOIN Capspay.Pr_Tax_Type taxType ON billing.tax_type_id = taxType.tax_type_id
                                                AND taxType.is_employer = 1
      GROUP      BY
        #tmpkeys.invoice_group_id,
        #tmpkeys.pay_sheet_id,
        taxType.sort_order,
        CASE
          WHEN ISNULL(CONVERT(VARCHAR, billing.work_state), '') != '' THEN
            CONCAT(taxType.description, ' - ', billing.work_state)
          ELSE
            taxType.description
        END;

      -- 
      --  Union Fringes
      --
      INSERT INTO #tmptx
                  (idinvoice_group,
                   idpay_sheet,
                   tx_type,
                   tx_item,
                   sort_order,
                   cost_code,
                   tx_amount)
      SELECT     #tmpkeys.invoice_group_id,
                 #tmpkeys.pay_sheet_id,
                 'FR',
                 ISNULL(CONVERT(VARCHAR, frType.fringe_sub_type), ''),
                 MAX(frType.print_order),
                 '' AS cost_code,
                 SUM(ISNULL(billing.fringe_amount, 0))
      FROM       #tmpkeys
      INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON #tmpkeys.pay_sheet_id = tcHeader.pay_sheet_id
                                                        AND tcHeader.is_deleted = 0
      INNER JOIN Capspay.Tc_Fringe billing ON tcHeader.timecard_header_id = billing.timecard_header_id
                                              AND billing.is_deleted = 0
      INNER JOIN Capspay.Fr_Fringe_Line frLine ON billing.fr_fringe_line_id = frLine.fr_fringe_line_id
                                                  AND frLine.is_bill_to_client = 1
      INNER JOIN Capspay.Fr_Fringe_Type frType ON frLine.fr_fringe_type_id = frType.fr_fringe_type_id
      WHERE      frType.is_holiday = 0
                 AND frType.is_vacation = 0
      GROUP      BY
        #tmpkeys.invoice_group_id,
        #tmpkeys.pay_sheet_id,
        ISNULL(CONVERT(VARCHAR, frType.fringe_sub_type), '');

      --
      --  Fees
      --
      INSERT INTO #tmptx
                  (idinvoice_group,
                   idpay_sheet,
                   tx_type,
                   tx_item,
                   sort_order,
                   cost_code,
                   tx_amount)
      SELECT     #tmpkeys.invoice_group_id,
                 #tmpkeys.pay_sheet_id,
                 'FR',
                 CASE
                   WHEN ISNULL(CONVERT(VARCHAR, billing.work_state), '') != '' THEN
                     CONCAT(billing.description, ' - ', billing.work_state)
                   ELSE
                     billing.description
                 END AS tx_item,
                 9999,
                 '' AS cost_code,
                 SUM(ISNULL(billing.amount, 0))
      FROM       #tmpkeys
      INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON #tmpkeys.pay_sheet_id = tcHeader.pay_sheet_id
                                                        AND tcHeader.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Billing_Fee billing ON tcHeader.timecard_header_id = billing.timecard_header_id
                                                            AND billing.is_deleted = 0
      GROUP      BY
        #tmpkeys.invoice_group_id,
        #tmpkeys.pay_sheet_id,
        CASE
          WHEN ISNULL(CONVERT(VARCHAR, billing.work_state), '') != '' THEN
            CONCAT(billing.description, ' - ', billing.work_state)
          ELSE
            billing.description
        END;

      --
      --  WC
      --
      INSERT INTO #tmptx
                  (idinvoice_group,
                   idpay_sheet,
                   tx_type,
                   tx_item,
                   sort_order,
                   cost_code,
                   tx_amount)
      SELECT     #tmpkeys.invoice_group_id,
                 #tmpkeys.pay_sheet_id,
                 'FR',
                 CASE
                   WHEN ISNULL(CONVERT(VARCHAR, billing.work_state), '') != '' THEN
                     CONCAT(billing.description, ' - ', billing.work_state)
                   ELSE
                     billing.description
                 END AS tx_item,
                 9999,
                 '' AS cost_code,
                 SUM(ISNULL(billing.amount, 0))
      FROM       #tmpkeys
      INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON #tmpkeys.pay_sheet_id = tcHeader.pay_sheet_id
                                                        AND tcHeader.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Billing_Workers_Comp billing ON tcHeader.timecard_header_id = billing.timecard_header_id
                                                                     AND billing.is_deleted = 0
      GROUP      BY
        #tmpkeys.invoice_group_id,
        #tmpkeys.pay_sheet_id,
        CASE
          WHEN ISNULL(CONVERT(VARCHAR, billing.work_state), '') != '' THEN
            CONCAT(billing.description, ' - ', billing.work_state)
          ELSE
            billing.description
        END;

      --
      --  Invoice work dates
      --
      SELECT idinvoice_group,
             MIN(min_work_date) AS inv_min_work_date,
             MAX(max_work_date) AS inv_max_work_date
      INTO   #tmpinvoice
      FROM   #tmptx
      GROUP  BY
        idinvoice_group;

      --  ------------------------------
      --  cross-tab
      --  -----------------------------  
      --  remove rows with 0 amount
      DELETE FROM #tmptx
      WHERE  tx_amount = 0;

      UPDATE #tmptx
      SET    rownum = t2.rownumber
      FROM   #tmptx t1
             INNER JOIN(SELECT ROW_NUMBER()
                                 OVER(
                                   PARTITION BY idpay_sheet, tx_type
                                   ORDER BY idtable) rowNumber,
                               idpay_sheet,
                               tx_type,
                               idtable
                        FROM   #tmptx) t2 ON t1.idpay_sheet = t2.idpay_sheet
                                             AND t1.tx_type = t2.tx_type
                                             AND t1.idtable = t2.idtable;

      SELECT *
      INTO   #tmptx2
      FROM   #tmptx;

      --
      --  create cross-tab result set (Pay, Ded, Tax and Billing items side-by-side)
      --
      INSERT INTO #tmpctab
                  (idpay_sheet,
                   rownum)
      SELECT    t1.idpay_sheet,
                COALESCE(t1.rownum, t2.rownum) AS sequence
      FROM      #tmptx t1
      LEFT JOIN #tmptx2 t2 ON t1.idpay_sheet = t2.idpay_sheet
                              AND t1.rownum = t2.rownum
      GROUP     BY
        t1.idpay_sheet,
        COALESCE(t1.rownum, t2.rownum);

      UPDATE #tmpctab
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
      FROM   #tmpctab tr,
             #tmptx t1
      WHERE  tr.idpay_sheet = t1.idpay_sheet
             AND tr.rownum = t1.rownum
             AND t1.tx_type = 'PAY';

      UPDATE #tmpctab
      SET    ded_type_code = T1.tx_item,
             ded_cost_code = T1.cost_code,
             ded_amount = T1.tx_amount
      FROM   #tmpctab TR,
             #tmptx T1
      WHERE  TR.idpay_sheet = T1.idpay_sheet
             AND tr.rownum = t1.rownum
             AND T1.tx_type = 'DED';

      UPDATE #tmpctab
      SET    tax_ded_type_code = T1.tx_item,
             tax_ded_cost_code = T1.cost_code,
             tax_ded_amount = T1.tx_amount
      FROM   #tmpctab TR,
             #tmptx T1
      WHERE  TR.idpay_sheet = T1.idpay_sheet
             AND TR.rownum = T1.rownum
             AND T1.tx_type = 'DEDTAX';

      UPDATE #tmpctab
      SET    fr_type_code = T1.tx_item,
             fr_cost_code = T1.cost_code,
             fr_amount = T1.tx_amount
      FROM   #tmpctab TR,
             #tmptx T1
      WHERE  TR.idpay_sheet = T1.idpay_sheet
             AND TR.rownum = T1.rownum
             AND T1.tx_type = 'FR';

      --  ---------------------------------
      --  pay sheet header data
      --  ---------------------------------
      --  first payment for each pay_sheet
      SELECT     #tmpkeys.pay_sheet_id AS idpay_sheet,
                 MIN(ISNULL(payment_number, 1)) AS payment_number
      INTO       #tmpchkseq
      FROM       #tmpkeys
      INNER JOIN Capspay.Ps_Payment payment ON #tmpkeys.pay_sheet_id = payment.pay_sheet_id
                                               AND payment.is_deleted = 0
      GROUP      BY
        #tmpkeys.pay_sheet_id;

      SELECT     sheet.pay_sheet_id,
                 CASE
                   WHEN ISNULL(@Paggregateby, 'Invoice') = 'Invoice' THEN
                     CAST(MAX(inv_grp.invoice_group_id) AS CHAR)
                   WHEN @Paggregateby = 'Job' THEN
                     MAX(proj.job_number)
                   WHEN @Paggregateby = 'Employee' THEN
                     MAX(mast.ssn)
                   ELSE
                     CAST(MAX(inv_grp.invoice_group_id) AS CHAR)
                 END AS aggregate_by,
                 'detail' AS crectype,
                 STUFF((SELECT DISTINCT
                               CONCAT(',', inv1.invoice_num)
                        FROM   Capspay.Pr_Invoice inv1
                        WHERE  MAX(inv_grp.invoice_group_id) = inv1.invoice_group_id
                               AND inv1.is_deleted = 0
                        ORDER  BY
                         CONCAT(',', inv1.invoice_num)
                        FOR XML PATH( '' )), 1, 1, '') AS caggregate,
                 MAX(proj.job_number) AS cjobno,
                 STUFF((SELECT DISTINCT
                               CONCAT(',', batch1.batch_id)
                        FROM   Capspay.Pa_Batch batch1
                        WHERE  MAX(inv.invoice_id) = batch1.invoice_id
                               AND batch1.is_deleted = 0
                        ORDER  BY
                         CONCAT(',', batch1.batch_id)
                        FOR XML PATH( '' )), 1, 1, '') AS cinvtrans,
                 MAX(inv_grp.pay_date) AS dinvoice,
                 MIN(inv_min_work_date) AS dinvworkstart,
                 MAX(inv_max_work_date) AS dinvworkend,
                 CASE
                   WHEN ISNULL((MAX(clAddr.production_company)), '') != '' THEN
                     MAX(clAddr.production_company)
                   ELSE
                     MAX(cli.client_name)
                 END AS ccompany,
                 MAX(proj.proj_name) AS cjobname,
                 CASE
                   WHEN(@Paggregateby = 'Invoice'
                         OR @Paggregateby = 'Job') THEN
                     MAX(cliProd.prod_job_num)
                   ELSE
                     ''
                 END AS cpono,
                 CASE
                   WHEN(@Paggregateby = 'Invoice'
                         OR @Paggregateby = 'Job') THEN
                     MAX(cliProd.description)
                   ELSE
                     ''
                 END AS cjobprod,
                 MAX(mast.ssn) AS cssn,
                 MAX(mast.ssn) AS cempno,
                 CONCAT(ISNULL(CONCAT(MAX(mast.last_name), ', '), ''), ISNULL(MAX(mast.first_name), ''), (ISNULL(CONCAT(' ', MAX(mast.middle_initial)), ''))) AS cempname,
                 ISNULL(CONVERT(VARCHAR, MAX(loan_out.fed_id)), '') AS cfedid,
                 MAX(loan_out.corp_name) AS cempyco,
                 STUFF((SELECT DISTINCT
                               CONCAT(',', unionlocal1.union_id)
                        FROM   Capspay.Ax_Union_Local unionlocal1
                        WHERE  MAX(tcHed.union_local_id) = unionlocal1.union_local_id
                               AND unionlocal1.is_deleted = 0
                        FOR XML PATH( '' )), 1, 1, '') AS cunionno,
                 REPLACE(STUFF((SELECT DISTINCT
                                       CONCAT(',', ultable.description)
                                FROM   Capspay.Ax_Union_Local ultable
                                WHERE  ultable.union_local_id = MAX(unionlocal.union_local_id)
                                       AND ultable.is_deleted = 0
                                FOR XML PATH( '' )), 1, 1, ''), '&amp;', '&') AS cunionname,
                 MIN(pcGross.work_start_date) AS dworkstart,
                 MAX(pcGross.work_end_date) AS dworkend,
                 CASE
                   WHEN(@Paggregateby = 'Invoice'
                         OR @Paggregateby = 'Job') THEN
                     MAX(cliProd.prod_job_num)
                   ELSE
                     ''
                 END AS ccustprdno,
                 CASE
                   WHEN(@Paggregateby = 'Invoice'
                         OR @Paggregateby = 'Job') THEN
                     MAX(cliProd.description)
                   ELSE
                     ''
                 END AS cprddesc,
                 CONCAT(ISNULL(CONVERT(VARCHAR, MAX(eor_emp_addr.addr_line_1)), ''), (CASE
                                                                                        WHEN(ISNULL(MAX(eor_emp_addr.addr_line_2), '') = '') THEN
                                                                                          ', '
                                                                                        ELSE
                                                                                          CONCAT(' ', MAX(eor_emp_addr.addr_line_2), ', ')
                                                                                      END), ISNULL(MAX(eor_emp_addr.city), ''), ', ', ISNULL(MAX(eor_emp_addr.state), ''), ' ',
                 ISNULL(MAX(eor_emp_addr.zip), ''), ' ', (
                 CASE
                 WHEN(ISNULL(MAX(eor_emp_addr.country), 'US') = 'US') THEN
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
                 MAX(eor_emp.eor_hire_date) AS dHireDate,
                 MAX(w4lu.description) AS cmarry,
                 ISNULL(CONVERT(VARCHAR, Capspay.fn_w4_state_tax_info(MAX(eor_emp.eor_employee_id), MAX(eor_emp_addr.state), MAX(eor_emp_addr.effective_date))), '') AS cmarryst,
                 MAX(w4_fed.num_allowances) AS nfallow,
                 0 AS nsallow,
                 REPLACE(STUFF((SELECT     DISTINCT
                                           CONCAT(',', CONCAT(hg.occ_code, '-', hg.description))
                                FROM       #tmpkeys keys
                                INNER JOIN Capspay.Ps_Pay_Sheet sheet2 ON keys.pay_sheet_id = sheet2.pay_sheet_id
                                                                          AND sheet2.is_deleted = 0
                                INNER JOIN Capspay.Pr_Invoice_Group inv_grp2 ON sheet2.invoice_group_id = inv_grp2.invoice_group_id
                                                                                AND inv_grp2.is_deleted = 0
                                INNER JOIN Capspay.Tc_Timecard_Header tcHed ON sheet2.pay_sheet_id = tcHed.pay_sheet_id
                                                                               AND tcHed.is_deleted = 0
                                INNER JOIN Capspay.Tc_Timecard_Gross pcGross2 ON tcHed.timecard_header_id = pcGross2.timecard_header_id
                                                                                 AND pcGross2.is_deleted = 0
                                INNER JOIN Capspay.Hg_Schedule_Occupation hg ON pcGross2.schedule_occupation_id = hg.schedule_occupation_id
                                WHERE      sheet.pay_sheet_id = sheet2.pay_sheet_id
                                FOR XML PATH( '' )), 1, 1, ''), '&amp;', '&') AS cperfdesc,
                 MAX(#tmpkeys.pay_freq) AS cpayperiod,
                 STUFF((SELECT     DISTINCT
                                   CONCAT(',', tcGross.work_state)
                        FROM       Capspay.Tc_Timecard_Header tcHed
                        INNER JOIN Capspay.Tc_Timecard_Gross tcGross ON tched.timecard_header_id = tcGross.timecard_header_id
                                                                        AND tcGross.is_deleted = 0
                        WHERE      MAX(sheet.pay_sheet_id) = tcHed.pay_sheet_id
                                   AND tcHed.is_deleted = 0
                        FOR XML PATH( '' )), 1, 1, '') AS cworkstate,
                 CAST('' AS CHAR(40)) AS cchkno,
                 sheet.pay_sheet_id AS ctrsno,
                 '' AS cbankno,
                 MAX(sheet.pay_date) AS dcheck,
                 CAST(0 AS DECIMAL(20, 2)) AS nchkamt,
                 CAST(0 AS DECIMAL(20, 2)) AS nepamt,
                 CAST(0 AS BIGINT) AS payment_number,
                 CAST('' AS CHAR(1)) AS payment_type,
                 CAST('' AS CHAR(1)) AS check_status,
                 MAX(#tmpkeys.work_days) AS cdatestr,
                 ISNULL(MAX(CAST(eor_emp.is_pay_to_agent AS SMALLINT)), 0) AS lpayagent,
                 MAX(agent.agent_num) AS cagentno,
                 MAX(agent.agent_name) AS agent_name,
                 CONCAT(ISNULL(MAX(agent.addr_line_1), ''), (CASE
                                                               WHEN(ISNULL(MAX(agent.addr_line_2), '') = '') THEN
                                                                 ', '
                                                               ELSE
                                                                 CONCAT(' ', MAX(agent.addr_line_2), ', ')
                                                             END), ISNULL(MAX(agent.city), ''), ', ', ISNULL(MAX(agent.STATE), ''), ' ', ISNULL(MAX(agent.zip), ''), ' ', (CASE
                                                                                                                                                                             WHEN (
                 ISNULL(MAX(agent.country), 'US') = 'US') THEN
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
                 @Swgv_Username AS AM_cReportUser,
                 @Eor AS AM_cCompany,
                 @Reporttitle AS AM_cTitle,
                 CASE
                   WHEN @Pprintparams = 1 THEN
                     @Paramstr
                   ELSE
                     ''
                 END AS paramStr
      INTO       #tmpregister
      FROM       #tmpkeys
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON #tmpkeys.pay_sheet_id = sheet.pay_sheet_id
                                               AND sheet.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON sheet.invoice_group_id = inv_grp.invoice_group_id
                                                     AND inv_grp.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON inv_grp.project_id = proj.project_id
      INNER JOIN Capspay.Cl_Client cli ON inv_grp.client_id = cli.client_id
      LEFT JOIN  Capspay.Cl_Client_Billing_Contact clAddr ON cli.client_id = clAddr.client_id
                                                             AND clAddr.addr_type = 'P'
                                                             AND clAddr.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON proj.client_prod_job_num_id = cliProd.client_prod_job_num_id
      INNER JOIN (SELECT     tcHed.pay_sheet_id,
                             tcGross.work_start_date,
                             tcGross.work_end_date
                  FROM       #tmpkeys
                  INNER JOIN Capspay.Tc_Timecard_Header tcHed ON #tmpkeys.pay_sheet_id = tcHed.pay_sheet_id
                                                                 AND tcHed.is_deleted = 0
                  INNER JOIN Capspay.Tc_Timecard_Gross tcGross ON tcHed.timecard_header_id = tcGross.timecard_header_id
                                                                  AND tcGross.is_deleted = 0
                  UNION ALL
                  SELECT     tcHed.pay_sheet_id,
                             expense.expense_date AS work_start_date,
                             expense.expense_date AS work_end_date
                  FROM       #tmpkeys
                  INNER JOIN Capspay.Tc_Timecard_Header tcHed ON #tmpkeys.pay_sheet_id = tcHed.pay_sheet_id
                                                                 AND tcHed.is_deleted = 0
                  INNER JOIN Capspay.Tc_Expense expense ON tcHed.timecard_header_id = expense.timecard_header_id
                                                           AND expense.is_deleted = 0
                  UNION ALL
                  SELECT     tcHed.pay_sheet_id,
                             other.other_pay_date AS work_start_date,
                             other.other_pay_date AS work_end_date
                  FROM       #tmpkeys
                  INNER JOIN Capspay.Tc_Timecard_Header tcHed ON #tmpkeys.pay_sheet_id = tcHed.pay_sheet_id
                                                                 AND tcHed.is_deleted = 0
                  INNER JOIN Capspay.Tc_Other_Pay other ON tcHed.timecard_header_id = other.timecard_header_id
                                                           AND other.is_deleted = 0)pcGross ON sheet.pay_sheet_id = pcGross.pay_sheet_id
      INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                     AND tcHed.is_deleted = 0
      INNER JOIN Capspay.Em_Project_Employee proj_emp ON tched.project_employee_id = proj_emp.project_employee_id
      INNER JOIN Capspay.Em_Employee emp ON proj_emp.employee_id = emp.employee_id
      INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON sheet.eor_employee_id = eor_emp.eor_employee_id
      INNER JOIN Capspay.Eo_Eor_Employee_Master mast ON eor_emp.eor_employee_master_id = mast.eor_employee_master_id
      LEFT JOIN  Capspay.Ax_Agent agent ON eor_emp.agent_id = agent.agent_id
      INNER JOIN #tmpinvoice ON inv_grp.invoice_group_id = #tmpinvoice.idinvoice_group
      LEFT JOIN  Capspay.Aa_Employee_Type emp_type ON eor_emp.employee_type_id = emp_type.employee_type_id
                                                      AND emp_type.is_deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan_out ON sheet.eor_loan_out_corp_id = loan_out.eor_loan_out_corp_id
                                                          AND loan_out.is_deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Employee_W4_Fed w4_fed ON sheet.eor_employee_w4_fed_id = w4_fed.eor_employee_w4_fed_id
      LEFT JOIN  (SELECT     ps.pay_sheet_id,
                             w4_state_max.eor_employee_id,
                             MAX(w4_state_max.effective_date) AS max_effective_date
                  FROM       Capspay.Ps_Pay_Sheet ps
                  INNER JOIN Capspay.Eo_Eor_Employee_W4_State w4_state_max ON ps.eor_employee_id = w4_state_max.eor_employee_id
                  WHERE      w4_state_max.is_deleted = 0
                             AND CONVERT(DATE, w4_state_max.effective_date) <= ps.pay_date
                  GROUP      BY
                   ps.pay_sheet_id,
                   w4_state_max.eor_employee_id) w4_state_effective ON sheet.pay_sheet_id = w4_state_effective.pay_sheet_id
      LEFT JOIN  Capspay.Eo_Eor_Employee_W4_State w4_state ON sheet.pay_sheet_id = w4_state_effective.pay_sheet_id
                                                              AND w4_state_effective.eor_employee_id = w4_state.eor_employee_id
                                                              AND w4_state_effective.max_effective_date = w4_state.effective_date
      LEFT JOIN  Capspay.Eo_Eor_Employee_Address eor_emp_addr ON sheet.eor_employee_address_res_id = eor_emp_addr.eor_employee_address_id
      LEFT JOIN  Capspay.Su_Lookup w4lu ON w4lu.lookup_name = 'FED_FILING_STATUS'
                                           AND w4lu.value = w4_fed.filing_status
      LEFT JOIN  Capspay.Ax_Union_Local unionlocal ON tcHed.union_local_id = unionlocal.union_local_id
                                                      AND unionlocal.is_deleted = 0
      GROUP      BY
        sheet.pay_sheet_id;

      --  
      --  payments (much better perf. as a separate update)
      --
      UPDATE #tmpregister
      SET    payment_number = ISNULL(payment.payment_number, 1),
             payment_type = payment.payment_type,
             cchkno = CONCAT('', ISNULL(CAST(payment.check_number AS VARCHAR(30)), 'N/A')),
             check_status = payment.payment_status,
             nchkamt = CASE
                         WHEN payment.payment_type = 'C' THEN
                           payment.amount
                         ELSE
                           0
                       END
      FROM   #tmpregister reg
             INNER JOIN #tmpchkseq ON reg.pay_sheet_id = #tmpchkseq.idpay_sheet
             INNER JOIN Capspay.Ps_Payment payment ON reg.pay_sheet_id = payment.pay_sheet_id
                                                      AND #tmpchkseq.payment_number = payment.payment_number
                                                      AND payment.is_deleted = 0;

      --  SUM up Direct Deposits
      UPDATE #tmpregister
      SET    nepamt = payment.amount
      FROM   #tmpregister reg
             INNER JOIN(SELECT     #tmpkeys.pay_sheet_id,
                                   SUM(ISNULL(amount, 0)) AS amount
                        FROM       #tmpkeys
                        INNER JOIN Capspay.Ps_Payment pp ON #tmpkeys.pay_sheet_id = pp.pay_sheet_id
                                                            AND pp.is_deleted = 0
                        WHERE      pp.payment_type = 'D'
                        GROUP      BY
                         #tmpkeys.pay_sheet_id) payment ON reg.pay_sheet_id = payment.pay_sheet_id;

      --  
      --  additional checks
      --
      SELECT     #tmpregister.pay_sheet_id AS idpay_sheet,
                 aggregate_by,
                 caggregate,
                 cempno,
                 cempname,
                 dinvoice,
                 payment.payment_number,
                 payment.payment_type,
                 CONCAT('', ISNULL(CAST(payment.check_number AS VARCHAR(30)), 'N/A')) AS cchkno,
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
                 dhiredate,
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
                 am_creportuser,
                 am_ccompany,
                 am_ctitle,
                 paramstr
      INTO       #tmppayments
      FROM       #tmpregister
      INNER JOIN Capspay.Ps_Payment payment ON #tmpregister.pay_sheet_id = payment.pay_sheet_id
                                               AND payment.is_deleted = 0
      WHERE      CONCAT('', ISNULL(CAST(payment.check_number AS VARCHAR(30)), 'N/A')) != #tmpregister.cchkno
                 AND payment.payment_type != 'D';

      INSERT INTO #tmpregister
                  (pay_sheet_id,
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
                   dhiredate,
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
                   am_creportuser,
                   am_ccompany,
                   am_ctitle,
                   paramstr)
      SELECT idpay_sheet,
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
             dhiredate,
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
             am_creportuser,
             am_ccompany,
             am_ctitle,
             paramstr
      FROM   #tmppayments;

      --  -------------------------
      --  final resultset
      --  -------------------------
      --  
      --  output table
      --  
      CREATE TABLE #treport
        (
           idpay_sheet      BIGINT,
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
           dhiredate        DATETIME NULL,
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
           rownum           INT,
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
           checkcountlive   INT,
           checkcountdd     INT,
           checkcountmixed  INT,
           -- additional columns for AM variables
           am_creportuser   VARCHAR(50),
           am_ccompany      VARCHAR(100),
           am_ctitle        VARCHAR(50),
           paramstr         VARCHAR(255)
        );

      INSERT INTO #treport
      SELECT     #tmpregister.pay_sheet_id AS idPay_sheet,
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
                 dhiredate,
                 cmarry,
                 cmarryst,
                 nfallow,
                 nsallow,
                 cperfdesc,
                 cpayperiod,
                 cworkstate,
                 cchkno,
                 #tmpregister.payment_number,
                 ctrsno,
                 cbankno,
                 dcheck,
                 CAST((ISNULL(nchkamt, 0) + ISNULL(nepamt, 0)) AS DECIMAL(20, 2)) AS nnetamt,
                 nchkamt,
                 nepamt,
                 #tmpctab.rownum,
                 #tmpctab.pay_type_code AS cpaydesc,
                 #tmpctab.pay_work_state,
                 #tmpctab.pay_units AS nunits,
                 #tmpctab.pay_taxable_units AS ntaxunits,
                 #tmpctab.pay_nontaxable_units AS nntaxunits,
                 #tmpctab.pay_rate AS nrate,
                 #tmpctab.pay_amount AS npaid,
                 #tmpctab.ded_type_code AS cdedudesc,
                 #tmpctab.ded_amount AS ndedtrfamt,
                 #tmpctab.tax_ded_type_code AS cemptax,
                 #tmpctab.tax_ded_amount AS nemptaxamt,
                 #tmpctab.fr_type_code AS cemprtax,
                 #tmpctab.fr_amount AS nemprtaxamt,
                 NULL AS nswt,
                 #tmpctab.pay_taxable_gross AS nothtax,
                 #tmpctab.pay_nontaxable_gross AS nothntax,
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
                   WHEN(#tmpctab.rownum = 1
                        AND (ISNULL(nepamt, 0) = 0)) THEN
                     1
                   ELSE
                     0
                 END AS CheckCountLive,
                 CASE
                   WHEN(#tmpctab.rownum = 1
                        AND (ISNULL(nepamt, 0) != 0
                             AND ISNULL(nchkamt, 0) = 0)) THEN
                     1
                   ELSE
                     0
                 END AS CheckCountDD,
                 CASE
                   WHEN(#tmpctab.rownum = 1
                        AND (ISNULL(nepamt, 0) != 0
                             AND ISNULL(nchkamt, 0) != 0)) THEN
                     1
                   ELSE
                     0
                 END AS CheckCountMixed,
                 am_creportuser,
                 am_ccompany,
                 am_ctitle,
                 paramstr
      FROM       #tmpregister
      INNER JOIN #tmpchkseq ON #tmpregister.pay_sheet_id = #tmpchkseq.idpay_sheet
      LEFT JOIN  #tmpctab ON #tmpregister.pay_sheet_id = #tmpctab.idpay_sheet
                             AND #tmpregister.payment_number = #tmpchkseq.payment_number;

      SELECT *
      FROM   #treport
      ORDER  BY
        caggregate,
        CASE
          WHEN ISNULL(@Porderby, 'Check') = 'Check' THEN
            cchkno
          WHEN @Porderby = 'Employee Number' THEN
            cssn
          ELSE
            cempname
        END,
        dcheck,
        idpay_sheet,
        payment_number,
        rownum;

      --  ------------------------------
      --  cleanup
      --  ------------------------------
      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys;

      IF OBJECT_ID('tempdb..#tmpTx') IS NOT NULL
        DROP TABLE #tmptx;

      IF OBJECT_ID('tempdb..#tmpTx2') IS NOT NULL
        DROP TABLE #tmptx2;

      IF OBJECT_ID('tempdb..#tmpCTab') IS NOT NULL
        DROP TABLE #tmpctab;

      IF OBJECT_ID('tempdb..#tmpRegister') IS NOT NULL
        DROP TABLE #tmpregister;

      IF OBJECT_ID('tempdb..#tmpPayments') IS NOT NULL
        DROP TABLE #tmppayments;

      IF OBJECT_ID('tempdb..#tmpInvoice') IS NOT NULL
        DROP TABLE #tmpinvoice;

      IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport;

      IF OBJECT_ID('tempdb..#tmpChkSeq') IS NOT NULL
        DROP TABLE #tmpchkseq;

      IF OBJECT_ID('tempdb..#tmpCTab') IS NOT NULL
        DROP TABLE #tmpctab;

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id;

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id;
  END; 
