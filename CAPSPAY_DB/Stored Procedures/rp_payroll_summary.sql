SET Quoted_identifier OFF

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[rp_payroll_summary] @P_Client_Ids         VARCHAR(Max),
                                                @P_Project_Ids        VARCHAR(Max),
                                                @P_Invoice_Group_From BIGINT,
                                                @P_Invoice_Group_To   BIGINT,
                                                @P_Invoice_From       BIGINT,
                                                @P_Invoice_To         BIGINT,
                                                @P_Invoice_Date_From  DATE,
                                                @P_Invoice_Date_To    DATE,
                                                @P_Aggregate_By       VARCHAR(50),
                                                @P_Print_Params       SMALLINT,
                                                @P_Eor                BIGINT,
                                                @P_User_Id            BIGINT
AS
    SPROC:

    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
      -- Development
      DECLARE @V_Param_Str VARCHAR(8000) --VARBINARY(8000)
      DECLARE @V_User_Name VARCHAR(8000) --VARBINARY(8000)
      DECLARE @V_Logo_Path VARCHAR(8000) --VARBINARY(8000)
      DECLARE @V_Corp_Name VARCHAR(8000) --VARBINARY(8000)
      DECLARE @V_Report_Title VARCHAR(8000) --VARBINARY(8000)
      DECLARE @V_Idinvoice_Group VARCHAR(8000) --VARBINARY(8000)
      DECLARE @V_Invoice_Num VARCHAR(8000) --VARBINARY(8000)
      DECLARE @V_Client_Id VARCHAR(8000) --VARBINARY(8000)
      DECLARE @V_Batches VARCHAR(8000) --VARBINARY(8000)
      DECLARE @V_Sql NVARCHAR(Max);

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      SET @V_Sql='INSERT INTO #tmp_client_id Select '
                 + REPLACE(@P_Client_Ids, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @V_Sql

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        )

      SET @V_Sql='INSERT INTO #tmp_project_id Select '
                 + REPLACE(@P_Project_Ids, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @V_Sql

      IF isnull(CONVERT(VARCHAR, @P_Eor), '') = '' -- running from report designer, not Application
        BEGIN
            SET @P_Invoice_Group_From = 483
            SET @P_Invoice_Group_To = 483
            SET @P_Eor = 1
            SET @P_User_Id = 8
        END

      --  -----------------------------------
      --  Parameter/criteria string
      --  -----------------------------------
      SET @V_Param_Str = ''

      IF @P_Client_Ids IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Client: ', @P_Client_Ids, ';    ')
        END

      IF @P_Project_Ids IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Project: ', @P_Project_Ids, ';    ')
        END

      IF @P_Invoice_Group_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Invoice Group: ', @P_Invoice_Group_From)

            IF @P_Invoice_Group_To IS NOT NULL
               AND @P_Invoice_Group_To != @P_Invoice_Group_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', @P_Invoice_Group_To, ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Invoice_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Invoice: ', @P_Invoice_From)

            IF @P_Invoice_To IS NOT NULL
               AND @P_Invoice_To != @P_Invoice_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', @P_Invoice_To, ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Invoice Date: ', format(@P_Invoice_Date_From, 'MM/dd/yyyy'))

            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', format(@P_Invoice_Date_To, 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Aggregate_By IS NOT NULL
        SET @V_Param_Str = concat(@V_Param_Str, 'Aggregate By: ', @P_Aggregate_By, ';    ')

      --  -----------------------------------
      --  Temp tables/variables 
      --  -----------------------------------
      IF OBJECT_ID('tempdb..#tmpPSTx') IS NOT NULL
        DROP TABLE #tmppstx

      IF OBJECT_ID('tempdb..#tmpPSTx2') IS NOT NULL
        DROP TABLE #tmppstx2

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#tmpProject') IS NOT NULL
        DROP TABLE #tmpproject

      IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport

      ----------------------------------------------------------------------------------------------------
      SET @V_User_Name = (SELECT concat(isnull(usr.first_name, ''), ' ', isnull(usr.last_name, ''))
                          FROM   Capspay.Sys_Security_User usr
                          WHERE  usr.security_user_id = @P_User_Id)
      SET @V_Logo_Path = (SELECT isnull(logo_path, '')
                          FROM   Capspay.Aa_Eor
                          WHERE  eor_id = @P_Eor
                                 AND is_deleted = 0)
      SET @V_Corp_Name = (SELECT corp_name
                          FROM   Capspay.Aa_Eor
                          WHERE  eor_id = @P_Eor
                                 AND is_deleted = 0)
      SET @V_Report_Title = 'Payroll Summary Report'

      CREATE TABLE #tmpkeys
        (
           caggregate      VARCHAR(50),
           idinvoice_group BIGINT,
           pay_date        DATE,
           client_name     VARCHAR(4000),
           contract_type   VARCHAR(4000),
           proj_name       VARCHAR(4000),
           PRIMARY KEY(idinvoice_group)
        )

      CREATE INDEX Ix_tmpkeys_idinvoice_group
        ON #tmpkeys(idinvoice_group)

      CREATE TABLE #tmpproject
        (
           idproject    BIGINT,
           idclient     BIGINT,
           cur_pay_date DATE
        )

      CREATE INDEX Ix_tmpproject_idproject
        ON #tmpproject(idproject)

      --  -----------------------------------
      --  check parameters
      --  -----------------------------------
      SET @V_Idinvoice_Group = NULL
      SET @V_Invoice_Num = NULL
      SET @V_Client_Id = NULL
      SET @V_Batches = NULL

      --  default aggregation
      IF isnull(@P_Aggregate_By, '') = ''
        SET @P_Aggregate_By = 'Invoice'

      --  default to ytd 
      IF isnull(@P_Invoice_Date_From, '') = ''
        BEGIN
            SET @P_Invoice_Date_From = concat(format(GETDATE(), 'yyyy'), '-01-01')
            SET @P_Invoice_Date_To = CONVERT(DATE, GETDATE())
        END

      --  check for invoice
      IF isnull(@P_Invoice_From, '') != ''
         AND @P_Invoice_From = @P_Invoice_To
        SET @V_Idinvoice_Group = (SELECT DISTINCT
                                         invoice_group_id
                                  FROM   Capspay.Pr_Invoice
                                  WHERE  invoice_num = @P_Invoice_From
                                         AND is_deleted = 0)

      IF (isnull(@P_Invoice_Group_From, '') != ''
          AND @P_Invoice_Group_From = @P_Invoice_Group_To)
          OR @V_Idinvoice_Group IS NOT NULL
        BEGIN
            IF @V_Idinvoice_Group IS NULL
              SET @V_Idinvoice_Group = @P_Invoice_Group_From

            SET @V_Invoice_Num = (SELECT STUFF((SELECT DISTINCT
                                                       concat(',', invoice_num)
                                                FROM   Capspay.Pr_Invoice
                                                WHERE  invoice_group_id = @V_Idinvoice_Group
                                                       AND is_deleted = 0
                                                ORDER  BY
                                                 concat(',', invoice_num)
                                                FOR Xml Path ('')), 1, 1, ''))

            INSERT #tmpproject
            SELECT     proj.project_id,
                       proj.client_id,
                       inv_grp.pay_date
            FROM       Capspay.Pr_Invoice_Group inv_grp
            INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                 AND inv.is_deleted = 0
            INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                 AND batch.is_deleted = 0
            INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
                                                  AND proj.is_deleted = 0
            WHERE      inv_grp.invoice_group_id = @V_Idinvoice_Group

            SET @V_Batches = (SELECT STUFF((SELECT     DISTINCT
                                                       concat(',', pabatch.batch_id)
                                            FROM       Capspay.Pa_Batch pabatch
                                            INNER JOIN Capspay.Pr_Invoice prinvoice ON pabatch.invoice_id = prinvoice.invoice_id
                                            WHERE      prinvoice.invoice_group_id = @V_Idinvoice_Group
                                                       AND prinvoice.is_deleted = 0
                                                       AND pabatch.is_deleted = 0
                                            ORDER      BY
                                             concat(',', pabatch.batch_id)
                                            FOR Xml Path ('')), 1, 1, ''))
            SET @P_Invoice_Date_To =(SELECT pay_date
                                     FROM   Capspay.Pr_Invoice_Group
                                     WHERE  invoice_group_id = @V_Idinvoice_Group
                                            AND is_deleted = 0)
        END

      --  -----------------------------------
      --  Grab the keys
      --  -----------------------------------
      INSERT #tmpkeys
      SELECT     CAST(isnull(@V_Invoice_Num, 'ZZZZZ') AS VARCHAR(100)) AS caggregate,
                 inv_grp.invoice_group_id,
                 inv_grp.pay_date,
                 STUFF((SELECT     DISTINCT
                                   concat(', ', (CASE
                                                   WHEN isnull(clAddr1.production_company, '') != '' THEN
                                                     clAddr1.production_company
                                                   ELSE
                                                     cli1.client_name
                                                 END))
                        FROM       Capspay.Pr_Invoice_Group inv_grp1
                        INNER JOIN Capspay.Pr_Invoice inv1 ON inv_grp1.invoice_group_id = inv1.invoice_group_id
                                                              AND inv1.is_deleted = 0
                        INNER JOIN Capspay.Pa_Batch batch1 ON inv1.invoice_id = batch1.invoice_id
                                                              AND batch1.is_deleted = 0
                        INNER JOIN Capspay.Cl_Project proj1 ON batch1.project_id = proj1.project_id
                                                               AND proj1.is_deleted = 0
                        INNER JOIN Capspay.Cl_Client projcli1 ON proj1.client_id = projcli1.client_id
                                                                 AND projcli1.is_deleted = 0
                        INNER JOIN Capspay.Cl_Client cli1 ON COALESCE(projcli1.client_parent_id, projcli1.client_id) = cli1.client_id
                                                             AND cli1.is_deleted = 0
                        LEFT JOIN  Capspay.Cl_Client_Billing_Contact clAddr1 ON cli1.client_id = clAddr1.client_id
                                                                                AND clAddr1.addr_type = 'P'
                                                                                AND clAddr1.is_deleted = 0
                        WHERE      inv_grp1.invoice_group_id = inv_grp.invoice_group_id
                        ORDER      BY
                         concat(', ', (CASE
                                         WHEN isnull(clAddr1.production_company, '') != '' THEN
                                           clAddr1.production_company
                                         ELSE
                                           cli1.client_name
                                       END))
                        FOR Xml Path ('')), 1, 2, '') AS Client_Name,
                 STUFF((SELECT     DISTINCT
                                   concat(', ', contr_type.contract_type)
                        FROM       Capspay.Pr_Invoice_Group inv_grp1
                        INNER JOIN Capspay.Pr_Invoice inv1 ON inv_grp1.invoice_group_id = inv1.invoice_group_id
                                                              AND inv1.is_deleted = 0
                        INNER JOIN Capspay.Pa_Batch batch1 ON inv1.invoice_id = batch1.invoice_id
                                                              AND batch1.is_deleted = 0
                        INNER JOIN Capspay.Cl_Project proj1 ON batch1.project_id = proj1.project_id
                                                               AND proj1.is_deleted = 0
                        INNER JOIN Capspay.Hg_Contract_Type contr_type ON contr_type.contract_type_id = proj1.contract_type_id
                                                                          AND contr_type.is_deleted = 0
                        WHERE      inv_grp1.invoice_group_id = inv_grp.invoice_group_id
                        ORDER      BY
                         concat(', ', contr_type.contract_type)
                        FOR Xml Path ('')), 1, 2, '') AS contract_type,
                 REPLACE(STUFF((SELECT     DISTINCT
                                           concat(', ', proj1.proj_name)
                                FROM       Capspay.Pr_Invoice_Group inv_grp1
                                INNER JOIN Capspay.Pr_Invoice inv1 ON inv_grp1.invoice_group_id = inv1.invoice_group_id
                                                                      AND inv1.is_deleted = 0
                                INNER JOIN Capspay.Pa_Batch batch1 ON inv1.invoice_id = batch1.invoice_id
                                                                      AND batch1.is_deleted = 0
                                INNER JOIN Capspay.Cl_Project proj1 ON batch1.project_id = proj1.project_id
                                                                       AND proj1.is_deleted = 0
                                INNER JOIN Capspay.Hg_Contract_Type contr_type ON contr_type.contract_type_id = proj1.contract_type_id
                                                                                  AND contr_type.is_deleted = 0
                                WHERE      inv_grp1.invoice_group_id = inv_grp.invoice_group_id
                                ORDER      BY
                                 concat(', ', proj1.proj_name)
                                FOR Xml Path ('')), 1, 2, ''), '&amp;', '&') AS Proj_Name
      FROM       Capspay.Pr_Invoice_Group inv_grp
      INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN Capspay.Cl_Client projcli ON proj.client_id = projcli.client_id
                                              AND projcli.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cli ON COALESCE(projcli.client_parent_id, projcli.client_id) = cli.client_id
                                          AND cli.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Client_Billing_Contact clAddr ON cli.client_id = clAddr.client_id
                                                             AND clAddr.addr_type = 'P'
                                                             AND clAddr.is_deleted = 0
      WHERE      (inv_grp.eor_id = @P_Eor
                  AND (@P_Invoice_Group_From IS NULL
                        OR (inv_grp.invoice_group_id >= @P_Invoice_Group_From
                            AND inv_grp.invoice_group_id <= @P_Invoice_Group_To))
                  AND (@P_Invoice_From IS NULL
                        OR (inv.invoice_num >= @P_Invoice_From
                            AND inv.invoice_num <= @P_Invoice_To))
                  AND (@P_Client_Ids IS NULL
                        OR (cli.client_id IN (SELECT client_id
                                              FROM   #tmp_client_id)))
                  AND (@P_Project_Ids IS NULL
                        OR (proj.project_id IN (SELECT project_id
                                                FROM   #tmp_project_id)))
                  AND (@P_Invoice_Date_From IS NULL
                        OR (inv_grp.pay_date >= @P_Invoice_Date_From
                            AND inv_grp.pay_date <= @P_Invoice_Date_To))
                  AND (inv_grp.is_sent_to_accounting = 1
                        OR ((@P_Invoice_Group_From IS NOT NULL
                             AND @P_Invoice_Group_From = @P_Invoice_Group_To)
                             OR (@P_Invoice_From IS NOT NULL
                                 AND @P_Invoice_From = @P_Invoice_To)))
                  AND inv_grp.is_deleted = 0)
      GROUP      BY
        inv_grp.invoice_group_id,
        inv_grp.pay_date
      UNION
      SELECT     CAST(isnull(@V_Invoice_Num, 'ZZZZZ') AS VARCHAR(100)) AS caggregate,
                 inv_grp.invoice_group_id,
                 #tmpproject.cur_pay_date AS pay_date,
                 STUFF((SELECT     DISTINCT
                                   concat(', ', (CASE
                                                   WHEN isnull(clAddr1.production_company, '') != '' THEN
                                                     clAddr1.production_company
                                                   ELSE
                                                     cli1.client_name
                                                 END))
                        FROM       Capspay.Pr_Invoice_Group inv_grp1
                        INNER JOIN Capspay.Pr_Invoice inv1 ON inv_grp1.invoice_group_id = inv1.invoice_group_id
                                                              AND inv1.is_deleted = 0
                        INNER JOIN Capspay.Pa_Batch batch1 ON inv1.invoice_id = batch1.invoice_id
                                                              AND batch1.is_deleted = 0
                        INNER JOIN Capspay.Cl_Project proj1 ON batch1.project_id = proj1.project_id
                                                               AND proj1.is_deleted = 0
                        INNER JOIN Capspay.Cl_Client projcli1 ON proj1.client_id = projcli1.client_id
                                                                 AND projcli1.is_deleted = 0
                        INNER JOIN Capspay.Cl_Client cli1 ON COALESCE(projcli1.client_parent_id, projcli1.client_id) = cli1.client_id
                                                             AND cli1.is_deleted = 0
                        LEFT JOIN  Capspay.Cl_Client_Billing_Contact clAddr1 ON cli1.client_id = clAddr1.client_id
                                                                                AND clAddr1.addr_type = 'P'
                                                                                AND clAddr1.is_deleted = 0
                        WHERE      inv_grp1.invoice_group_id = inv_grp.invoice_group_id
                        ORDER      BY
                         concat(', ', (CASE
                                         WHEN isnull(clAddr1.production_company, '') != '' THEN
                                           clAddr1.production_company
                                         ELSE
                                           cli1.client_name
                                       END))
                        FOR Xml Path ('')), 1, 2, '') AS Client_Name,
                 STUFF((SELECT     DISTINCT
                                   concat(', ', contr_type.contract_type)
                        FROM       Capspay.Pr_Invoice_Group inv_grp1
                        INNER JOIN Capspay.Pr_Invoice inv1 ON inv_grp1.invoice_group_id = inv1.invoice_group_id
                                                              AND inv1.is_deleted = 0
                        INNER JOIN Capspay.Pa_Batch batch1 ON inv1.invoice_id = batch1.invoice_id
                                                              AND batch1.is_deleted = 0
                        INNER JOIN Capspay.Cl_Project proj1 ON batch1.project_id = proj1.project_id
                                                               AND proj1.is_deleted = 0
                        INNER JOIN Capspay.Hg_Contract_Type contr_type ON contr_type.contract_type_id = proj1.contract_type_id
                                                                          AND contr_type.is_deleted = 0
                        WHERE      inv_grp1.invoice_group_id = inv_grp.invoice_group_id
                        ORDER      BY
                         concat(', ', contr_type.contract_type)
                        FOR Xml Path ('')), 1, 2, '') AS client_type,
                 REPLACE(STUFF((SELECT     DISTINCT
                                           concat(', ', proj1.proj_name)
                                FROM       Capspay.Pr_Invoice_Group inv_grp1
                                INNER JOIN Capspay.Pr_Invoice inv1 ON inv_grp1.invoice_group_id = inv1.invoice_group_id
                                                                      AND inv1.is_deleted = 0
                                INNER JOIN Capspay.Pa_Batch batch1 ON inv1.invoice_id = batch1.invoice_id
                                                                      AND batch1.is_deleted = 0
                                INNER JOIN Capspay.Cl_Project proj1 ON batch1.project_id = proj1.project_id
                                                                       AND proj1.is_deleted = 0
                                INNER JOIN Capspay.Hg_Contract_Type contr_type ON contr_type.contract_type_id = proj1.contract_type_id
                                                                                  AND contr_type.is_deleted = 0
                                WHERE      inv_grp1.invoice_group_id = inv_grp.invoice_group_id
                                ORDER      BY
                                 concat(', ', proj1.proj_name)
                                FOR Xml Path ('')), 1, 2, ''), '&amp;', '&') AS Proj_Name
      FROM       #tmpproject
      INNER JOIN Capspay.Pa_Batch batch ON #tmpproject.idproject = batch.project_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON batch.invoice_id = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                     AND inv_grp.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON #tmpproject.idproject = proj.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN Capspay.Cl_Client projcli ON proj.client_id = projcli.client_id
                                              AND projcli.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cli ON COALESCE(projcli.client_parent_id, projcli.client_id) = cli.client_id
                                          AND cli.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Client_Billing_Contact clAddr ON cli.client_id = clAddr.client_id
                                                             AND clAddr.addr_type = 'P'
                                                             AND clAddr.is_deleted = 0
      WHERE      inv_grp.pay_date >= @P_Invoice_Date_From
                 AND inv_grp.pay_date <= @P_Invoice_Date_To
                 AND inv_grp.is_sent_to_accounting = 1
      GROUP      BY
        inv_grp.invoice_group_id,
        #tmpproject.cur_pay_date

      SELECT *
      INTO   #tmp_gross_lines
      FROM   (
             --Gross
             SELECT     tcg.work_start_date AS Work_Start_Date,
                        tcg.work_end_date AS Work_End_Date,
                        tcg.g_hours AS pay_units,
                        tcg.g_gross AS pay_amount,
                        tcg.pay_type_id,
                        tch.pay_sheet_id
             FROM       Capspay.Tc_Timecard_Header tch (Nolock)
             INNER JOIN Capspay.Tc_Timecard_Gross tcg (Nolock) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                  AND tcg.is_deleted = 0
             INNER JOIN Capspay.Pa_Batch pb (Nolock) ON pb.batch_id = tch.batch_id
                                                        AND pb.is_deleted = 0
             INNER JOIN Capspay.Pr_Invoice inv (Nolock) ON inv.invoice_id = pb.invoice_id
                                                           AND inv.is_deleted = 0
             INNER JOIN (SELECT DISTINCT
                                idinvoice_group AS Invoice_group_id
                         FROM   #tmpkeys) keys ON keys.invoice_group_id = inv.invoice_group_id
             WHERE      tch.is_deleted = 0
             --Expenses
             UNION ALL
             SELECT     tce.expense_date AS Work_Start_Date,
                        tce.expense_date AS Work_End_Date,
                        tce.expense_quantity AS pay_units,
                        tce.expense_amount AS pay_amount,
                        tce.pay_type_id,
                        tch.pay_sheet_id
             FROM       Capspay.Tc_Timecard_Header tch (Nolock)
             INNER JOIN Capspay.Tc_Expense tce (Nolock) ON tce.timecard_header_id = tch.timecard_header_id
                                                           AND tce.is_deleted = 0
             INNER JOIN Capspay.Pa_Batch pb (Nolock) ON pb.batch_id = tch.batch_id
                                                        AND pb.is_deleted = 0
             INNER JOIN Capspay.Pr_Invoice inv (Nolock) ON inv.invoice_id = pb.invoice_id
                                                           AND inv.is_deleted = 0
             INNER JOIN (SELECT DISTINCT
                                idinvoice_group AS Invoice_group_id
                         FROM   #tmpkeys) keys ON keys.invoice_group_id = inv.invoice_group_id
             WHERE      tch.is_deleted = 0
                        AND isnull(tch.timecard_type_id, 0) != 5
              --Other Pay
              UNION ALL
              SELECT     tco.other_pay_date AS Work_Start_Date,
                         tco.other_pay_date AS Work_End_Date,
                         tco.other_pay_quantity AS pay_units,
                         tco.other_pay_total_gross AS pay_amount,
                         tco.pay_type_id,
                         tch.pay_sheet_id
              FROM       Capspay.Tc_Timecard_Header tch (Nolock)
              INNER JOIN Capspay.Tc_Other_Pay tco (Nolock) ON tco.timecard_header_id = tch.timecard_header_id
                                                              AND tco.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch pb (Nolock) ON pb.batch_id = tch.batch_id
                                                         AND pb.is_deleted = 0
              INNER JOIN Capspay.Pr_Invoice inv (Nolock) ON inv.invoice_id = pb.invoice_id
                                                            AND inv.is_deleted = 0
              INNER JOIN (SELECT DISTINCT
                                 idinvoice_group AS Invoice_group_id
                          FROM   #tmpkeys) keys ON keys.invoice_group_id = inv.invoice_group_id
              WHERE      tch.is_deleted = 0
                         AND isnull(tch.timecard_type_id, 0) != 5) AS tcg

      --  -----------------------------------
      --  Transactions
      --  -----------------------------------
      --  earnings
      SELECT     #tmpkeys.idinvoice_group,
                 CAST('EARNINGS' AS CHAR(50)) AS category,
                 'aa' AS category_order,
                 Capspay.lpad(isnull(ppt.pay_type, '1'), 20, '0') AS sort_order,
                 MIN(gross.work_start_date) AS work_start_date,
                 MAX(gross.work_end_date) AS work_end_date,
                 CONVERT(VARCHAR(200), concat(isnull(ppt.pay_type, ''), ' - ', isnull(ppt.description, ''))) AS item_description,
                 CAST('' AS CHAR(20)) AS item_flag,
                 CASE
                   WHEN #tmpkeys.idinvoice_group = @V_Idinvoice_Group THEN
                     SUM(isnull(gross.pay_units, 0))
                   ELSE
                     0
                 END AS item_units,
                 CAST(0 AS DECIMAL(18, 6)) AS rate,
                 CAST(0 AS DECIMAL(18, 2)) AS calc_on,
                 CASE
                   WHEN #tmpkeys.idinvoice_group = @V_Idinvoice_Group THEN
                     SUM(isnull(gross.pay_amount, 0))
                   ELSE
                     0
                 END AS inv_amount,
                 SUM(isnull(gross.pay_amount, 0)) AS ytd_amount
      INTO       #tmppstx
      FROM       #tmpkeys
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON #tmpkeys.idinvoice_group = ps.invoice_group_id
                                            AND ps.is_deleted = 0
      INNER JOIN #tmp_gross_lines gross ON ps.pay_sheet_id = gross.pay_sheet_id
      INNER JOIN Capspay.Pr_Pay_Type ppt ON gross.pay_type_id = ppt.pay_type_id
      GROUP      BY
        #tmpkeys.idinvoice_group,
        CONVERT(VARCHAR(200), concat(isnull(ppt.pay_type, ''), ' - ', isnull(ppt.description, ''))),
        Capspay.lpad(isnull(ppt.pay_type, '1'), 20, '0')

      -- deductions - regular
      INSERT #tmppstx
      SELECT     #tmpkeys.idinvoice_group,
                 'DEDUCTIONS' AS category,
                 'ba' AS category_order,
                 Capspay.lpad(isnull(pdt.deduction_type, '1'), 6, '0') AS sort_order,
                 NULL AS work_start_date,
                 NULL AS work_end_date,
                 concat(isnull(pdt.deduction_type, ''), ' - ', isnull(pdt.description, '')) AS item_description,
                 '' AS item_flag,
                 0 AS item_units,
                 0 AS rate,
                 0 AS calc_on,
                 CASE
                   WHEN #tmpkeys.idinvoice_group = @V_Idinvoice_Group THEN
                     SUM(isnull(ttd.amount, 0))
                   ELSE
                     0
                 END AS inv_amount,
                 SUM(isnull(ttd.amount, 0)) AS ytd_amount
      FROM       #tmpkeys
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON #tmpkeys.idinvoice_group = ps.invoice_group_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tc ON ps.pay_sheet_id = tc.pay_sheet_id
                                                  AND tc.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Deduction ttd ON tc.timecard_header_id = ttd.timecard_header_id
                                                      AND ttd.is_deleted = 0
                                                      AND ttd.is_not_taken = 0
      INNER JOIN Capspay.Pr_Deduction_Type pdt ON ttd.deduction_type_id = pdt.deduction_type_id
      GROUP      BY
        #tmpkeys.idinvoice_group,
        concat(isnull(pdt.deduction_type, ''), ' - ', isnull(pdt.description, '')),
        Capspay.lpad(isnull(pdt.deduction_type, '1'), 6, '0')

      --  deductions - garnishments
      INSERT #tmppstx
      SELECT     #tmpkeys.idinvoice_group,
                 'DEDUCTIONS' AS category,
                 'bb' AS category_order,
                 Capspay.lpad(isnull(garn_type.garnishment_type, '1'), 6, '0') AS sort_order,
                 NULL AS work_start_date,
                 NULL AS work_end_date,
                 concat(garn_type.garnishment_type, isnull(concat(' - ', COALESCE(CASE
                                                                                    WHEN eo_garn.case_identifier = '' THEN
                                                                                      NULL
                                                                                    ELSE
                                                                                      eo_garn.case_identifier
                                                                                  END, CASE
                                                                                         WHEN eo_garn.order_identifier = '' THEN
                                                                                           NULL
                                                                                         ELSE
                                                                                           eo_garn.order_identifier
                                                                                       END, CASE
                                                                                              WHEN eo_garn.identifier = '' THEN
                                                                                                NULL
                                                                                              ELSE
                                                                                                eo_garn.identifier
                                                                                            END)), '')) AS item_description,
                 '' AS item_flag,
                 0 AS item_units,
                 0 AS rate,
                 0 AS calc_on,
                 CASE
                   WHEN #tmpkeys.idinvoice_group = @V_Idinvoice_Group THEN
                     SUM(isnull(garn.amount, 0))
                   ELSE
                     0
                 END AS inv_amount,
                 SUM(isnull(garn.amount, 0)) AS ytd_amount
      FROM       #tmpkeys
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON #tmpkeys.idinvoice_group = ps.invoice_group_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.Ps_Deduction garn ON ps.pay_sheet_id = garn.pay_sheet_id
                                              AND garn.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Garnishment eo_garn ON garn.eor_employee_garnishment_id = eo_garn.eor_employee_garnishment_id
      INNER JOIN Capspay.Pr_Garnishment_Type garn_type ON garn_type.garnishment_type_id = eo_garn.garnishment_type_id
      GROUP      BY
        #tmpkeys.idinvoice_group,
        concat(garn_type.garnishment_type, isnull(concat(' - ', COALESCE(CASE
                                                                           WHEN eo_garn.case_identifier = '' THEN
                                                                             NULL
                                                                           ELSE
                                                                             eo_garn.case_identifier
                                                                         END, CASE
                                                                                WHEN eo_garn.order_identifier = '' THEN
                                                                                  NULL
                                                                                ELSE
                                                                                  eo_garn.order_identifier
                                                                              END, CASE
                                                                                     WHEN eo_garn.identifier = '' THEN
                                                                                       NULL
                                                                                     ELSE
                                                                                       eo_garn.identifier
                                                                                   END)), '')),
        Capspay.lpad(isnull(garn_type.garnishment_type, '1'), 6, '0')

      --  deductions - minor trust
      INSERT #tmppstx
      SELECT     #tmpkeys.idinvoice_group,
                 'DEDUCTIONS' AS category,
                 'bc' AS category_order,
                 Capspay.lpad(isnull('Trust Fund', '1'), 6, '0') AS sort_order,
                 NULL AS work_start_date,
                 NULL AS work_end_date,
                 concat('Trust Fund', isnull(concat(' - ', CASE
                                                             WHEN COALESCE(vendor2.vendor_name, vendor.vendor_name) = '' THEN
                                                               NULL
                                                             ELSE
                                                               COALESCE(vendor2.vendor_name, vendor.vendor_name)
                                                           END), '')) AS item_description,
                 '' AS item_flag,
                 0 AS item_units,
                 0 AS rate,
                 0 AS calc_on,
                 CASE
                   WHEN #tmpkeys.idinvoice_group = @V_Idinvoice_Group THEN
                     SUM(isnull(trust.amount, 0))
                   ELSE
                     0
                 END AS inv_amount,
                 SUM(isnull(trust.amount, 0)) AS ytd_amount
      FROM       #tmpkeys
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON #tmpkeys.idinvoice_group = ps.invoice_group_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.Ps_Deduction trust ON ps.pay_sheet_id = trust.pay_sheet_id
                                               AND trust.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Minor_Trust_Fund eo_trust ON trust.eor_employee_minor_trust_fund_id = eo_trust.eor_employee_minor_trust_fund_id
      LEFT JOIN  Capspay.Pr_Vendor vendor ON eo_trust.pr_vendor_id = vendor.pr_vendor_id
      LEFT JOIN  Capspay.Pr_Vendor vendor2 ON eo_trust.pr_vendor2_id = vendor2.pr_vendor_id
      GROUP      BY
        #tmpkeys.idinvoice_group,
        concat('Trust Fund', isnull(concat(' - ', CASE
                                                    WHEN COALESCE(vendor2.vendor_name, vendor.vendor_name) = '' THEN
                                                      NULL
                                                    ELSE
                                                      COALESCE(vendor2.vendor_name, vendor.vendor_name)
                                                  END), ''))

      --  employEE taxes
      INSERT #tmppstx
      SELECT     #tmpkeys.idinvoice_group,
                 'EMPLOYEE TAXES' AS category,
                 'ca' AS category_order,
                 '' AS sort_order,
                 NULL AS work_start_date,
                 NULL AS work_end_date,
                 CASE
                   WHEN isnull(tax_type.tax_type, '') LIKE '%FICA%' THEN
                     'FICA EE'
                   WHEN isnull(tax_type.tax_type, '') LIKE '%MEDI%' THEN
                     'MEDI EE'
                   WHEN isnull(tax_type.tax_type, '') LIKE '%FIT%' THEN
                     'FWT'
                   WHEN isnull(tax_type.tax_type, '') LIKE '%SIT%' THEN
                     concat('SWT (', emp_tax.state, ')')
                   WHEN isnull(tax_type.tax_type, '') LIKE '%SDI%' THEN
                     concat('SDI (', emp_tax.state, ')')
                   WHEN isnull(tax_type.tax_type, '') LIKE '%-CITY-%'
                         OR isnull(tax_type.is_local, 0) = 1 THEN
                     concat('LOCAL W/H (', tax_type.description, ')')
                   ELSE
                     concat(emp_tax.state, ' - ', tax_type.description)
                 END AS item_description,
                 CASE
                   WHEN tax_type.is_local = 1 THEN
                     'LOCAL'
                   WHEN tax_type.is_state = 1 THEN
                     'STATE'
                   WHEN tax_type.is_fed = 1 THEN
                     'FEDERAL'
                 END AS item_flag,
                 0 AS item_units,
                 0 AS rate,
                 SUM(isnull(emp_tax.amount_calculated_on, 0)) AS calc_on,
                 CASE
                   WHEN #tmpkeys.idinvoice_group = @V_Idinvoice_Group THEN
                     SUM(isnull(emp_tax.amount, 0))
                   ELSE
                     0
                 END AS inv_amount,
                 SUM(isnull(emp_tax.amount, 0)) AS ytd_amount
      FROM       #tmpkeys
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON #tmpkeys.idinvoice_group = ps.invoice_group_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Ps_Eor_Tax emp_tax ON emp_tax.timecard_header_id = tch.timecard_header_id
                                               AND emp_tax.is_employee_tax = 1
                                               AND emp_tax.is_deleted = 0
      INNER JOIN Capspay.Pr_Tax_Type tax_type ON emp_tax.tax_type_id = tax_type.tax_type_id
      GROUP      BY
        #tmpkeys.idinvoice_group,
        CASE
          WHEN isnull(tax_type.tax_type, '') LIKE '%FICA%' THEN
            'FICA EE'
          WHEN isnull(tax_type.tax_type, '') LIKE '%MEDI%' THEN
            'MEDI EE'
          WHEN isnull(tax_type.tax_type, '') LIKE '%FIT%' THEN
            'FWT'
          WHEN isnull(tax_type.tax_type, '') LIKE '%SIT%' THEN
            concat('SWT (', emp_tax.state, ')')
          WHEN isnull(tax_type.tax_type, '') LIKE '%SDI%' THEN
            concat('SDI (', emp_tax.state, ')')
          WHEN isnull(tax_type.tax_type, '') LIKE '%-CITY-%'
                OR isnull(tax_type.is_local, 0) = 1 THEN
            concat('LOCAL W/H (', tax_type.description, ')')
          ELSE
            concat(emp_tax.state, ' - ', tax_type.description)
        END,
        CASE
          WHEN tax_type.is_local = 1 THEN
            'LOCAL'
          WHEN tax_type.is_state = 1 THEN
            'STATE'
          WHEN tax_type.is_fed = 1 THEN
            'FEDERAL'
        END

      --  employER taxes (billing)
      INSERT #tmppstx
      SELECT     #tmpkeys.idinvoice_group,
                 'EMPLOYER COSTS' AS category,
                 'da' AS category_order,
                 Capspay.lpad(CAST(isnull(tax_type.sort_order, 9999) AS VARCHAR(20)), 6, '0') AS sort_order,
                 NULL AS work_start_date,
                 NULL AS work_end_date,
                 CASE
                   WHEN isnull(tax_type.tax_type, '') LIKE '%FICA%' THEN
                     'FICA ER'
                   WHEN isnull(tax_type.tax_type, '') LIKE '%MEDI%' THEN
                     'MEDI ER'
                   WHEN isnull(tax_type.tax_type, '') LIKE '%FUTA-SUP%' THEN
                     'FUI (Supp)'
                   WHEN isnull(tax_type.tax_type, '') LIKE '%FUTA-%' THEN
                     'FUI'
                   WHEN isnull(tax_type.tax_type, '') LIKE '%SUTA-%' THEN
                     concat('SUI (', tcb.work_state, ')')
                   ELSE
                     concat(tcb.work_state, ' - ', tax_type.description)
                 END AS item_description,
                 CASE
                   WHEN tax_type.is_local = 1 THEN
                     'LOCAL'
                   WHEN tax_type.is_state = 1 THEN
                     'STATE'
                   WHEN tax_type.is_fed = 1 THEN
                     'FEDERAL'
                 END AS item_flag,
                 0 AS item_units,
                 0 AS rate,
                 SUM(isnull(tcb.amount_billed_on, 0)) AS calc_on,
                 CASE
                   WHEN #tmpkeys.idinvoice_group = @V_Idinvoice_Group THEN
                     SUM(isnull(tcb.amount, 0))
                   ELSE
                     0
                 END AS inv_amount,
                 SUM(isnull(tcb.amount, 0)) AS ytd_amount
      FROM       #tmpkeys
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON #tmpkeys.idinvoice_group = ps.invoice_group_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tc ON ps.pay_sheet_id = tc.pay_sheet_id
                                                  AND tc.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Billing_Tax tcb ON tc.timecard_header_id = tcb.timecard_header_id
                                                        AND tcb.is_deleted = 0
      INNER JOIN Capspay.Pr_Tax_Type tax_type ON tcb.tax_type_id = tax_type.tax_type_id
      GROUP      BY
        #tmpkeys.idinvoice_group,
        CASE
          WHEN isnull(tax_type.tax_type, '') LIKE '%FICA%' THEN
            'FICA ER'
          WHEN isnull(tax_type.tax_type, '') LIKE '%MEDI%' THEN
            'MEDI ER'
          WHEN isnull(tax_type.tax_type, '') LIKE '%FUTA-SUP%' THEN
            'FUI (Supp)'
          WHEN isnull(tax_type.tax_type, '') LIKE '%FUTA-%' THEN
            'FUI'
          WHEN isnull(tax_type.tax_type, '') LIKE '%SUTA-%' THEN
            concat('SUI (', tcb.work_state, ')')
          ELSE
            concat(tcb.work_state, ' - ', tax_type.description)
        END,
        Capspay.lpad(CAST(isnull(tax_type.sort_order, 9999) AS VARCHAR(20)), 6, '0'),
        CASE
          WHEN tax_type.is_local = 1 THEN
            'LOCAL'
          WHEN tax_type.is_state = 1 THEN
            'STATE'
          WHEN tax_type.is_fed = 1 THEN
            'FEDERAL'
        END

      --  duplicate table for other aggregations
      SELECT TOP 0 *
      INTO   #tmppstx2
      FROM   #tmppstx

      INSERT #tmppstx2
      SELECT *
      FROM   #tmppstx

      --  total earnings (gross pay)
      INSERT #tmppstx
      SELECT #tmppstx2.idinvoice_group,
             'EARNINGS TOTALS' AS category,
             'ea' AS category_order,
             '1' AS sort_order,
             NULL AS work_start_date,
             NULL AS work_end_date,
             'Gross Pay' AS item_description,
             '' AS item_flag,
             0 AS item_units,
             0 AS rate,
             0 AS calc_on,
             SUM(#tmppstx2.inv_amount) AS inv_amount,
             SUM(#tmppstx2.ytd_amount) AS ytd_amount
      FROM   #tmppstx2
      WHERE  category = 'EARNINGS'
      GROUP  BY
        #tmppstx2.idinvoice_group

      CREATE INDEX Ix_tmppstx_idinvoice_group
        ON #tmppstx(idinvoice_group)

      --  total earnings (deductions)
      INSERT #tmppstx
      SELECT #tmppstx2.idinvoice_group,
             'EARNINGS TOTALS' AS category,
             'ea' AS category_order,
             '2' AS sort_order,
             NULL AS work_start_date,
             NULL AS work_end_date,
             'Total Deductions' AS item_description,
             '' AS item_flag,
             0 AS item_units,
             0 AS rate,
             0 AS calc_on,
             SUM(#tmppstx2.inv_amount) * -1 AS inv_amount,
             SUM(#tmppstx2.ytd_amount) * -1 AS ytd_amount
      FROM   #tmppstx2
      WHERE  category = 'DEDUCTIONS'
      GROUP  BY
        #tmppstx2.idinvoice_group

      --  total earnings (employee taxes)
      INSERT #tmppstx
      SELECT #tmppstx2.idinvoice_group,
             'EARNINGS TOTALS' AS category,
             'ea' AS category_order,
             '3' AS sort_order,
             NULL AS work_start_date,
             NULL AS work_end_date,
             'Total Taxes' AS item_description,
             '' AS item_flag,
             0 AS item_units,
             0 AS rate,
             0 AS calc_on,
             SUM(#tmppstx2.inv_amount) * -1 AS inv_amount,
             SUM(#tmppstx2.ytd_amount) * -1 AS ytd_amount
      FROM   #tmppstx2
      WHERE  category = 'EMPLOYEE TAXES'
      GROUP  BY
        #tmppstx2.idinvoice_group

      --  fed tax liability
      INSERT #tmppstx
      SELECT #tmppstx2.idinvoice_group,
             'FEDERAL TAX LIABILITY' AS category,
             'fa' AS category_order,
             MAX(#tmppstx2.sort_order),
             NULL AS work_start_date,
             NULL AS work_end_date,
             #tmppstx2.item_description,
             '' AS item_flag,
             0 AS item_units,
             0 AS rate,
             0 AS calc_on,
             SUM(#tmppstx2.inv_amount) AS inv_amount,
             SUM(#tmppstx2.ytd_amount) AS ytd_amount
      FROM   #tmppstx2
      WHERE  category IN('EMPLOYEE TAXES', 'EMPLOYER COSTS')
             AND item_flag = 'FEDERAL'
      GROUP  BY
        #tmppstx2.idinvoice_group,
        #tmppstx2.item_description

      --  state tax liability
      INSERT #tmppstx
      SELECT #tmppstx2.idinvoice_group,
             'STATE TAX LIABILITY' AS category,
             'ga' AS category_order,
             MAX(#tmppstx2.sort_order) AS sort_order,
             NULL AS work_start_date,
             NULL AS work_end_date,
             #tmppstx2.item_description,
             '' AS item_flag,
             0 AS item_units,
             0 AS rate,
             0 AS calc_on,
             SUM(#tmppstx2.inv_amount) AS inv_amount,
             SUM(#tmppstx2.ytd_amount) AS ytd_amount
      FROM   #tmppstx2
      WHERE  category IN('EMPLOYEE TAXES', 'EMPLOYER COSTS')
             AND item_flag = 'STATE'
      GROUP  BY
        #tmppstx2.idinvoice_group,
        #tmppstx2.item_description

      --  UI tax
      INSERT #tmppstx
      SELECT #tmppstx2.idinvoice_group,
             'UNEMPLOYMENT INSURANCE' AS category,
             'ha' AS category_order,
             MAX(#tmppstx2.sort_order) AS sort_order,
             NULL AS work_start_date,
             NULL AS work_end_date,
             #tmppstx2.item_description,
             '' AS item_flag,
             0 AS item_units,
             0 AS rate,
             SUM(#tmppstx2.calc_on) AS calc_on,
             SUM(#tmppstx2.inv_amount) AS inv_amount,
             SUM(#tmppstx2.ytd_amount) AS ytd_amount
      FROM   #tmppstx2
      WHERE  category IN('EMPLOYEE TAXES', 'EMPLOYER COSTS')
             AND (item_description LIKE 'SUI%'
                   OR item_description LIKE 'FUI%')
      GROUP  BY
        #tmppstx2.idinvoice_group,
        #tmppstx2.item_description

      --  UI Wages
      INSERT #tmppstx
      SELECT #tmppstx2.idinvoice_group,
             'UNEMPLOYMENT INSURANCE WAGES' AS category,
             'ia' AS category_order,
             MAX(#tmppstx2.sort_order) AS sort_order,
             NULL AS work_start_date,
             NULL AS work_end_date,
             #tmppstx2.item_description,
             '' AS item_flag,
             0 AS item_units,
             0 AS rate,
             0 AS calc_on,
             CASE
               WHEN #tmppstx2.idinvoice_group = @V_Idinvoice_Group THEN
                 SUM(#tmppstx2.calc_on)
               ELSE
                 0
             END AS inv_amount,
             SUM(#tmppstx2.calc_on) AS ytd_amount
      FROM   #tmppstx2
      WHERE  category IN('EMPLOYEE TAXES', 'EMPLOYER COSTS')
             AND (item_description LIKE 'SUI%'
                   OR item_description = 'FUI') -- ignore FUI Supp or we get doubling-up
      GROUP  BY
        #tmppstx2.idinvoice_group,
        #tmppstx2.item_description

      --  local tax liability
      INSERT #tmppstx
      SELECT #tmppstx2.idinvoice_group,
             'LOCAL TAX LIABILITY' AS category,
             'ja' AS category_order,
             MAX(#tmppstx2.sort_order) AS sort_order,
             NULL AS work_start_date,
             NULL AS work_end_date,
             #tmppstx2.item_description,
             '' AS item_flag,
             0 AS item_units,
             0 AS rate,
             0 AS calc_on,
             SUM(#tmppstx2.inv_amount) AS inv_amount,
             SUM(#tmppstx2.ytd_amount) AS ytd_amount
      FROM   #tmppstx2
      WHERE  category IN('EMPLOYEE TAXES', 'EMPLOYER COSTS')
             AND item_flag = 'LOCAL'
      GROUP  BY
        #tmppstx2.idinvoice_group,
        #tmppstx2.item_description

      --  ---------------------------
      --  final resultset
      --  ---------------------------
      SELECT     caggregate,
                 NULL AS cjobno,
                 CAST(@V_Batches AS VARCHAR(100)) AS cinvtrans,
                 MAX(#tmpkeys.pay_date) AS dinvoice,
                 MAX(dinvworkstart) AS dinvworkstart,
                 MAX(dinvworkend) AS dinvworkend,
                 MAX(#tmpkeys.client_name) AS ccompany,
                 CASE
                   WHEN @V_Idinvoice_Group IS NULL THEN
                     ''
                   ELSE
                     MAX(#tmpkeys.proj_name)
                 END AS cjobname,
                 '' AS cpono,
                 CASE
                   WHEN @V_Idinvoice_Group IS NULL THEN
                     ''
                   ELSE
                     MAX(#tmpkeys.contract_type)
                 END AS cjobprod,
                 #tmppstx.category AS crectype,
                 MAX(#tmppstx.category_order) AS category_order,
                 #tmppstx.sort_order AS iRecPriority,
                 #tmppstx.item_description AS cpaydesc,
                 SUM(#tmppstx.item_units) AS nunits,
                 CASE
                   WHEN SUM(#tmppstx.calc_on) <> 0 THEN
                     (CASE
                        WHEN SUM(#tmppstx.calc_on) IS NOT NULL THEN
                          (CASE
                             WHEN category IN('EMPLOYER COSTS', 'UNEMPLOYMENT INSURANCE') THEN
                               CONVERT(DECIMAL(18, 2), (SUM(#tmppstx.ytd_amount) / SUM(#tmppstx.calc_on) * 100))
                             ELSE
                               0
                           END)
                        ELSE
                          NULL
                      END)
                   ELSE
                     0
                 END AS nrate,
                 SUM(#tmppstx.inv_amount) AS npaid,
                 SUM(#tmppstx.ytd_amount) AS nYTDPaid,
                 CAST(@P_Invoice_Date_From AS DATE) AS period_from,
                 CAST(@P_Invoice_Date_To AS DATE) AS period_to,
                 -- additional columns for AM variables
                 @V_User_Name AS AM_cReportUser,
                 CAST(@V_Corp_Name AS VARCHAR(50)) AS AM_cCompany,
                 CAST(@V_Report_Title AS VARCHAR(50)) AS AM_cTitle,
                 CASE
                   WHEN @P_Print_Params = 1 THEN
                     @V_Param_Str
                   ELSE
                     ''
                 END AS paramStr
      INTO       #treport
      FROM       #tmpkeys
      INNER JOIN #tmppstx ON #tmpkeys.idinvoice_group = #tmppstx.idinvoice_group
      INNER JOIN(SELECT MIN(work_start_date) AS dinvworkstart,
                        MAX(work_end_date) AS dinvworkend
                 FROM   #tmppstx2
                 WHERE  category = 'EARNINGS'
                        AND #tmppstx2.idinvoice_group = @V_Idinvoice_Group) dates ON 1 = 1
      GROUP      BY
        caggregate,
        #tmpkeys.client_name,
        #tmppstx.category,
        #tmppstx.sort_order,
        #tmppstx.item_description

      --	remove rows with 0 current and 0 ytd
      DELETE FROM #treport
      WHERE  npaid = 0
             AND nytdpaid = 0

      --	final select
      SELECT caggregate,
             cjobno,
             cinvtrans,
             format(dinvoice, 'M/d/yy') AS dinvoice,
             format(dinvworkstart, 'M/d/yy') AS dinvworkstart,
             format(dinvworkend, 'M/d/yy') AS dinvworkend,
             ccompany,
             cjobname,
             cpono,
             cjobprod,
             LTRIM(RTRIM(crectype)) AS crectype,
             category_order,
             irecpriority,
             cpaydesc,
             nunits,
             nrate,
             npaid,
             nytdpaid,
             format(period_from, 'M/d/yy') AS period_from,
             format(period_to, 'M/d/yy') AS period_to,
             am_creportuser,
             am_ccompany,
             am_ctitle,
             paramstr
      FROM   #treport
      ORDER  BY
        category_order,
        irecpriority,
        cpaydesc

      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tmpPSTx') IS NOT NULL
        DROP TABLE #tmppstx

      IF OBJECT_ID('tempdb..#tmpPSTx2') IS NOT NULL
        DROP TABLE #tmppstx2

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#tmpProject') IS NOT NULL
        DROP TABLE #tmpproject

      IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport
  ----------------------------------------------------------------------------------------------------
  END

Go 
