SET QUOTED_IDENTIFIER OFF

GO

SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[rp_tax_breakage_analysis] @pCorp              VARCHAR(50),
                                                      @pClient_from       VARCHAR(50),
                                                      @pClient_to         VARCHAR(50),-- dummy
                                                      @pProject_from      VARCHAR(50),
                                                      @pProject_to        VARCHAR(50),-- dummy
                                                      @pInvoiceGroup_from VARCHAR(50),
                                                      @pInvoiceGroup_to   VARCHAR(50),
                                                      @pInvoice_from      VARCHAR(50),
                                                      @pInvoice_to        VARCHAR(50),
                                                      @pBatch_from        VARCHAR(50),
                                                      @pBatch_to          VARCHAR(50),
                                                      @pCheckDate_from    VARCHAR(50),
                                                      @pCheckDate_to      VARCHAR(50),
                                                      @pQuarter           CHAR(1),
                                                      @pYear              CHAR(4),
                                                      @pAggregateBy       VARCHAR(50),
                                                      @pOrderBy           VARCHAR(50),
                                                      @pShowAdjustment    SMALLINT,
                                                      @pPrintParams       SMALLINT,
                                                      @peor               BIGINT,
                                                      @pUserId            BIGINT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @SWGV_errorStr VARCHAR(8000)
      DECLARE @SWGV_pay_period_q VARCHAR(8000)
      DECLARE @SWGV_paramStr VARCHAR(8000)
      DECLARE @SWGV_username VARCHAR(8000)
      DECLARE @SWGV_eor VARCHAR(8000)
      DECLARE @SWGV_reportTitle VARCHAR(8000)
      DECLARE @sql NVARCHAR(MAX)

      IF ISNULL(CONVERT(VARCHAR, @peor), '') = '' -- running from designer, not Application
        BEGIN
            SET @pCorp = '57'
            SET @pClient_from = NULL
            SET @pClient_to = NULL
            SET @pProject_from = NULL
            SET @pProject_to = NULL
            SET @pInvoiceGroup_from = 9449
            SET @pInvoiceGroup_to = 9449
            SET @pInvoice_from = NULL
            SET @pInvoice_to = NULL
            SET @pBatch_from = NULL
            SET @pBatch_to = NULL
            SET @pCheckDate_from = NULL
            SET @pCheckDate_to = NULL
            SET @pQuarter = NULL
            SET @pYear = NULL
            SET @pAggregateBy = 'Employee'
            SET @pOrderBy = 'Name'
            SET @pShowAdjustment = 1 -- 0 - exclude, 1 - include (default), 2 - adjustments only
            SET @pPrintParams = 1
            SET @peor = 1
            SET @pUserId = 8
        END

      --  -----------------------------------
      --  check for valid parameters/set defaults
      --  -----------------------------------
      --  if year is null, set to current year
      IF @pYear IS NULL
        SET @pYear = YEAR(GETDATE())

      --  if check dates entered, set year and don't allow cross year
      IF @pCheckDate_from IS NOT NULL
        IF YEAR(@pCheckDate_from) <> YEAR(@pCheckDate_to)
          SET @SWGV_errorStr = 'Dates must not span years'
        ELSE
          SET @pYear = YEAR(@pCheckDate_from)

      --  check quarter and year, and pay_period_q
      IF @pQuarter = '5'
        SET @pQuarter = NULL

      SET @SWGV_pay_period_q = NULL

      IF ISNULL(CONVERT(VARCHAR, @pQuarter), '') != ''
        SET @SWGV_pay_period_q = CONCAT(CAST(@pYear AS CHAR(4)), CapsPay.lpad(CAST(@pQuarter AS CHAR(2)), 2, '0'))

      IF @pAggregateBy IS NULL
        SET @pAggregateBy = 'Employee'

      IF @pShowAdjustment IS NULL
        SET @pShowAdjustment = 1 -- include

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        );

      SET @Sql = 'INSERT INTO #tmp_client_id Select '
                 + REPLACE(@Pclient_From, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        );

      SET @Sql = 'INSERT INTO #tmp_project_id Select '
                 + REPLACE(@pProject_from, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      --
      --  parameter/criteria string
      --
      SET @SWGV_paramStr = ''

      IF @pCorp IS NOT NULL
        SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Corp: ', (SELECT corp_name
                                                               FROM   CapsPay.Aa_Eor
                                                               WHERE  eor_id = @pCorp), ';    ')

      IF @pClient_from IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Client: ', (SELECT STUFF((SELECT DISTINCT
                                                                                          CONCAT(';', icl.am_customer_num)
                                                                                   FROM   Capspay.Cl_Client icl
                                                                                   JOIN   #tmp_client_id tc ON tc.client_id = icl.client_id
                                                                                   ORDER  BY
                                                                                    CONCAT(';', icl.am_customer_num)
                                                                                   FOR XML PATH ('')), 1, 1, '') AS Client_name), ';    ')
        END

      IF @pProject_from IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Project: ', (SELECT STUFF((SELECT DISTINCT
                                                                                           CONCAT(';', icl.proj_name)
                                                                                    FROM   Capspay.Cl_Project icl
                                                                                    JOIN   #tmp_project_id tc ON tc.project_id = icl.project_id
                                                                                    ORDER  BY
                                                                                     CONCAT(';', icl.proj_name)
                                                                                    FOR XML PATH ('')), 1, 1, '') AS Proj_Name), ';    ')
        END

      IF @pInvoiceGroup_from IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Invoice Group: ', @pInvoiceGroup_from)

            IF @pInvoiceGroup_to IS NOT NULL
               AND @pInvoiceGroup_to != @pInvoiceGroup_from
              SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, ' to ', @pInvoiceGroup_to, ';    ')
            ELSE
              SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, ';    ')
        END

      IF @pInvoice_from IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Invoice: ', @pInvoice_from)

            IF @pInvoice_to IS NOT NULL
               AND @pInvoice_to != @pInvoice_from
              SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, ' to ', @pInvoice_to, ';    ')
            ELSE
              SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, ';    ')
        END

      IF @pBatch_from IS NOT NULL
        BEGIN
            SET @SWGV_paramStr =CONCAT(@SWGV_paramStr, 'Batch: ', @pBatch_from)

            IF @pBatch_to IS NOT NULL
               AND @pBatch_to != @pBatch_from
              SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, ' to ', @pBatch_to, ';    ')
            ELSE
              SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, ';    ')
        END

      IF @pCheckDate_from IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Check Date: ', FORMAT(CAST(@pCheckDate_from AS DATE), 'MM/dd/yyyy'))

            IF @pCheckDate_to IS NOT NULL
               AND @pCheckDate_to != @pCheckDate_from
              SET @SWGV_paramStr =CONCAT(@SWGV_paramStr, ' to ', FORMAT(CAST(@pCheckDate_to AS DATE), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @SWGV_paramStr =CONCAT(@SWGV_paramStr, ';    ')
        END

      SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Quarter: ', CASE
                                                                 WHEN @pQuarter IS NULL THEN
                                                                   'Full Year'
                                                                 ELSE
                                                                   @pQuarter
                                                               END, ';    ')

      IF @pYear IS NOT NULL
        SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Year: ', @pYear, ';    ')

      IF @pAggregateBy IS NOT NULL
        SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Aggregate By: ', @pAggregateBy, ';    ')

      IF @pOrderBy IS NOT NULL
        SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Order By: ', @pOrderBy, ';    ')

      IF @pShowAdjustment IS NOT NULL
        SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Adjustments: ', (CASE @pShowAdjustment
                                                                        WHEN 0 THEN
                                                                          'Exclude'
                                                                        WHEN 1 THEN
                                                                          'Include'
                                                                        WHEN 2 THEN
                                                                          'Adjustments only'
                                                                      END), ';    ')

      --
      --  Variables/Temp tables 
      --
      SET @SWGV_username = (SELECT CONCAT(ISNULL(usr.first_name, ''), ' ', ISNULL(usr.last_name, ''))
                            FROM   CapsPay.Sys_Security_User usr
                            WHERE  usr.security_user_id = @pUserId)
      SET @SWGV_eor = (SELECT corp_name
                       FROM   CapsPay.Aa_Eor
                       WHERE  eor_id = @peor
                              AND is_deleted = 0)
      SET @SWGV_reportTitle = 'Tax Breakage Analysis Report'

      ----------------------------------------------------------------------------------------------------
      -- Temp tables   
      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpKeys

      IF OBJECT_ID('tempdb..#tmpKeys2') IS NOT NULL
        DROP TABLE #tmpKeys2

      IF OBJECT_ID('tempdb..#tmpTx') IS NOT NULL
        DROP TABLE #tmpTx

      IF OBJECT_ID('tempdb..#tmpTx2') IS NOT NULL
        DROP TABLE #tmpTx2

      ----------------------------------------------------------------------------------------------------
      CREATE TABLE #tmpKeys
        (
           idtable                BIGINT IDENTITY,
           idinvoice_group        BIGINT,
           idpay_sheet            BIGINT,
           is_void_check          SMALLINT,
           is_negative_adjustment SMALLINT,
           PRIMARY KEY(idtable)
        )

      --
      --  Grab all the keys
      --
      INSERT INTO #tmpKeys
                  (idinvoice_group,
                   idpay_sheet,
                   is_void_check,
                   is_negative_adjustment)
      SELECT     MAX(inv.invoice_group_id) AS idInvoice_group,
                 sheet.pay_sheet_id,
                 CASE
                   WHEN @pShowAdjustment >= 1 THEN
                     ISNULL(tcha.is_void_check, 0)
                   ELSE
                     0
                 END AS is_void_check,
                 CASE
                   WHEN @pShowAdjustment >= 1 THEN
                     ISNULL(tcha.is_negative_adjustment, 0)
                   ELSE
                     0
                 END AS is_negative_adjustment
      FROM       CapsPay.Pa_Batch batch
      INNER JOIN CapsPay.Pr_Invoice inv ON inv.invoice_id = batch.invoice_id
                                           AND batch.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group invg ON invg.invoice_group_id = inv.invoice_group_id
                                                  AND inv.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice inv2 ON inv2.invoice_group_id = inv.invoice_group_id
                                            AND inv2.is_deleted = 0
      INNER JOIN CapsPay.Pa_Batch batch2 ON batch2.invoice_id = inv2.invoice_id
                                            AND batch2.is_deleted = 0
      INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.batch_id = batch.batch_id
                                                   AND tch.is_deleted = 0
      LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                               AND tcha.is_deleted = 0
      INNER JOIN CapsPay.Ps_Pay_Sheet sheet ON sheet.pay_sheet_id = tch.pay_sheet_id
                                               AND sheet.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project proj ON proj.project_id = invg.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN CapsPay.Cl_Client cli ON cli.client_id = invg.client_id
                                          AND cli.is_deleted = 0
      WHERE      invg.eor_id = ISNULL(@pCorp, invg.eor_id)
                 AND (@pClient_from IS NULL
                       OR (cli.client_id IN (SELECT *
                                             FROM   #tmp_client_id)))
                 AND (@pProject_from IS NULL
                       OR (proj.project_id IN (SELECT *
                                               FROM   #tmp_project_id)))
                 AND (@pInvoiceGroup_from IS NULL
                       OR (invg.invoice_group_id BETWEEN @pInvoiceGroup_from AND @pInvoiceGroup_to))
                 AND (@pInvoice_from IS NULL
                       OR (inv.invoice_num BETWEEN @pInvoice_from AND @pInvoice_to))
                 AND (@pBatch_from IS NULL
                       OR (batch.batch_id BETWEEN @pBatch_from AND @pBatch_to))
                 AND (@pCheckDate_from IS NULL
                       OR (invg.pay_date BETWEEN @pCheckDate_from AND @pCheckDate_to))
                 AND (sheet.pay_period_q = ISNULL(@SWGV_pay_period_q, sheet.pay_period_q)
                      AND sheet.pay_year = @pYear)
                 AND ((@pShowAdjustment = 0
                       AND batch.batch_type != 'Adjustment') -- exclude adjustments 
                       OR (@pShowAdjustment = 2
                           AND batch.batch_type = 'Adjustment') -- adjustments only
                       OR (@pShowAdjustment = 1)-- include (default)
                     )
                 AND invg.is_deleted = 0
      GROUP      BY
        invg.invoice_group_id,
        sheet.pay_sheet_id,
        CASE
          WHEN @pShowAdjustment >= 1 THEN
            ISNULL(tcha.is_void_check, 0)
          ELSE
            0
        END,
        CASE
          WHEN @pShowAdjustment >= 1 THEN
            ISNULL(tcha.is_negative_adjustment, 0)
          ELSE
            0
        END

      -- ORDER BY NULL
      -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
      --  -----------------------
      --  Billed taxes
      --  -----------------------
      SELECT     #tmpkeys.idinvoice_group,
                 #tmpkeys.idpay_sheet,
                 CASE
                   WHEN @pShowAdjustment >= 1 THEN
                     ISNULL(tcha.is_void_check, 0)
                   ELSE
                     0
                 END AS is_void_check,
                 CASE
                   WHEN @pShowAdjustment >= 1 THEN
                     ISNULL(tcha.is_negative_adjustment, 0)
                   ELSE
                     0
                 END AS is_negative_adjustment,
                 CASE
                   WHEN ISNULL((taxType.tax_type), '') LIKE '%ER_FICA%' THEN
                     'FICA'
                   WHEN ISNULL((taxType.tax_type), '') LIKE '%ER_MEDI%' THEN
                     'MEDI'
                   WHEN ISNULL((taxType.tax_type), '') LIKE '%ER_FUTA%' THEN
                     'FUTA'
                   WHEN ISNULL((taxType.tax_type), '') LIKE '%ER_SUTA%' THEN
                     'SUTA'
                   ELSE
                     'OTHER'
                 END AS tx_code,
                 SUM(ISNULL(billing.amount, 0)) AS tx_amount
      INTO       #tmpTx
      FROM       #tmpKeys
      INNER JOIN CapsPay.Tc_Timecard_Header tch ON #tmpkeys.idpay_sheet = tch.pay_sheet_id
                                                   AND tch.is_deleted = 0
      INNER JOIN CapsPay.Tc_Timecard_Billing_Tax billing ON tch.timecard_header_id = billing.timecard_header_id
                                                            AND billing.is_deleted = 0
      INNER JOIN CapsPay.Pr_Tax_Type taxType ON taxType.tax_type_id = billing.tax_type_id
                                                AND taxType.is_employer = 1
      LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                               AND tcha.is_deleted = 0
      --WHERE      billing.line_code = 'T'
      GROUP      BY
        #tmpkeys.idinvoice_group,
        #tmpkeys.idpay_sheet,
        CASE
          WHEN @pShowAdjustment >= 1 THEN
            ISNULL(tcha.is_void_check, 0)
          ELSE
            0
        END,
        CASE
          WHEN @pShowAdjustment >= 1 THEN
            ISNULL(tcha.is_negative_adjustment, 0)
          ELSE
            0
        END,
        CASE
          WHEN ISNULL((taxType.tax_type), '') LIKE '%ER_FICA%' THEN
            'FICA'
          WHEN ISNULL((taxType.tax_type), '') LIKE '%ER_MEDI%' THEN
            'MEDI'
          WHEN ISNULL((taxType.tax_type), '') LIKE '%ER_FUTA%' THEN
            'FUTA'
          WHEN ISNULL((taxType.tax_type), '') LIKE '%ER_SUTA%' THEN
            'SUTA'
          ELSE
            'OTHER'
        END

      --  -----------------------
      --  payroll taxes
      --  -----------------------
      SELECT     tmpKeys.idinvoice_group,
                 tmpKeys.idpay_sheet,
                 CASE
                   WHEN @pShowAdjustment >= 1 THEN
                     ISNULL(tcha.is_void_check, 0)
                   ELSE
                     0
                 END AS is_void_check,
                 CASE
                   WHEN @pShowAdjustment >= 1 THEN
                     ISNULL(tcha.is_negative_adjustment, 0)
                   ELSE
                     0
                 END AS is_negative_adjustment,
                 CASE
                   WHEN ISNULL((tax_type.tax_type), '') LIKE '%ER_FICA%' THEN
                     'FICA'
                   WHEN ISNULL((tax_type.tax_type), '') LIKE '%ER_MEDI%' THEN
                     'MEDI'
                   WHEN ISNULL((tax_type.tax_type), '') LIKE '%ER_FUTA%' THEN
                     'FUTA'
                   WHEN ISNULL((tax_type.tax_type), '') LIKE '%ER_SUTA%' THEN
                     'SUTA'
                   ELSE
                     'OTHER'
                 END AS tx_code,
                 SUM(ISNULL(eor_tax.amount, 0)) AS tx_amount
      INTO       #tmpTx2
      FROM       #tmpKeys tmpKeys
      INNER JOIN CapsPay.Ps_Pay_Sheet sheet ON tmpKeys.idpay_sheet = sheet.pay_sheet_id
                                               AND sheet.is_deleted = 0
      INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = sheet.pay_sheet_id
                                                   AND tch.is_deleted = 0
      INNER JOIN CapsPay.Ps_Eor_Tax eor_tax ON eor_tax.timecard_header_id = tch.timecard_header_id
                                               AND eor_tax.is_employee_tax = 0
                                               AND eor_tax.is_deleted = 0
      INNER JOIN CapsPay.Pr_Tax_Type tax_type ON tax_type.tax_type_id = eor_tax.tax_type_id
                                                 AND tax_type.is_deleted = 0
      LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                               AND tcha.is_deleted = 0
      GROUP      BY
        tmpKeys.idinvoice_group,
        tmpKeys.idpay_sheet,
        CASE
          WHEN @pShowAdjustment >= 1 THEN
            ISNULL(tcha.is_void_check, 0)
          ELSE
            0
        END,
        CASE
          WHEN @pShowAdjustment >= 1 THEN
            ISNULL(tcha.is_negative_adjustment, 0)
          ELSE
            0
        END,
        CASE
          WHEN ISNULL((tax_type.tax_type), '') LIKE '%ER_FICA%' THEN
            'FICA'
          WHEN ISNULL((tax_type.tax_type), '') LIKE '%ER_MEDI%' THEN
            'MEDI'
          WHEN ISNULL((tax_type.tax_type), '') LIKE '%ER_FUTA%' THEN
            'FUTA'
          WHEN ISNULL((tax_type.tax_type), '') LIKE '%ER_SUTA%' THEN
            'SUTA'
          ELSE
            'OTHER'
        END

      --  -----------------------
      --  Aggregated results
      --  -----------------------
      IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport

      SELECT *
      INTO   #tmpKeys2
      FROM   #tmpKeys

      CREATE TABLE #treport
        (
           idpay_sheet            BIGINT,
           client_name            VARCHAR(75),
           project_name           VARCHAR(75),
           check_no               VARCHAR(20),
           is_void_check          SMALLINT,
           is_negative_adjustment SMALLINT,
           check_date             DATETIME,
           check_status           CHAR(1),
           cempname               VARCHAR(150),
           cempno                 VARCHAR(20),
           cfedid                 VARCHAR(20),
           cempyco                VARCHAR(50),
           ccustno                VARCHAR(50),
           cparcustno             VARCHAR(50),
           cf001col               VARCHAR(20),
           cf005col               VARCHAR(20),
           cf010col               VARCHAR(20),
           cf015col               VARCHAR(20),
           cf020col               VARCHAR(20),
           nf001amt               DECIMAL(20, 2),
           nf005amt               DECIMAL(20, 2),
           nf010amt               DECIMAL(20, 2),
           nf015amt               DECIMAL(20, 2),
           nf020amt               DECIMAL(20, 2),
           nfica                  DECIMAL(20, 2),
           nmedi                  DECIMAL(20, 2),
           nfuta                  DECIMAL(20, 2),
           nsuta                  DECIMAL(20, 2),
           nother                 DECIMAL(20, 2),
           diff_fica              DECIMAL(20, 2),
           diff_medi              DECIMAL(20, 2),
           diff_futa              DECIMAL(20, 2),
           diff_suta              DECIMAL(20, 2),
           diff_other             DECIMAL(20, 2),
           -- additional columns for AM variables
           am_creportuser         VARCHAR(50),
           am_ccompany            VARCHAR(50),
           am_ctitle              VARCHAR(50),
           paramstr               VARCHAR(255)
        )

      INSERT #treport
             (idpay_sheet,
              client_name,
              project_name,
              check_no,
              is_void_check,
              is_negative_adjustment,
              check_date,
              check_status,
              cempname,
              cempno,
              cfedid,
              cempyco,
              ccustno,
              cparcustno,
              cf001col,
              cf005col,
              cf010col,
              cf015col,
              cf020col,
              nf001amt,
              nf005amt,
              nf010amt,
              nf015amt,
              nf020amt,
              nfica,
              nmedi,
              nfuta,
              nsuta,
              nother,
              diff_fica,
              diff_medi,
              diff_futa,
              diff_suta,
              diff_other,
              am_creportuser,
              am_ccompany,
              am_ctitle,
              paramstr)
      SELECT     #tmpkeys.idpay_sheet,
                 MAX(cli.client_name) AS client_name,
                 MAX(proj.proj_name) AS project_name,
                 MAX(payment.check_number) AS cchkno,
                 #tmpkeys.is_void_check,
                 #tmpkeys.is_negative_adjustment,
                 MAX(invg.pay_date) AS check_date,
                 MAX(payment.payment_status) AS check_status,
                 CONCAT(ISNULL(CONCAT(MAX(sheet.last_name), ', '), ''), ISNULL(MAX(sheet.first_name), ''), (ISNULL(CONCAT(' ', MAX(sheet.middle_initial)), ''))) AS cempname,
                 CASE
                   WHEN LEN(ISNULL(MAX(sheet.ssn), '')) > 8 THEN
                     STUFF((STUFF(MAX(sheet.ssn), 4, 0, '-')), 7, 0, '-')
                   ELSE
                     MAX(sheet.ssn)
                 END AS cempno,
                 MAX(loan_out.fed_id) AS fed_id,
                 MAX(loan_out.corp_name) AS corp_name,
                 MAX(cli.am_customer_num) AS am_customer_num,
                 MAX(cli.am_customer_num) AS am_customer_num,
                 'FICA',
                 'MEDI',
                 'FUTA',
                 'SUTA',
                 'OTHER',
                 SUM(ISNULL(billed_tax_fica, 0)) AS billed_tax_FICA,
                 SUM(ISNULL(billed_tax_medi, 0)) AS billed_tax_MEDI,
                 SUM(ISNULL(billed_tax_futa, 0)) AS billed_tax_FUTA,
                 SUM(ISNULL(billed_tax_suta, 0)) AS billed_tax_SUTA,
                 SUM(ISNULL(billed_tax_other, 0)) AS billed_tax_OTHER,
                 SUM(ISNULL(tax_fica, 0)) AS tax_FICA,
                 SUM(ISNULL(tax_medi, 0)) AS tax_MEDI,
                 SUM(ISNULL(tax_futa, 0)) AS tax_FUTA,
                 SUM(ISNULL(tax_suta, 0)) AS tax_SUTA,
                 SUM(ISNULL(tax_other, 0)) AS tax_OTHER,
                 SUM(ISNULL(billed_tax_fica, 0)) - SUM(ISNULL(tax_fica, 0)) AS diff_FICA,
                 SUM(ISNULL(billed_tax_medi, 0)) - SUM(ISNULL(tax_medi, 0)) AS diff_MEDI,
                 SUM(ISNULL(billed_tax_futa, 0)) - SUM(ISNULL(tax_futa, 0)) AS diff_FUTA,
                 SUM(ISNULL(billed_tax_suta, 0)) - SUM(ISNULL(tax_suta, 0)) AS diff_SUTA,
                 SUM(ISNULL(billed_tax_other, 0)) - SUM(ISNULL(tax_other, 0)) AS diff_OTHER,
                 @SWGV_username AS AM_cReportUser,
                 eor.corp_name AS AM_cCompany,
                 @SWGV_reportTitle AS AM_cTitle,
                 CASE
                   WHEN @pPrintParams = 1 THEN
                     @SWGV_paramStr
                   ELSE
                     ''
                 END
      FROM       #tmpKeys
      INNER JOIN CapsPay.Ps_Pay_Sheet sheet ON #tmpkeys.idpay_sheet = sheet.pay_sheet_id
                                               AND sheet.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group invg ON invg.invoice_group_id = sheet.invoice_group_id
                                                  AND 0 = invg.is_deleted
      INNER JOIN CapsPay.Aa_Eor eor ON eor.eor_id = invg.eor_id
                                       AND eor.is_deleted = 0
      INNER JOIN CapsPay.Cl_Client cli ON cli.client_id = invg.client_id
                                          AND cli.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project proj ON proj.project_id = invg.project_id
                                            AND proj.is_deleted = 0
      LEFT JOIN  CapsPay.Eo_Eor_Loan_Out_Corp loan_out ON loan_out.eor_loan_out_corp_id = sheet.eor_loan_out_corp_id
      LEFT JOIN  (SELECT     #tmpkeys2.idpay_sheet,
                             CASE
                               WHEN @pShowAdjustment >= 1 THEN
                                 ISNULL(MAX(CONVERT(SMALLINT, tcha.is_void_check)), 0)
                               ELSE
                                 0
                             END AS is_void_check,
                             CASE
                               WHEN @pShowAdjustment >= 1 THEN
                                 ISNULL(MAX(CONVERT(SMALLINT, tcha.is_negative_adjustment)), 0)
                               ELSE
                                 0
                             END AS is_negative_adjustment,
                             MAX(payment_status) AS payment_status,
                             MIN(ISNULL(CAST(pay.check_number AS VARCHAR(30)), 'N/A')) AS check_number
                  FROM       #tmpKeys2
                  INNER JOIN CapsPay.Ps_Payment pay ON #tmpkeys2.idpay_sheet = pay.pay_sheet_id
                                                       AND pay.is_deleted = 0
                  LEFT JOIN  CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = pay.timecard_header_void_id
                                                               AND tch.is_deleted = 0
                  LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                           AND tcha.is_deleted = 0
                  GROUP      BY
                   #tmpkeys2.idpay_sheet) payment ON sheet.pay_sheet_id = payment.idpay_sheet
                                                     AND #tmpkeys.is_void_check = payment.is_void_check
                                                     AND #tmpkeys.is_negative_adjustment = payment.is_negative_adjustment
      LEFT JOIN  (SELECT idpay_sheet,
                         is_void_check,
                         is_negative_adjustment,
                         SUM(CASE
                               WHEN tx_code = 'FICA' THEN
                                 ISNULL(tx_amount, 0)
                               ELSE
                                 0
                             END) AS billed_tax_FICA,
                         SUM(CASE
                               WHEN tx_code = 'MEDI' THEN
                                 ISNULL(tx_amount, 0)
                               ELSE
                                 0
                             END) AS billed_tax_MEDI,
                         SUM(CASE
                               WHEN tx_code = 'FUTA' THEN
                                 ISNULL(tx_amount, 0)
                               ELSE
                                 0
                             END) AS billed_tax_FUTA,
                         SUM(CASE
                               WHEN tx_code = 'SUTA' THEN
                                 ISNULL(tx_amount, 0)
                               ELSE
                                 0
                             END) AS billed_tax_SUTA,
                         SUM(CASE
                               WHEN tx_code = 'OTHER' THEN
                                 ISNULL(tx_amount, 0)
                               ELSE
                                 0
                             END) AS billed_tax_OTHER
                  FROM   #tmpTx
                  GROUP  BY
                   idpay_sheet,
                   is_void_check,
                   is_negative_adjustment) billing ON sheet.pay_sheet_id = billing.idpay_sheet
                                                      AND #tmpkeys.is_void_check = billing.is_void_check
                                                      AND #tmpkeys.is_negative_adjustment = billing.is_negative_adjustment
      LEFT JOIN  (SELECT idpay_sheet,
                         is_void_check,
                         is_negative_adjustment,
                         SUM(CASE
                               WHEN tx_code = 'FICA' THEN
                                 ISNULL(tx_amount, 0)
                               ELSE
                                 0
                             END) AS tax_FICA,
                         SUM(CASE
                               WHEN tx_code = 'MEDI' THEN
                                 ISNULL(tx_amount, 0)
                               ELSE
                                 0
                             END) AS tax_MEDI,
                         SUM(CASE
                               WHEN tx_code = 'FUTA' THEN
                                 ISNULL(tx_amount, 0)
                               ELSE
                                 0
                             END) AS tax_FUTA,
                         SUM(CASE
                               WHEN tx_code = 'SUTA' THEN
                                 ISNULL(tx_amount, 0)
                               ELSE
                                 0
                             END) AS tax_SUTA,
                         SUM(CASE
                               WHEN tx_code = 'OTHER' THEN
                                 ISNULL(tx_amount, 0)
                               ELSE
                                 0
                             END) AS tax_OTHER
                  FROM   #tmpTx2
                  GROUP  BY
                   idpay_sheet,
                   is_void_check,
                   is_negative_adjustment) payroll ON sheet.pay_sheet_id = payroll.idpay_sheet
                                                      AND #tmpkeys.is_void_check = payroll.is_void_check
                                                      AND #tmpkeys.is_negative_adjustment = payroll.is_negative_adjustment
      GROUP      BY
        eor.corp_name,
        #tmpkeys.is_void_check,
        #tmpkeys.is_negative_adjustment,
        #tmpkeys.idpay_sheet

      --
      --  final sorted resultset
      --
      SELECT *
      FROM   #treport
      ORDER  BY
        am_ccompany,
        CASE
          WHEN @pAggregateBy = 'Project' THEN
            project_name
          WHEN @pAggregateBy = 'Client' THEN
            client_name
          ELSE -- employee
            CASE
              WHEN @pOrderBy = 'Name' THEN
                cempname
              WHEN @pOrderBy = 'SSN' THEN
                cempno
              ELSE
                cempname
            END
        END,
        CASE
          WHEN @pOrderBy = 'Name' THEN
            cempname
          WHEN @pOrderBy = 'SSN' THEN
            cempno
          ELSE
            cempname
        END,
        CASE
          WHEN @pAggregateBy = 'Employee' THEN
            CAST(check_date AS VARCHAR)
          ELSE
            check_no
        END,
        check_no,
        check_date,
        is_negative_adjustment DESC,
        nf001amt

      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables   
      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpKeys

      IF OBJECT_ID('tempdb..#tmpKeys2') IS NOT NULL
        DROP TABLE #tmpKeys2

      IF OBJECT_ID('tempdb..#tmpTx') IS NOT NULL
        DROP TABLE #tmpTx

      IF OBJECT_ID('tempdb..#tmpTx2') IS NOT NULL
        DROP TABLE #tmpTx2

      IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport
  ----------------------------------------------------------------------------------------------------
  END

GO 
