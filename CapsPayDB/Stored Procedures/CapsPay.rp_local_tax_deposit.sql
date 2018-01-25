SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[rp_local_tax_deposit](@Pcorp             VARCHAR(50),
                                                  @Ptaxstate         VARCHAR(2),-- Tax state    
                                                  @Plocaltax         VARCHAR(50),-- Local - city or municipality selection
                                                  @Pclient_From      VARCHAR(MAX),
                                                  @Pproject_From     VARCHAR(MAX),
                                                  @Pssn_From         VARCHAR(50),
                                                  @Pssn_To           VARCHAR(50),
                                                  @Pcheckdate_From   VARCHAR(50),
                                                  @Pcheckdate_To     VARCHAR(50),
                                                  @Pquarter          CHAR(1),
                                                  @Pyear             CHAR(4),
                                                  @Pemployeetyperb   VARCHAR(50),
                                                  @Paggregateby      VARCHAR(50),-- Check, Employee, Employee with Check
                                                  @Pshowadjustment   TINYINT,-- 0 - exclude, 1 - include (default), 2 - adjustments only, 3 - break out adjustments
                                                  @Pradiobutton      TINYINT,-- show payment comments (0 = default)
                                                  @Pprintparams      TINYINT,
                                                  @Pshowtaxliability TINYINT,
                                                  @Peor              BIGINT,
                                                  @Puserid           BIGINT)
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      -- --------------------------------------------------------------------------------
      -- Target DB:   CAPS_PAY_PAYROLL
      --
      -- Description: Returns local tax deposit data, by EOR, for a range of date parameters
      --
      -- Params:      see above. ** At a minimum, Year is required (either by Check Date or Year param)**
      --
      -- Test:       
  /*
  	
  	
  exec [capspay].rp_local_tax_deposit 
      '3', -- @pCorp VARCHAR(50),
      NULL, -- @pTaxState VARCHAR(2),               -- Tax state    
      NULL, -- @pLocalTax  VARCHAR(50),             -- Local - city or municipality selection
      NULL, -- @pClient_from VARCHAR(50),
      NULL, -- @pProject_from VARCHAR(50),
      NULL, -- @pSSN_from VARCHAR(50),
      NULL, -- @pSSN_to VARCHAR(50),
      '2015-07-02', -- @pCheckDate_from VARCHAR(50),
      '2015-07-02', -- @pCheckDate_to VARCHAR(50),
      NULL, -- @pQuarter CHAR(1),
      NULL, -- @pYear CHAR(4),
      NULL, -- @pEmployeeTypeRB VARCHAR(50),
      'Corp', -- @pAggregateBy VARCHAR(50),   -- Check, Employee, Employee with Check
      1, -- @pShowAdjustment TINYINT,    -- 0 - exclude, 1 - include (default), 2 - adjustments only, 3 - break out adjustments
      0, -- @pRadioButton TINYINT, -- show payment comments (0 = default)
      1, -- @pPrintParams TINYINT,
      0, -- @pShowTaxLiability TINYINT,
   NULL, -- @pRptFmt
   707, -- @pUserId BIGINT,
      3 -- @peor BIGINT
      ;
  
  
  exec [CapsPay].rp_local_tax_deposit 
      '3', -- @pCorp VARCHAR(50),
      NULL, -- @pTaxState VARCHAR(2),               -- Tax state    
      NULL, -- @pLocalTax  VARCHAR(50),             -- Local - city or municipality selection
      NULL, -- @pClient_from VARCHAR(50),
      NULL, -- @pProject_from VARCHAR(50),
      NULL, -- @pSSN_from VARCHAR(50),
      NULL, -- @pSSN_to VARCHAR(50),
      NULL, -- @pCheckDate_from VARCHAR(50),
      NULL, -- @pCheckDate_to VARCHAR(50),
      '2', -- @pQuarter CHAR(1),
      '2015', -- @pYear CHAR(4),
      'ALL', -- @pEmployeeTypeRB VARCHAR(50),
      'Corp', -- @pAggregateBy VARCHAR(50),   -- Check, Employee, Employee with Check
      1, -- @pShowAdjustment TINYINT,    -- 0 - exclude, 1 - include (default), 2 - adjustments only, 3 - break out adjustments
      0, -- @pRadioButton TINYINT, -- show payment comments (0 = default)
      1, -- @pPrintParams TINYINT,
      0, -- @pShowTaxLiability TINYINT,
   'CSV', -- @pRptFmt
      707, -- @pUserId BIGINT
      3 -- @peor BIGINT,
      ;
  
  
   	
  	
  */
      --
      -- History:     01/14/2013 - Manus Dennison
      --                  Created SP; revamp and re-working of original (rp_tax_deposit_local)
      --              2/27/2013 - Manus
      --                  change gross to 'total' gross; use pay_year_month on ps_eor_tax
      --              4/15/2011 - Manus
      --                  eliminate 02-chktot rectype - causing duplication
      --				6/3/2013 - Manus
      --					#1670 - not grouping properly by tax code
      --				6/24/2013 - Manus
      --					fix issue with params; add 'database verify' stepover
      --				10/23/2013 - Manus
      --					#1890 - add NYC and Yonkers from Local report
      --					#1822 - add same options from Fed report (new params; payments)
      --				04/21/2015 - Dwayne
      --					#4583 - add option to include tax liabilities on the local tax deposit report
      -- --------------------------------------------------------------------------------
      -- Development
      DECLARE @Swgv_Errorstr VARCHAR(8000)
      DECLARE @Swgv_Pay_Period_Q VARCHAR(8000)
      DECLARE @Swgv_Includecomments VARCHAR(8000)
      DECLARE @Paramstr VARCHAR(8000)
      DECLARE @Swgv_Username VARCHAR(8000)
      DECLARE @Swgv_Reporttitle VARCHAR(8000)
      DECLARE @Sql NVARCHAR(Max);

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

      IF isnull(@Peor, '') = ''
        BEGIN -- running from CR, not Application
            SET @Pcorp = '3'; -- set to 57 when finished Dev - used for faster 'Database Verify'    
            SET @Ptaxstate = NULL;
            SET @Plocaltax = NULL;
            SET @Pclient_From = NULL;
            SET @Pclient_From = NULL;
            SET @Pproject_From = NULL;
            SET @Pproject_From = NULL;
            SET @Pssn_From = NULL;
            SET @Pssn_To = NULL;
            SET @Pcheckdate_From = NULL;
            SET @Pcheckdate_To = NULL;
            SET @Pquarter = '3';
            SET @Pyear = '2013';
            SET @Paggregateby = 'Check';
            SET @Pshowadjustment = 1; -- 0 - exclude, 1 - include (default), 2 - adjustments only
            SET @Puserid = 8;
        END

      --  -----------------------------------
      --  check for valid parameters/set defaults
      --  -----------------------------------
      SET @Pshowtaxliability = isnull(@Pshowtaxliability, 0);

      --  if year is null, set to current year
      IF @Pyear IS NULL
        BEGIN
            SET @Pyear = YEAR(GETDATE());
        END

      --  if dates entered, set year and don't allow cross year
      IF @Pcheckdate_From IS NOT NULL
        BEGIN
            IF YEAR(@Pcheckdate_From) <> YEAR(@Pcheckdate_To)
              BEGIN
                  SET @Swgv_Errorstr = 'Dates must not span years';
              END
            ELSE
              BEGIN
                  SET @Pyear = YEAR(@Pcheckdate_From);
              END
        END

      --  check quarter and year, and pay_period_q
      IF @Pquarter = '5'
        BEGIN
            SET @Pquarter = NULL;
        END

      SET @Swgv_Pay_Period_Q = NULL;

      IF isnull(@Pquarter, '') != ''
        BEGIN
            SET @Swgv_Pay_Period_Q = CAST(@Pyear AS CHAR(4))
                                     + RIGHT(REPLICATE('0', 2) + LEFT(CAST(@Pquarter AS CHAR(2)), 2), 2);
        END

      IF @Paggregateby IS NULL
        BEGIN
            SET @Paggregateby = 'Check';
        END

      IF @Pshowadjustment IS NULL
        BEGIN
            SET @Pshowadjustment = 1; -- include
        END

      SET @Swgv_Includecomments = isnull(@Pradiobutton, 0);
      --  -----------------------------------
      --  Parameter/criteria string
      --  -----------------------------------
      SET @Paramstr = '';

      IF @Pcorp IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Corp: ', (SELECT corp_name
                                                         FROM   [CapsPay].Aa_Eor
                                                         WHERE  eor_id = @Pcorp), ';    ');
        END

      IF @Ptaxstate IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Tax State: ', @Ptaxstate, ';    ');
        END

      IF @Plocaltax IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Local Tax: ', @Plocaltax, ';    ');
        END

      IF @Pclient_From IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Client: ', (SELECT STUFF((SELECT DISTINCT
                                                                                                   CONCAT(';', icl.am_customer_num)
                                                                                            FROM   Capspay.Cl_Client icl
                                                                                            JOIN   #tmp_client_id ON #tmp_client_id.client_id = icl.client_id
                                                                                            ORDER  BY
                                                                                             CONCAT(';', icl.am_customer_num)
                                                                                            FOR XML PATH ('')), 1, 1, '') AS Client_name), ';    ');           
        END

      IF @Pproject_From IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Project: ', (SELECT DISTINCT
                                                                                      STUFF((SELECT DISTINCT
                                                                                                    CONCAT(';', icl.proj_name)
                                                                                             FROM   Capspay.Cl_Project icl
                                                                                             JOIN   #tmp_project_id ON #tmp_project_id.project_id = icl.project_id
                                                                                             ORDER  BY
                                                                                              CONCAT(';', icl.proj_name)
                                                                                             FOR XML PATH ('')), 1, 1, '') AS Proj_Name), ';    ')
        END

      IF @Pssn_From IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'SSN: ', @Pssn_From);

            IF @Pssn_To IS NOT NULL
               AND @Pssn_To != @Pssn_From
              BEGIN
                  SET @Paramstr = concat(@Paramstr, ' to ', @Pssn_To, ';    ');
              END
            ELSE
              BEGIN
                  SET @Paramstr = concat(@Paramstr, ';    ');
              END
        END

      IF @Pcheckdate_From IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Check Date: ', CONVERT(VARCHAR, CONVERT(DATE, @Pcheckdate_From), 101))

            IF @Pcheckdate_To IS NOT NULL
               AND @Pcheckdate_To != @Pcheckdate_From
              BEGIN
                  SET @Paramstr = concat(@Paramstr, ' to ', CONVERT(VARCHAR, CONVERT(DATE, @Pcheckdate_To), 101), ';    ');
              END
            ELSE
              BEGIN
                  SET @Paramstr = concat(@Paramstr, ';    ');
              END
        END

      SET @Paramstr = concat(@Paramstr, 'Quarter: ', iif(@Pquarter IS NULL, 'Full Year', @Pquarter), ';    ');

      IF @Pyear IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Year: ', @Pyear, ';    ');
        END

      IF @Paggregateby IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Aggregate By: ', @Paggregateby, ';    ');
        END

      IF @Pshowadjustment IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Adjustments: ', (CASE @Pshowadjustment
                                                                  WHEN 0 THEN
                                                                    'Exclude'
                                                                  WHEN 1 THEN
                                                                    'Include'
                                                                  WHEN 2 THEN
                                                                    'Adjustments only'
                                                                END), ';    ');
        END

      IF @Pshowtaxliability IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Tax Liability: ', (CASE @Pshowtaxliability
                                                                    WHEN 0 THEN
                                                                      'Exclude'
                                                                    WHEN 1 THEN
                                                                      'Include'
                                                                  END), '; ');
        END

      SET @Swgv_Username = (SELECT concat(isnull(usr.first_name, ''), ' ', isnull(usr.last_name, ''))
                            FROM   [CapsPay].Sys_Security_User usr
                            WHERE  usr.security_user_id = @Puserid);
      SET @Swgv_Reporttitle = 'Local Tax Deposit Report';

      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#tmpKeysPS') IS NOT NULL
        DROP TABLE #tmpkeysps

      IF OBJECT_ID('tempdb..#tmpTax') IS NOT NULL
        DROP TABLE #tmptax

      IF OBJECT_ID('tempdb..#tmpQtr') IS NOT NULL
        DROP TABLE #tmpqtr

      IF OBJECT_ID('tempdb..#tmpSum') IS NOT NULL
        DROP TABLE #tmpsum

      IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport

      IF OBJECT_ID('tempdb..#tmp_liabilities') IS NOT NULL
        DROP TABLE #tmp_liabilities

      ----------------------------------------------------------------------------------------------------
      CREATE TABLE #tmpkeys
        (
           ideor                BIGINT,
           pay_sheet_id         BIGINT,
           check_number         VARCHAR(200),
           idpay_card           BIGINT,
           pay_sheet_id_reprint BIGINT,
           pay_year_month       INT,
           employee_type        VARCHAR(20),
           total_gross          DECIMAL(20, 2),
           is_void              TINYINT DEFAULT 0,
           is_negative          TINYINT DEFAULT 0,
           is_adjustment        TINYINT DEFAULT 0,
        );

      CREATE INDEX Ix_pay_sheet_id
        ON #tmpkeys(pay_sheet_id)

      CREATE INDEX Ix_idpay_card
        ON #tmpkeys(idpay_card)

      CREATE TABLE #tmpkeysps
        (
           pay_sheet_id  BIGINT,
           check_number  VARCHAR(200),
           employee_type VARCHAR(20),
           is_adjustment TINYINT DEFAULT 0,
           PRIMARY KEY (pay_sheet_id)
        );

      CREATE TABLE #tmptax
        (
           ideor           BIGINT,
           pay_sheet_id    BIGINT,
           pay_year_month  INT,
           is_void         TINYINT DEFAULT 0,
           is_negative     TINYINT DEFAULT 0,
           tax_state       VARCHAR(20),
           tax_type_id     BIGINT,
           tax_code        VARCHAR(150),
           tax_taxable     DECIMAL(20, 2),
           tax_gross       DECIMAL(20, 2),
           tax_amount      DECIMAL(20, 2),
           -- tax payment related
           tax_year_month  INT,
           pmt_year_month  INT,
           liability_date  DATETIME,
           payment_comment VARCHAR(255),
           check_number    VARCHAR(200),
           check_date      DATETIME
        );

      CREATE INDEX Ix_pay_sheet_id
        ON #tmptax(pay_sheet_id)

      CREATE TABLE #treport
        (
           id              INT IDENTITY PRIMARY KEY,
           ideor           BIGINT,
           eor_employee_id BIGINT,
           crectype        VARCHAR(10),
           employee_type   VARCHAR(25),
           pay_sheet_id    BIGINT,
           client_name     VARCHAR(100),
           project_name    VARCHAR(75),
           ssn             VARCHAR(15),
           ssn_masked      VARCHAR(15),
           payee           VARCHAR(75),
           birth_date      DATE,
           address1        VARCHAR(50),
           address2        VARCHAR(50),
           city            VARCHAR(50),
           state           VARCHAR(2),
           zip             VARCHAR(10),
           phone1          VARCHAR(20),
           check_number    VARCHAR(200),
           check_date      DATETIME,
           check_status    CHAR(1),
           is_void         TINYINT,
           is_negative     TINYINT,
           is_adjustment   TINYINT,
           cltaxstate      VARCHAR(20),
           cltaxcode       VARCHAR(150),
           nlwtgross       DECIMAL(20, 2),
           nlwttaxable     DECIMAL(20, 2),
           nlwt            DECIMAL(20, 2),
           -- tax payment related
           tax_year_month  INT,
           pmt_year_month  INT,
           liability_date  DATETIME,
           payment_comment VARCHAR(255),
           -- additional columns for AM variables
           am_creportuser  VARCHAR(50),
           am_ccompany     VARCHAR(100),
           am_ctitle       VARCHAR(50),
           paramstr        VARCHAR(255),
           country         VARCHAR(20),
           l_ideor         BIGINT,
           l_pay_date      DATE,
           l_description   VARCHAR(100),
           tax_type_id     BIGINT,
           tax_type        VARCHAR(40),
           is_employee_tax INT,
           l_country       VARCHAR(20),
           l_state         VARCHAR(20),
           l_calculated_on DECIMAL(18, 2),
           l_taxable       DECIMAL (18, 2),
           l_amount        DECIMAL (18, 2),
           last_sort       VARCHAR(20)
        );

      --  -----------------------------------
      --  Grab all the keys
      --  -----------------------------------
      INSERT INTO #tmpkeys
                  (ideor,
                   pay_sheet_id,
                   check_number,
                   pay_sheet_id_reprint,
                   pay_year_month,
                   employee_type,
                   total_gross,
                   is_negative)
      SELECT     DISTINCT
                 inv_grp.eor_id,
                 sheet.pay_sheet_id,
                 sheet.check_number,
                 sheet.pay_sheet_reprint_id,
                 eor_tax.pay_year_month,
                 emp_type.employee_type,
                 0 AS total_gross,
                 isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0) AS is_negative
      FROM       [CapsPay].Pr_Invoice_Group inv_grp
      INNER JOIN [CapsPay].Cl_Client cli ON inv_grp.client_id = cli.client_id
                                            AND cli.is_deleted = 0
      INNER JOIN [CapsPay].Cl_Project proj ON inv_grp.project_id = proj.project_id
                                              AND proj.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                             AND inv.is_deleted = 0
      INNER JOIN [CapsPay].Ps_Pay_Sheet sheet ON sheet.invoice_group_id = inv_grp.invoice_group_id
                                                 AND sheet.is_deleted = 0
      INNER JOIN [CapsPay].Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                             AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tcHeader ON sheet.pay_sheet_id = tcHeader.pay_sheet_id
                                                          AND tcHeader.is_deleted = 0
      --INNER JOIN [CapsPay].pc_pay_card payCard ON tcHeader.Timecard_Header_Id = payCard.Timecard_Header_Id
      --                                  AND payCard.Is_Deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcHeader.timecard_header_id = tcha.timecard_header_id
                                                               AND tcha.is_deleted = 0
      INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp ON sheet.eor_employee_id = eor_emp.eor_employee_id
      INNER JOIN [CapsPay].Eo_Eor_Employee_Master ee_mast ON eor_emp.eor_employee_master_id = ee_mast.eor_employee_master_id
      LEFT JOIN  [CapsPay].Aa_Employee_Type emp_type ON sheet.employee_type_id = emp_type.employee_type_id
                                                        AND emp_type.is_deleted = 0
      INNER JOIN [CapsPay].Ps_Eor_Tax eor_tax ON tcHeader.timecard_header_id = eor_tax.timecard_header_id
                                                 AND eor_tax.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Tax_Type taxType ON eor_tax.tax_type_id = taxType.tax_type_id
                                                  AND taxType.is_local = 1
                                                  AND taxType.is_deleted = 0
      WHERE      inv_grp.eor_id = isnull(@Pcorp, inv_grp.eor_id)
                 AND (@Pclient_From IS NULL
                       OR (cli.client_id IN (SELECT client_id
                                             FROM   #tmp_client_id)))
                 AND (@Pproject_From IS NULL
                       OR (Proj.project_id IN (SELECT project_id
                                               FROM   #tmp_project_id)))
                 AND (@Pssn_From IS NULL
                       OR (sheet.ssn >= @Pssn_From
                           AND sheet.ssn <= @Pssn_To))
                 AND (@Pcheckdate_From IS NULL
                       OR (inv_grp.pay_date >= @Pcheckdate_From
                           AND inv_grp.pay_date <= @Pcheckdate_To))
                 AND (@Swgv_Pay_Period_Q IS NULL
                       OR (
                          --(CONCAT(CAST(LEFT(eor_tax.pay_year_month,4) AS CHAR(4)),LPAD(CAST(FLOOR(((RIGHT(eor_tax.pay_year_month,2)-1)/3)+1) AS CHAR(2)),2,'0')) = @SWGV_pay_period_q)))
                          CAST(LEFT(eor_tax.pay_year_month, 4) AS CHAR(4))
                          + RIGHT(REPLICATE('0', 2) + LEFT(CAST(FLOOR((CONVERT(DECIMAL, (RIGHT(eor_tax.pay_year_month, 2) -1))/3)+1) AS CHAR(2)), 2), 2) = @Swgv_Pay_Period_Q))
                 AND LEFT(eor_tax.pay_year_month, 4) = @Pyear
                 AND (isnull(@Pemployeetyperb, 'All') = 'All'
                       OR (emp_type.employee_type = @Pemployeetyperb))
                 AND inv_grp.is_sent_to_accounting = 1
                 AND ((@Pshowadjustment = 0
                       AND batch.batch_type != 'Adjustment') -- exclude adjustments 
                       OR (@Pshowadjustment = 2
                           AND batch.batch_type = 'Adjustment') -- adjustments only
                       OR (@Pshowadjustment IN (1, 3)))
                 AND eor_tax.state = isnull(@Ptaxstate, eor_tax.state)
                 AND (@Plocaltax IS NULL
                       OR taxType.description = @Plocaltax)
                 AND inv_grp.is_deleted = 0

      --No Aggregations in the select statement, converted to distinct
      --GROUP BY sheet.Pay_Sheet_Id,
      --    --is_negative
      --	ISNULL(IIF(payCard.is_void_check>payCard.is_negative_adjustment,payCard.is_void_check, payCard.is_negative_adjustment),0)
      --ORDER BY NULL;
      --
      --	pay sheet keys table
      --
      INSERT #tmpkeysps
             (pay_sheet_id,
              check_number,
              employee_type,
              is_adjustment)
      SELECT pay_sheet_id,
             MAX(check_number),
             MAX(employee_type),
             MAX(is_negative) AS is_adjustment
      FROM   #tmpkeys
      GROUP  BY
        pay_sheet_id;

      --  -----------------------------------
      --  Gross wages
      --  -----------------------------------
      UPDATE #tmpkeys
      SET    #tmpkeys.total_gross = tg.total_gross,
             #tmpkeys.is_adjustment = tg.is_adjustment
      FROM   #tmpkeys
             INNER JOIN (SELECT     #tmpkeysps.pay_sheet_id,
                                    MAX(is_adjustment) AS is_adjustment,
                                    isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0) AS is_negative,
                                    SUM(isnull(pcGross.g_gross, 0)) AS total_gross
                         FROM       #tmpkeysps
                         INNER JOIN [CapsPay].Tc_Timecard_Header tcHeader ON #tmpkeysps.pay_sheet_id = tcHeader.pay_sheet_id
                                                                             AND tcHeader.is_deleted = 0
                         LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcHeader.timecard_header_id = tcha.timecard_header_id
                                                                                  AND tcha.is_deleted = 0
                         INNER JOIN [CapsPay].Tc_Timecard_Gross pcGross ON tcHeader.timecard_header_id = pcGross.timecard_header_id
                                                                           AND pcGross.is_deleted = 0
                         /*
                                                  INNER JOIN [CapsPay].pc_pay_card_gross pcGross ON #tmpKeysPS.Pay_Sheet_Id = pcGross.Pay_Sheet_Id
                                                                                          AND pcGross.Is_Deleted = 0
                                                  INNER JOIN [CapsPay].pc_pay_card payCard ON pcGross.idPay_card = payCard.idPay_card
                                                                                    AND payCard.Is_Deleted = 0
                         */
                         GROUP      BY
                          #tmpkeysps.pay_sheet_id,
                          isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0)) tg ON #tmpkeys.pay_sheet_id = tg.pay_sheet_id
                                                                                                                                                   AND #tmpkeys.is_negative = tg.is_negative

      --  -----------------------------------
      --  EOR tax (EE and ER)
      --  -----------------------------------
      INSERT INTO #tmptax
                  (ideor,
                   pay_sheet_id,
                   pay_year_month,
                   is_negative,
                   tax_state,
                   tax_type_id,
                   tax_code,
                   tax_taxable,
                   tax_gross,
                   tax_amount)
      SELECT     #tmpkeys.ideor,
                 #tmpkeys.pay_sheet_id,
                 taxes.pay_year_month,
                 taxes.is_negative,
                 taxes.tax_state,
                 taxes.tax_type_id,
                 taxes.tax_code,
                 taxes.tax_taxable,
                 iif(is_adjustment = 1, isnull(#tmpkeys.total_gross, 0), taxes.tax_gross) AS tax_gross,
                 taxes.tax_amount
      FROM       #tmpkeys
      INNER JOIN (SELECT     #tmpkeysps.pay_sheet_id,
                             MAX(eor_tax.pay_year_month) AS pay_year_month,
                             isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0) AS is_negative,
                             isnull(taxType.state, '') AS tax_state,
                             MAX(eor_tax.tax_type_id) AS Tax_Type_Id,
                             concat(isnull(taxType.description, ''), isnull((concat(' (', taxType.state, ')')), '')) AS tax_code,
                             SUM(isnull(eor_tax.amount_calculated_on, 0)) AS tax_taxable,
                             (SELECT     SUM(isnull(pcGross.g_gross, 0))
                              FROM       [CapsPay].Tc_Timecard_Header tcHeader
                              LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcHeader.timecard_header_id = tcha.timecard_header_id
                                                                                       AND tcha.is_deleted = 0
                              INNER JOIN [CapsPay].Tc_Timecard_Gross pcGross ON tcHeader.timecard_header_id = pcGross.timecard_header_id
                                                                                AND pcGross.is_deleted = 0
                              WHERE      tcHeader.pay_sheet_id = #tmpkeysps.pay_sheet_id
                                         AND pcGross.work_state = eor_tax.state
                                         AND pcGross.is_deleted = 0) AS tax_gross,
                             --SUM(tax_gross) AS tax_gross,
                             SUM(isnull(eor_tax.amount, 0)) AS tax_amount
                  FROM       #tmpkeysps
                  INNER JOIN [CapsPay].Tc_Timecard_Header tcHeader ON #tmpkeysps.pay_sheet_id = tcHeader.pay_sheet_id
                                                                      AND tcHeader.is_deleted = 0
                  LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcHeader.timecard_header_id = tcha.timecard_header_id
                                                                           AND tcha.is_deleted = 0
                  INNER JOIN [CapsPay].Ps_Eor_Tax eor_tax ON tcHeader.timecard_header_id = eor_tax.timecard_header_id
                                                             AND 0 = eor_tax.is_deleted
                  INNER JOIN [CapsPay].Pr_Tax_Type taxType ON eor_tax.tax_type_id = taxType.tax_type_id
                                                              AND taxType.is_local = 1
                                                              AND 0 = taxType.is_deleted
                 /*LEFT JOIN [CapsPay].pc_pay_card payCard ON eor_tax.idPay_card_void = payCard.idPay_card
                                                  AND payCard.Is_Deleted = 0
                 */
                  /*--Covnerted CoRelated SubQuery into SubQuery or tax_gross field in Select Statement
                  	LEFT JOIN
                  	(SELECT Pay_Sheet_Id, work_state, SUM(ISNULL(pay_amount,0)) As tax_gross
                  	 FROM pc_pay_card_gross
                  	 Where Is_Deleted = 0
                  	 Group By Pay_Sheet_Id, work_state) As pcGross 
                  	 ON pcGross.Pay_Sheet_Id = #tmpKeysPS.Pay_Sheet_Id AND pcGross.work_state = eor_tax.state*/
                  WHERE      eor_tax.state = isnull(@Ptaxstate, eor_tax.state) AND (@Plocaltax IS NULL OR taxType.Description=@Plocaltax)
                             AND NOT(taxType.tax_type = '36-000-975772-CITY-000'
                                      OR taxType.tax_type = '36-000-971828-CITY-000') -- shown on State Tax Report instead
                  GROUP      BY --#tmpKeysPS.Pay_Sheet_Id,
                   isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0),
                   isnull(taxType.state, ''),
                   concat(isnull(taxType.description, ''), isnull((concat(' (', taxType.state, ')')), '')),
                   #tmpkeysps.pay_sheet_id,
                   eor_tax.state) taxes ON #tmpkeys.pay_sheet_id = taxes.pay_sheet_id
                                           AND #tmpkeys.is_negative = taxes.is_negative

      --ORDER BY NULL; 
      --  -----------------------------------
      --  Tax payments
      --  -----------------------------------
      --	map pay Y/M to pmy Y/M
      --SELECT pay_year_month,
      --	CONCAT(CAST(@pYear AS CHAR(4)),LPAD(((QUARTER(CONCAT(LEFT(CAST(pay_year_month AS CHAR(6)),4),'-',RIGHT(CAST(pay_year_month AS CHAR(6)),2),'-','01')))*3),2,'0')) AS pmt_year_month
      --FROM (SELECT DISTINCT pay_year_month FROM #tmpTax) t1;
      SELECT pay_year_month,
             --CONCAT(CAST(@pYear AS CHAR(4)),LPAD(((QUARTER(CONCAT(LEFT(CAST(pay_year_month AS CHAR(6)),4),'-',RIGHT(CAST(pay_year_month AS CHAR(6)),2),'-','01')))*3),2,'0')) AS pmt_year_month
             concat(@Pyear, iif(CONVERT(INT, RIGHT(pay_year_month, 2)) IN (1, 2, 3), '03', iif(CONVERT(INT, RIGHT(pay_year_month, 2)) IN (4, 5, 6), '06',
                                                                                           iif(CONVERT(INT, RIGHT(pay_year_month, 2)) IN (7, 8, 9), '09', '12')))) AS pmt_year_month
      INTO   #tmpqtr
      FROM   (SELECT DISTINCT
                     pay_year_month
              FROM   #tmptax) t1

      SELECT     #tmpkeys.ideor,
                 #tmpqtr.pmt_year_month,
                 #tmptax.tax_type_id
      INTO       #tmpsum
      FROM       #tmpkeys
      INNER JOIN #tmptax ON #tmpkeys.pay_sheet_id = #tmptax.pay_sheet_id
      INNER JOIN #tmpqtr ON #tmptax.pay_year_month = #tmpqtr.pay_year_month
      GROUP      BY
        #tmpkeys.ideor,
        #tmpqtr.pmt_year_month,
        #tmptax.tax_type_id;

      INSERT INTO #tmptax
                  (ideor,
                   pay_sheet_id,
                   is_negative,
                   tax_state,
                   pay_year_month,
                   tax_year_month,
                   pmt_year_month,
                   liability_date,
                   payment_comment,
                   check_number,
                   check_date,
                   tax_code,
                   tax_amount)
      SELECT     #tmpsum.ideor,
                 0 AS Pay_Sheet_Id,
                 0 AS is_negative,
                 taxType.state,
                 MAX(taxPaid.pmt_year_month) AS pay_year_month,
                 MAX(taxPaid.tax_year_month),
                 MAX(taxPaid.pmt_year_month),
                 MAX(taxPaid.liability_date),
                 MAX(iif(@Swgv_Includecomments = 1, isnull(taxPaid.payment_comment, ''), '')) AS payment_comment,
                 taxPaid.check_number,
                 MAX(taxPaid.check_date),
                 concat(isnull(taxType.description, ''), isnull((concat(' (', taxType.state, ')')), '')) AS tax_code,
                 SUM(isnull(taxPaid.amount, 0)) AS tax_amount
      FROM       #tmpsum
      INNER JOIN [CapsPay].Aa_Eor eor ON #tmpsum.ideor = eor.eor_id
                                         AND eor.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Tax_Payment taxPaid ON #tmpsum.ideor = taxPaid.eor_id
                                                     AND #tmpsum.tax_type_id = taxPaid.tax_type_id
                                                     AND #tmpsum.pmt_year_month = taxPaid.pmt_year_month
                                                     AND taxPaid.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Tax_Type taxType ON taxPaid.tax_type_id = taxType.tax_type_id
      GROUP      BY
        #tmpsum.ideor,
        taxType.state,
        taxPaid.check_number,
        concat(isnull(taxType.description, ''), isnull((concat(' (', taxType.state, ')')), ''))

      --ORDER BY NULL;
      --  -----------------------------------
      --  final resultset
      --  -----------------------------------
      --added below fields to create table statement    
      -- /////////////////////////////////////////////////////////////////////////
      --ALTER TABLE #treport ADD (country VARCHAR(20),
      --l_ideor BIGINT, l_pay_date DATE, l_description VARCHAR(100), Tax_Type_Id BIGINT, tax_type VARCHAR(40), is_employee_tax INT, l_country VARCHAR(20), l_state VARCHAR(20), 
      --l_calculated_on DECIMAL(18, 2), l_taxable DECIMAL (18, 2), l_amount DECIMAL (18, 2),
      --last_sort VARCHAR(20));
      /* ************************************************************************
         2015-04-20: add daily tax liability amounts to the results if requested 
       * ************************************************************************ */
      IF isnull(@Pshowtaxliability, 0) = 1
        BEGIN
            SELECT ideor,
                   pay_date,
                   corp_name,
                   description,
                   tax_type_id,
                   tax_type,
                   is_employee_tax,
                   country,
                   state,
                   SUM(det.amount_calculated_on) calculated_on,
                   SUM(det.taxable_amount) taxable,
                   SUM(det.amount) amount
            INTO   #tmp_liabilities
            FROM   (SELECT     ig.eor_id AS ideor,
                               ig.pay_date,
                               tt.description,
                               tax.tax_type_id,
                               tax.tax_type,
                               tax.is_employee_tax,
                               tax.country,
                               tax.state,
                               tax.amount_calculated_on,
                               tax.taxable_amount,
                               tax.amount,
                               eor.corp_name
                    FROM       #tmpkeysps k
                    JOIN       [CapsPay].Ps_Pay_Sheet ps ON k.pay_sheet_id = ps.pay_sheet_id
                                                            AND ps.is_deleted = 0
                    JOIN       [CapsPay].Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                                AND ig.is_deleted = 0
                    INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                                 AND tch.is_deleted = 0
                    JOIN       [CapsPay].Ps_Eor_Tax tax ON tax.timecard_header_id = tch.timecard_header_id
                                                           AND tax.is_deleted = 0
                    JOIN       [CapsPay].Pr_Tax_Type tt ON tax.tax_type_id = tt.tax_type_id
                                                           AND tt.is_deleted = 0
                                                           AND tt.is_local = 1
                    JOIN       [CapsPay].Aa_Eor eor ON ig.eor_id = eor.eor_id
                                                       AND eor.is_deleted = 0) det
            GROUP  BY
              det.ideor,
              corp_name,
              pay_date,
              description,
              tax_type_id,
              tax_type,
              is_employee_tax,
              country,
              state;

            CREATE INDEX Ix_tmp_liabilities
              ON #tmp_liabilities(ideor, tax_type_id)

            INSERT INTO #treport
                        (crectype,
                         ideor,
                         l_ideor,
                         l_pay_date,
                         l_description,
                         tax_type_id,
                         tax_type,
                         is_employee_tax,
                         l_country,
                         l_state,
                         l_calculated_on,
                         l_taxable,
                         l_amount,
                         employee_type,
                         country,
                         check_number,
                         check_date,-- tax_state, tax_state_header, 
                         am_ccompany,
                         last_sort)
            SELECT 'ZZ-liabdet',
                   ideor,
                   ideor,
                   pay_date,
                   description,
                   tax_type_id,
                   tax_type,
                   is_employee_tax,
                   country,
                   state,
                   calculated_on,
                   taxable,
                   amount,
                   'ZZZZ',
                   country,
                   'LIABILITY',
                   pay_date,
                   -- state,
                   -- state,
                   corp_name,
                   'ZZZZZ'
            FROM   #tmp_liabilities;
        END

  /* ************************************************************************
     2015-04-20: add daily tax liability amounts to the results if requested 
   * ************************************************************************ */
      --
      --	final, sorted resultset
      --
      UPDATE #treport
      SET    last_sort = ''
      WHERE  last_sort IS NULL;

      -- ////////////////////////////////////////////////////////////////////////
  /* ************************************************************************
     2015-04-15: add daily tax liability amounts to the results if requested 
   * ************************************************************************ */
      --  -----------------------------------
      --  Aggregated results
      --  -----------------------------------
      INSERT #treport
             (ideor,
              eor_employee_id,
              employee_type,
              crectype,
              pay_sheet_id,
              client_name,
              project_name,
              ssn,
              ssn_masked,
              payee,
              birth_date,
              phone1,
              check_number,
              check_date,
              check_status,
              is_void,
              is_negative,
              is_adjustment,
              cltaxstate,
              cltaxcode,
              nlwtgross,
              nlwttaxable,
              nlwt,
              am_creportuser,
              am_ccompany,
              am_ctitle,
              paramstr)
      SELECT     #tmpkeys.ideor,
                 MAX(eor_emp.eor_employee_id),
                 MAX(#tmpkeys.employee_type),
                 iif(@Pshowadjustment = 2, '04-adjdtl', '01-chkdtl') AS crectype,
                 MAX(#tmpkeys.pay_sheet_id),
                 MAX(cli.client_name) AS client_name,
                 MAX(proj.proj_name) AS project_name,
                 MAX(CASE
                       WHEN LEN(isnull(ee_mast.ssn, '')) > 8 THEN
                         STUFF((STUFF(ee_mast.ssn, 4, 0, '-')), 7, 0, '-')
                       ELSE
                         ee_mast.ssn
                     END) AS SSN,
                 MAX(concat('xxx-xx-', SUBSTRING(ee_mast.ssn, 6, 4))) AS SSN_masked,
                 MAX(concat((isnull(concat(ee_mast.last_name, ', '), '')), isnull(ee_mast.first_name, ''), (isnull(concat(' ', ee_mast.middle_initial), '')))) AS payee,
                 MAX(ee_mast.birth_date) AS birth_date,
                 MAX(ee_mast.phone1) AS phone1,
                 MAX(COALESCE(iif(@Pshowadjustment = 3, payment.check_number, #tmpkeys.check_number), #tmpkeys.check_number)) AS check_number,
                 MAX(sheet.pay_date) AS check_date,
                 MAX(isnull(payment.payment_status, '')) AS check_status,
                 MAX(#tmpkeys.is_void),
                 MAX(#tmpkeys.is_negative),
                 MAX(#tmpkeys.is_adjustment),
                 taxes.tax_state,
                 tax_code,
                 SUM(isnull(lwt_gross, 0)) AS nlwtgross,
                 SUM(isnull(lwt_taxable, 0)) AS nlwttaxable,
                 SUM(isnull(lwt, 0)) AS nlwt,
                 @Swgv_Username AS AM_cReportUser,
                 MAX(eor.corp_name) AS AM_cCompany,
                 @Swgv_Reporttitle AS AM_cTitle,
                 CASE
                   WHEN @Pprintparams = 1 THEN
                     @Paramstr
                   ELSE
                     ''
                 END
      FROM       #tmpkeys
      INNER JOIN [CapsPay].Ps_Pay_Sheet sheet ON #tmpkeys.pay_sheet_id = sheet.pay_sheet_id
                                                 AND sheet.is_deleted = 0
      INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp ON sheet.eor_employee_id = eor_emp.eor_employee_id
      INNER JOIN [CapsPay].Eo_Eor_Employee_Master ee_mast ON eor_emp.eor_employee_master_id = ee_mast.eor_employee_master_id
      INNER JOIN [CapsPay].Pr_Invoice_Group inv_grp ON sheet.invoice_group_id = inv_grp.invoice_group_id
                                                       AND 0 = inv_grp.is_deleted
      INNER JOIN [CapsPay].Aa_Eor eor ON inv_grp.eor_id = eor.eor_id
                                         AND inv_grp.is_deleted = 0
      INNER JOIN [CapsPay].Cl_Client cli ON inv_grp.client_id = cli.client_id
                                            AND cli.is_deleted = 0
      INNER JOIN [CapsPay].Cl_Project proj ON inv_grp.project_id = proj.project_id
                                              AND proj.is_deleted = 0
      INNER JOIN (SELECT #tmptax.pay_sheet_id,
                         is_negative,
                         tax_state,
                         tax_code,
                         SUM(isnull(tax_gross, 0)) AS LWT_gross,
                         SUM(isnull(tax_taxable, 0)) AS LWT_taxable,
                         SUM(isnull(tax_amount, 0)) AS LWT
                  FROM   #tmptax
                  WHERE  pay_sheet_id != 0
                  GROUP  BY
                   #tmptax.pay_sheet_id,
                   tax_state,
                   tax_code,
                   is_negative) taxes ON sheet.pay_sheet_id = taxes.pay_sheet_id
                                         AND #tmpkeys.is_negative = taxes.is_negative
      LEFT JOIN  (SELECT     DISTINCT
                             #tmpkeysps.pay_sheet_id,
                             payment_status,
                             isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0) AS is_negative,
                             --GROUP_CONCAT(DISTINCT ISNULL(payment.check_number,'N/A') ORDER BY ISNULL(payment.check_number,'N/A')) AS check_number
                             STUFF((SELECT DISTINCT
                                           isnull(CONVERT(VARCHAR, ipayment.check_number), 'N/A')
                                    FROM   [CapsPay].Ps_Payment ipayment
                                    WHERE  ipayment.pay_sheet_id = payment.pay_sheet_id
                                    ORDER  BY
                                     isnull(CONVERT(VARCHAR, ipayment.check_number), 'N/A')
                                    FOR Xml Path('')), 1, 1, '') AS check_number
                  FROM       #tmpkeysps
                  LEFT JOIN  [CapsPay].Ps_Pay_Sheet sheetReissue ON #tmpkeysps.pay_sheet_id = sheetReissue.pay_sheet_reprint_id
                                                                    AND sheetReissue.is_deleted = 0
                  INNER JOIN [CapsPay].Ps_Payment payment ON COALESCE(sheetReissue.pay_sheet_id, #tmpkeysps.pay_sheet_id) = payment.pay_sheet_id
                                                             AND payment.is_deleted = 0
                  INNER JOIN [CapsPay].Tc_Timecard_Header tcHeader ON sheetReissue.pay_sheet_id = tcHeader.pay_sheet_id
                                                                      AND tcHeader.is_deleted = 0
                  LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcHeader.timecard_header_id = tcha.timecard_header_id
                                                                           AND tcha.is_deleted = 0
                 --LEFT JOIN [CapsPay].pc_pay_card payCard ON payment.idPay_Card_Void = payCard.idPay_Card
                 --                                 AND payCard.Is_Deleted = 0
                 --No Aggregations in the select statement, converted to distinct
                 --        GROUP BY #tmpKeysPS.Pay_Sheet_Id,
                 --ISNULL(IIF(payCard.is_void_check> payCard.is_negative_adjustment,payCard.is_void_check, payCard.is_negative_adjustment),0)
                 --ORDER BY payment_number
                 ) payment ON #tmpkeys.pay_sheet_id = payment.pay_sheet_id
                              AND #tmpkeys.is_negative = payment.is_negative
      GROUP      BY --eor.ideor,
        #tmpkeys.ideor,
        tax_state,
        tax_code,
        iif(@Paggregateby = 'Corp', '', #tmpkeys.employee_type),
        CASE
          WHEN @Paggregateby = 'Check' THEN
            payment.check_number
          WHEN @Paggregateby = 'Employee' THEN
            ee_mast.ssn
          WHEN @Paggregateby = 'Employee with Check' THEN
            ee_mast.ssn
          WHEN @Paggregateby = 'Corp' THEN
            eor.corp_name
          WHEN @Paggregateby = 'Employee Type' THEN
            #tmpkeys.employee_type
          ELSE
            payment.check_number
        END,
        CASE
          WHEN @Paggregateby = 'Check'
                OR @Paggregateby = 'Employee with Check' THEN
            payment.check_number
          ELSE
            ''
        END,
        CASE
          WHEN @Paggregateby = 'Check'
                OR @Paggregateby = 'Employee with Check'
                   AND @Pshowadjustment = 3 THEN
            #tmpkeys.is_negative
          ELSE
            0
        END

      --ORDER BY NULL;
      UPDATE #treport
      SET    #treport.address1 = taddr.addr_line_1,
             #treport.address2 = taddr.addr_line_2,
             #treport.city = taddr.city,
             #treport.state = taddr.state,
             #treport.zip = taddr.zip
      FROM   #treport
             LEFT JOIN [CapsPay].Eo_Eor_Employee_Address taddr ON #treport.eor_employee_id = taddr.eor_employee_id
      WHERE  taddr.effective_date = (SELECT MAX(effective_date)
                                     FROM   [CapsPay].Eo_Eor_Employee_Address
                                     WHERE  eor_employee_id = #treport.eor_employee_id
                                            AND effective_date <= GETDATE()
                                            AND is_deleted = 0
                                            AND addr_type = 'P');

      --  -----------------------------------
      --  add in payments	(02-paydtl)
      --  -----------------------------------
      INSERT #treport
             (ideor,
              cltaxstate,
              employee_type,
              crectype,
              tax_year_month,
              pmt_year_month,
              liability_date,
              payment_comment,
              check_number,
              check_date,
              cltaxcode,
              nlwtgross,
              nlwttaxable,
              nlwt,
              am_creportuser,
              am_ccompany,
              am_ctitle,
              paramstr)
      SELECT     eor.eor_id,
                 taxes.tax_state,
                 'ZZ' AS employee_type,
                 '02-paydtl' AS crectype,
                 MAX(taxes.tax_year_month),
                 MAX(taxes.pmt_year_month),
                 MAX(taxes.liability_date),
                 MAX(taxes.payment_comment),
                 taxes.check_number,
                 MAX(taxes.check_date),
                 tax_code,
                 SUM(isnull(lwt_gross, 0)) AS nlwtgross,
                 SUM(isnull(lwt_taxable, 0)) AS nlwttaxable,
                 SUM(isnull(lwt, 0)) AS nlwt,
                 @Swgv_Username AS AM_cReportUser,
                 MAX(eor.corp_name) AS AM_cCompany,
                 @Swgv_Reporttitle AS AM_cTitle,
                 CASE
                   WHEN @Pprintparams = 1 THEN
                     @Paramstr
                   ELSE
                     ''
                 END
      FROM       [CapsPay].Aa_Eor eor
      INNER JOIN (SELECT #tmptax.ideor,
                         tax_state,
                         tax_code,
                         SUM(isnull(tax_gross, 0)) AS LWT_gross,
                         SUM(isnull(tax_taxable, 0)) AS LWT_taxable,
                         SUM(isnull(tax_amount, 0)) AS LWT,
                         MAX(#tmptax.tax_year_month) AS tax_year_month,
                         MAX(#tmptax.pmt_year_month) AS pmt_year_month,
                         MAX(#tmptax.liability_date) AS liability_date,
                         MAX(#tmptax.payment_comment) AS payment_comment,
                         #tmptax.check_number,
                         MAX(#tmptax.check_date) AS check_date
                  FROM   #tmptax
                  WHERE  pay_sheet_id = 0
                  GROUP  BY
                   #tmptax.ideor,
                   tax_state,
                   tax_code,
                   #tmptax.check_number) taxes ON eor.eor_id = taxes.ideor
                                                  AND eor.is_deleted = 0
      GROUP      BY
        eor.eor_id,
        taxes.tax_state,
        tax_code,
        check_number

      --ORDER BY NULL;
      --	
      --	payment totals ("02-paytot")
      --	
      INSERT #treport
             (ideor,
              cltaxstate,
              employee_type,
              crectype,
              cltaxcode,
              nlwt,
              am_creportuser,
              am_ccompany,
              am_ctitle,
              paramstr)
      SELECT     eor.eor_id,
                 taxes.tax_state,
                 'ZZ' AS employee_type,
                 '02-paytot' AS crectype,
                 tax_code,
                 SUM(isnull(lwt, 0)) AS nlwt,
                 @Swgv_Username AS AM_cReportUser,
                 MAX(eor.corp_name) AS AM_cCompany,
                 @Swgv_Reporttitle AS AM_cTitle,
                 CASE
                   WHEN @Pprintparams = 1 THEN
                     @Paramstr
                   ELSE
                     ''
                 END
      FROM       [CapsPay].Aa_Eor eor
      INNER JOIN (SELECT ideor,
                         tax_state,
                         tax_code,
                         SUM(isnull(tax_gross, 0)) AS LWT_gross,
                         SUM(isnull(tax_taxable, 0)) AS LWT_taxable,
                         SUM(isnull(tax_amount, 0)) AS LWT
                  FROM   #tmptax
                  WHERE  pay_sheet_id = 0
                  GROUP  BY
                   #tmptax.ideor,
                   tax_state,
                   tax_code) taxes ON eor.eor_id = taxes.ideor
                                      AND eor.is_deleted = 0
      GROUP      BY
        eor.eor_id,
        taxes.tax_state,
        tax_code

      --ORDER BY NULL;
      --  -----------------------------------
      --  final sorted resultset
      --  -----------------------------------
      SELECT ideor,
             eor_employee_id AS ideor_employee,
             crectype,
             employee_type,
             pay_sheet_id AS idPay_Sheet,
             client_name,
             project_name,
             ssn,
             ssn_masked,
             payee,
             birth_date,
             address1,
             address2,
             city,
             state,
             zip,
             phone1,
             check_number,
             check_date,
             check_status,
             is_void,
             is_negative,
             is_adjustment,
             cltaxstate,
             cltaxcode,
             nlwtgross,
             nlwttaxable,
             nlwt,
             tax_year_month,
             pmt_year_month,
             liability_date AS liability_date,
             payment_comment,
             am_creportuser,
             am_ccompany,
             am_ctitle,
             paramstr,
             country,
             l_ideor,
             l_pay_date,
             l_description,
             tax_type_id AS idTax_type,
             tax_type,
             is_employee_tax,
             l_country,
             l_state,
             l_calculated_on,
             l_taxable,
             l_amount,
             last_sort
      FROM   #treport
      ORDER  BY
        am_ccompany,
        cltaxstate,
        cltaxcode,
        CASE employee_type
          WHEN 'W2' THEN
            1
          WHEN 'CORP' THEN
            2
          ELSE
            3
        END,
        crectype,
        employee_type,
        iif(@Pshowadjustment = 2, pay_sheet_id, 0),
        CASE
          WHEN @Paggregateby = 'Check' THEN
            check_number
          ELSE
            ssn
        END,
        CASE
          WHEN @Paggregateby = 'Employee'
                OR @Paggregateby = 'Employee with Check' THEN
            CONVERT(VARCHAR, check_date, 101)
          ELSE
            check_number
        END,
        check_number,
        check_date,
        is_negative DESC,
        nlwtgross;

      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#tmpKeysPS') IS NOT NULL
        DROP TABLE #tmpkeysps

      IF OBJECT_ID('tempdb..#tmpTax') IS NOT NULL
        DROP TABLE #tmptax

      IF OBJECT_ID('tempdb..#tmpQtr') IS NOT NULL
        DROP TABLE #tmpqtr

      IF OBJECT_ID('tempdb..#tmpSum') IS NOT NULL
        DROP TABLE #tmpsum

      IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport

      IF OBJECT_ID('tempdb..#tmp_liabilities') IS NOT NULL
        DROP TABLE #tmp_liabilities

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id
  ----------------------------------------------------------------------------------------------------
  END

GO
GRANT EXECUTE ON  [CapsPay].[rp_local_tax_deposit] TO [db_executor]
GO
