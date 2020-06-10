SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_fed_tax_deposit](@pCorp            VARCHAR(50),
                                                 @pCountry            VARCHAR(50),
                                                 @pClient_from          VARCHAR(50),
												 @pClient_to          VARCHAR(50),
                                                 @pProject_from         VARCHAR(50),
												 @pProject_to         VARCHAR(50),
                                                 @pSSN_from           VARCHAR(50),
                                                 @pSsn_To             VARCHAR(50),
                                                 @pCheckDate_From    VARCHAR(50),
                                                 @pCheckDate_To      VARCHAR(50),
                                                 @pQuarter            CHAR(1),
                                                 @pYear               CHAR(4),
                                                 @pRadioButton2     TINYINT,-- Include Supplemental FUTA? (0 = default)
                                                 @pEmployeeTypeRB   VARCHAR(50),
                                                 @pAggregateBy       VARCHAR(50),-- -- Check, Employee, Employee with Check, Corp, Employee Type
                                                 @pShowAdjustment    TINYINT,-- 0 - exclude, 1 - include (default), 2 - adjustments only, 3 - break out adjustments
                                                 @pRadioButton       TINYINT,-- show payment comments (0 = default)
                                                 @pPrintParams       TINYINT,
                                                 @pShowTaxLiability TINYINT,
												 @pUserId            BIGINT,
                                                 @pEor             BIGINT
                                                 )
AS
    SPROC:

  BEGIN
      -- --------------------------------------------------------------------------------
      -- Target DB:   CAPS_PAY_PAYROLL
      --
      -- Description: Returns federal tax deposit data, by EOR, for a range of date parameters
      --
      -- Params:      see above. ** At a minimum, Year is required (either by Check Date or Year param)**
      --
      -- Test:       
      /*
      	-- 2015-07-30
      
      
       EXEC capsPay.rp_fed_tax_deposit 
          '3', -- pCorp VARCHAR(50),
          'US', -- pCountry VARCHAR(50),
          NULL, -- pClient_from VARCHAR(50),
		  NULL, -- pClient_from VARCHAR(50),
          NULL, -- pProject_from VARCHAR(50),
		  NULL, -- pClient_from VARCHAR(50),
          NULL, -- pSSN_from VARCHAR(50),
          NULL, -- pSSN_to VARCHAR(50),
          '2016-06-02', -- pCheckDate_from VARCHAR(50),
          '2016-06-02', -- pCheckDate_to VARCHAR(50),
          '2', -- pQuarter CHAR(1),
          '2016', -- pYear CHAR(4),
          1, -- pRadioButton2 TINYINT, -- Include Supplemental FUTA? (0 = default)
          'All', -- pEmployeeTypeRB VARCHAR(50),
          'Check', -- pAggregateBy VARCHAR(50),   -- Check, Employee, Employee with Check, Corp, Employee Type
          1, -- pShowAdjustment TINYINT,    -- 0 - exclude, 1 - include (default), 2 - adjustments only, 3 - break out adjustments
          1, -- pRadioButton TINYINT, -- show payment comments (0 = default)
          1, -- pPrintParams TINYINT,
          0, -- pShowTaxLiability TINYINT,
          707, -- pUserId BIGINT(20)
          3 -- peor BIGINT(20),
      
      
      	EXEC capspay.rp_fed_tax_deposit 
          '3', -- pCorp VARCHAR(50),
          'US', -- pCountry VARCHAR(50),
          NULL, -- pClient_from VARCHAR(50),
		  NULL, -- pClient_from VARCHAR(50),
          NULL, -- pProject_from VARCHAR(50),
		  NULL, -- pProject_from VARCHAR(50),
          NULL, -- pSSN_from VARCHAR(50),
          NULL, -- pSSN_to VARCHAR(50),
          NULL, -- pCheckDate_from VARCHAR(50),
          NULL, -- pCheckDate_to VARCHAR(50),
          '3', -- pQuarter CHAR(1),
          '2015', -- pYear CHAR(4),
          1, -- pRadioButton2 TINYINT, -- Include Supplemental FUTA? (0 = default)
          'All', -- pEmployeeTypeRB VARCHAR(50),
          'Employee', -- pAggregateBy VARCHAR(50),   -- Check, Employee, Employee with Check, Corp, Employee Type
          1, -- pShowAdjustment TINYINT,    -- 0 - exclude, 1 - include (default), 2 - adjustments only, 3 - break out adjustments
          1, -- pRadioButton TINYINT, -- show payment comments (0 = default)
          1, -- pPrintParams TINYINT,
          0, -- pShowTaxLiability TINYINT,
          707, -- pUserId BIGINT(20)
          3 -- peor BIGINT(20),

      
      EXEC capspay.rp_fed_tax_deposit 
          '3', -- pCorp VARCHAR(50),
          'US', -- pCountry VARCHAR(50),
          NULL, -- pClient_from VARCHAR(50),
          NULL, -- pProject_from VARCHAR(50),
          NULL, -- pSSN_from VARCHAR(50),
          NULL, -- pSSN_to VARCHAR(50),
          NULL, -- pCheckDate_from VARCHAR(50),
          NULL, -- pCheckDate_to VARCHAR(50),
          '3', -- pQuarter CHAR(1),
          '2015', -- pYear CHAR(4),
          1, -- pRadioButton2 TINYINT, -- Include Supplemental FUTA? (0 = default)
          'All', -- pEmployeeTypeRB VARCHAR(50),
          'Employee with Check', -- pAggregateBy VARCHAR(50),   -- Check, Employee, Employee with Check, Corp, Employee Type
          1, -- pShowAdjustment TINYINT,    -- 0 - exclude, 1 - include (default), 2 - adjustments only, 3 - break out adjustments
          1, -- pRadioButton TINYINT, -- show payment comments (0 = default)
          1, -- pPrintParams TINYINT,
          0, -- pShowTaxLiability TINYINT,
		  'CSV',
		  707, -- pUserId BIGINT(20)
          3 -- peor BIGINT(20),
          
      
      
      
      
      EXEC Capspay.rp_fed_tax_deposit 
          '3', -- pCorp VARCHAR(50),
          'US', -- pCountry VARCHAR(50),
          NULL, -- pClient_from VARCHAR(50),
          NULL, -- pClient_to VARCHAR(50),
          NULL, -- pProject_from VARCHAR(50),
          NULL, -- pProject_to VARCHAR(50),
          NULL, -- pSSN_from VARCHAR(50),
          NULL, -- pSSN_to VARCHAR(50),
          NULL, -- pCheckDate_from VARCHAR(50),
          NULL, -- pCheckDate_to VARCHAR(50),
          '3', -- pQuarter CHAR(1),
          '2015', -- pYear CHAR(4),
          1, -- pRadioButton2 TINYINT, -- Include Supplemental FUTA? (0 = default)
          'All', -- pEmployeeTypeRB VARCHAR(50),
          'Corp', -- pAggregateBy VARCHAR(50),   -- Check, Employee, Employee with Check, Corp, Employee Type
          1, -- pShowAdjustment TINYINT,    -- 0 - exclude, 1 - include (default), 2 - adjustments only, 3 - break out adjustments
          1, -- pRadioButton TINYINT, -- show payment comments (0 = default)
          1, -- pPrintParams TINYINT,
          0, -- pShowTaxLiability TINYINT,
		  'CSV',
          707, -- pUserId BIGINT(20)
			3 -- peor BIGINT(20),
      
      
      EXEC Capspay.rp_fed_tax_deposit 
          '3', -- pCorp VARCHAR(50),
          'US', -- pCountry VARCHAR(50),
          NULL, -- pClient_from VARCHAR(50),
          NULL, -- pProject_from VARCHAR(50),
          NULL, -- pSSN_from VARCHAR(50),
          NULL, -- pSSN_to VARCHAR(50),
          NULL, -- pCheckDate_from VARCHAR(50),
          NULL, -- pCheckDate_to VARCHAR(50),
          '2', -- pQuarter CHAR(1),
          '2015', -- pYear CHAR(4),
          1, -- pRadioButton2 TINYINT, -- Include Supplemental FUTA? (0 = default)
          'All', -- pEmployeeTypeRB VARCHAR(50),
          'Employee Type', -- pAggregateBy VARCHAR(50),   -- Check, Employee, Employee with Check, Corp, Employee Type
          1, -- pShowAdjustment TINYINT,    -- 0 - exclude, 1 - include (default), 2 - adjustments only, 3 - break out adjustments
          1, -- pRadioButton TINYINT, -- show payment comments (0 = default)
          1, -- pPrintParams TINYINT,
          0, -- pShowTaxLiability TINYINT,
		  'CSV',
		  707, -- pUserId BIGINT(20)
          3 -- peor BIGINT(20),
          
      
      EXEC capspay.rp_fed_tax_deposit 
          '3', -- pCorp VARCHAR(50),
          'US', -- pCountry VARCHAR(50),
          NULL, -- pClient_from VARCHAR(50),
          NULL, -- pProject_from VARCHAR(50),
          NULL, -- pSSN_from VARCHAR(50),
          NULL, -- pSSN_to VARCHAR(50),
          NULL, -- pCheckDate_from VARCHAR(50),
          NULL, -- pCheckDate_to VARCHAR(50),
          '3', -- pQuarter CHAR(1),
          '2015', -- pYear CHAR(4),
          1, -- pRadioButton2 TINYINT, -- Include Supplemental FUTA? (0 = default)
          'All', -- pEmployeeTypeRB VARCHAR(50),
          'Employee Type', -- pAggregateBy VARCHAR(50),   -- Check, Employee, Employee with Check, Corp, Employee Type
          1, -- pShowAdjustment TINYINT,    -- 0 - exclude, 1 - include (default), 2 - adjustments only, 3 - break out adjustments
          1, -- pRadioButton TINYINT, -- show payment comments (0 = default)
          1, -- pPrintParams TINYINT,
          0, -- pShowTaxLiability TINYINT,
		  'CSV',
		  707, -- pUserId BIGINT(20)
          3 -- peor BIGINT(20),
      */
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @Is_1042 SMALLINT;
      DECLARE @Errorstr VARCHAR(1000);
      DECLARE @Includecomments SMALLINT;
      DECLARE @Is_Includesupfuta SMALLINT;
      DECLARE @Paramstr VARCHAR(1000);
      DECLARE @Pay_Period_Q CHAR(6);
      DECLARE @Username VARCHAR(80);
      DECLARE @Reporttitle VARCHAR(200);
      DECLARE @Sql NVARCHAR(Max);

      IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#tmpKeysPS') IS NOT NULL
        DROP TABLE #tmpkeysps

      IF OBJECT_ID('tempdb..#tmpChk') IS NOT NULL
        DROP TABLE #tmpchk

      IF OBJECT_ID('tempdb..#tmpTax') IS NOT NULL
        DROP TABLE #tmptax

      IF OBJECT_ID('tempdb..#tmpKeys2') IS NOT NULL
        DROP TABLE #tmpkeys2

      IF OBJECT_ID('tempdb..#tmpPSTax') IS NOT NULL
        DROP TABLE #tmppstax

      IF OBJECT_ID('tempdb..#tmpTaxAgg') IS NOT NULL
        DROP TABLE #tmptaxagg

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id


        CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      SET @Sql='INSERT INTO #tmp_client_id Select '
               + REPLACE(@pClient_from, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql



      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id
      CREATE TABLE #tmp_project_id
        (
           project_id INT
        )

      SET @Sql='INSERT INTO #tmp_project_id Select '
               + REPLACE(@pProject_from, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql



      CREATE TABLE #treport
        (
           ideor          BIGINT,
           crectype        VARCHAR(25),
           employee_type   VARCHAR(5),
           idpay_sheet    BIGINT,
           country         VARCHAR(20),
           pay_year_month  INT,
           client_name     VARCHAR(100),
           project_name    VARCHAR(100),
           ssn             VARCHAR(20),
           ssn_masked      VARCHAR(20),
           payee           VARCHAR(100),
           fed_id          VARCHAR(20),
           corp_name       VARCHAR(150),
           cchkno          VARCHAR(20),
           is_void         TINYINT,
           is_negative     TINYINT,
           is_adjustment   TINYINT,
           nfwtgross       DECIMAL(20, 2),
           nfwttaxable     DECIMAL(20, 2),
           nfwt            DECIMAL(20, 2),
           nficagross      DECIMAL(20, 2),
           nficaertaxable  DECIMAL(20, 2),
           nficaer         DECIMAL(20, 2),
           nficaeetaxable  DECIMAL(20, 2),
           nficaee         DECIMAL(20, 2),
           nmedigross      DECIMAL(20, 2),
           nmedieetaxable  DECIMAL(20, 2),
           nmediee         DECIMAL(20, 2),
           nmedi2gross     DECIMAL(20, 2),
           nmedi2eetaxable DECIMAL(20, 2),
           nmedi2ee        DECIMAL(20, 2),
           nmediertaxable  DECIMAL(20, 2),
           nmedier         DECIMAL(20, 2),
           nfutagross      DECIMAL(20, 2),
           nfutataxable    DECIMAL(20, 2),
           nfuta           DECIMAL(20, 2),
           other_heading   VARCHAR(100),
           nothergross     DECIMAL(20, 2),
           nothertaxable   DECIMAL(20, 2),
           nother          DECIMAL(20, 2),
           dcheck          DATETIME,
           check_status    CHAR(1),
           -- tax payment related
           tax_year_month  INT,
           pmt_year_month  INT,
           liability_date  DATETIME,
           payment_comment VARCHAR(255),
           am_creportuser  VARCHAR(50),
           am_ccompany     VARCHAR(100),
           am_ctitle       VARCHAR(50),
           paramstr        VARCHAR(255),
		   is_tax_relief   BIT NULL
        );

      IF @pEor IS NULL
        BEGIN
            ALTER TABLE #treport
              ADD l_ideor BIGINT, l_pay_date DATE, l_description VARCHAR(100), idtax_type BIGINT, tax_type VARCHAR(40), is_employee_tax INT, l_country VARCHAR(20), l_state VARCHAR(20),
              l_calculated_on
              DECIMAL (
              18, 2), l_taxable DECIMAL (18, 2), l_amount DECIMAL (18, 2), last_sort VARCHAR(20), aggregate_by VARCHAR(50);

            SELECT *
            FROM   #treport;

            RETURN
        END;

      SET @pShowTaxLiability = isnull(@pShowTaxLiability, 0);

      -- Development
      IF isnull(@pEor, '') = '' -- running from CR, not Application
        BEGIN
            SET @pCorp = '57'; -- set to 57 when finished Dev - used for faster 'Database Verify'    
            SET @pCountry = NULL;
            SET @pClient_from = NULL;
            SET @pClient_from = NULL;
            SET @pProject_from = NULL;
            SET @pProject_from = NULL;
            SET @pSSN_from = '100581804';
            SET @pSsn_To = '100581804';
            SET @pCheckDate_From = NULL;
            SET @pCheckDate_To = NULL;
            SET @pQuarter = 5;
            SET @pYear = 2013;
            SET @pEmployeeTypeRB = 'All';
            SET @pAggregateBy = 'Employee with Check';
            SET @pShowAdjustment = 1; -- 0 - exclude, 1 - include (default), 2 - adjustments only
            SET @pUserId = 8;
        END;

      --  -----------------------------------
      --  check for valid parameters/set defaults
      --  -----------------------------------
      IF @pCountry IS NULL
        BEGIN
            SET @pCountry = 'US';
        END;

      SET @Is_1042 = 0;

      IF @pCountry = '1042'
        BEGIN
            SET @Is_1042 = 1;
            SET @pCountry = 'US';
        END;

      --  if year is null, set to current year
      IF @pYear IS NULL
        BEGIN
            SET @pYear = YEAR(GETDATE());
        END;

      --  if dates entered, set year and don't allow cross year
      IF @pCheckDate_From IS NOT NULL AND  @pCheckDate_From != ''
        BEGIN
            IF YEAR(@pCheckDate_From) <> YEAR(@pCheckDate_To)
              BEGIN
                  SET @Errorstr = 'Dates must not span years';
              END
            ELSE
              BEGIN
                  SET @pYear = YEAR(@pCheckDate_From);
              END;
        END;

      --  check quarter and year, and pay_period_q
      IF @pQuarter = '5'
        BEGIN
            SET @pQuarter = NULL;
        END;

      SET @Pay_Period_Q = NULL;

      IF isnull(@pQuarter, '') != ''
        BEGIN
            SET @Pay_Period_Q = concat(CAST(@pYear AS CHAR(4)), [CapsPay].lpad(CAST(@pQuarter AS CHAR(2)), 2, '0'));
        END;

	   PRINT @Pay_Period_Q 
      IF @pAggregateBy IS NULL
        BEGIN
            SET @pAggregateBy = 'Check';
        END;

      IF @pShowAdjustment IS NULL
        BEGIN
            SET @pShowAdjustment = 1; -- include
        END;

      SET @Includecomments = isnull(@pRadioButton, 0);
      --	supplemental FUTA
      SET @Is_Includesupfuta = 0;

      IF isnull(@pRadioButton2, 0) = 1
        BEGIN
            SET @Is_Includesupfuta = 1; -- include
        END;

      --  -----------------------------------
      --  Parameter/criteria string
      --  -----------------------------------
      SET @Paramstr = '';

      IF @pCorp IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Corp: ', (SELECT corp_name
                                                         FROM   [CapsPay].Aa_Eor
                                                         WHERE  eor_id = @pCorp), ';    ');
        END;

      IF @pCountry IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Country: ', @pCountry, ';    ');
        END;

      IF @pClient_from IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Client: ', @pClient_from);

            --IF @pClient_from IS NOT NULL
            --   AND @pClient_from != @pClient_from
            --  BEGIN
            --      SET @Paramstr = concat(@Paramstr, ' to ', @pClient_from, ';    ')
            --  END;
            --ELSE
            --  BEGIN
                  SET @Paramstr = concat(@Paramstr, ';    ');
              --END;
        END;

      IF @pProject_from IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Project: ', @pProject_from);

            IF @pProject_from IS NOT NULL
               AND @pProject_from != @pProject_from
              BEGIN
                  SET @Paramstr = concat(@Paramstr, ' to ', @pProject_from, ';    ');
              END;
            ELSE
              BEGIN
                  SET @Paramstr = concat(@Paramstr, ';    ');
              END;
        END;

      IF @pSSN_from IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'SSN: ', @pSSN_from);

            IF @pSsn_To IS NOT NULL
               AND @pSsn_To != @pSSN_from
              BEGIN
                  SET @Paramstr = concat(@Paramstr, ' to ', @pSsn_To, ';    ');
              END
            ELSE
              BEGIN
                  SET @Paramstr = concat(@Paramstr, ';    ');
              END;
        END;

      IF @pCheckDate_From IS NOT NULL AND @pCheckDate_To != ''
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Check Date: ', format(CONVERT(DATETIME, LEFT(@pCheckDate_From, 10)), 'MM/dd/yyyy'));

            IF @pCheckDate_To IS NOT NULL
               AND LEFT(@pCheckDate_To, 10) != LEFT(@pCheckDate_From, 10)
              BEGIN
                  SET @Paramstr = concat(@Paramstr, ' to ', format(CONVERT(DATETIME, LEFT(@pCheckDate_To, 10)), 'MM/dd/yyyy'), ';    ');
              END;
            ELSE
              BEGIN
                  SET @Paramstr = concat(@Paramstr, ';    ');
              END;
        END;

      SET @Paramstr = concat(@Paramstr, 'Quarter: ', CASE
                                                       WHEN @pQuarter IS NULL THEN
                                                         'Full Year'
                                                       ELSE
                                                         @pQuarter
                                                     END, ';    ');

      IF @pYear IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Year: ', @pYear, ';    ');
        END;

      IF @pRadioButton2 IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Include Supplemental FUTA?: ', (CASE @pRadioButton2
                                                                                 WHEN 0 THEN
                                                                                   'Exclude'
                                                                                 WHEN 1 THEN
                                                                                   'Include'
                                                                               END), ';    ');
        END;

      IF @pEmployeeTypeRB IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Employee Type: ', @pEmployeeTypeRB, ';    ');
        END;

      IF @pAggregateBy IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Aggregate By: ', @pAggregateBy, ';    ');
        END;

      IF @pShowAdjustment IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Adjustments: ', (CASE @pShowAdjustment
                                                                  WHEN 0 THEN
                                                                    'Exclude'
                                                                  WHEN 1 THEN
                                                                    'Include'
                                                                  WHEN 2 THEN
                                                                    'Adjustments only'
                                                                END), '; ');
        END;

      IF @pShowTaxLiability IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Tax Liability: ', (CASE @pShowTaxLiability
                                                                    WHEN 0 THEN
                                                                      'Exclude'
                                                                    WHEN 1 THEN
                                                                      'Include'
                                                                  END), '; ');
        END;

      SELECT @Username = concat(isnull(usr.first_name, ''), ' ', isnull(usr.last_name, ''))
      FROM   CapsPay.Sys_Security_User usr
      WHERE  usr.security_user_id = @pUserId;

      /* SET @reportTitle = CONCAT(IF(@pCountry = 'US', 
      		(IF(@is_1042 = 1, '1042 - ', '')), CONCAT(@pCountry, ' - ')), 'Federal Tax Deposit Report');
      		*/
      SET @Reporttitle = concat(CASE
                                  WHEN @pCountry = 'US'
                                       AND @Is_1042 = 1 THEN
                                    '1042 - '
                                  ELSE
                                    ''
                                END, concat(@pCountry, ' - '), 'Federal Tax Deposit Report');

      --  -----------------------------------
      --  Temp tables 
      --  -----------------------------------
      CREATE TABLE #tmpkeys
        (
           ideor               BIGINT,
           invoice_group_id     BIGINT,
           idpay_sheet         BIGINT,
           check_number         INT,
           idpay_card           BIGINT,
           pay_sheet_reprint_id BIGINT,
           pay_year_month       INT,
           employee_type        VARCHAR(20),
           total_gross          DECIMAL(20, 2),
           is_void              TINYINT DEFAULT 0,
           is_negative          TINYINT DEFAULT 0,
           is_adjustment        TINYINT DEFAULT 0,
           pay_date             DATETIME,
		   is_tax_relief        BIT NULL
        );

      CREATE INDEX Ix_invoice_group_id
        ON #tmpkeys (invoice_group_id);

      CREATE INDEX Ix_idpay_sheet
        ON #tmpkeys (idpay_sheet);

      CREATE INDEX Ix_idpay_card
        ON #tmpkeys (idpay_card);

      CREATE TABLE #tmpkeysps
        (
           idpay_sheet  BIGINT,
           check_number  INT,
           employee_type VARCHAR(20),
           is_adjustment TINYINT DEFAULT 0,
           PRIMARY KEY (idpay_sheet)
        );

      CREATE INDEX Ix_idpay_sheet
        ON #tmpkeysps (idpay_sheet);

      CREATE TABLE #tmpchk
        (
           idpay_sheet   BIGINT,
           payment_status VARCHAR(20),
           is_negative    TINYINT DEFAULT 0,
           check_number   VARCHAR(1000)
        );

      CREATE INDEX Ix_idpay_sheet
        ON #tmpchk (idpay_sheet);

      CREATE TABLE #tmptax
        (
           idtable          BIGINT IDENTITY (1, 1),
           ideor           BIGINT,
           invoice_group_id BIGINT,
           country          VARCHAR(20),
           pay_year_month   INT,
           idpay_sheet     BIGINT,
           total_gross      DECIMAL(20, 2),
           is_void          TINYINT DEFAULT 0,
           is_negative      TINYINT DEFAULT 0,
           idtax_type      BIGINT,
           tax_code         VARCHAR(10),
           tax_code_heading VARCHAR(100),
           tax_taxable      DECIMAL(20, 2),
           tax_gross        DECIMAL(20, 2),
           tax_amount       DECIMAL(20, 2),
           pay_date         DATETIME NULL,
           pay_year_quarter INT,
           PRIMARY KEY (idtable)
        );

      CREATE INDEX Ix_invoice_group_id
        ON #tmptax (invoice_group_id);

      CREATE INDEX Ix_idpay_sheet
        ON #tmptax (idpay_sheet);

      --  -----------------------------------
      --  Grab all the keys
      --  -----------------------------------
      INSERT INTO #tmpkeys
                  (ideor,
                   invoice_group_id,
                   idpay_sheet,
                   check_number,
                   pay_sheet_reprint_id,
                   pay_year_month,
                   employee_type,
                   total_gross,
                   is_negative,
                   pay_date,
				   is_tax_relief)
      SELECT     inv_grp.eor_id,
                 inv.invoice_group_id,
                 sheet.pay_sheet_id,
                 sheet.check_number,
                 sheet.pay_sheet_reprint_id,
                 MIN(eor_tax.pay_year_month) AS pay_year_month,
                 CASE
                   WHEN emp_type.employee_type = 'CORP' THEN
                     'CORP'
                   ELSE
                     'W2'
                 END AS employee_type,
                 0 AS total_gross,
                 CASE WHEN  CONVERT(SMALLINT, isnull(tcha.is_void_check, 0)) + CONVERT(SMALLINT, isnull(tcha.is_negative_adjustment, 0)) >= 1 THEN 1 ELSE 0 END AS is_negative,
                 MAX(inv_grp.pay_date) AS pay_date,
				 eor_tax.Is_Tax_Relief AS is_tax_relief
      FROM       [CapsPay].Pr_Invoice_Group inv_grp
      INNER JOIN [CapsPay].Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                             AND inv.is_deleted = 0
      INNER JOIN [CapsPay].Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                             AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Ps_Pay_Sheet sheet ON inv_grp.invoice_group_id = sheet.invoice_group_id
                                                 AND sheet.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tcHeader ON sheet.pay_sheet_id = tcHeader.pay_sheet_id
                                                          AND tcHeader.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcHeader.timecard_header_id = tcha.timecard_header_id
                                                               AND tcha.is_deleted = 0
      INNER JOIN [CapsPay].Ps_Eor_Tax eor_tax ON tcHeader.timecard_header_id = eor_tax.timecard_header_id
                                                 AND eor_tax.is_deleted = 0
      INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp ON sheet.eor_employee_id = eor_emp.eor_employee_id
      INNER JOIN [CapsPay].Eo_Eor_Employee_Master ee_mast ON eor_emp.eor_employee_master_id = ee_mast.eor_employee_master_id
      INNER JOIN [CapsPay].Aa_Employee_Type emp_type ON sheet.employee_type_id = emp_type.employee_type_id
                                                        AND emp_type.is_deleted = 0
      INNER JOIN [CapsPay].Cl_Client cli ON inv_grp.client_id = cli.client_id
                                            AND cli.is_deleted = 0
      INNER JOIN [CapsPay].Cl_Project proj ON inv_grp.project_id = proj.project_id
                                              AND proj.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Tax_Type taxType ON eor_tax.tax_type_id = taxType.tax_type_id
                                                  AND taxType.is_deleted = 0
      WHERE      inv_grp.eor_id = isnull(@pCorp, inv_grp.eor_id)
                 AND (@pClient_from IS NULL
                       OR cli.client_id IN (SELECT client_id
                                             FROM   #tmp_client_id))
                 AND (@pProject_from IS NULL
                       OR (Proj.project_id IN (SELECT project_id
                                           FROM   #tmp_project_id)))
                 AND (@pSSN_from IS NULL OR @pSSN_from = ''
                       OR (ee_mast.ssn >= @pSSN_from
                           AND ee_mast.ssn <= @pSsn_To))
                 AND (@pCheckDate_From IS NULL OR @pCheckDate_From = ''
                       OR (sheet.pay_date >= @pCheckDate_From
                           AND sheet.pay_date <= @pCheckDate_To))
                 AND (@Pay_Period_Q IS NULL
                       OR (concat(CAST(LEFT(eor_tax.pay_year_month, 4) AS CHAR(4)), [CapsPay].lpad(CAST(FLOOR(((RIGHT(eor_tax.pay_year_month, 2) - 1) / 3) + 1) AS CHAR(2)), 2, '0')) = @Pay_Period_Q))
                 AND LEFT(eor_tax.pay_year_month, 4) = @pYear
                 AND eor_tax.country = @pCountry
                 AND ((@Is_1042 = 0
                       AND NOT(taxType.tax_type LIKE '%FIT-CORP%'))
                       OR (@Is_1042 = 1
                           AND (taxType.tax_type LIKE '%FIT-CORP%')))
                 AND (isnull(@pEmployeeTypeRB, 'All') = 'All'
                       OR ((@pEmployeeTypeRB = 'Corp'
                            AND emp_type.employee_type = 'CORP')
                            OR (@pEmployeeTypeRB = 'W2'
                                AND emp_type.employee_type != 'CORP')))
                 AND inv_grp.is_sent_to_accounting = 1
                 AND ((@pShowAdjustment = 0
                       AND batch.batch_type != 'Adjustment') -- exclude adjustments 
                       OR (@pShowAdjustment = 2
                           AND batch.batch_type = 'Adjustment') -- adjustments only
                       OR (@pShowAdjustment IN (1, 3))-- include (default)
                     )
                 AND inv_grp.is_deleted = 0
      GROUP      BY
        inv_grp.eor_id,
        inv_grp.invoice_group_id,
        inv.invoice_group_id,
        sheet.pay_sheet_id,
        sheet.check_number,
        -- isnull([CapsPay].greatest(tcha.is_void_check, tcha.is_negative_adjustment), 0),
		CONVERT(SMALLINT, isnull(tcha.is_void_check, 0)),
		CONVERT(SMALLINT, isnull(tcha.is_negative_adjustment, 0)),
        sheet.pay_sheet_reprint_id,-- eor_tax.pay_year_month, 
        emp_type.employee_type,
		eor_tax.Is_Tax_Relief;

      IF EXISTS(SELECT *
                FROM   Information_schema.Tables
                WHERE  table_name = 'zzz_tmpKeys')
        DROP TABLE Zzz_Tmpkeys;

      SELECT *
      INTO   Zzz_Tmpkeys
      FROM   #tmpkeys;

      --
      --	pay sheet keys table
      --
      INSERT #tmpkeysps
             (idpay_sheet,
              check_number,
              employee_type,
              is_adjustment)
      SELECT idpay_sheet,
             check_number,
             employee_type,
             MAX(is_negative) AS is_adjustment
      FROM   #tmpkeys
      GROUP  BY
        idpay_sheet,
        check_number,
        employee_type
      -- ORDER BY NULL
      ;

      IF EXISTS(SELECT *
                FROM   Information_schema.Tables
                WHERE  table_name = 'zzz_tmpKeysPS')
        DROP TABLE Zzz_Tmpkeysps;

      SELECT *
      INTO   Zzz_Tmpkeysps
      FROM   #tmpkeysps;

      --
      --	checks
      --
      INSERT #tmpchk
      SELECT     #tmpkeysps.idpay_sheet,
                 MAX(payment_status) payment_status,
                 -- isnull([CapsPay].greatest(tcha.is_void_check, tcha.is_negative_adjustment), 0) AS is_negative,
				CASE WHEN  CONVERT(SMALLINT, isnull(tcha.is_void_check, 0)) + CONVERT(SMALLINT, isnull(tcha.is_negative_adjustment, 0)) >= 1 THEN 1 ELSE 0 END AS is_negative,
                 MIN(COALESCE(payment.check_number, 'N/A')) AS check_number
      FROM       #tmpkeysps
      LEFT JOIN  [CapsPay].Ps_Pay_Sheet sheetReissue ON #tmpkeysps.idpay_sheet = sheetReissue.pay_sheet_reprint_id
                                                        AND sheetReissue.is_deleted = 0
      INNER JOIN [CapsPay].Ps_Payment payment ON COALESCE(sheetReissue.pay_sheet_id, #tmpkeysps.idpay_sheet) = payment.pay_sheet_id
                                                 AND payment.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON sheetReissue.pay_sheet_id = tcHeader.pay_sheet_id
                                                        AND tcHeader.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcHeader.timecard_header_id = tcha.timecard_header_id
                                                               AND tcha.is_deleted = 0
      GROUP      BY
        #tmpkeysps.idpay_sheet,
        -- isnull([CapsPay].greatest(tcha.is_void_check, tcha.is_negative_adjustment), 0),
		CONVERT(SMALLINT, isnull(tcha.is_void_check, 0)),
		CONVERT(SMALLINT, isnull(tcha.is_negative_adjustment, 0)),
        payment.check_number
      -- ORDER BY NULL
      ;

      IF EXISTS(SELECT *
                FROM   Information_schema.Tables
                WHERE  table_name = 'zzz_tmpChk')
        DROP TABLE Zzz_Tmpchk;

      SELECT *
      INTO   Zzz_Tmpchk
      FROM   #tmpchk;

      --  -----------------------------------
      --  Gross wages
      --  -----------------------------------
      -- select * from zzz_tmpKeys where idpay_sheet = 1120568;
      UPDATE #tmpkeys
      SET    #tmpkeys.total_gross = tg.total_gross,
             #tmpkeys.is_adjustment = tg.is_adjustment
      FROM   #tmpkeys
             INNER JOIN (SELECT     #tmpkeysps.idpay_sheet,
                                    is_adjustment,
                                    -- isnull([CapsPay].greatest(tcha.is_void_check, tcha.is_negative_adjustment), 0) AS is_negative,
									CASE WHEN  CONVERT(SMALLINT, isnull(tcha.is_void_check, 0)) + CONVERT(SMALLINT, isnull(tcha.is_negative_adjustment, 0)) >= 1 THEN 1 ELSE 0 END AS is_negative,
                                    SUM(isnull(tcg.g_gross, 0)) AS total_gross
                         FROM       #tmpkeysps
                         INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON #tmpkeysps.idpay_sheet = tcHeader.pay_sheet_id
                                                                           AND tcHeader.is_deleted = 0
                         INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tcHeader.timecard_header_id = tcg.timecard_header_id
                                                                     AND tcg.is_deleted = 0
                         LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcHeader.timecard_header_id = tcha.timecard_header_id
                                                                                  AND tcha.is_deleted = 0
                         GROUP      BY
                          #tmpkeysps.idpay_sheet,
--                          isnull([CapsPay].greatest(tcha.is_void_check, tcha.is_negative_adjustment), 0),
						   CONVERT(SMALLINT, isnull(tcha.is_void_check, 0)),
						   CONVERT(SMALLINT, isnull(tcha.is_negative_adjustment, 0)),
                          is_adjustment
                        -- ORDER BY NULL
                        ) tg ON #tmpkeys.idpay_sheet = tg.idpay_sheet
                                AND #tmpkeys.is_negative = tg.is_negative

      --
      --	duplicate keys table
      --
      SELECT *
      INTO   #tmpkeys2
      FROM   #tmpkeys;

      --  -----------------------------------
      --  EOR tax (EE and ER)
      --  -----------------------------------
      SELECT     #tmpkeysps.idpay_sheet,
                 eor_tax.country,
                 eor_tax.pay_year_month,
                 -- isnull([CapsPay].greatest(tcha.is_void_check, tcha.is_negative_adjustment), 0) AS is_negative,
				 CASE WHEN  CONVERT(SMALLINT, isnull(tcha.is_void_check, 0)) + CONVERT(SMALLINT, isnull(tcha.is_negative_adjustment, 0)) >= 1 THEN 1 ELSE 0 END AS is_negative,
                 eor_tax.tax_type_id,
                 isnull(taxType.tax_type, '') AS tax_type,
                 CASE
                   WHEN isnull(taxType.tax_type, '') LIKE '%FIT%' THEN
                     'FWT'
                   WHEN isnull(taxType.tax_type, '') LIKE '%-FICA%' THEN
                     'EE_FICA'
                   WHEN isnull(taxType.tax_type, '') LIKE '%-MEDI-%' THEN
                     'EE_MEDI'
                   WHEN isnull(taxType.tax_type, '') LIKE '%-MEDI2%' THEN
                     'EE_MEDI2'
                   WHEN isnull(taxType.tax_type, '') LIKE '%-ER_FICA%' THEN
                     'ER_FICA'
                   WHEN isnull(taxType.tax_type, '') LIKE '%-ER_MEDI%' THEN
                     'ER_MEDI'
                   WHEN isnull(taxType.tax_type, '') LIKE '%-ER_FUTA%' THEN
                     'ER_FUTA'
                   ELSE
                     'OTHER'
                 END AS tax_code,
                 CASE
                   WHEN #tmpkeysps.employee_type != 'W2' THEN
                     concat(CASE
                              WHEN isnull(taxType.tax_type, '') LIKE '%FIT%' THEN
                                'FWT'
                              WHEN isnull(taxType.tax_type, '') LIKE '%-FICA%' THEN
                                'EE_FICA'
                              WHEN isnull(taxType.tax_type, '') LIKE '%-MEDI-%' THEN
                                'EE_MEDI'
                              WHEN isnull(taxType.tax_type, '') LIKE '%-MEDI2%' THEN
                                'EE_MEDI2'
                              WHEN isnull(taxType.tax_type, '') LIKE '%-ER_FICA%' THEN
                                'ER_FICA'
                              WHEN isnull(taxType.tax_type, '') LIKE '%-ER_MEDI%' THEN
                                'ER_MEDI'
                              WHEN isnull(taxType.tax_type, '') LIKE '%-ER_FUTA%' THEN
                                'ER_FUTA'
                              ELSE
                                'OTHER'
                            END, '(', #tmpkeysps.employee_type, ')')
                   ELSE
                     'OTHER'
                 END AS tax_code_heading,
                 CASE
                   WHEN isnull(taxType.tax_type, '') LIKE '%-ER_FUTA-SUP%' THEN
                     0
                   ELSE
                     SUM(isnull(eor_tax.amount_calculated_on, 0))
                 END AS tax_taxable,
                 -- SUM(IF(ISNULL(taxType.tax_type,'') LIKE '%-ER_FUTA-SUP%',0,ISNULL(eor_tax.calculated_on,0))) AS tax_taxable,
                 0 AS tax_gross,
                 SUM(isnull(eor_tax.amount, 0)) AS tax_amount,
				 eor_tax.Is_Tax_Relief AS is_tax_relief
      INTO       #tmppstax
      FROM       #tmpkeysps
      INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON #tmpkeysps.idpay_sheet = tcHeader.pay_sheet_id
                                                        AND tcHeader.is_deleted = 0
      INNER JOIN [CapsPay].Ps_Eor_Tax eor_tax ON tcHeader.timecard_header_id = eor_tax.timecard_header_id
                                                 AND eor_tax.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Tax_Type taxType ON eor_tax.tax_type_id = taxType.tax_type_id
                                                  AND taxType.is_fed = 1
                                                  AND taxType.is_deleted = 0
      -- INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tcHeader.timecard_header_id = tcg.timecard_header_id
                                                  -- AND tcg.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcHeader.timecard_header_id = tcha.timecard_header_id
                                                               AND tcha.is_deleted = 0
      WHERE      eor_tax.country = @pCountry
                 AND ((@Is_1042 = 0
                       AND NOT(taxType.tax_type LIKE '%FIT-CORP%'))
                       OR (@Is_1042 = 1
                           AND (taxType.tax_type LIKE '%FIT-CORP%')))
                 AND (@Is_Includesupfuta = 1
                       OR (@Is_Includesupfuta = 0
                           AND NOT(isnull(taxType.tax_type, '') LIKE '%-ER_FUTA-SUP%')))
      GROUP      BY
        #tmpkeysps.idpay_sheet,
        -- isnull([CapsPay].greatest(tcha.is_void_check, tcha.is_negative_adjustment), 0),
		CONVERT(SMALLINT, isnull(tcha.is_void_check, 0)),
		CONVERT(SMALLINT, isnull(tcha.is_negative_adjustment, 0)),
        taxType.tax_type,
        eor_tax.country,
        eor_tax.pay_year_month,
        eor_tax.tax_type_id,
        #tmpkeysps.employee_type,
		eor_tax.is_tax_relief
      -- ORDER BY NULL
      ;

      IF EXISTS(SELECT 1
                FROM   Information_schema.Tables
                WHERE  table_name = 'zzz_tmpPSTax'
                       AND table_type = 'BASE TABLE')
        DROP TABLE Zzz_Tmppstax;

      SELECT *
      INTO   Zzz_Tmppstax
      FROM   #tmppstax;

      --
      --	aggregate			
      --
      BEGIN Try
          INSERT INTO #tmptax
                      (ideor,
                       invoice_group_id,
                       country,
                       pay_year_month,
                       idpay_sheet,
                       total_gross,
                       is_negative,
                       idtax_type,
                       tax_code,
                       tax_code_heading,
                       tax_taxable,
                       tax_gross,
                       tax_amount,
                       pay_date,
                       pay_year_quarter)
          SELECT     #tmpkeys.ideor,
                     #tmpkeys.invoice_group_id,
                     taxes.country,
                     taxes.pay_year_month,
                     #tmpkeys.idpay_sheet,
                     #tmpkeys.total_gross,
                     taxes.is_negative,
                     taxes.tax_type_id,
                     taxes.tax_code,
                     taxes.tax_code_heading,
                     taxes.tax_taxable,
                     CASE
                       WHEN taxes.tax_type LIKE '%-ER_FUTA-SUP%' THEN
                         0
                       ELSE
                         isnull(#tmpkeys.total_gross, 0)
                     END AS tax_gross,
                     -- (IF(taxes.tax_type LIKE '%-ER_FUTA-SUP%',0,ISNULL(tmpKeys.total_gross,0))) AS tax_gross,     
                     --    sum(IF(ISNULL(taxType.tax_type,'') LIKE '%-ER_FUTA-SUP%',0,ISNULL(tmpKeys.total_gross,0))) AS tax_gross,     
                     --    SUM(IF(ISNULL(taxType.tax_type,'') LIKE '%-ER_FUTA-SUP%',0,ISNULL(eor_tax.taxable,0))) AS tax_gross,     
                     taxes.tax_amount,
                     #tmpkeys.pay_date,
                     -- CONVERT(INT, CONCAT(CONVERT(CHAR(4), DATEPART(yyyy, CONVERT(datetime, concat(convert(char(6), taxes.pay_year_month), '01')))),  RIGHT(CONCAT('00', CONVERT(varchar, DATEPART(q, CONVERT(datetime, concat(convert(char(6), taxes.pay_year_month), '01'))) * 3)), 2))) AS pay_year_quarter
                     -- 	CONCAT(SUBSTRING(CONVERT(VARCHAR(6), taxes.pay_year_month), 1, 4), RIGHT(CONCAT('00', RTRIM(LTRIM(SUBSTRING(CONVERT(VARCHAR(6), taxes.pay_year_month), 5, 2)))), 2), '01') as pay_year_quarter
                     CONVERT(INT, concat(SUBSTRING(CONVERT(CHAR(6), taxes.pay_year_month), 1, 4), RIGHT(concat('00', CONVERT(VARCHAR(2), DATEPART(Q, concat(SUBSTRING(CONVERT(VARCHAR(6),
                                                                                                                                                                      taxes.pay_year_month), 1
                                                                                                                                                            , 4), RIGHT
                                                                                                                                                     (
                                                                                                                                                                  concat('00', RTRIM(LTRIM(
                                                                                                                                                                               SUBSTRING(CONVERT (
                                                                                                                                                                               VARCHAR(6 ),
                                                                                                  taxes.pay_year_month), 5
                                                                                                  ,
                                                                                                  2)))), 2),
                                                                                                  '01'))) * 3), 2))) AS pay_year_quarter
          FROM       #tmpkeys
          INNER JOIN #tmppstax taxes ON #tmpkeys.idpay_sheet = taxes.idpay_sheet
                                        AND #tmpkeys.is_negative = taxes.is_negative
          -- ORDER BY NULL
          ;
      END Try

      BEGIN Catch
          SELECT error_message() AS ErrorMessage;

          PRINT error_message();

          IF EXISTS(SELECT 1
                    FROM   Information_schema.Tables
                    WHERE  table_name = 'zzz_federal_tax_deposit_tmpTax_Error'
                           AND table_type = 'BASE TABLE')
            DROP TABLE Zzz_Federal_Tax_Deposit_Tmptax_Error;

          -- select * from zzz_federal_tax_deposit_tmpTax_Error
          IF EXISTS(SELECT 1
                    FROM   Information_schema.Tables
                    WHERE  table_name = 'zzz_federal_tax_deposit_tmpTax_Error_tmpKeys'
                           AND table_type = 'BASE TABLE')
            DROP TABLE Zzz_Federal_Tax_Deposit_Tmptax_Error_Tmpkeys;

          -- select * from zzz_federal_tax_deposit_tmpTax_Error
          SELECT *
          INTO   Zzz_Federal_Tax_Deposit_Tmptax_Error_Tmpkeys
          FROM   #tmpkeys

          -- select * from zzz_federal_tax_deposit_tmpTax_Error_tmpKeys
          IF EXISTS(SELECT 1
                    FROM   Information_schema.Tables
                    WHERE  table_name = 'zzz_federal_tax_deposit_tmpTax_Error_tmpPSTax'
                           AND table_type = 'BASE TABLE')
            DROP TABLE Zzz_Federal_Tax_Deposit_Tmptax_Error_Tmppstax;

          -- select * from zzz_federal_tax_deposit_tmpTax_Error
          SELECT *
          INTO   Zzz_Federal_Tax_Deposit_Tmptax_Error_Tmppstax
          FROM   #tmppstax

          -- select * from zzz_federal_tax_deposit_tmpTax_Error_tmpPSTax
          /*
          		SELECT DISTINCT RIGHT(CONCAT('00', RTRIM(LTRIM(SUBSTRING(CONVERT(VARCHAR(6), pay_year_month), 5, 2)))), 2)
          		FROM ps_eor_tax where pay_year_month = 20157 OR pay_year_month = 201507
          
          SELECT ( 7.0 / 12.0) 
          
          SELECT tmpKeys.ideor,
          	tmpKeys.Invoice_Group_id,
          	taxes.country,
          	taxes.pay_year_month,
              tmpKeys.idpay_sheet,
              tmpKeys.total_gross,
          	taxes.is_negative,
              taxes.idtax_type,
          	taxes.tax_code,
          	taxes.tax_code_heading,
              taxes.tax_taxable,
              CASE WHEN taxes.tax_type LIKE '%-ER_FUTA-SUP%' THEN 0 ELSE ISNULL(tmpKeys.total_gross,0) END AS tax_gross,     
          	-- (IF(taxes.tax_type LIKE '%-ER_FUTA-SUP%',0,ISNULL(tmpKeys.total_gross,0))) AS tax_gross,     
          --    sum(IF(ISNULL(taxType.tax_type,'') LIKE '%-ER_FUTA-SUP%',0,ISNULL(tmpKeys.total_gross,0))) AS tax_gross,     
          --    SUM(IF(ISNULL(taxType.tax_type,'') LIKE '%-ER_FUTA-SUP%',0,ISNULL(eor_tax.taxable,0))) AS tax_gross,     
              taxes.tax_amount,
          	tmpKeys.pay_date,
          	CONVERT(INT, CONCAT(SUBSTRING(CONVERT(CHAR(6), taxes.pay_year_month), 1, 4), RIGHT(CONCAT('00', CONVERT(VARCHAR(2), DATEPART(q, CONCAT(SUBSTRING(CONVERT(VARCHAR(6), taxes.pay_year_month), 1, 4), RIGHT(CONCAT('00', RTRIM(LTRIM(SUBSTRING(CONVERT(VARCHAR(6), taxes.pay_year_month), 5, 2)))), 2), '01'))) *3), 2)
          	)) as pay_year_quarter
          -- 	CONCAT(SUBSTRING(CONVERT(VARCHAR(6), taxes.pay_year_month), 1, 4), RIGHT(CONCAT('00', RTRIM(LTRIM(SUBSTRING(CONVERT(VARCHAR(6), taxes.pay_year_month), 5, 2)))), 2), '01') AS pay_year_quarter
          	-- CONVERT(INT, CONCAT(CONVERT(CHAR(4), DATEPART(yyyy, CONVERT(datetime, concat(convert(char(6), taxes.pay_year_month), '01')))),  RIGHT(CONCAT('00', CONVERT(varchar, DATEPART(q, ) * 3)), 2))) AS pay_year_quarter
          		FROM zzz_federal_tax_deposit_tmpTax_Error_tmpKeys tmpKeys 
              INNER JOIN zzz_federal_tax_deposit_tmpTax_Error_tmpPSTax taxes
          		ON tmpKeys.idpay_sheet = taxes.idpay_sheet
          			AND tmpKeys.is_negative = taxes.is_negative
          
          SELECT DISTINCT pay_year_month
          FROM
          (
          SELECT CONCAT(LEFT(CONVERT(CHAR(6), pay_year_month), 4), RIGHT(CONCAT('00', RTRIM(LTRIM(SUBSTRING(CONVERT(VARCHAR(6), pay_year_month), 5, 2)))), 2)) AS pay_year_month
          FROM ps_eor_tax where pay_year_month = 20157
          ) t;
          
          
          			select distinct pay_year_month from zzz_federal_tax_deposit_tmpTax_Error_tmpPSTax;
          			select * from ps_eor_tax where pay_year_month = 20157 order by create_datetime;
          			
          */
          SELECT     #tmpkeys.ideor,
                     #tmpkeys.invoice_group_id,
                     taxes.country,
                     taxes.pay_year_month,
                     #tmpkeys.idpay_sheet,
                     #tmpkeys.total_gross,
                     taxes.is_negative,
                     taxes.idtax_type,
                     taxes.tax_code,
                     taxes.tax_code_heading,
                     taxes.tax_taxable,
                     CASE
                       WHEN taxes.tax_type LIKE '%-ER_FUTA-SUP%' THEN
                         0
                       ELSE
                         isnull(#tmpkeys.total_gross, 0)
                     END AS tax_gross,
                     -- (IF(taxes.tax_type LIKE '%-ER_FUTA-SUP%',0,ISNULL(tmpKeys.total_gross,0))) AS tax_gross,     
                     --    sum(IF(ISNULL(taxType.tax_type,'') LIKE '%-ER_FUTA-SUP%',0,ISNULL(tmpKeys.total_gross,0))) AS tax_gross,     
                     --    SUM(IF(ISNULL(taxType.tax_type,'') LIKE '%-ER_FUTA-SUP%',0,ISNULL(eor_tax.taxable,0))) AS tax_gross,     
                     taxes.tax_amount,
                     #tmpkeys.pay_date,
                     CONVERT(INT, concat(CONVERT(CHAR(4), DATEPART(Yyyy, CONVERT(DATETIME, concat(CONVERT(CHAR(6), taxes.pay_year_month), '01')))), RIGHT(concat('00', CONVERT(VARCHAR,
                                                                                                                                                                       DATEPART(Q, CONVERT(
                                                                                                                                                                       DATETIME, concat(
                                                                                                                                                                                   CONVERT(
                                                                                                                                                                                 CHAR(6
                                                                                                                                                                                   ),
          taxes.pay_year_month),
          '01'))) * 3)), 2)
          )) AS pay_year_quarter
          INTO       Zzz_Federal_Tax_Deposit_Tmptax_Error
          FROM       #tmpkeys
          INNER JOIN #tmppstax taxes ON #tmpkeys.idpay_sheet = taxes.idpay_sheet
                                        AND #tmpkeys.is_negative = taxes.is_negative;

          SELECT *
          FROM   #tmptax;

          SELECT *
          FROM   #tmpkeys;

          SELECT *
          FROM   #tmppstax;
      END Catch

      IF EXISTS(SELECT 1
                FROM   Information_schema.Tables
                WHERE  table_name = 'zzz_tmpTax'
                       AND table_type = 'BASE TABLE')
        DROP TABLE Zzz_Tmptax;

      SELECT *
      INTO   Zzz_Tmptax
      FROM   #tmptax;

      --
      --	aggregate taxes
      --
      SELECT #tmptax.idpay_sheet,
             is_negative,
             country,
             pay_year_month,
             SUM(CASE
                   WHEN tax_code = 'FWT' THEN
                     isnull(tax_gross, 0)
                   ELSE
                     0
                 END) AS FWT_gross,
             SUM(CASE
                   WHEN tax_code = 'EE_FICA' THEN
                     isnull(tax_gross, 0)
                   ELSE
                     0
                 END) AS FICA_gross,
             SUM(CASE
                   WHEN tax_code = 'EE_MEDI' THEN
                     isnull(tax_gross, 0)
                   ELSE
                     0
                 END) AS MEDI_gross,
             SUM(CASE
                   WHEN tax_code = 'EE_MEDI' THEN
                     isnull(tax_gross, 0)
                   ELSE
                     0
                 END) AS MEDI2_gross,
             SUM(CASE
                   WHEN tax_code = 'ER_FUTA' THEN
                     isnull(tax_gross, 0)
                   ELSE
                     0
                 END) AS FUTA_gross,
             SUM(CASE
                   WHEN tax_code = 'OTHER' THEN
                     isnull(tax_gross, 0)
                   ELSE
                     0
                 END) AS OTHER_gross,
             SUM(CASE
                   WHEN tax_code = 'FWT' THEN
                     isnull(tax_taxable, 0)
                   ELSE
                     0
                 END) AS FWT_taxable,
             SUM(CASE
                   WHEN tax_code = 'EE_FICA' THEN
                     isnull(tax_taxable, 0)
                   ELSE
                     0
                 END) AS FICA_EE_taxable,
             SUM(CASE
                   WHEN tax_code = 'EE_MEDI' THEN
                     isnull(tax_taxable, 0)
                   ELSE
                     0
                 END) AS MEDI_EE_taxable,
             SUM(CASE
                   WHEN tax_code = 'EE_MEDI2' THEN
                     isnull(tax_taxable, 0)
                   ELSE
                     0
                 END) AS MEDI2_EE_taxable,
             SUM(CASE
                   WHEN tax_code = 'ER_FICA' THEN
                     isnull(tax_taxable, 0)
                   ELSE
                     0
                 END) AS FICA_ER_taxable,
             SUM(CASE
                   WHEN tax_code = 'ER_MEDI' THEN
                     isnull(tax_taxable, 0)
                   ELSE
                     0
                 END) AS MEDI_ER_taxable,
             SUM(CASE
                   WHEN tax_code = 'ER_FUTA' THEN
                     isnull(tax_taxable, 0)
                   ELSE
                     0
                 END) AS FUTA_taxable,
             SUM(CASE
                   WHEN tax_code = 'OTHER' THEN
                     isnull(tax_taxable, 0)
                   ELSE
                     0
                 END) AS OTHER_taxable,
             SUM(CASE
                   WHEN tax_code = 'FWT' THEN
                     isnull(tax_amount, 0)
                   ELSE
                     0
                 END) AS FWT,
             SUM(CASE
                   WHEN tax_code = 'ER_MEDI' THEN
                     isnull(tax_amount, 0)
                   ELSE
                     0
                 END) AS ER_MEDI,
             SUM(CASE
                   WHEN tax_code = 'ER_FICA' THEN
                     isnull(tax_amount, 0)
                   ELSE
                     0
                 END) AS ER_FICA,
             SUM(CASE
                   WHEN tax_code = 'EE_MEDI' THEN
                     isnull(tax_amount, 0)
                   ELSE
                     0
                 END) AS EE_MEDI,
             SUM(CASE
                   WHEN tax_code = 'EE_MEDI2' THEN
                     isnull(tax_amount, 0)
                   ELSE
                     0
                 END) AS EE_MEDI2,
             SUM(CASE
                   WHEN tax_code = 'EE_FICA' THEN
                     isnull(tax_amount, 0)
                   ELSE
                     0
                 END) AS EE_FICA,
             SUM(CASE
                   WHEN tax_code = 'ER_FUTA' THEN
                     isnull(tax_amount, 0)
                   ELSE
                     0
                 END) AS FUTA,
             SUM(CASE
                   WHEN tax_code = 'OTHER' THEN
                     isnull(tax_amount, 0)
                   ELSE
                     0
                 END) AS OTHER,
             tax_code_heading
      INTO   #tmptaxagg
      FROM   #tmptax
      GROUP  BY
        #tmptax.idpay_sheet,
        is_negative,
        country,
        pay_year_month,
        tax_code_heading

      -- ORDER BY NULL;
      IF EXISTS(SELECT 1
                FROM   Information_schema.Tables
                WHERE  table_name = 'zzz_tmpTaxAgg'
                       AND table_type = 'BASE TABLE')
        DROP TABLE Zzz_Tmptaxagg;

      SELECT *
      INTO   Zzz_Tmptaxagg
      FROM   #tmptaxagg;

      -- ALTER TABLE tmpTaxAgg
      -- ADD INDEX ix_idpay_sheet(idpay_sheet);
      --  -----------------------------------
      --  Aggregated results ('01-chkdtl', '04-adjdtl')
      --  -----------------------------------
      -- select * from zzz_tmpKeys where idpay_sheet = 1120568
      IF @pAggregateBy = 'Corp'
        BEGIN
            INSERT #treport
                   (ideor,
                    crectype,
                    employee_type,
                    idpay_sheet,
                    country,
                    pay_year_month,
                    client_name,
                    project_name,
                    ssn,
                    ssn_masked,
                    payee,
                    fed_id,
                    corp_name,
                    cchkno,
                    is_void,
                    is_negative,
                    is_adjustment,
                    nfwtgross,
                    nfwttaxable,
                    nfwt,
                    nficagross,
                    nficaertaxable,
                    nficaer,
                    nficaeetaxable,
                    nficaee,
                    nmedigross,
                    nmedieetaxable,
                    nmediee,
                    nmedi2gross,
                    nmedi2eetaxable,
                    nmedi2ee,
                    nmediertaxable,
                    nmedier,
                    nfutagross,
                    nfutataxable,
                    nfuta,
                    other_heading,
                    nothergross,
                    nothertaxable,
                    nother,
                    dcheck,
                    check_status,
                    am_creportuser,
                    am_ccompany,
                    am_ctitle,
					is_tax_relief,
                    paramstr)
            SELECT     eor.eor_id,
                       CASE
                         WHEN @pShowAdjustment = 2 THEN
                           '04-adjdtl'
                         ELSE
                           '01-chkdtl'
                       END AS crectype,
                       LEFT(#tmpkeys.employee_type, 5),
                       MAX(#tmpkeys.idpay_sheet),
                       LEFT(isnull(taxes.country, 'US'), 20) AS country,
                       MAX(#tmpkeys.pay_year_month) AS pay_year_month,
                       LEFT(MAX(cli.client_name), 100) AS client_name,
                       LEFT(MAX(proj.proj_name), 75) AS project_name,
                       LEFT(MAX(CASE
                                  WHEN LEN(isnull(ee_mast.Ssn, '')) > 8 THEN
                                    SUBSTRING(ee_mast.Ssn, 1, 3) + '-'
                                    + SUBSTRING(ee_mast.Ssn, 4, 2) + '-'
                                    + SUBSTRING(ee_mast.Ssn, 6, 4)
                                  ELSE
                                    ee_mast.Ssn
                                END), 20) AS SSN,
                       LEFT(MAX(concat('xxx-xx-', SUBSTRING(ee_mast.Ssn, 6, 4))), 20) AS SSN_masked,
                       LEFT(MAX(concat((isnull(concat(ee_mast.Last_name, ', '), '')), isnull(ee_mast.First_name, ''), (isnull(concat(' ', ee_mast.Middle_initial), '')))), 75) AS payee,
                       LEFT(MAX(loan_out.fed_id), 20) AS fed_id,
                       LEFT(MAX(loan_out.corp_name), 150) AS corp_name,
                       LEFT(MAX(COALESCE(CASE
                                           WHEN @pShowAdjustment = 3 THEN
                                             payment.check_number
                                           ELSE
                                             #tmpkeys.check_number
                                         END, #tmpkeys.check_number)), 20) AS cchkno,
                       MAX(#tmpkeys.is_void) AS is_void,
                       MAX(#tmpkeys.is_negative) AS is_negative,
                       MAX(#tmpkeys.is_adjustment) AS is_adjustment,
                       SUM(isnull(fwt_gross, 0)) AS nfwtgross,
                       SUM(isnull(fwt_taxable, 0)) AS nfwttaxable,
                       SUM(isnull(fwt, 0)) AS nfwt,
                       SUM(isnull(fica_gross, 0)) AS nficagross,
                       SUM(isnull(fica_er_taxable, 0)) AS nficaERtaxable,
                       SUM(isnull(er_fica, 0)) AS nficaER,
                       SUM(isnull(fica_ee_taxable, 0)) AS nficaEEtaxable,
                       SUM(isnull(ee_fica, 0)) AS nficaEE,
                       SUM(isnull(medi_gross, 0)) AS nmedigross,
                       SUM(isnull(medi_ee_taxable, 0)) AS nmediEEtaxable,
                       SUM(isnull(ee_medi, 0)) AS nmediEE,
                       SUM(isnull(medi2_gross, 0)) AS nmedi2gross,
                       SUM(isnull(medi2_ee_taxable, 0)) AS nmedi2EEtaxable,
                       SUM(isnull(ee_medi2, 0)) AS nmedi2EE,
                       SUM(isnull(medi_er_taxable, 0)) AS nmediERtaxable,
                       SUM(isnull(er_medi, 0)) AS nmediER,
                       SUM(isnull(futa_gross, 0)) AS nfutagross,
                       SUM(isnull(futa_taxable, 0)) AS nfutataxable,
                       SUM(isnull(futa, 0)) AS nfuta,
                       LEFT(MAX(tax_code_heading), 100) AS other_heading,
                       SUM(isnull(other_gross, 0)) AS nothergross,
                       SUM(isnull(other_taxable, 0)) AS nothertaxable,
                       SUM(isnull(other, 0)) AS nother,
                       MAX(sheet.pay_date) AS dcheck,
                       LEFT(MAX(payment.payment_status), 1) AS check_status,
                       LEFT(@Username, 50) AS AM_cReportUser,
                       LEFT(MAX(eor.corp_name), 100) AS AM_cCompany,
                       LEFT(@Reporttitle, 50) AS AM_cTitle,
					   is_tax_relief AS is_tax_relief,
                       CASE
                         WHEN @pPrintParams = 1 THEN
                           LEFT(@Paramstr, 255)
                         ELSE
                           ''
                       END AS parameters
            FROM       #tmpkeys
            INNER JOIN [CapsPay].Ps_Pay_Sheet sheet ON #tmpkeys.idpay_sheet = sheet.pay_sheet_id
                                                       AND sheet.is_deleted = 0
            INNER JOIN [CapsPay].Pr_Invoice_Group inv_grp ON sheet.invoice_group_id = inv_grp.invoice_group_id
                                                             AND 0 = inv_grp.is_deleted
            INNER JOIN [CapsPay].Aa_Eor eor ON inv_grp.eor_id = eor.eor_id
                                               AND eor.is_deleted = 0
            INNER JOIN [CapsPay].Cl_Client cli ON inv_grp.client_id = cli.client_id
                                                  AND cli.is_deleted = 0
            INNER JOIN [CapsPay].Cl_Project proj ON inv_grp.project_id = proj.project_id
                                                    AND proj.is_deleted = 0
            INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp ON sheet.eor_employee_id = eor_emp.eor_employee_id
		  INNER JOIN CapsPay.Eo_Eor_Employee_Master ee_mast ON ee_mast.Eor_Employee_Master_Id = eor_emp.Eor_Employee_Master_Id AND ee_mast.Is_Deleted = 0
            LEFT JOIN  #tmptaxagg taxes ON #tmpkeys.idpay_sheet = taxes.idpay_sheet
                                           AND #tmpkeys.is_negative = taxes.is_negative
            LEFT JOIN  [CapsPay].Eo_Eor_Loan_Out_Corp loan_out ON sheet.eor_loan_out_corp_id = loan_out.eor_loan_out_corp_id
                                                                  AND loan_out.is_deleted = 0
            LEFT JOIN  #tmpchk payment ON #tmpkeys.idpay_sheet = payment.idpay_sheet
                                          AND #tmpkeys.is_negative = payment.is_negative
            GROUP      BY
              eor.eor_id,
              taxes.country,
              eor.corp_code,
              #tmpkeys.employee_type,
			  is_tax_relief;
        END
      ELSE
        BEGIN
            IF @pAggregateBy = 'Employee'
              BEGIN
                  IF EXISTS(SELECT *
                            FROM   Information_schema.Tables
                            WHERE  table_name = 'zzz_tReport77'
                                   AND table_type = 'BASE TYPE')
                    --			DROP TABLE zzz_tReport77;
                    -- SELECT * FROM zzz_tReport77;
                    SELECT     eor.eor_id,
                               CASE
                                 WHEN @pShowAdjustment = 2 THEN
                                   '04-adjdtl'
                                 ELSE
                                   '01-chkdtl'
                               END AS crectype,
                               LEFT(MAX(#tmpkeys.employee_type), 5) AS employee_type,
                               MAX(#tmpkeys.idpay_sheet) AS idpay_sheet,
                               LEFT(isnull(taxes.country, 'US'), 20) AS country,
                               MAX(#tmpkeys.pay_year_month) AS pay_year_month,
                               LEFT(MAX(cli.client_name), 100) AS client_name,
                               LEFT(MAX(proj.proj_name), 75) AS project_name,
                               LEFT(MAX(CASE
                                          WHEN LEN(isnull(ee_mast.Ssn, '')) > 8 THEN
                                            SUBSTRING(ee_mast.Ssn, 1, 3) + '-'
                                            + SUBSTRING(ee_mast.Ssn, 4, 2) + '-'
                                            + SUBSTRING(ee_mast.Ssn, 6, 4)
                                          ELSE
                                            ee_mast.Ssn
                                        END), 20) AS SSN,
                               LEFT(MAX(concat('xxx-xx-', SUBSTRING(ee_mast.Ssn, 6, 4))), 20) AS SSN_masked,
                               LEFT(MAX(concat((isnull(concat(ee_mast.Last_name, ', '), '')), isnull(ee_mast.First_name, ''), (isnull(concat(' ', ee_mast.Middle_initial), '')))), 75) AS payee,
                               LEFT(MAX(loan_out.fed_id), 20) AS fed_id,
                               LEFT(MAX(loan_out.corp_name), 150) AS corp_name,
                               LEFT(MAX(COALESCE(CASE
                                                   WHEN @pShowAdjustment = 3 THEN
                                                     payment.check_number
                                                   ELSE
                                                     #tmpkeys.check_number
                                                 END, #tmpkeys.check_number)), 20) AS cchkno,
                               MAX(#tmpkeys.is_void) AS is_void,
                               MAX(#tmpkeys.is_negative) AS is_negative,
                               MAX(#tmpkeys.is_adjustment) AS is_adjustment,
                               SUM(isnull(fwt_gross, 0)) AS nfwtgross,
                               SUM(isnull(fwt_taxable, 0)) AS nfwttaxable,
                               SUM(isnull(fwt, 0)) AS nfwt,
                               SUM(isnull(fica_gross, 0)) AS nficagross,
                               SUM(isnull(fica_er_taxable, 0)) AS nficaERtaxable,
                               SUM(isnull(er_fica, 0)) AS nficaER,
                               SUM(isnull(fica_ee_taxable, 0)) AS nficaEEtaxable,
                               SUM(isnull(ee_fica, 0)) AS nficaEE,
                               SUM(isnull(medi_gross, 0)) AS nmedigross,
                               SUM(isnull(medi_ee_taxable, 0)) AS nmediEEtaxable,
                               SUM(isnull(ee_medi, 0)) AS nmediEE,
                               SUM(isnull(medi2_gross, 0)) AS nmedi2gross,
                               SUM(isnull(medi2_ee_taxable, 0)) AS nmedi2EEtaxable,
                               SUM(isnull(ee_medi2, 0)) AS nmedi2EE,
                               SUM(isnull(medi_er_taxable, 0)) AS nmediERtaxable,
                               SUM(isnull(er_medi, 0)) AS nmediER,
                               SUM(isnull(futa_gross, 0)) AS nfutagross,
                               SUM(isnull(futa_taxable, 0)) AS nfutataxable,
                               SUM(isnull(futa, 0)) AS nfuta,
                               LEFT(MAX(tax_code_heading), 100) AS other_heading,
                               SUM(isnull(other_gross, 0)) AS nothergross,
                               SUM(isnull(other_taxable, 0)) AS nothertaxable,
                               SUM(isnull(other, 0)) AS nother,
                               MAX(sheet.pay_date) AS dcheck,
                               LEFT(MAX(payment.payment_status), 1) AS check_status,
                               LEFT(@Username, 50) AS AM_cReportUser,
                               LEFT(MAX(eor.corp_name), 100) AS AM_cCompany,
                               LEFT(@Reporttitle, 50) AS AM_cTitle,
                               CASE
                                 WHEN @pPrintParams = 1 THEN
                                   LEFT(@Paramstr, 255)
                                 ELSE
                                   ''
                               END AS parameters
                    INTO       Zzz_Treport77
                    FROM       #tmpkeys
                    INNER JOIN [CapsPay].Ps_Pay_Sheet sheet ON #tmpkeys.idpay_sheet = sheet.pay_sheet_id
                                                               AND sheet.is_deleted = 0
                    INNER JOIN [CapsPay].Pr_Invoice_Group inv_grp ON sheet.invoice_group_id = inv_grp.invoice_group_id
                                                                     AND 0 = inv_grp.is_deleted
                    INNER JOIN [CapsPay].Aa_Eor eor ON inv_grp.eor_id = eor.eor_id
                                                       AND eor.is_deleted = 0
                    INNER JOIN [CapsPay].Cl_Client cli ON inv_grp.client_id = cli.client_id
                                                          AND cli.is_deleted = 0
                    INNER JOIN [CapsPay].Cl_Project proj ON inv_grp.project_id = proj.project_id
                                                            AND proj.is_deleted = 0
                    INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp ON sheet.eor_employee_id = eor_emp.eor_employee_id
				INNER JOIN CapsPay.Eo_Eor_Employee_Master ee_mast ON ee_mast.Eor_Employee_Master_Id = eor_emp.Eor_Employee_Master_Id AND ee_mast.Is_Deleted = 0 
                    LEFT JOIN  #tmptaxagg taxes ON #tmpkeys.idpay_sheet = taxes.idpay_sheet
                                                   AND #tmpkeys.is_negative = taxes.is_negative
                    LEFT JOIN  [CapsPay].Eo_Eor_Loan_Out_Corp loan_out ON sheet.eor_loan_out_corp_id = loan_out.eor_loan_out_corp_id
                                                                          AND loan_out.is_deleted = 0
                    LEFT JOIN  #tmpchk payment ON #tmpkeys.idpay_sheet = payment.idpay_sheet
                                                  AND #tmpkeys.is_negative = payment.is_negative
                    GROUP      BY
                      eor.eor_id,
                      taxes.country,
                      CASE
                        WHEN @pAggregateBy = 'Corp' THEN
                          eor.corp_code
                        ELSE
                          #tmpkeys.employee_type
                      END,
                      -- CASE WHEN @pShowAdjustment = 2 THEN '04-adjdtl' ELSE '01-chkdtl' END,
                      CASE
                        WHEN @pAggregateBy = 'Check' THEN
                          (COALESCE(CASE
                                      WHEN @pShowAdjustment = 3 THEN
                                        CONVERT(VARCHAR(50), payment.check_number)
                                      ELSE
                                        CONVERT(VARCHAR(50), #tmpkeys.check_number)
                                    END, CONVERT(VARCHAR(50), #tmpkeys.check_number)))
                        WHEN @pAggregateBy = 'Employee' THEN
                          ee_mast.Ssn
                        WHEN @pAggregateBy = 'Employee with Check' THEN
                          ee_mast.Ssn
                        WHEN @pAggregateBy = 'Corp' THEN
                          eor.corp_name
                        WHEN @pAggregateBy = 'Employee Type' THEN
                          #tmpkeys.employee_type
                        ELSE
                          (COALESCE(CASE
                                      WHEN @pShowAdjustment = 3 THEN
                                        CONVERT(VARCHAR(50), payment.check_number)
                                      ELSE
                                        CONVERT(VARCHAR(50), #tmpkeys.check_number)
                                    END, CONVERT(VARCHAR(50), #tmpkeys.check_number)))
                      END,
                      CASE
                        WHEN @pAggregateBy = 'Check'
                              OR @pAggregateBy = 'Employee with Check' THEN
                          (COALESCE(CASE
                                      WHEN @pShowAdjustment = 3 THEN
                                        CONVERT(VARCHAR(20), payment.check_number)
                                      ELSE
                                        CONVERT(VARCHAR(20), #tmpkeys.check_number)
                                    END, CONVERT(VARCHAR(20), #tmpkeys.check_number)))
                        ELSE
                          eor.dba_name
                      END,
                      CASE
                        WHEN @pAggregateBy = 'Check'
                              OR @pAggregateBy = 'Employee with Check'
                                 AND @pShowAdjustment = 3 THEN
                          CONVERT(VARCHAR(20), #tmpkeys.is_negative)
                        ELSE
                          eor.accountmate_db
                      END

                  INSERT #treport
                         (ideor,
                          crectype,
                          employee_type,
                          idpay_sheet,
                          country,
                          pay_year_month,
                          client_name,
                          project_name,
                          ssn,
                          ssn_masked,
                          payee,
                          fed_id,
                          corp_name,
                          cchkno,
                          is_void,
                          is_negative,
                          is_adjustment,
                          nfwtgross,
                          nfwttaxable,
                          nfwt,
                          nficagross,
                          nficaertaxable,
                          nficaer,
                          nficaeetaxable,
                          nficaee,
                          nmedigross,
                          nmedieetaxable,
                          nmediee,
                          nmedi2gross,
                          nmedi2eetaxable,
                          nmedi2ee,
                          nmediertaxable,
                          nmedier,
                          nfutagross,
                          nfutataxable,
                          nfuta,
                          other_heading,
                          nothergross,
                          nothertaxable,
                          nother,
                          dcheck,
                          check_status,
                          am_creportuser,
                          am_ccompany,
                          am_ctitle,
						  is_tax_relief,
                          paramstr)
                  SELECT     eor.eor_id,
                             CASE
                               WHEN @pShowAdjustment = 2 THEN
                                 '04-adjdtl'
                               ELSE
                                 '01-chkdtl'
                             END AS crectype,
                             LEFT(MAX(#tmpkeys.employee_type), 5) AS employee_type,
                             MAX(#tmpkeys.idpay_sheet) AS idpay_sheet,
                             LEFT(isnull(taxes.country, 'US'), 20) AS country,
                             MAX(#tmpkeys.pay_year_month) AS pay_year_month,
                             LEFT(MAX(cli.client_name), 100) AS client_name,
                             LEFT(MAX(proj.proj_name), 75) AS project_name,
                             LEFT(MAX(CASE
                                        WHEN LEN(isnull(ee_mast.ssn, '')) > 8 THEN
                                          SUBSTRING(ee_mast.ssn, 1, 3) + '-'
                                          + SUBSTRING(ee_mast.ssn, 4, 2) + '-'
                                          + SUBSTRING(ee_mast.ssn, 6, 4)
                                        ELSE
                                          ee_mast.ssn
                                      END), 20) AS SSN,
                             LEFT(MAX(concat('xxx-xx-', SUBSTRING(ee_mast.ssn, 6, 4))), 20) AS SSN_masked,
                             LEFT(MAX(concat((isnull(concat(ee_mast.last_name, ', '), '')), isnull(ee_mast.first_name, ''), (isnull(concat(' ', ee_mast.middle_initial), '')))), 75) AS payee,
                             LEFT(MAX(loan_out.fed_id), 20) AS fed_id,
                             LEFT(MAX(loan_out.corp_name), 150) AS corp_name,
                             LEFT(MAX(COALESCE(CASE
                                                 WHEN @pShowAdjustment = 3 THEN
                                                   payment.check_number
                                                 ELSE
                                                   #tmpkeys.check_number
                                               END, #tmpkeys.check_number)), 20) AS cchkno,
                             MAX(#tmpkeys.is_void) AS is_void,
                             MAX(#tmpkeys.is_negative) AS is_negative,
                             MAX(#tmpkeys.is_adjustment) AS is_adjustment,
                             SUM(isnull(fwt_gross, 0)) AS nfwtgross,
                             SUM(isnull(fwt_taxable, 0)) AS nfwttaxable,
                             SUM(isnull(fwt, 0)) AS nfwt,
                             SUM(isnull(fica_gross, 0)) AS nficagross,
                             SUM(isnull(fica_er_taxable, 0)) AS nficaERtaxable,
                             SUM(isnull(er_fica, 0)) AS nficaER,
                             SUM(isnull(fica_ee_taxable, 0)) AS nficaEEtaxable,
                             SUM(isnull(ee_fica, 0)) AS nficaEE,
                             SUM(isnull(medi_gross, 0)) AS nmedigross,
                             SUM(isnull(medi_ee_taxable, 0)) AS nmediEEtaxable,
                             SUM(isnull(ee_medi, 0)) AS nmediEE,
                             SUM(isnull(medi2_gross, 0)) AS nmedi2gross,
                             SUM(isnull(medi2_ee_taxable, 0)) AS nmedi2EEtaxable,
                             SUM(isnull(ee_medi2, 0)) AS nmedi2EE,
                             SUM(isnull(medi_er_taxable, 0)) AS nmediERtaxable,
                             SUM(isnull(er_medi, 0)) AS nmediER,
                             SUM(isnull(futa_gross, 0)) AS nfutagross,
                             SUM(isnull(futa_taxable, 0)) AS nfutataxable,
                             SUM(isnull(futa, 0)) AS nfuta,
                             LEFT(MAX(tax_code_heading), 100) AS other_heading,
                             SUM(isnull(other_gross, 0)) AS nothergross,
                             SUM(isnull(other_taxable, 0)) AS nothertaxable,
                             SUM(isnull(other, 0)) AS nother,
                             MAX(sheet.pay_date) AS dcheck,
                             LEFT(MAX(payment.payment_status), 1) AS check_status,
                             LEFT(@Username, 50) AS AM_cReportUser,
                             LEFT(MAX(eor.corp_name), 100) AS AM_cCompany,
                             LEFT(@Reporttitle, 50) AS AM_cTitle,
							 is_tax_relief AS is_tax_relief,
                             CASE
                               WHEN @pPrintParams = 1 THEN
                                 LEFT(@Paramstr, 255)
                               ELSE
                                 ''
                             END AS parameters
                  FROM       #tmpkeys
                  INNER JOIN [CapsPay].Ps_Pay_Sheet sheet ON #tmpkeys.idpay_sheet = sheet.pay_sheet_id
                                                             AND sheet.is_deleted = 0
                  INNER JOIN [CapsPay].Pr_Invoice_Group inv_grp ON sheet.invoice_group_id = inv_grp.invoice_group_id
                                                                   AND 0 = inv_grp.is_deleted
                  INNER JOIN [CapsPay].Aa_Eor eor ON inv_grp.eor_id = eor.eor_id
                                                     AND eor.is_deleted = 0
                  INNER JOIN [CapsPay].Cl_Client cli ON inv_grp.client_id = cli.client_id
                                                        AND cli.is_deleted = 0
                  INNER JOIN [CapsPay].Cl_Project proj ON inv_grp.project_id = proj.project_id
                                                          AND proj.is_deleted = 0
                  INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp ON sheet.eor_employee_id = eor_emp.eor_employee_id
                  INNER JOIN [CapsPay].Eo_Eor_Employee_Master ee_mast ON eor_emp.eor_employee_master_id = ee_mast.eor_employee_master_id
                  LEFT JOIN  #tmptaxagg taxes ON #tmpkeys.idpay_sheet = taxes.idpay_sheet
                                                 AND #tmpkeys.is_negative = taxes.is_negative
                  LEFT JOIN  [CapsPay].Eo_Eor_Loan_Out_Corp loan_out ON sheet.eor_loan_out_corp_id = loan_out.eor_loan_out_corp_id
                                                                        AND loan_out.is_deleted = 0
                  LEFT JOIN  #tmpchk payment ON #tmpkeys.idpay_sheet = payment.idpay_sheet
                                                AND #tmpkeys.is_negative = payment.is_negative
                  GROUP      BY
                    eor.eor_id,
                    taxes.country,
                    CASE
                      WHEN @pAggregateBy = 'Corp' THEN
                        eor.corp_code
                      ELSE
                        #tmpkeys.employee_type
                    END,
                    -- CASE WHEN @pShowAdjustment = 2 THEN '04-adjdtl' ELSE '01-chkdtl' END,
                    CASE
                      WHEN @pAggregateBy = 'Check' THEN
                        (COALESCE(CASE
                                    WHEN @pShowAdjustment = 3 THEN
                                      CONVERT(VARCHAR(50), payment.check_number)
                                    ELSE
                                      CONVERT(VARCHAR(50), #tmpkeys.check_number)
                                  END, CONVERT(VARCHAR(50), #tmpkeys.check_number)))
                      WHEN @pAggregateBy = 'Employee' THEN
                        ee_mast.ssn
                      WHEN @pAggregateBy = 'Employee with Check' THEN
                        ee_mast.ssn
                      WHEN @pAggregateBy = 'Corp' THEN
                        eor.corp_name
                      WHEN @pAggregateBy = 'Employee Type' THEN
                        #tmpkeys.employee_type
                      ELSE
                        (COALESCE(CASE
                                    WHEN @pShowAdjustment = 3 THEN
                                      CONVERT(VARCHAR(50), payment.check_number)
                                    ELSE
                                      CONVERT(VARCHAR(50), #tmpkeys.check_number)
                                  END, CONVERT(VARCHAR(50), #tmpkeys.check_number)))
                    END,
                    CASE
                      WHEN @pAggregateBy = 'Check'
                            OR @pAggregateBy = 'Employee with Check' THEN
                        (COALESCE(CASE
                                    WHEN @pShowAdjustment = 3 THEN
                                      CONVERT(VARCHAR(20), payment.check_number)
                                    ELSE
                                      CONVERT(VARCHAR(20), #tmpkeys.check_number)
                                  END, CONVERT(VARCHAR(20), #tmpkeys.check_number)))
                      ELSE
                        eor.dba_name
                    END,
                    CASE
                      WHEN @pAggregateBy = 'Check'
                            OR @pAggregateBy = 'Employee with Check'
                               AND @pShowAdjustment = 3 THEN
                        CONVERT(VARCHAR(20), #tmpkeys.is_negative)
                      ELSE
                        eor.accountmate_db
                    END,
					is_tax_relief
              END
			  
            ELSE IF @pAggregateBy = 'Employee Type'
              BEGIN
                  BEGIN
                      INSERT #treport
                             (ideor,
                              crectype,
                              employee_type,
                              idpay_sheet,
                              country,
                              pay_year_month,
                              client_name,
                              project_name,
                              ssn,
                              ssn_masked,
                              payee,
                              fed_id,
                              corp_name,
                              cchkno,
                              is_void,
                              is_negative,
                              is_adjustment,
                              nfwtgross,
                              nfwttaxable,
                              nfwt,
                              nficagross,
                              nficaertaxable,
                              nficaer,
                              nficaeetaxable,
                              nficaee,
                              nmedigross,
                              nmedieetaxable,
                              nmediee,
                              nmedi2gross,
                              nmedi2eetaxable,
                              nmedi2ee,
                              nmediertaxable,
                              nmedier,
                              nfutagross,
                              nfutataxable,
                              nfuta,
                              other_heading,
                              nothergross,
                              nothertaxable,
                              nother,
                              dcheck,
                              check_status,
                              am_creportuser,
                              am_ccompany,
                              am_ctitle,
							  is_tax_relief,
                              paramstr)
                      SELECT     eor.eor_id,
                                 CASE
                                   WHEN @pShowAdjustment = 2 THEN
                                     '04-adjdtl'
                                   ELSE
                                     '01-chkdtl'
                                 END AS crectype,
                                 /*
                                                   CASE
                                                     WHEN @pAggregateBy = 'Employee Type' THEN
                                                       LEFT(#tmpKeys.employee_type, 5)
                                   WHEN @pAggregateBy = 'Employee with Check' THEN
                                 MAX(LEFT(#tmpKeys.employee_type, 5))
                                                     ELSE
                                                      MAX(LEFT(#tmpKeys.employee_type, 5))
                                                   END AS employee_type,
                                 */
                                 MAX(CONVERT(VARCHAR(5), LEFT(#tmpkeys.employee_type, 5))),
                                 MAX(#tmpkeys.idpay_sheet),
                                 LEFT(isnull(taxes.country, 'US'), 20) AS country,
                                 MAX(#tmpkeys.pay_year_month) AS pay_year_month,
                                 LEFT(MAX(cli.client_name), 100) AS client_name,
                                 LEFT(MAX(proj.proj_name), 75) AS project_name,
                                 LEFT(MAX(CASE
                                            WHEN LEN(isnull(ee_mast.ssn, '')) > 8 THEN
                                              SUBSTRING(ee_mast.ssn, 1, 3) + '-'
                                              + SUBSTRING(ee_mast.ssn, 4, 2) + '-'
                                              + SUBSTRING(ee_mast.ssn, 6, 4)
                                            ELSE
                                              ee_mast.ssn
                                          END), 20) AS SSN,
                                 LEFT(MAX(concat('xxx-xx-', SUBSTRING(ee_mast.ssn, 6, 4))), 20) AS SSN_masked,
                                 LEFT(MAX(concat((isnull(concat(ee_mast.last_name, ', '), '')), isnull(ee_mast.first_name, ''), (isnull(concat(' ', ee_mast.middle_initial), '')))), 75) AS payee,
                                 LEFT(MAX(loan_out.fed_id), 20) AS fed_id,
                                 LEFT(MAX(loan_out.corp_name), 150) AS corp_name,
                                 LEFT(MAX(COALESCE(CASE
                                                     WHEN @pShowAdjustment = 3 THEN
                                                       payment.check_number
                                                     ELSE
                                                       #tmpkeys.check_number
                                                   END, #tmpkeys.check_number)), 20) AS cchkno,
                                 MAX(#tmpkeys.is_void) AS is_void,
                                 MAX(#tmpkeys.is_negative) AS is_negative,
                                 MAX(#tmpkeys.is_adjustment) AS is_adjustment,
                                 SUM(isnull(fwt_gross, 0)) AS nfwtgross,
                                 SUM(isnull(fwt_taxable, 0)) AS nfwttaxable,
                                 SUM(isnull(fwt, 0)) AS nfwt,
                                 SUM(isnull(fica_gross, 0)) AS nficagross,
                                 SUM(isnull(fica_er_taxable, 0)) AS nficaERtaxable,
                                 SUM(isnull(er_fica, 0)) AS nficaER,
                                 SUM(isnull(fica_ee_taxable, 0)) AS nficaEEtaxable,
                                 SUM(isnull(ee_fica, 0)) AS nficaEE,
                                 SUM(isnull(medi_gross, 0)) AS nmedigross,
                                 SUM(isnull(medi_ee_taxable, 0)) AS nmediEEtaxable,
                                 SUM(isnull(ee_medi, 0)) AS nmediEE,
                                 SUM(isnull(medi2_gross, 0)) AS nmedi2gross,
                                 SUM(isnull(medi2_ee_taxable, 0)) AS nmedi2EEtaxable,
                                 SUM(isnull(ee_medi2, 0)) AS nmedi2EE,
                                 SUM(isnull(medi_er_taxable, 0)) AS nmediERtaxable,
                                 SUM(isnull(er_medi, 0)) AS nmediER,
                                 SUM(isnull(futa_gross, 0)) AS nfutagross,
                                 SUM(isnull(futa_taxable, 0)) AS nfutataxable,
                                 SUM(isnull(futa, 0)) AS nfuta,
                                 LEFT(MAX(tax_code_heading), 100) AS other_heading,
                                 SUM(isnull(other_gross, 0)) AS nothergross,
                                 SUM(isnull(other_taxable, 0)) AS nothertaxable,
                                 SUM(isnull(other, 0)) AS nother,
                                 MAX(sheet.pay_date) AS dcheck,
                                 LEFT(MAX(payment.payment_status), 1) AS check_status,
                                 LEFT(@Username, 50) AS AM_cReportUser,
                                 LEFT(MAX(eor.corp_name), 100) AS AM_cCompany,
                                 LEFT(@Reporttitle, 50) AS AM_cTitle,
								 is_tax_relief,
                                 CASE
                                   WHEN @pPrintParams = 1 THEN
                                     LEFT(@Paramstr, 255)
                                   ELSE
                                     ''
                                 END AS parameters
                      FROM       #tmpkeys
                      INNER JOIN [CapsPay].Ps_Pay_Sheet sheet ON #tmpkeys.idpay_sheet = sheet.pay_sheet_id
                                                                 AND sheet.is_deleted = 0
                      INNER JOIN [CapsPay].Pr_Invoice_Group inv_grp ON sheet.invoice_group_id = inv_grp.invoice_group_id
                                                                       AND 0 = inv_grp.is_deleted
                      INNER JOIN [CapsPay].Aa_Eor eor ON inv_grp.eor_id = eor.eor_id
                                                         AND eor.is_deleted = 0
                      INNER JOIN [CapsPay].Cl_Client cli ON inv_grp.client_id = cli.client_id
                                                            AND cli.is_deleted = 0
                      INNER JOIN [CapsPay].Cl_Project proj ON inv_grp.project_id = proj.project_id
                                                              AND proj.is_deleted = 0
                      INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp ON sheet.eor_employee_id = eor_emp.eor_employee_id
                      INNER JOIN [CapsPay].Eo_Eor_Employee_Master ee_mast ON eor_emp.eor_employee_master_id = ee_mast.eor_employee_master_id
                      LEFT JOIN  #tmptaxagg taxes ON #tmpkeys.idpay_sheet = taxes.idpay_sheet
                                                     AND #tmpkeys.is_negative = taxes.is_negative
                      LEFT JOIN  [CapsPay].Eo_Eor_Loan_Out_Corp loan_out ON sheet.eor_loan_out_corp_id = loan_out.eor_loan_out_corp_id
                                                                            AND loan_out.is_deleted = 0
                      LEFT JOIN  #tmpchk payment ON #tmpkeys.idpay_sheet = payment.idpay_sheet
                                                    AND #tmpkeys.is_negative = payment.is_negative
                      GROUP      BY
                        eor.eor_id,
                        taxes.country,
                        --					#tmpKeys.idpay_sheet,
                        #tmpkeys.employee_type,
                        eor.dba_name,
                        eor.accountmate_db,
						is_tax_relief
                  END
              END
            ELSE
              BEGIN
                  INSERT #treport
                         (ideor,
                          crectype,
                          employee_type,
                          idpay_sheet,
                          country,
                          pay_year_month,
                          client_name,
                          project_name,
                          ssn,
                          ssn_masked,
                          payee,
                          fed_id,
                          corp_name,
                          cchkno,
                          is_void,
                          is_negative,
                          is_adjustment,
                          nfwtgross,
                          nfwttaxable,
                          nfwt,
                          nficagross,
                          nficaertaxable,
                          nficaer,
                          nficaeetaxable,
                          nficaee,
                          nmedigross,
                          nmedieetaxable,
                          nmediee,
                          nmedi2gross,
                          nmedi2eetaxable,
                          nmedi2ee,
                          nmediertaxable,
                          nmedier,
                          nfutagross,
                          nfutataxable,
                          nfuta,
                          other_heading,
                          nothergross,
                          nothertaxable,
                          nother,
                          dcheck,
                          check_status,
                          am_creportuser,
                          am_ccompany,
                          am_ctitle,
						  is_tax_relief,
                          paramstr)
                  SELECT     eor.eor_id,
                             CASE
                               WHEN @pShowAdjustment = 2 THEN
                                 '04-adjdtl'
                               ELSE
                                 '01-chkdtl'
                             END AS crectype,
                             /*
                                               CASE
                                                 WHEN @pAggregateBy = 'Employee Type' THEN
                                                   LEFT(#tmpKeys.employee_type, 5)
                               WHEN @pAggregateBy = 'Employee with Check' THEN
                             MAX(LEFT(#tmpKeys.employee_type, 5))
                                                 ELSE
                                                  MAX(LEFT(#tmpKeys.employee_type, 5))
                                               END AS employee_type,
                             */
                             MAX(CONVERT(VARCHAR(5), LEFT(#tmpkeys.employee_type, 5))),
                             #tmpkeys.idpay_sheet,
                             LEFT(isnull(taxes.country, 'US'), 20) AS country,
                             MAX(#tmpkeys.pay_year_month) AS pay_year_month,
                             LEFT(MAX(cli.client_name), 100) AS client_name,
                             LEFT(MAX(proj.proj_name), 75) AS project_name,
                             LEFT(MAX(CASE
                                        WHEN LEN(isnull(ee_mast.ssn, '')) > 8 THEN
                                          SUBSTRING(ee_mast.ssn, 1, 3) + '-'
                                          + SUBSTRING(ee_mast.ssn, 4, 2) + '-'
                                          + SUBSTRING(ee_mast.ssn, 6, 4)
                                        ELSE
                                          ee_mast.ssn
                                      END), 20) AS SSN,
                             LEFT(MAX(concat('xxx-xx-', SUBSTRING(ee_mast.ssn, 6, 4))), 20) AS SSN_masked,
                             LEFT(MAX(concat((isnull(concat(ee_mast.last_name, ', '), '')), isnull(ee_mast.first_name, ''), (isnull(concat(' ', ee_mast.middle_initial), '')))), 75) AS payee,
                             LEFT(MAX(loan_out.fed_id), 20) AS fed_id,
                             LEFT(MAX(loan_out.corp_name), 150) AS corp_name,
                             LEFT(MAX(COALESCE(CASE
                                                 WHEN @pShowAdjustment = 3 THEN
                                                   payment.check_number
                                                 ELSE
                                                   #tmpkeys.check_number
                                               END, #tmpkeys.check_number)), 20) AS cchkno,
                             MAX(#tmpkeys.is_void) AS is_void,
                             MAX(#tmpkeys.is_negative) AS is_negative,
                             MAX(#tmpkeys.is_adjustment) AS is_adjustment,
                             SUM(isnull(fwt_gross, 0)) AS nfwtgross,
                             SUM(isnull(fwt_taxable, 0)) AS nfwttaxable,
                             SUM(isnull(fwt, 0)) AS nfwt,
                             SUM(isnull(fica_gross, 0)) AS nficagross,
                             SUM(isnull(fica_er_taxable, 0)) AS nficaERtaxable,
                             SUM(isnull(er_fica, 0)) AS nficaER,
                             SUM(isnull(fica_ee_taxable, 0)) AS nficaEEtaxable,
                             SUM(isnull(ee_fica, 0)) AS nficaEE,
                             SUM(isnull(medi_gross, 0)) AS nmedigross,
                             SUM(isnull(medi_ee_taxable, 0)) AS nmediEEtaxable,
                             SUM(isnull(ee_medi, 0)) AS nmediEE,
                             SUM(isnull(medi2_gross, 0)) AS nmedi2gross,
                             SUM(isnull(medi2_ee_taxable, 0)) AS nmedi2EEtaxable,
                             SUM(isnull(ee_medi2, 0)) AS nmedi2EE,
                             SUM(isnull(medi_er_taxable, 0)) AS nmediERtaxable,
                             SUM(isnull(er_medi, 0)) AS nmediER,
                             SUM(isnull(futa_gross, 0)) AS nfutagross,
                             SUM(isnull(futa_taxable, 0)) AS nfutataxable,
                             SUM(isnull(futa, 0)) AS nfuta,
                             LEFT(MAX(tax_code_heading), 100) AS other_heading,
                             SUM(isnull(other_gross, 0)) AS nothergross,
                             SUM(isnull(other_taxable, 0)) AS nothertaxable,
                             SUM(isnull(other, 0)) AS nother,
                             MAX(sheet.pay_date) AS dcheck,
                             LEFT(MAX(payment.payment_status), 1) AS check_status,
                             LEFT(@Username, 50) AS AM_cReportUser,
                             LEFT(MAX(eor.corp_name), 100) AS AM_cCompany,
                             LEFT(@Reporttitle, 50) AS AM_cTitle,
							 is_tax_relief,
                             CASE
                               WHEN @pPrintParams = 1 THEN
                                 LEFT(@Paramstr, 255)
                               ELSE
                                 ''
                             END AS parameters
                  FROM       #tmpkeys
                  INNER JOIN [CapsPay].Ps_Pay_Sheet sheet ON #tmpkeys.idpay_sheet = sheet.pay_sheet_id
                                                             AND sheet.is_deleted = 0
                  INNER JOIN [CapsPay].Pr_Invoice_Group inv_grp ON sheet.invoice_group_id = inv_grp.invoice_group_id
                                                                   AND 0 = inv_grp.is_deleted
                  INNER JOIN [CapsPay].Aa_Eor eor ON inv_grp.eor_id = eor.eor_id
                                                     AND eor.is_deleted = 0
                  INNER JOIN [CapsPay].Cl_Client cli ON inv_grp.client_id = cli.client_id
                                                        AND cli.is_deleted = 0
                  INNER JOIN [CapsPay].Cl_Project proj ON inv_grp.project_id = proj.project_id
                                                          AND proj.is_deleted = 0
                  INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp ON sheet.eor_employee_id = eor_emp.eor_employee_id
                  INNER JOIN [CapsPay].Eo_Eor_Employee_Master ee_mast ON eor_emp.eor_employee_master_id = ee_mast.eor_employee_master_id
                  LEFT JOIN  #tmptaxagg taxes ON #tmpkeys.idpay_sheet = taxes.idpay_sheet
                                                 AND #tmpkeys.is_negative = taxes.is_negative
                  LEFT JOIN  [CapsPay].Eo_Eor_Loan_Out_Corp loan_out ON sheet.eor_loan_out_corp_id = loan_out.eor_loan_out_corp_id
                                                                        AND loan_out.is_deleted = 0
                  LEFT JOIN  #tmpchk payment ON #tmpkeys.idpay_sheet = payment.idpay_sheet
                                                AND #tmpkeys.is_negative = payment.is_negative
                  GROUP      BY
                    eor.eor_id,
                    taxes.country,
                    #tmpkeys.idpay_sheet,
                    CASE
                      WHEN @pAggregateBy = 'Corp' THEN
                        eor.corp_code
                      ELSE
                        #tmpkeys.employee_type
                    END,
                    -- CASE WHEN @pShowAdjustment = 2 THEN '04-adjdtl' ELSE '01-chkdtl' END,
                    CASE
                      WHEN @pAggregateBy = 'Check' THEN
                        (COALESCE(CASE
                                    WHEN @pShowAdjustment = 3 THEN
                                      CONVERT(VARCHAR(50), payment.check_number)
                                    ELSE
                                      CONVERT(VARCHAR(50), #tmpkeys.check_number)
                                  END, CONVERT(VARCHAR(50), #tmpkeys.check_number)))
                      WHEN @pAggregateBy = 'Employee' THEN
                        ee_mast.ssn
                      WHEN @pAggregateBy = 'Employee with Check' THEN
                        ee_mast.ssn
                      WHEN @pAggregateBy = 'Corp' THEN
                        eor.corp_name
                      WHEN @pAggregateBy = 'Employee Type' THEN
                        #tmpkeys.employee_type
                      ELSE
                        (COALESCE(CASE
                                    WHEN @pShowAdjustment = 3 THEN
                                      CONVERT(VARCHAR(50), payment.check_number)
                                    ELSE
                                      CONVERT(VARCHAR(50), #tmpkeys.check_number)
                                  END, CONVERT(VARCHAR(50), #tmpkeys.check_number)))
                    END,
                    CASE
                      WHEN @pAggregateBy = 'Check'
                            OR @pAggregateBy = 'Employee with Check' THEN
                        (COALESCE(CASE
                                    WHEN @pShowAdjustment = 3 THEN
                                      payment.check_number
                                    ELSE
                                      #tmpkeys.check_number
                                  END, #tmpkeys.check_number))
                      ELSE
                        eor.dba_name
                    END,
                    CASE
                      WHEN @pAggregateBy = 'Check'
                            OR @pAggregateBy = 'Employee with Check'
                               AND @pShowAdjustment = 3 THEN
                        CONVERT(VARCHAR(10), #tmpkeys.is_negative)
                      ELSE
                        eor.accountmate_db
                    END,
					is_tax_relief
              END
        END

      -- ORDER BY NULL;
      -- 2015-05-15 : need to insert mssql aggregation functions instead of relying on mysql default
      -- select * from eo_eor_employee where ssn = '549810985';
      IF EXISTS(SELECT 1
                FROM   Information_schema.Tables
                WHERE  table_name = 'zzz_tReport0'
                       AND table_type = 'BASE TABLE')
        DROP TABLE Zzz_Treport0;

      SELECT *
      INTO   Zzz_Treport0
      FROM   #treport;

      --  -----------------------------------
      --  add in payments	(02-941dtl and 03-940dtl)
      --  -----------------------------------
      --	map pay Y/M to pmt Y/M
      CREATE TABLE #tmpqtr
        (
           pay_year_month  INT,
           pmt_year_month  INT,
           payment_year    INT,
           payment_month   INT,
           payment_quarter INT
        );

      IF (@Pay_Period_Q IS NOT NULL)
        BEGIN
            INSERT INTO #tmpqtr
                        (pay_year_month,
                         pmt_year_month)
            SELECT concat(@pYear, RIGHT(concat('00', CONVERT(VARCHAR, CONVERT(INT, @pQuarter) * 3)), 2)),
                   concat(@pYear, RIGHT(concat('00', CONVERT(VARCHAR, CONVERT(INT, @pQuarter) * 3)), 2));
        END
      ELSE
        BEGIN
            INSERT INTO #tmpqtr
                        (pay_year_month,
                         pmt_year_month)
            SELECT pay_year_month,
                   /*
                   	CONCAT(CONVERT(CHAR(4), @pYear), 
                   		[CapsPay].LPAD(CONVERT(CHAR(2), [CapsPay].QUARTER(pay_year_month)), 2, ' '),
                   		'-', '01') AS pmt_year_month,
                   		*/
                   CONVERT(INT, CONVERT(INT, concat(CONVERT(CHAR(4), DATEPART(Year, pay_date)), RIGHT('00'
                                                                                                      + CONVERT(VARCHAR, DATEPART(Quarter, pay_date) * 3), 2)))) AS pmt_year_month
            FROM   (SELECT DISTINCT
                           pay_year_month,
                           pay_date
                    FROM   #tmptax) t1;
        END;

      UPDATE #tmpqtr
      SET    payment_year = CONVERT(INT, LEFT(CONVERT(CHAR(6), pay_year_month), 4)),
             payment_month = CONVERT(INT, RIGHT(CONVERT(CHAR(6), pay_year_month), 2), 2);

      UPDATE #tmpqtr
      SET    payment_quarter = 3
      WHERE  payment_month BETWEEN 1 AND 3;

      UPDATE #tmpqtr
      SET    payment_quarter = 6
      WHERE  payment_month BETWEEN 4 AND 6;

      UPDATE #tmpqtr
      SET    payment_quarter = 9
      WHERE  payment_month BETWEEN 7 AND 9;

      UPDATE #tmpqtr
      SET    payment_quarter = 12
      WHERE  payment_month BETWEEN 10 AND 12;

      UPDATE #tmpqtr
      SET    pmt_year_month = CONVERT(INT, concat(CONVERT(CHAR(4), payment_year), RIGHT(concat('00', CONVERT(VARCHAR(2), payment_quarter)), 2)));

      IF EXISTS(SELECT 1
                FROM   Information_schema.Tables
                WHERE  table_name = 'zzz_tmpQtr'
                       AND table_type = 'BASE TABLE')
        DROP TABLE Zzz_Tmpqtr;

      SELECT *
      INTO   Zzz_Tmpqtr
      FROM   #tmpqtr;

      -- select * from zzz_tmpQtr;
      -- SELECT * FROM zzz_tmpQtr;
      -- select * from zzz_tmpTax;
      -- select * from #tmpQtr;
      SELECT     #tmpkeys.ideor,
                 #tmptax.country,
                 #tmpqtr.pmt_year_month,
                 #tmptax.idtax_type
      INTO       #tmpsum
      FROM       #tmpkeys
      INNER JOIN #tmptax ON #tmpkeys.idpay_sheet = #tmptax.idpay_sheet
      INNER JOIN #tmpqtr
      -- ON #tmpTax.pay_year_month = #tmpQtr.pay_year_month
      ON #tmptax.pay_year_quarter = #tmpqtr.pay_year_month
      GROUP      BY
        #tmpkeys.ideor,
        #tmptax.country,
        #tmpqtr.pmt_year_month,
        #tmptax.idtax_type;

  /*
  
  select * from zzz_tmpTax;
  select * from zzz_tmpQtr;
  
  
  SELECT zzz_tmpKeys.ideor,
  	zzz_tmpTax.country,
  	zzz_tmpQtr.pmt_year_month,
  	zzz_tmpTax.idtax_type
  FROM zzz_tmpKeys
  	INNER JOIN zzz_tmpTax
          ON zzz_tmpKeys.idpay_sheet = zzz_tmpTax.idpay_sheet
      INNER JOIN zzz_tmpQtr
          ON zzz_tmpTax.pay_year_month = zzz_tmpQtr.pay_year_month
  GROUP BY zzz_tmpKeys.ideor,
  	zzz_tmpTax.country,
  	zzz_tmpQtr.pmt_year_month,
  	zzz_tmpTax.idtax_type;
  
  
  
  
  */
      -- SELECT * FROM #tmpTax;		
      -- SELECT * FROM zzz_tmpSum;		
      INSERT #treport
             (ideor,
              country,
              employee_type,
              crectype,
              tax_year_month,
              pmt_year_month,
              liability_date,
              payment_comment,
              cchkno,
              nfwt,
              nficaer,
              nficaee,
              nmediee,
              nmedi2ee,
              nmedier,
              nfuta,
              nother,
              dcheck,
              am_creportuser,
              am_ccompany,
              am_ctitle,
              paramstr)
      SELECT     #tmpsum.ideor,
                 #tmpsum.country,
                 'ZZ' AS employee_type,
                 '02-paydtl' AS crectype,
                 -- CASE WHEN ISNULL(taxType.tax_type,'') LIKE '%-ER_FUTA%'  BEGIN '03-940dtl' else '02-941dtl' end AS crectype,
                 taxPaid.tax_year_month,
                 taxPaid.pmt_year_month,
                 taxPaid.liability_date,
                 MAX(CASE
                       WHEN @Includecomments = 1 THEN
                         LEFT(isnull(taxPaid.payment_comment, ''), 255)
                       ELSE
                         SPACE(255)
                     END) AS payment_comment,
                 LEFT(taxPaid.check_number, 20) AS cchkno,
                 SUM(CASE
                       WHEN isnull(taxType.tax_type, '') LIKE '%FIT%' THEN
                         isnull(taxPaid.amount, 0)
                       ELSE
                         0
                     END) AS FWT,
                 SUM(CASE
                       WHEN isnull(taxType.tax_type, '') LIKE '%-ER_FICA%' THEN
                         isnull(taxPaid.amount, 0)
                       ELSE
                         0
                     END) AS ER_FICA,
                 SUM(CASE
                       WHEN isnull(taxType.tax_type, '') LIKE '%-FICA%' THEN
                         isnull(taxPaid.amount, 0)
                       ELSE
                         0
                     END) AS EE_FICA,
                 SUM(CASE
                       WHEN isnull(taxType.tax_type, '') LIKE '%-MEDI-%' THEN
                         isnull(taxPaid.amount, 0)
                       ELSE
                         0
                     END) AS EE_MEDI,
                 SUM(CASE
                       WHEN isnull(taxType.tax_type, '') LIKE '%-MEDI2%' THEN
                         isnull(taxPaid.amount, 0)
                       ELSE
                         0
                     END) AS EE_MEDI2,
                 SUM(CASE
                       WHEN isnull(taxType.tax_type, '') LIKE '%-ER_MEDI%' THEN
                         isnull(taxPaid.amount, 0)
                       ELSE
                         0
                     END) AS ER_MEDI,
                 SUM(CASE
                       WHEN isnull(taxType.tax_type, '') LIKE '%-ER_FUTA%' THEN
                         isnull(taxPaid.amount, 0)
                       ELSE
                         0
                     END) AS FUTA,
                 SUM(CASE
                       WHEN (isnull(taxType.tax_type, '') NOT LIKE '%FIT%'
                             AND isnull(taxType.tax_type, '') NOT LIKE '%-ER_FICA%'
                             AND isnull(taxType.tax_type, '') NOT LIKE '%-FICA%'
                             AND isnull(taxType.tax_type, '') NOT LIKE '%-MEDI-%'
                             AND isnull(taxType.tax_type, '') NOT LIKE '%-MEDI2%'
                             AND isnull(taxType.tax_type, '') NOT LIKE '%-ER_MEDI%'
                             AND isnull(taxType.tax_type, '') NOT LIKE '%-ER_FUTA%') THEN
                         isnull(taxPaid.amount, 0)
                       ELSE
                         0
                     END) AS OTHER,
                 MAX(taxPaid.check_date) AS dcheck,
                 LEFT(@Username, 50) AS AM_cReportUser,
                 LEFT(MAX(eor.corp_name), 100) AS AM_cCompany,
                 LEFT(@Reporttitle, 50) AS AM_cTitle,
                 CASE
                   WHEN @pPrintParams = 1 THEN
                     LEFT(@Paramstr, 255)
                   ELSE
                     SPACE(255)
                 END AS parameters
      FROM       #tmpsum
      INNER JOIN [CapsPay].Aa_Eor eor ON #tmpsum.ideor = eor.eor_id
                                         AND eor.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Tax_Payment taxPaid ON #tmpsum.ideor = taxPaid.eor_id
                                                     AND #tmpsum.idtax_type = taxPaid.tax_type_id
                                                     AND #tmpsum.pmt_year_month = taxPaid.pmt_year_month
                                                     AND taxPaid.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Tax_Type taxType ON taxPaid.tax_type_id = taxType.tax_type_id
                                                  AND taxType.is_fed = 1
      GROUP      BY
        #tmpsum.ideor,
        #tmpsum.country,
        -- crectype,
        taxPaid.check_number,
        taxPaid.tax_year_month,
        taxPaid.pmt_year_month,
        taxPaid.liability_date;

      IF EXISTS(SELECT 1
                FROM   Information_schema.Tables
                WHERE  table_name = 'zzz_02_paydtl')
        DROP TABLE Zzz_02_Paydtl;

      IF EXISTS(SELECT 1
                FROM   Information_schema.Tables
                WHERE  table_name = 'zzz_tmpSum')
        DROP TABLE Zzz_Tmpsum;

      SELECT *
      INTO   Zzz_Tmpsum
      FROM   #tmpsum;

      SELECT     #tmpsum.ideor,
                 #tmpsum.country,
                 'ZZ' AS employee_type,
                 '02-paydtl' AS crectype,
                 -- CASE WHEN ISNULL(taxType.tax_type,'') LIKE '%-ER_FUTA%'  BEGIN '03-940dtl' else '02-941dtl' end AS crectype,
                 taxPaid.tax_year_month,
                 taxPaid.pmt_year_month,
                 taxPaid.liability_date,
                 MAX(CASE
                       WHEN @Includecomments = 1 THEN
                         LEFT(isnull(taxPaid.payment_comment, ''), 255)
                       ELSE
                         SPACE(255)
                     END) AS payment_comment,
                 LEFT(taxPaid.check_number, 20) AS cchkno,
                 SUM(CASE
                       WHEN isnull(taxType.tax_type, '') LIKE '%FIT%' THEN
                         isnull(taxPaid.amount, 0)
                       ELSE
                         0
                     END) AS FWT,
                 SUM(CASE
                       WHEN isnull(taxType.tax_type, '') LIKE '%-ER_FICA%' THEN
                         isnull(taxPaid.amount, 0)
                       ELSE
                         0
                     END) AS ER_FICA,
                 SUM(CASE
                       WHEN isnull(taxType.tax_type, '') LIKE '%-FICA%' THEN
                         isnull(taxPaid.amount, 0)
                       ELSE
                         0
                     END) AS EE_FICA,
                 SUM(CASE
                       WHEN isnull(taxType.tax_type, '') LIKE '%-MEDI-%' THEN
                         isnull(taxPaid.amount, 0)
                       ELSE
                         0
                     END) AS EE_MEDI,
                 SUM(CASE
                       WHEN isnull(taxType.tax_type, '') LIKE '%-MEDI2%' THEN
                         isnull(taxPaid.amount, 0)
                       ELSE
                         0
                     END) AS EE_MEDI2,
                 SUM(CASE
                       WHEN isnull(taxType.tax_type, '') LIKE '%-ER_MEDI%' THEN
                         isnull(taxPaid.amount, 0)
                       ELSE
                         0
                     END) AS ER_MEDI,
                 SUM(CASE
                       WHEN isnull(taxType.tax_type, '') LIKE '%-ER_FUTA%' THEN
                         isnull(taxPaid.amount, 0)
                       ELSE
                         0
                     END) AS FUTA,
                 SUM(CASE
                       WHEN (isnull(taxType.tax_type, '') NOT LIKE '%FIT%'
                             AND isnull(taxType.tax_type, '') NOT LIKE '%-ER_FICA%'
                             AND isnull(taxType.tax_type, '') NOT LIKE '%-FICA%'
                             AND isnull(taxType.tax_type, '') NOT LIKE '%-MEDI-%'
                             AND isnull(taxType.tax_type, '') NOT LIKE '%-MEDI2%'
                             AND isnull(taxType.tax_type, '') NOT LIKE '%-ER_MEDI%'
                             AND isnull(taxType.tax_type, '') NOT LIKE '%-ER_FUTA%') THEN
                         isnull(taxPaid.amount, 0)
                       ELSE
                         0
                     END) AS OTHER,
                 MAX(taxPaid.check_date) AS dcheck,
                 LEFT(@Username, 50) AS AM_cReportUser,
                 LEFT(MAX(eor.corp_name), 100) AS AM_cCompany,
                 LEFT(@Reporttitle, 50) AS AM_cTitle,
                 CASE
                   WHEN @pPrintParams = 1 THEN
                     LEFT(@Paramstr, 255)
                   ELSE
                     SPACE(255)
                 END AS parameters
      INTO       Zzz_02_Paydtl
      FROM       #tmpsum
      INNER JOIN [CapsPay].Aa_Eor eor ON #tmpsum.ideor = eor.eor_id
                                         AND eor.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Tax_Payment taxPaid ON #tmpsum.ideor = taxPaid.eor_id
                                                     AND #tmpsum.idtax_type = taxPaid.tax_type_id
                                                     AND #tmpsum.pmt_year_month = taxPaid.pmt_year_month
                                                     AND taxPaid.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Tax_Type taxType ON taxPaid.tax_type_id = taxType.tax_type_id
                                                  AND taxType.is_fed = 1
      GROUP      BY
        #tmpsum.ideor,
        #tmpsum.country,
        -- crectype,
        taxPaid.check_number,
        taxPaid.tax_year_month,
        taxPaid.pmt_year_month,
        taxPaid.liability_date;

      SELECT *
      INTO   #tmpdtl
      FROM   #treport;

      INSERT #treport
             (ideor,
              country,
              employee_type,
              crectype,
              nfwtgross,
              nfwttaxable,
              nfwt,
              nficagross,
              nficaertaxable,
              nficaer,
              nficaeetaxable,
              nficaee,
              nmedigross,
              nmedieetaxable,
              nmediee,
              nmedi2gross,
              nmedi2eetaxable,
              nmedi2ee,
              nmediertaxable,
              nmedier,
              nfutagross,
              nfutataxable,
              nfuta,
              other_heading,
              nothergross,
              nothertaxable,
              nother,
              am_creportuser,
              am_ccompany,
              am_ctitle,
			  is_tax_relief,
              paramstr)
      SELECT #tmpdtl.ideor,
             #tmpdtl.country,
             CASE
               WHEN #tmpdtl.crectype = '01-chkdtl' THEN
                 #tmpdtl.employee_type
               ELSE
                 'ZZ'
             END,
             '02-paytot' AS crectype,
             SUM(isnull(nfwtgross, 0)) AS nfwtgross,
             SUM(isnull(nfwttaxable, 0)) AS nfwttaxable,
             SUM(isnull(nfwt, 0)) AS nfwt,
             SUM(isnull(nficagross, 0)) AS nficagross,
             SUM(isnull(nficaertaxable, 0)) AS nficaERtaxable,
             SUM(isnull(nficaer, 0)) AS nficaER,
             SUM(isnull(nficaeetaxable, 0)) AS nficaEEtaxable,
             SUM(isnull(nficaee, 0)) AS nficaEE,
             SUM(isnull(nmedigross, 0)) AS nmedigross,
             SUM(isnull(nmedieetaxable, 0)) AS nmediEEtaxable,
             SUM(isnull(nmediee, 0)) AS nmediEE,
             SUM(isnull(nmedi2gross, 0)) AS nmedi2gross,
             SUM(isnull(nmedi2eetaxable, 0)) AS nmedi2EEtaxable,
             SUM(isnull(nmedi2ee, 0)) AS nmedi2EE,
             SUM(isnull(nmediertaxable, 0)) AS nmediERtaxable,
             SUM(isnull(nmedier, 0)) AS nmediER,
             SUM(isnull(nfutagross, 0)) AS nfutagross,
             SUM(isnull(nfutataxable, 0)) AS nfutataxable,
             SUM(isnull(nfuta, 0)) AS nfuta,
             LEFT(other_heading, 100),
             SUM(isnull(nothergross, 0)) AS nothergross,
             SUM(isnull(nothertaxable, 0)) AS nothertaxable,
             SUM(isnull(nother, 0)) AS nother,
             LEFT(MAX(#tmpdtl.am_creportuser), 50) AS AM_cReportUser,
             LEFT(MAX(#tmpdtl.am_ccompany), 100) AS AM_cCompany,
             LEFT(MAX(#tmpdtl.am_ctitle), 50) AS AM_cTitle,
			 #tmpdtl.is_tax_relief,
             CASE
               WHEN @pPrintParams = 1 THEN
                 LEFT(@Paramstr, 255)
               ELSE
                 SPACE(255)
             END AS parameters
      FROM   #tmpdtl
      WHERE  #tmpdtl.employee_type = 'ZZ'
      GROUP  BY
        #tmpdtl.ideor,
        #tmpdtl.employee_type,
        #tmpdtl.country,
        CASE
          WHEN #tmpdtl.crectype = '01-chkdtl' THEN
            #tmpdtl.employee_type
          ELSE
            #tmpdtl.crectype
        END,
        crectype,
        other_heading,
		#tmpdtl.is_tax_relief
      -- ORDER BY NULL
      ;

      -- /////////////////////////////////////////////////////////////////////////
      ALTER TABLE #treport
        ADD l_ideor BIGINT, l_pay_date DATE, l_description VARCHAR(100), idtax_type BIGINT, tax_type VARCHAR(40), is_employee_tax INT, l_country VARCHAR(20), l_state VARCHAR(20), l_calculated_on
        DECIMAL (
        18, 2), l_taxable DECIMAL (18, 2), l_amount DECIMAL (18, 2), last_sort VARCHAR(20), aggregate_by VARCHAR(50);

      /* ************************************************************************
         2015-04-20: add daily tax liability amounts to the results if requested 
       * ************************************************************************ */
      IF isnull(@pShowTaxLiability, 0) = 1
        BEGIN
            SELECT eor_id as ideor,
                   pay_date,
                   corp_name,
                   description,
                   idtax_type,
                   tax_type,
                   is_employee_tax,
                   country,
                   state,
                   SUM(calculated_on) calculated_on,
                   SUM(taxable) taxable,
                   SUM(amount) amount,
				   is_tax_relief
            INTO   #tmp_liabilities
            FROM   (SELECT ig.eor_id,
                           ig.pay_date,
                           tt.description,
                           tax.tax_type_id,
                           tax.tax_type,
                           tax.is_employee_tax,
                           tax.country,
                           tax.state,
                           tax.amount_calculated_on AS calculated_on,
                           tax.taxable_amount AS taxable,
                           tax.amount,
						   tax.Is_Tax_Relief,
                           eor.corp_name
                    FROM   #tmpkeysps k
                    JOIN   [CapsPay].Ps_Pay_Sheet ps ON k.idpay_sheet = ps.pay_sheet_id
                                                        AND ps.is_deleted = 0
                    JOIN   [CapsPay].Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                            AND ig.is_deleted = 0
					JOIN   [CapsPay].tc_timecard_header tcHeader on ps.pay_sheet_id = tcHeader.pay_sheet_id
						AND tcHeader.Is_Deleted = 0
                    JOIN   [CapsPay].Ps_Eor_Tax tax ON tcHeader.timecard_header_id = tax.timecard_header_id
                                                       AND tax.is_deleted = 0
                    JOIN   [CapsPay].Pr_Tax_Type tt ON tax.tax_type_id = tt.tax_type_id
                                                       AND tt.is_deleted = 0
                                                       AND tt.is_fed = 1
                    JOIN   [CapsPay].Aa_Eor eor ON ig.eor_id = eor.eor_id
                                                   AND eor.is_deleted = 0) det
            GROUP  BY
              eor_id,
              corp_name,
              pay_date,
              description,
              tax_type_id,
              tax_type,
              is_employee_tax,
              country,
			  is_tax_relief,
              state;

            INSERT INTO #treport
                        (crectype,
                         ideor,
                         l_ideor,
                         l_pay_date,
                         l_description,
                         idtax_type,
                         tax_type,
                         is_employee_tax,
                         l_country,
                         l_state,
                         l_calculated_on,
                         l_taxable,
                         l_amount,
                         employee_type,
                         country,
                         cchkno,
                         dcheck,-- tax_state, tax_state_header, 
                         am_ccompany,
                         last_sort)
            SELECT 'ZZ-liabdet',
                   ideor,
                   ideor,
                   pay_date,
                   description,
                   idtax_type,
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
        END;

  /* ************************************************************************
     2015-04-20: add daily tax liability amounts to the results if requested 
   * ************************************************************************ */
      --  -----------------------------------
      --  final sorted resultset
      --  -----------------------------------
      UPDATE #treport
      SET    aggregate_by = @pAggregateBy;

      IF EXISTS(SELECT 1
                FROM   Information_schema.Tables
                WHERE  table_name = 'zzz_rp_fed_tax_deposit'
                       AND table_type = 'BASE TABLE')
        DROP TABLE Zzz_rp_fed_tax_deposit;

      SELECT *
      INTO   Zzz_rp_fed_tax_deposit
      FROM   #treport;

      SELECT *
      FROM   #treport
      ORDER  BY
        ideor,
        crectype,
        country,
        am_ccompany,
        CASE employee_type
          WHEN 'W2' THEN
            1
          ELSE
            2
        END,
        employee_type,
        -- crectype, 
        CASE
          WHEN @pShowAdjustment = 2 THEN
            idpay_sheet
          ELSE
            0
        END,
        CASE
          WHEN @pAggregateBy = 'Check' THEN
            cchkno
          ELSE
            ssn
        END,
        CASE
          WHEN (@pAggregateBy = 'Employee'
                 OR @pAggregateBy = 'Employee with Check') THEN
            dcheck
          ELSE
            liability_date
        END,
        -- cchkno,
        -- dcheck,
        is_negative DESC,
        nfwtgross;

      IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#tmpKeysPS') IS NOT NULL
        DROP TABLE #tmpkeysps

      IF OBJECT_ID('tempdb..#tmpChk') IS NOT NULL
        DROP TABLE #tmpchk

      IF OBJECT_ID('tempdb..#tmpTax') IS NOT NULL
        DROP TABLE #tmptax

      IF OBJECT_ID('tempdb..#tmpKeys2') IS NOT NULL
        DROP TABLE #tmpkeys2

      IF OBJECT_ID('tempdb..#tmpPSTax') IS NOT NULL
        DROP TABLE #tmppstax

      IF OBJECT_ID('tempdb..#tmpTaxAgg') IS NOT NULL
        DROP TABLE #tmptaxagg

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

  END 

GRANT EXECUTE ON [CapsPay].[rp_fed_tax_deposit] TO [db_executor]

GO
