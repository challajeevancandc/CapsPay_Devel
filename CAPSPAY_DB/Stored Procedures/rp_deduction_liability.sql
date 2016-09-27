SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[rp_deduction_liability] @Pcorp                    VARCHAR(50),
                                                    @Pradiobutton             VARCHAR(50),-- All, Regular, Garnishment, Trust
                                                    @Pdeductioncoderange_From VARCHAR(50),
                                                    @Pdeductioncoderange_To   VARCHAR(50),-- Dummy
                                                    @Pvendor_From             VARCHAR(50),
                                                    @Pvendor_To               VARCHAR(50),-- Dummy
                                                    @Pclient_From             VARCHAR(50),
                                                    @Pclient_To               VARCHAR(50),-- Dummy
                                                    @Pproject_From            VARCHAR(50),
                                                    @Pproject_To              VARCHAR(50),-- Dummy
                                                    @Pssn_From                VARCHAR(50),
                                                    @Pssn_To                  VARCHAR(50),
                                                    @Pcheckdate_From          VARCHAR(50),
                                                    @Pcheckdate_To            VARCHAR(50),
                                                    @Pquarter                 CHAR(1),
                                                    @Pyear                    CHAR(4),
                                                    @Paggregateby             VARCHAR(50),-- Deduction, Vendor
                                                    @Pshowadjustment          SMALLINT,-- 0 - exclude, 1 - include (default), 2 - adjustments only
                                                    @Pprintparams             SMALLINT,
                                                    @Peor                     BIGINT,
                                                    @Puserid                  BIGINT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @Swgv_Pay_Period_Q VARCHAR(8000)
      DECLARE @Swgv_P_Year VARCHAR(8000)
      DECLARE @Swgv_P_Quarter VARCHAR(8000)
      DECLARE @Swgv_P_Ded_Type VARCHAR(8000)
      DECLARE @Swgv_Paramstr VARCHAR(MAX)
      DECLARE @Sql NVARCHAR(MAX);

      IF ISNULL(CONVERT(VARCHAR, @Peor), '') = '' -- running from CR, not Application
        BEGIN
            SET @Pcorp = '57' -- set to 57 when finished Dev - used for faster 'Database Verify'    
            SET @Pradiobutton = NULL
            SET @Pdeductioncoderange_From = NULL
            SET @Pvendor_From = NULL
            SET @Pclient_From = NULL
            SET @Pproject_From = NULL
            SET @Pssn_From = NULL
            SET @Pssn_To = NULL
            SET @Pcheckdate_From = '2013-07-01'
            SET @Pcheckdate_To = '2013-07-18'
            SET @Pquarter = NULL
            SET @Pyear = NULL
            SET @Paggregateby = 'Deduction'
            SET @Pshowadjustment = 1 -- 0 - exclude, 1 - include (default), 2 - adjustments only
            SET @Pprintparams = 1
            SET @Peor = '1'
            SET @Puserid = 8
        END

	   IF @Pssn_To IS NULL SET @Pssn_To = @Pssn_From;

  /* EXEC CapsPay.rp_deduction_liability
  1, -- P_Corp_Id = 0, -- smallint
  'All', -- P_Radio_Button = '', -- varchar(50)
  NULL, -- P_Deduction_Code_Range_From = '', -- varchar(max)
  NULL, -- P_Deduction_Code_Range_To = '', -- varchar(50)
  NULL, -- P_Vendor_From = '', -- varchar(max)
  NULL, -- P_Vendor_To = '', -- varchar(50)
  NULL, -- P_Client_From = '', -- varchar(max)
  NULL, -- P_Client_To = '', -- varchar(50)
  NULL, -- P_Project_From = '', -- varchar(max)
  NULL, -- P_Project_To = '', -- varchar(50)
  NULL, -- P_Ssn_From = '', -- varchar(50)
  NULL, -- P_Ssn_To = '', -- varchar(50)
  '5/26/16', -- P_Check_Date_From = '2016-09-12 12:25:50', -- date
  '5/26/16', -- P_Check_Date_To = '2016-09-12 12:25:50', -- date
  1, -- P_Quarter = '', -- char(1)
  2016, -- P_Year = '', -- char(4)
  'Deduction', -- P_Aggregate_By = '', -- varchar(50)
  1, -- P_Is_Show_Adjustment = 0, -- smallint
  1, -- P_Is_Print_Params = 0, -- smallint
  1, -- P_Eor_Id = 0, -- smallint
  6737 -- P_User_Id = 0 -- int*/
      --  -----------------------------------
      --  check for valid parameters/set defaults
      --  -----------------------------------
      --  if year is null and quarter is set, set to current year
      CREATE TABLE #tmp_deduction_code
        (
           deduction_code_id INT
        );

      SET @Sql = 'INSERT INTO #tmp_deduction_code Select '
                 + REPLACE(@Pdeductioncoderange_From, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      --==================================
      CREATE TABLE #tmp_vendor
        (
           vendor_id INT
        );

      SET @Sql = 'INSERT INTO #tmp_vendor Select '
                 + REPLACE(@Pvendor_From, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      --==================================
      CREATE TABLE #tmp_client_id
        (
           client_id BIGINT
        );

      SET @Sql = 'INSERT INTO #tmp_client_id Select '
                 + REPLACE(@Pclient_From, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      --==================================
      CREATE TABLE #tmp_project_id
        (
           project_id INT
        );

      SET @Sql = 'INSERT INTO #tmp_project_id Select '
                 + REPLACE(@Pproject_From, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      IF @Pquarter IS NOT NULL
         AND @Pyear IS NULL
        SET @Pyear = YEAR(GETDATE())

      --  check quarter and year, and pay_period_q
      IF @Pquarter = '5'
        SET @Pquarter = NULL

      SET @Swgv_Pay_Period_Q = NULL

      IF ISNULL(@Pquarter, '') != ''
        SET @Swgv_Pay_Period_Q = @Swgv_P_Year
                                 + RIGHT(REPLICATE('0', 2) + LEFT(CAST(@Swgv_P_Quarter AS CHAR(2)), 2), 2)

      IF @Paggregateby IS NULL
        SET @Paggregateby = 'Deduction'

      IF @Pshowadjustment IS NULL
        SET @Pshowadjustment = 1 -- include
      SET @Swgv_P_Ded_Type = @Pradiobutton

      IF @Pradiobutton IS NULL
        SET @Swgv_P_Ded_Type = 'All'

      --  -----------------------------------
      --  Parameter/criteria string
      --  -----------------------------------
      SET @Swgv_Paramstr = ''

      IF @Pcorp IS NOT NULL
        SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Corp: ', (SELECT corp_name
                                                               FROM   Capspay.Aa_Eor
                                                               WHERE  eor_id = @Pcorp), ';    ')

      IF @Pradiobutton IS NOT NULL
        SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Deduction Type(s): ', @Pradiobutton, ';    ')

      IF @Pdeductioncoderange_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Deduction Code: ', (SELECT DISTINCT
                                                                                    STUFF((SELECT DISTINCT
                                                                                                  CONCAT(';', pdr.deduction_type)
                                                                                           FROM   Capspay.Pr_Deduction_Type pdr
                                                                                           JOIN   #tmp_deduction_code tdc ON tdc.deduction_code_id = pdr.deduction_type_id
                                                                                           ORDER  BY
                                                                                            CONCAT(';', pdr.deduction_type)
                                                                                           FOR XML PATH ('')), 1, 1, '') AS deduction_code), ';    ')
        END

      IF @Pvendor_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Vendor: ', (SELECT DISTINCT
                                                                            STUFF((SELECT DISTINCT
                                                                                          CONCAT(';', pvr.am_vendor_no)
                                                                                   FROM   Capspay.Pr_Vendor pvr
                                                                                   JOIN   #tmp_vendor tv ON tv.vendor_id = pvr.pr_vendor_id
                                                                                   ORDER  BY
                                                                                    CONCAT(';', pvr.am_vendor_no)
                                                                                   FOR XML PATH ('')), 1, 1, '') AS vendor), ';    ')
        END

      IF @Pclient_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Client: ', (SELECT STUFF((SELECT DISTINCT
                                                                                          CONCAT(';', icl.am_customer_num)
                                                                                   FROM   Capspay.Cl_Client icl
                                                                                   JOIN   #tmp_client_id tc ON tc.client_id = icl.client_id
                                                                                   ORDER  BY
                                                                                    CONCAT(';', icl.am_customer_num)
                                                                                   FOR XML PATH ('')), 1, 1, '') AS Client_name), ';    ')
        END

      IF @Pproject_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Project: ', (SELECT DISTINCT
                                                                             STUFF((SELECT DISTINCT
                                                                                           CONCAT(';', icl.proj_name)
                                                                                    FROM   Capspay.Cl_Project icl
                                                                                    JOIN   #tmp_project_id tp ON tp.project_id = icl.project_id
                                                                                    ORDER  BY
                                                                                     CONCAT(';', icl.proj_name)
                                                                                    FOR XML PATH ('')), 1, 1, '') AS Proj_Name), ';    ')
        END

      IF @Pssn_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'SSN: ', @Pssn_From)

            IF @Pssn_To IS NOT NULL
               AND @Pssn_To != @Pssn_From
              SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ' to ', @Pssn_To, ';    ')
            ELSE
              SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ';    ')
        END

      IF @Pcheckdate_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Check Date: ', FORMAT(CONVERT(DATE, @Pcheckdate_From), 'MM/dd/yyyy'))

            IF @Pcheckdate_To IS NOT NULL
               AND @Pcheckdate_To != @Pcheckdate_From
              SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ' to ', FORMAT(CONVERT(DATE, @Pcheckdate_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ';    ')
        END

      IF @Pquarter IS NOT NULL
        SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Quarter: ', CASE
                                                                   WHEN @Pyear IS NOT NULL
                                                                        AND @Pquarter IS NULL THEN
                                                                     'Full Year'
                                                                   ELSE
                                                                     @Pquarter
                                                                 END, ';    ')

      IF @Pyear IS NOT NULL
        SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Year: ', @Pyear, ';    ')

      IF @Paggregateby IS NOT NULL
        SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Aggregate By: ', @Paggregateby, ';    ')

      IF @Pshowadjustment IS NOT NULL
        SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Adjustments: ', (CASE @Pshowadjustment
                                                                        WHEN 0 THEN
                                                                          'Exclude'
                                                                        WHEN 1 THEN
                                                                          'Include'
                                                                        WHEN 2 THEN
                                                                          'Adjustments only'
                                                                      END), ';    ')

      --  -----------------------------------
      --  Temp tables 
      --  -----------------------------------
      IF OBJECT_ID('tempdb..#tmp_keys') IS NOT NULL
        DROP TABLE #tmp_keys

      IF OBJECT_ID('tempdb..#tmp_ded') IS NOT NULL
        DROP TABLE #tmp_ded

      CREATE TABLE #tmp_keys
        (
           idtable                BIGINT IDENTITY,
           idinvoice_group        BIGINT,
           idinvoice              BIGINT,
           ideor_employee         BIGINT,
           idproject_employee     BIGINT,
           idpay_sheet            BIGINT,
           work_states            VARCHAR(2000),
           is_void_check          SMALLINT,
           is_negative_adjustment SMALLINT,
           PRIMARY KEY(idtable)
        )

      CREATE TABLE #tmp_ded
        (
           idtable                BIGINT IDENTITY,
           idinvoice_group        BIGINT,
           idpay_sheet            BIGINT,
           is_void_check          SMALLINT,
           is_negative_adjustment SMALLINT,
           ded_type               VARCHAR(50),
           idpr_vendor            BIGINT,
           idpr_vendor2           BIGINT,
           bank_account           VARCHAR(75),
           bank_route             VARCHAR(75),
           ded_code               VARCHAR(50),
           ded_desc               VARCHAR(100),
           ded_amount             DECIMAL(20, 2),
           PRIMARY KEY(idtable)
        )

      --  -----------------------------------
      --  Grab all the keys
      --  -----------------------------------
      INSERT INTO #tmp_keys
                  (idinvoice_group,
                   idpay_sheet,
                   work_states,
                   is_void_check,
                   is_negative_adjustment)
      SELECT     DISTINCT
                 inv_grp.invoice_group_id,
                 sheet.pay_sheet_id,
                 NULL AS work_states,
                 0 AS is_void_check,
                 0 AS is_negative_adjustment
      FROM       Capspay.Pr_Invoice_Group inv_grp
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON inv_grp.invoice_group_id = sheet.invoice_group_id
                                               AND sheet.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON tcHeader.pay_sheet_id = sheet.pay_sheet_id
                                                        AND tcHeader.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tch_Adjust ON tch_Adjust.timecard_header_id = tcHeader.timecard_header_id
                                                                     AND tch_Adjust.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch batch ON tcHeader.batch_id = batch.batch_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cli ON inv_grp.client_id = cli.client_id
                                          AND cli.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON inv_grp.project_id = proj.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON sheet.eor_employee_id = eor_emp.eor_employee_id
      WHERE      inv_grp.eor_id = ISNULL(@Pcorp, inv_grp.eor_id)
                 AND (@Pclient_From IS NULL
                       OR (cli.client_id IN (SELECT *
                                             FROM   #tmp_client_id)))
                 AND (@Pproject_From IS NULL
                       OR (proj.project_id IN (SELECT *
                                               FROM   #tmp_project_id)))
                 AND (@Pssn_From IS NULL
                       OR (sheet.ssn BETWEEN @Pssn_From AND @Pssn_To))
                 AND (@Pcheckdate_From IS NULL
                       OR (sheet.pay_date BETWEEN @Pcheckdate_From AND @Pcheckdate_To))
                 AND sheet.pay_period_q = ISNULL(@Swgv_Pay_Period_Q, sheet.pay_period_q)
                 AND sheet.pay_year = ISNULL(@Pyear, sheet.pay_year)
                 AND inv_grp.is_sent_to_accounting = 1
                 AND ((@Pshowadjustment = 0
                       AND batch.batch_type != 'Adjustment') -- exclude adjustments 
                       OR (@Pshowadjustment = 2
                           AND batch.batch_type = 'Adjustment') -- adjustments only
                       OR (@Pshowadjustment = 1)-- include (default)
                     )
                 AND inv_grp.is_deleted = 0
      GROUP      BY
        inv_grp.invoice_group_id,
        sheet.pay_sheet_id,
        tch_Adjust.is_negative_adjustment,
        tch_Adjust.is_void_check

      SELECT DISTINCT
             tks.work_state AS work_state,
             tks.idpay_sheet
      INTO   #tmp_state
      FROM   (SELECT     DISTINCT
                         tcg.work_state,
                         tks.idpay_sheet
              FROM       Capspay.Tc_Timecard_Gross tcg
              INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
                                                           AND tch.is_deleted = 0
              INNER JOIN #tmp_keys tks ON tch.pay_sheet_id = tks.idpay_sheet
                                          AND tcg.is_deleted = 0
              UNION ALL
              SELECT     DISTINCT
                         tce.work_state,
                         tks.idpay_sheet
              FROM       Capspay.Tc_Expense tce
              INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tce.timecard_header_id
                                                           AND tch.is_deleted = 0
              INNER JOIN #tmp_keys tks ON tch.pay_sheet_id = tks.idpay_sheet
                                          AND tce.is_deleted = 0
              UNION ALL
              SELECT     DISTINCT
                         tco.work_state,
                         tks.idpay_sheet
              FROM       Capspay.Tc_Other_Pay tco
              INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tco.timecard_header_id
                                                           AND tch.is_deleted = 0
              INNER JOIN #tmp_keys tks ON tch.pay_sheet_id = tks.idpay_sheet
                                          AND tco.is_deleted = 0) tks

      SELECT o.idpay_sheet,
             STUFF((SELECT DISTINCT
                           CONCAT(',', i.work_state)
                    FROM   #tmp_state i
                    WHERE  o.idpay_sheet = i.idpay_sheet
                    ORDER  BY
                     CONCAT(',', i.work_state)
                    FOR XML PATH('')), 1, 1, '') AS work_state
      INTO   #tmp_concatenated_state
      FROM   #tmp_state o

      UPDATE #tmp_keys
      SET    work_states = con_state.work_state
      FROM   #tmp_keys tc
             INNER JOIN #tmp_concatenated_state con_state ON con_state.idpay_sheet = tc.idpay_sheet

      -- ORDER BY NULL
      -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
      --  -----------------------------------
      --  Deductions
      --  -----------------------------------
      --  regular deductions
      INSERT INTO #tmp_ded
                  (idinvoice_group,
                   idpay_sheet,
                   is_void_check,
                   is_negative_adjustment,
                   ded_type,
                   idpr_vendor,
                   ded_code,
                   ded_desc,
                   ded_amount)
      SELECT     MAX(tk.idinvoice_group) AS idInvoice_group,
                 tk.idpay_sheet,
                 0 AS is_void_check,
                 0 AS is_negative_adjustment,
                 'Regular',
                 MAX(tc_ded.pr_vendor_id) AS idpr_vendor,
                 ded_type.deduction_type AS ded_code,
                 ded_type.description AS ded_desc,
                 SUM(ISNULL(tc_ded.amount, 0)) AS ded_amount
      FROM       #tmp_keys tk
      INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON tk.idpay_sheet = tcHeader.pay_sheet_id
                                                        AND tcHeader.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Deduction tc_ded ON tcHeader.timecard_header_id = tc_ded.timecard_header_id
                                                         AND tc_ded.is_not_taken = 0
                                                         AND tc_ded.is_deleted = 0
      INNER JOIN Capspay.Pr_Deduction_Type ded_type ON tc_ded.deduction_type_id = ded_type.deduction_type_id
                                                       AND ded_type.is_deleted = 0
      LEFT JOIN  Capspay.Pr_Vendor vendor ON tc_ded.pr_vendor_id = vendor.pr_vendor_id
                                             AND vendor.is_deleted = 0
      WHERE      (@Swgv_P_Ded_Type = 'Regular'
                   OR @Swgv_P_Ded_Type = 'All'
                   OR (@Swgv_P_Ded_Type = 'Trust'
                       AND ded_type.deduction_type IN ('OSETMTF2', 'OSETMTF')))
                 AND (@Pdeductioncoderange_From IS NULL
                       OR (ded_type.deduction_type_id IN (SELECT *
                                                          FROM   #tmp_deduction_code)))
                 AND (@Pvendor_From IS NULL
                       OR (vendor.pr_vendor_id IN (SELECT *
                                                   FROM   #tmp_vendor)))
      GROUP      BY
        tk.idpay_sheet,
        ded_type.deduction_type,
        ded_type.description

      --  garnishments
      INSERT INTO #tmp_ded
                  (idinvoice_group,
                   idpay_sheet,
                   is_void_check,
                   is_negative_adjustment,
                   ded_type,
                   idpr_vendor,
                   bank_account,
                   ded_code,
                   ded_desc,
                   ded_amount)
      SELECT     MAX(tk.idinvoice_group) AS idInvoice_group,
                 tk.idpay_sheet,
                 0 AS is_void_check,
                 0 AS is_negative_adjustment,
                 'Garnishment',
                 MAX(emp_garn.pr_vendor_id) AS idpr_vendor,
                 emp_garn.account_number,
                 garn_type.garnishment_type AS ded_code,
                 garn_type.garnishment_type AS ded_desc,
                 SUM(ISNULL(garn.amount, 0)) AS ded_amount
      FROM       #tmp_keys tk
      INNER JOIN Capspay.Ps_Deduction garn ON tk.idpay_sheet = garn.pay_sheet_id
                                              AND garn.is_not_taken = 0
                                              AND garn.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Garnishment emp_garn ON garn.eor_employee_garnishment_id = emp_garn.eor_employee_garnishment_id
                                                                 AND emp_garn.is_deleted = 0
      LEFT JOIN  Capspay.Pr_Garnishment_Type garn_type ON garn_type.garnishment_type_id = emp_garn.garnishment_type_id
                                                          AND garn_type.is_deleted = 0
      LEFT JOIN  Capspay.Pr_Vendor vendor ON emp_garn.pr_vendor_id = vendor.pr_vendor_id
                                             AND vendor.is_deleted = 0
      WHERE      (@Swgv_P_Ded_Type = 'Garnishment'
                   OR @Swgv_P_Ded_Type = 'All')
                 AND (@Pdeductioncoderange_From IS NULL
                       OR (emp_garn.garnishment_type_id IN (SELECT *
                                                            FROM   #tmp_deduction_code)))
                 AND (@Pvendor_From IS NULL
                       OR (vendor.pr_vendor_id IN (SELECT *
                                                   FROM   #tmp_vendor)))
      GROUP      BY
        tk.idpay_sheet,
        garn_type.garnishment_type,
        emp_garn.account_number

      --  mtf
      INSERT INTO #tmp_ded
                  (idinvoice_group,
                   idpay_sheet,
                   is_void_check,
                   is_negative_adjustment,
                   ded_type,
                   idpr_vendor,
                   idpr_vendor2,
                   bank_account,
                   ded_code,
                   ded_desc,
                   ded_amount)
      SELECT     MAX(tk.idinvoice_group) AS idInvoice_group,
                 tk.idpay_sheet,
                 0 AS is_void_check,
                 0 AS is_negative_adjustment,
                 'Trusts',
                 eo_trust.pr_vendor_id,
                 eo_trust.pr_vendor2_id,
                 eo_trust.account_number,
                 'Minor Trust' AS ded_code,
                 '' AS ded_desc,
                 SUM(ISNULL(trust.amount, 0)) AS ded_amount
      FROM       #tmp_keys tk
      INNER JOIN Capspay.Ps_Deduction trust ON tk.idpay_sheet = trust.pay_sheet_id
                                               AND trust.is_not_taken = 0
                                               AND trust.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Minor_Trust_Fund eo_trust ON trust.eor_employee_minor_trust_fund_id = eo_trust.eor_employee_minor_trust_fund_id
                                                                      AND eo_trust.is_deleted = 0
      LEFT JOIN  Capspay.Pr_Vendor vendor ON eo_trust.pr_vendor_id = vendor.pr_vendor_id
                                             AND vendor.is_deleted = 0
      WHERE      (@Swgv_P_Ded_Type = 'Trust'
                   OR @Swgv_P_Ded_Type = 'All')
                 AND (@Pdeductioncoderange_From IS NULL
                       OR ('Minor Trust' IN (STUFF((SELECT DISTINCT
                                                           CONCAT(';', pdr.deduction_type)
                                                    FROM   Capspay.Pr_Deduction_Type pdr
                                                    JOIN   #tmp_deduction_code tdc ON tdc.deduction_code_id = pdr.deduction_type_id
                                                    ORDER  BY
                                                     CONCAT(';', pdr.deduction_type)
                                                    FOR XML PATH ('')), 1, 1, ''))
                           AND trust.eor_employee_minor_trust_fund_id IS NOT NULL))
                 AND (@Pvendor_From IS NULL
                       OR (vendor.pr_vendor_id IN (SELECT *
                                                   FROM   #tmp_vendor)))
      GROUP      BY
        tk.idpay_sheet,
        eo_trust.pr_vendor_id,
        eo_trust.pr_vendor2_id,
        eo_trust.account_number;

      --  -----------------------------------
      --  Aggregated results
      --  -----------------------------------
      IF OBJECT_ID('tempdb..#tmp_report') IS NOT NULL
        DROP TABLE #tmp_report

      CREATE TABLE #tmp_report
        (
           idpay_sheet            BIGINT,
           is_void_check          SMALLINT,
           is_negative_adjustment SMALLINT,
           xsortby                VARCHAR(100),
           client_name            VARCHAR(100),
           project_name           VARCHAR(75),
           payee                  VARCHAR(75),
           ssn                    VARCHAR(15),
           ssn_masked             VARCHAR(15),
           work_states            VARCHAR(75),
           cdedcode               VARCHAR(75),
           cdescript              VARCHAR(75),
           cvendno                VARCHAR(75),
           cvendno2               VARCHAR(75),
           cbankacct              VARCHAR(75),
           cbankroute             VARCHAR(75),
           cdedtype               VARCHAR(75),
           ndedamt                DECIMAL(20, 2),
           ndedtrfamt             DECIMAL(20, 2),
           cjobno                 VARCHAR(75),
           cchkno                 VARCHAR(20),
           dcheck                 DATETIME,
           check_status           CHAR(1),
           ccompany               VARCHAR(100),
           caddr1                 VARCHAR(200),
           caddr2                 VARCHAR(75),
           ccity                  VARCHAR(75),
           cstate                 VARCHAR(75),
           czip                   VARCHAR(75),
           cphone1                VARCHAR(75),
           cfax                   VARCHAR(75),
           --    sub_vendor varchar(75),
           -- additional columns for AM variables
           am_creportuser         VARCHAR(50),
           am_ccompany            VARCHAR(100),
           am_ctitle              VARCHAR(50),
           paramstr               VARCHAR(MAX)
        )

      IF OBJECT_ID('tempdb..#tmpKeys2') IS NOT NULL
        DROP TABLE #tmpkeys2

      SELECT DISTINCT
             idpay_sheet
      INTO   #tmpkeys2
      FROM   #tmp_keys

      INSERT #tmp_report
             (idpay_sheet,
              is_void_check,
              is_negative_adjustment,
              xsortby,
              client_name,
              project_name,
              payee,
              ssn,
              ssn_masked,
              work_states,
              cdedcode,
              cdescript,
              cvendno,
              cvendno2,
              cbankacct,
              cbankroute,
              cdedtype,
              ndedamt,
              ndedtrfamt,
              cjobno,
              cchkno,
              dcheck,
              check_status,
              ccompany,
              caddr1,
              caddr2,
              ccity,
              cstate,
              czip,
              cphone1,
              cfax,
              am_creportuser,
              am_ccompany,
              am_ctitle,
              paramstr)
      SELECT     tk.idpay_sheet,
                 tk.is_void_check,
                 tk.is_negative_adjustment,
                 CASE
                   WHEN @Paggregateby = 'Deduction' THEN
                     MIN(tx.ded_code)
                   ELSE
                     CONCAT(ISNULL(MIN(tx.ded_code), ''), ISNULL(MIN(vendor.vendor_name), ''))
                 END AS xsortby,
                 MAX(cli.client_name) AS client_name,
                 MAX(proj.proj_name) AS project_name,
                 CONCAT(ISNULL(CONCAT(MAX(ps_sheet.last_name), ', '), ''), ISNULL(MAX(ps_sheet.first_name), ''), ISNULL(CONCAT(' ', MAX(ps_sheet.middle_initial)), ''))AS payee,
                 CASE
                   WHEN LEN(ISNULL(MAX(ps_sheet.ssn), '')) > 8 THEN
                     STUFF((STUFF(MAX(ps_sheet.ssn), 4, 0, '-')), 7, 0, '-')
                   ELSE
                     MAX(ps_sheet.ssn)
                 END AS SSN,
                 CONCAT('xxx-xx-', SUBSTRING(MAX(ps_sheet.ssn), 6, 4)) AS SSN_masked,
                 MAX(tk.work_states) AS work_states,
                 tx.ded_code AS cdedcode,
                 MAX(tx.ded_desc) AS cdescript,
                 MAX(vendor.am_vendor_no) AS cvendno,
                 MAX(subVendor.am_vendor_no) AS cvendno2,
                 MAX(tx.bank_account) AS cbankacct,
                 MAX(tx.bank_route) AS cbankroute,
                 MAX(tx.ded_type) AS cdedtype,
                 NULL AS ndedamt,
                 MAX(tx.ded_amount) AS ndedtrfamt,
                 MAX(proj.job_number) AS cjobno,
                 MIN(payment.check_number) AS cchkno,
                 MAX(inv_grp.pay_date) AS dcheck,
                 MAX(payment.payment_status) AS check_status,
                 MAX(vendor.vendor_name) AS ccompany,
                 CASE
                   WHEN MAX(vendor.addr_line_1) IS NOT NULL THEN
                     CONCAT(ISNULL(RTRIM(LTRIM(MAX(vendor.addr_line_1))), NULL), (CASE
                                                                                    WHEN (ISNULL(MAX(vendor.addr_line_1), '') = '') THEN
                                                                                      ', '
                                                                                    ELSE
                                                                                      CONCAT(' ', RTRIM(LTRIM(MAX(vendor.addr_line_2))), ', ')
                                                                                  END), ISNULL(RTRIM(LTRIM(MAX(vendor.city))), ''), ', ', ISNULL(RTRIM(LTRIM(MAX(vendor.state))), ''), ' ', ISNULL(
                     RTRIM(LTRIM(
                     MAX(vendor.zip))), '')
                     , ' ', (CASE
                     WHEN (ISNULL(MAX(vendor.country), 'US') = 'US') THEN
                       ''
                     ELSE
                       RTRIM(LTRIM(MAX(vendor.country)))
                     END))
                   ELSE
                     NULL
                 END AS caddr1,
                 NULL AS caddr2,
                 NULL AS ccity,
                 NULL AS cstate,
                 NULL AS czip,
                 NULL AS cphone1,
                 NULL AS cfax,
                 --    vendor2.vendor_name AS sub_vendor,
                 CONCAT(ISNULL(MAX(usr.first_name), ''), ' ', ISNULL(MAX(usr.last_name), '')) AS AM_cReportUser,
                 eor.corp_name AS AM_cCompany,
                 'P/R Deduction A/P Liability' AS AM_cTitle,
                 CASE
                   WHEN @Pprintparams = 1 THEN
                     @Swgv_Paramstr
                   ELSE
                     ''
                 END
      FROM       #tmp_keys tk
      INNER JOIN Capspay.Ps_Pay_Sheet ps_sheet ON tk.idpay_sheet = ps_sheet.pay_sheet_id
                                                  AND ps_sheet.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON ps_sheet.invoice_group_id = inv_grp.invoice_group_id
                                                     AND 0 = inv_grp.is_deleted
      INNER JOIN Capspay.Aa_Eor eor ON inv_grp.eor_id = eor.eor_id
                                       AND inv_grp.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cli ON inv_grp.client_id = cli.client_id
                                          AND cli.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON inv_grp.project_id = proj.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN(SELECT td.idpay_sheet,
                        is_void_check,
                        is_negative_adjustment,
                        ded_type,
                        idpr_vendor,
                        MAX(idpr_vendor2) AS idpr_vendor2,
                        bank_account,
                        MAX(bank_route) AS bank_route,
                        ded_code,
                        ded_desc,
                        SUM(ded_amount) AS ded_amount
                 FROM   #tmp_ded td
                 GROUP  BY
                  td.idpay_sheet,
                  is_void_check,
                  is_negative_adjustment,
                  ded_type,
                  idpr_vendor,
                  bank_account,
                  ded_code,
                  ded_desc) tx ON ps_sheet.pay_sheet_id = tx.idpay_sheet
                                  AND tk.is_void_check = tx.is_void_check
                                  AND tk.is_negative_adjustment = tx.is_negative_adjustment
      LEFT JOIN  (SELECT     ps_sheet.pay_sheet_id,
                             0 AS is_void_check,
                             0 AS is_negative_adjustment,
                             payment_status,
                             MIN(ISNULL(CAST(payment.check_number AS VARCHAR(30)), 'N/A')) AS check_number
                  FROM       #tmpkeys2 tk2
                  INNER JOIN Capspay.Ps_Pay_Sheet ps_sheet ON tk2.idpay_sheet = ps_sheet.pay_sheet_id
                                                              AND ps_sheet.is_deleted = 0
                  INNER JOIN Capspay.Ps_Payment payment ON ps_sheet.pay_sheet_id = payment.pay_sheet_id
                                                           AND payment.is_deleted = 0
                  WHERE      ps_sheet.is_deleted = 0
                  GROUP      BY
                   ps_sheet.pay_sheet_id,
                   payment.payment_status) payment ON ps_sheet.pay_sheet_id = payment.pay_sheet_id
                                                      AND tk.is_void_check = payment.is_void_check
                                                      AND tk.is_negative_adjustment = payment.is_negative_adjustment
      LEFT JOIN  Capspay.Pr_Vendor vendor ON tx.idpr_vendor = vendor.pr_vendor_id
                                             AND vendor.is_deleted = 0
      LEFT JOIN  Capspay.Pr_Vendor subVendor ON tx.idpr_vendor2 = subVendor.pr_vendor_id
                                                AND subVendor.is_deleted = 0
      LEFT JOIN  Capspay.Sys_Security_User usr ON usr.security_user_id = @Puserid
      GROUP      BY
        eor.corp_name,
        tk.idpay_sheet,
        tk.is_void_check,
        tk.is_negative_adjustment,
        tx.ded_code,
        CASE
          WHEN @Paggregateby != 'Deduction' THEN
            vendor.vendor_name
        END

      --  -----------------------------------
      --  final sorted resultset
      --  -----------------------------------
      SELECT idpay_sheet,
             is_void_check,
             is_negative_adjustment,
             xsortby,
             client_name,
             project_name,
             payee,
             ssn,
             ssn_masked,
             work_states,
             cdedcode,
             cdescript,
             cvendno,
             cvendno2,
             cbankacct,
             cbankroute,
             cdedtype,
             ndedamt,
             ndedtrfamt,
             cjobno,
             cchkno,
             dcheck AS dcheck,
             check_status,
             ccompany,
             caddr1,
             caddr2,
             ccity,
             cstate,
             czip,
             cphone1,
             cfax,
             am_creportuser,
             am_ccompany,
             am_ctitle,
             paramstr
      FROM   #tmp_report
      ORDER  BY
        am_ccompany,
        xsortby,
        payee,
        cchkno,
        dcheck,
        is_negative_adjustment DESC

      IF OBJECT_ID('tempdb..#tmp_deduction_code') IS NOT NULL
        DROP TABLE #tmp_deduction_code;

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id;

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id;

      IF OBJECT_ID('tempdb..#tmp_vendor') IS NOT NULL
        DROP TABLE #tmp_vendor;

      IF OBJECT_ID('tempdb..#tmp_keys') IS NOT NULL
        DROP TABLE #tmp_keys

      IF OBJECT_ID('tempdb..#tmp_ded') IS NOT NULL
        DROP TABLE #tmp_ded

      IF OBJECT_ID('tempdb..#tmp_state') IS NOT NULL
        DROP TABLE #tmp_state

      IF OBJECT_ID('tempdb..#tmp_concatenated_state') IS NOT NULL
        DROP TABLE #tmp_concatenated_state;
  END

GO 
