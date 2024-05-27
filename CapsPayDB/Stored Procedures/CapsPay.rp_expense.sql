SET QUOTED_IDENTIFIER ON;

GO

SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[rp_expense] @pClient_from      VARCHAR(50),
                                        @pClient_to        VARCHAR(50),-- dummy
                                        @pProject_from     VARCHAR(50),
                                        @pProject_to       VARCHAR(50),-- dummy
                                        @pInvoiceDate_from VARCHAR(50),
                                        @pInvoiceDate_to   VARCHAR(50),
                                        @pAggregateBy      VARCHAR(50),
                                        @pPrintParams      SMALLINT,
                                        @peor              BIGINT,
                                        @pUserId           BIGINT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      /*
      rp_expense
      NULL, -- pClient_from VARCHAR(50),
      NULL, -- pClient_to VARCHAR(50),
      NULL, -- pProject_from VARCHAR(50),
      NULL, -- pProject_to VARCHAR(50),
      '2015-01-01', -- pInvoiceDate_from VARCHAR(50),
      '2015-01-05', -- pInvoiceDate_to VARCHAR(50),
      NULL, -- pAggregateBy VARCHAR(50),
      1, -- pPrintParams SMALLINT,
      1, -- peor BIGINT,
      6737 -- pUserId BIGINT 
       */
      DECLARE @SWGV_paramStr VARCHAR(8000)
      DECLARE @SWGV_username VARCHAR(8000)
      DECLARE @SWGV_logo_path VARCHAR(8000)
      DECLARE @SWGV_corp_name VARCHAR(8000)
      DECLARE @SWGV_reportTitle VARCHAR(8000)
      DECLARE @Sql NVARCHAR(MAX)

      IF @pClient_from = ''
        SET @pClient_from = NULL;

      IF @pProject_from = ''
        SET @pProject_from = NULL;

      IF @pInvoiceDate_from = ''
        SET @pInvoiceDate_from = NULL;

      IF @pInvoiceDate_to = ''
        SET @pInvoiceDate_to = NULL;

      IF @pAggregateBy = ''
        SET @pAggregateBy = NULL;

      IF isnull(CONVERT(VARCHAR, @peor), '') = '' -- running from report designer, not Application
        BEGIN
            SET @pInvoiceDate_from = '2012-07-01'
            SET @pInvoiceDate_to = '2012-07-31'
            SET @peor = 1
            SET @pUserId = 8
        END

      IF isnull(@pAggregateBy, '') = ''
        SET @pAggregateBy = '(GlAcount)' -- mis-spelled on purpose

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        );

      SET @Sql = 'INSERT INTO #tmp_client_id Select '
                 + REPLACE(@pClient_from, ',', ' UNION ALL Select ');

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

      SET @SWGV_paramStr = ''

      IF @pClient_from IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = concat(@SWGV_paramStr, 'Client: ', (SELECT STUFF((SELECT DISTINCT
                                                                                          concat(';', icl.am_customer_num)
                                                                                   FROM   Capspay.Cl_Client icl
                                                                                   JOIN   #tmp_client_id tc ON tc.client_id = icl.client_id
                                                                                   ORDER  BY
                                                                                    concat(';', icl.am_customer_num)
                                                                                   FOR XML PATH ('')), 1, 1, '') AS Client_name), ';    ')
        END

      IF @pProject_from IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = concat(@SWGV_paramStr, 'Project: ', (SELECT STUFF((SELECT DISTINCT
                                                                                           concat(';', icl.proj_name)
                                                                                    FROM   Capspay.Cl_Project icl
                                                                                    JOIN   #tmp_project_id tc ON tc.project_id = icl.project_id
                                                                                    ORDER  BY
                                                                                     concat(';', icl.proj_name)
                                                                                    FOR XML PATH ('')), 1, 1, '') AS Proj_Name), ';    ')
        END

      IF @pInvoiceDate_from IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = concat(@SWGV_paramStr, 'Invoice Date: ', format(CONVERT(DATE, @pInvoiceDate_from), 'MM/dd/yyyy'))

            IF @pInvoiceDate_to IS NOT NULL
               AND @pInvoiceDate_to != @pInvoiceDate_from
              SET @SWGV_paramStr = concat(@SWGV_paramStr, ' to ', format(CONVERT(DATE, @pInvoiceDate_to), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @SWGV_paramStr = concat(@SWGV_paramStr, ';    ')
        END

      IF @pAggregateBy IS NOT NULL
        SET @SWGV_paramStr = concat(@SWGV_paramStr, 'Aggregate By: ', @pAggregateBy, ';    ')

      --  -----------------------------------
      --  Temp tables/variables 
      --  -----------------------------------
      IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpKeys

      SET @SWGV_username = (SELECT concat(isnull((usr.first_name), ''), ' ', isnull((usr.last_name), ''))
                            FROM   CapsPay.Sys_Security_User usr
                            WHERE  usr.security_user_id = @pUserId)
      SET @SWGV_logo_path = (SELECT logo_path
                             FROM   CapsPay.Aa_Eor
                             WHERE  eor_id = @peor
                                    AND is_deleted = 0)
      SET @SWGV_corp_name = (SELECT corp_name
                             FROM   CapsPay.Aa_Eor
                             WHERE  eor_id = @peor
                                    AND is_deleted = 0)
      SET @SWGV_reportTitle = 'Expense Report'

      --  -----------------------------------
      --  Grab the keys
      --  -----------------------------------
      SELECT     invg.invoice_group_id,
                 CAST('01-paytype' AS CHAR(10)) AS crectype
      INTO       #tmpKeys
      FROM       CapsPay.Pr_Invoice_Group invg
      INNER JOIN CapsPay.Cl_Project proj ON invg.project_id = proj.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN CapsPay.Cl_Client cli ON invg.client_id = cli.client_id
                                          AND cli.is_deleted = 0
      WHERE      (invg.eor_id = @peor
                  AND (@pClient_from IS NULL
                        OR (cli.client_id IN (SELECT *
                                              FROM   #tmp_client_id)))
                  AND (@pProject_from IS NULL
                        OR (proj.project_id IN (SELECT *
                                                FROM   #tmp_project_id)))
                  AND (@pInvoiceDate_from IS NULL
                        OR (invg.pay_date BETWEEN @pInvoiceDate_from AND @pInvoiceDate_to))
                  AND invg.is_deleted = 0)
      GROUP      BY
        invg.invoice_group_id


      SELECT     CAST(CASE
                        WHEN @pClient_from IS NULL THEN
                          ''
                        ELSE
                          cli.client_name
                      END AS VARCHAR(50)) AS ccompany,
                 CAST(CASE
                        WHEN @pClient_from IS NULL THEN
                          ''
                        ELSE
                          MAX(cli.am_customer_num)
                      END AS VARCHAR(50)) AS ccustno,
                 crectype,
                 CAST(isnull((MAX(payType.pay_type)), '') AS VARCHAR(50)) AS ctypename,
                 CAST(isnull((MAX(payType.description)), '') AS VARCHAR(50)) AS ctypedesc,
                 CAST(CASE
                        WHEN emp.Employee_Type_Id = 1 THEN
                          isnull(payType.rev_mask_corp, '4750-00-00')
                        ELSE
                          isnull(payType.rev_mask, '4010-00-00')
                      END AS VARCHAR(50)) AS crevacct,
                 CAST(CASE
                        WHEN emp.Employee_Type_Id = 1 THEN
                          isnull(payType.Exp_Mask_Corp, '6850-00-00')
                        ELSE
                          isnull(payType.exp_mask, '5110-00-00')
                      END AS VARCHAR(50)) AS cexpacct,
                 CAST(YEAR(inv_grp.pay_date) AS VARCHAR(4)) AS cpaidyr,
                 CapsPay.lpad(CAST(MONTH(MAX(inv_grp.pay_date)) AS VARCHAR), 2, '0') AS cpaidmth,
                 CAST(NULL AS VARCHAR(4)) AS capplyr,
                 CAST(NULL AS VARCHAR(2)) AS capplmth,
                 SUM(pcg.pay_amount) AS namount,
                 isnull((MAX(payType.pay_type)), '') AS sort_order,
                 CAST(@SWGV_username AS VARCHAR(50)) AS AM_cReportUser,
                 CAST(@SWGV_corp_name AS VARCHAR(50)) AS AM_cCompany,
                 CAST(@SWGV_reportTitle AS VARCHAR(50)) AS AM_cTitle,
                 CAST(CASE
                        WHEN @pPrintParams = 1 THEN
                          @SWGV_paramStr
                        ELSE
                          ''
                      END AS CHAR(255)) AS paramStr
      INTO       #treport
      FROM       #tmpKeys
      INNER JOIN CapsPay.Pr_Invoice_Group inv_grp ON #tmpkeys.invoice_group_id = inv_grp.invoice_group_id
                                                     AND inv_grp.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice inv ON #tmpkeys.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project proj ON inv_grp.project_id = proj.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN CapsPay.Cl_Client cli ON inv_grp.client_id = cli.client_id
                                          AND cli.is_deleted = 0
      INNER JOIN CapsPay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                           AND batch.is_deleted = 0
      INNER JOIN CapsPay.Tc_Timecard_Header tch ON batch.batch_id = tch.batch_id
                                                   AND tch.is_deleted = 0

      INNER JOIN (SELECT     DISTINCT
                             tce.timecard_header_id,
                             tce.expense_amount AS pay_amount,
                             tce.pay_type_id AS Pay_Type_Id
                  FROM       CapsPay.vw_tc_expense tce
                  INNER JOIN CapsPay.Tc_Timecard_Header tcheader ON tce.timecard_header_id = tcheader.timecard_header_id
                                                                    AND tce.is_deleted = 0
                  UNION ALL
                  SELECT     DISTINCT
                             tco.timecard_header_id,
                             tco.other_pay_total_gross AS pay_amount,
                             tco.pay_type_id AS Pay_Type_Id
                  FROM       CapsPay.vw_Tc_Other_Pay tco
                  INNER JOIN CapsPay.Tc_Timecard_Header tcheader ON tco.timecard_header_id = tcheader.timecard_header_id
                                                                    AND tco.is_deleted = 0
                  UNION ALL
                  SELECT     DISTINCT
                             tcg.timecard_header_id,
                             tcg.g_gross AS pay_amount,
                             tcg.pay_type_id AS Pay_Type_Id
                  FROM       CapsPay.vw_tc_timecard_gross tcg
                  INNER JOIN CapsPay.Tc_Timecard_Header tcheader ON tcg.timecard_header_id = tcheader.timecard_header_id
                                                                    AND tcg.is_deleted = 0) pcg ON pcg.timecard_header_id = tch.timecard_header_id
      LEFT JOIN  CapsPay.Pr_Pay_Type payType ON pcg.pay_type_id = payType.pay_type_id
	 LEFT JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = tch.Eor_Employee_Id AND emp.Is_Deleted = 0
	 
      GROUP      BY
        CAST(CASE
               WHEN @pClient_from IS NULL THEN
                 ''
               ELSE
                 cli.client_name
             END AS VARCHAR(50)),
        crectype,
        CAST(isnull((payType.pay_type), '') AS VARCHAR(50)),
        CAST(CASE
               WHEN emp.Employee_Type_Id = 1 THEN
                 isnull(payType.rev_mask_corp, '4750-00-00')
               ELSE
                 isnull(payType.rev_mask, '4010-00-00')
             END AS VARCHAR(50)),
        CAST(CASE
               WHEN emp.Employee_Type_Id = 1 THEN
                 isnull(payType.exp_mask_corp, '6850-00-00')
               ELSE
                 isnull(payType.exp_mask, '5110-00-00')
             END AS VARCHAR(50)),
        CAST(YEAR(inv_grp.pay_date) AS VARCHAR(4)),
        CapsPay.lpad(CAST(MONTH(inv_grp.pay_date) AS CHAR), 2, '0')

      -- ORDER BY NULL
      -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
      --  final, sorted resultset
      SELECT *
      FROM   #treport
      ORDER  BY
        ccompany,
        crectype,
        CASE
          WHEN @pAggregateBy = '(GlAcount)' THEN
            crevacct
          ELSE
            crectype
        END,
        crevacct,
        cexpacct,
        cpaidyr,
        cpaidmth

      IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpKeys
  END

GO 
