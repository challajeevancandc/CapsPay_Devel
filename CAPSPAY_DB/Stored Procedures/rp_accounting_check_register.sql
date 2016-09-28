SET Quoted_identifier ON

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[rp_accounting_check_register] @pOffice           VARCHAR(50),
                                                         @pProductLine_from   VARCHAR(50),
                                                     @pProductLine_to     VARCHAR(50),
                                                     @pClient_from        VARCHAR(50),
                                                     @pClient_to          VARCHAR(50),
                                                     @pTaxState           VARCHAR(50),
                                                     @pLastName_from      VARCHAR(50),
                                                     @pLastName_to        VARCHAR(50),
                                                     @pBank_from          VARCHAR(50),
                                                     @pBank_to            VARCHAR(50),
                                                     @pInvoiceDate_from   VARCHAR(50),
                                                     @pInvoiceDate_to     VARCHAR(50),
                                                     @pCheckDate_from     VARCHAR(50),
                                                     @pCheckDate_to       VARCHAR(50),
                                                     @pFinalizedDate_from VARCHAR(50),
                                                     @pFinalizedDate_to   VARCHAR(50),
                                                     @pAggregateBy        VARCHAR(50),
                                                     @pInvoiceState       SMALLINT,-- 0 - sent to A/C; 1 - finalized only, but not sent to A/C; 2 - unfinalized
                                                     @peor                BIGINT,
                                                     @pUserId             BIGINT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;
	  /*



 EXEC [CapsPay].[rp_accounting_check_register] @pOffice           = NULL,
                                                         @pProductLine_from   = NULL,
                                                     @pProductLine_to     = NULL,
                                                     @pClient_from        = NULL,
                                                     @pClient_to          = NULL,
                                                     @pTaxState           = NULL,
                                                     @pLastName_from      = NULL,
                                                     @pLastName_to        = NULL,
                                                     @pBank_from          = NULL,
                                                     @pBank_to            = NULL,
                                                     @pInvoiceDate_from   = NULL,
                                                     @pInvoiceDate_to     = NULL,
                                                     @pCheckDate_from     = '2016-09-06',
                                                     @pCheckDate_to       = '2016-09-06',
                                                     @pFinalizedDate_from = NULL,
                                                     @pFinalizedDate_to   = NULL,
                                                     @pAggregateBy        = 'Bank',
                                                     @pInvoiceState       = 0, -- SMALLINT,-- 0 - sent to A/C; 1 - finalized only, but not sent to A/C; 2 - unfinalized
                                                     @peor                = 3,
                                                     @pUserId             = 707





	  */

      -- Development
      DECLARE @V_Param_Str VARCHAR(8000)
      DECLARE @V_User_Name VARCHAR(100)
      DECLARE @V_Eor_Name VARCHAR(45)
      DECLARE @V_Logo_Path VARCHAR(200)
      DECLARE @Sql NVARCHAR(Max)

      IF isnull(CONVERT(VARCHAR, @peor), '') = '' -- running from dev IDE, not Application
        BEGIN
            SET @pOffice = NULL
            SET @pProductLine_from = NULL
            SET @pClient_from = NULL
            SET @pLastName_from = NULL
            SET @pLastName_to = NULL
            SET @pBank_from = NULL
            SET @pInvoiceDate_from = '2013-10-08'
            SET @pInvoiceDate_to = '2013-10-08'
            SET @pCheckDate_from = NULL
            SET @pCheckDate_to = NULL
            SET @pFinalizedDate_from = NULL
            SET @pFinalizedDate_to = NULL
            SET @pAggregateBy = 'Bank with Check'
            SET @pInvoiceState = 1
            SET @peor = '57'
            SET @pUserId = 1799
        END

      --  Variables/Temp tables
      -- cleanup
      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#tmpSCRGross') IS NOT NULL
        DROP TABLE #tmpscrgross

      IF OBJECT_ID('tempdb..#tmpSCRDed') IS NOT NULL
        DROP TABLE #tmpscrded

      IF OBJECT_ID('tempdb..#tmpSCRChk') IS NOT NULL
        DROP TABLE #tmpscrchk

      IF OBJECT_ID('tempdb..#tmpSCRChk2') IS NOT NULL
        DROP TABLE #tmpscrchk2

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tmp_office_id') IS NOT NULL
        DROP TABLE #tmp_office_id

      IF OBJECT_ID('tempdb..#tmp_product_line_id') IS NOT NULL
        DROP TABLE #tmp_product_line_id

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_bank_id') IS NOT NULL
        DROP TABLE #tmp_bank_id

      IF OBJECT_ID('tempdb..#tmp_stuff_fields') IS NOT NULL
        DROP TABLE #tmp_stuff_fields

      CREATE TABLE #tmpkeys
        (
           pay_sheet_id         BIGINT,
           check_number         INT,
           expense_check_number INT,
           is_sep_expense       SMALLINT,
           PRIMARY KEY(pay_sheet_id)
        )

      CREATE TABLE #tmpscrgross
        (
           pay_sheet_id     BIGINT,
           min_work_date    DATE,
           max_work_date    DATE,
           taxable_gross    DECIMAL(18, 2),
           corp_gross       DECIMAL(18, 2),
           nontaxable_gross DECIMAL(18, 2),
           artist_payment   DECIMAL(18, 2),
           total_gross      DECIMAL(18, 2)
        )

      CREATE TABLE #tmpscrded
        (
           pay_sheet_id BIGINT,
           amount       DECIMAL(18, 2)
        )

      CREATE TABLE #tmpscrchk
        (
           idtable        BIGINT IDENTITY,
           rownumber      BIGINT,
           pay_sheet_id   BIGINT,
           ps_payment_id  BIGINT,
           check_number   INT,
           payment_type   CHAR(1),
           payment_status CHAR(1),
           dd_amount      DECIMAL(18, 2),
           check_amount   DECIMAL(18, 2),
           payment_total  DECIMAL(18, 2),
           is_sep_expense SMALLINT,
           PRIMARY KEY(idtable)
        )

      CREATE TABLE #tmpscrchk2
        (
           idtable        BIGINT IDENTITY,
           rownumber      BIGINT,
           pay_sheet_id   BIGINT,
           ps_payment_id  BIGINT,
           check_number   INT,
           payment_type   CHAR(1),
           payment_status CHAR(1),
           dd_amount      DECIMAL(18, 2),
           check_amount   DECIMAL(18, 2),
           payment_total  DECIMAL(18, 2),
           is_sep_expense SMALLINT,
           PRIMARY KEY(idtable)
        )

      IF @pAggregateBy IS NULL
        SET @pAggregateBy = 'Bank with Check'

      IF @pInvoiceState IS NULL
        SET @pInvoiceState = 0 -- sent to AM

      SET @V_User_Name = (SELECT concat(isnull(Usr.first_name, ''), ' ', isnull(Usr.last_name, ''))
                          FROM   Capspay.Sys_Security_User usr
                          WHERE  Usr.security_user_id = @pUserId);
      SET @V_Eor_Name = (SELECT corp_name
                         FROM   Capspay.Aa_Eor
                         WHERE  eor_id = @peor
                                AND is_deleted = 0);
      SET @V_Logo_Path = (SELECT isnull(RTRIM(LTRIM(logo_path)), '')
                          FROM   Capspay.Aa_Eor
                          WHERE  eor_id = @peor
                                 AND is_deleted = 0);

      CREATE TABLE #tmp_office_id
        (
           office_id TINYINT
        )

      SET @Sql='INSERT INTO #tmp_office_id Select '
               + REPLACE(@pOffice, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      SET @Sql='INSERT INTO #tmp_client_id Select '
               + REPLACE(@pClient_from, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_product_line_id
        (
           product_line_id INT
        )

      SET @Sql='INSERT INTO #tmp_product_line_id Select '
               + REPLACE(@pProductLine_from, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_bank_id
        (
           bank_id INT
        )

      SET @Sql='INSERT INTO #tmp_bank_id Select '
               + REPLACE(@pBank_from, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      --  -----------------------------------
      --  Parameter/criteria string
      --  -----------------------------------
      SET @V_Param_Str = ''

      IF @pOffice IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Office: ', (SELECT STUFF((SELECT DISTINCT
                                                                                      concat(',', iofc.process_center_name)
                                                                               FROM   Capspay.Ax_Office iofc
                                                                               WHERE  ofc.office_id = iofc.office_id
                                                                               FOR Xml Path('')), 1, 1, '') AS office
                                                                 FROM   #tmp_office_id ofc))
        END

      IF @pProductLine_from IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Product Line: ', (SELECT STUFF((SELECT DISTINCT
                                                                                            concat(',', iofc.product_line)
                                                                                     FROM   Capspay.Ax_Product_Line iofc
                                                                                     WHERE  ofc.product_line_id = iofc.product_line_id
                                                                                     FOR Xml Path('')), 1, 1, '') AS office
                                                                       FROM   #tmp_product_line_id ofc))
        END

      IF @pClient_from IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Client: ', (SELECT STUFF((SELECT DISTINCT
                                                                                      concat(',', iofc.client_name)
                                                                               FROM   Capspay.Cl_Client iofc
                                                                               WHERE  ofc.client_id = iofc.client_id
                                                                               FOR Xml Path('')), 1, 1, '') AS office
                                                                 FROM   #tmp_client_id ofc))
        END

      IF @pLastName_from IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Last Name: ', @pLastName_from)

            IF @pLastName_to IS NOT NULL
               AND @pLastName_to != @pLastName_from
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', @pLastName_to, ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @pBank_from IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Bank: ', (SELECT STUFF((SELECT DISTINCT
                                                                                    concat(',', iofc.bank_no)
                                                                             FROM   Capspay.Aa_Bank iofc
                                                                             WHERE  ofc.bank_id = iofc.bank_id
                                                                             FOR Xml Path('')), 1, 1, '') AS office
                                                               FROM   #tmp_bank_id ofc))
        END

      IF @pInvoiceDate_from IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Invoice Date: ', format(CONVERT(DATE, @pInvoiceDate_from), 'MM/dd/yyyy'))

            IF @pInvoiceDate_to IS NOT NULL
               AND @pInvoiceDate_to != @pInvoiceDate_from
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', format(CONVERT(DATE, @pInvoiceDate_to), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @pCheckDate_from IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Check Date: ', format(CONVERT(DATE, @pCheckDate_from), 'MM/dd/yyyy'))

            IF @pCheckDate_to IS NOT NULL
               AND @pCheckDate_to != @pCheckDate_from
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', format(CONVERT(DATE, @pCheckDate_to), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @pFinalizedDate_from IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Finalized Date: ', format(CONVERT(DATE, @pFinalizedDate_from), 'MM/dd/yyyy'))

            IF @pFinalizedDate_to IS NOT NULL
               AND @pFinalizedDate_to != @pFinalizedDate_from
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', format(CONVERT(DATE, @pFinalizedDate_to), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @pAggregateBy IS NOT NULL
        SET @V_Param_Str = concat(@V_Param_Str, 'Aggregate By: ', @pAggregateBy, ';    ')

      IF @pInvoiceState IS NOT NULL
        SET @V_Param_Str = concat(@V_Param_Str, 'Invoice State: ', (CASE @pInvoiceState
                                                                      WHEN 0 THEN
                                                                        'Sent To Accounting'
                                                                      WHEN 1 THEN
                                                                        'Finalized Only'
                                                                      WHEN 2 THEN
                                                                        'Any State'
                                                                    END), ';    ')

      --  ---------------------
      --  Grab the keys
      --  ---------------------
      INSERT #tmpkeys
      SELECT     ps.pay_sheet_id,
                 ps.check_number,
                 ps.expense_check_number,
                 CASE
                   WHEN ps.check_number = ps.expense_check_number THEN
                     1
                   ELSE
                     0
                 END
      FROM       Capspay.Pr_Invoice_Group ig
      INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
                                           AND ig.is_checks_printed = 1
                                           AND ig.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                        AND pb.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                         AND cl.is_deleted = 0
      LEFT JOIN  Capspay.Ax_Product_Line pl ON cl.product_line_id = pl.product_line_id
                                               AND pl.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON pb.batch_id = tch.batch_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                            AND ps.is_deleted = 0
      LEFT JOIN  Capspay.Ps_Eor_Tax eor_tax ON tch.timecard_header_id = eor_tax.timecard_header_id
                                               AND eor_tax.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
      LEFT JOIN  Capspay.Aa_Bank bank ON ig.bank_id = bank.bank_id
                                         AND bank.is_deleted = 0
      WHERE      ig.eor_id = @peor
                 AND (@pProductLine_from IS NULL
                       OR pl.product_line_id IN (SELECT product_line_id
                                                 FROM   #tmp_product_line_id))
                 AND (@pClient_from IS NULL
                       OR cl.client_id IN (SELECT client_id
                                           FROM   #tmp_client_id))
                 AND (@pLastName_from IS NULL
                       OR (ps.last_name = @pLastName_from
                           AND ps.last_name <= @pLastName_to))
                 AND (@pOffice IS NULL
                       OR ig.office_id IN (SELECT office_id
                                           FROM   #tmp_office_id))
                 AND (@pBank_from IS NULL
                       OR bank.bank_id IN (SELECT bank_id
                                           FROM   #tmp_bank_id))
                 AND (@pInvoiceDate_from IS NULL
                       OR (ig.pay_date >= @pInvoiceDate_from
                           AND ig.pay_date <= @pInvoiceDate_to))
                 AND (@pFinalizedDate_from IS NULL
                       OR (ig.finalized_date >= @pFinalizedDate_from
                           AND ig.finalized_date <= @pFinalizedDate_to))
                 AND (@pCheckDate_from IS NULL
                       OR (ps.pay_date >= @pCheckDate_from
                           AND ps.pay_date <= @pCheckDate_to))
                 AND ((@pInvoiceState = 0
                       AND ig.is_sent_to_accounting = 1) -- sent to A/C
                       OR (@pInvoiceState = 1
                           AND (ig.is_finalized = 1
                                AND ig.is_sent_to_accounting = 0)) -- finalized only
                       OR (@pInvoiceState = 2
                           AND ig.is_finalized = 0)-- unfinalized
                     )
      GROUP      BY
        ps.pay_sheet_id,
        ps.check_number,
        ps.expense_check_number

      --  Gross Pay by pay_sheet
      INSERT #tmpscrgross
      SELECT pay_sheet_id,
             MIN(tcg.min_work_date) AS min_work_date,
             MAX(tcg.max_work_date) AS max_work_date,
             SUM(taxable_gross) AS taxable_gross,
             SUM(corp_gross) AS corp_gross,
             SUM(nontaxable_gross) AS nontaxable_gross,
             SUM(artist_payment) AS artist_payment,
             SUM(isnull(tcg.total_gross, 0)) AS total_gross
      FROM   (SELECT     #tmpkeys.pay_sheet_id,
                         tcg.work_start_date AS min_work_date,
                         tcg.work_end_date AS max_work_date,
                         CASE
                           WHEN isnull(pt.is_artist, 0) = 0
                                AND isnull(pt.is_taxable, 1) = 1
                                AND isnull(emp.employee_type_id, 0) != 2 THEN
                             isnull(tcg.g_gross, 0)
                           ELSE
                             0
                         END AS taxable_gross,
                         CASE
                           WHEN isnull(pt.is_artist, 0) = 0
                                AND isnull(pt.is_taxable, 1) = 1
                                AND isnull(emp.employee_type_id, 0) = 2 THEN
                             isnull(tcg.g_gross, 0)
                           ELSE
                             0
                         END AS corp_gross,
                         CASE
                           WHEN isnull(pt.is_artist, 0) = 0
                                AND isnull(pt.is_taxable, 1) = 0 THEN
                             isnull(tcg.g_gross, 0)
                           ELSE
                             0
                         END AS nontaxable_gross,
                         CASE
                           WHEN isnull(pt.is_artist, 0) = 1 THEN
                             isnull(tcg.g_gross, 0)
                           ELSE
                             0
                         END AS artist_payment,
                         isnull(tcg.g_gross, 0) AS total_gross
              FROM       #tmpkeys
              INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = #tmpkeys.pay_sheet_id
                                                           AND tch.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                          AND tcg.is_deleted = 0
              INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                        AND emp.is_deleted = 0
              INNER JOIN Capspay.Pr_Pay_Type pt ON tcg.pay_type_id = pt.pay_type_id
              UNION ALL
              SELECT     #tmpkeys.pay_sheet_id,
                         tcg.expense_date AS min_work_date,
                         tcg.expense_date AS max_work_date,
                         CASE
                           WHEN isnull(pt.is_artist, 0) = 0
                                AND isnull(pt.is_taxable, 1) = 1
                                AND isnull(emp.employee_type_id, 0) != 2 THEN
                             isnull(tcg.expense_amount, 0)
                           ELSE
                             0
                         END AS taxable_gross,
                         CASE
                           WHEN isnull(pt.is_artist, 0) = 0
                                AND isnull(pt.is_taxable, 1) = 1
                                AND isnull(emp.employee_type_id, 0) = 2 THEN
                             isnull(tcg.expense_amount, 0)
                           ELSE
                             0
                         END AS corp_gross,
                         CASE
                           WHEN isnull(pt.is_artist, 0) = 0
                                AND isnull(pt.is_taxable, 1) = 0 THEN
                             isnull(tcg.expense_amount, 0)
                           ELSE
                             0
                         END AS nontaxable_gross,
                         CASE
                           WHEN isnull(pt.is_artist, 0) = 1 THEN
                             isnull(tcg.expense_amount, 0)
                           ELSE
                             0
                         END AS artist_payment,
                         isnull(tcg.expense_amount, 0) AS total_gross
              FROM       #tmpkeys
              INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = #tmpkeys.pay_sheet_id
                                                           AND tch.is_deleted = 0
              INNER JOIN Capspay.Tc_Expense tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                   AND tcg.is_deleted = 0
              INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                        AND emp.is_deleted = 0
              INNER JOIN Capspay.Pr_Pay_Type pt ON tcg.pay_type_id = pt.pay_type_id
              UNION ALL
              SELECT     #tmpkeys.pay_sheet_id,
                         tcg.other_pay_date AS min_work_date,
                         tcg.other_pay_date AS max_work_date,
                         CASE
                           WHEN isnull(pt.is_artist, 0) = 0
                                AND isnull(pt.is_taxable, 1) = 1
                                AND isnull(emp.employee_type_id, 0) != 2 THEN
                             isnull(tcg.other_pay_total_gross, 0)
                           ELSE
                             0
                         END AS taxable_gross,
                         CASE
                           WHEN isnull(pt.is_artist, 0) = 0
                                AND isnull(pt.is_taxable, 1) = 1
                                AND isnull(emp.employee_type_id, 0) = 2 THEN
                             isnull(tcg.other_pay_total_gross, 0)
                           ELSE
                             0
                         END AS corp_gross,
                         CASE
                           WHEN isnull(pt.is_artist, 0) = 0
                                AND isnull(pt.is_taxable, 1) = 0 THEN
                             isnull(tcg.other_pay_total_gross, 0)
                           ELSE
                             0
                         END AS nontaxable_gross,
                         CASE
                           WHEN isnull(pt.is_artist, 0) = 1 THEN
                             isnull(tcg.other_pay_total_gross, 0)
                           ELSE
                             0
                         END AS artist_payment,
                         isnull(tcg.other_pay_total_gross, 0) AS total_gross
              FROM       #tmpkeys
              INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = #tmpkeys.pay_sheet_id
                                                           AND tch.is_deleted = 0
              INNER JOIN Capspay.Tc_Other_Pay tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                     AND tcg.is_deleted = 0
              INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                        AND emp.is_deleted = 0
              INNER JOIN Capspay.Pr_Pay_Type pt ON tcg.pay_type_id = pt.pay_type_id) AS tcg
      GROUP  BY
        pay_sheet_id

      --  PR Cost
      --	EOR liability
      INSERT #tmpscrded
      SELECT     #tmpkeys.pay_sheet_id,
                 SUM(isnull(eor_tax.amount, 0)) AS amount
      FROM       #tmpkeys
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = #tmpkeys.pay_sheet_id
      INNER JOIN Capspay.Ps_Eor_Tax eor_tax ON tch.timecard_header_id = eor_tax.timecard_header_id
                                               AND eor_tax.is_deleted = 0
      INNER JOIN Capspay.Pr_Tax_Type taxType ON eor_tax.tax_type_id = taxType.tax_type_id
      WHERE      eor_tax.is_employee_tax = 0
      GROUP      BY
        #tmpkeys.pay_sheet_id

      --  Payments
      INSERT #tmpscrchk
             (pay_sheet_id,
              ps_payment_id,
              check_number,
              payment_type,
              payment_status,
              dd_amount,
              check_amount,
              payment_total,
              is_sep_expense)
      SELECT     #tmpkeys.pay_sheet_id,
                 maxPayment.ps_payment_id AS ps_payment_id,
                 payment.check_number,
                 payment.payment_type AS payment_type,
                 payment.payment_status AS payment_status,
                 SUM(CASE
                       WHEN payment.payment_type = 'D' THEN
                         payment.amount
                       ELSE
                         0
                     END) AS dd_amount,
                 SUM(CASE
                       WHEN payment.payment_type = 'C' THEN
                         payment.amount
                       ELSE
                         0
                     END) AS check_amount,
                 SUM(payment.amount) AS payment_total,
                 payment.is_sep_expense AS is_sep_expense
      FROM       #tmpkeys
      INNER JOIN Capspay.Ps_Payment payment ON #tmpkeys.pay_sheet_id = payment.pay_sheet_id
                                               AND payment.is_deleted = 0
      LEFT JOIN  Capspay.Ps_Payment maxPayment ON payment.ps_payment_id = maxPayment.ps_payment_id
                                                  AND #tmpkeys.check_number = maxPayment.check_number
                                                  AND maxPayment.is_deleted = 0
      GROUP      BY
        #tmpkeys.pay_sheet_id,
        maxPayment.ps_payment_id,
        payment.check_number,
        payment.payment_type,
        payment.payment_status,
        payment.is_sep_expense
      ORDER      BY
        #tmpkeys.pay_sheet_id,
        payment.check_number

      --  sequence number within the pay sheet
      UPDATE #tmpscrchk
      SET    rownumber = t2.rownumber
      FROM   #tmpscrchk t1
             INNER JOIN (SELECT row_number()
                                  OVER (
                                    Partition BY pay_sheet_id
                                    ORDER BY idtable ) rowNumber,
                                pay_sheet_id,
                                idtable
                         FROM   #tmpscrchk) t2 ON t1.pay_sheet_id = t2.pay_sheet_id
                                                  AND t1.idtable = t2.idtable;

      SET IDENTITY_INSERT #tmpscrchk2 ON

      INSERT #tmpscrchk2
             (idtable,
              rownumber,
              pay_sheet_id,
              ps_payment_id,
              check_number,
              payment_type,
              payment_status,
              dd_amount,
              check_amount,
              payment_total,
              is_sep_expense)
      SELECT idtable,
             rownumber,
             pay_sheet_id,
             ps_payment_id,
             check_number,
             payment_type,
             payment_status,
             dd_amount,
             check_amount,
             payment_total,
             is_sep_expense
      FROM   #tmpscrchk

      SET IDENTITY_INSERT #tmpscrchk2 OFF

      SELECT     ps.pay_sheet_id,
                 CASE
                   WHEN @pAggregateBy LIKE '%Check%' THEN
                     REPLACE((STUFF((SELECT DISTINCT
                                            concat(',', icl.client_name)
                                     FROM   Capspay.Cl_Client icl
                                     WHERE  cl.client_id = icl.client_id
                                            AND icl.is_deleted = 0
                                     FOR Xml Path ('')), 1, 1, '')), '&amp;', '&')
                   ELSE
                     ''
                 END AS Client_Name,
                 CASE
                   WHEN @pAggregateBy LIKE '%Check%' THEN
                     REPLACE((STUFF((SELECT DISTINCT
                                            concat(',', icl.am_customer_num)
                                     FROM   Capspay.Cl_Client icl
                                     WHERE  cl.client_id = icl.client_id
                                            AND icl.is_deleted = 0
                                     FOR Xml Path ('')), 1, 1, '')), '&amp;', '&')
                   ELSE
                     ''
                 END AS am_customer_num,
                 CASE
                   WHEN @pAggregateBy LIKE '%Check%' THEN
                     REPLACE((STUFF((SELECT DISTINCT
                                            concat(',', iproj.proj_name)
                                     FROM   Capspay.Cl_Project iproj
                                     WHERE  proj.project_id = iproj.project_id
                                            AND iproj.is_deleted = 0
                                     FOR Xml Path ('')), 1, 1, '')), '&amp;', '&')
                   ELSE
                     ''
                 END AS Proj_Name,
                 CASE
                   WHEN @pAggregateBy LIKE '%Check%' THEN
                     STUFF((SELECT DISTINCT
                                   concat(',', iproj.job_number)
                            FROM   Capspay.Cl_Project iproj
                            WHERE  proj.project_id = iproj.project_id
                            FOR Xml Path ('')), 1, 1, '')
                   ELSE
                     ''
                 END AS job_number,
                 CASE
                   WHEN @pAggregateBy LIKE '%Check%' THEN
                     STUFF((SELECT DISTINCT
                                   concat(',', batch_id)
                            FROM   Capspay.Pa_Batch pb
                            WHERE  inv.invoice_id = pb.invoice_id
                                   AND pb.is_deleted = 0
                            FOR Xml Path ('')), 1, 1, '')
                   ELSE
                     ''
                 END AS batches,
                 CASE
                   WHEN @pAggregateBy LIKE '%Check%' THEN
                     STUFF((SELECT DISTINCT
                                   concat(',', iinv.invoice_num)
                            FROM   Capspay.Pr_Invoice iinv
                            WHERE  ig.invoice_group_id = iinv.invoice_group_id
                                   AND iinv.is_deleted = 0
                            FOR Xml Path ('')), 1, 1, '')
                   ELSE
                     ''
                 END AS invoice_numbers
      INTO       #tmp_stuff_fields
      FROM       #tmpkeys
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON #tmpkeys.pay_sheet_id = ps.pay_sheet_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                AND ig.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                        AND pb.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
      INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
      INNER JOIN Capspay.Ax_Office office ON ig.office_id = office.office_id
      LEFT JOIN  Capspay.Aa_Bank bank ON ig.bank_id = bank.bank_id

      --  Final resultset
      --  aggregate keys based on level of detail
      SELECT     DISTINCT
                 bank.bank_no AS bank_no,
                 sfl.client_name,
                 sfl.am_customer_num,
                 sfl.proj_name,
                 sfl.job_number,
                 ps.pay_sheet_id AS pay_sheet_id,
                 office.office_id AS order_col1,
                 ig.invoice_group_id AS invoice_group_id,
                 office.process_center_name AS Process_Center_Name,
                 isnull(office.addr_line_1, '') AS Addr_Line_1,
                 isnull(office.addr_line_2, '') AS Addr_Line_2,
                 isnull(office.addr_city, '') AS Addr_City,
                 isnull(office.addr_state, '') AS Addr_State,
                 isnull(office.addr_zip, '') AS Addr_Zip,
                 isnull(office.addr_country, '') AS Addr_Country,
                 isnull(office.phone, '') AS phone,
                 CASE
                   WHEN LEN(isnull(ps.ssn, '')) > 8 THEN
                     STUFF((STUFF(ps.ssn, 4, 0, '-')), 7, 0, '-')
                   ELSE
                     ps.ssn
                 END AS SSN,
                 concat('xxx-xx-', SUBSTRING(ps.ssn, 6, 4)) AS SSN_masked,
                 concat('xxx-xx-', SUBSTRING(ps.ssn, 6, 4)) AS employee_number,
                 concat(ps.last_name, ', ', ps.first_name, ' ', ps.middle_initial) AS payee,
                 loan_out.corp_name AS corp_name,
                 loan_out.fed_id AS fed_id,
                 sfl.batches,
                 CONVERT(DATETIME, ps.pay_date) AS pay_date,
                 CONVERT(DATETIME, ig.pay_date) AS invoiced_date,
                 ig.finalized_date AS finalized_date,
                 sfl.invoice_numbers,
                 chk.check_number AS check_number,
                 chk.dd_amount AS dd_amount,
                 chk.check_amount AS check_amount,
                 chk.payment_status AS payment_status,
                 chk.payment_total AS payment_total,
                 #tmpscrgross.min_work_date AS min_work_date,
                 #tmpscrgross.max_work_date AS max_work_date,
                 isnull(#tmpscrgross.taxable_gross, 0) AS taxable_gross,
                 isnull(#tmpscrgross.artist_payment, 0) AS artist_payment,
                 isnull(#tmpscrgross.corp_gross, 0) AS corp_gross,
                 isnull(#tmpscrgross.nontaxable_gross, 0) AS nontaxable_gross,
                 (isnull(#tmpscrgross.total_gross, 0) - isnull(#tmpscrgross.nontaxable_gross, 0)) AS total_gross,
                 (isnull(#tmpscrgross.total_gross, 0)
                  + isnull(prCost.amount, 0)) AS pr_cost,
                 CASE
                   WHEN @pAggregateBy LIKE '%Invoice%' THEN
                     CONVERT(VARCHAR, ig.invoice_group_id)
                   WHEN @pAggregateBy LIKE '%Bank%' THEN
                     isnull(bank.bank_no, '')
                   WHEN @pAggregateBy LIKE '%GL%' THEN
                     isnull(bank.gl_acct, '')
                 END AS aggregate_by,
                 CASE
                   WHEN @pAggregateBy LIKE '%Invoice%' THEN
                     'Invoice Group: '
                   WHEN @pAggregateBy LIKE '%Bank%' THEN
                     'Bank: '
                   WHEN @pAggregateBy LIKE '%GL%' THEN
                     'GL Account ID: '
                 END AS aggregate_by_header,
                 CASE
                   WHEN @pAggregateBy LIKE '%Invoice%' THEN
                     CONVERT(VARCHAR, ig.invoice_group_id)
                   WHEN @pAggregateBy LIKE '%Bank%' THEN
                     isnull(bank.bank_no, '')
                   WHEN @pAggregateBy LIKE '%GL%' THEN
                     isnull(bank.gl_acct, '')
                   ELSE
                     CONVERT(VARCHAR, chk.check_number)
                 END AS order_by_1,
                 CASE
                   WHEN @pAggregateBy LIKE '%Check%' THEN
                     chk.check_number
                   WHEN @pAggregateBy LIKE '%SSN%' THEN
                     ps.ssn
                   WHEN @pAggregateBy LIKE '%Employee%' THEN
                     concat((isnull(concat(ps.last_name, ', '), '')), isnull(ps.first_name, ''), (isnull(concat(' ', ps.middle_initial), '')))
                   ELSE
                     chk.check_number
                 END AS order_by_2,
                 @V_Eor_Name AS eor_name,
                 @V_Logo_Path AS logo_path,
                 @V_User_Name AS UserName,
                 @V_Param_Str AS parameters
      INTO       #tresult
      FROM       #tmpkeys
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON #tmpkeys.pay_sheet_id = ps.pay_sheet_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                AND ig.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                        AND pb.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
      INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
      INNER JOIN Capspay.Ax_Office office ON ig.office_id = office.office_id
      LEFT JOIN  Capspay.Aa_Bank bank ON ig.bank_id = bank.bank_id
      LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan_out ON ps.eor_loan_out_corp_id = loan_out.eor_loan_out_corp_id
      LEFT JOIN  (SELECT pay_sheet_id,
                         MIN(rownumber) AS rowNumber,
                         MAX(ps_payment_id) AS ps_payment_id,
                         MAX(payment_status) AS payment_status,
                         check_number,
                         SUM(dd_amount) AS dd_amount,
                         SUM(check_amount) AS check_amount,
                         SUM(payment_total) AS payment_total
                  FROM   #tmpscrchk
                  GROUP  BY
                   pay_sheet_id,
                   check_number) chk ON ps.pay_sheet_id = chk.pay_sheet_id
      LEFT JOIN  #tmpscrgross ON #tmpkeys.pay_sheet_id = #tmpscrgross.pay_sheet_id
                                 AND #tmpscrgross.pay_sheet_id = chk.pay_sheet_id
                                 AND chk.rownumber = 1
      LEFT JOIN  (SELECT pay_sheet_id,
                         SUM(amount) AS amount
                  FROM   #tmpscrded
                  GROUP  BY
                   pay_sheet_id) prCost ON #tmpkeys.pay_sheet_id = prCost.pay_sheet_id
                                           AND prCost.pay_sheet_id = chk.pay_sheet_id
                                           AND chk.rownumber = 1
      LEFT JOIN  #tmp_stuff_fields sfl ON sfl.pay_sheet_id = #tmpkeys.pay_sheet_id
      ORDER      BY
        order_by_1,
        order_by_2,
        chk.check_number,
        payee,
        ps.pay_sheet_id

      SELECT *
      FROM   #tresult
      ORDER  BY
        order_by_1,
        order_by_2,
        check_number,
        payee,
        pay_sheet_id




      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#tmpSCRGross') IS NOT NULL
        DROP TABLE #tmpscrgross

      IF OBJECT_ID('tempdb..#tmpSCRDed') IS NOT NULL
        DROP TABLE #tmpscrded

      IF OBJECT_ID('tempdb..#tmpSCRChk') IS NOT NULL
        DROP TABLE #tmpscrchk

      IF OBJECT_ID('tempdb..#tmpSCRChk2') IS NOT NULL
        DROP TABLE #tmpscrchk2

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult
  END

Go 
