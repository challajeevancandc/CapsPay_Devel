SET Quoted_identifier ON

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[rp_revenue] @Pcorp             VARCHAR(50),
                                    @Pclient_From      VARCHAR(50),
                                    @Pclient_To        VARCHAR(50),
                                    @Pproject_From     VARCHAR(50),
                                    @Pproject_To       VARCHAR(50),
                                    @Pinvoicedate_From VARCHAR(50),
                                    @Pinvoicedate_To   VARCHAR(50),
                                    @Paggregateby      VARCHAR(50),
                                    @Pradiobutton      VARCHAR(50),-- Include subtotals? (for csv/xls output)
                                    @Pinvoicestate     SMALLINT,-- 0 - sent to A/C; 1 - finalized only, but not sent to A/C; 2 - unfinalized; 3 - any state
                                    @Pprintparams      SMALLINT,
                                    @Peor              BIGINT,
                                    @Puserid           BIGINT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;
      -- Development
      DECLARE @V_Param_String VARCHAR(8000)
      DECLARE @V_User_Name VARCHAR(8000)
      DECLARE @V_Logo_Path VARCHAR(8000)
      DECLARE @V_Corp_Name VARCHAR(8000)
      DECLARE @V_Report_Title VARCHAR(8000)
	 DECLARE @Sql NVARCHAR(Max);

      IF isnull(CONVERT(VARCHAR, @Peor), '') = '57' -- running from iReports/CR, not Application
        BEGIN
            SET @Pcorp = '3'
            SET @Pclient_From = NULL
            SET @Pclient_To = NULL
            SET @Pproject_From = NULL
            SET @Pproject_To = NULL
            SET @Pinvoicedate_From = '2014-01-01'
            SET @Pinvoicedate_To = '2014-01-31'
            SET @Paggregateby = 'GL Account with Invoice'
            SET @Pradiobutton = 0 -- Include subtotals? (for csv/xls output)
            SET @Pinvoicestate = 0
            SET @Puserid = 8
        END

	   IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
	   DROP TABLE #tmp_client_id
	   IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
	   DROP TABLE #tmp_project_id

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



      --  check parameters
      --  default aggregation
      IF isnull((@Paggregateby), '') = ''
        SET @Paggregateby = 'GL Account'

      IF @Pinvoicestate IS NULL
        SET @Pinvoicestate = 0

      IF @Pprintparams IS NULL
        SET @Pprintparams = 1

      --  Parameter/criteria string
      SET @V_Param_String = ''

      IF @Pcorp IS NOT NULL
        SET @V_Param_String = concat(@V_Param_String, 'Corp: ', (SELECT corp_name
                                                               FROM   capspay.Aa_Eor
                                                               WHERE  eor_id = @Pcorp), ';    ')

      IF @Pclient_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Client: ', @Pclient_From)

            IF @Pclient_To IS NOT NULL
               AND @Pclient_To != @Pclient_From
              SET @V_Param_String = concat(@V_Param_String, ' to ', @Pclient_To, ';    ')
            ELSE
              SET @V_Param_String = concat(@V_Param_String, ';    ')
        END

      IF @Pproject_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Project: ', @Pproject_From)

            IF @Pproject_To IS NOT NULL
               AND @Pproject_To != @Pproject_From
              SET @V_Param_String = concat(@V_Param_String, ' to ', @Pproject_To, ';    ')
            ELSE
              SET @V_Param_String = concat(@V_Param_String, ';    ')
        END

      IF @Pinvoicedate_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Invoice Date: ', format(CONVERT(DATE, @Pinvoicedate_From), 'MM/dd/yyyy'))

            IF @Pinvoicedate_To IS NOT NULL
               AND @Pinvoicedate_To != @Pinvoicedate_From
              SET @V_Param_String = concat(@V_Param_String, ' to ', format(CONVERT(DATE, @Pinvoicedate_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Param_String = concat(@V_Param_String, ';    ')
        END

      IF @Pinvoicestate IS NOT NULL
        SET @V_Param_String = concat(@V_Param_String, 'Invoice State: ', CASE @Pinvoicestate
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
        SET @V_Param_String = concat(@V_Param_String, 'Aggregate By: ', @Paggregateby, ';    ')

      IF @Pradiobutton IS NOT NULL
        SET @V_Param_String = concat(@V_Param_String, 'Inculde Subtotals?: ', CASE @Pradiobutton
                                                                              WHEN 0 THEN
                                                                                'No'
                                                                              WHEN 1 THEN
                                                                                'Yes'
                                                                              ELSE
                                                                                'No'
                                                                            END, ';    ')

      -- Temp tables
      IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport

      IF OBJECT_ID('tempdb..#tmpTx') IS NOT NULL
        DROP TABLE #tmptx

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#tmpInv') IS NOT NULL
        DROP TABLE #tmpinv

      CREATE TABLE #treport
        (
           invoice_group  BIGINT,
           ctransno       VARCHAR(1000),
           cinvno         VARCHAR(50),
           dinvoice       DATE,
           crectype       VARCHAR(20) NULL,
           ccustno        VARCHAR(100) NULL,
           ccompany       VARCHAR(100) NULL,
           ctypename      VARCHAR(50) NULL,
           ctypedesc      VARCHAR(50) NULL,
           cacctid        VARCHAR(30) NULL,
           namount        DECIMAL(20, 2) NULL,
           -- additional columns for AM variables
           am_creportuser VARCHAR(50),
           am_ccompany    VARCHAR(50),
           am_ctitle      VARCHAR(50),
           paramstr       VARCHAR(255)
        )

      IF @Peor IS NULL
        BEGIN
            SELECT *
            FROM   #treport

            RETURN
        END

      CREATE TABLE #tmpkeys
        (
           Invoice_id      BIGINT,
           client_id       BIGINT,
           timecard_header_id     BIGINT,
           invoice_number VARCHAR(50),
           batch_id        BIGINT,
           wc_group_id     BIGINT
        )

      CREATE INDEX Ix_Invoice_id
        ON #tmpkeys(Invoice_id)

      CREATE INDEX Ix_timecard_header_id
        ON #tmpkeys(timecard_header_id)

      CREATE INDEX Ix_batch_id
        ON #tmpkeys(batch_id)

      CREATE INDEX Ix_wc_group_id
        ON #tmpkeys(wc_group_id)

      CREATE TABLE #tmpinv
        (
           Invoice_id      BIGINT,
           invoice_number VARCHAR(50),
           client_id       BIGINT,
           batches        VARCHAR(2000)
        )

      CREATE INDEX Ix_client_id
        ON #tmpinv(client_id)

      CREATE INDEX Ix_Invoice_id
        ON #tmpinv(Invoice_id)

      CREATE TABLE #tmptx
        (
           Invoice_id        BIGINT,
           timecard_header_id       BIGINT,
           category         VARCHAR(50),
           item_code        VARCHAR(50),
           item_description VARCHAR(50),
           sort_order       VARCHAR(50),
           account          VARCHAR(50),
           amount           DECIMAL(18, 2)
        )

      CREATE INDEX Ix_Invoice_id
        ON #tmptx(Invoice_id)

      CREATE INDEX Ix_timecard_header_id
        ON #tmptx(timecard_header_id)

      SET @V_User_Name = (SELECT concat(isnull((usr.first_name), ''), ' ', isnull((usr.last_name), ''))
                            FROM   CapsPay.Sys_Security_User usr
                            WHERE  usr.Security_User_Id = @Puserid)
      SET @V_Logo_Path = (SELECT logo_path
                             FROM   capspay.Aa_Eor
                             WHERE  eor_id = @Peor
                                    AND Is_Deleted = 0)
      SET @V_Corp_Name = (SELECT corp_name
                             FROM   capspay.Aa_Eor
                             WHERE  eor_id = @Pcorp
                                    AND Is_Deleted = 0)
      SET @V_Report_Title = 'Revenue Report'

            

      --  Grab the keys
      INSERT #tmpkeys
      SELECT     inv.Invoice_id,
                 cl.client_id,
                 tch.Timecard_Header_Id,
                 inv.invoice_num AS invoice_number,
                 pb.batch_id,
                 COALESCE(MAX(ig.wc_group_id), MAX(proj.wc_group_id), MAX(cl.wc_group_id)) AS wc_group_id
      FROM       capspay.Pr_Invoice_Group ig
      INNER JOIN capspay.Pr_Invoice inv ON ig.Invoice_group_id = inv.Invoice_group_id
                                   AND inv.is_deleted = 0
      INNER JOIN capspay.Pa_Batch pb ON inv.Invoice_id = pb.Invoice_id
                                   AND pb.is_deleted = 0
      LEFT JOIN  capspay.tc_timecard_header tch ON pb.batch_id = tch.batch_id
                                        AND tch.is_deleted = 0
      INNER JOIN capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                    AND proj.is_deleted = 0
      INNER JOIN capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                  AND cl.is_deleted = 0
      WHERE      ig.eor_id = isnull(@Pcorp, ig.eor_id)
                 AND (@Pclient_From IS NULL
                       OR (cl.Client_Id IN (SELECT client_id FROM #tmp_client_id)))
                 AND (@Pproject_From IS NULL
                       OR (proj.Project_Id IN (SELECT project_id FROM #tmp_project_id)))
                 AND (@Pinvoicedate_From IS NULL
                       OR (ig.pay_date >= @Pinvoicedate_From
                           AND ig.pay_date <= @Pinvoicedate_To))
                 AND ((@Pinvoicestate = 0
                       AND ig.is_sent_to_accounting = 1) -- sent to A/C 
                       OR (@Pinvoicestate = 1
                           AND (ig.is_finalized = 1
                                AND ig.is_sent_to_accounting = 0)) -- finalized only
                       OR (@Pinvoicestate = 2
                           AND ig.is_finalized = 0) -- unfinalized
                       OR (@Pinvoicestate = 3)-- any state
                     )
                 AND ig.is_deleted = 0
      GROUP      BY
        inv.Invoice_id,
        tch.timecard_header_id,
        cl.client_id,
        inv.invoice_num,
        pb.batch_id


      INSERT #tmpinv
      SELECT DISTINCT
             Invoice_id,
             invoice_number,
             MAX(client_id),
             STUFF((SELECT DISTINCT
                           concat(',', tmpKey.batch_id)
                    FROM   #tmpkeys tmpKey
                    WHERE  tmpKey.Invoice_id = #tmpkeys.Invoice_id
                    ORDER  BY
                     concat(',', tmpKey.batch_id)
                    FOR Xml Path ('')), 1, 1, '') AS batches
      FROM   #tmpkeys
      GROUP  BY
        Invoice_id,
        invoice_number


      --  Gross Pay
      INSERT #tmptx
SELECT Invoice_id,
       timecard_header_id,
       category,
       item_code,
       MAX(item_description),
       sort_order,
       account,
       SUM(amount) AS amount
FROM (
--Gross
      SELECT     #tmpkeys.Invoice_id,
                 tch.timecard_header_id,
                 '01-paytype' AS category,
                 isnull((payType.pay_type), '') AS item_code,
                 isnull((payType.description), '') AS item_description,
                 isnull((payType.pay_type), '') AS sort_order,
                 CASE
                   WHEN isnull(IIF(ps.Employee_Type_Id=2,1,0), 0) = 1 THEN
                     isnull(payType.rev_mask_corp, '4750-01-01')
                   ELSE
                     isnull(payType.rev_mask, '4010-01-01')
                 END AS account,
                 tcg.G_Gross AS amount
      FROM       #tmpkeys
      INNER JOIN capspay.tc_timecard_header tch ON #tmpkeys.timecard_header_id = tch.timecard_header_id
                                        AND tch.is_deleted = 0
      INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                              AND tcg.is_deleted = 0
      INNER JOIN capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                       AND ps.is_deleted = 0
      INNER JOIN capspay.Pr_Pay_Type payType ON tcg.pay_type_id = payType.pay_type_id
UNION ALL
--Expense
      SELECT     #tmpkeys.Invoice_id,
                 tch.timecard_header_id,
                 '01-paytype' AS category,
                 isnull((payType.pay_type), '') AS item_code,
                 isnull((payType.description), '') AS item_description,
                 isnull((payType.pay_type), '') AS sort_order,
                 CASE
                   WHEN isnull(IIF(ps.Employee_Type_Id=2,1,0), 0) = 1 THEN
                     isnull(payType.rev_mask_corp, '4750-01-01')
                   ELSE
                     isnull(payType.rev_mask, '4010-01-01')
                 END AS account,
                 tcg.Expense_Amount AS amount
      FROM       #tmpkeys
      INNER JOIN capspay.tc_timecard_header tch ON #tmpkeys.timecard_header_id = tch.timecard_header_id
                                        AND tch.is_deleted = 0
      INNER JOIN CapsPay.vw_tc_expense tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                              AND tcg.is_deleted = 0
      INNER JOIN capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                       AND ps.is_deleted = 0
      INNER JOIN capspay.Pr_Pay_Type payType ON tcg.pay_type_id = payType.pay_type_id
UNION ALL
--Other Pay
      SELECT     #tmpkeys.Invoice_id,
                 tch.timecard_header_id,
                 '01-paytype' AS category,
                 isnull((payType.pay_type), '') AS item_code,
                 isnull((payType.description), '') AS item_description,
                 isnull((payType.pay_type), '') AS sort_order,
                 CASE
                   WHEN isnull(IIF(ps.Employee_Type_Id=2,1,0), 0) = 1 THEN
                     isnull(payType.rev_mask_corp, '4750-01-01')
                   ELSE
                     isnull(payType.rev_mask, '4010-01-01')
                 END AS account,
                 tcg.Other_Pay_Total_Gross AS amount
      FROM       #tmpkeys
      INNER JOIN capspay.tc_timecard_header tch ON #tmpkeys.timecard_header_id = tch.timecard_header_id
                                        AND tch.is_deleted = 0
      INNER JOIN CapsPay.vw_Tc_Other_Pay tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                              AND tcg.is_deleted = 0
      INNER JOIN capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                       AND ps.is_deleted = 0
      INNER JOIN capspay.Pr_Pay_Type payType ON tcg.pay_type_id = payType.pay_type_id) AS a

      GROUP      BY
        Invoice_id,
        timecard_header_id,category,
        item_code,sort_order,
        account



      --  TC Billing (taxes)
      INSERT #tmptx
      SELECT     #tmpkeys.Invoice_id,
                 tch.timecard_header_id,
                 '02-feetype' AS category,
                 REPLACE((REPLACE((CASE
                                     WHEN is_local = 1 THEN
                                       concat(feeType.description, ' (', feeType.state, ')')
                                     WHEN is_state = 1 THEN
                                       concat(CapsPay.fn_regex_replace_gl_posting('%[0-9\-]%', '', feeType.tax_type), ' (', feeType.state, ')')
                                     ELSE
                                       CapsPay.fn_regex_replace_gl_posting('%[0-9\-]%', '', feeType.tax_type)
                                   END), 'ER_', '')), '_SC', '') AS item_code,
                 isnull((feeType.description), '') AS item_description,
                 isnull((feeType.tax_type), '') AS sort_order,
                 isnull(feeType.rev_gl_acct, '') AS account,
                 SUM(isnull(fee.amount, 0)) AS amount
      FROM       #tmpkeys
      INNER JOIN capspay.tc_timecard_header tch ON #tmpkeys.timecard_header_id = tch.timecard_header_id
                                        AND tch.is_deleted = 0
      INNER JOIN CapsPay.Vw_Timecard_Billing fee ON tch.timecard_header_id = fee.timecard_header_id
                                            AND fee.is_deleted = 0
      INNER JOIN capspay.Pr_Tax_Type feeType ON fee.tax_type_id = feeType.tax_type_id
                                        AND feeType.is_deleted = 0
      GROUP      BY
        #tmpkeys.Invoice_id,
        tch.timecard_header_id,
        REPLACE((REPLACE((CASE
                            WHEN is_local = 1 THEN
                              concat(feeType.description, ' (', feeType.state, ')')
                            WHEN is_state = 1 THEN
                              concat(CapsPay.fn_regex_replace_gl_posting('%[0-9\-]%', '', feeType.tax_type), ' (', feeType.state, ')')
                            ELSE
                              CapsPay.fn_regex_replace_gl_posting('%[0-9\-]%', '', feeType.tax_type)
                          END), 'ER_', '')), '_SC', ''),
        isnull((feeType.description), ''),isnull((feeType.tax_type), ''),
        isnull(feeType.rev_gl_acct, '')


      --  TC Billing (wc)
      INSERT #tmptx
      SELECT     #tmpkeys.Invoice_id,
                 tch.timecard_header_id,
                 '04-wctype' AS category,
                 'WC' AS item_code,
                 'Workers Compensation' AS item_description,
                 'zzz' AS sort_order,
                 CASE
                   WHEN isnull(wcGroup.rev_gl_acct, '') != '' THEN
                     wcGroup.rev_gl_acct
                   ELSE
                     '4310-01-01'
                 END AS account,
                 SUM(isnull(fee.amount, 0)) AS amount
      FROM       #tmpkeys
      INNER JOIN capspay.tc_timecard_header tch ON #tmpkeys.timecard_header_id = tch.timecard_header_id
                                        AND tch.is_deleted = 0
      INNER JOIN CapsPay.Tc_Timecard_Billing_Workers_Comp fee ON tch.timecard_header_id = fee.timecard_header_id
                                            AND fee.is_deleted = 0
      LEFT JOIN  capspay.Cf_Wc_Group wcGroup ON #tmpkeys.wc_group_id = wcGroup.wc_group_id
      GROUP      BY
        #tmpkeys.Invoice_id,
        tch.timecard_header_id,
        CASE
          WHEN isnull(wcGroup.rev_gl_acct, '') != '' THEN
            wcGroup.rev_gl_acct
          ELSE
            '4310-01-01'
        END


      --  TC Billing (fees)
      INSERT #tmptx
      SELECT     #tmpkeys.Invoice_id,
                 tch.timecard_header_id,
                 '02-feetype' AS category,
                 isnull((feeType.fee_type), '') AS item_code,
                 isnull((MAX(feeType.description)), '') AS item_description,
                 isnull((feeType.fee_type), '') AS sort_order,
                 isnull(COALESCE(glacc.Gl_Acct, acctype.Gl_Acct), '') AS account,
                 SUM((ROUND(fee.amount * isnull(feeGL.distribution, 100) / 100, 2))) AS amount
      FROM       #tmpkeys
      INNER JOIN capspay.tc_timecard_header tch ON #tmpkeys.timecard_header_id = tch.timecard_header_id
                                        AND tch.is_deleted = 0
      INNER JOIN CapsPay.Vw_Timecard_Billing fee ON tch.timecard_header_id = fee.timecard_header_id
                                            AND 0 = fee.is_deleted
      INNER JOIN capspay.Cf_Fee_Type feeType ON fee.fee_type_id = feeType.fee_type_id
      LEFT JOIN  capspay.Cf_Fee_Gl feeGL ON feeType.fee_type_id = feeGL.fee_type_id
	 LEFT JOIN CapsPay.Pr_Gl_Acct acctype ON acctype.Glacct_Id = feeType.Glacct_Id
	 LEFT JOIN CapsPay.Pr_Gl_Acct glacc ON glacc.Glacct_Id = feeGL.Glacct_Id
      GROUP      BY
        #tmpkeys.Invoice_id,
        tch.timecard_header_id,
        isnull((feeType.fee_type), ''),
        isnull(COALESCE(glacc.Gl_Acct, acctype.Gl_Acct), '')


      --  Billed PH&W
      INSERT #tmptx
      SELECT     #tmpkeys.Invoice_id,
                 tch.timecard_header_id,
                 '02-feetype' AS category,
                 isnull((frType.fringe_sub_type), '') AS item_code,
                 isnull((MAX(frType.description)), '') AS item_description,
                 isnull((frType.fringe_sub_type), '') AS sort_order,
                 isnull(frType.lia_gl_acct, '') AS account,
                 SUM(isnull(fee.fringe_amount, 0)) AS amount
      FROM       #tmpkeys
      INNER JOIN capspay.tc_timecard_header tch ON #tmpkeys.timecard_header_id = tch.timecard_header_id
                                        AND tch.is_deleted = 0
      INNER JOIN capspay.Tc_Fringe fee ON tch.timecard_header_id = fee.timecard_header_id
                                  AND fee.is_deleted = 0
      INNER JOIN capspay.Fr_Fringe_Line frLine ON fee.Fr_Fringe_Line_id = frLine.Fr_Fringe_Line_id
                                          AND frLine.is_bill_to_client = 1 AND frLine.Is_Info_Only=0
      INNER JOIN capspay.Fr_Fringe_Type frType ON frLine.Fr_Fringe_Type_id = frType.Fr_Fringe_Type_id
                                          AND frType.is_deleted = 0
      WHERE      (frType.is_holiday = 0
                  AND frType.is_vacation = 0)
      GROUP      BY
        #tmpkeys.Invoice_id,
        tch.timecard_header_id,
        isnull((frType.fringe_sub_type), ''),
        isnull(frType.lia_gl_acct, '')


      --  Fees (batch)
      INSERT #tmptx
      SELECT     #tmpinv.Invoice_id,
                 0 AS timecard_header_id,
                 '02-feetype' AS category,
                 isnull((feeType.fee_type), '') AS item_code,
                 isnull((MAX(feeType.description)), '') AS item_description,
                 isnull((feeType.fee_type), '') AS sort_order,
                 isnull(COALESCE(glacc.Gl_Acct, acctype.Gl_Acct), '') AS account,
                 SUM((ROUND(fee.amount * isnull(feeGL.distribution, 100) / 100, 2))) AS amount
      FROM       #tmpinv
      INNER JOIN capspay.Pa_Batch pb ON #tmpinv.Invoice_id = pb.Invoice_id
                                   AND pb.is_deleted = 0
      INNER JOIN capspay.Pa_Batch_Billing fee ON pb.batch_id = fee.batch_id
                                         AND 0 = fee.is_deleted
      INNER JOIN capspay.Cf_Fee_Type feeType ON fee.fee_type_id = feeType.fee_type_id
                                        AND feeType.is_deleted = 0
      LEFT JOIN  capspay.Cf_Fee_Gl feeGL ON feeType.fee_type_id = feeGL.fee_type_id
	 LEFT JOIN CapsPay.Pr_Gl_Acct acctype ON acctype.Glacct_Id = feeType.Glacct_Id
	 LEFT JOIN CapsPay.Pr_Gl_Acct glacc ON glacc.Glacct_Id = feeGL.Glacct_Id
      GROUP      BY
        #tmpinv.Invoice_id,
        isnull((feeType.fee_type), ''),
        isnull(COALESCE(glacc.Gl_Acct, acctype.Gl_Acct), '')


      --  Billable Deductions
      INSERT #tmptx
      SELECT     #tmpkeys.Invoice_id,
                 tch.timecard_header_id,
                 '03-dedtype' AS category,
                 isnull((dedType.deduction_type), '') AS item_code,
                 isnull((MAX(dedType.description)), '') AS item_description,
                 isnull((dedType.deduction_type), '') AS sort_order,
                 isnull(dedType.gl_acct, '') AS account,
                 SUM(dedfee.amount) AS amount
      FROM       #tmpkeys
      INNER JOIN capspay.tc_timecard_header tch ON #tmpkeys.timecard_header_id = tch.timecard_header_id
                                        AND tch.is_deleted = 0
      INNER JOIN CapsPay.Vw_Timecard_Billing dedfee ON tch.timecard_header_id = dedfee.timecard_header_id
                                               AND 0 = dedfee.is_deleted
      INNER JOIN capspay.Pr_Deduction_Type dedType ON dedfee.deduction_type_id = dedType.deduction_type_id
                                              AND 1 = dedType.is_billable_deduction
      GROUP      BY
        #tmpkeys.Invoice_id,
        tch.timecard_header_id,
        isnull((dedType.deduction_type), ''),
        isnull(dedType.gl_acct, '')


      --  output table
      INSERT #treport
      SELECT     CASE
                   WHEN @Paggregateby LIKE '%Invoice%' THEN
                     #tmpinv.Invoice_id
                   ELSE
                     0
                 END AS invoice,
                 CASE
                   WHEN @Paggregateby LIKE '%Invoice%' THEN
                     MAX(#tmpinv.batches)
                   ELSE
                     ''
                 END AS ctransno,
                 CASE
                   WHEN @Paggregateby LIKE '%Invoice%' THEN
                     MAX(#tmpinv.invoice_number)
                   ELSE
                     ''
                 END AS cinvno,
                 CASE
                   WHEN @Paggregateby LIKE '%Invoice%' THEN
                     format(MAX(ig.pay_date), 'M/d/yy')
                   ELSE
                     NULL
                 END AS dinvoice,
                 CASE
                   WHEN @Paggregateby = 'GL Account with Invoice' THEN
                     ''
                   ELSE
                     crectype
                 END AS crectype,
                 CASE
                   WHEN @Paggregateby LIKE '%Invoice%' THEN
                     MAX(cl.am_customer_num)
                   ELSE
                     ''
                 END AS ccustno,
                 CASE
                   WHEN @Paggregateby LIKE '%Invoice%' THEN
                     MAX(cl.client_name)
                   ELSE
                     ''
                 END AS ccompany,
                 CASE
                   WHEN @Paggregateby = 'GL Account with Invoice' THEN
                     ''
                   ELSE
                     ctypename
                 END AS ctypename,
                 CASE
                   WHEN @Paggregateby = 'GL Account with Invoice' THEN
                     ''
                   ELSE
                     ctypedesc
                 END AS ctypedesc,
                 account,
                 SUM(amount),
                 @V_User_Name AS AM_cReportUser,
                 eor.corp_name AS AM_cCompany,
                 @V_Report_Title AS AM_cTitle,
                 @V_Param_String AS paramStr
      FROM       #tmpinv
      INNER JOIN capspay.Pr_Invoice inv ON #tmpinv.Invoice_id = inv.Invoice_id
                                   AND inv.is_deleted = 0
      INNER JOIN capspay.Pr_Invoice_Group ig ON inv.Invoice_group_id = ig.Invoice_group_id
                                             AND ig.is_deleted = 0
      INNER JOIN capspay.Aa_Eor eor ON ig.eor_id = eor.eor_id
                               AND eor.is_deleted = 0
      INNER JOIN capspay.Cl_Client cl ON #tmpinv.client_id = cl.client_id
                                  AND cl.is_deleted = 0
      INNER JOIN(SELECT Invoice_id,
                        category AS crectype,
                        item_code AS ctypename,
                        item_description AS ctypedesc,
                        account,
                        SUM(amount) AS amount
                 FROM   #tmptx
                 GROUP  BY
                  #tmptx.Invoice_id,
                  category,
                  item_code,
                  item_description,
                  account) tx ON inv.Invoice_id = tx.Invoice_id
      GROUP      BY
        CASE
          WHEN @Paggregateby LIKE '%Invoice%' THEN
            #tmpinv.Invoice_id
          ELSE
            0
        END,
        CASE
          WHEN @Paggregateby = 'GL Account with Invoice' THEN
            ''
          ELSE
            crectype
        END,
        CASE
          WHEN @Paggregateby = 'GL Account with Invoice' THEN
            ''
          ELSE
            ctypename
        END,
        CASE
          WHEN @Paggregateby = 'GL Account with Invoice' THEN
            ''
          ELSE
            ctypedesc
        END,
        account,
        eor.corp_name


      SELECT invoice_group,
             ctransno,
             cinvno,
             format(dinvoice, 'M/d/yy') AS dinvoice,
             crectype,
             ccustno,
             ccompany,
             ctypename,
             ctypedesc,
             cacctid,
             namount,
             am_creportuser,
             am_ccompany,
             am_ctitle,
             paramstr
      FROM   #treport
      ORDER  BY
        am_ccompany,
        CASE
          WHEN @Paggregateby = 'GL Account with Invoice' THEN
            cacctid
          ELSE
            ''
        END,
        cinvno,
        CASE
          WHEN @Paggregateby = 'Pay Type' THEN
            crectype
          ELSE
            cacctid
        END,
        cacctid,
        crectype,
        ctypename

      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables
      IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport

      IF OBJECT_ID('tempdb..#tmpTx') IS NOT NULL
        DROP TABLE #tmptx

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#tmpInv') IS NOT NULL
        DROP TABLE #tmpinv
  ----------------------------------------------------------------------------------------------------
  END