SET Quoted_identifier ON

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[rp_state_tax_deposit] @pCorp            VARCHAR(50),
                                               @pTaxState          VARCHAR(50),
                                               @pClient_from          VARCHAR(50),
											   @pClient_to          VARCHAR(50),
                                               @pProject_from         VARCHAR(50),
											   @pProject_to         VARCHAR(50),
                                               @pSsn_From           VARCHAR(50),
                                               @pSsn_To             VARCHAR(50),
                                               @pCheck_Date_From    VARCHAR(50),
                                               @pCheck_Date_To      VARCHAR(50),
                                               @pQuarter            CHAR(1),
                                               @pYear               CHAR(4),
                                               @pEmployeeTypeRB   VARCHAR(50),
                                               @pAggregateBy       VARCHAR(50),-- Check, Employee, Employee with Check, 'Employee Type', 'Corp'
                                               @pShowAdjustment    SMALLINT,-- 0 - exclude, 1 - include (default), 2 - adjustments only, 3 - break out adjustments
                                               @pRadioButton       SMALLINT,-- show payment comments (0 = default)
                                               @pPrintParams       SMALLINT,
                                               @pShowTaxLiability SMALLINT,
                                               @pUserId            BIGINT,
											   @pEorId             BIGINT
AS
    SPROC:

  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      -- This procedure was converted on Tue May 12 09:04:04 2015 using Ispirer SQLWays 6.0 Build 2631 64bit Licensed to CAPS Payroll - David Lee - US (Professional License, Ispirer SQLWays 6.0 MySQL to MSSQLServer Database Migration Tool, 200 GB, 3000 Tables, 175000 LOC, 12 Months, 20150815).
      -- --------------------------------------------------------------------------------
      -- Target DB:   CAPS_PAY_PAYROLL
      --
      -- Description: Returns state tax deposit data, by EOR, for a range of date parameters
      --
      -- Params:      see above. ** At a minimum, Year is required (either by Check Date or Year param)**
      --
      -- Test:       
  /*
  	
  	
  EXEC CapsPay.rp_state_tax_deposit @pCorp = '3', -- VARCHAR(50),
      @pTaxState = NULL, -- VARCHAR(50),
      @pClient_from  = NULL, -- VARCHAR(50),
      @pClient_to  = NULL, -- VARCHAR(50),
      @pProject_from  = NULL, -- VARCHAR(50),
      @pProject_to  = NULL, -- VARCHAR(50),
      @pSSN_From  = NULL, -- VARCHAR(50),
      @pSSN_To  = NULL, -- VARCHAR(50),
      @pCheck_Date_From  = '2016-06-02', -- VARCHAR(50),
      @pCheck_Date_to  = '2016-06-02', -- VARCHAR(50),
      @pQuarter  = NULL, -- CHAR(1),
      @pYear  = NULL, -- CHAR(4),
  	  @pEmployeeTypeRB  = 'ALL', -- VARCHAR(50),
  	  @pAggregateBy  = 'EOR', -- VARCHAR(50),   -- Check, Employee, Employee with Check
      @pShowAdjustment  = 1, -- SMALLINT,    -- 0 - exclude, 1 - include (default), 2 - adjustments only, 3 - break out adjustments
      @pRadioButton  = 1, -- SMALLINT, -- show payment comments (0 = default)
      @pPrintParams  = 1, -- SMALLINT,
      @pShowTaxLiability  = 0, -- SMALLINT,
      @pEorId  = 3, -- BIGINT,
      @pUserId  = 707 -- BIGINT 	
  
  
  EXEC capspay.rp_state_tax_deposit @pCorp = '3', -- VARCHAR(50),
      @pTaxState = NULL, -- VARCHAR(50),
      @pClient_from  = NULL, -- VARCHAR(50),
	  @pClient_to  = NULL, -- VARCHAR(50),
      @pProject_from  = NULL, -- VARCHAR(50),
	  @pProject_to  = NULL, -- VARCHAR(50),
      @pSSN_From  = NULL, -- VARCHAR(50),
      @pSSN_To  = NULL, -- VARCHAR(50),
      @pCheck_Date_From  = '2015-01-16', -- VARCHAR(50),
      @pCheck_Date_to  = '2015-01-16', -- VARCHAR(50),
      @pQuarter  = NULL, -- CHAR(1),
      @pYear  = NULL, -- CHAR(4),
  	  @pEmployeeTypeRB  = 'W2', -- VARCHAR(50),
  	  @pAggregateBy  = 'Employee', -- VARCHAR(50),   -- Check, Employee, Employee with Check
      @pShowAdjustment  = 1, -- SMALLINT,    -- 0 - exclude, 1 - include (default), 2 - adjustments only, 3 - break out adjustments
      @pRadioButton  = 0, -- SMALLINT, -- show payment comments (0 = default)
      @pPrintParams  = 1, -- SMALLINT,
      @pShowTaxLiability  = 1, -- SMALLINT,
      @pEorId  = 3, -- BIGINT,
      @pUserId  = 707 -- BIGINT 	
  
  EXEC capspay.rp_state_tax_deposit @pCorp = '3', -- VARCHAR(50),
      @pTaxState = NULL, -- VARCHAR(50),
      @pClient_from  = NULL, -- VARCHAR(50),
      @pProject_from  = NULL, -- VARCHAR(50),
      @pSSN_From  = NULL, -- VARCHAR(50),
      @pSSN_To  = NULL, -- VARCHAR(50),
      @pCheck_Date_From  = '2015-01-16', -- VARCHAR(50),
      @pCheck_Date_to  = '2015-01-16', -- VARCHAR(50),
      @pQuarter  = NULL, -- CHAR(1),
      @pYear  = NULL, -- CHAR(4),
  	  @pEmployeeTypeRB  = 'W2', -- VARCHAR(50),
      @pAggregateBy  = 'eor', -- VARCHAR(50),   -- Check, Employee, Employee with Check
      @pShowAdjustment  = 1, -- SMALLINT,    -- 0 - exclude, 1 - include (default), 2 - adjustments only, 3 - break out adjustments
      @pRadioButton  = 0, -- SMALLINT, -- show payment comments (0 = default)
      @pPrintParams  = 1, -- SMALLINT,
      @pShowTaxLiability  = 1, -- SMALLINT,
      @pRpt_Fmt  = 'CSV',
      @pUserId  = 707, -- BIGINT 	
      @pEorId  = 3 -- BIGINT,
      
  	
  
  
  EXEC capspay.rp_state_tax_deposit @pCorp = '3', -- VARCHAR(50),
      @pTaxState = 'AZ', -- VARCHAR(50),
      @pClient_from  = NULL, -- VARCHAR(50),
      @pProject_from  = NULL, -- VARCHAR(50),
      @pSSN_From  = NULL, -- VARCHAR(50),
      @pSSN_To  = NULL, -- VARCHAR(50),
      @pCheck_Date_From  = '2015-01-01', -- VARCHAR(50),
      @pCheck_Date_to  = '2015-03-31', -- VARCHAR(50),
      @pQuarter  = NULL, -- CHAR(1),
      @pYear  = NULL, -- CHAR(4),
  	  @pEmployeeTypeRB  = 'W2', -- VARCHAR(50),
  	  @pAggregateBy  = 'Employee', -- VARCHAR(50),   -- Check, Employee, Employee with Check
      @pShowAdjustment  = 1, -- SMALLINT,    -- 0 - exclude, 1 - include (default), 2 - adjustments only, 3 - break out adjustments
      @pRadioButton  = 0, -- SMALLINT, -- show payment comments (0 = default)
      @pPrintParams  = 1, -- SMALLINT,
      @pShowTaxLiability  = 0, -- SMALLINT,
      @pRpt_Fmt  = 'CSV',
      @pUserId  = 707, -- BIGINT 	
      @pEorId  = 3 -- BIGINT,
  
  2015-07-02
  
  EXEC capspay.rp_state_tax_deposit @pCorp = '1', -- VARCHAR(50),
      @pTaxState = 'CA', -- VARCHAR(50),
      @pClient_from  = NULL, -- VARCHAR(50),
      @pProject_from  = NULL, -- VARCHAR(50),
      @pSSN_From  = NULL, -- VARCHAR(50),
      @pSSN_To  = NULL, -- VARCHAR(50),
      @pCheck_Date_From  = '2015-01-01', -- VARCHAR(50),
      @pCheck_Date_to  = '2015-01-31', -- VARCHAR(50),
      @pQuarter  = '1', -- CHAR(1),
      @pYear  = NULL, -- CHAR(4),
  	  @pEmployeeTypeRB  = 'ALL', -- VARCHAR(50),
  	  @pAggregateBy  = 'Check', -- VARCHAR(50),   -- Check, Employee, Employee with Check
      @pShowAdjustment  = 1, -- SMALLINT,    -- 0 - exclude, 1 - include (default), 2 - adjustments only, 3 - break out adjustments
      @pRadioButton  = 1, -- SMALLINT, -- show payment comments (0 = default)
      @pPrintParams  = 1, -- SMALLINT,
      @pShowTaxLiability  = 0, -- SMALLINT,
      @pRpt_Fmt  = 'CSV',
      @pUserId  = 707, -- BIGINT 	
      @pEorId  = 1 -- BIGINT,
      
  
  
  2015-07-04
  EXEC capspay.rp_state_tax_deposit @pCorp = '3', -- VARCHAR(50),
      @pTaxState = 'CA', -- VARCHAR(50),
      @pClient_from  = NULL, -- VARCHAR(50),
      @pProject_from  = NULL, -- VARCHAR(50),
      @pSSN_From  = NULL, -- VARCHAR(50),
      @pSSN_To  = NULL, -- VARCHAR(50),
      @pCheck_Date_From  = '2015-01-12', -- VARCHAR(50),
      @pCheck_Date_to  = '2015-01-12', -- VARCHAR(50),
      @pQuarter  = '1', -- CHAR(1),
      @pYear  = NULL, -- CHAR(4),
  	  @pEmployeeTypeRB  = 'ALL', -- VARCHAR(50),
  	  @pAggregateBy  = 'Employee Type', -- VARCHAR(50),   -- Check, Employee, Employee with Check
      @pShowAdjustment  = 1, -- SMALLINT,    -- 0 - exclude, 1 - include (default), 2 - adjustments only, 3 - break out adjustments
      @pRadioButton  = 1, -- SMALLINT, -- show payment comments (0 = default)
      @pPrintParams  = 1, -- SMALLINT,
      @pShowTaxLiability  = 1, -- SMALLINT,
      @pRpt_Fmt  = 'CSV',
      @pUserId  = 707, -- BIGINT 	
      @pEorId  = 3 -- BIGINT,
  
  
  
  */
      --
      -- History:     02/20/2012 - Manus Dennison
      --                  Created SP
      --              08/22/2012 - Manus
      --                  Revision to latest schema
      --              11/16/2012 - Manus
      --                  new params and aggregation
      --              11/19/2012 - Manus
      --                  dynamic columns for State Taxes
      --              11/26/2012 - Manus
      --                  full 10 dynamic columns to accommodate all State Taxes
      --              11/30/2012 - Manus
      --                  correct aggregation
      --              2/27/2013 - Manus
      --                  change gross to 'total' gross; use pay_year_month on ps_eor_tax
      --              4/16/2011 - Manus
      --                  eliminate 02-chktot rectype - causing duplication
      --				6/3/2013 - Manus
      --					--1619 - seperate-out Corp SWT: diff page, diff col
      --				8/7/2013 - Manus
      --					updates for adjustments (incl --1715)
      --				8/19/2013 - Manus
      --					--1718: for states with no SWT and tax_gross = 0, use alternate_gross (taxable col)
      --				10/21/2013 - Manus
      --					--1890 - add NYC and Yonkers from Local report
      --					--1822 - add same options from Fed report (new params; payments)
      --				11/26/2013 - Manus
      --					split emp type between Corp and W2 (all != 'Corp')
      --				12/9/2013 - Manus
      --					--2043 - for SUI and SDI, use taxable as gross
      --				12/12/2013 - Manus
      --					--2236 - WA II ER/EE tweak
      --				1/6/2014 - Manus
      --					--2297 - fix col header
      --				3/19/2014 - Manus
      --					--2448 - corp tax needs to be a separate column from the State withholding
      --				4/4/2014 - Manus
      --					when filtering by SSN, use SSN on eor_employee; tweaks to performance
      --				4/30/2014 - Manus
      --					--3448 - hard-code 'CORP SWT' for certain states
      --				6/18/2014 - Manus
      --					Re-worked SP to improve performance and reduce resource usage.
      --				7/31/2014 - Manus
      --					Break up main SELECT based on the filtering requested
      --				04/21/2015 - Dwayne 
      --					Ticket --4582, add (option) to include tax liabilities on the report
      -- --------------------------------------------------------------------------------
      -- SET @pCorp = 1;
      -- SET @pAggregateBy = 'Check';
      -- Development
      DECLARE @Swgv_Errorstr VARCHAR(8000)
      DECLARE @Swgv_Pay_Period_Q VARCHAR(8000)
      DECLARE @Swgv_Is_Rpt_Selected_Detail SMALLINT;
      DECLARE @Swgv_Paramstr VARCHAR(8000)
      DECLARE @Swgv_Username VARCHAR(8000)
      DECLARE @Swgv_Reporttitle VARCHAR(8000)
      DECLARE @Swgv_Level VARCHAR(8000)
      DECLARE @Swgv_Includecomments VARCHAR(8000)
      DECLARE @Reccount BIGINT;
      DECLARE @Sql NVARCHAR(Max);

         CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      SET @Sql='INSERT INTO #tmp_client_id Select '
               + REPLACE(@pClient_from, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        )

      SET @Sql='INSERT INTO #tmp_project_id Select '
               + REPLACE(@pProject_from, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql



      IF isnull(CONVERT(VARCHAR, @pEorId), '') = '57' -- running from CR, not Application
        BEGIN
            SET @pCorp = '3' -- set to 57 when finished Dev - used for faster 'Database Verify'    
            SET @pTaxState = 'AL'
            SET @pClient_from = NULL
            SET @pClient_from = NULL
            SET @pProject_from = NULL
            SET @pProject_from = NULL
            SET @pSsn_From = NULL
            SET @pSsn_To = NULL
            SET @pCheck_Date_From = NULL
            SET @pCheck_Date_To = NULL
            SET @pQuarter = '1'
            SET @pYear = '2014'
            SET @pAggregateBy = 'Employee'
            SET @pShowAdjustment = 1 -- 0 - exclude, 1 - include (default), 2 - adjustments only
            SET @pUserId = 1779
        END

      --  -----------------------------------
      --  check for valid parameters
      --  -----------------------------------
      SET @pShowTaxLiability = isnull(@pShowTaxLiability, 0)

      --  if year is null, set to current year
      IF @pYear IS NULL
        SET @pYear = YEAR(GETDATE())

      --  if dates entered, set year and don't allow cross year
      IF @pCheck_Date_From IS NOT NULL
        IF YEAR(@pCheck_Date_From) <> YEAR(@pCheck_Date_To)
          SET @Swgv_Errorstr = 'Dates must not span years'
        ELSE
          SET @pYear = YEAR(@pCheck_Date_From)

      --  check quarter and year
      IF @pQuarter = '5'
        SET @pQuarter = NULL

      SET @Swgv_Pay_Period_Q = NULL

      IF isnull(CONVERT(VARCHAR, @pQuarter), '') != ''
        SET @Swgv_Pay_Period_Q = CAST(@pYear AS CHAR(4))
                                 + RIGHT(REPLICATE('0', 2) + LEFT(CAST(@pQuarter AS CHAR(2)), 2), 2)

      IF @pAggregateBy IS NULL
        SET @pAggregateBy = 'Employee'

      IF @pShowAdjustment IS NULL
        SET @pShowAdjustment = 1 -- include
      -- 	is this request filtered by Client, Project, SSN or Adjustments? 
      --	different queries executed based on this setting
      SET @Swgv_Is_Rpt_Selected_Detail = 0;

      IF (@pClient_from IS NOT NULL
           OR @pProject_from IS NOT NULL
           OR @pSsn_From IS NOT NULL
           OR @pShowAdjustment != 1)
        SET @Swgv_Is_Rpt_Selected_Detail = 1;

      --  -----------------------------------
      --  Parameter/criteria string
      --  -----------------------------------
      SET @Swgv_Paramstr = ''

      IF @pCorp IS NOT NULL
        SET @Swgv_Paramstr = @Swgv_Paramstr + 'Corp: '
                             + (SELECT corp_name
                                FROM   [CapsPay].Aa_Eor
                                WHERE  eor_id = @pCorp)
                             + ';    '

      IF @pClient_from IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = @Swgv_Paramstr + 'Client: ' + @pClient_from

            IF @pClient_from IS NOT NULL
               AND @pClient_from != @pClient_from
              SET @Swgv_Paramstr = @Swgv_Paramstr + ' to ' + @pClient_from + ';    '
            ELSE
              SET @Swgv_Paramstr = @Swgv_Paramstr + ';    '
        END

      IF @pProject_from IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = @Swgv_Paramstr + 'Project: ' + @pProject_from

            IF @pProject_from IS NOT NULL
               AND @pProject_from != @pProject_from
              SET @Swgv_Paramstr = @Swgv_Paramstr + ' to ' + @pProject_from + ';    '
            ELSE
              SET @Swgv_Paramstr = @Swgv_Paramstr + ';    '
        END

      IF @pSsn_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = @Swgv_Paramstr + 'SSN: ' + @pSsn_From

            IF @pSsn_To IS NOT NULL
               AND @pSsn_To != @pSsn_From
              SET @Swgv_Paramstr = @Swgv_Paramstr + ' to ' + @pSsn_To + ';    '
            ELSE
              SET @Swgv_Paramstr = @Swgv_Paramstr + ';    '
        END

      IF @pTaxState IS NOT NULL
        SET @Swgv_Paramstr = @Swgv_Paramstr + 'State: ' + @pTaxState
                             + ';    '

      IF @pCheck_Date_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = @Swgv_Paramstr + 'Check Date: '
                                 + format(CONVERT(DATETIME, LEFT(@pCheck_Date_From, 10)), 'MM/dd/yyyy')

            IF @pCheck_Date_To IS NOT NULL
               AND @pCheck_Date_To != @pCheck_Date_From
              SET @Swgv_Paramstr = @Swgv_Paramstr + ' to '
                                   + format(CONVERT(DATETIME, LEFT(@pCheck_Date_To, 10)), 'MM/dd/yyyy')
                                   + ';    '
            ELSE
              SET @Swgv_Paramstr = @Swgv_Paramstr + ';    '
        END

      SET @Swgv_Paramstr = @Swgv_Paramstr + 'Quarter: ' + CASE WHEN @pQuarter IS NULL THEN 'Full Year' ELSE @pQuarter END + ';    '

      IF @pYear IS NOT NULL
        SET @Swgv_Paramstr = @Swgv_Paramstr + 'Year: ' + @pYear + ';    '

      IF @pAggregateBy IS NOT NULL
        SET @Swgv_Paramstr = @Swgv_Paramstr + 'Aggregate By: '
                             + @pAggregateBy + ';    '

      IF @pShowAdjustment IS NOT NULL
        SET @Swgv_Paramstr = @Swgv_Paramstr + 'Adjustments: ' + (CASE @pShowAdjustment
                                                                   WHEN 0 THEN
                                                                     'Exclude'
                                                                   WHEN 1 THEN
                                                                     'Include'
                                                                   WHEN 2 THEN
                                                                     'Adjustments only'
                                                                 END) + ';    '

      IF @pShowTaxLiability IS NOT NULL
        SET @Swgv_Paramstr = @Swgv_Paramstr + 'Tax Liability: ' + (CASE @pShowTaxLiability
                                                                     WHEN 0 THEN
                                                                       'Exclude'
                                                                     WHEN 1 THEN
                                                                       'Include'
                                                                   END) + '; '

      SET @Swgv_Username = (SELECT isnull(CONVERT(VARCHAR, usr.first_name), '')
                                   + ' '
                                   + isnull(CONVERT(VARCHAR, usr.last_name), '')
                            FROM   CapsPay.Sys_Security_User usr
                            WHERE  usr.security_user_id = @pUserId)
      SET @Swgv_Reporttitle = 'State Tax Deposit Report'

      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb.#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb.#tmpKeysPS') IS NOT NULL
        DROP TABLE #tmpkeysps

      IF OBJECT_ID('tempdb.#tmpTax') IS NOT NULL
        DROP TABLE #tmptax

      IF OBJECT_ID('tempdb.#payment') IS NOT NULL
        DROP TABLE #payment

      IF OBJECT_ID('tempdb.#tmpTaxCol') IS NOT NULL
        DROP TABLE #tmptaxcol

      IF OBJECT_ID('tempdb.#tmpTaxCol2') IS NOT NULL
        DROP TABLE #tmptaxcol2

      IF OBJECT_ID('tempdb.#tmpSum') IS NOT NULL
        DROP TABLE #tmpsum

      IF OBJECT_ID('tempdb.#tmpTaxSum') IS NOT NULL
        DROP TABLE #tmptaxsum

      IF OBJECT_ID('tempdb.#tmpTaxSum2') IS NOT NULL
        DROP TABLE #tmptaxsum2

      IF OBJECT_ID('tempdb.#treport') IS NOT NULL
        DROP TABLE #treport

      ----------------------------------------------------------------------------------------------------
      CREATE TABLE #treport
        (
           ideor            BIGINT,
           idEor_Employee  BIGINT,
           crectype         VARCHAR(10),
           employee_type    VARCHAR(5),
           idPay_Sheet     BIGINT,
           country          VARCHAR(20),
           pay_year_month   INT,
           client_name      VARCHAR(75),
           project_name     VARCHAR(75),
           fed_id           VARCHAR(20),
           corp_name        VARCHAR(100),
           ssn              VARCHAR(15),
           ssn_masked       VARCHAR(15),
           payee            VARCHAR(75),
           birth_date       DATE,
           address1         VARCHAR(50),
           address2         VARCHAR(50),
           city             VARCHAR(50),
           state            VARCHAR(2),
           zip              VARCHAR(10),
           phone1           VARCHAR(20),
           check_number     VARCHAR(20),
           check_date       DATETIME,
           check_status     CHAR(1),
           is_void          SMALLINT,
           is_negative      SMALLINT,
           is_adjustment    SMALLINT,
           tax_state        CHAR(2),
           tax_state_header VARCHAR(50),
           cbankno          VARCHAR(20),
           t1_hdr           VARCHAR(100),
           t1_gross         DECIMAL(20, 2),
           t1_taxable       DECIMAL(20, 2),
           t1_tax           DECIMAL(20, 2),
           t2_hdr           VARCHAR(100),
           t2_gross         DECIMAL(20, 2),
           t2_taxable       DECIMAL(20, 2),
           t2_tax           DECIMAL(20, 2),
           t3_hdr           VARCHAR(100),
           t3_gross         DECIMAL(20, 2),
           t3_taxable       DECIMAL(20, 2),
           t3_tax           DECIMAL(20, 2),
           t4_hdr           VARCHAR(100),
           t4_gross         DECIMAL(20, 2),
           t4_taxable       DECIMAL(20, 2),
           t4_tax           DECIMAL(20, 2),
           t5_hdr           VARCHAR(100),
           t5_gross         DECIMAL(20, 2),
           t5_taxable       DECIMAL(20, 2),
           t5_tax           DECIMAL(20, 2),
           t6_hdr           VARCHAR(100),
           t6_gross         DECIMAL(20, 2),
           t6_taxable       DECIMAL(20, 2),
           t6_tax           DECIMAL(20, 2),
           t7_hdr           VARCHAR(100),
           t7_gross         DECIMAL(20, 2),
           t7_taxable       DECIMAL(20, 2),
           t7_tax           DECIMAL(20, 2),
           t8_hdr           VARCHAR(100),
           t8_gross         DECIMAL(20, 2),
           t8_taxable       DECIMAL(20, 2),
           t8_tax           DECIMAL(20, 2),
           t9_hdr           VARCHAR(100),
           t9_gross         DECIMAL(20, 2),
           t9_taxable       DECIMAL(20, 2),
           t9_tax           DECIMAL(20, 2),
           t10_hdr          VARCHAR(100),
           t10_gross        DECIMAL(20, 2),
           t10_taxable      DECIMAL(20, 2),
           t10_tax          DECIMAL(20, 2),
           -- tax payment related
           tax_year_month   INT,
           pmt_year_month   INT,
           liability_date   DATETIME,
           payment_comment  VARCHAR(255),
           -- additional columns for AM variables
           am_creportuser   VARCHAR(50),
           am_ccompany      VARCHAR(50),
           am_ctitle        VARCHAR(50),
           paramstr         VARCHAR(255)
        )

      IF @pEorId IS NULL
        BEGIN
            SELECT *
            FROM   #treport

            RETURN
        END

      /*
      
         SELECT inv_grp.ideor,
      	eor.corp_name AS eor_name,
      	CASE WHEN @pAggregateBy = 'Corp'
         THEN ''
         ELSE CASE WHEN LEN(ISNULL(CONVERT(VARCHAR,eor_emp.SSN),'')) > 8
            THEN STUFF((STUFF(eor_emp.SSN,4,0,'-')),7,0,'-')
            ELSE eor_emp.SSN
            END  END AS SSN,
      	CASE WHEN @pAggregateBy = 'Corp'
         THEN ''
         ELSE 'xxx-xx-'+ SUBSTRING(eor_emp.SSN, 6, 4)  END AS SSN_masked,
      	CASE WHEN @pAggregateBy = 'Corp'
         THEN ''
         ELSE(
      		ISNULL(CONVERT(VARCHAR,eor_emp.last_name+ ', '), '')
      		)+
      		ISNULL(CONVERT(VARCHAR,eor_emp.first_name), '')+(
      		ISNULL(CONVERT(VARCHAR,' '+ eor_emp.middle_initial), '')
      		)  END AS employee_name,
      	eor_emp.birth_date AS birth_date,
      	eor_emp.phone1 AS phone1,
      	loan_out.fed_id,
      	loan_out.corp_name,
      	sheet.pay_date AS check_date,
      	inv_grp.Invoice_Group_Id,
      	sheet.idEor_Employee,
      	sheet.Pay_Sheet_Id,
      	#tmpKeysPS.employee_type,
      	ISNULL([CapsPay].GREATEST(payCard.is_void_check,payCard.is_negative_adjustment),
         0) AS is_negative,
      	SUM(ISNULL(pcGross.pay_amount,0)) AS total_gross,
      	CAST(0 AS UNSIGNED) AS is_void,
      	#tmpKeysPS.is_adjustment
         INTO #tmpKeys FROM #tmpKeysPS
      
      
         CREATE TABLE #tmpKeys (
         ideor BIGINT,
      	eor_name,
      	SSN,
      	SSN_masked,
      	employee_name,
      	birth_date,
      	phone1,
      	fed_id,
      	corp_name,
      	check_date,
      	Invoice_Group_Id,
      	idEor_Employee,
      	Pay_Sheet_Id,
      	employee_type,
      	is_negative,
      	total_gross,
      	is_void,
      	is_adjustment);
      
      
         CREATE TABLE #tmpKeys (
      	eor_name VARCHAR(45),
      	SSN VARCHAR(10),
      	SSN_masked VARCHAR(15),
      	employee_name VARCHAR(100),
      	birth_date DATETIME,
      	phone1 VARCHAR(20),
      	fed_id VARCHAR (12),
      	corp_name VARCHAR(50),
      	check_date DATETIME
      	);
      */
      CREATE TABLE #tmpkeys
        (
           idtable              BIGINT IDENTITY,
           ideor                BIGINT,
           invoice_group_id     BIGINT,
           invoice_id           BIGINT,
           idEor_Employee      BIGINT,
           idPay_Sheet         BIGINT,
           pay_sheet_reprint_id BIGINT,
           pay_year_month       INT,
           employee_type        VARCHAR(20),
           total_gross          DECIMAL(20, 2),
           is_void              SMALLINT,
           is_negative          SMALLINT,
           is_adjustment        SMALLINT DEFAULT 0,
           eor_name             VARCHAR(45),
           ssn                  VARCHAR(11),
           ssn_masked           VARCHAR(15),
           employee_name        VARCHAR(100),
           birth_date           DATE,
           phone1               VARCHAR(20),
           fed_id               VARCHAR (12),
           corp_name            VARCHAR(50),
           check_date           DATETIME,
           PRIMARY KEY(idtable)
        )

      /*
      CREATE TABLE #tmpKeysPS 
      (
         idEor_Employee  BIGINT,
         Pay_Sheet_Id  BIGINT,
         employee_type  VARCHAR(20),
         is_adjustment  SMALLINT DEFAULT 0,
         PRIMARY KEY(Pay_Sheet_Id)
       
       
      )
      */
      CREATE TABLE #tmptax
        (
           idtable          BIGINT IDENTITY,
           ideor            BIGINT,
           invoice_group_id BIGINT,
           country          VARCHAR(20),
           pay_year_month   INT,
           idEor_Employee  BIGINT,
           idPay_Sheet     BIGINT,
           txtype           CHAR(1),
           is_negative      SMALLINT,
           state            VARCHAR(50),
           idTax_Type      BIGINT,
           overhead_type    VARCHAR(10),
           tax_code         VARCHAR(100),
           tax_code_sort    SMALLINT,
           tax_taxable      DECIMAL(20, 2),
           tax_gross        DECIMAL(20, 2),
           ps_tax_gross     DECIMAL(20, 2),
           alternate_gross  DECIMAL(20, 2),
           tax_amount       DECIMAL(20, 2),
           rownum           SMALLINT,
           -- tax payment related
           tax_year_month   INT,
           pmt_year_month   INT,
           liability_date   DATE,
           payment_comment  VARCHAR(255),
           check_number     VARCHAR(50),
           check_date       DATETIME,
           PRIMARY KEY(idtable)
        )

      CREATE TABLE #tmptaxsum
        (
           ideor            BIGINT,
           country          VARCHAR(20),
           pay_year_month   INT,
           invoice_group_id BIGINT,
           idEor_Employee  BIGINT,
           idPay_Sheet     BIGINT,
           is_negative      SMALLINT,
           state            VARCHAR(50),
           tax_year_month   INT,
           pmt_year_month   INT,
           liability_date   DATE,
           payment_comment  VARCHAR(255),
           check_number     VARCHAR(50),
           check_date       DATETIME,
           t1_hdr           VARCHAR(100),
           t2_hdr           VARCHAR(100),
           t3_hdr           VARCHAR(100),
           t4_hdr           VARCHAR(100),
           t5_hdr           VARCHAR(100),
           t6_hdr           VARCHAR(100),
           t7_hdr           VARCHAR(100),
           t8_hdr           VARCHAR(100),
           t9_hdr           VARCHAR(100),
           t10_hdr          VARCHAR(100),
           t1_taxable       DECIMAL(20, 2),
           t2_taxable       DECIMAL(20, 2),
           t3_taxable       DECIMAL(20, 2),
           t4_taxable       DECIMAL(20, 2),
           t5_taxable       DECIMAL(20, 2),
           t6_taxable       DECIMAL(20, 2),
           t7_taxable       DECIMAL(20, 2),
           t8_taxable       DECIMAL(20, 2),
           t9_taxable       DECIMAL(20, 2),
           t10_taxable      DECIMAL(20, 2),
           t1_gross         DECIMAL(20, 2),
           t2_gross         DECIMAL(20, 2),
           t3_gross         DECIMAL(20, 2),
           t4_gross         DECIMAL(20, 2),
           t5_gross         DECIMAL(20, 2),
           t6_gross         DECIMAL(20, 2),
           t7_gross         DECIMAL(20, 2),
           t8_gross         DECIMAL(20, 2),
           t9_gross         DECIMAL(20, 2),
           t10_gross        DECIMAL(20, 2),
           t1_tax           DECIMAL(20, 2),
           t2_tax           DECIMAL(20, 2),
           t3_tax           DECIMAL(20, 2),
           t4_tax           DECIMAL(20, 2),
           t5_tax           DECIMAL(20, 2),
           t6_tax           DECIMAL(20, 2),
           t7_tax           DECIMAL(20, 2),
           t8_tax           DECIMAL(20, 2),
           t9_tax           DECIMAL(20, 2),
           t10_tax          DECIMAL(20, 2)
        )

      CREATE TABLE #tmptaxcol
        (
           idtable  BIGINT IDENTITY,
           state    VARCHAR(50),
           tax_code VARCHAR(100),
           rownum   SMALLINT,
           PRIMARY KEY(idtable)
        )

      SET @Swgv_Level = CASE
                          WHEN @pAggregateBy = 'Check'
                                OR @pAggregateBy = 'Employee with Check' THEN
                            'Check'
                          ELSE
                            'Employee'
                        END;

      PRINT concat('@SWGV_level = ', @Swgv_Level);

      IF OBJECT_ID('tempdb.#tmpTaxDet') IS NOT NULL
        DROP TABLE #tmptaxdet

      --Creating empty temporary table
      SELECT     eor_tax.ps_eor_tax_id,
                 sheet.eor_employee_id,
                 sheet.pay_sheet_id as idPay_Sheet,
                 -- isnull([CapsPay].greatest(tcha.is_void_check, tcha.is_negative_adjustment), 0) AS is_negative,
				 CASE WHEN  CONVERT(SMALLINT, isnull(tcha.is_void_check, 0)) + CONVERT(SMALLINT, isnull(tcha.is_negative_adjustment, 0)) >= 1 THEN 1 ELSE 0 END AS is_negative,
                 CASE
                   WHEN emp_type.employee_type = 'CORP' THEN
                     'CORP'
                   ELSE
                     'W2'
                 END AS employee_type,
                 inv_grp.eor_id AS ideor,
                 eor_tax.country,
                 eor_tax.pay_year_month,
                 eor_tax.state,
                 eor_tax.tax_type_id as idTax_Type,
                 taxType.overhead_type,
                 CASE
                   WHEN isnull(CONVERT(VARCHAR, taxType.tax_type), '') LIKE '%SIT-CORP%' THEN
                     'CORP SWT'
                   WHEN isnull(CONVERT(VARCHAR, taxType.tax_type), '') LIKE '%-SIT-%' THEN
                     'SWT'
                   WHEN isnull(CONVERT(VARCHAR, taxType.tax_type), '') LIKE '%-SDI-%'
                        AND NOT(taxType.state = 'WA') THEN
                     'SDI'
                   WHEN isnull(CONVERT(VARCHAR, taxType.tax_type), '') LIKE '%-ER_SUTA-%' THEN
                     'SUTA'
                   ELSE
                     taxType.description
                 END AS tax_code,
                 CASE
                   WHEN isnull(CONVERT(VARCHAR, taxType.tax_type), '') LIKE '%SIT-CORP%' THEN
                     2
                   WHEN isnull(CONVERT(VARCHAR, taxType.tax_type), '') LIKE '%-SIT-%' THEN
                     1
                   WHEN isnull(CONVERT(VARCHAR, taxType.tax_type), '') LIKE '%-SDI-%'
                        AND NOT(taxType.state = 'WA') THEN
                     3
                   WHEN isnull(CONVERT(VARCHAR, taxType.tax_type), '') LIKE '%-ER_SUTA-%' THEN
                     4
                   ELSE
                     5
                 END AS tax_code_sort,
                 SUM(isnull(eor_tax.amount_calculated_on, 0)) AS tax_taxable,
                 -- (SELECT SUM(ISNULL(g_gross,0)) FROM [capspay].tc_timecard_gross pcGross WHERE pcGross.timecard_header_Id = tcHeader.timecard_header_id and tcHeader.pay_sheet_id = sheet.Pay_Sheet_Id AND pcGross.work_state = eor_tax.state AND pcGross.Is_Deleted = 0) AS tax_gross,
                 (SELECT SUM(isnull(taxable_amount, 0))
                  FROM   [capspay].Tc_Timecard_Gross pcGross
                  WHERE  pcGross.timecard_header_id = tcHeader.timecard_header_id
                         AND tcHeader.pay_sheet_id = sheet.pay_sheet_id
                         AND pcGross.work_state = eor_tax.state
                         AND pcGross.is_deleted = 0) AS tax_gross,
                 0 AS ps_tax_gross,
                 SUM(isnull(eor_tax.taxable_amount, 0)) AS alternate_gross,
                 SUM(isnull(eor_tax.amount, 0)) AS tax_amount
      INTO       #tmptaxdet
      FROM       [CapsPay].Ps_Eor_Tax eor_tax
      INNER JOIN [CapsPay].Pr_Tax_Type taxType ON eor_tax.tax_type_id = taxType.tax_type_id
                                                  AND taxType.is_state = 1
                                                  AND taxType.is_fed = 0
                                                  AND taxType.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tcHeader ON eor_tax.timecard_header_id = tcHeader.timecard_header_id
                                                          AND tcHeader.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcHeader.timecard_header_id = tcha.timecard_header_id
                                                               AND tcha.is_deleted = 0
      INNER JOIN [CapsPay].Ps_Pay_Sheet sheet ON tcHeader.timecard_header_id = sheet.pay_sheet_id
                                                 AND sheet.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Invoice_Group inv_grp ON sheet.invoice_group_id = inv_grp.invoice_group_id
                                                       AND inv_grp.is_deleted = 0
      INNER JOIN [CapsPay].Pa_Batch batch ON tcHeader.batch_id = batch.batch_id
                                             AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Cl_Project proj ON batch.project_id = proj.project_id
                                              AND proj.is_deleted = 0
      INNER JOIN [CapsPay].Cl_Client cli ON proj.client_id = cli.client_id
                                            AND cli.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Invoice inv ON batch.invoice_id = inv.invoice_id
                                             AND inv.is_deleted = 0
      INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp ON sheet.eor_employee_id = eor_emp.eor_employee_id
                                                      AND eor_emp.is_deleted = 0
      INNER JOIN [CapsPay].Eo_Eor_Employee_Master ee_mast ON eor_emp.eor_employee_master_id = ee_mast.eor_employee_master_id
      INNER JOIN [CapsPay].Aa_Employee_Type emp_type ON sheet.employee_type_id = emp_type.employee_type_id
                                                        AND emp_type.is_deleted = 0
      WHERE      1 = 0
      GROUP      BY
        eor_tax.ps_eor_tax_id,
        sheet.eor_employee_id,
        sheet.pay_sheet_id,
        inv_grp.eor_id,
        eor_tax.country,
        eor_tax.pay_year_month,
        eor_tax.state,
        eor_tax.tax_type_id,
        taxType.overhead_type,
        tcha.is_void_check,
        tcha.is_void_check,
        tcha.is_negative_adjustment,
        emp_type.employee_type,
        taxType.tax_type,
        taxType.state,
        taxType.description,
        tcHeader.timecard_header_id,
        tcHeader.pay_sheet_id,
        sheet.pay_sheet_id;

      IF (@Swgv_Is_Rpt_Selected_Detail <> 0)
        BEGIN
            INSERT INTO #tmptaxdet
            SELECT     eor_tax.ps_eor_tax_id,
                       MAX(sheet.eor_employee_id) AS idEor_Employee,
                       MAX(sheet.pay_sheet_id) AS Pay_Sheet_Id,
                       -- isnull([CapsPay].greatest(tcha.is_void_check, tcha.is_negative_adjustment), 0) AS is_negative,
						CASE WHEN  CONVERT(SMALLINT, isnull(tcha.is_void_check, 0)) + CONVERT(SMALLINT, isnull(tcha.is_negative_adjustment, 0)) >= 1 THEN 1 ELSE 0 END AS is_negative,
                       CASE
                         WHEN MAX(emp_type.employee_type) = 'CORP' THEN
                           'CORP'
                         ELSE
                           'W2'
                       END AS employee_type,
                       MAX(inv_grp.eor_id) AS ideor,
                       MAX(eor_tax.country) AS country,
                       MAX(eor_tax.pay_year_month) AS pay_year_month,
                       MAX(eor_tax.state) AS state,
                       MAX(eor_tax.tax_type_id) AS idTax_Type,
                       MAX(taxType.overhead_type) AS overhead_type,
                       CASE
                         WHEN isnull(CONVERT(VARCHAR, MAX(taxType.tax_type)), '') LIKE '%SIT-CORP%' THEN
                           'CORP SWT'
                         WHEN isnull(CONVERT(VARCHAR, MAX(taxType.tax_type)), '') LIKE '%-SIT-%' THEN
                           'SWT'
                         WHEN isnull(CONVERT(VARCHAR, MAX(taxType.tax_type)), '') LIKE '%-SDI-%'
                              AND NOT(MAX(taxType.state) = 'WA') THEN
                           'SDI'
                         WHEN isnull(CONVERT(VARCHAR, MAX(taxType.tax_type)), '') LIKE '%-ER_SUTA-%' THEN
                           'SUTA'
                         ELSE
                           MAX(taxType.description)
                       END AS tax_code,
                       CASE
                         WHEN isnull(CONVERT(VARCHAR, MAX(taxType.tax_type)), '') LIKE '%SIT-CORP%' THEN
                           2
                         WHEN isnull(CONVERT(VARCHAR, MAX(taxType.tax_type)), '') LIKE '%-SIT-%' THEN
                           1
                         WHEN isnull(CONVERT(VARCHAR, MAX(taxType.tax_type)), '') LIKE '%-SDI-%'
                              AND NOT(MAX(taxType.state) = 'WA') THEN
                           3
                         WHEN isnull(CONVERT(VARCHAR, MAX(taxType.tax_type)), '') LIKE '%-ER_SUTA-%' THEN
                           4
                         ELSE
                           5
                       END AS tax_code_sort,
                       MAX(isnull(eor_tax.amount_calculated_on, 0)) AS tax_taxable,
                       (SELECT SUM(isnull(g_gross, 0))
                        FROM   [CapsPay].Tc_Timecard_Gross pcGross
                        WHERE  pcGross.timecard_header_id = tcheader.timecard_header_id
                               AND tcheader.pay_sheet_id = MAX(sheet.pay_sheet_id)
                               AND pcGross.work_state = MAX(eor_tax.state)
                               AND pcGross.is_deleted = 0) AS tax_gross,
                       0 AS ps_tax_gross,
                       MAX(isnull(eor_tax.taxable_amount, 0)) AS alternate_gross,
                       MAX(isnull(eor_tax.amount, 0)) AS tax_amount
            FROM       [CapsPay].Ps_Eor_Tax eor_tax
            INNER JOIN [CapsPay].Pr_Tax_Type taxType ON eor_tax.tax_type_id = taxType.tax_type_id
                                                        AND taxType.is_state = 1
                                                        AND taxType.is_fed = 0
                                                        AND taxType.is_deleted = 0
            INNER JOIN [CapsPay].Tc_Timecard_Header tcHeader ON eor_tax.timecard_header_id = tcHeader.timecard_header_id
                                                                AND tcHeader.is_deleted = 0
            LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcHeader.timecard_header_id = tcha.timecard_header_id
                                                                     AND tcha.is_deleted = 0
            INNER JOIN [CapsPay].Ps_Pay_Sheet sheet ON tcHeader.pay_sheet_id = sheet.pay_sheet_id
                                                       AND sheet.is_deleted = 0
            INNER JOIN [CapsPay].Pr_Invoice_Group inv_grp ON sheet.invoice_group_id = inv_grp.invoice_group_id
                                                             AND inv_grp.is_deleted = 0
            INNER JOIN [CapsPay].Pa_Batch batch ON tcHeader.batch_id = batch.batch_id
                                                   AND batch.is_deleted = 0
            INNER JOIN [CapsPay].Cl_Project proj ON batch.project_id = proj.project_id
                                                    AND proj.is_deleted = 0
            INNER JOIN [CapsPay].Cl_Client cli ON proj.client_id = cli.client_id
                                                  AND cli.is_deleted = 0
            INNER JOIN [CapsPay].Pr_Invoice inv ON batch.invoice_id = inv.invoice_id
                                                   AND inv.is_deleted = 0
            INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp ON sheet.eor_employee_id = eor_emp.eor_employee_id
                                                            AND eor_emp.is_deleted = 0
            INNER JOIN [CapsPay].Eo_Eor_Employee_Master ee_mast ON eor_emp.eor_employee_master_id = ee_mast.eor_employee_master_id
            INNER JOIN Aa_Employee_Type emp_type ON sheet.employee_type_id = emp_type.employee_type_id
                                                    AND emp_type.is_deleted = 0
            WHERE      (@pTaxState IS NULL
                         OR (eor_tax.state = @pTaxState))
                       AND (@pCheck_Date_From IS NULL
                             OR (inv_grp.pay_date >= @pCheck_Date_From
                                 AND inv_grp.pay_date <= @pCheck_Date_To))
                       AND (@Swgv_Pay_Period_Q IS NULL
                             OR (CAST(LEFT(eor_tax.pay_year_month, 4) AS CHAR(4))
                                 + RIGHT(REPLICATE('0', 2) + LEFT(CAST(FLOOR((CONVERT(DECIMAL, (RIGHT(eor_tax.pay_year_month, 2) -1))/3)+1) AS CHAR(2)), 2), 2) = @Swgv_Pay_Period_Q))
                       AND LEFT(eor_tax.pay_year_month, 4) = @pYear
                       AND inv_grp.is_sent_to_accounting = 1
                       AND inv_grp.eor_id = isnull(@pCorp, inv_grp.eor_id)
                       AND (@pClient_from IS NULL
                           OR (cli.client_id IN (SELECT client_id
                                             FROM   #tmp_client_id)))
                       AND (@pProject_from IS NULL
                             OR (Proj.project_id IN (SELECT project_id
                                           FROM   #tmp_project_id)))
                       AND (@pSsn_From IS NULL
                             OR (ee_mast.ssn >= @pSsn_From
                                 AND ee_mast.ssn <= @pSsn_To))
                       AND (isnull(@pEmployeeTypeRB, 'All') = 'All'
                             OR ((@pEmployeeTypeRB = 'Corp'
                                  AND emp_type.employee_type = 'CORP')
                                  OR (@pEmployeeTypeRB = 'W2'
                                      AND emp_type.employee_type != 'CORP')))
                       AND ((@pShowAdjustment = 0
                             AND batch.batch_type != 'Adjustment') -- exclude adjustments 
                             OR (@pShowAdjustment = 2
                                 AND batch.batch_type = 'Adjustment') -- adjustments only
                             OR (@pShowAdjustment IN(1, 3))-- include (default)
                           )
                       AND eor_tax.is_deleted = 0
            GROUP      BY
              eor_tax.ps_eor_tax_id,
              tcHeader.timecard_header_id,
              tcHeader.pay_sheet_id,
              -- isnull([CapsPay].greatest(tcha.is_void_check, tcha.is_negative_adjustment), 0);
              CASE WHEN  CONVERT(SMALLINT, isnull(tcha.is_void_check, 0)) + CONVERT(SMALLINT, isnull(tcha.is_negative_adjustment, 0)) >= 1 THEN 1 ELSE 0 END;
            --   SELECT * FROM #tmpTaxDet;
            -- ORDER BY NULL
            -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
            --	NYC and Yonkers	
            INSERT #tmptaxdet
            SELECT     eor_tax.ps_eor_tax_id,
                       MAX(sheet.eor_employee_id) AS Eor_Employee_Id,
                       MAX(sheet.pay_sheet_id) AS Pay_Sheet_Id,
                       -- isnull([CapsPay].greatest(MAX(CONVERT(SMALLINT, tcha.is_void_check)), MAX(CONVERT(SMALLINT, tcha.is_negative_adjustment))), 0) AS is_negative,
					   CASE WHEN  CONVERT(SMALLINT, isnull(tcha.is_void_check, 0)) + CONVERT(SMALLINT, isnull(tcha.is_negative_adjustment, 0)) >= 1 THEN 1 ELSE 0 END AS is_negative,
                       CASE
                         WHEN MAX(emp_type.employee_type) = 'CORP' THEN
                           'CORP'
                         ELSE
                           'W2'
                       END AS employee_type,
                       MAX(inv_grp.eor_id) AS eor_id,
                       MAX(eor_tax.country) AS country,
                       MAX(eor_tax.pay_year_month) AS pay_year_month,
                       MAX(eor_tax.state) AS state,
                       MAX(eor_tax.tax_type_id) AS idTax_Type,
                       MAX(taxType.overhead_type) AS overhead_type,
                       MAX(taxType.description) + CASE WHEN CASE WHEN MAX(emp_type.employee_type) = 'CORP' THEN 'CORP' ELSE 'W2' END != 'W2' THEN ' ('+CASE WHEN MAX(emp_type.employee_type) = 'CORP'
                       THEN
                       'CORP'
                       ELSE 'W2' END
                       +')' ELSE '' END AS tax_code,
                       CASE
                         WHEN MAX(taxType.tax_type) = '36-000-975772-CITY-000' THEN
                           11
                         ELSE
                           12
                       END AS tax_code_sort,
                       MAX(isnull(eor_tax.amount_calculated_on, 0)) AS tax_taxable,
                       -- (SELECT SUM(ISNULL(g_gross,0)) FROM [capspay].tc_timecard_gross pcGross WHERE pcGross.timecard_header_id = tcHeader.timecard_header_id and tcHeader.Pay_Sheet_Id = MAX(sheet.Pay_Sheet_Id) AND pcGross.work_state = MAX(eor_tax.state) AND pcGross.Is_Deleted = 0) AS tax_gross,
                       (SELECT SUM(isnull(amount, 0))
                        FROM   [capspay].Ps_Eor_Tax
                        WHERE  Ps_Eor_Tax.timecard_header_id = tcHeader.timecard_header_id
                               AND Ps_Eor_Tax.state = MAX(eor_tax.state)
                               AND Ps_Eor_Tax.is_deleted = 0) AS tax_gross,
                       0 AS ps_tax_gross,
                       MAX(isnull(eor_tax.taxable_amount, 0)) AS alternate_gross,
                       MAX(isnull(eor_tax.amount, 0)) AS tax_amount
            FROM       [CapsPay].Ps_Eor_Tax eor_tax
            INNER JOIN [CapsPay].Pr_Tax_Type taxType ON eor_tax.tax_type_id = taxType.tax_type_id
                                                        AND taxType.is_local = 1
                                                        AND eor_tax.state = 'NY'
                                                        AND (taxType.tax_type = '36-000-975772-CITY-000'
                                                              OR taxType.tax_type = '36-000-971828-CITY-000')
                                                        AND taxType.is_deleted = 0
            INNER JOIN [CapsPay].Tc_Timecard_Header tcHeader ON eor_tax.timecard_header_id = tcHeader.timecard_header_id
                                                                AND tcHeader.is_deleted = 0
            LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcHeader.timecard_header_id = tcha.timecard_header_id
                                                                     AND tcha.is_deleted = 0
            INNER JOIN [CapsPay].Ps_Pay_Sheet sheet ON eor_tax.timecard_header_id = tcHeader.timecard_header_id
                                                       AND sheet.is_deleted = 0
            INNER JOIN [CapsPay].Pr_Invoice_Group inv_grp ON sheet.invoice_group_id = inv_grp.invoice_group_id
                                                             AND inv_grp.is_deleted = 0
            INNER JOIN [CapsPay].Pa_Batch batch ON tcheader.batch_id = batch.batch_id
                                                   AND batch.is_deleted = 0
            INNER JOIN [CapsPay].Cl_Project proj ON batch.project_id = proj.project_id
                                                    AND proj.is_deleted = 0
            INNER JOIN [CapsPay].Cl_Client cli ON proj.client_id = cli.client_id
                                                  AND cli.is_deleted = 0
            INNER JOIN [CapsPay].Pr_Invoice inv ON batch.invoice_id = inv.invoice_id
                                                   AND inv.is_deleted = 0
            INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp ON sheet.eor_employee_id = eor_emp.eor_employee_id
                                                            AND eor_emp.is_deleted = 0
            INNER JOIN [CapsPay].Eo_Eor_Employee_Master ee_mast ON eor_emp.eor_employee_master_id = ee_mast.eor_employee_master_id
            INNER JOIN [CapsPay].Aa_Employee_Type emp_type ON sheet.employee_type_id = emp_type.employee_type_id
                                                              AND emp_type.is_deleted = 0
            WHERE      (@pTaxState IS NULL
                         OR (eor_tax.state = @pTaxState))
                       AND (@pCheck_Date_From IS NULL
                             OR (inv_grp.pay_date >= @pCheck_Date_From
                                 AND inv_grp.pay_date <= @pCheck_Date_To))
                       AND (@Swgv_Pay_Period_Q IS NULL
                             OR (CAST(LEFT(eor_tax.pay_year_month, 4) AS CHAR(4))
                                 + RIGHT(REPLICATE('0', 2) + LEFT(CAST(FLOOR((CONVERT(DECIMAL, (RIGHT(eor_tax.pay_year_month, 2) -1))/3)+1) AS CHAR(2)), 2), 2) = @Swgv_Pay_Period_Q))
                       AND LEFT(eor_tax.pay_year_month, 4) = @pYear
                       AND inv_grp.is_sent_to_accounting = 1
                       AND inv_grp.eor_id = isnull(@pCorp, inv_grp.eor_id)
                       AND (@pClient_from IS NULL
                             OR (cli.am_customer_num >= @pClient_from
                                 AND cli.am_customer_num <= @pClient_from))
                       AND (@pProject_from IS NULL
                             OR (proj.proj_name >= @pProject_from
                                 AND proj.proj_name <= @pProject_from))
                       AND (@pSsn_From IS NULL
                             OR (ee_mast.ssn >= @pSsn_From
                                 AND ee_mast.ssn <= @pSsn_To))
                       AND (isnull(@pEmployeeTypeRB, 'All') = 'All'
                             OR ((@pEmployeeTypeRB = 'Corp'
                                  AND emp_type.employee_type = 'CORP')
                                  OR (@pEmployeeTypeRB = 'W2'
                                      AND emp_type.employee_type != 'CORP')))
                       AND ((@pShowAdjustment = 0
                             AND batch.batch_type != 'Adjustment') -- exclude adjustments 
                             OR (@pShowAdjustment = 2
                                 AND batch.batch_type = 'Adjustment') -- adjustments only
                             OR (@pShowAdjustment IN(1, 3))-- include (default)
                           )
                       AND eor_tax.is_deleted = 0
            GROUP      BY
              eor_tax.ps_eor_tax_id,
              tcHeader.timecard_header_id,
			  CASE WHEN  CONVERT(SMALLINT, isnull(tcha.is_void_check, 0)) + CONVERT(SMALLINT, isnull(tcha.is_negative_adjustment, 0)) >= 1 THEN 1 ELSE 0 END;
        -- ORDER BY NULL
        -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
        END
      ELSE
        BEGIN
            INSERT INTO #tmptaxdet
            SELECT     eor_tax.ps_eor_tax_id,
                       sheet.eor_employee_id,
                       sheet.pay_sheet_id as idpay_sheet,
                       -- isnull([CapsPay].greatest(tcha.is_void_check, tcha.is_negative_adjustment), 0) AS is_negative,
					   CASE WHEN  CONVERT(SMALLINT, isnull(tcha.is_void_check, 0)) + CONVERT(SMALLINT, isnull(tcha.is_negative_adjustment, 0)) >= 1 THEN 1 ELSE 0 END AS is_negative,
                       CASE
                         WHEN emp_type.employee_type = 'CORP' THEN
                           'CORP'
                         ELSE
                           'W2'
                       END AS employee_type,
                       inv_grp.eor_id AS ideor,
                       eor_tax.country,
                       eor_tax.pay_year_month,
                       eor_tax.state,
                       eor_tax.tax_type_id,
                       taxType.overhead_type,
                       CASE
                         WHEN isnull(CONVERT(VARCHAR, taxType.tax_type), '') LIKE '%SIT-CORP%' THEN
                           'CORP SWT'
                         WHEN isnull(CONVERT(VARCHAR, taxType.tax_type), '') LIKE '%-SIT-%' THEN
                           'SWT'
                         WHEN isnull(CONVERT(VARCHAR, taxType.tax_type), '') LIKE '%-SDI-%'
                              AND NOT(taxType.state = 'WA') THEN
                           'SDI'
                         WHEN isnull(CONVERT(VARCHAR, taxType.tax_type), '') LIKE '%-ER_SUTA-%' THEN
                           'SUTA'
                         ELSE
                           taxType.description
                       END AS tax_code,
                       CASE
                         WHEN isnull(CONVERT(VARCHAR, taxType.tax_type), '') LIKE '%SIT-CORP%' THEN
                           2
                         WHEN isnull(CONVERT(VARCHAR, taxType.tax_type), '') LIKE '%-SIT-%' THEN
                           1
                         WHEN isnull(CONVERT(VARCHAR, taxType.tax_type), '') LIKE '%-SDI-%'
                              AND NOT(taxType.state = 'WA') THEN
                           3
                         WHEN isnull(CONVERT(VARCHAR, taxType.tax_type), '') LIKE '%-ER_SUTA-%' THEN
                           4
                         ELSE
                           5
                       END AS tax_code_sort,
                       isnull(eor_tax.amount_calculated_on, 0) AS tax_taxable,
                       (SELECT SUM(isnull(g_gross, 0))
                        FROM   [CapsPay].Tc_Timecard_Gross pcGross
                        WHERE  pcgross.timecard_header_id = tcHeader.timecard_header_id
                               AND tcHeader.pay_sheet_id = sheet.pay_sheet_id
                               AND pcGross.work_state = eor_tax.state
                               AND pcGross.is_deleted = 0) AS tax_gross,
                       0 AS ps_tax_gross,
                       isnull(eor_tax.taxable_amount, 0) AS alternate_gross,
                       isnull(eor_tax.amount, 0) AS tax_amount
            FROM       [CapsPay].Pr_Invoice_Group inv_grp
            INNER JOIN [CapsPay].Ps_Pay_Sheet sheet ON inv_grp.invoice_group_id = sheet.invoice_group_id
                                                       AND sheet.is_deleted = 0
            INNER JOIN [CapsPay].Tc_Timecard_Header tcHeader ON sheet.pay_sheet_id = tcHeader.pay_sheet_id
                                                                AND tcHeader.is_deleted = 0
            LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcHeader.timecard_header_id = tcha.timecard_header_id
                                                                     AND tcha.is_deleted = 0
            INNER JOIN [CapsPay].Ps_Eor_Tax eor_tax ON tcHeader.timecard_header_id = eor_tax.timecard_header_id
                                                       AND eor_tax.is_deleted = 0
            INNER JOIN [CapsPay].Pr_Tax_Type taxType ON eor_tax.tax_type_id = taxType.tax_type_id
                                                        AND (taxType.is_state = 1
                                                             AND taxType.is_fed = 0)
                                                        AND taxType.is_deleted = 0
            INNER JOIN [CapsPay].Aa_Employee_Type emp_type ON sheet.employee_type_id = emp_type.employee_type_id
                                                              AND emp_type.is_deleted = 0
            WHERE      (@pCorp IS NULL
                         OR (inv_grp.eor_id = @pCorp))
                       AND (inv_grp.is_sent_to_accounting = 1)
                       AND (@pTaxState IS NULL
                             OR (eor_tax.state = @pTaxState))
                       AND (@pYear IS NULL
                             OR (LEFT(eor_tax.pay_year_month, 4) = @pYear))
                       AND (@Swgv_Pay_Period_Q IS NULL
                             OR (CAST(LEFT(eor_tax.pay_year_month, 4) AS CHAR(4))
                                 + RIGHT(REPLICATE('0', 2) + LEFT(CAST(FLOOR((CONVERT(DECIMAL, (RIGHT(eor_tax.pay_year_month, 2) -1))/3)+1) AS CHAR(2)), 2), 2) = @Swgv_Pay_Period_Q))
                       AND (@pCheck_Date_From IS NULL
                             OR (inv_grp.pay_date >= @pCheck_Date_From
                                 AND inv_grp.pay_date <= @pCheck_Date_To))
                       AND (isnull(@pEmployeeTypeRB, 'All') = 'All'
                             OR ((@pEmployeeTypeRB = 'Corp'
                                  AND emp_type.employee_type = 'CORP')
                                  OR (@pEmployeeTypeRB = 'W2'
                                      AND emp_type.employee_type != 'CORP')))
                       AND inv_grp.is_deleted = 0;

            --	NYC and Yonkers	
            INSERT #tmptaxdet
            SELECT     eor_tax.ps_eor_tax_id,
                       sheet.eor_employee_id,
                       sheet.pay_sheet_id as idPay_Sheet,
                       -- isnull([CapsPay].greatest(tcha.is_void_check, tcha.is_negative_adjustment), 0) AS is_negative,
                       CASE WHEN  CONVERT(SMALLINT, isnull(tcha.is_void_check, 0)) + CONVERT(SMALLINT, isnull(tcha.is_negative_adjustment, 0)) >= 1 THEN 1 ELSE 0 END AS is_negative,
                       CASE
                         WHEN emp_type.employee_type = 'CORP' THEN
                           'CORP'
                         ELSE
                           'W2'
                       END AS employee_type,
                       inv_grp.eor_id,
                       eor_tax.country,
                       eor_tax.pay_year_month,
                       eor_tax.state,
                       eor_tax.tax_type_id,
                       taxType.overhead_type,
                       taxType.description + CASE WHEN CASE WHEN emp_type.employee_type = 'CORP' THEN 'CORP' ELSE 'W2' END != 'W2' THEN ' ('+CASE WHEN emp_type.employee_type = 'CORP' THEN 'CORP' ELSE
                       'W2'
                       END
                       +')'
                       ELSE ''
                       END AS tax_code,
                       CASE
                         WHEN taxType.tax_type = '36-000-975772-CITY-000' THEN
                           11
                         ELSE
                           12
                       END AS tax_code_sort,
                       (isnull(eor_tax.amount_calculated_on, 0)) AS tax_taxable,
                       (SELECT SUM(isnull(g_gross, 0))
                        FROM   [CapsPay].Tc_Timecard_Gross pcGross
                        WHERE  pcGross.timecard_header_id = tcHeader.timecard_header_id
                               AND tcheader.pay_sheet_id = sheet.pay_sheet_id
                               AND pcGross.work_state = eor_tax.state
                               AND pcGross.is_deleted = 0) AS tax_gross,
                       0 AS ps_tax_gross,
                       (isnull(eor_tax.taxable_amount, 0)) AS alternate_gross,
                       (isnull(eor_tax.amount, 0)) AS tax_amount
            FROM       [CapsPay].Pr_Invoice_Group inv_grp
            INNER JOIN [CapsPay].Ps_Pay_Sheet sheet ON inv_grp.invoice_group_id = sheet.invoice_group_id
                                                       AND sheet.is_deleted = 0
            INNER JOIN [CapsPay].Tc_Timecard_Header tcHeader ON sheet.pay_sheet_id = tcHeader.pay_sheet_id
                                                                AND tcHeader.is_deleted = 0
            LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcHeader.timecard_header_id = tcha.timecard_header_id
                                                                     AND tcha.is_deleted = 0
            INNER JOIN [CapsPay].Ps_Eor_Tax eor_tax ON tcheader.timecard_header_id = eor_tax.timecard_header_id
                                                       AND eor_tax.is_deleted = 0
            INNER JOIN [CapsPay].Pr_Tax_Type taxType ON eor_tax.tax_type_id = taxType.tax_type_id
                                                        AND taxType.is_local = 1
                                                        AND eor_tax.state = 'NY'
                                                        AND (taxType.tax_type = '36-000-975772-CITY-000'
                                                              OR taxType.tax_type = '36-000-971828-CITY-000')
                                                        AND taxType.is_deleted = 0
            INNER JOIN [CapsPay].Aa_Employee_Type emp_type ON sheet.employee_type_id = emp_type.employee_type_id
                                                              AND emp_type.is_deleted = 0
            WHERE      (@pCorp IS NULL
                         OR (inv_grp.eor_id = @pCorp))
                       AND (inv_grp.is_sent_to_accounting = 1)
                       AND (@pTaxState IS NULL
                             OR (eor_tax.state = @pTaxState))
                       AND (@pYear IS NULL
                             OR (LEFT(eor_tax.pay_year_month, 4) = @pYear))
                       AND (@Swgv_Pay_Period_Q IS NULL
                             OR (CAST(LEFT(eor_tax.pay_year_month, 4) AS CHAR(4))
                                 + RIGHT(REPLICATE('0', 2) + LEFT(CAST(FLOOR((CONVERT(DECIMAL, (RIGHT(eor_tax.pay_year_month, 2) -1))/3)+1) AS CHAR(2)), 2), 2) = @Swgv_Pay_Period_Q))
                       AND (@pCheck_Date_From IS NULL
                             OR (inv_grp.pay_date >= @pCheck_Date_From
                                 AND inv_grp.pay_date <= @pCheck_Date_To))
                       AND (isnull(@pEmployeeTypeRB, 'All') = 'All'
                             OR ((@pEmployeeTypeRB = 'Corp'
                                  AND emp_type.employee_type = 'CORP')
                                  OR (@pEmployeeTypeRB = 'W2'
                                      AND emp_type.employee_type != 'CORP')))
                       AND inv_grp.is_deleted = 0
        END

      IF OBJECT_ID('tempdb.#tmpTaxes') IS NOT NULL
        DROP TABLE #tmptaxes

      SELECT Eor_Employee_Id AS idEor_Employee,
             idPay_Sheet,
             is_negative,
             MAX(employee_type) AS employee_type,
             MAX(ideor) AS ideor,
             MAX(country) AS country,
             MAX(pay_year_month) AS pay_year_month,
             state,
             MAX(idTax_Type) AS idTax_Type,
             MAX(overhead_type) AS overhead_type,
             tax_code,
             MAX(tax_code_sort) AS tax_code_sort,
             SUM(isnull(tax_taxable, 0)) AS tax_taxable,
             MAX(tax_gross) AS tax_gross,
             MAX(ps_tax_gross) AS ps_tax_gross,
             SUM(isnull(alternate_gross, 0)) AS alternate_gross,
             SUM(isnull(tax_amount, 0)) AS tax_amount
      INTO   #tmptaxes
      FROM   #tmptaxdet
      GROUP  BY
        Eor_Employee_Id,
        idPay_Sheet,
        is_negative,
        state,
        tax_code;

      IF OBJECT_ID('tempdb.#tmpTaxDet') IS NOT NULL
        TRUNCATE TABLE #tmptaxdet

      --
      --	pay sheet keys table
      --
      IF OBJECT_ID('tempdb.#tmpKeysPS') IS NOT NULL
        DROP TABLE #tmpkeysps

      SELECT MAX(idEor_Employee) AS idEor_Employee,
             idPay_Sheet,
             MAX(employee_type) AS employee_type,
             MAX(is_negative) AS is_adjustment
      INTO   #tmpkeysps
      FROM   #tmptaxes
      GROUP  BY
        idPay_Sheet

      --
      --	emp info
      --\
      SELECT @Reccount = COUNT(*)
      FROM   #tmpkeysps;

      SELECT @Reccount = COUNT(*)
      FROM   #tmptaxes;

      -- IF EXISTS(SELECT * FROM [CapsPay].sysobjects WHERE id = object_id(N'#tmpKeys') AND OBJECTPROPERTY(id,N'ISUSERTABLE') = 1)
      INSERT INTO #tmpkeys
                  (ideor,
                   eor_name,
                   ssn,
                   ssn_masked,
                   employee_name,
                   birth_date,
                   phone1,
                   fed_id,
                   corp_name,
                   check_date,
                   invoice_group_id,
                   idEor_Employee,
                   idPay_Sheet,
                   employee_type,
                   is_negative,
                   total_gross,
                   is_void,
                   is_adjustment)
      SELECT     MAX(inv_grp.eor_id) AS ideor,
                 MAX(eor.corp_name) AS eor_name,
                 CASE
                   WHEN @pAggregateBy = 'Corp' THEN
                     ''
                   ELSE
                     CASE
                       WHEN LEN(isnull(CONVERT(VARCHAR, MAX(ee_mast.ssn)), '')) > 8 THEN
                         STUFF((STUFF(MAX(ee_mast.ssn), 4, 0, '-')), 7, 0, '-')
                       ELSE
                         MAX(ee_mast.ssn)
                     END
                 END AS SSN,
                 CASE
                   WHEN @pAggregateBy = 'Corp' THEN
                     ''
                   ELSE
                     'xxx-xx-' + SUBSTRING(MAX(ee_mast.ssn), 6, 4)
                 END AS SSN_masked,
                 CASE
                   WHEN @pAggregateBy = 'Corp' THEN
                     ''
                   ELSE
                     (isnull(CONVERT(VARCHAR, MAX(ee_mast.last_name) + ', '), '')) + isnull(CONVERT(VARCHAR, MAX(ee_mast.first_name)), '') + (
                     isnull(CONVERT(VARCHAR, ' ' + MAX(ee_mast.middle_initial)), ''))
                 END AS employee_name,
                 MAX(ee_mast.birth_date) AS birth_date,
                 MAX(ee_mast.phone1) AS phone1,
                 MAX(loan_out.fed_id) AS fed_id,
                 MAX(loan_out.corp_name) AS corp_name,
                 MAX(sheet.pay_date) AS check_date,
                 inv_grp.invoice_group_id,
                 MAX(sheet.eor_employee_id) AS Eor_Employee_Id,
                 sheet.pay_sheet_id,
                 MAX(#tmpkeysps.employee_type) AS employee_type,
                 -- isnull([CapsPay].greatest(tcha.is_void_check, tcha.is_negative_adjustment), 0) AS is_negative,
                 CASE WHEN  CONVERT(SMALLINT, isnull(tcha.is_void_check, 0)) + CONVERT(SMALLINT, isnull(tcha.is_negative_adjustment, 0)) >= 1 THEN 1 ELSE 0 END AS is_negative,
                 SUM(isnull(pcGross.g_gross, 0)) AS total_gross,
                 0 AS is_void,
                 MAX(#tmpkeysps.is_adjustment) AS is_adjustment
      -- INTO #tmpKeys 
      FROM       #tmpkeysps
      INNER JOIN [CapsPay].Ps_Pay_Sheet sheet ON #tmpkeysps.idPay_Sheet = sheet.pay_sheet_id
                                                 AND sheet.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Invoice_Group inv_grp ON sheet.invoice_group_id = inv_grp.invoice_group_id
                                                       AND inv_grp.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tcHeader ON sheet.pay_sheet_id = tcHeader.pay_sheet_id
                                                          AND tcHeader.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcHeader.timecard_header_id = tcha.timecard_header_id
                                                               AND tcha.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Gross pcGross ON pcGross.timecard_header_id = tcHeader.timecard_header_id
                                                        AND pcGross.is_deleted = 0
      INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp ON sheet.eor_employee_id = eor_emp.eor_employee_id
      INNER JOIN [CapsPay].Eo_Eor_Employee_Master ee_mast ON eor_emp.eor_employee_master_id = ee_mast.eor_employee_master_id
                                                             AND eor_emp.is_deleted = 0
      INNER JOIN [CapsPay].Aa_Eor eor ON inv_grp.eor_id = eor.eor_id
                                         AND eor.is_deleted = 0
      LEFT JOIN  [CapsPay].Eo_Eor_Loan_Out_Corp loan_out ON sheet.eor_loan_out_corp_id = loan_out.eor_loan_out_corp_id
                                                            AND loan_out.is_deleted = 0
      GROUP      BY
        inv_grp.invoice_group_id,
        sheet.pay_sheet_id,
        -- isnull([CapsPay].greatest(tcha.is_void_check, tcha.is_negative_adjustment), 0)
	     CASE WHEN  CONVERT(SMALLINT, isnull(tcha.is_void_check, 0)) + CONVERT(SMALLINT, isnull(tcha.is_negative_adjustment, 0)) >= 1 THEN 1 ELSE 0 END

      -- ORDER BY NULL
      -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
      -- 2015-05-19
      --UPDATE #tmpKeys
      --SET #tmpKeys.SSN = 
      --	CASE WHEN @pAggregateBy = 'Corp'
      --   THEN ''
      --   ELSE CASE WHEN LEN(ISNULL(CONVERT(VARCHAR,ee.SSN),'')) > 8
      --      THEN STUFF((STUFF(ee.SSN,4,0,'-')),7,0,'-')
      --      ELSE ee.SSN
      --      END  END,
      --  #tmpKeys.SSN_masked = 
      --	CASE WHEN @pAggregateBy = 'Corp'
      --   THEN ''
      --   ELSE 'xxx-xx-'+ SUBSTRING(ee.SSN, 6, 4)  END,
      --   #tmpKeys.employee_name = 
      --	CASE WHEN @pAggregateBy = 'Corp'
      --   THEN ''
      --   ELSE(
      --		ISNULL(CONVERT(VARCHAR,ee.last_name+ ', '), '')
      --		)+
      --		ISNULL(CONVERT(VARCHAR,ee.first_name), '')+(
      --		ISNULL(CONVERT(VARCHAR,' '+ ee.middle_initial), '')
      --		)  END,
      --	#tmpKeys.birth_date =  ee.birth_date,
      --	#tmpKeys.phone1 = ee.phone1
      --FROM #tmpKeys
      --JOIN eo_eor_employee ee ON #tmpKeys.idEor_Employee = ee.Eor_Employee_Id;
      --
      --	eor_employee keys table
      --
      IF OBJECT_ID('tempdb.#tmpKeysEmp') IS NOT NULL
        DROP TABLE #tmpkeysemp

      SELECT MAX(ideor) AS ideor,
             MAX(eor_name) AS eor_name,
             MAX(ssn) AS SSN,
             MAX(ssn_masked) AS SSN_masked,
             MAX(employee_name) AS employee_name,
             MAX(birth_date) AS birth_date,
             MAX(phone1) AS phone1,
             MAX(fed_id) AS fed_id,
             MAX(corp_name) AS corp_name,
             MAX(check_date) AS check_date,
             MAX(invoice_group_id) AS Invoice_Group_Id,
             idEor_Employee,
             -1 AS idPay_Sheet,
             MAX(employee_type) AS employee_type,
             MAX(is_negative) AS is_negative,
             SUM(isnull(total_gross, 0)) AS total_gross,
             MAX(is_void) AS is_void,
             MAX(is_adjustment) AS is_adjustment
      INTO   #tmpkeysemp
      FROM   #tmpkeys
      GROUP  BY
        idEor_Employee

      -- ORDER BY NULL
      -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
      --
      --	join emp and taxes together		
      --
      -- IF EXISTS(SELECT * FROM [CapsPay].sysobjects WHERE id = object_id(N'#tmpKeys') AND OBJECTPROPERTY(id,N'ISUSERTABLE') = 1)
      INSERT INTO #tmptax
                  (ideor,
                   invoice_group_id,
                   country,
                   pay_year_month,
                   idEor_Employee,
                   idPay_Sheet,
                   txtype,
                   is_negative,
                   state,
                   idTax_Type,
                   overhead_type,
                   tax_code,
                   tax_code_sort,
                   tax_taxable,
                   tax_gross,
                   ps_tax_gross,
                   alternate_gross,
                   tax_amount)
      SELECT     #tmpkeys.ideor,
                 #tmpkeys.invoice_group_id,
                 taxes.country,
                 taxes.pay_year_month,
                 #tmpkeys.idEor_Employee,
                 #tmpkeys.idPay_Sheet,
                 'T' AS txType,
                 taxes.is_negative,
                 taxes.state,
                 taxes.idTax_Type,
                 taxes.overhead_type,
                 taxes.tax_code,
                 taxes.tax_code_sort,
                 taxes.tax_taxable,
                 CASE
                   WHEN is_adjustment = 1 THEN
                     isnull(#tmpkeys.total_gross, 0)
                   ELSE
                     taxes.tax_gross
                 END AS tax_gross,
                 isnull(#tmpkeys.total_gross, 0) AS ps_tax_gross,
                 taxes.alternate_gross,
                 taxes.tax_amount
      FROM       #tmpkeys
      INNER JOIN #tmptaxes taxes ON #tmpkeys.idPay_Sheet = taxes.idPay_Sheet
                                    AND #tmpkeys.is_negative = taxes.is_negative

      -- ORDER BY NULL
      -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
      --	release memory
      -- 2015-07-02
  /*
    IF EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'zzz_tmpTax' AND TABLE_TYPE = 'BASE TABLE')
  	  DROP TABLE zzz_tmpTax;
  
     SELECT * INTO zzz_tmpTax FROM #tmpTax;
    */
      -- 2015-07-02 correct except for suta tax_amount up to here
      /*
      IF EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'zzz_tmpKeys' AND TABLE_TYPE = 'BASE TABLE')
      	  DROP TABLE zzz_tmpKeys;
      
         SELECT * INTO zzz_tmpKeys FROM #tmpKeys;
        
      IF EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'zzz_tmpKeysPS' AND TABLE_TYPE = 'BASE TABLE')
      	  DROP TABLE zzz_tmpKeysPS;
      
         SELECT * INTO zzz_tmpKeysPS FROM #tmpKeysPS;
      */
      IF OBJECT_ID('tempdb.#tmpTaxes') IS NOT NULL
        DROP TABLE #tmptaxes

      --	--------------------------------------------   
      --	for SUI and SDI, use taxable as the gross
      --
      UPDATE #tmptax
      SET    tax_gross = alternate_gross
      WHERE  overhead_type IN('SDI', 'SUI')

      --	--------------------------------------------   
      --	for states with no SWT, use alternate_gross if tax_gross is 0
      --
      UPDATE #tmptax
      SET    tax_gross = alternate_gross
      WHERE  isnull(tax_gross, 0) = 0
             AND state IN('AK', 'FL', 'NV', 'NH',
                          'SD', 'TN', 'TX', 'WY', 'WA')

      --	for states with no gross, use Gross on the paysheet
      UPDATE #tmptax
      SET    tax_gross = ps_tax_gross
      WHERE  isnull(tax_gross, 0) = 0

      --  -----------------------------------
      --  Tax payments
      --  -----------------------------------
      --	map pay Y/M to pmt Y/M
      IF OBJECT_ID('tempdb.#tmpQtr') IS NOT NULL
        DROP TABLE #tmpqtr

      -- IF NOT EXISTS(SELECT * FROM [CapsPay].sysobjects WHERE id = object_id(N'#tmpQtr') AND OBJECTPROPERTY(id,N'ISUSERTABLE') = 1)
      -- select [CapsPay].quarter(201501);
      -- select [CapsPay].cquarter(201501);
      SELECT pay_year_month,
             pay_year_month AS pmt_year_month
      INTO   #tmpqtr
      FROM  (SELECT DISTINCT
                    pay_year_month
             FROM   #tmptax) t1

      UPDATE #tmpqtr
      SET    pmt_year_month = [CapsPay].fn_to_quarter(pay_year_month);

      IF OBJECT_ID('tempdb.#tmpSum') IS NULL
        SELECT     #tmpkeys.ideor,
                   #tmptax.country,
                   #tmpqtr.pmt_year_month,
                   #tmptax.idTax_Type
        INTO       #tmpsum
        FROM       #tmpkeys
        INNER JOIN #tmptax ON #tmpkeys.idPay_Sheet = #tmptax.idPay_Sheet
        INNER JOIN #tmpqtr ON #tmptax.pay_year_month = #tmpqtr.pay_year_month
        GROUP      BY
          #tmpkeys.ideor,
          #tmptax.country,
          #tmpqtr.pmt_year_month,
          #tmptax.idTax_Type

      --	--------------------------------------------   
      --	add-in fixed cols for Corp SWT
      --
      INSERT INTO #tmptax
                  (ideor,
                   country,
                   pay_year_month,
                   is_negative,
                   state,
                   idTax_Type,
                   tax_code,
                   tax_code_sort)
      SELECT #tmpsum.ideor,
             #tmpsum.country,
             #tmpsum.pmt_year_month,
             0,
             taxType.state,
             taxType.Tax_Type_Id,
             'CORP SWT' AS tax_code,
             2 AS tax_code_sort
      FROM   #tmpsum,
             [CapsPay].Pr_Tax_Type taxType
      WHERE  isnull(CONVERT(VARCHAR, taxType.tax_type), '') LIKE '%SIT-CORP%'
             AND taxType.state IN('CA', 'CT', 'GA', 'MA',
                                  'MI', 'NC', 'SC')
      GROUP  BY
        #tmpsum.ideor,
        #tmpsum.country,
        taxType.state,
        #tmpsum.pmt_year_month,
        taxType.Tax_Type_Id

      --	------------------------------
      --	add payments
      INSERT INTO #tmptax
                  (ideor,
                   country,
                   state,
                   invoice_group_id,
                   idEor_Employee,
                   idPay_Sheet,
                   txtype,
                   is_negative,
                   pay_year_month,
                   tax_year_month,
                   pmt_year_month,
                   liability_date,
                   payment_comment,
                   check_number,
                   check_date,
                   tax_code,
                   tax_code_sort,
                   tax_amount)
      SELECT     #tmpsum.ideor,
                 #tmpsum.country,
                 taxType.state,
                 0 AS Invoice_Group_Id,
                 0 AS idEor_Employee,
                 0 AS idPay_Sheet,
                 'P' AS txType,
                 0 AS is_negative,
                 MAX(taxPaid.pmt_year_month) AS pay_year_month,
                 MAX(taxPaid.tax_year_month) AS tax_year_month,
                 MAX(taxPaid.pmt_year_month) AS pmt_year_month,
                 MAX(taxPaid.liability_date) AS liability_date,
                 CASE
                   WHEN @Swgv_Includecomments = 1 THEN
                     isnull(CONVERT(VARCHAR, MAX(taxPaid.payment_comment)), '')
                   ELSE
                     ''
                 END AS payment_comment,
                 taxPaid.check_number,
                 MAX(taxPaid.check_date) AS check_date,
                 CASE
                   WHEN isnull(CONVERT(VARCHAR, taxType.tax_type), '') LIKE '%SIT-CORP%' THEN
                     'CORP SWT'
                   WHEN isnull(CONVERT(VARCHAR, taxType.tax_type), '') LIKE '%-SIT-%' THEN
                     'SWT'
                   WHEN isnull(CONVERT(VARCHAR, taxType.tax_type), '') LIKE '%-SDI-%'
                        AND NOT(taxType.state = 'WA') THEN
                     'SDI'
                   WHEN isnull(CONVERT(VARCHAR, taxType.tax_type), '') LIKE '%-ER_SUTA-%' THEN
                     'SUTA'
                   ELSE
                     taxType.description
                 END AS tax_code,
                 CASE
                   WHEN isnull(CONVERT(VARCHAR, taxType.tax_type), '') LIKE '%SIT-CORP%' THEN
                     2
                   WHEN isnull(CONVERT(VARCHAR, taxType.tax_type), '') LIKE '%-SIT-%' THEN
                     1
                   WHEN isnull(CONVERT(VARCHAR, taxType.tax_type), '') LIKE '%-SDI-%'
                        AND NOT(taxType.state = 'WA') THEN
                     3
                   WHEN isnull(CONVERT(VARCHAR, taxType.tax_type), '') LIKE '%-ER_SUTA-%' THEN
                     4
                   ELSE
                     5
                 END AS tax_code_sort,
                 SUM(isnull(taxPaid.amount, 0)) AS tax_amount
      FROM       #tmpsum
      INNER JOIN [CapsPay].Aa_Eor eor ON #tmpsum.ideor = eor.eor_id
                               AND eor.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Tax_Payment taxPaid ON #tmpsum.ideor = taxPaid.eor_id
                                           AND #tmpsum.idTax_Type = taxPaid.tax_type_id
                                           AND #tmpsum.pmt_year_month = taxPaid.pmt_year_month
                                           AND taxPaid.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Tax_Type taxType ON taxPaid.tax_type_id = taxType.tax_type_id
      GROUP      BY
        #tmpsum.ideor,
        #tmpsum.country,
        taxType.state,
        taxPaid.check_number,
        CASE
          WHEN isnull(CONVERT(VARCHAR, taxType.tax_type), '') LIKE '%SIT-CORP%' THEN
            'CORP SWT'
          WHEN isnull(CONVERT(VARCHAR, taxType.tax_type), '') LIKE '%-SIT-%' THEN
            'SWT'
          WHEN isnull(CONVERT(VARCHAR, taxType.tax_type), '') LIKE '%-SDI-%'
               AND NOT(taxType.state = 'WA') THEN
            'SDI'
          WHEN isnull(CONVERT(VARCHAR, taxType.tax_type), '') LIKE '%-ER_SUTA-%' THEN
            'SUTA'
          ELSE
            taxType.description
        END,
        CASE
          WHEN isnull(CONVERT(VARCHAR, taxType.tax_type), '') LIKE '%SIT-CORP%' THEN
            2
          WHEN isnull(CONVERT(VARCHAR, taxType.tax_type), '') LIKE '%-SIT-%' THEN
            1
          WHEN isnull(CONVERT(VARCHAR, taxType.tax_type), '') LIKE '%-SDI-%'
               AND NOT(taxType.state = 'WA') THEN
            3
          WHEN isnull(CONVERT(VARCHAR, taxType.tax_type), '') LIKE '%-ER_SUTA-%' THEN
            4
          ELSE
            5
        END

      -- ORDER BY NULL
      -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
      --  -----------------------------------
      --  Aggregated results
      --  -----------------------------------
      -- 2015-07-02
  /*
    IF EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'zzz_tmpTax2' AND TABLE_TYPE = 'BASE TABLE')
  	  DROP TABLE zzz_tmpTax2;
  
     SELECT * INTO zzz_tmpTax2 FROM #tmpTax;
  */
      -- gross wages are okay, cartesian product on tax amount
      INSERT #tmptaxcol
             (state,
              tax_code,
              rownum)
      SELECT state,
             tax_code,
             row_number()
               OVER(
                 Partition BY state
                 ORDER BY state, MAX(tax_code_sort), tax_code) AS rowNum
      FROM   #tmptax
      GROUP  BY
        state,
        tax_code
      ORDER  BY
        state,
        MAX(tax_code_sort),
        tax_code;

      -- insert into #tmpTaxCol;   
  /*
    IF EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'zzz_tmpTax3' AND TABLE_TYPE = 'BASE TABLE')
  	  DROP TABLE zzz_tmpTax3;
     SELECT * INTO zzz_tmpTax3 FROM #tmpTax;
     */
      -- gross wages are okay, cartesian product on tax amount
      --   SELECT * INTO #tmpTaxCol2 FROM #tmpTaxCol
      --   -- INSERT #tmpTaxCol2 SELECT * FROM #tmpTaxCol
      ----
      ----  sequence number within the pay sheet
      ----
      --   UPDATE #tmpTaxCol
      --   SET	rowNum =(SELECT COUNT(*) FROM #tmpTaxCol2 t2
      --   WHERE t2.state = state
      --   AND t2.idtable <= idtable);
      --	aggregate taxes
      INSERT #tmptaxsum
      SELECT ideor,
             country,
             MAX(pay_year_month) AS pay_year_month,
             invoice_group_id,
             idEor_Employee,
             idPay_Sheet,
             is_negative,
             state,
             MAX(tax_year_month) AS tax_year_month,
             MAX(pmt_year_month) AS pmt_year_month,
             MAX(liability_date) AS liability_date,
             MAX(payment_comment) AS payment_comment,
             check_number,
             MAX(check_date) AS check_date,
             MAX(t1_hdr) AS t1_hdr,
             MAX(t2_hdr) AS t2_hdr,
             MAX(t3_hdr) AS t3_hdr,
             MAX(t4_hdr) AS t4_hdr,
             MAX(t5_hdr) AS t5_hdr,
             MAX(t6_hdr) AS t6_hdr,
             MAX(t7_hdr) AS t7_hdr,
             MAX(t8_hdr) AS t8_hdr,
             MAX(t9_hdr) AS t9_hdr,
             MAX(t10_hdr) AS t10_hdr,
             SUM(t1_taxable) AS t1_taxable,
             SUM(t2_taxable) AS t2_taxable,
             SUM(t3_taxable) AS t3_taxable,
             SUM(t4_taxable) AS t4_taxable,
             SUM(t5_taxable) AS t5_taxable,
             SUM(t6_taxable) AS t6_taxable,
             SUM(t7_taxable) AS t7_taxable,
             SUM(t8_taxable) AS t8_taxable,
             SUM(t9_taxable) AS t9_taxable,
             SUM(t10_taxable) AS t10_taxable,
             SUM(t1_gross) AS t1_gross,
             SUM(t2_gross) AS t2_gross,
             SUM(t3_gross) AS t3_gross,
             SUM(t4_gross) AS t4_gross,
             SUM(t5_gross) AS t5_gross,
             SUM(t6_gross) AS t6_gross,
             SUM(t7_gross) AS t7_gross,
             SUM(t8_gross) AS t8_gross,
             SUM(t9_gross) AS t9_gross,
             SUM(t10_gross) AS t10_gross,
             SUM(t1_tax) AS t1_tax,
             SUM(t2_tax) AS t2_tax,
             SUM(t3_tax) AS t3_tax,
             SUM(t4_tax) AS t4_tax,
             SUM(t5_tax) AS t5_tax,
             SUM(t6_tax) AS t6_tax,
             SUM(t7_tax) AS t7_tax,
             SUM(t8_tax) AS t8_tax,
             SUM(t9_tax) AS t9_tax,
             SUM(t10_tax) AS t10_tax
      FROM  (SELECT    #tmptax.ideor,
                       #tmptax.country,
                       #tmptax.pay_year_month,
                       #tmptax.invoice_group_id,
                       #tmptax.idEor_Employee,
                       CASE
                         WHEN @Swgv_Level = 'Check' THEN
                           idPay_Sheet
                         ELSE
                           CASE
                             WHEN txtype = 'P' THEN
                               0
                             ELSE
                               -1
                           END
                       END AS idPay_Sheet,
                       #tmptax.is_negative,
                       #tmptax.state,
                       #tmptax.tax_year_month,
                       #tmptax.pmt_year_month,
                       #tmptax.liability_date,
                       #tmptax.payment_comment,
                       #tmptax.check_number,
                       #tmptax.check_date,
                       CASE
                         WHEN #tmptaxcol.rownum = 1 THEN
                           #tmptaxcol.tax_code
                         ELSE
                           NULL
                       END AS t1_hdr,
                       CASE
                         WHEN #tmptaxcol.rownum = 2 THEN
                           #tmptaxcol.tax_code
                         ELSE
                           NULL
                       END AS t2_hdr,
                       CASE
                         WHEN #tmptaxcol.rownum = 3 THEN
                           #tmptaxcol.tax_code
                         ELSE
                           NULL
                       END AS t3_hdr,
                       CASE
                         WHEN #tmptaxcol.rownum = 4 THEN
                           #tmptaxcol.tax_code
                         ELSE
                           NULL
                       END AS t4_hdr,
                       CASE
                         WHEN #tmptaxcol.rownum = 5 THEN
                           #tmptaxcol.tax_code
                         ELSE
                           NULL
                       END AS t5_hdr,
                       CASE
                         WHEN #tmptaxcol.rownum = 6 THEN
                           #tmptaxcol.tax_code
                         ELSE
                           NULL
                       END AS t6_hdr,
                       CASE
                         WHEN #tmptaxcol.rownum = 7 THEN
                           #tmptaxcol.tax_code
                         ELSE
                           NULL
                       END AS t7_hdr,
                       CASE
                         WHEN #tmptaxcol.rownum = 8 THEN
                           #tmptaxcol.tax_code
                         ELSE
                           NULL
                       END AS t8_hdr,
                       CASE
                         WHEN #tmptaxcol.rownum = 9 THEN
                           #tmptaxcol.tax_code
                         ELSE
                           NULL
                       END AS t9_hdr,
                       CASE
                         WHEN #tmptaxcol.rownum = 10 THEN
                           #tmptaxcol.tax_code
                         ELSE
                           NULL
                       END AS t10_hdr,
                       CASE
                         WHEN #tmptaxcol.rownum = 1 THEN
                           #tmptax.tax_taxable
                         ELSE
                           0
                       END AS t1_taxable,
                       CASE
                         WHEN #tmptaxcol.rownum = 2 THEN
                           #tmptax.tax_taxable
                         ELSE
                           0
                       END AS t2_taxable,
                       CASE
                         WHEN #tmptaxcol.rownum = 3 THEN
                           #tmptax.tax_taxable
                         ELSE
                           0
                       END AS t3_taxable,
                       CASE
                         WHEN #tmptaxcol.rownum = 4 THEN
                           #tmptax.tax_taxable
                         ELSE
                           0
                       END AS t4_taxable,
                       CASE
                         WHEN #tmptaxcol.rownum = 5 THEN
                           #tmptax.tax_taxable
                         ELSE
                           0
                       END AS t5_taxable,
                       CASE
                         WHEN #tmptaxcol.rownum = 6 THEN
                           #tmptax.tax_taxable
                         ELSE
                           0
                       END AS t6_taxable,
                       CASE
                         WHEN #tmptaxcol.rownum = 7 THEN
                           #tmptax.tax_taxable
                         ELSE
                           0
                       END AS t7_taxable,
                       CASE
                         WHEN #tmptaxcol.rownum = 8 THEN
                           #tmptax.tax_taxable
                         ELSE
                           0
                       END AS t8_taxable,
                       CASE
                         WHEN #tmptaxcol.rownum = 9 THEN
                           #tmptax.tax_taxable
                         ELSE
                           0
                       END AS t9_taxable,
                       CASE
                         WHEN #tmptaxcol.rownum = 10 THEN
                           #tmptax.tax_taxable
                         ELSE
                           0
                       END AS t10_taxable,
                       CASE
                         WHEN #tmptaxcol.rownum = 1 THEN
                           #tmptax.tax_gross
                         ELSE
                           0
                       END AS t1_gross,
                       CASE
                         WHEN #tmptaxcol.rownum = 2 THEN
                           #tmptax.tax_gross
                         ELSE
                           0
                       END AS t2_gross,
                       CASE
                         WHEN #tmptaxcol.rownum = 3 THEN
                           #tmptax.tax_gross
                         ELSE
                           0
                       END AS t3_gross,
                       CASE
                         WHEN #tmptaxcol.rownum = 4 THEN
                           #tmptax.tax_gross
                         ELSE
                           0
                       END AS t4_gross,
                       CASE
                         WHEN #tmptaxcol.rownum = 5 THEN
                           #tmptax.tax_gross
                         ELSE
                           0
                       END AS t5_gross,
                       CASE
                         WHEN #tmptaxcol.rownum = 6 THEN
                           #tmptax.tax_gross
                         ELSE
                           0
                       END AS t6_gross,
                       CASE
                         WHEN #tmptaxcol.rownum = 7 THEN
                           #tmptax.tax_gross
                         ELSE
                           0
                       END AS t7_gross,
                       CASE
                         WHEN #tmptaxcol.rownum = 8 THEN
                           #tmptax.tax_gross
                         ELSE
                           0
                       END AS t8_gross,
                       CASE
                         WHEN #tmptaxcol.rownum = 9 THEN
                           #tmptax.tax_gross
                         ELSE
                           0
                       END AS t9_gross,
                       CASE
                         WHEN #tmptaxcol.rownum = 10 THEN
                           #tmptax.tax_gross
                         ELSE
                           0
                       END AS t10_gross,
                       CASE
                         WHEN #tmptaxcol.rownum = 1 THEN
                           #tmptax.tax_amount
                         ELSE
                           0
                       END AS t1_tax,
                       CASE
                         WHEN #tmptaxcol.rownum = 2 THEN
                           #tmptax.tax_amount
                         ELSE
                           0
                       END AS t2_tax,
                       CASE
                         WHEN #tmptaxcol.rownum = 3 THEN
                           #tmptax.tax_amount
                         ELSE
                           0
                       END AS t3_tax,
                       CASE
                         WHEN #tmptaxcol.rownum = 4 THEN
                           #tmptax.tax_amount
                         ELSE
                           0
                       END AS t4_tax,
                       CASE
                         WHEN #tmptaxcol.rownum = 5 THEN
                           #tmptax.tax_amount
                         ELSE
                           0
                       END AS t5_tax,
                       CASE
                         WHEN #tmptaxcol.rownum = 6 THEN
                           #tmptax.tax_amount
                         ELSE
                           0
                       END AS t6_tax,
                       CASE
                         WHEN #tmptaxcol.rownum = 7 THEN
                           #tmptax.tax_amount
                         ELSE
                           0
                       END AS t7_tax,
                       CASE
                         WHEN #tmptaxcol.rownum = 8 THEN
                           #tmptax.tax_amount
                         ELSE
                           0
                       END AS t8_tax,
                       CASE
                         WHEN #tmptaxcol.rownum = 9 THEN
                           #tmptax.tax_amount
                         ELSE
                           0
                       END AS t9_tax,
                       CASE
                         WHEN #tmptaxcol.rownum = 10 THEN
                           #tmptax.tax_amount
                         ELSE
                           0
                       END AS t10_tax
             FROM      #tmptax
             LEFT JOIN #tmptaxcol ON #tmptax.state = #tmptaxcol.state
                                     AND #tmptax.tax_code = #tmptaxcol.tax_code) tx
      GROUP  BY
        ideor,
        country,
        invoice_group_id,
        idEor_Employee,
        idPay_Sheet,
        is_negative,
        state,
        check_number;

  /*
  IF EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'zzz_tmpTaxSum' AND TABLE_TYPE = 'BASE TABLE')
  DROP TABLE zzz_tmpTaxSum;
  
  SELECT * INTO zzz_tmpTaxSum FROM #tmpTaxSum;
  */
      --       INSERT #tmpTaxSum
      -- ORDER BY NULL
      -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
      -- 	update null col headers
      UPDATE #tmptaxsum
      SET    t1_hdr = h.t1_hdr,
             t2_hdr = h.t2_hdr,
             t3_hdr = h.t3_hdr,
             t4_hdr = h.t4_hdr,
             t5_hdr = h.t5_hdr,
             t6_hdr = h.t6_hdr,
             t7_hdr = h.t7_hdr,
             t8_hdr = h.t8_hdr,
             t9_hdr = h.t9_hdr,
             t10_hdr = h.t10_hdr
      FROM   #tmptaxsum t
             INNER JOIN(SELECT state,
                               MAX(CASE
                                     WHEN #tmptaxcol.rownum = 1 THEN
                                       #tmptaxcol.tax_code
                                     ELSE
                                       NULL
                                   END) AS t1_hdr,
                               MAX(CASE
                                     WHEN #tmptaxcol.rownum = 2 THEN
                                       #tmptaxcol.tax_code
                                     ELSE
                                       NULL
                                   END) AS t2_hdr,
                               MAX(CASE
                                     WHEN #tmptaxcol.rownum = 3 THEN
                                       #tmptaxcol.tax_code
                                     ELSE
                                       NULL
                                   END) AS t3_hdr,
                               MAX(CASE
                                     WHEN #tmptaxcol.rownum = 4 THEN
                                       #tmptaxcol.tax_code
                                     ELSE
                                       NULL
                                   END) AS t4_hdr,
                               MAX(CASE
                                     WHEN #tmptaxcol.rownum = 5 THEN
                                       #tmptaxcol.tax_code
                                     ELSE
                                       NULL
                                   END) AS t5_hdr,
                               MAX(CASE
                                     WHEN #tmptaxcol.rownum = 6 THEN
                                       #tmptaxcol.tax_code
                                     ELSE
                                       NULL
                                   END) AS t6_hdr,
                               MAX(CASE
                                     WHEN #tmptaxcol.rownum = 7 THEN
                                       #tmptaxcol.tax_code
                                     ELSE
                                       NULL
                                   END) AS t7_hdr,
                               MAX(CASE
                                     WHEN #tmptaxcol.rownum = 8 THEN
                                       #tmptaxcol.tax_code
                                     ELSE
                                       NULL
                                   END) AS t8_hdr,
                               MAX(CASE
                                     WHEN #tmptaxcol.rownum = 9 THEN
                                       #tmptaxcol.tax_code
                                     ELSE
                                       NULL
                                   END) AS t9_hdr,
                               MAX(CASE
                                     WHEN #tmptaxcol.rownum = 10 THEN
                                       #tmptaxcol.tax_code
                                     ELSE
                                       NULL
                                   END) AS t10_hdr
                        FROM   #tmptaxcol
                        GROUP  BY
                         state) h ON t.state = h.state

      --	----------------------
      --	check numbers
      --	----------------------
      IF @Swgv_Level = 'Check'
        SELECT     #tmpkeysps.idPay_Sheet,
                   MAX(payment_status) AS payment_status,
                   isnull(CONVERT(VARCHAR, MAX(payment.check_number)), 'N/A') AS check_number
        INTO       #payment
        FROM       #tmpkeysps
        LEFT JOIN  Ps_Pay_Sheet sheetReissue ON #tmpkeysps.idPay_Sheet = sheetReissue.pay_sheet_reprint_id
                                                AND sheetReissue.is_deleted = 0
        INNER JOIN Ps_Payment payment ON COALESCE(sheetReissue.pay_sheet_id, #tmpkeysps.idPay_Sheet) = payment.pay_sheet_id
                                         AND payment.is_deleted = 0
        GROUP      BY
          #tmpkeysps.idPay_Sheet

      -- ORDER BY NULL
      -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
      --  -----------------------------------
      --  Build final results based on aggregation
      --  -----------------------------------
      IF @Swgv_Level = 'Check'
        BEGIN
            INSERT #treport
                   (ideor,
                    idEor_Employee,
                    crectype,
                    employee_type,
                    pay_sheet_id,
                    country,
                    pay_year_month,
                    client_name,
                    project_name,
                    fed_id,
                    corp_name,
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
                    tax_state,
                    tax_state_header,
                    cbankno,
                    t1_hdr,
                    t1_gross,
                    t1_taxable,
                    t1_tax,
                    t2_hdr,
                    t2_gross,
                    t2_taxable,
                    t2_tax,
                    t3_hdr,
                    t3_gross,
                    t3_taxable,
                    t3_tax,
                    t4_hdr,
                    t4_gross,
                    t4_taxable,
                    t4_tax,
                    t5_hdr,
                    t5_gross,
                    t5_taxable,
                    t5_tax,
                    t6_hdr,
                    t6_gross,
                    t6_taxable,
                    t6_tax,
                    t7_hdr,
                    t7_gross,
                    t7_taxable,
                    t7_tax,
                    t8_hdr,
                    t8_gross,
                    t8_taxable,
                    t8_tax,
                    t9_hdr,
                    t9_gross,
                    t9_taxable,
                    t9_tax,
                    t10_hdr,
                    t10_gross,
                    t10_taxable,
                    t10_tax,
                    am_creportuser,
                    am_ccompany,
                    am_ctitle,
                    paramstr)
            SELECT     #tmpkeys.ideor,
                       MAX(#tmpkeys.idEor_Employee) AS idEor_Employee,
                       CASE
                         WHEN @pShowAdjustment = 2 THEN
                           '04-adjdtl'
                         ELSE
                           '01-chkdtl'
                       END AS crectype,
                       CASE
                         WHEN @pAggregateBy = 'Corp' THEN
                           ''
                         ELSE
                           #tmpkeys.employee_type
                       END,
                       MAX(#tmpkeys.idPay_Sheet) AS idPay_Sheet,
                       COALESCE(taxes.country, 'US') AS country,
                       MAX(taxes.pay_year_month) AS pay_year_month,
                       NULL AS client_name,
                       NULL AS project_name,
                       MAX(#tmpkeys.fed_id) AS fed_id,
                       MAX(#tmpkeys.corp_name) AS corp_name,
                       MAX(#tmpkeys.ssn) AS SSN,
                       MAX(#tmpkeys.ssn_masked) AS SSN_masked,
                       MAX(#tmpkeys.employee_name) AS payee,
                       MAX(#tmpkeys.birth_date) AS birth_date,
                       MAX(#tmpkeys.phone1) AS phone1,
                       isnull(CONVERT(VARCHAR, MAX(#payment.check_number)), '') AS check_number,
                       MAX(#tmpkeys.check_date) AS check_date,
                       isnull(CONVERT(VARCHAR, MAX(#payment.payment_status)), '') AS check_status,
                       MAX(#tmpkeys.is_void) AS is_void,
                       MAX(#tmpkeys.is_negative) AS is_negative,
                       MAX(#tmpkeys.is_adjustment) AS is_adjustment,
                       taxes.state,
                       -- if(tmpKeys.is_corp = 1, CONCAT(taxes.state, ' - Corporations'), taxes.state) AS 
                       taxes.state AS tax_state_header,
                       NULL AS cbankno,
                       MAX(t1_hdr) AS t1_hdr,
                       SUM(t1_gross),
                       SUM(t1_taxable),
                       SUM(t1_tax),
                       MAX(t2_hdr) AS t2_hdr,
                       SUM(t2_gross),
                       SUM(t2_taxable),
                       SUM(t2_tax),
                       MAX(t3_hdr) AS t3_hdr,
                       SUM(t3_gross),
                       SUM(t3_taxable),
                       SUM(t3_tax),
                       MAX(t4_hdr) AS t4_hdr,
                       SUM(t4_gross),
                       SUM(t4_taxable),
                       SUM(t4_tax),
                       MAX(t5_hdr) AS t5_hdr,
                       SUM(t5_gross),
                       SUM(t5_taxable),
                       SUM(t5_tax),
                       MAX(t6_hdr) AS t6_hdr,
                       SUM(t6_gross),
                       SUM(t6_taxable),
                       SUM(t6_tax),
                       MAX(t7_hdr) AS t7_hdr,
                       SUM(t7_gross),
                       SUM(t7_taxable),
                       SUM(t7_tax),
                       MAX(t8_hdr) AS t8_hdr,
                       SUM(t8_gross),
                       SUM(t8_taxable),
                       SUM(t8_tax),
                       MAX(t9_hdr) AS t9_hdr,
                       SUM(t9_gross),
                       SUM(t9_taxable),
                       SUM(t9_tax),
                       MAX(t10_hdr) AS t10_hdr,
                       SUM(t10_gross),
                       SUM(t10_taxable),
                       SUM(t10_tax),
                       @Swgv_Username AS AM_cReportUser,
                       MAX(#tmpkeys.eor_name) AS AM_cCompany,
                       @Swgv_Reporttitle AS AM_cTitle,
                       CASE
                         WHEN @pPrintParams = 1 THEN
                           @Swgv_Paramstr
                         ELSE
                           ''
                       END
            FROM       #tmpkeys
            INNER JOIN #tmptaxsum taxes ON #tmpkeys.idEor_Employee = taxes.idEor_Employee
                                           AND #tmpkeys.idPay_Sheet = taxes.idPay_Sheet
                                           AND #tmpkeys.is_negative = taxes.is_negative
            LEFT JOIN  #payment ON #tmpkeys.idPay_Sheet = #payment.idPay_Sheet
            GROUP      BY
              #tmpkeys.ideor,
              taxes.country,
              taxes.state,
              CASE
                WHEN @pAggregateBy = 'Corp' THEN
                  ''
                ELSE
                  #tmpkeys.employee_type
              END,
              CASE
                WHEN @pAggregateBy = 'Check' THEN
                  #payment.check_number
                WHEN @pAggregateBy = 'Employee' THEN
                  #tmpkeys.ssn
                WHEN @pAggregateBy = 'Employee with Check' THEN
                  #tmpkeys.ssn
                WHEN @pAggregateBy = 'Corp' THEN
                  #tmpkeys.eor_name
                WHEN @pAggregateBy = 'Employee Type' THEN
                  #tmpkeys.employee_type
                ELSE
                  #payment.check_number
              END,
              CASE
                WHEN @pAggregateBy = 'Check'
                      OR @pAggregateBy = 'Employee with Check' THEN
                  #payment.check_number
                ELSE
                  ''
              END,
              CASE
                WHEN @pAggregateBy = 'Check'
                      OR @pAggregateBy = 'Employee with Check'
                         AND @pShowAdjustment = 3 THEN
                  #tmpkeys.is_negative
                ELSE
                  0
              END
        -- ORDER BY NULL
        -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
        END
      ELSE
        BEGIN
            INSERT #treport
                   (ideor,
                    idEor_Employee,
                    crectype,
                    employee_type,
                    idPay_Sheet,
                    country,
                    pay_year_month,
                    client_name,
                    project_name,
                    fed_id,
                    corp_name,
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
                    tax_state,
                    tax_state_header,
                    cbankno,
                    t1_hdr,
                    t1_gross,
                    t1_taxable,
                    t1_tax,
                    t2_hdr,
                    t2_gross,
                    t2_taxable,
                    t2_tax,
                    t3_hdr,
                    t3_gross,
                    t3_taxable,
                    t3_tax,
                    t4_hdr,
                    t4_gross,
                    t4_taxable,
                    t4_tax,
                    t5_hdr,
                    t5_gross,
                    t5_taxable,
                    t5_tax,
                    t6_hdr,
                    t6_gross,
                    t6_taxable,
                    t6_tax,
                    t7_hdr,
                    t7_gross,
                    t7_taxable,
                    t7_tax,
                    t8_hdr,
                    t8_gross,
                    t8_taxable,
                    t8_tax,
                    t9_hdr,
                    t9_gross,
                    t9_taxable,
                    t9_tax,
                    t10_hdr,
                    t10_gross,
                    t10_taxable,
                    t10_tax,
                    am_creportuser,
                    am_ccompany,
                    am_ctitle,
                    paramstr)
            SELECT    #tmpkeysemp.ideor,
                      MAX(#tmpkeysemp.idEor_Employee) AS idEor_Employee,
                      CASE
                        WHEN @pShowAdjustment = 2 THEN
                          '04-adjdtl'
                        ELSE
                          '01-chkdtl'
                      END AS crectype,
                      CASE
                        WHEN @pAggregateBy = 'Corp' THEN
                          ''
                        ELSE
                          #tmpkeysemp.employee_type
                      END,
                      -1 AS idPay_Sheet,
                      COALESCE(taxes.country, 'US') AS country,
                      MAX(taxes.pay_year_month) AS pay_year_month,
                      NULL AS client_name,
                      NULL AS project_name,
                      MAX(#tmpkeysemp.fed_id) AS fed_id,
                      MAX(#tmpkeysemp.corp_name) AS corp_name,
                      MAX(#tmpkeysemp.ssn) AS SSN,
                      MAX(#tmpkeysemp.ssn_masked) AS SSN_masked,
                      MAX(#tmpkeysemp.employee_name) AS payee,
                      MAX(#tmpkeysemp.birth_date) AS birth_date,
                      MAX(#tmpkeysemp.phone1) AS phone1,
                      NULL AS check_number,
                      NULL AS check_date,
                      NULL AS check_status,
                      MAX(#tmpkeysemp.is_void) AS is_void,
                      MAX(#tmpkeysemp.is_negative) AS is_negative,
                      MAX(#tmpkeysemp.is_adjustment) AS is_adjustment,
                      taxes.state,
                      -- if(tmpKeys.is_corp = 1, CONCAT(taxes.state, ' - Corporations'), taxes.state) AS 
                      taxes.state AS tax_state_header,
                      NULL AS cbankno,
                      MAX(t1_hdr) AS t1_hdr,
                      SUM(t1_gross),
                      SUM(t1_taxable),
                      SUM(t1_tax),
                      MAX(t2_hdr) AS t2_hdr,
                      SUM(t2_gross),
                      SUM(t2_taxable),
                      SUM(t2_tax),
                      MAX(t3_hdr) AS t3_hdr,
                      SUM(t3_gross),
                      SUM(t3_taxable),
                      SUM(t3_tax),
                      MAX(t4_hdr) AS t4_hdr,
                      SUM(t4_gross),
                      SUM(t4_taxable),
                      SUM(t4_tax),
                      MAX(t5_hdr) AS t5_hdr,
                      SUM(t5_gross),
                      SUM(t5_taxable),
                      SUM(t5_tax),
                      MAX(t6_hdr) AS t6_hdr,
                      SUM(t6_gross),
                      SUM(t6_taxable),
                      SUM(t6_tax),
                      MAX(t7_hdr) AS t7_hdr,
                      SUM(t7_gross),
                      SUM(t7_taxable),
                      SUM(t7_tax),
                      MAX(t8_hdr) AS t8_hdr,
                      SUM(t8_gross),
                      SUM(t8_taxable),
                      SUM(t8_tax),
                      MAX(t9_hdr) AS t9_hdr,
                      SUM(t9_gross),
                      SUM(t9_taxable),
                      SUM(t9_tax),
                      MAX(t10_hdr) AS t10_hdr,
                      SUM(t10_gross),
                      SUM(t10_taxable),
                      SUM(t10_tax),
                      @Swgv_Username AS AM_cReportUser,
                      MAX(#tmpkeysemp.eor_name) AS AM_cCompany,
                      @Swgv_Reporttitle AS AM_cTitle,
                      CASE
                        WHEN @pPrintParams = 1 THEN
                          @Swgv_Paramstr
                        ELSE
                          ''
                      END
            FROM      #tmptaxsum taxes
            LEFT JOIN #tmpkeysemp ON #tmpkeysemp.idEor_Employee = taxes.idEor_Employee
                                     AND #tmpkeysemp.idPay_Sheet = taxes.idPay_Sheet
            --   AND #tmpKeysEmp.is_negative = taxes.is_negative
            GROUP     BY
              #tmpkeysemp.ideor,
              taxes.country,
              taxes.state,
              CASE
                WHEN @pAggregateBy = 'Corp' THEN
                  ''
                ELSE
                  #tmpkeysemp.employee_type
              END,
              CASE
                WHEN @pAggregateBy = 'Employee' THEN
                  #tmpkeysemp.ssn
                WHEN @pAggregateBy = 'Employee with Check' THEN
                  #tmpkeysemp.ssn
                WHEN @pAggregateBy = 'Corp' THEN
                  #tmpkeysemp.eor_name
                WHEN @pAggregateBy = 'Employee Type' THEN
                  #tmpkeysemp.employee_type
                ELSE
                  #tmpkeysemp.ssn
              END
        -- taxes.state,
        -- @SWGV_username,
        --, @SWGV_reportTitle
        END;

      -- ORDER BY NULL
      -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
  /*
  IF EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'zzz_tResultAgg' AND TABLE_TYPE = 'BASE TABLE')
  BEGIN
  DROP TABLE zzz_tResultAgg;
  END
  
     SELECT #tmpKeysEmp.ideor,
  	MAX(#tmpKeysEmp.idEor_Employee) AS idEor_Employee,
  	CASE WHEN @pShowAdjustment = 2
    THEN '04-adjdtl'
  ELSE '01-chkdtl'  END AS crectype,
  	CASE WHEN @pAggregateBy = 'Corp'
    THEN ''
  ELSE #tmpKeysEmp.employee_type END as employee_type,
  	-1 AS idPay_Sheet,
  	COALESCE(taxes.country,'US') AS country,
  	MAX(taxes.pay_year_month) AS pay_year_month,
  	NULL AS client_name,
  	NULL AS project_name,
  	MAX(#tmpKeysEmp.fed_id) AS fed_id,
  	MAX(#tmpKeysEmp.corp_name) AS corp_name,
  	MAX(#tmpKeysEmp.SSN) AS SSN,
  	MAX(#tmpKeysEmp.SSN_masked) AS SSN_masked,
  	MAX(#tmpKeysEmp.employee_name) AS payee,
  	MAX(#tmpKeysEmp.birth_date) AS birth_date,
  	MAX(#tmpKeysEmp.phone1) AS phone1,
  	NULL AS check_number,
  	NULL AS check_date,
  	NULL AS check_status,
  	MAX(#tmpKeysEmp.is_void) AS is_void,
  	MAX(#tmpKeysEmp.is_negative) AS is_negative,
  	MAX(#tmpKeysEmp.is_adjustment) AS is_adjustment,
  	taxes.state,
  	-- if(tmpKeys.is_corp = 1, CONCAT(taxes.state, ' - Corporations'), taxes.state) AS 
  	taxes.state AS tax_state_header,
  	NULL AS cbankno,
  	MAX(t1_hdr) AS t1_hdr,
  	SUM(t1_gross) as t1_gross,
  	SUM(t1_taxable) AS t1_taxable,
  	SUM(t1_tax) as t1_tax,
  	MAX(t2_hdr) AS t2_hdr,
  	SUM(t2_gross) as t2_gross,
  	SUM(t2_taxable) as t2_taxable,
  	SUM(t2_tax) as t2_tax,
  	MAX(t3_hdr) AS t3_hdr,
  	SUM(t3_gross) as t3_gross,
  	SUM(t3_taxable) as t3_taxable,
  	SUM(t3_tax) as t3_tax,
  	MAX(t4_hdr) AS t4_hdr,
  	SUM(t4_gross) as t4_gross,
  	SUM(t4_taxable) as t4_taxable,
  	SUM(t4_tax) as t4_tax,
  	MAX(t5_hdr) AS t5_hdr,
  	SUM(t5_gross) as t5_gross,
  	SUM(t5_taxable) as t5_taxable,
  	SUM(t5_tax) as t5_tax,
  	MAX(t6_hdr) AS t6_hdr,
  	SUM(t6_gross) as t6_gross,
  	SUM(t6_taxable) as t6_taxable,
  	SUM(t6_tax) as t6_tax,
  	MAX(t7_hdr) AS t7_hdr,
  	SUM(t7_gross) as t7_gross,
  	SUM(t7_taxable) as t7_taxable,
  	SUM(t7_tax) as t7_tax,
  	MAX(t8_hdr) AS t8_hdr,
  	SUM(t8_gross) as t8_gross,
  	SUM(t8_taxable) as t8_taxable,
  	SUM(t8_tax) as t8_tax,
  	MAX(t9_hdr) AS t9_hdr,
  	SUM(t9_gross) as t9_gross,
  	SUM(t9_taxable) as t9_taxable,
  	SUM(t9_tax) as t9_tax,
  	MAX(t10_hdr) AS t10_hdr,
  	SUM(t10_gross) as t10_gross,
  	SUM(t10_taxable) as t10_taxable,
  	SUM(t10_tax) as t10_tax,
  	@SWGV_username AS AM_cReportUser,
  	MAX(#tmpKeysEmp.eor_name) AS AM_cCompany,
  	@SWGV_reportTitle AS AM_cTitle,
  	CASE WHEN @pPrintParams = 1 THEN @SWGV_paramStr ELSE '' END as paramStr
  into zzz_tResultAgg
    FROM #tmpTaxSum taxes
    LEFT JOIN #tmpKeysEmp
    ON #tmpKeysEmp.idEor_Employee = taxes.idEor_Employee
    AND #tmpKeysEmp.idPay_Sheet = taxes.idPay_Sheet
  --   AND #tmpKeysEmp.is_negative = taxes.is_negative
    GROUP BY #tmpKeysEmp.ideor,
  taxes.country,
  taxes.state,
  CASE WHEN @pAggregateBy = 'Corp'
  	THEN ''
  ELSE #tmpKeysEmp.employee_type  END,
  CASE WHEN @pAggregateBy = 'Employee' THEN #tmpKeysEmp.SSN
    WHEN @pAggregateBy = 'Employee with Check' THEN #tmpKeysEmp.SSN
    WHEN @pAggregateBy = 'Corp' THEN #tmpKeysEmp.eor_name
    WHEN @pAggregateBy = 'Employee Type' THEN #tmpKeysEmp.employee_type
  ELSE #tmpKeysEmp.SSN
    END
      -- taxes.state,
    -- @SWGV_username,
   
    --, @SWGV_reportTitle
  */
      -- 2015-07-03
      /*
      IF EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'zzz_tResultAggNoJoin' AND TABLE_TYPE = 'BASE TABLE')
       BEGIN
      	DROP TABLE zzz_tResultAggNoJoin;
      END
          SELECT 
      		taxes.ideor,
      		-1 AS idPay_Sheet,
      		-1 as idEor_Employee,
      		COALESCE(taxes.country,'US') AS country,
      		MAX(taxes.pay_year_month) AS pay_year_month,
      		taxes.state,
      		taxes.state AS tax_state_header,
      		MAX(t1_hdr) AS t1_hdr,
      		SUM(t1_gross) as t1_gross,
      		SUM(t1_taxable) AS t1_taxable,
      		SUM(t1_tax) as t1_tax,
      		MAX(t2_hdr) AS t2_hdr,
      		SUM(t2_gross) as t2_gross,
      		SUM(t2_taxable) as t2_taxable,
      		SUM(t2_tax) as t2_tax,
      		MAX(t3_hdr) AS t3_hdr,
      		SUM(t3_gross) as t3_gross,
      		SUM(t3_taxable) as t3_taxable,
      		SUM(t3_tax) as t3_tax,
      		MAX(t4_hdr) AS t4_hdr,
      		SUM(t4_gross) as t4_gross,
      		SUM(t4_taxable) as t4_taxable,
      		SUM(t4_tax) as t4_tax,
      		MAX(t5_hdr) AS t5_hdr,
      		SUM(t5_gross) as t5_gross,
      		SUM(t5_taxable) as t5_taxable,
      		SUM(t5_tax) as t5_tax,
      		MAX(t6_hdr) AS t6_hdr,
      		SUM(t6_gross) as t6_gross,
      		SUM(t6_taxable) as t6_taxable,
      		SUM(t6_tax) as t6_tax,
      		MAX(t7_hdr) AS t7_hdr,
      		SUM(t7_gross) as t7_gross,
      		SUM(t7_taxable) as t7_taxable,
      		SUM(t7_tax) as t7_tax,
      		MAX(t8_hdr) AS t8_hdr,
      		SUM(t8_gross) as t8_gross,
      		SUM(t8_taxable) as t8_taxable,
      		SUM(t8_tax) as t8_tax,
      		MAX(t9_hdr) AS t9_hdr,
      		SUM(t9_gross) as t9_gross,
      		SUM(t9_taxable) as t9_taxable,
      		SUM(t9_tax) as t9_tax,
      		MAX(t10_hdr) AS t10_hdr,
      		SUM(t10_gross) as t10_gross,
      		SUM(t10_taxable) as t10_taxable,
      		SUM(t10_tax) as t10_tax,
      		@SWGV_username AS AM_cReportUser
      	into zzz_tResultAggNoJoin
         FROM #tmpTaxSum taxes
         where ISNULL(idEor_Employee, 0) > 0
         GROUP BY taxes.ideor,
      	taxes.country,
      	taxes.state;
      */
      UPDATE #treport
      SET    address1 = taddr.addr_line_1,
             address2 = taddr.addr_line_2,
             city = taddr.city,
             state = taddr.state,
             zip = taddr.zip
      FROM   #treport
             LEFT JOIN [CapsPay].Eo_Eor_Employee_Address taddr ON #treport.idEor_Employee = taddr.eor_employee_id
      WHERE  taddr.effective_date = (SELECT MAX(effective_date)
                                     FROM   [CapsPay].Eo_Eor_Employee_Address
                                     WHERE  eor_employee_id = #treport.idEor_Employee
                                            AND effective_date <= GETDATE()
                                            AND addr_type = 'P'
                                            AND is_deleted = 0)

      --  -----------------------------------
      --  add in payments	(02-paydtl)
      --  -----------------------------------
      INSERT #treport
             (ideor,
              country,
              tax_state,
              tax_state_header,
              employee_type,
              crectype,
              tax_year_month,
              pmt_year_month,
              liability_date,
              payment_comment,
              check_number,
              check_date,
              t1_hdr,
              t1_gross,
              t1_taxable,
              t1_tax,
              t2_hdr,
              t2_gross,
              t2_taxable,
              t2_tax,
              t3_hdr,
              t3_gross,
              t3_taxable,
              t3_tax,
              t4_hdr,
              t4_gross,
              t4_taxable,
              t4_tax,
              t5_hdr,
              t5_gross,
              t5_taxable,
              t5_tax,
              t6_hdr,
              t6_gross,
              t6_taxable,
              t6_tax,
              t7_hdr,
              t7_gross,
              t7_taxable,
              t7_tax,
              t8_hdr,
              t8_gross,
              t8_taxable,
              t8_tax,
              t9_hdr,
              t9_gross,
              t9_taxable,
              t9_tax,
              t10_hdr,
              t10_gross,
              t10_taxable,
              t10_tax,
              am_creportuser,
              am_ccompany,
              am_ctitle,
              paramstr)
      SELECT     taxes.ideor,
                 taxes.country,
                 taxes.state,
                 taxes.state AS tax_state_header,
                 'ZZ' AS employee_type,
                 '02-paydtl' AS crectype,
                 taxes.tax_year_month,
                 taxes.pmt_year_month,
                 taxes.liability_date,
                 taxes.payment_comment,
                 taxes.check_number,
                 taxes.check_date,
                 MAX(t1_hdr) AS t1_hdr,
                 SUM(t1_gross),
                 SUM(t1_taxable),
                 SUM(t1_tax),
                 MAX(t2_hdr) AS t2_hdr,
                 SUM(t2_gross),
                 SUM(t2_taxable),
                 SUM(t2_tax),
                 MAX(t3_hdr) AS t3_hdr,
                 SUM(t3_gross),
                 SUM(t3_taxable),
                 SUM(t3_tax),
                 MAX(t4_hdr) AS t4_hdr,
                 SUM(t4_gross),
                 SUM(t4_taxable),
                 SUM(t4_tax),
                 MAX(t5_hdr) AS t5_hdr,
                 SUM(t5_gross),
                 SUM(t5_taxable),
                 SUM(t5_tax),
                 MAX(t6_hdr) AS t6_hdr,
                 SUM(t6_gross),
                 SUM(t6_taxable),
                 SUM(t6_tax),
                 MAX(t7_hdr) AS t7_hdr,
                 SUM(t7_gross),
                 SUM(t7_taxable),
                 SUM(t7_tax),
                 MAX(t8_hdr) AS t8_hdr,
                 SUM(t8_gross),
                 SUM(t8_taxable),
                 SUM(t8_tax),
                 MAX(t9_hdr) AS t9_hdr,
                 SUM(t9_gross),
                 SUM(t9_taxable),
                 SUM(t9_tax),
                 MAX(t10_hdr) AS t10_hdr,
                 SUM(t10_gross),
                 SUM(t10_taxable),
                 SUM(t10_tax),
                 @Swgv_Username AS AM_cReportUser,
                 eor.corp_name AS AM_cCompany,
                 @Swgv_Reporttitle AS AM_cTitle,
                 CASE
                   WHEN @pPrintParams = 1 THEN
                     @Swgv_Paramstr
                   ELSE
                     ''
                 END
      FROM       #tmptaxsum taxes
      INNER JOIN [CapsPay].Aa_Eor eor ON taxes.ideor = eor.eor_id
                                         AND eor.is_deleted = 0
      WHERE      idPay_Sheet = 0
      GROUP      BY
        taxes.ideor,
        taxes.country,
        taxes.state,
        taxes.tax_year_month,
        taxes.pmt_year_month,
        taxes.liability_date,
        taxes.payment_comment,
        taxes.check_number,
        taxes.check_date,-- @SWGV_username,
        eor.corp_name -- ,@SWGV_reportTitle
      ;

      -- ORDER BY NULL
      -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
      --	
      --	payment totals ("02-paytot")
      --	
      /*
         SELECT
         taxes.ideor,
          LEFT(taxes.country, 20) AS country,
          LEFT(taxes.state, 2) AS state,
      	LEFT(taxes.state, 50)  AS tax_state_header,
          'ZZ' AS employee_type,
      	'02-paytot' AS crectype,
          MAX(t1_hdr) AS t1_hdr,
          SUM(t1_gross),
          SUM(t1_taxable),
          SUM(t1_tax),
          MAX(t2_hdr) AS t2_hdr,
          SUM(t2_gross),
          SUM(t2_taxable),
          SUM(t2_tax),
          MAX(t3_hdr) AS t3_hdr,
          SUM(t3_gross),
          SUM(t3_taxable),
          SUM(t3_tax),
          MAX(t4_hdr) AS t4_hdr,
          SUM(t4_gross),
          SUM(t4_taxable),
          SUM(t4_tax),
          MAX(t5_hdr) AS t5_hdr,
          SUM(t5_gross),
          SUM(t5_taxable),
          SUM(t5_tax),
          MAX(t6_hdr) AS t6_hdr,
          SUM(t6_gross),
          SUM(t6_taxable),
          SUM(t6_tax),
          MAX(t7_hdr) AS t7_hdr,
          SUM(t7_gross),
          SUM(t7_taxable),
          SUM(t7_tax),
          MAX(t8_hdr) AS t8_hdr,
          SUM(t8_gross),
          SUM(t8_taxable),
          SUM(t8_tax),
          MAX(t9_hdr) AS t9_hdr,
          SUM(t9_gross),
          SUM(t9_taxable),
          SUM(t9_tax),
          MAX(t10_hdr) AS t10_hdr,
          SUM(t10_gross),
          SUM(t10_taxable),
          SUM(t10_tax),
          LEFT(@SWGV_username, 50) AS AM_cReportUser,
          LEFT(eor.corp_name, 50) AS AM_cCompany,
          LEFT(@SWGV_reportTitle, 50) AS AM_cTitle,
          CASE WHEN @pPrintParams = 1 THEN LEFT(@SWGV_paramStr, 255) ELSE '' END
         FROM #tmpTaxSum taxes
         INNER JOIN aa_eor eor
         ON taxes.ideor = eor.ideor
         AND eor.Is_Deleted = 0
         WHERE idPay_Sheet = 0
         GROUP BY taxes.ideor,
         taxes.country,
         taxes.state,
         -- @SWGV_username,
         eor.corp_name
         -- , @SWGV_reportTitle
         ;
      */
      INSERT #treport
             (ideor,
              country,
              tax_state,
              tax_state_header,
              employee_type,
              crectype,
              t1_hdr,
              t1_gross,
              t1_taxable,
              t1_tax,
              t2_hdr,
              t2_gross,
              t2_taxable,
              t2_tax,
              t3_hdr,
              t3_gross,
              t3_taxable,
              t3_tax,
              t4_hdr,
              t4_gross,
              t4_taxable,
              t4_tax,
              t5_hdr,
              t5_gross,
              t5_taxable,
              t5_tax,
              t6_hdr,
              t6_gross,
              t6_taxable,
              t6_tax,
              t7_hdr,
              t7_gross,
              t7_taxable,
              t7_tax,
              t8_hdr,
              t8_gross,
              t8_taxable,
              t8_tax,
              t9_hdr,
              t9_gross,
              t9_taxable,
              t9_tax,
              t10_hdr,
              t10_gross,
              t10_taxable,
              t10_tax,
              am_creportuser,
              am_ccompany,
              am_ctitle,
              paramstr)
      SELECT     taxes.ideor,
                 LEFT(taxes.country, 20) AS country,
                 LEFT(taxes.state, 2) AS state,
                 LEFT(taxes.state, 50) AS tax_state_header,
                 'ZZ' AS employee_type,
                 '02-paytot' AS crectype,
                 MAX(t1_hdr) AS t1_hdr,
                 SUM(t1_gross),
                 SUM(t1_taxable),
                 SUM(t1_tax),
                 MAX(t2_hdr) AS t2_hdr,
                 SUM(t2_gross),
                 SUM(t2_taxable),
                 SUM(t2_tax),
                 MAX(t3_hdr) AS t3_hdr,
                 SUM(t3_gross),
                 SUM(t3_taxable),
                 SUM(t3_tax),
                 MAX(t4_hdr) AS t4_hdr,
                 SUM(t4_gross),
                 SUM(t4_taxable),
                 SUM(t4_tax),
                 MAX(t5_hdr) AS t5_hdr,
                 SUM(t5_gross),
                 SUM(t5_taxable),
                 SUM(t5_tax),
                 MAX(t6_hdr) AS t6_hdr,
                 SUM(t6_gross),
                 SUM(t6_taxable),
                 SUM(t6_tax),
                 MAX(t7_hdr) AS t7_hdr,
                 SUM(t7_gross),
                 SUM(t7_taxable),
                 SUM(t7_tax),
                 MAX(t8_hdr) AS t8_hdr,
                 SUM(t8_gross),
                 SUM(t8_taxable),
                 SUM(t8_tax),
                 MAX(t9_hdr) AS t9_hdr,
                 SUM(t9_gross),
                 SUM(t9_taxable),
                 SUM(t9_tax),
                 MAX(t10_hdr) AS t10_hdr,
                 SUM(t10_gross),
                 SUM(t10_taxable),
                 SUM(t10_tax),
                 LEFT(@Swgv_Username, 50) AS AM_cReportUser,
                 LEFT(eor.corp_name, 50) AS AM_cCompany,
                 LEFT(@Swgv_Reporttitle, 50) AS AM_cTitle,
                 CASE
                   WHEN @pPrintParams = 1 THEN
                     LEFT(@Swgv_Paramstr, 255)
                   ELSE
                     ''
                 END
      FROM       #tmptaxsum taxes
      INNER JOIN [CapsPay].Aa_Eor eor ON taxes.ideor = eor.eor_id
                                         AND eor.is_deleted = 0
      WHERE      idPay_Sheet = 0
      GROUP      BY
        taxes.ideor,
        taxes.country,
        taxes.state,
        -- @SWGV_username,
        eor.corp_name
      -- , @SWGV_reportTitle
      ;

      --   SELECT * FROM #tmpTaxSum;
      -- ORDER BY NULL
      -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
      /* ************************************************************************
         2015-04-20: add daily tax liability amounts to the results if requested 
       * ************************************************************************ */
      ALTER TABLE #treport
        ADD l_flags VARCHAR(50), l_ideor INT, l_description VARCHAR(100), idTax_Type INT, tax_type VARCHAR(40), is_employee_tax INT, l_country VARCHAR(20), l_state VARCHAR(20), l_amount_calculated_on
        DECIMAL(18, 2), l_taxable DECIMAL (18, 2), l_amount DECIMAL (18, 2), last_sort VARCHAR(20), l_pay_date DATETIME;

      IF isnull(@pShowTaxLiability, 0) = 1
        BEGIN
            SELECT ideor,
                   pay_date,
                   corp_name,
                   description,
                   Tax_Type_Id as idTax_Type,
                   tax_type,
                   is_employee_tax,
                   country,
                   state,
                   SUM(amount_calculated_on) Amount_Calculated_On,
                   SUM(taxable) taxable,
                   SUM(amount) amount
            INTO   #tmp_liabilities
            FROM   (SELECT ig.eor_id as ideor,
                           ig.pay_date,
                           tt.description,
                           tax.tax_type_id,
                           tax.tax_type,
                           tax.is_employee_tax,
                           tax.country,
                           tax.state,
                           tax.amount_calculated_on,
                           tax.taxable_amount taxable,
                           tax.amount,
                           eor.corp_name
                    FROM   #tmpkeysps k
                    JOIN   [CapsPay].Ps_Pay_Sheet ps ON k.idPay_Sheet = ps.pay_sheet_id
                                                        AND ps.is_deleted = 0
                    JOIN   [CapsPay].Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                            AND ig.is_deleted = 0
				    JOIN   [CapsPay].tc_timecard_header tch on ps.pay_sheet_id = tch.pay_sheet_id
							AND tch.Is_Deleted = 0
                    JOIN   [CapsPay].Ps_Eor_Tax tax ON tch.timecard_header_id = tax.timecard_header_id
                                                       AND tax.is_deleted = 0
                    JOIN   [CapsPay].Pr_Tax_Type tt ON tax.tax_type_id = tt.tax_type_id
                                                       AND tt.is_deleted = 0
                                                       AND tt.is_state = 1
                    JOIN   [CapsPay].Aa_Eor eor ON ig.eor_id = eor.eor_id
                                                   AND eor.is_deleted = 0) det
            GROUP  BY
              ideor,
              corp_name,
              pay_date,
              description,
              tax_type_id,
              tax_type,
              is_employee_tax,
              country,
              state;

            -- SELECT * FROM #tmp_liabilities;
            INSERT INTO #treport
                        (crectype,
                         ideor,
                         l_ideor,
                         l_pay_date,
                         l_description,
                         idTax_Type,
                         tax_type,
                         is_employee_tax,
                         l_country,
                         l_state,
                         l_amount_calculated_on,
                         l_taxable,
                         l_amount,
                         employee_type,
                         country,
                         check_number,
                         check_date,-- tax_state, tax_state_header, 
                         am_ccompany,
                         last_sort,
                         l_flags)
            SELECT 'ZZ-liabdet',
                   ideor,
                   ideor,
                   pay_date,
                   description,
                   idTax_Type,
                   tax_type,
                   is_employee_tax,
                   country,
                   state,
                   amount_calculated_on,
                   taxable,
                   amount,
                   'ZZZZ',
                   country,
                   'LIABILITY',
                   pay_date,
                   -- state,
                   -- state,
                   corp_name,
                   'ZZZZZ',
                   CONVERT(VARCHAR(40), REPLICATE(N'Y', 40))
            FROM   #tmp_liabilities;
        END

  /* ************************************************************************
     2015-04-20: add daily tax liability amounts to the results if requested 
   * ************************************************************************ */
  /*
  IF EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'zzz_rp_state_tax_deposit' AND TABLE_TYPE = 'BASE TABLE')
  DROP TABLE zzz_rp_state_tax_deposit;
   SELECT * FROM zzz_rp_state_tax_deposit;
   SELECT 
  	t1_hdr,
  	SUM(t1_gross) t1_gross,
  	SUM(t1_taxable) t1_taxable,
  	SUM(t1_tax) t1_tax
  FROM zzz_rp_state_tax_deposit WHERE tax_state = 'AZ' AND crectype = '01-chkdtl'
  GROUP BY t1_hdr
  UNION
   SELECT 
  	t2_hdr,
  	SUM(t2_gross) t2_gross,
  	SUM(t2_taxable) t2_taxable,
  	SUM(t2_tax) t2_tax
  FROM zzz_rp_state_tax_deposit WHERE tax_state = 'AZ' AND crectype = '01-chkdtl'
  GROUP BY t2_hdr
  UNION
   SELECT 
  	t3_hdr,
  	SUM(t3_gross) t3_gross,
  	SUM(t3_taxable) t3_taxable,
  	SUM(t3_tax) t3_tax
  FROM zzz_rp_state_tax_deposit WHERE tax_state = 'AZ' AND crectype = '01-chkdtl'
  GROUP BY t3_hdr;
  
  */
  /*
      SELECT ideor, -- BIGINT,
        idEor_Employee, --  BIGINT,
        crectype, --  VARCHAR(10),
        employee_type, --  VARCHAR(5),
        idPay_Sheet, --  BIGINT,
        country, --  VARCHAR(20),
        pay_year_month, --  INT,
        client_name, --  VARCHAR(75),
        project_name, --  VARCHAR(75),
        fed_id, --  VARCHAR(20),
        corp_name, --  VARCHAR(100),
        SSN, --  VARCHAR(15),
        SSN_masked, --  VARCHAR(15),
        payee, --  VARCHAR(75),
        birth_date, --  DATE,
        address1, --  VARCHAR(50),
        address2, --  VARCHAR(50),
        city, --  VARCHAR(50),
        state, --  VARCHAR(2),
        zip, --  VARCHAR(10),
        phone1, --  VARCHAR(20),
        check_number, --  VARCHAR(20),
        check_date AS check_date, --  DATETIME,
        check_status, --  CHAR(1),
        is_void, --  SMALLINT,
        is_negative, --  SMALLINT,
        is_adjustment, --  SMALLINT,
        tax_state, --  CHAR(2),
        tax_state_header, --  VARCHAR(50),
        cbankno, --  VARCHAR(20),
        t1_hdr, --  VARCHAR(50),
        t1_gross, --  DECIMAL(20,2),
        t1_taxable, --  DECIMAL(20,2),
        t1_tax, --  DECIMAL(20,2),
        t2_hdr, --  VARCHAR(50),
        t2_gross, --  DECIMAL(20,2),
        t2_taxable, --  DECIMAL(20,2),
        t2_tax, --  DECIMAL(20,2),
        t3_hdr, --  VARCHAR(50),
        t3_gross, --  DECIMAL(20,2),
        t3_taxable, --  DECIMAL(20,2),
        t3_tax, --  DECIMAL(20,2),
        t4_hdr, --  VARCHAR(50),
        t4_gross, --  DECIMAL(20,2),
        t4_taxable, --  DECIMAL(20,2),
        t4_tax, --  DECIMAL(20,2),
        t5_hdr, --  VARCHAR(50),
        t5_gross, --  DECIMAL(20,2),
        t5_taxable, --  DECIMAL(20,2),
        t5_tax, --  DECIMAL(20,2),
        t6_hdr, --  VARCHAR(50),
        t6_gross, --  DECIMAL(20,2),
        t6_taxable, --  DECIMAL(20,2),
        t6_tax, --  DECIMAL(20,2),
        t7_hdr, --  VARCHAR(50),
        t7_gross, --  DECIMAL(20,2),
        t7_taxable, --  DECIMAL(20,2),
        t7_tax, --  DECIMAL(20,2),
        t8_hdr, --  VARCHAR(50),
        t8_gross, --  DECIMAL(20,2),
        t8_taxable, --  DECIMAL(20,2),
        t8_tax, --  DECIMAL(20,2),
        t9_hdr, --  VARCHAR(50),
        t9_gross, --  DECIMAL(20,2),
        t9_taxable, --  DECIMAL(20,2),
        t9_tax, --  DECIMAL(20,2),
        t10_hdr, --  VARCHAR(50),
        t10_gross, --  DECIMAL(20,2),
        t10_taxable, --  DECIMAL(20,2),
        t10_tax, --  DECIMAL(20,2),
  -- tax payment related
        tax_year_month, --  INT,
        pmt_year_month, --  INT,
        liability_date AS liability_date, --  DATETIME,
        payment_comment, --  VARCHAR(255),
  -- additional columns for AM variables
        AM_cReportUser, --  VARCHAR(50),
        AM_cCompany, --  VARCHAR(50),
        AM_cTitle, --  VARCHAR(50),
        paramStr, --  VARCHAR(255)
  	  l_ideor, -- BIGINT, 
  	l_pay_date AS l_pay_date, -- DATETIME, 
  	l_description, -- VARCHAR(100), 
  	idTax_Type, -- BIGINT, 
  	tax_type, -- VARCHAR(40), 
  	is_employee_tax, -- INT, 
  	l_country, -- VARCHAR(20), 
  	l_state, -- VARCHAR(20), 
  	l_Amount_Calculated_On, -- DECIMAL(18, 2), 
  	l_taxable, -- DECIMAL (18, 2), 
  	l_amount, -- DECIMAL (18, 2),
  	last_sort -- VARCHAR(20)
     INTO zzz_rp_state_tax_deposit
     FROM #treport
     ORDER BY country,AM_cCompany,tax_state,tax_state_header,CASE employee_type WHEN 'W2' THEN 1 ELSE 2 END,
     employee_type,crectype,CASE WHEN @pShowAdjustment = 2
     THEN idPay_Sheet
     ELSE 0  END,
     CASE WHEN @pAggregateBy = 'Check' THEN check_number
     ELSE SSN
     END
  */
      --
      --	final, sorted resultset
      --
      SELECT ideor,-- BIGINT,
             idEor_Employee,--  BIGINT,
             crectype,--  VARCHAR(10),
             employee_type,--  VARCHAR(5),
             idPay_Sheet,--  BIGINT,
             country,--  VARCHAR(20),
             pay_year_month,--  INT,
             client_name,--  VARCHAR(75),
             project_name,--  VARCHAR(75),
             fed_id,--  VARCHAR(20),
             corp_name,--  VARCHAR(100),
             ssn,--  VARCHAR(15),
             ssn_masked,--  VARCHAR(15),
             payee,--  VARCHAR(75),
             birth_date,--  DATE,
             address1,--  VARCHAR(50),
             address2,--  VARCHAR(50),
             city,--  VARCHAR(50),
             state,--  VARCHAR(2),
             zip,--  VARCHAR(10),
             phone1,--  VARCHAR(20),
             check_number,--  VARCHAR(20),
             check_date AS check_date,--  DATETIME,
             check_status,--  CHAR(1),
             is_void,--  SMALLINT,
             is_negative,--  SMALLINT,
             is_adjustment,--  SMALLINT,
             tax_state,--  CHAR(2),
             tax_state_header,--  VARCHAR(50),
             cbankno,--  VARCHAR(20),
             t1_hdr,--  VARCHAR(50),
             t1_gross,--  DECIMAL(20,2),
             t1_taxable,--  DECIMAL(20,2),
             t1_tax,--  DECIMAL(20,2),
             t2_hdr,--  VARCHAR(50),
             t2_gross,--  DECIMAL(20,2),
             t2_taxable,--  DECIMAL(20,2),
             t2_tax,--  DECIMAL(20,2),
             t3_hdr,--  VARCHAR(50),
             t3_gross,--  DECIMAL(20,2),
             t3_taxable,--  DECIMAL(20,2),
             t3_tax,--  DECIMAL(20,2),
             t4_hdr,--  VARCHAR(50),
             t4_gross,--  DECIMAL(20,2),
             t4_taxable,--  DECIMAL(20,2),
             t4_tax,--  DECIMAL(20,2),
             t5_hdr,--  VARCHAR(50),
             t5_gross,--  DECIMAL(20,2),
             t5_taxable,--  DECIMAL(20,2),
             t5_tax,--  DECIMAL(20,2),
             t6_hdr,--  VARCHAR(50),
             t6_gross,--  DECIMAL(20,2),
             t6_taxable,--  DECIMAL(20,2),
             t6_tax,--  DECIMAL(20,2),
             t7_hdr,--  VARCHAR(50),
             t7_gross,--  DECIMAL(20,2),
             t7_taxable,--  DECIMAL(20,2),
             t7_tax,--  DECIMAL(20,2),
             t8_hdr,--  VARCHAR(50),
             t8_gross,--  DECIMAL(20,2),
             t8_taxable,--  DECIMAL(20,2),
             t8_tax,--  DECIMAL(20,2),
             t9_hdr,--  VARCHAR(50),
             t9_gross,--  DECIMAL(20,2),
             t9_taxable,--  DECIMAL(20,2),
             t9_tax,--  DECIMAL(20,2),
             t10_hdr,--  VARCHAR(50),
             t10_gross,--  DECIMAL(20,2),
             t10_taxable,--  DECIMAL(20,2),
             t10_tax,--  DECIMAL(20,2),
             -- tax payment related
             tax_year_month,--  INT,
             pmt_year_month,--  INT,
             liability_date AS liability_date,--  DATETIME,
             payment_comment,--  VARCHAR(255),
             -- additional columns for AM variables
             am_creportuser,--  VARCHAR(50),
             am_ccompany,--  VARCHAR(50),
             am_ctitle,--  VARCHAR(50),
             paramstr,--  VARCHAR(255)
             l_flags,
             l_description,-- VARCHAR(100), 
             tax_type,-- VARCHAR(40), 
             l_country,-- VARCHAR(20), 
             l_state,-- VARCHAR(20), 
             l_amount_calculated_on,-- DECIMAL(18, 2), 
             l_taxable,-- DECIMAL (18, 2), 
             l_amount,-- DECIMAL (18, 2),
             last_sort,-- VARCHAR(20)
             is_employee_tax,-- INT, 
             idTax_Type,-- BIGINT, 
             l_ideor,-- BIGINT, 
             l_pay_date -- DATETIME, 
      FROM   #treport
      ORDER  BY
        country,
        am_ccompany,
        tax_state,
        tax_state_header,
        CASE employee_type
          WHEN 'W2' THEN
            1
          ELSE
            2
        END,
        employee_type,
        crectype,
        CASE
          WHEN @pShowAdjustment = 2 THEN
            idPay_Sheet
          ELSE
            0
        END,
        CASE
          WHEN @pAggregateBy = 'Check' THEN
            check_number
          ELSE
            ssn
        END

  /*,
  CASE WHEN @pAggregateBy = 'Employee' OR @pAggregateBy = 'Employee with Check' THEN check_date
  ELSE check_number
  END,
  check_number,check_date,is_negative DESC,
  t1_gross
  */
  /*
   IF EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'zzz_tReport' AND TABLE_TYPE = 'BASE TABLE')
  DROP TABLE zzz_tReport;
  SELECT * INTO zzz_tReport from #treport;
  */
      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables
      IF OBJECT_ID('tempdb.#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb.#tmpKeysPS') IS NOT NULL
        DROP TABLE #tmpkeysps

      IF OBJECT_ID('tempdb.#tmpTax') IS NOT NULL
        DROP TABLE #tmptax

      IF OBJECT_ID('tempdb.#payment') IS NOT NULL
        DROP TABLE #payment

      IF OBJECT_ID('tempdb.#tmpTaxCol') IS NOT NULL
        DROP TABLE #tmptaxcol

      IF OBJECT_ID('tempdb.#tmpTaxCol2') IS NOT NULL
        DROP TABLE #tmptaxcol2

      IF OBJECT_ID('tempdb.#tmpSum') IS NOT NULL
        DROP TABLE #tmpsum

      IF OBJECT_ID('tempdb.#tmpTaxSum') IS NOT NULL
        DROP TABLE #tmptaxsum

      IF OBJECT_ID('tempdb.#tmpTaxSum2') IS NOT NULL
        DROP TABLE #tmptaxsum2

      IF OBJECT_ID('tempdb.#treport') IS NOT NULL
        DROP TABLE #treport

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

  ----------------------------------------------------------------------------------------------------
  END

Go

GRANT EXECUTE ON [CapsPay].[rp_state_tax_deposit] TO [db_executor]

Go 
