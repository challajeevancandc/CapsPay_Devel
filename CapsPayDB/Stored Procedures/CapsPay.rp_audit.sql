SET QUOTED_IDENTIFIER ON;

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[rp_audit] @pCorp             VARCHAR(50),
                                     @pClient_from      VARCHAR(50),
                                     @pClient_to        VARCHAR(50),
                                     @pProject_from     VARCHAR(50),
                                     @pProject_to       VARCHAR(50),
                                     @pInvoiceDate_from VARCHAR(50),
                                     @pInvoiceDate_to   VARCHAR(50),
                                     @pAggregateBy      VARCHAR(50),
                                     @pInvoiceState     SMALLINT,--  0 = sent to A/C; 1 = finalized only, but not sent to A/C; 2 = unfinalized; 3 = don't care (default)
                                     @pShowAdjustment   SMALLINT,-- 0 - exclude, 1 - include (default), 2 - adjustments only
                                     @pPrintParams      SMALLINT,
                                     @peor              BIGINT,
                                     @pUserId           BIGINT
AS
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
      -- Development
      DECLARE @Swgv_Paramstr VARCHAR(8000)
	 DECLARE @Sql NVARCHAR(MAX)

      IF isnull(CONVERT(VARCHAR, @Peor), '') = '' -- running from iReports/CR, not Application
        BEGIN
            SET @Pcorp = '57' -- set to 57 when finished Dev - used for faster 'Database Verify'    
            SET @Pclient_From = NULL
            SET @Pclient_To = NULL
            SET @Pproject_From = NULL
            SET @Pproject_To = NULL
            SET @Pinvoicedate_From = '2013-01-01'
            SET @Pinvoicedate_To = '2013-03-31'
            SET @Paggregateby = 'Invoice'
            SET @Pinvoicestate = 1
            SET @Puserid =(SELECT security_user_id
                           FROM   Capspay.Sys_Security_User
                           WHERE  user_id = 'manusd'
                                  AND is_deleted = 0)
        END

	   --Handling empty string and zeoroes
        IF @pCorp = ''
            SET @pCorp = NULL;
        IF @pClient_from = ''
            SET @pClient_from = NULL;
        IF @pClient_to = ''
            SET @pClient_to = NULL;
        IF @pProject_from = ''
            SET @pProject_from = NULL;
        IF @pProject_to = ''
            SET @pProject_to = NULL;
        IF @pInvoiceDate_from = ''
            SET @pInvoiceDate_from = NULL;
        IF @pInvoiceDate_to = ''
            SET @pInvoiceDate_to = NULL;
        IF @pAggregateBy = ''
            SET @pAggregateBy = NULL;
        IF @pInvoiceState = ''
            SET @pInvoiceState = NULL;
        IF @pShowAdjustment = ''
            SET @pShowAdjustment = NULL;
        IF @pPrintParams = ''
            SET @pPrintParams = NULL;
        IF @peor = ''
            SET @peor = NULL;
        IF @pUserId = ''
            SET @pUserId = NULL;


		  IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
		  DROP TABLE #tmp_client_id

		  IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
		  DROP TABLE #tmp_project_id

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

      --  check for valid parameters
      IF @Paggregateby IS NULL
        SET @Paggregateby = 'Invoice'

      IF @Pshowadjustment IS NULL
        SET @Pshowadjustment = 1 -- include

      IF @Pinvoicestate IS NULL
        SET @Pinvoicestate = 0 -- sent to AM only

      IF @Pprintparams IS NULL
        SET @Pprintparams = 1

      --  Parameter/criteria string
      SET @Swgv_Paramstr = ''

      IF @Pcorp IS NOT NULL
        SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Corp: ', (SELECT corp_name
                                                               FROM   Capspay.Aa_Eor
                                                               WHERE  eor_id = @Pcorp), ';    ')

      IF @Pclient_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Client: ', @Pclient_From)

            IF @Pclient_To IS NOT NULL
               AND @Pclient_To != @Pclient_From
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', @Pclient_To, ';    ')
            ELSE
              SET @Swgv_Paramstr =concat(@Swgv_Paramstr, ';    ')
        END

      IF @Pproject_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Project: ', @Pproject_From)

            IF @Pproject_To IS NOT NULL
               AND @Pproject_To != @Pproject_From
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', @Pproject_To, ';    ')
            ELSE
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')
        END

      IF @Pinvoicedate_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Invoice Date: ', format(CAST(@Pinvoicedate_From AS DATE), 'MM/dd/yyyy'))

            IF @Pinvoicedate_To IS NOT NULL
               AND @Pinvoicedate_To != @Pinvoicedate_From
              SET @Swgv_Paramstr =concat(@Swgv_Paramstr, ' to ', format(CAST(@Pinvoicedate_To AS DATE), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')
        END

      IF @Pinvoicestate IS NOT NULL
        SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Invoice State: ', CASE @Pinvoicestate
                                                                         WHEN 0 THEN
                                                                           'Sent To Accounting'
                                                                         WHEN 1 THEN
                                                                           'Finalized, Not Sent To Accounting'
                                                                         WHEN 2 THEN
                                                                           'Not Finalized'
                                                                         ELSE
                                                                           '?'
                                                                       END, ';    ')

      IF @Paggregateby IS NOT NULL
        SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Aggregate By: ', @Paggregateby, ';    ')

      IF @Pshowadjustment IS NOT NULL
        SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Adjustments: ', (CASE @Pshowadjustment
                                                                        WHEN 0 THEN
                                                                          'Exclude'
                                                                        WHEN 1 THEN
                                                                          'Include'
                                                                        WHEN 2 THEN
                                                                          'Adjustments only'
                                                                      END), ';    ')

      --  Temp tables 
      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#tmpTx') IS NOT NULL
        DROP TABLE #tmptx

      IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport

      CREATE TABLE #tmptx
        (
           idtable              BIGINT IDENTITY,
           invoice_id           BIGINT,
           taxable_gross        DECIMAL(20, 2),
           corporate_gross      DECIMAL(20, 2),
           non_taxable_gross    DECIMAL(20, 2),
           misc_gross           DECIMAL(20, 2),
           total_gross          DECIMAL(20, 2),
           total_union_fringes  DECIMAL(20, 2),
           total_employer_taxes DECIMAL(20, 2),
           total_wc             DECIMAL(20, 2),
           total_handling_fees  DECIMAL(20, 2),
           total_other_fees     DECIMAL(20, 2),
           PRIMARY KEY(idtable)
        )

      --  Grab all the keys
      SELECT     DISTINCT
                 ig.invoice_group_id,
                 inv.invoice_id,
                 cl.client_name AS Client_Name,
                 proj.proj_name AS Proj_Name,
                 inv.invoice_num AS invoice_number,
                 STUFF((SELECT DISTINCT
                               concat(',', ipb.batch_id)
                        FROM   Capspay.Pa_Batch ipb
                        WHERE  inv.invoice_id = ipb.invoice_id
                               AND ipb.is_deleted = 0
                        FOR Xml Path ('')), 1, 1, '') AS batches
      INTO       #tmpkeys
      FROM       Capspay.Pr_Invoice_Group ig
      INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                        AND pb.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON ig.project_id = proj.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                         AND cl.is_deleted = 0
      WHERE      ig.eor_id = isnull(@Pcorp, ig.eor_id)
                 AND (@Pclient_From IS NULL
                       OR (cl.Client_Id IN (SELECT * FROM #tmp_client_id)))
                 AND (@Pproject_From IS NULL
                       OR (proj.Project_Id IN (SELECT * FROM #tmp_project_id)))
                 AND (@Pinvoicedate_From IS NULL
                       OR (ig.pay_date >= @Pinvoicedate_From
                           AND ig.pay_date <= @Pinvoicedate_To))
                 AND ((@Pshowadjustment = 0
                       AND pb.batch_type != 'Adjustment') -- exclude adjustments 
                       OR (@Pshowadjustment = 2
                           AND pb.batch_type = 'Adjustment') -- adjustments only
                       OR (@Pshowadjustment = 1)-- include (default)
                     )
                 AND ((@Pinvoicestate = 0
                       AND ig.is_sent_to_accounting = 1) -- sent to A/C 
                       OR (@Pinvoicestate = 1
                           AND (ig.is_finalized = 1
                                AND ig.is_sent_to_accounting = 0)) -- finalized only
                       OR (@Pinvoicestate = 2
                           AND ig.is_finalized = 0) -- unfinalized
                       OR (@Pinvoicestate = 3)-- don't care
                     )
                 AND ig.is_deleted = 0

      --  Invoice totals
      --  gross pay (excl misc)
      INSERT #tmptx
             (invoice_id,
              taxable_gross,
              corporate_gross,
              non_taxable_gross,
              misc_gross,
              total_gross,
              total_union_fringes,
              total_employer_taxes,
              total_wc,
              total_handling_fees,
              total_other_fees)
      SELECT invoice_id,
             SUM(taxable_gross) AS taxable_gross,
             SUM(corporate_gross) AS corporate_gross,
             SUM(non_taxable_gross) AS non_taxable_gross,
             CAST(0 AS DECIMAL(20, 2)) AS misc_gross,
             SUM(total_gross) AS total_gross,
             CAST(0 AS DECIMAL(20, 2)) AS total_union_fringes,
             CAST(0 AS DECIMAL(20, 2)) AS total_employer_taxes,
             CAST(0 AS DECIMAL(20, 2)) AS total_wc,
             CAST(0 AS DECIMAL(20, 2)) AS total_handling_fees,
             CAST(0 AS DECIMAL(20, 2)) AS total_other_fees
      FROM   (SELECT     #tmpkeys.invoice_id,
                         CASE
                           WHEN payType.is_taxable = 1
                                AND iif(emp.employee_type_id = 2, 1, 0) = 0 THEN
                             isnull(tcg.g_gross, 0)
                           ELSE
                             0
                         END AS taxable_gross,
                         CASE
                           WHEN payType.is_taxable = 1
                                AND iif(emp.employee_type_id = 2, 1, 0) = 1 THEN
                             isnull(tcg.g_gross, 0)
                           ELSE
                             0
                         END AS corporate_gross,
                         CASE
                           WHEN payType.is_taxable = 0 THEN
                             isnull(tcg.g_gross, 0)
                           ELSE
                             0
                         END AS non_taxable_gross,
                         isnull(tcg.g_gross, 0) AS total_gross
              FROM       #tmpkeys
              INNER JOIN Capspay.Pa_Batch pb ON #tmpkeys.invoice_id = pb.invoice_id
                                                AND pb.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Header tch ON pb.batch_id = tch.batch_id
                                                           AND tch.is_deleted = 0
              INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                          AND tcg.is_deleted = 0
              INNER JOIN Capspay.Pr_Pay_Type payType ON tcg.pay_type_id = payType.pay_type_id
              INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                        AND emp.is_deleted = 0
              UNION ALL
              SELECT     #tmpkeys.invoice_id,
                         CASE
                           WHEN payType.is_taxable = 1
                                AND iif(emp.employee_type_id = 2, 1, 0) = 0 THEN
                             isnull(tcg.expense_amount, 0)
                           ELSE
                             0
                         END AS taxable_gross,
                         CASE
                           WHEN payType.is_taxable = 1
                                AND iif(emp.employee_type_id = 2, 1, 0) = 1 THEN
                             isnull(tcg.expense_amount, 0)
                           ELSE
                             0
                         END AS corporate_gross,
                         CASE
                           WHEN payType.is_taxable = 0 THEN
                             isnull(tcg.expense_amount, 0)
                           ELSE
                             0
                         END AS non_taxable_gross,
                         isnull(tcg.expense_amount, 0) AS total_gross
              FROM       #tmpkeys
              INNER JOIN Capspay.Pa_Batch pb ON #tmpkeys.invoice_id = pb.invoice_id
                                                AND pb.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Header tch ON pb.batch_id = tch.batch_id
                                                           AND tch.is_deleted = 0
              INNER JOIN CapsPay.vw_tc_expense tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                   AND tcg.is_deleted = 0
              INNER JOIN Capspay.Pr_Pay_Type payType ON tcg.pay_type_id = payType.pay_type_id
              INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                        AND emp.is_deleted = 0
              UNION ALL
              SELECT     #tmpkeys.invoice_id,
                         CASE
                           WHEN payType.is_taxable = 1
                                AND iif(emp.employee_type_id = 2, 1, 0) = 0 THEN
                             isnull(tcg.other_pay_total_gross, 0)
                           ELSE
                             0
                         END AS taxable_gross,
                         CASE
                           WHEN payType.is_taxable = 1
                                AND iif(emp.employee_type_id = 2, 1, 0) = 1 THEN
                             isnull(tcg.other_pay_total_gross, 0)
                           ELSE
                             0
                         END AS corporate_gross,
                         CASE
                           WHEN payType.is_taxable = 0 THEN
                             isnull(tcg.other_pay_total_gross, 0)
                           ELSE
                             0
                         END AS non_taxable_gross,
                         isnull(tcg.other_pay_total_gross, 0) AS total_gross
              FROM       #tmpkeys
              INNER JOIN Capspay.Pa_Batch pb ON #tmpkeys.invoice_id = pb.invoice_id
                                                AND pb.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Header tch ON pb.batch_id = tch.batch_id
                                                           AND tch.is_deleted = 0
              INNER JOIN CapsPay.vw_Tc_Other_Pay tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                     AND tcg.is_deleted = 0
              INNER JOIN Capspay.Pr_Pay_Type payType ON tcg.pay_type_id = payType.pay_type_id
              INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                        AND emp.is_deleted = 0) AS a
      GROUP  BY
        invoice_id

      --  gross misc pay
      INSERT #tmptx
             (invoice_id,
              misc_gross)
      SELECT     #tmpkeys.invoice_id,
                 SUM(isnull(amount, 0)) AS misc_gross
      FROM       #tmpkeys
      INNER JOIN Capspay.Pa_Batch pb ON #tmpkeys.invoice_id = pb.invoice_id
                                        AND pb.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON pb.batch_id = tch.batch_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Billing_Deduction billing ON tch.timecard_header_id = billing.timecard_header_id
                                                                  AND billing.is_deleted = 0
      GROUP      BY
        #tmpkeys.invoice_id

      --  TC billing (taxes, wc, fees)
      INSERT #tmptx
             (invoice_id,
              total_employer_taxes,
              total_wc,
              total_handling_fees,
              total_other_fees)
      SELECT     #tmpkeys.invoice_id,
                 SUM(CASE
                       WHEN billing.line_type IN('T') THEN
                         isnull(billing.amount, 0)
                       ELSE
                         0
                     END) AS total_employer_taxes,
                 SUM(CASE
                       WHEN billing.line_type IN('W') THEN
                         isnull(billing.amount, 0)
                       ELSE
                         0
                     END) AS total_wc,
                 SUM(CASE
                       WHEN billing.line_type IN('F', 'R') THEN
                         isnull(billing.amount, 0)
                       ELSE
                         0
                     END) AS total_handling_fees,
                 SUM(CASE
                       WHEN NOT(billing.line_type IN('T', 'W', 'D', 'F', 'R')) THEN
                         isnull(billing.amount, 0)
                       ELSE
                         0
                     END) AS total_other_fees
      FROM       #tmpkeys
      INNER JOIN Capspay.Pa_Batch pb ON #tmpkeys.invoice_id = pb.invoice_id
                                        AND pb.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON pb.batch_id = tch.batch_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Vw_Timecard_Billing billing ON tch.timecard_header_id = billing.timecard_header_id
                                                        AND billing.is_deleted = 0
      GROUP      BY
        #tmpkeys.invoice_id

      --  TC fringe
      INSERT #tmptx
             (invoice_id,
              total_union_fringes)
      SELECT     #tmpkeys.invoice_id,
                 SUM(isnull(billing.fringe_amount, 0)) AS total_union_fringes
      FROM       #tmpkeys
      INNER JOIN Capspay.Pa_Batch pb ON #tmpkeys.invoice_id = pb.invoice_id
                                        AND pb.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON pb.batch_id = tch.batch_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Tc_Fringe billing ON tch.timecard_header_id = billing.timecard_header_id
                                              AND billing.is_deleted = 0
      INNER JOIN Capspay.Fr_Fringe_Line frLine ON billing.fr_fringe_line_id = frLine.fr_fringe_line_id
                                                  AND frLine.is_bill_to_client = 1 AND frLine.Is_Info_Only=0
      INNER JOIN Capspay.Fr_Fringe_Type frType ON frLine.fr_fringe_type_id = frType.fr_fringe_type_id
      WHERE      (frType.is_holiday = 0
                  AND frType.is_vacation = 0)
      GROUP      BY
        #tmpkeys.invoice_id

      --  batch billing
      INSERT #tmptx
             (invoice_id,
              total_other_fees)
      SELECT     #tmpkeys.invoice_id,
                 SUM(isnull(billing.amount, 0)) AS total_other_fees
      FROM       #tmpkeys
      INNER JOIN Capspay.Pa_Batch pb ON #tmpkeys.invoice_id = pb.invoice_id
                                        AND pb.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch_Billing billing ON pb.batch_id = billing.batch_id
                                                     AND billing.is_deleted = 0
      GROUP      BY
        #tmpkeys.invoice_id

      --  Aggregated results
      CREATE TABLE #treport
        (
           client_name          VARCHAR(100),
           project_name         VARCHAR(75),
           invoice_id           BIGINT,
           batches              VARCHAR(1000),
           invoice_number       VARCHAR(20),
           am_customer_num      VARCHAR(25),
           invoice_date         DATE,
           taxable_gross        DECIMAL(20, 2),
           corporate_gross      DECIMAL(20, 2),
           non_taxable_gross    DECIMAL(20, 2),
           misc_gross           DECIMAL(20, 2),
           total_gross          DECIMAL(20, 2),
           total_union_fringes  DECIMAL(20, 2),
           total_employer_taxes DECIMAL(20, 2),
           total_wc             DECIMAL(20, 2),
           total_handling_fees  DECIMAL(20, 2),
           total_other_fees     DECIMAL(20, 2),
           -- additional columns for AM variables
           am_creportuser       VARCHAR(50),
           am_ccompany          VARCHAR(100),
           am_ctitle            VARCHAR(50),
           paramstr             VARCHAR(255)
        )

      INSERT #treport
             (client_name,
              project_name,
              invoice_id,
              batches,
              invoice_number,
              am_customer_num,
              invoice_date,
              taxable_gross,
              corporate_gross,
              non_taxable_gross,
              misc_gross,
              total_gross,
              total_union_fringes,
              total_employer_taxes,
              total_wc,
              total_handling_fees,
              total_other_fees,
              am_creportuser,
              am_ccompany,
              am_ctitle,
              paramstr)
      SELECT     #tmpkeys.client_name AS Client_Name,
                 #tmpkeys.proj_name AS project_name,
                 #tmpkeys.invoice_id,
                 #tmpkeys.batches,
                 #tmpkeys.invoice_number,
                 cl.am_customer_num,
                 ig.pay_date,
                 SUM(taxable_gross) AS taxable_gross,
                 SUM(corporate_gross) AS corporate_gross,
                 SUM(non_taxable_gross) AS non_taxable_gross,
                 SUM(misc_gross) AS misc_gross,
                 SUM(total_gross) AS total_gross,
                 SUM(total_union_fringes) AS total_union_fringes,
                 SUM(total_employer_taxes) AS total_employer_taxes,
                 SUM(total_wc) AS total_wc,
                 SUM(total_handling_fees) AS total_handling_fees,
                 SUM(total_other_fees) AS total_other_fees,
                 concat(isnull((MAX(usr.first_name)), ''), ' ', isnull((MAX(usr.last_name)), '')) AS AM_cReportUser,
                 eor.corp_name AS AM_cCompany,
                 'Month-End Audit Report' AS AM_cTitle,
                 CASE
                   WHEN @Pprintparams = 1 THEN
                     @Swgv_Paramstr
                   ELSE
                     ''
                 END
      FROM       #tmpkeys
      INNER JOIN Capspay.Pr_Invoice inv ON #tmpkeys.invoice_id = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id
                                                AND ig.is_deleted = 0
      INNER JOIN Capspay.Aa_Eor eor ON ig.eor_id = eor.eor_id
                                       AND eor.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                         AND cl.is_deleted = 0
      INNER JOIN(SELECT #tmptx.invoice_id,
                        SUM(taxable_gross) AS taxable_gross,
                        SUM(corporate_gross) AS corporate_gross,
                        SUM(non_taxable_gross) AS non_taxable_gross,
                        SUM(misc_gross) AS misc_gross,
                        SUM(total_gross) AS total_gross,
                        SUM(total_union_fringes) AS total_union_fringes,
                        SUM(total_employer_taxes) AS total_employer_taxes,
                        SUM(total_wc) AS total_wc,
                        SUM(total_handling_fees) AS total_handling_fees,
                        SUM(total_other_fees) AS total_other_fees
                 FROM   #tmptx
                 GROUP  BY
                  #tmptx.invoice_id) tx ON inv.invoice_id = tx.invoice_id
      LEFT JOIN  Capspay.Sys_Security_User usr ON usr.security_user_id = @Puserid
      GROUP      BY
        #tmpkeys.invoice_id,
        #tmpkeys.client_name,
        #tmpkeys.proj_name,
        #tmpkeys.batches,
        #tmpkeys.invoice_number,
        cl.am_customer_num,
        ig.pay_date,
        eor.corp_name

      --  final sorted resultset
      SELECT client_name,
             project_name,
             invoice_id AS idInvoice,
             batches,
             invoice_number,
             am_customer_num,
             format(invoice_date, 'M/d/yy') AS invoice_date,
             taxable_gross,
             corporate_gross,
             non_taxable_gross,
             misc_gross,
             total_gross,
             total_union_fringes,
             total_employer_taxes,
             total_wc,
             total_handling_fees,
             total_other_fees,
             am_creportuser,
             am_ccompany,
             am_ctitle,
             paramstr
      FROM   #treport
      ORDER  BY
        am_ccompany,
        invoice_number

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#tmpTx') IS NOT NULL
        DROP TABLE #tmptx

      IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport
  END

Go 
