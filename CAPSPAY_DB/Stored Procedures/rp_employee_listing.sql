SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[rp_employee_listing]@pWorkState        VARCHAR(50),
                                                @pResState         VARCHAR(50),
                                                @pOffice           VARCHAR(50),
                                                @pClient_from      VARCHAR(50),
                                                @pClient_to        VARCHAR(50),
                                                @pProject_from     VARCHAR(50),
                                                @pProject_to       VARCHAR(50),
                                                @pCPJob_from       VARCHAR(50),
                                                @pCPJob_to         VARCHAR(50),
                                                @pInvoiceDate_from VARCHAR(50),
                                                @pInvoiceDate_to   VARCHAR(50),
                                                @pCheckDate_from   VARCHAR(50),
                                                @pCheckDate_to     VARCHAR(50),
                                                @pWorkDate_from    VARCHAR(50),
                                                @pWorkDate_to      VARCHAR(50),
                                                @plprintDays       SMALLINT,
                                                @plprintHours      SMALLINT,
                                                @plprintYTD        SMALLINT,
                                                @pAggregateBy      VARCHAR(50),
                                                @pOrderBy          VARCHAR(50),
                                                @pPrintParams      SMALLINT,
                                                @peor              BIGINT,
                                                @pUserId           BIGINT
AS
    SPROC:

  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      IF isnull(@peor, '57') = '57' -- running from CR, not Application
        BEGIN
            SET @pWorkState = NULL
            SET @pResState = NULL
            SET @pOffice = NULL
            SET @pClient_from = 'AEG LIVE - LOS ANGELES'
            SET @pProject_from = NULL
            SET @pCPJob_from = '1'
            SET @pCPJob_to = '1'
            SET @pInvoiceDate_from = '2014-02-02'
            SET @pInvoiceDate_to = '2014-02-08'
            SET @pCheckDate_from = NULL
            SET @pCheckDate_to = NULL
            SET @pWorkDate_from = NULL
            SET @pWorkDate_to = NULL
            SET @plprintDays = NULL
            SET @plprintHours = NULL
            SET @plprintYTD = NULL
            SET @pAggregateBy = 'Project'
            SET @pOrderBy = 'SSN'
            SET @pPrintParams = 1
            SET @peor = 1
            SET @pUserId = 1779
        END

      -- Development
      DECLARE @ParamStr VARCHAR(8000);
      DECLARE @UserName VARCHAR(200);
      DECLARE @Eor VARCHAR(8000);
      DECLARE @ReportTitle VARCHAR(8000);
      DECLARE @Sql NVARCHAR(MAX);

      --Handling empty string and zeoroes
      IF @pWorkState = ''
        SET @pWorkState = NULL;

      IF @pResState = ''
        SET @pResState = NULL;

      IF @pOffice = ''
        SET @pOffice = NULL;

      IF @pClient_from = ''
        SET @pClient_from = NULL;

      IF @pClient_to = ''
        SET @pClient_to = NULL;

      IF @pProject_from = ''
        SET @pProject_from = NULL;

      IF @pProject_to = ''
        SET @pProject_to = NULL;

      IF @pCPJob_from = ''
        SET @pCPJob_from = NULL;

      IF @pCPJob_to = ''
        SET @pCPJob_to = NULL;

      IF @pInvoiceDate_from = ''
        SET @pInvoiceDate_from = NULL;

      IF @pInvoiceDate_to = ''
        SET @pInvoiceDate_to = NULL;

      IF @pCheckDate_from = ''
        SET @pCheckDate_from = NULL;

      IF @pCheckDate_to = ''
        SET @pCheckDate_to = NULL;

      IF @pWorkDate_from = ''
        SET @pWorkDate_from = NULL;

      IF @pWorkDate_to = ''
        SET @pWorkDate_to = NULL;

      IF @plprintDays = 0
        SET @plprintDays = NULL;

      IF @plprintHours = 0
        SET @plprintHours = NULL;

      IF @plprintYTD = 0
        SET @plprintYTD = NULL;

      --  -----------------------------------
      --  Parameter Temp tables
      --  -----------------------------------
      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_office_id') IS NOT NULL
        DROP TABLE #tmp_office_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

      IF OBJECT_ID('tempdb..#tmp_state_code') IS NOT NULL
        DROP TABLE #tmp_state_code

      IF OBJECT_ID('tempdb..#tmp_res_code') IS NOT NULL
        DROP TABLE #tmp_res_code

      CREATE TABLE #tmp_state_code
        (
           state_code VARCHAR(2)
        )

      IF @pWorkState IS NOT NULL
        BEGIN
            INSERT INTO #tmp_state_code
            SELECT      LTRIM(RTRIM(m.n.value('.[1]', 'varchar(8000)'))) AS state_code
            FROM        (SELECT CAST('<XMLRoot><RowData>'
                                     + REPLACE(@pWorkState, ',', '</RowData><RowData>')
                                     + '</RowData></XMLRoot>' AS XML) AS x)t
            CROSS APPLY x.nodes('/XMLRoot/RowData')m(n)
        END

      CREATE TABLE #tmp_res_code
        (
           res_code VARCHAR(2)
        )

      IF @pResState IS NOT NULL
        BEGIN
            INSERT INTO #tmp_res_code
            SELECT      LTRIM(RTRIM(m.n.value('.[1]', 'varchar(8000)'))) AS state_code
            FROM        (SELECT CAST('<XMLRoot><RowData>'
                                     + REPLACE(@pResState, ',', '</RowData><RowData>')
                                     + '</RowData></XMLRoot>' AS XML) AS x)t
            CROSS APPLY x.nodes('/XMLRoot/RowData')m(n)
        END

      CREATE TABLE #tmp_client_Id
        (
           client_id INT
        )

      IF @pClient_from IS NOT NULL
        BEGIN
            SET @Sql='INSERT INTO #tmp_client_Id Select '
                     + REPLACE(@pClient_from, ',', ' UNION ALL Select ')

            EXEC sp_executesql
              @Sql
        END

      CREATE TABLE #tmp_office_id
        (
           office_id INT
        )

      IF @pOffice IS NOT NULL
        BEGIN
            SET @Sql='INSERT INTO #tmp_office_id Select '
                     + REPLACE(@pOffice, ',', ' UNION ALL Select ')

            EXEC sp_executesql
              @Sql
        END

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        )

      IF @pProject_from IS NOT NULL
        BEGIN
            SET @Sql='INSERT INTO #tmp_project_id Select '
                     + REPLACE(@pProject_from, ',', ' UNION ALL Select ')

            EXEC sp_executesql
              @Sql
        END

      --  -----------------------------------
      --  Parameter/criteria string
      --  -----------------------------------
      SET @ParamStr = ''

      IF @pWorkState IS NOT NULL
        BEGIN
            SET @ParamStr = @ParamStr + 'Work State: ' + @pWorkState
        END

      IF @pResState IS NOT NULL
        BEGIN
            SET @ParamStr = @ParamStr + 'Residence State: ' + @pResState
        END

      IF @pOffice IS NOT NULL
        SET @ParamStr = concat(@ParamStr, 'Office: ', (SELECT     CONVERT(VARCHAR(MAX), office.process_center_name)
                                                                  + ', '
                                                       FROM       CapsPay.Ax_office office
                                                       INNER JOIN #tmp_office_id ON office.office_id = #tmp_office_id.office_id
                                                       FOR XML PATH('')))
      ELSE
        SET @ParamStr = @ParamStr + ';    '

      IF @pClient_from IS NOT NULL
        SET @ParamStr = concat(@ParamStr, 'Client #: ', (SELECT     CONVERT(VARCHAR(MAX), clc.am_customer_num)
                                                                    + ', '
                                                         FROM       CapsPay.Cl_client clc
                                                         INNER JOIN #tmp_Client_id ON clc.client_id = #tmp_client_id.client_id
                                                         FOR XML PATH('')))

      IF @pProject_from IS NOT NULL
        SET @ParamStr = concat(@ParamStr, 'Project: ', (SELECT     CONVERT(VARCHAR(MAX), proj.proj_name) + ', '
                                                        FROM       CapsPay.Cl_project proj
                                                        INNER JOIN #tmp_project_id ON proj.project_id = #tmp_project_id.project_id
                                                        FOR XML PATH('')))

      IF @pCPJob_from IS NOT NULL
        BEGIN
            SET @ParamStr =concat(@ParamStr, 'Client Production Job: ', @pCPJob_from)

            IF @pCPJob_to IS NOT NULL
               AND @pCPJob_to != @pCPJob_from
              SET @ParamStr = concat(@ParamStr, ' to ', @pCPJob_to, ';    ')
            ELSE
              SET @ParamStr =concat(@ParamStr, ';    ')
        END

      IF @pInvoiceDate_from IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Invoice Date: ', format(CAST(@pInvoiceDate_from AS DATE), 'MM/dd/yyyy'))

            IF @pInvoiceDate_to IS NOT NULL
               AND @pInvoiceDate_to != @pInvoiceDate_from
              SET @ParamStr = concat(@ParamStr, ' to ', format(CAST(@pInvoiceDate_to AS DATE), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ')
        END

      IF @pCheckDate_from IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Check Date: ', format(CAST(@pCheckDate_from AS DATE), 'MM/dd/yyyy'))

            IF @pCheckDate_to IS NOT NULL
               AND @pCheckDate_to != @pCheckDate_from
              SET @ParamStr = concat(@ParamStr, ' to ', format(CAST(@pCheckDate_to AS DATE), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ')
        END

      IF @pWorkDate_from IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Work Date: ', format(CAST(@pWorkDate_from AS DATE), 'MM/dd/yyyy'))

            IF @pWorkDate_to IS NOT NULL
               AND @pWorkDate_to != @pWorkDate_from
              SET @ParamStr = concat(@ParamStr, ' to ', format(CAST(@pWorkDate_to AS DATE), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @ParamStr =concat(@ParamStr, ';    ')
        END

      IF @plprintDays IS NOT NULL
        SET @ParamStr = concat(@ParamStr, 'Include Days: ', (CASE @plprintDays
                                                               WHEN 1 THEN
                                                                 'Yes'
                                                               ELSE
                                                                 'No'
                                                             END), ';    ')

      IF @plprintHours IS NOT NULL
        SET @ParamStr = concat(@ParamStr, 'Include Hours: ', (CASE @plprintHours
                                                                WHEN 1 THEN
                                                                  'Yes'
                                                                ELSE
                                                                  'No'
                                                              END), ';    ')

      IF @plprintYTD IS NOT NULL
        SET @ParamStr = concat(@ParamStr, 'Include YTD Amount: ', (CASE @plprintYTD
                                                                     WHEN 1 THEN
                                                                       'Yes'
                                                                     ELSE
                                                                       'No'
                                                                   END), ';    ')

      IF @pAggregateBy IS NOT NULL
        SET @ParamStr = concat(@ParamStr, 'Aggregate By: ', @pAggregateBy, ';    ')

      IF @pOrderBy IS NOT NULL
        SET @ParamStr = concat(@ParamStr, 'Order By: ', @pOrderBy, ';    ')

      --  -----------------------------------
      --  Variables/Temp tables 
      --  -----------------------------------
      --
      --  variables 
      --
      IF(isnull((@pAggregateBy), '') = '')
        SET @pAggregateBy = 'Project'

      IF(isnull((@pAggregateBy), '') = '')
        SET @pAggregateBy = 'SSN'

      SET @UserName = (SELECT concat(isnull(usr.first_name, ''), ' ', isnull(usr.last_name, ''))
                       FROM   CapsPay.Sys_security_user usr
                       WHERE  usr.security_user_id = @pUserId)
      SET @Eor = (SELECT corp_name
                  FROM   CapsPay.Aa_eor
                  WHERE  eor_id = @peor
                         AND is_deleted = 0)
      SET @ReportTitle = 'Customer Employee Listing'

      --
      IF OBJECT_ID('tempdb..#tmpKeysTC') IS NOT NULL
        DROP TABLE #tmpKeysTC

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpKeys

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tResult

      --
      CREATE TABLE #tmpKeysTC
        (
           idpay_sheet           BIGINT,
           idtimecard_header     BIGINT,
           idclient_prod_job_num BIGINT,
           work_days             DECIMAL(18, 0),
           actual_work_hours     DECIMAL(18, 2),
           pay_units             DECIMAL(18, 2),
           gross                 DECIMAL(18, 2)
        )

      CREATE TABLE #tmpKeys
        (
           am_customer_num       VARCHAR(50),
           client_name           VARCHAR(100),
           proj_name             VARCHAR(100),
           idclient_prod_job_num BIGINT,
           ideor_employee        BIGINT,
           ideor_loan_out_corp   BIGINT,
           idpay_sheet_max       BIGINT,
           pay_date_max          DATE,
           work_days             DECIMAL(18, 0),
           actual_work_hours     DECIMAL(18, 2),
           pay_units             DECIMAL(18, 2),
           gross                 DECIMAL(18, 2)
        )

      CREATE TABLE #tResult
        (
           ideor_employee BIGINT,
           ccustno        VARCHAR(50),
           ccustprdno     VARCHAR(50),
           cprddesc       VARCHAR(150),
           cssn           VARCHAR(15),
           cempname       VARCHAR(150),
           cgender        VARCHAR(1),
           cemail         VARCHAR(150),
           cphoneno       VARCHAR(12),
           caddr1         VARCHAR(150),
           caddr2         VARCHAR(150),
           ccity          VARCHAR(150),
           cstate         VARCHAR(150),
           czip           VARCHAR(150),
           cfedid         VARCHAR(50),
           cempyco        VARCHAR(100),
           ccompany       VARCHAR(150),
           cjobname       VARCHAR(150),
           nytdamt        DECIMAL(16, 2),
           ndays          DECIMAL(10, 0),
           np001units     DECIMAL(16, 2),
           -- additional columns for AM variables
           am_creportuser VARCHAR(50),
           am_ccompany    VARCHAR(100),
           am_ctitle      VARCHAR(50),
           paramstr       VARCHAR(255)
        )

      IF @peor IS NULL -- Crystal Verify
        BEGIN
            SELECT *
            FROM   #tResult

            RETURN
        END

      INSERT #tmpKeysTC
      SELECT MAX(pay_sheet_id) AS idPay_sheet,
             timecard_header_id AS idTimecard_header,
             isnull(MAX(client_prod_job_num_id), 0) AS idclient_prod_job_num,
             CASE
               WHEN MAX(timecard_type) = 'HRC'
                    AND MAX(work_end_date) != MAX(work_start_date) THEN
                 DATEDIFF(DAY, MAX(work_start_date), MAX(work_end_date))
                 + 1
               ELSE
                 COUNT(DISTINCT CASE
                                  WHEN isnull(is_actual_work, 0) != 0
                                        OR (rate_units = 'H'
                                            AND isnull(pay_units, 0) != 0) THEN
                                    work_start_date
                                  ELSE
                                    NULL
                                END)
             END AS work_days,
             SUM(CASE
                   WHEN isnull(is_actual_work, 0) != 0 THEN
                     pay_units
                   ELSE
                     CASE
                       WHEN rate_units = 'H' THEN
                         isnull(pay_units, 0)
                       ELSE
                         0
                     END
                 END) AS actual_work_hours,
             SUM(CASE
                   WHEN rate_units = 'H' THEN
                     isnull(pay_units, 0)
                   ELSE
                     0
                 END) AS pay_units,
             SUM(isnull(pay_amount, 0)) AS gross
      FROM   (SELECT     tcHed.pay_sheet_id,
                         tcHed.timecard_header_id,
                         cliProd.client_prod_job_num_id,
                         tType.timecard_type,
                         tcHed.rate_units,
                         tcGross.work_start_date,
                         tcGross.work_end_date,
                         tcGross.is_actual_work,
                         tcGross.g_hours AS pay_units,
                         tcGross.g_gross AS pay_amount
              FROM       CapsPay.Pr_invoice_group inv_grp
              INNER JOIN CapsPay.Pr_invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                   AND inv.is_deleted = 0
                                                   AND inv_grp.is_deleted = 0
              INNER JOIN CapsPay.Pa_batch batch ON inv.invoice_id = batch.invoice_id
                                                   AND batch.is_deleted = 0
              INNER JOIN CapsPay.Cl_project proj ON batch.project_id = proj.project_id
              INNER JOIN CapsPay.Cl_client clc ON proj.client_id = clc.client_id
              INNER JOIN CapsPay.Tc_timecard_header tcHed ON batch.batch_id = tcHed.batch_id
                                                             AND tcHed.is_deleted = 0
              INNER JOIN CapsPay.Tc_timecard_gross tcGross ON tcHed.timecard_header_id = tcGross.timecard_header_id
                                                              AND tcGross.is_deleted = 0
              INNER JOIN CapsPay.Ps_pay_sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                                       AND sheet.is_deleted = 0
              INNER JOIN CapsPay.Tc_timecard_type tType ON tcHed.timecard_type_id = tType.timecard_type_id
              LEFT JOIN  CapsPay.Eo_eor_employee_address eor_emp_addr ON sheet.eor_employee_address_res_id = eor_emp_addr.eor_employee_address_id
              LEFT JOIN  CapsPay.Cl_client_prod_job_num cliProd ON COALESCE(tcGross.client_prod_job_num_id, batch.client_prod_job_num_id, proj.client_prod_job_num_id, 0) =
                                                                   cliProd.client_prod_job_num_id
              WHERE      inv_grp.eor_id = @peor
                         AND (@pClient_from IS NULL
                               OR (clc.client_id IN (SELECT *
                                                     FROM   #tmp_client_Id)))
                         AND (@pInvoiceDate_from IS NULL
                               OR (inv_grp.pay_date >= @pInvoiceDate_from
                                   AND inv_grp.pay_date <= @pInvoiceDate_to))
                         AND (@pCheckDate_from IS NULL
                               OR (sheet.pay_date >= @pCheckDate_from
                                   AND sheet.pay_date <= @pCheckDate_to))
                         AND (@pProject_from IS NULL
                               OR (proj.project_id IN (SELECT *
                                                       FROM   #tmp_project_id)))
                         AND (@pWorkDate_from IS NULL
                               OR (tcGross.work_start_date >= @pWorkDate_from
                                   AND tcGross.work_end_date <= @pWorkDate_to))
                         AND (@pCPJob_from IS NULL
                               OR (cliProd.prod_job_num >= @pCPJob_from
                                   AND cliProd.prod_job_num <= @pCPJob_to))
                         AND (@pWorkState IS NULL
                               OR (tcGross.work_state IN (SELECT *
                                                          FROM   #tmp_state_code)))
                         AND (@pResState IS NULL
                               OR (eor_emp_addr.state IN (SELECT *
                                                          FROM   #tmp_res_code)))
                         AND inv_grp.is_sent_to_accounting = 1
                         AND inv_grp.is_deleted = 0
              UNION ALL
              SELECT     tcHed.pay_sheet_id,
                         tcHed.timecard_header_id,
                         cliProd.client_prod_job_num_id,
                         tType.timecard_type,
                         tcHed.rate_units,
                         expense.expense_date AS work_start_date,
                         expense.expense_date AS work_end_date,
                         0 AS Is_Actual_Work,
                         expense.expense_quantity AS pay_units,
                         expense.expense_amount AS pay_amount
              FROM       CapsPay.Pr_invoice_group inv_grp
              INNER JOIN CapsPay.Pr_invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                   AND inv.is_deleted = 0
                                                   AND inv_grp.is_deleted = 0
              INNER JOIN CapsPay.Pa_batch batch ON inv.invoice_id = batch.invoice_id
                                                   AND batch.is_deleted = 0
              INNER JOIN CapsPay.Cl_project proj ON batch.project_id = proj.project_id
              INNER JOIN CapsPay.Cl_client clc ON proj.client_id = clc.client_id
              INNER JOIN CapsPay.Tc_timecard_header tcHed ON batch.batch_id = tcHed.batch_id
                                                             AND tcHed.is_deleted = 0
              INNER JOIN CapsPay.Tc_expense expense ON tcHed.timecard_header_id = expense.timecard_header_id
                                                       AND expense.is_deleted = 0
              INNER JOIN CapsPay.Ps_pay_sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                                       AND sheet.is_deleted = 0
              INNER JOIN CapsPay.Tc_timecard_type tType ON tcHed.timecard_type_id = tType.timecard_type_id
              LEFT JOIN  CapsPay.Eo_eor_employee_address eor_emp_addr ON sheet.eor_employee_address_res_id = eor_emp_addr.eor_employee_address_id
              LEFT JOIN  CapsPay.Cl_client_prod_job_num cliProd ON COALESCE(expense.client_prod_job_num_id, batch.client_prod_job_num_id, proj.client_prod_job_num_id, 0) =
                                                                   cliProd.client_prod_job_num_id
              WHERE      inv_grp.eor_id = @peor
                         AND (@pClient_from IS NULL
                               OR (clc.client_id IN (SELECT *
                                                     FROM   #tmp_client_Id)))
                         AND (@pInvoiceDate_from IS NULL
                               OR (inv_grp.pay_date >= @pInvoiceDate_from
                                   AND inv_grp.pay_date <= @pInvoiceDate_to))
                         AND (@pCheckDate_from IS NULL
                               OR (sheet.pay_date >= @pCheckDate_from
                                   AND sheet.pay_date <= @pCheckDate_to))
                         AND (@pProject_from IS NULL
                               OR (proj.project_id IN (SELECT *
                                                       FROM   #tmp_project_id)))
                         AND (@pWorkDate_from IS NULL
                               OR (expense.expense_date >= @pWorkDate_from
                                   AND expense.expense_date <= @pWorkDate_to))
                         AND (@pCPJob_from IS NULL
                               OR (cliProd.prod_job_num >= @pCPJob_from
                                   AND cliProd.prod_job_num <= @pCPJob_to))
                         AND (@pWorkState IS NULL
                               OR (expense.work_state IN (SELECT *
                                                          FROM   #tmp_state_code)))
                         AND (@pResState IS NULL
                               OR (eor_emp_addr.state IN (SELECT *
                                                          FROM   #tmp_res_code)))
                         AND inv_grp.is_sent_to_accounting = 1
                         AND inv_grp.is_deleted = 0
              UNION ALL
              SELECT     tcHed.pay_sheet_id,
                         tcHed.timecard_header_id,
                         cliProd.client_prod_job_num_id,
                         tType.timecard_type,
                         tcHed.rate_units,
                         other.other_pay_date AS work_start_date,
                         other.other_pay_date AS work_end_date,
                         0 AS Is_Actual_Work,
                         other.other_pay_quantity AS pay_units,
                         other.other_pay_total_gross AS pay_amount
              FROM       CapsPay.Pr_invoice_group inv_grp
              INNER JOIN CapsPay.Pr_invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                   AND inv.is_deleted = 0
                                                   AND inv_grp.is_deleted = 0
              INNER JOIN CapsPay.Pa_batch batch ON inv.invoice_id = batch.invoice_id
                                                   AND batch.is_deleted = 0
              INNER JOIN CapsPay.Cl_project proj ON batch.project_id = proj.project_id
              INNER JOIN CapsPay.Cl_client clc ON proj.client_id = clc.client_id
              INNER JOIN CapsPay.Tc_timecard_header tcHed ON batch.batch_id = tcHed.batch_id
                                                             AND tcHed.is_deleted = 0
              INNER JOIN CapsPay.Tc_other_pay other ON tcHed.timecard_header_id = other.timecard_header_id
                                                       AND other.is_deleted = 0
              INNER JOIN CapsPay.Ps_pay_sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                                       AND sheet.is_deleted = 0
              INNER JOIN CapsPay.Tc_timecard_type tType ON tcHed.timecard_type_id = tType.timecard_type_id
              LEFT JOIN  CapsPay.Eo_eor_employee_address eor_emp_addr ON sheet.eor_employee_address_res_id = eor_emp_addr.eor_employee_address_id
              LEFT JOIN  CapsPay.Cl_client_prod_job_num cliProd ON COALESCE(batch.client_prod_job_num_id, proj.client_prod_job_num_id, 0) = cliProd.client_prod_job_num_id
              WHERE      inv_grp.eor_id = @peor
                         AND (@pClient_from IS NULL
                               OR (clc.client_id IN (SELECT *
                                                     FROM   #tmp_client_Id)))
                         AND (@pInvoiceDate_from IS NULL
                               OR (inv_grp.pay_date >= @pInvoiceDate_from
                                   AND inv_grp.pay_date <= @pInvoiceDate_to))
                         AND (@pCheckDate_from IS NULL
                               OR (sheet.pay_date >= @pCheckDate_from
                                   AND sheet.pay_date <= @pCheckDate_to))
                         AND (@pProject_from IS NULL
                               OR (proj.project_id IN (SELECT *
                                                       FROM   #tmp_project_id)))
                         AND (@pWorkDate_from IS NULL
                               OR (other.other_pay_date >= @pWorkDate_from
                                   AND other.other_pay_date <= @pWorkDate_to))
                         AND (@pCPJob_from IS NULL
                               OR (cliProd.prod_job_num >= @pCPJob_from
                                   AND cliProd.prod_job_num <= @pCPJob_to))
                         AND (@pWorkState IS NULL
                               OR (other.work_state IN (SELECT *
                                                        FROM   #tmp_state_code)))
                         AND (@pResState IS NULL
                               OR (eor_emp_addr.state IN (SELECT *
                                                          FROM   #tmp_res_code)))
                         AND inv_grp.is_sent_to_accounting = 1
                         AND inv_grp.is_deleted = 0)zz
      GROUP  BY
        timecard_header_id

      --
      INSERT #tmpKeys
      SELECT     CASE
                   WHEN @pAggregateBy = 'Employee' THEN
                     ''
                   ELSE
                     cli.am_customer_num
                 END AS am_customer_num,
                 CASE
                   WHEN @pAggregateBy = 'Employee' THEN
                     ''
                   ELSE
                     cli.client_name
                 END AS Client_Name,
                 CASE
                   WHEN @pAggregateBy = 'Employee'
                         OR @pAggregateBy = 'Client' THEN
                     ''
                   ELSE
                     proj.proj_name
                 END AS Proj_Name,
                 isnull(cliProd.client_prod_job_num_id, 0) AS idclient_prod_job_num,
                 sheet.eor_employee_id AS ideor_employee,
                 sheet.eor_loan_out_corp_id AS ideor_loan_out_corp,
                 MAX(sheet.pay_sheet_id) AS idPay_sheet_max,-- most recent pay_sheet
                 MAX(inv_grp.pay_date) AS pay_date_max,-- last pay date
                 SUM(#tmpkeystc.work_days) AS work_days,
                 SUM(#tmpkeystc.actual_work_hours) AS actual_work_hours,
                 SUM(#tmpkeystc.pay_units) AS pay_units,
                 SUM(#tmpkeystc.gross) AS gross
      FROM       #tmpKeysTC
      INNER JOIN CapsPay.Tc_timecard_header tcHeader ON #tmpkeystc.idtimecard_header = tcHeader.timecard_header_id
                                                        AND tcHeader.is_deleted = 0
      INNER JOIN CapsPay.Ps_pay_sheet sheet ON tcHeader.pay_sheet_id = sheet.pay_sheet_id
                                               AND sheet.is_deleted = 0
      INNER JOIN CapsPay.Pa_batch batch ON tcHeader.batch_id = batch.batch_id
                                           AND batch.is_deleted = 0
      INNER JOIN CapsPay.Pr_invoice inv ON batch.invoice_id = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN CapsPay.Pr_invoice_group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                     AND inv_grp.is_deleted = 0
      INNER JOIN CapsPay.Cl_project proj ON batch.project_id = proj.project_id
      INNER JOIN CapsPay.Cl_client cli ON proj.client_id = cli.client_id
      INNER JOIN CapsPay.Ax_office office ON inv_grp.office_id = office.office_id
      INNER JOIN CapsPay.Eo_eor_employee eor_emp ON sheet.eor_employee_id = eor_emp.eor_employee_id
      LEFT JOIN  CapsPay.Eo_eor_employee_address eor_emp_addr ON sheet.eor_employee_address_res_id = eor_emp_addr.eor_employee_address_id
      LEFT JOIN  CapsPay.Cl_client_prod_job_num cliProd ON #tmpkeystc.idclient_prod_job_num = cliProd.client_prod_job_num_id
      GROUP      BY
        CASE
          WHEN @pAggregateBy = 'Employee' THEN
            ''
          ELSE
            cli.am_customer_num
        END,
        CASE
          WHEN @pAggregateBy = 'Employee' THEN
            ''
          ELSE
            cli.client_name
        END,
        CASE
          WHEN @pAggregateBy = 'Employee'
                OR @pAggregateBy = 'Client' THEN
            ''
          ELSE
            proj.proj_name
        END,
        isnull(cliProd.client_prod_job_num_id, 0),
        sheet.eor_employee_id,
        sheet.eor_loan_out_corp_id

      --  -----------------------------------
      --  output table 
      --  -----------------------------------
      INSERT #tResult
             (ideor_employee,
              ccustno,
              ccustprdno,
              cprddesc,
              cssn,
              cempname,
              cgender,
              cemail,
              cphoneno,
              caddr1,
              caddr2,
              ccity,
              cstate,
              czip,
              cfedid,
              cempyco,
              ccompany,
              cjobname,
              nytdamt,
              ndays,
              np001units,
              am_creportuser,
              am_ccompany,
              am_ctitle,
              paramstr)
      SELECT     MAX(#tmpkeys.ideor_employee) AS ideor_employee,
                 MAX(#tmpkeys.am_customer_num) AS am_customer_num,
                 CASE
                   WHEN @pAggregateBy = 'CPJN'
                         OR @pCPJob_from IS NOT NULL THEN
                     MAX(cliProd.prod_job_num)
                   ELSE
                     ''
                 END AS prod_job_num,
                 CASE
                   WHEN @pAggregateBy = 'CPJN'
                         OR @pCPJob_from IS NOT NULL THEN
                     MAX(cliProd.description)
                   ELSE
                     ''
                 END AS description,
                 sheet.ssn,
                 concat((isnull(concat(MAX(sheet.last_name), ', '), '')), isnull(MAX(sheet.first_name), ''), (isnull(concat(' ', MAX(sheet.middle_initial)), ''))) AS employee_name,
                 MAX(mast.gender),
                 MAX(mast.email),
                 MAX(mast.phone1),
                 isnull(MAX(eor_emp_addr.addr_line_1), NULL),
                 isnull(CONVERT(VARCHAR, MAX(eor_emp_addr.addr_line_2)), ''),
                 isnull((MAX(eor_emp_addr.city)), ''),
                 isnull((MAX(eor_emp_addr.state)), ''),
                 isnull(CONVERT(VARCHAR, MAX(eor_emp_addr.zip)), ''),
                 loan_out.fed_id,
                 MAX(loan_out.corp_name) AS corp_name,
                 #tmpkeys.client_name,
                 CASE
                   WHEN @pAggregateBy = 'CPJN' THEN
                     ''
                   ELSE
                     #tmpkeys.proj_name
                 END AS Proj_Name,
                 SUM(#tmpkeys.gross) AS gross,
                 SUM(#tmpkeys.work_days) AS work_days,
                 SUM(CASE
                       WHEN #tmpkeys.actual_work_hours = 0 THEN
                         pay_units
                       ELSE
                         actual_work_hours
                     END) AS work_hours,
                 @UserName AS AM_cReportUser,
                 @Eor AS AM_cCompany,
                 @ReportTitle AS AM_cTitle,
                 CASE
                   WHEN @pPrintParams = 1 THEN
                     @ParamStr
                   ELSE
                     ''
                 END
      FROM       #tmpKeys
      LEFT JOIN  CapsPay.Ps_pay_sheet sheet ON #tmpkeys.idpay_sheet_max = sheet.pay_sheet_id
                                               AND sheet.is_deleted = 0
      INNER JOIN CapsPay.Eo_eor_employee eor_emp ON #tmpkeys.ideor_employee = eor_emp.eor_employee_id
      INNER JOIN CapsPay.Eo_eor_employee_master mast ON eor_emp.eor_employee_master_id = mast.eor_employee_master_id
      LEFT JOIN  CapsPay.Eo_eor_loan_out_corp loan_out ON #tmpkeys.ideor_loan_out_corp = loan_out.eor_loan_out_corp_id
      LEFT JOIN  CapsPay.Eo_eor_employee_address eor_emp_addr ON sheet.eor_employee_address_res_id = eor_emp_addr.eor_employee_address_id
      LEFT JOIN  CapsPay.Cl_client_prod_job_num cliProd ON #tmpkeys.idclient_prod_job_num = cliProd.client_prod_job_num_id
      GROUP      BY
        #tmpkeys.client_name,
        CASE
          WHEN @pAggregateBy = 'CPJN' THEN
            ''
          ELSE
            #tmpkeys.proj_name
        END,
        sheet.ssn,
        loan_out.fed_id

      --  -----------------------------------
      --  final sorted resultset
      --  -----------------------------------
      SELECT *
      FROM   #tResult
      ORDER  BY
        ccompany,
        cjobname,
        ccustprdno,
        cprddesc,
        CASE
          WHEN @pOrderBy = 'SSN' THEN
            cssn
          ELSE
            cempname
        END,
        cempname,
        cfedid

      IF OBJECT_ID('tempdb..#tmpKeysTC') IS NOT NULL
        DROP TABLE #tmpKeysTC

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpKeys

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tResult

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_office_id') IS NOT NULL
        DROP TABLE #tmp_office_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

      IF OBJECT_ID('tempdb..#tmp_state_code') IS NOT NULL
        DROP TABLE #tmp_state_code

      IF OBJECT_ID('tempdb..#tmp_res_code') IS NOT NULL
        DROP TABLE #tmp_res_code
  END 
