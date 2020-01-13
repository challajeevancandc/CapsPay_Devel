 CREATE PROCEDURE [CapsPay].[rp_aegempytdsum] @Pclient_From       VARCHAR(50),                                        
                                          @Pproject_From      VARCHAR(50),                                      
                                          @Pinvoicegroup_From VARCHAR(50),
                                          @Pinvoicegroup_To   VARCHAR(50),
                                          @Pinvoice_From      VARCHAR(50),
                                          @Pinvoice_To        VARCHAR(50),
                                          @Pssn_From          VARCHAR(50),
                                          @Pssn_To            VARCHAR(50),
                                          @Pinvoicedate_From  VARCHAR(50),
                                          @Pinvoicedate_To    VARCHAR(50),
                                          @Paggregateby       VARCHAR(50),
                                          @Pprintparams       SMALLINT,
                                          @Peor               BIGINT,
                                          @Puserid            BIGINT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      -- --------------------------------------------------------------------------------
      -- Development
      DECLARE @Paramstr VARCHAR(8000) --VARBINARY(8000)
      DECLARE @Username VARCHAR(100) --VARBINARY(8000)
      DECLARE @Eor VARCHAR(45) --VARBINARY(8000)
      DECLARE @Logo_Path VARCHAR(200) --VARBINARY(8000)
      DECLARE @Report_Title VARCHAR(20) --VARBINARY(8000)
      DECLARE @P_Year VARCHAR(10) --VARBINARY(8000)
      DECLARE @Rownumber VARCHAR(1) --VARBINARY(8000)
      DECLARE @Idpay_Sheet VARCHAR(1) --VARBINARY(8000)
      DECLARE @Sql NVARCHAR(Max)

      IF isnull(CONVERT(VARCHAR, @Peor), '') = '' -- running from CR, not Application
        BEGIN
            SET @Pclient_From = NULL
            SET @Pproject_From = NULL
            SET @Pinvoicegroup_From = 610

            SET @Pinvoicegroup_To = 610
            SET @Pinvoice_From = NULL
            SET @Pinvoice_To = NULL
            SET @Pinvoicedate_From = NULL
            SET @Pinvoicedate_To = NULL
            SET @Pssn_From = NULL
            SET @Pssn_To = NULL
            SET @Paggregateby = 'Invoice'
            SET @Peor = 1
            SET @Puserid = 8
            SET @Pprintparams = 1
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

      IF @Pproject_From IS NOT NULL
        BEGIN
            SET @Sql='INSERT INTO #tmp_project_id Select '
                     + REPLACE(@Pproject_From, ',', ' UNION ALL Select ')

            EXEC sp_executesql
              @Sql
        END

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      IF @Pclient_From IS NOT NULL
        BEGIN
            SET @Sql='INSERT INTO #tmp_client_id Select '
                     + REPLACE(@Pclient_From, ',', ' UNION ALL Select ')

            EXEC sp_executesql
              @Sql
        END

      --  ---------------------------
      --  check parameters
      --  ---------------------------
      --  default to 'Invoice' ** hard-coded to Invoice in AM
      IF @Paggregateby IS NULL
        SET @Paggregateby = 'Invoice'

      --
      --  Parameter/criteria string
      --
      SET @Paramstr = ''

      IF @Pclient_From IS NOT NULL
        SET @Paramstr = concat(@Paramstr, 'Client #: ', (SELECT     CONVERT(VARCHAR(Max), clc.am_customer_num)
                                                                    + ', '
                                                         FROM       Capspay.Cl_Client clc
                                                         INNER JOIN #tmp_client_id ON clc.client_id = #tmp_Client_Id.client_id
                                                         FOR Xml Path('')))

      IF @Pproject_From IS NOT NULL
        SET @Paramstr = concat(@Paramstr, 'Job #: ', (SELECT (SELECT     CONVERT(VARCHAR(Max), clp.proj_name) + ', '
                                                              FROM       Capspay.Cl_Project clp
                                                              INNER JOIN #tmp_project_id ON clp.project_id = #tmp_Project_Id.project_id
                                                              FOR Xml Path('')) AS project_name))

      IF @Pinvoicegroup_From IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Invoice Group: ', @Pinvoicegroup_From)

            IF @Pinvoicegroup_To IS NOT NULL
               AND @Pinvoicegroup_To != @Pinvoicegroup_From
              SET @Paramstr = concat(@Paramstr, ' to ', @Pinvoice_To, ';    ')
            ELSE
              SET @Paramstr = concat(@Paramstr, ';    ')
        END

      IF @Pinvoice_From IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Invoice: ', @Pinvoice_From)

            IF @Pinvoice_To IS NOT NULL
               AND @Pinvoice_To != @Pinvoice_From
              SET @Paramstr = concat(@Paramstr, ' to ', @Pinvoice_To, ';    ')
            ELSE
              SET @Paramstr = concat(@Paramstr, ';    ')
        END

      IF @Pssn_From IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Employee Number: ', @Pssn_From)

            IF @Pssn_To IS NOT NULL
               AND @Pssn_To != @Pssn_From
              SET @Paramstr = concat(@Paramstr, ' to ', @Pssn_To, ';    ')
            ELSE
              SET @Paramstr = concat(@Paramstr, ';    ')
        END

      IF @Pinvoicedate_From IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Invoice Date: ', format(CONVERT(DATE, @Pinvoicedate_From), 'MM/dd/yyyy'))

            IF @Pinvoicedate_To IS NOT NULL
               AND @Pinvoicedate_To != @Pinvoicedate_From
              SET @Paramstr = concat(@Paramstr, ' to ', format(CONVERT(DATE, @Pinvoicedate_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @Paramstr = concat(@Paramstr, ';    ')
        END

      IF @Paggregateby IS NOT NULL
        SET @Paramstr = concat(@Paramstr, 'Aggregate By: ', @Paggregateby, ';    ')

      --
      --  Variables/Temp tables 
      --
      SET @Username = (SELECT concat(isnull((usr.first_name), ''), ' ', isnull((usr.last_name), ''))
                       FROM   Capspay.Sys_Security_User usr
                       WHERE  usr.security_user_id = @Puserid)
      SET @Eor = (SELECT corp_name
                  FROM   Capspay.Aa_Eor
                  WHERE  eor_id = @Peor)
      SET @Logo_Path = (SELECT isnull(logo_path, 'CAPSUniversalLogo.jpg')
                        FROM   Capspay.Aa_Eor
                        WHERE  eor_id = @Peor)
      SET @Report_Title = 'EMPLOYEE YTD SUMMARY'

      --  need to set the year
      --  default to current year (if no dates)
      IF isnull(@Pinvoicedate_From, '') = ''
        SET @P_Year = (SELECT DATEPART(Yy, GETDATE())) --YEAR(CAST(CONVERT(VARCHAR, GETDATE(), 10) AS DATE)))
      ELSE
        SET @P_Year = (SELECT DATEPART(Yy, @Pinvoicedate_From))

      --  over-ride if invoice or batch entered
      IF isnull(@Pinvoice_From, '') != ''
        SET @P_Year = (SELECT     DISTINCT
                                  YEAR(prig.pay_date)
                       FROM       Capspay.Pr_Invoice_Group prig
                       INNER JOIN Capspay.Pr_Invoice pri ON prig.invoice_group_id = pri.invoice_group_id
                                                            AND pri.is_deleted = 0
                                                            AND prig.is_deleted = 0
                       INNER JOIN Capspay.Pa_Batch pab ON pri.invoice_id = pab.invoice_id
                                                          AND pab.is_deleted = 0
                       WHERE      pri.invoice_num = @Pinvoice_From)

      IF OBJECT_ID('tempdb..#tmpKey') IS NOT NULL
        DROP TABLE #tmpkey

      IF OBJECT_ID('tempdb..#tmpKey2') IS NOT NULL
        DROP TABLE #tmpkey2

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#tmpKeysEE') IS NOT NULL
        DROP TABLE #tmpkeysee

      IF OBJECT_ID('tempdb..#tmpTx') IS NOT NULL
        DROP TABLE #tmptx

      IF OBJECT_ID('tempdb..#tmpTx2') IS NOT NULL
        DROP TABLE #tmptx2

      IF OBJECT_ID('tempdb..#tmpCTab') IS NOT NULL
        DROP TABLE #tmpctab

      IF OBJECT_ID('tempdb..#tmpClientRptTotals') IS NOT NULL
        DROP TABLE #tmpclientrpttotals

      IF OBJECT_ID('tempdb..#tmpRegister') IS NOT NULL
        DROP TABLE #tmpregister

      IF OBJECT_ID('tempdb..#tmpPayments') IS NOT NULL
        DROP TABLE Tmppayments

      IF OBJECT_ID('tempdb..#tmpInvoice') IS NOT NULL
        DROP TABLE #tmpinvoice

      IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport

      --  -----------------------------------
      --  temp tables and variables
      --  -----------------------------------
      SET @Rownumber = 1
      SET @Idpay_Sheet = 0

      CREATE TABLE #tmpctab
        (
           idtable              BIGINT IDENTITY,
           idclient             BIGINT,
           ideor_employee       BIGINT,
           rownum               BIGINT,
           pay_type_code        VARCHAR(50),
           pay_sort_order       VARCHAR(10),
           pay_cost_code        VARCHAR(100),
           pay_work_state       VARCHAR(20),
           pay_units            DECIMAL(16, 4),
           pay_rate             DECIMAL(16, 6),
           pay_amount           DECIMAL(16, 2),
           pay_taxable_gross    DECIMAL(16, 2),
           pay_nontaxable_gross DECIMAL(16, 2),
           pay_taxable_units    DECIMAL(16, 2),
           pay_nontaxable_units DECIMAL(16, 2),
           ded_type_code        VARCHAR(50),
           ded_cost_code        VARCHAR(100),
           ded_amount           DECIMAL(10, 2),
           tax_ded_type_code    VARCHAR(100),
           tax_ded_cost_code    VARCHAR(100),
           tax_ded_amount       DECIMAL(10, 2),
           fr_type_code         VARCHAR(200),
           fr_cost_code         VARCHAR(100),
           fr_amount            DECIMAL(10, 2),
           PRIMARY KEY(idtable)
        )

      CREATE TABLE #tmptx
        (
           idtable              BIGINT IDENTITY,
           idclient             BIGINT,
           ideor_employee       BIGINT,
           tx_type              VARCHAR(10),
           tx_order             BIGINT,
           rownum               BIGINT NULL,
           tx_item              VARCHAR(100),
           work_state           VARCHAR(20),
           tx_units             DECIMAL(10, 4),
           tx_rate              DECIMAL(18, 4),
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
      SELECT     DISTINCT
                 inv_grp.client_id AS idClient,
                 inv_grp.invoice_group_id AS idInvoice_group,
                 sheet.pay_sheet_id AS idpay_sheet,
                 sheet.eor_employee_id AS ideor_employee
      INTO       #tmpkey
      FROM       Capspay.Pr_Invoice_Group inv_grp
      INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                           AND batch.is_deleted = 0
      --  capture all invoices/batches when a single invoice number/batch is supplied            
      INNER JOIN Capspay.Pr_Invoice inv2 ON inv_grp.invoice_group_id = inv2.invoice_group_id
                                            AND inv2.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch batch2 ON inv2.invoice_id = batch2.invoice_id
                                            AND batch2.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.invoice_group_id = inv_grp.invoice_group_id
                                               AND inv_grp.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON sheet.pay_sheet_id = tcHeader.pay_sheet_id
                                                        AND tcHeader.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON inv_grp.project_id = proj.project_id
      INNER JOIN Capspay.Cl_Client cli ON inv_grp.client_id = cli.client_id
      INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON sheet.eor_employee_id = eor_emp.eor_employee_id
      INNER JOIN Capspay.Eo_Eor_Employee_Master mast ON eor_emp.eor_employee_master_id = mast.eor_employee_master_id
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON proj.client_prod_job_num_id = cliProd.client_prod_job_num_id
      WHERE      inv_grp.eor_id = @Peor
                 AND (@Pinvoicegroup_From IS NULL
                       OR (inv_grp.invoice_group_id >= @Pinvoicegroup_From
                           AND inv_grp.invoice_group_id <= @Pinvoicegroup_To))
                 AND (@Pinvoice_From IS NULL
                       OR (inv.invoice_num >= @Pinvoice_From
                           AND inv.invoice_num <= @Pinvoice_To))
                 AND (@Pssn_From IS NULL
                       OR (mast.ssn >= @Pssn_From
                           AND mast.ssn <= @Pssn_To))
                 AND (@Pclient_From IS NULL
                       OR (cli.client_id IN (SELECT *
                                             FROM   #tmp_client_id)))
                 AND (@Pproject_From IS NULL
                       OR (proj.project_id IN (SELECT *
                                               FROM   #tmp_project_id)))
                 AND (@Pinvoicedate_From IS NULL
                       OR (inv_grp.pay_date >= @Pinvoicedate_From
                           AND inv_grp.pay_date <= @Pinvoicedate_To))
                 AND sheet.Pay_Year = @P_Year
				 AND inv_grp.is_finalized = 1
                 AND inv_grp.is_deleted = 0

      SELECT idclient,
             ideor_employee
      INTO   #tmpkeysee
      FROM   #tmpkey
      GROUP  BY
        idclient,
        ideor_employee

      SELECT     DISTINCT
                 prig.client_id AS idClient,
                 NULL AS idInvoice_group,
                 pps.eor_employee_id AS ideor_employee,
                 pps.pay_sheet_id AS idpay_sheet
      INTO       #tmpkeys
      FROM       #tmpkeysee
      INNER JOIN Capspay.Pr_Invoice_Group prig ON #tmpkeysee.idclient = prig.client_id
                                                  AND prig.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet pps ON prig.invoice_group_id = pps.invoice_group_id
                                             AND #tmpkeysee.ideor_employee = pps.eor_employee_id
                                             AND pps.is_deleted = 0
      WHERE      pps.pay_year = @P_Year
                 AND prig.is_finalized = 1

      --  --------------------------------------------------------
      --  Transaction Detail
      --  --------------------------------------------------------
      --  -------------------------------
      --  Gross pay
      --  -------------------------------
      INSERT INTO #tmptx
                  (idclient,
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
      SELECT idclient,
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
                   WHEN isnull(is_taxable, 1) = 0 THEN
                     pay_units
                   ELSE
                     0
                 END) AS pay_nontaxable_units
      FROM   (SELECT     #tmpkeys.idclient,
                         #tmpkeys.ideor_employee,
                         'PAY' AS tx_type,
                         pt.description,
                         tcGross.work_state,
                         tcGross.g_hours AS pay_units,
                         tcGross.g_calc_pay_rate AS calc_rate,
                         pt.sort_order,
                         pt.pay_type,
                         tcGross.g_gross AS pay_amount,
                         tcGross.work_start_date AS work_start_date,
                         tcGross.work_end_date AS work_end_date,
                         pt.is_taxable
              FROM       #tmpkeys
              INNER JOIN Capspay.Tc_Timecard_Header tcHed ON #tmpkeys.idpay_sheet = tcHed.pay_sheet_id
                                                             AND tcHed.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Gross tcGross ON tcHed.timecard_header_id = tcGross.timecard_header_id
                                                              AND tcGross.is_deleted = 0
              LEFT JOIN  Capspay.Pr_Pay_Type pt ON tcGross.pay_type_id = pt.pay_type_id
              UNION ALL
              SELECT     #tmpkeys.idclient,
                         #tmpkeys.ideor_employee,
                         'PAY' AS tx_type,
                         pt.description,
                         expense.work_state,
                         expense.expense_quantity AS pay_units,
                         expense.expense_rate AS calc_rate,
                         pt.sort_order,
                         pt.pay_type,
                         expense.expense_amount AS pay_amount,
                         expense.expense_date AS work_start_date,
                         expense.expense_date AS work_end_date,
                         pt.is_taxable
              FROM       #tmpkeys
              INNER JOIN Capspay.Tc_Timecard_Header tcHed ON #tmpkeys.idpay_sheet = tcHed.pay_sheet_id
                                                             AND tcHed.is_deleted = 0
              INNER JOIN Capspay.Tc_Expense expense ON tcHed.timecard_header_id = expense.timecard_header_id
                                                       AND expense.is_deleted = 0
              LEFT JOIN  Capspay.Pr_Pay_Type pt ON expense.pay_type_id = pt.pay_type_id
              UNION ALL
              SELECT     #tmpkeys.idclient,
                         #tmpkeys.ideor_employee,
                         'PAY' AS tx_type,
                         pt.description,
                         other.work_state,
                         other.other_pay_quantity AS pay_units,
                         other.other_pay_rate AS calc_rate,
                         pt.sort_order,
                         pt.pay_type,
                         other.other_pay_total_gross AS pay_amount,
                         other.other_pay_date AS work_start_date,
                         other.other_pay_date AS work_end_date,
                         pt.is_taxable
              FROM       #tmpkeys
              INNER JOIN Capspay.Tc_Timecard_Header tcHed ON #tmpkeys.idpay_sheet = tcHed.pay_sheet_id
                                                             AND tcHed.is_deleted = 0
              INNER JOIN Capspay.Tc_Other_Pay other ON tcHed.timecard_header_id = other.timecard_header_id
                                                       AND other.is_deleted = 0
              LEFT JOIN  Capspay.Pr_Pay_Type pt ON other.pay_type_id = pt.pay_type_id)zz
      GROUP  BY
        idclient,
        ideor_employee,
        description,
        work_state,
        calc_rate
      ORDER  BY
        pay_sort,
        description,
        work_state,
        calc_rate

      --  -------------------------------
      --  Employee Deductions
      --  -------------------------------
      --  
      --  Deductions - employee tax
      --  
      INSERT INTO #tmptx
                  (idclient,
                   ideor_employee,
                   tx_type,
                   tx_item,
                   sort_order,
                   tx_amount)
      SELECT     #tmpkeys.idclient,
                 #tmpkeys.ideor_employee,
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
                     concat('SDI (', emp_tax.state, ')')
                   WHEN taxType.is_local = 1
                        AND isnull(taxType.tax_type, '') LIKE '%-CITY-%' THEN
                     concat(isnull(sul.loc_code, SUBSTRING(taxType.description, 1, 10)), '- LOCAL W/H')
                   ELSE
                     concat(emp_tax.state, '-', COALESCE(sul.loc_code, taxType.description))
                 END AS tx_item,
                 concat(CASE
                          WHEN taxType.is_fed = 1 THEN
                            'Aa-'
                          WHEN taxType.is_state = 1 THEN
                            'Ab-'
                          WHEN taxType.is_local = 1 THEN
                            'Ac-'
                        END, isnull((taxType.sort_order), '')) AS tax_sort,
                 SUM(isnull(emp_tax.amount, 0))
      FROM       #tmpkeys
      INNER JOIN Capspay.Tc_Timecard_Header tched ON #tmpkeys.idpay_sheet = tched.pay_sheet_id
                                                     AND tched.is_deleted = 0
      INNER JOIN Capspay.Ps_Eor_Tax emp_tax ON tched.timecard_header_id = emp_tax.timecard_header_id
                                               AND emp_tax.is_employee_tax = 1
                                               AND emp_tax.is_deleted = 0
      INNER JOIN Capspay.Pr_Tax_Type taxType ON emp_tax.tax_type_id = taxType.tax_type_id
                                                AND taxType.is_deleted = 0
      LEFT JOIN  Capspay.Su_Location sul ON sul.geocode = emp_tax.geocode
      GROUP      BY
        #tmpkeys.idclient,
        #tmpkeys.ideor_employee,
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
            concat(isnull(sul.loc_code, SUBSTRING(taxType.description, 1, 10)), '- LOCAL W/H')
          ELSE
            concat(emp_tax.state, '-', COALESCE(sul.loc_code, taxType.description))
        END,
        concat(CASE
                 WHEN taxType.is_fed = 1 THEN
                   'Aa-'
                 WHEN taxType.is_state = 1 THEN
                   'Ab-'
                 WHEN taxType.is_local = 1 THEN
                   'Ac-'
               END, isnull((taxType.sort_order), ''))
      ORDER      BY
        tax_sort,
        tx_item

      --  
      --  Deductions - regular
      --
      INSERT INTO #tmptx
                  (idclient,
                   ideor_employee,
                   tx_type,
                   tx_item,
                   sort_order,
                   tx_amount)
      SELECT     #tmpkeys.idclient,
                 #tmpkeys.ideor_employee,
                 'DED',
                 ded_type.description,
                 'B',--    ded_type.sort_order,
                 SUM(isnull(ded.amount, 0))
      FROM       #tmpkeys
      INNER JOIN Capspay.Tc_Timecard_Header tcHed ON #tmpkeys.idpay_sheet = tcHed.pay_sheet_id
                                                     AND tcHed.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Deduction ded ON tcHed.timecard_header_id = ded.timecard_header_id
                                                      AND ded.is_deleted = 0
                                                      AND ded.is_not_taken = 0
      INNER JOIN Capspay.Pr_Deduction_Type ded_type ON ded.deduction_type_id = ded_type.deduction_type_id
      GROUP      BY
        #tmpkeys.idclient,
        #tmpkeys.ideor_employee,
        ded_type.description
      ORDER      BY
        ded_type.description

      --  
      --  Deductions - garnishments
      --
      INSERT INTO #tmptx
                  (idclient,
                   ideor_employee,
                   tx_type,
                   tx_item,
                   sort_order,
                   tx_amount)
      SELECT     #tmpkeys.idclient,
                 #tmpkeys.ideor_employee,
                 'DED' AS tx_type,
                 garnType.garnishment_type,
                 'C' AS sort_order,
                 SUM(isnull(garn.amount, 0)) AS tx_amount
      FROM       #tmpkeys
      INNER JOIN Capspay.Ps_Deduction garn ON #tmpkeys.idpay_sheet = garn.pay_sheet_id
                                              AND garn.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Garnishment eo_garn ON garn.eor_employee_garnishment_id = eo_garn.eor_employee_garnishment_id
      INNER JOIN Capspay.Pr_Garnishment_Type garnType ON eo_garn.garnishment_type_id = garnType.garnishment_type_id
      GROUP      BY
        #tmpkeys.idclient,
        #tmpkeys.ideor_employee,
        garnType.garnishment_type
      ORDER      BY
        garnType.garnishment_type

      --  
      --  Deductions - trusts
      --
      INSERT INTO #tmptx
                  (idclient,
                   ideor_employee,
                   tx_type,
                   tx_item,
                   sort_order,
                   tx_amount)
      SELECT     #tmpkeys.idclient,
                 #tmpkeys.ideor_employee,
                 'DED' AS tx_type,
                 COALESCE(vendor.vendor_name, 'Trust Fund'),
                 'D' AS sort_order,
                 SUM(isnull(trust.amount, 0)) AS tx_amount
      FROM       #tmpkeys
      INNER JOIN Capspay.Ps_Deduction trust ON #tmpkeys.idpay_sheet = trust.pay_sheet_id
                                               AND trust.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Minor_Trust_Fund eo_trust ON trust.eor_employee_minor_trust_fund_id = eo_trust.eor_employee_minor_trust_fund_id
      LEFT JOIN  Capspay.Pr_Vendor vendor ON eo_trust.pr_vendor_id = vendor.pr_vendor_id
      GROUP      BY
        #tmpkeys.idclient,
        #tmpkeys.ideor_employee,
        vendor.vendor_name
      ORDER      BY
        vendor.vendor_name

      -- -------------------------------------
      --  Employer fringes
      -- ------------------------------------
      --
      --  Taxes
      --
      INSERT INTO #tmptx
                  (idclient,
                   ideor_employee,
                   tx_type,
                   tx_item,
                   sort_order,
                   tx_amount)
      SELECT     #tmpkeys.idclient,
                 #tmpkeys.ideor_employee,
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
                 concat(CASE
                          WHEN taxType.is_fed = 1 THEN
                            'Aa-'
                          WHEN taxType.is_state = 1 THEN
                            'Ab-'
                          WHEN taxType.is_local = 1 THEN
                            'Ac-'
                        END, isnull(taxType.sort_order, '')) AS tax_sort,
                 SUM(isnull(billing.amount, 0))
      FROM       #tmpkeys
      INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON #tmpkeys.idpay_sheet = tcHeader.pay_sheet_id
                                                        AND tcHeader.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Billing_Tax billing ON tcHeader.timecard_header_id = billing.timecard_header_id
                                                            AND billing.is_deleted = 0
      INNER JOIN Capspay.Pr_Tax_Type taxType ON billing.tax_type_id = taxType.tax_type_id
                                                AND taxType.is_employer = 1
      GROUP      BY
        #tmpkeys.idclient,
        #tmpkeys.ideor_employee,
        concat(CASE
                 WHEN taxType.is_fed = 1 THEN
                   'Aa-'
                 WHEN taxType.is_state = 1 THEN
                   'Ab-'
                 WHEN taxType.is_local = 1 THEN
                   'Ac-'
               END, isnull((taxType.sort_order), '')),
        CASE
          WHEN isnull((taxType.tax_type), '') LIKE '%ER_FICA%' THEN
            'FICA ER'
          WHEN isnull((taxType.tax_type), '') LIKE '%ER_MEDI%' THEN
            'MEDI ER'
          WHEN isnull((taxType.tax_type), '') LIKE '%ER_FUTA%' THEN
            'FUI'
          WHEN isnull((taxType.tax_type), '') LIKE '%ER_SUTA%' THEN
            concat('SUI-', COALESCE(billing.work_state, SUBSTRING(taxType.description, 1, 10)))
          WHEN taxType.is_local = 1
               AND isnull((taxType.tax_type), '') LIKE '%-CITY-%' THEN
            concat(taxType.description, '- LOCAL W/H')
          ELSE
            concat(billing.state, '-', taxType.description)
        END

      --,CONCAT(CASE WHEN taxType.is_fed = 1 THEN 'Aa-'
      --	  WHEN taxType.is_state = 1 THEN 'Ab-' 
      --	  WHEN taxType.is_local = 1 THEN 'Ac-' 
      --	  END , isnull(taxType.sort_order, ''))
      -- 
      --  Union Fringes
      --
      INSERT INTO #tmptx
                  (idclient,
                   ideor_employee,
                   tx_type,
                   tx_item,
                   sort_order,
                   tx_amount)
      SELECT     #tmpkeys.idclient,
                 #tmpkeys.ideor_employee,
                 'FR',
                 isnull((frType.fringe_sub_type), ''),
                 concat('B', frType.print_order) AS pw_order,
                 SUM(isnull(billing.fringe_amount, 0))
      FROM       #tmpkeys
      INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON #tmpkeys.idpay_sheet = tcHeader.pay_sheet_id
                                                        AND tcHeader.is_deleted = 0
      INNER JOIN Capspay.Tc_Fringe billing ON tcHeader.timecard_header_id = billing.timecard_header_id
                                              AND billing.is_deleted = 0
      INNER JOIN Capspay.Fr_Fringe_Line frLine ON billing.fr_fringe_line_id = frLine.fr_fringe_line_id
                                                  AND frLine.is_bill_to_client = 1
      INNER JOIN Capspay.Fr_Fringe_Type frType ON frLine.fr_fringe_type_id = frType.fr_fringe_type_id
      WHERE      frType.is_holiday = 0
                 AND frType.is_vacation = 0
      GROUP      BY
        #tmpkeys.idclient,
        #tmpkeys.ideor_employee,
        concat('B', frType.print_order),
        isnull((frType.fringe_sub_type), '')

      --
      --  W/C 
      --
      INSERT INTO #tmptx
                  (idclient,
                   ideor_employee,
                   tx_type,
                   tx_item,
                   sort_order,
                   tx_amount)
      SELECT     #tmpkeys.idclient,
                 #tmpkeys.ideor_employee,
                 'FR',
                 CASE
                   WHEN isnull((billing.work_state), '') != '' THEN
                     concat(billing.description, ' - ', billing.work_state)
                   ELSE
                     billing.description
                 END AS tx_item,
                 'D' AS fee_sort,
                 SUM(isnull(billing.amount, 0))
      FROM       #tmpkeys
      INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON #tmpkeys.idpay_sheet = tcHeader.pay_sheet_id
                                                        AND tcHeader.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Billing_Workers_Comp billing ON tcHeader.timecard_header_id = billing.timecard_header_id
                                                                     AND billing.is_deleted = 0
      GROUP      BY
        #tmpkeys.idclient,
        #tmpkeys.ideor_employee,
        CASE
          WHEN isnull((billing.work_state), '') != '' THEN
            concat(billing.description, ' - ', billing.work_state)
          ELSE
            billing.description
        END

      --
      --  Fees
      --
      INSERT INTO #tmptx
                  (idclient,
                   ideor_employee,
                   tx_type,
                   tx_item,
                   sort_order,
                   tx_amount)
      SELECT     #tmpkeys.idclient,
                 #tmpkeys.ideor_employee,
                 'FR',
                 CASE
                   WHEN isnull((billing.work_state), '') != '' THEN
                     concat(billing.description, ' - ', billing.work_state)
                   ELSE
                     billing.description
                 END AS tx_item,
                 'D' AS fee_sort,
                 SUM(isnull(billing.amount, 0))
      FROM       #tmpkeys
      INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON #tmpkeys.idpay_sheet = tcHeader.pay_sheet_id
                                                        AND tcHeader.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Billing_Fee billing ON tcHeader.timecard_header_id = billing.timecard_header_id
                                                            AND billing.is_deleted = 0
      GROUP      BY
        #tmpkeys.idclient,
        #tmpkeys.ideor_employee,
        CASE
          WHEN isnull((billing.work_state), '') != '' THEN
            concat(billing.description, ' - ', billing.work_state)
          ELSE
            billing.description
        END

      -- 
      --  Non-wage compensation
      -- 
      INSERT INTO #tmptx
                  (idclient,
                   ideor_employee,
                   tx_type,
                   tx_item,
                   sort_order,
                   tx_amount)
      SELECT     #tmpkeys.idclient,
                 #tmpkeys.ideor_employee,
                 'FR',
                 CASE
                   WHEN isnull((billing.work_state), '') != '' THEN
                     concat(dedType.description, ' - ', billing.work_state)
                   ELSE
                     dedType.description
                 END AS tx_item,
                 'E' AS sort_order,
                 SUM(isnull(billing.amount, 0))
      FROM       #tmpkeys
      INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON #tmpkeys.idpay_sheet = tcHeader.pay_sheet_id
                                                        AND tcHeader.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Billing_Deduction billing ON tcHeader.timecard_header_id = billing.timecard_header_id
                                                                  AND billing.is_deleted = 0
      INNER JOIN Capspay.Pr_Deduction_Type dedType ON billing.deduction_type_id = dedType.deduction_type_id
      GROUP      BY
        #tmpkeys.idclient,
        #tmpkeys.ideor_employee,
        CASE
          WHEN isnull((billing.work_state), '') != '' THEN
            concat(dedType.description, ' - ', billing.work_state)
          ELSE
            dedType.description
        END

      --  ---------------------------
      --  Summary Data
      --  ---------------------------
      --
      --  Invoice work dates
      --
      SELECT ideor_employee,idClient,
             MIN(work_start_date) AS inv_min_work_date,
             MAX(work_end_date) AS inv_max_work_date
      INTO   #tmpinvoice
      FROM   (SELECT     ideor_employee,idClient,
                         MIN(tcGross.work_start_date) AS work_start_date,
                         MAX(tcGross.work_end_date) AS work_end_date
              FROM       #tmpkey
              INNER JOIN Capspay.Ps_Pay_Sheet sheet ON #tmpkey.idinvoice_group = sheet.invoice_group_id
                                                       AND sheet.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Header tcHed ON sheet.pay_sheet_id = tched.pay_sheet_id
                                                             AND tched.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Gross tcgross ON tched.timecard_header_id = tcGross.timecard_header_id
                                                              AND tcGross.is_deleted = 0
              GROUP      BY
                ideor_employee,idClient
              UNION ALL
              SELECT     ideor_employee,idClient,
                         MIN(expense.expense_date) AS work_start_date,
                         MAX(expense.expense_date) AS work_end_date
              FROM       #tmpkey
              INNER JOIN Capspay.Ps_Pay_Sheet sheet ON #tmpkey.idinvoice_group = sheet.invoice_group_id
                                                       AND sheet.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Header tcHed ON sheet.pay_sheet_id = tched.pay_sheet_id
                                                             AND tched.is_deleted = 0
              INNER JOIN Capspay.Tc_Expense expense ON tched.timecard_header_id = expense.timecard_header_id
                                                       AND expense.is_deleted = 0
              GROUP      BY
                ideor_employee,idClient
              UNION ALL
              SELECT     ideor_employee,idClient,
                         MIN(other.other_pay_date) AS work_start_date,
                         MAX(other.other_pay_date) AS work_end_date
              FROM       #tmpkey
              INNER JOIN Capspay.Ps_Pay_Sheet sheet ON #tmpkey.idinvoice_group = sheet.invoice_group_id
                                                       AND sheet.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Header tcHed ON sheet.pay_sheet_id = tched.pay_sheet_id
                                                             AND tched.is_deleted = 0
              INNER JOIN Capspay.Tc_Other_Pay other ON tched.timecard_header_id = other.timecard_header_id
                                                       AND other.is_deleted = 0
              GROUP      BY
                ideor_employee,idClient)zz
      GROUP  BY
        ideor_employee,idClient

      --
      --  report summary (REPTOT)
      --
      SELECT idclient,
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
      INTO   #tmpclientrpttotals
      FROM   #tmptx
      GROUP  BY
        idclient,
        tx_type,
        sort_order,
        tx_item

      INSERT #tmptx
             (idclient,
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
      SELECT idclient,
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
      FROM   #tmpclientrpttotals
      ORDER  BY
        idclient,
        tx_type,
        sort_order,
        tx_item

      --  ------------------------------
      --  cross-tab
      --  -----------------------------  
      --  remove rows with 0 amount
      DELETE FROM #tmptx
      WHERE  tx_amount = 0

      --
      --  work-around for issue with referencing temp table more than once in same query: clone the table
      --
      -- INSERT INTO tmpTx2
      SELECT *
      INTO   #tmptx2
      FROM   #tmptx

      --
      --  create a sequence number within the pay sheet
      --
      UPDATE #tmptx
      SET    rownum = (SELECT COUNT(*)
                       FROM   #tmptx2 t2
                       WHERE  t2.idclient = #tmptx.idclient
                              AND t2.ideor_employee = #tmptx.ideor_employee
                              AND t2.tx_type = #tmptx.tx_type
                              AND t2.idtable <= #tmptx.idtable);

      UPDATE #tmptx2
      SET    rownum = (SELECT COUNT(*)
                       FROM   #tmptx t2
                       WHERE  t2.idclient = #tmptx2.idclient
                              AND t2.ideor_employee = #tmptx2.ideor_employee
                              AND t2.tx_type = #tmptx2.tx_type
                              AND t2.idtable <= #tmptx2.idtable);

      --
      --  create cross-tab result set (Pay, Ded, Tax and Billing items side-by-side)
      --
      INSERT #tmpctab
             (idclient,
              ideor_employee,
              rownum)
      SELECT    t1.idclient,
                t1.ideor_employee,
                COALESCE(t1.rownum, t2.rownum) AS sequence
      FROM      #tmptx t1
      LEFT JOIN #tmptx2 t2 ON t1.idclient = t2.idclient
                              AND t1.ideor_employee = t2.ideor_employee
                              AND t1.rownum = t2.rownum
      GROUP     BY
        t1.idclient,
        t1.ideor_employee,
        COALESCE(t1.rownum, t2.rownum)

      UPDATE #tmpctab
      SET    pay_type_code = t1.tx_item,
             pay_work_state = t1.work_state,
             pay_units = t1.tx_units,
             pay_rate = t1.tx_rate,
             pay_amount = t1.tx_amount,
             pay_taxable_gross = t1.pay_taxable_gross,
             pay_nontaxable_gross = t1.pay_nontaxable_gross,
             pay_taxable_units = t1.pay_taxable_units,
             pay_nontaxable_units = t1.pay_nontaxable_units
      FROM   #tmpctab tr,
             #tmptx t1
      WHERE  tr.idclient = t1.idclient
             AND tr.ideor_employee = t1.ideor_employee
             AND tr.rownum = t1.rownum
             AND t1.tx_type = 'PAY'

      UPDATE #tmpctab
      SET    ded_type_code = t1.tx_item,
             ded_amount = t1.tx_amount
      FROM   #tmpctab,
             #tmptx t1
      WHERE  #tmpctab.idclient = t1.idclient
             AND #tmpctab.ideor_employee = t1.ideor_employee
             AND #tmpctab.rownum = t1.rownum
             AND t1.tx_type = 'DED';

      UPDATE #tmpctab
      SET    tax_ded_type_code = t1.tx_item,
             tax_ded_amount = t1.tx_amount
      FROM   #tmpctab,
             #tmptx t1
      WHERE  #tmpctab.idclient = t1.idclient
             AND #tmpctab.ideor_employee = t1.ideor_employee
             AND #tmpctab.rownum = t1.rownum
             AND t1.tx_type = 'DEDTAX';

      UPDATE #tmpctab
      SET    fr_type_code = t1.tx_item,
             fr_amount = t1.tx_amount
      FROM   #tmpctab,
             #tmptx t1
      WHERE  #tmpctab.idclient = t1.idclient
             AND #tmpctab.ideor_employee = t1.ideor_employee
             AND #tmpctab.rownum = t1.rownum
             AND t1.tx_type = 'FR';

      --  ---------------------------------
      --  employee info for selected Invoice(s)
      --  ---------------------------------
      SELECT DISTINCT
             idclient,
             idinvoice_group,
             idpay_sheet,
             ideor_employee
      INTO   #tmpkey2
      FROM   #tmpkey

      SELECT     DISTINCT
                 inv_grp.client_id AS idClient,
                 sheet.eor_employee_id AS ideor_Employee,
                 'DETAIL' AS crectype,
                 STUFF((SELECT     DISTINCT
                                   concat(',', tt3.invoice_num)
                        FROM       #tmpkey tt0
                        INNER JOIN Capspay.Ps_Pay_Sheet tt1 ON tt0.idpay_sheet = tt1.Pay_Sheet_Id
                                                               AND tt1.is_deleted = 0
                        INNER JOIN Capspay.Pr_Invoice_Group tt2 ON tt1.invoice_group_id = tt2.invoice_group_id
                                                                   AND tt2.is_deleted = 0
                        INNER JOIN Capspay.Pr_Invoice tt3 ON tt2.invoice_group_id = tt3.invoice_group_id
                                                             AND tt3.is_deleted = 0
                        WHERE      sheet.eor_employee_id = tt1.eor_employee_id
                        ORDER      BY
                         concat(',', tt3.invoice_num)
                        FOR Xml Path('')), 1, 1, '') AS caggregate,
                 STUFF((SELECT     DISTINCT
                                   concat(',', iproj.job_number)
                                                FROM       #tmpkey ttk
                        INNER JOIN Capspay.Ps_Pay_Sheet pps ON ttk.idpay_sheet = pps.Pay_Sheet_Id
                                                               AND pps.is_deleted = 0
                        INNER JOIN Capspay.Pr_Invoice_Group prig ON pps.invoice_group_id = prig.invoice_group_id
                                                                    AND prig.is_deleted = 0
                        INNER JOIN Capspay.Pr_Invoice pri ON prig.invoice_group_id = pri.invoice_group_id
                                                             AND pri.is_deleted = 0
                        INNER JOIN Capspay.Pa_Batch pb1 ON pri.invoice_id = pb1.invoice_id
                                                           AND pb1.is_deleted = 0
		                INNER JOIN CapsPay.Cl_Project iproj ON iproj.Project_Id = pb1.Project_Id AND iproj.Is_Deleted=0
                        WHERE      sheet.eor_employee_id = pps.eor_employee_id
                        ORDER      BY
                         concat(',', iproj.job_number)
                        FOR Xml Path('')), 1, 1, '') AS cjobno,
                 STUFF((SELECT     DISTINCT
                                   concat(',', pb1.batch_id)
                        FROM       #tmpkey ttk				    
                        INNER JOIN Capspay.Ps_Pay_Sheet pps ON ttk.idpay_sheet = pps.Pay_Sheet_Id
                                                               AND pps.is_deleted = 0
                        INNER JOIN Capspay.Pr_Invoice_Group prig ON pps.invoice_group_id = prig.invoice_group_id
                                                                    AND prig.is_deleted = 0
                        INNER JOIN Capspay.Pr_Invoice pri ON prig.invoice_group_id = pri.invoice_group_id
                                                             AND pri.is_deleted = 0
                        INNER JOIN Capspay.Pa_Batch pb1 ON pri.invoice_id = pb1.invoice_id
                                                           AND pb1.is_deleted = 0
                        WHERE      sheet.eor_employee_id = pps.eor_employee_id
                                   AND pb1.is_deleted = 0
                        ORDER      BY
                         concat(',', pb1.batch_id)
                        FOR Xml Path('')), 1, 1, '') AS cinvtrans,
                 STUFF((SELECT     DISTINCT
                                   concat(',', tt2.Pay_Date)
                        FROM       #tmpkey tt0
                        INNER JOIN Capspay.Ps_Pay_Sheet tt1 ON tt0.idpay_sheet = tt1.Pay_Sheet_Id
                                                               AND tt1.is_deleted = 0
                        INNER JOIN Capspay.Pr_Invoice_Group tt2 ON tt1.invoice_group_id = tt2.invoice_group_id
                                                                   AND tt2.is_deleted = 0
                        INNER JOIN Capspay.Pr_Invoice tt3 ON tt2.invoice_group_id = tt3.invoice_group_id
                                                             AND tt3.is_deleted = 0
                        WHERE      sheet.eor_employee_id = tt1.eor_employee_id
                        ORDER      BY
                         concat(',', tt2.Pay_Date)
                        FOR Xml Path('')), 1, 1, '') AS dinvoice,
                 inv_min_work_date AS dinvworkstart,
                 inv_max_work_date AS dinvworkend,
                 STUFF((SELECT     DISTINCT
                                   concat(',', icl.client_name)
                                                FROM       #tmpkey ttk
					 INNER JOIN CapsPay.Cl_Client icl ON icl.Client_Id = ttk.idClient AND icl.Is_Deleted=0
                        WHERE      sheet.eor_employee_id = ttk.ideor_employee
                        ORDER      BY
                         concat(',', icl.client_name)
                        FOR Xml Path('')), 1, 1, '') AS ccompany,
                 STUFF((SELECT     DISTINCT
                                   concat(',', iproj.proj_name)
                                                FROM       #tmpkey ttk
                        INNER JOIN Capspay.Ps_Pay_Sheet pps ON ttk.idpay_sheet = pps.Pay_Sheet_Id
                                                               AND pps.is_deleted = 0
                        INNER JOIN Capspay.Pr_Invoice_Group prig ON pps.invoice_group_id = prig.invoice_group_id
                                                                    AND prig.is_deleted = 0
                        INNER JOIN Capspay.Pr_Invoice pri ON prig.invoice_group_id = pri.invoice_group_id
                                                             AND pri.is_deleted = 0
                        INNER JOIN Capspay.Pa_Batch pb1 ON pri.invoice_id = pb1.invoice_id
                                                           AND pb1.is_deleted = 0
		                INNER JOIN CapsPay.Cl_Project iproj ON iproj.Project_Id = pb1.Project_Id AND iproj.Is_Deleted=0
                        WHERE      sheet.eor_employee_id = pps.eor_employee_id
                        ORDER      BY
                         concat(',', iproj.proj_name)
                        FOR Xml Path('')), 1, 1, '') AS cjobname,
                 '' AS cpono,
                 STUFF((SELECT     DISTINCT
                                   concat(',', icontType.contract_type)
                                                FROM       #tmpkey ttk
                        INNER JOIN Capspay.Ps_Pay_Sheet pps ON ttk.idpay_sheet = pps.Pay_Sheet_Id
                                                               AND pps.is_deleted = 0
                        INNER JOIN Capspay.Pr_Invoice_Group prig ON pps.invoice_group_id = prig.invoice_group_id
                                                                    AND prig.is_deleted = 0
                        INNER JOIN Capspay.Pr_Invoice pri ON prig.invoice_group_id = pri.invoice_group_id
                                                             AND pri.is_deleted = 0
                        INNER JOIN Capspay.Pa_Batch pb1 ON pri.invoice_id = pb1.invoice_id
                                                           AND pb1.is_deleted = 0
		                INNER JOIN CapsPay.Cl_Project iproj ON iproj.Project_Id = pb1.Project_Id AND iproj.Is_Deleted=0
						INNER JOIN Capspay.Hg_Contract_Type icontType ON iproj.contract_type_id = icontType.contract_type_id
                        WHERE      sheet.eor_employee_id = pps.eor_employee_id
                        ORDER      BY
                         concat(',', icontType.contract_type)
                        FOR Xml Path('')), 1, 1, '') AS cjobprod,
                 mast.ssn AS cssn,
                 mast.ssn AS cempno,
                 concat((isnull(concat(mast.last_name, ', '), '')), isnull((mast.first_name), ''), (isnull(concat(' ', mast.middle_initial), ''))) AS cempname,
                 isnull((loan_out.fed_id), '') AS cfedid,
                 loan_out.corp_name AS cempyco,
                 concat(isnull((eor_emp_addr.addr_line_1), ''), (CASE
                                                                   WHEN (isnull((eor_emp_addr.addr_line_2), '') = '') THEN
                                                                     ', '
                                                                   ELSE
                                                                     concat(' ', eor_emp_addr.addr_line_2, ', ')
                                                                 END), isnull((eor_emp_addr.city), ''), ', ', isnull((eor_emp_addr.state), ''), ' ', isnull((eor_emp_addr.zip), ''), ' ', (
                 CASE
                   WHEN (isnull(
                   eor_emp_addr.country, 'US') = 'US') THEN
                     ''
                   ELSE
                     eor_emp_addr.country
                 END)) AS caddr1,
                 '' AS caddr2,
                 '' AS ccity,
                 '' AS cstate,
                 '' AS czip,
                 mast.home_venue AS chomevenue,
                 mast.home_department AS chomedept,
                 '' AS cemppaytype,
                 eor_emp.eor_hire_date AS dHireDate,
                 --w4lu.description AS cmarry,
				 CASE WHEN w4_fed.is_fwt_exempt = 1
                           AND w4_fed.exempt_expiry >= sheet.pay_date THEN 'Exempt' ELSE w4lu.description end AS cmarry,
                 concat(isnull((eor_emp_addr.state), ''), ' - ', isnull((Capspay.fn_w4_state_tax_info(eor_emp.eor_employee_id, eor_emp_addr.state, eor_emp_addr.effective_date)), '')) AS cmarryst,
                 CAST(w4_fed.num_allowances AS CHAR) AS nfallow,
                 0 AS nsallow,
                 @Logo_Path AS logo_path,
                 @Username AS AM_cReportUser,
                 @Eor AS AM_cCompany,
                 @Report_Title AS AM_cTitle,
                 CASE
                   WHEN @Pprintparams = 1 THEN
                     @Paramstr
                   ELSE
                     ''
                 END AS paramStr
      INTO       #tmpregister
      FROM       #tmpkey2
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON #tmpkey2.idpay_sheet = sheet.pay_sheet_id
                                               AND sheet.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON sheet.invoice_group_id = inv_grp.invoice_group_id
                                                     AND inv_grp.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON inv_grp.project_id = proj.project_id
      INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON proj.client_prod_job_num_id = cliProd.client_prod_job_num_id
      INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON sheet.eor_employee_id = eor_emp.eor_employee_id
      INNER JOIN Capspay.Eo_Eor_Employee_Master mast ON eor_emp.eor_employee_master_id = mast.eor_employee_master_id
      LEFT JOIN  Capspay.Ax_Agent agent ON eor_emp.agent_id = agent.agent_id
      INNER JOIN #tmpinvoice ON #tmpinvoice.idClient = cli.Client_Id AND #tmpinvoice.ideor_employee = #tmpkey2.ideor_employee
      LEFT JOIN  Capspay.Aa_Employee_Type emp_type ON eor_emp.employee_type_id = emp_type.employee_type_id
      LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan_out ON sheet.eor_loan_out_corp_id = loan_out.eor_loan_out_corp_id
      LEFT JOIN  Capspay.Eo_Eor_Employee_W4_Fed w4_fed ON eor_emp.Eor_Employee_Id = w4_fed.Eor_Employee_Id AND w4_fed.Is_Latest=1 AND w4_fed.Is_Deleted = 0
															AND w4_fed.Eor_Employee_W4_Fed_Id = sheet.Eor_Employee_W4_Fed_Id
      INNER JOIN  Capspay.Eo_Eor_Employee_Address eor_emp_addr ON eor_emp.Eor_Employee_Id = eor_emp_addr.Eor_Employee_Id
                                                                 AND eor_emp_addr.is_latest = 1 AND eor_emp_addr.Addr_Type='P'
																 AND eor_emp_addr.Is_Deleted=0
      INNER JOIN Capspay.Hg_Contract_Type contType ON proj.contract_type_id = contType.contract_type_id
      --  W4 State
      LEFT JOIN (SELECT     ps.pay_sheet_id AS idpay_sheet,
                            MAX(w4_state_max.eor_employee_id) AS ideor_employee,
                            MAX(w4_state_max.effective_date) AS max_effective_date
                 FROM       #tmpkey2
                 INNER JOIN Capspay.Ps_Pay_Sheet ps ON #tmpkey2.idpay_sheet = ps.pay_sheet_id
                                                       AND ps.is_deleted = 0
                 INNER JOIN Capspay.Eo_Eor_Employee_W4_State w4_state_max ON ps.eor_employee_id = w4_state_max.eor_employee_id
                 WHERE      w4_state_max.is_deleted = 0
                            AND CONVERT(DATE, w4_state_max.effective_date) <= ps.pay_date
                 GROUP      BY
                  ps.pay_sheet_id) w4_state_effective ON sheet.pay_sheet_id = w4_state_effective.idpay_sheet
      LEFT JOIN  Capspay.Eo_Eor_Employee_W4_State w4_state ON sheet.pay_sheet_id = w4_state_effective.idpay_sheet
                                                              AND w4_state_effective.ideor_employee = w4_state.eor_employee_id
                                                              AND w4_state_effective.max_effective_date = w4_state.effective_date
                                                              AND w4_state.is_deleted = 0
      LEFT JOIN  Capspay.Su_Lookup w4lu ON w4lu.lookup_name = 'FED_FILING_STATUS'
                                           AND w4lu.value = w4_fed.filing_status

      --  -------------------------
      --  final resultset
      --  -------------------------
      --  
      --  output table
      --  
      CREATE TABLE #treport
        (
           idclient       BIGINT,
           ideor_employee BIGINT,
           crectype       VARCHAR(10),
           caggregate     VARCHAR(Max) NULL,
           cjobno         VARCHAR(MAX) NULL,
           cinvtrans      VARCHAR(Max) NULL,
           dinvoice       VARCHAR(MAX) NULL,
           dinvworkstart  DATETIME NULL,
           dinvworkend    DATETIME NULL,
           ccompany       VARCHAR(MAX) NULL,
           cjobname       VARCHAR(MAX) NULL,
           cpono          VARCHAR(20) NULL,
           cjobprod       VARCHAR(MAX) NULL,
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
           dhiredate      DATETIME NULL,
           cmarry         VARCHAR(50),
           cmarryst       VARCHAR(50),
           nfallow        VARCHAR(5),
           nsallow        SMALLINT,
           rownum         INT,
           cpaydesc       VARCHAR(50),
           nunits         NUMERIC(16, 4),
           nrate          NUMERIC(16, 4),
           npaid          NUMERIC(16, 2),
           cdedudesc      VARCHAR(100),
           ndedtrfamt     NUMERIC(16, 2),
           cemptax        VARCHAR(100),
           nemptaxamt     NUMERIC(16, 2),
           cemprtax       VARCHAR(200),
           nemprtaxamt    NUMERIC(16, 2),
           am_creportuser VARCHAR(50),
           am_ccompany    VARCHAR(100),
           am_ctitle      VARCHAR(50),
           paramstr       VARCHAR(255)
        )

      --  
      --  Employee summary
      --  
      INSERT #treport
      SELECT    #tmpregister.idclient,
                #tmpregister.ideor_employee,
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
                dhiredate,
                cmarry,
                cmarryst,
                nfallow,
                nsallow,
                #tmpctab.rownum,
                #tmpctab.pay_type_code AS cpaydesc,
                #tmpctab.pay_units AS nunits,
                #tmpctab.pay_rate AS nrate,
                #tmpctab.pay_amount AS npaid,
                #tmpctab.ded_type_code AS cdedudesc,
                #tmpctab.ded_amount AS ndedtrfamt,
                #tmpctab.tax_ded_type_code AS cemptax,
                #tmpctab.tax_ded_amount AS nemptaxamt,
                #tmpctab.fr_type_code AS cemprtax,
                #tmpctab.fr_amount AS nemprtaxamt,
                am_creportuser,
                am_ccompany,
                am_ctitle,
                paramstr
      FROM      #tmpregister
      LEFT JOIN #tmpctab ON #tmpregister.idclient = #tmpctab.idclient
                            AND #tmpregister.ideor_employee = #tmpctab.ideor_employee
	  WHERE #tmpctab.rownum IS NOT NULL

      --  
      --  REPTOT (Report Totals)
      --  
      INSERT #treport
             (idclient,
              ideor_employee,
              crectype,
              caggregate,
              rownum,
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
              am_creportuser,
              am_ccompany,
              am_ctitle,
              paramstr)
      SELECT     MAX(#tmpregister.idclient) AS idClient,
                 MAX(#tmpctab.ideor_employee) AS ideor_employee,
                 'REPTOT' AS crectype,
                 MAX(caggregate) AS caggregate,
                 #tmpctab.rownum,
                 MAX(#tmpctab.pay_type_code) AS cpaydesc,
                 MAX(#tmpctab.pay_units) AS nunits,
                 MAX(#tmpctab.pay_rate) AS nrate,
                 MAX(#tmpctab.pay_amount) AS npaid,
                 MAX(#tmpctab.ded_type_code) AS cdedudesc,
                 MAX(#tmpctab.ded_amount) AS ndedtrfamt,
                 MAX(#tmpctab.tax_ded_type_code) AS cemptax,
                 MAX(#tmpctab.tax_ded_amount) AS nemptaxamt,
                 MAX(#tmpctab.fr_type_code) AS cemprtax,
                 MAX(#tmpctab.fr_amount) AS nemprtaxamt,
                 MAX(am_creportuser) AS AM_cReportUser,
                 MAX(am_ccompany) AS AM_cCompany,
                 MAX(am_ctitle) AS AM_cTitle,
                 MAX(paramstr) AS paramStr
      FROM       #tmpregister
      INNER JOIN #tmpctab ON #tmpregister.idclient = #tmpctab.idclient
                             AND #tmpctab.ideor_employee = 0
      GROUP      BY
        #tmpctab.idclient,
        #tmpctab.rownum

      SELECT idclient,
             ideor_employee,
             crectype,
             caggregate,
             cjobno,
             cinvtrans,
             dinvoice,
             dinvworkstart,
             dinvworkend,
			 REPLACE(ccompany,'&amp;','&') AS ccompany,
             REPLACE(cjobname,'&amp;','&') AS cjobname,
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
             dhiredate,
             cmarry,
             cmarryst,
             nfallow,
             nsallow,
             rownum,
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
             am_creportuser,
             am_ccompany,
             am_ctitle,
             paramstr
      FROM   #treport
      ORDER  BY
        caggregate,
        crectype,
        cempname,
        rownum

      --  ------------------------------
      --  cleanup
      --  ------------------------------
      IF OBJECT_ID('tempdb..#tmpKey') IS NOT NULL
        DROP TABLE #tmpkey

      IF OBJECT_ID('tempdb..#tmpKey2') IS NOT NULL
        DROP TABLE #tmpkey2

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#tmpKeysEE') IS NOT NULL
        DROP TABLE #tmpkeysee

      IF OBJECT_ID('tempdb..#tmpTx') IS NOT NULL
        DROP TABLE #tmptx

      IF OBJECT_ID('tempdb..#tmpTx2') IS NOT NULL
        DROP TABLE #tmptx2

      IF OBJECT_ID('tempdb..#tmpCTab') IS NOT NULL
        DROP TABLE #tmpctab

      IF OBJECT_ID('tempdb..#tmpClientRptTotals') IS NOT NULL
        DROP TABLE #tmpclientrpttotals

      IF OBJECT_ID('tempdb..#tmpRegister') IS NOT NULL
        DROP TABLE #tmpregister

      IF OBJECT_ID('tempdb..#tmpInvoice') IS NOT NULL
        DROP TABLE #tmpinvoice

      IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id
  END 
