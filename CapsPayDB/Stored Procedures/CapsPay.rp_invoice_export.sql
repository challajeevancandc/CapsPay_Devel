SET QUOTED_IDENTIFIER ON;

GO

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[rp_invoice_export] @P_Office_Id          VARCHAR(Max),
                                               @P_Client_Id          VARCHAR(Max),
                                               @P_Project_Id         VARCHAR(Max),
                                               @P_Invoice_Group_From VARCHAR(50),
                                               @P_Invoice_Group_To   VARCHAR(50),
                                               @P_Invoice_From       VARCHAR(50),
                                               @P_Invoice_To         VARCHAR(50),
                                               @P_Batch_From         BIGINT,
                                               @P_Batch_To           BIGINT,
                                               @P_Invoice_Date_From  DATETIME,
                                               @P_Invoice_Date_To    DATETIME,
                                               @P_Work_Date_From     DATETIME,
                                               @P_Work_Date_To       DATETIME,
                                               @P_Invoice_State      SMALLINT,--  0 = sent to A/C; 1 = finalized only (default), but not sent to A/C; 2 = unfinalized; 3 = Any State 
                                               @P_Order_By           VARCHAR(50),
                                               @P_Rpt_Fmt            VARCHAR(50),
                                               @P_User_Id            BIGINT,
                                               @P_Eor                BIGINT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @V_Field_Delimiter VARCHAR(50)

      IF @P_Invoice_Group_To IS NULL
        SET @P_Invoice_Group_To = @P_Invoice_Group_From

      IF @P_Invoice_To IS NULL
        SET @P_Invoice_To = @P_Invoice_From

      IF @P_Batch_To IS NULL
        SET @P_Batch_To = @P_Batch_From

      IF isnull(@P_Eor, 0) = 0 -- test/dev  
        BEGIN
            SET @P_Office_Id = NULL
            SET @P_Client_Id = NULL
            SET @P_Project_Id = NULL
            SET @P_Invoice_Group_From = NULL
            SET @P_Invoice_Group_To = NULL
            SET @P_Invoice_From = NULL
            SET @P_Invoice_To = NULL
            SET @P_Batch_From = NULL
            SET @P_Batch_To = NULL
            SET @P_Invoice_Date_From = NULL
            SET @P_Invoice_Date_To = NULL
            SET @P_Work_Date_From = NULL
            SET @P_Work_Date_To = NULL
            SET @P_Invoice_State = NULL --  0 = sent to A/C; 1 = finalized only, but not sent to A/C; 2 = unfinalized; 3 = don't care (default)
            SET @P_Order_By = NULL
            SET @P_Rpt_Fmt = 'CSV'
            SET @P_Eor = 1
            SET @P_User_Id =(SELECT security_user_id
                             FROM   Capspay.Sys_Security_User
                             WHERE  user_id = 'manusd'
                                    AND is_deleted = 0)
        END

      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys;

      IF OBJECT_ID('tempdb..#tmpTx') IS NOT NULL
        DROP TABLE #tmptx;

      IF OBJECT_ID('tempdb..#tmpExport') IS NOT NULL
        DROP TABLE #tmpexport;

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_office_id') IS NOT NULL
        DROP TABLE #tmp_office_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

      ----------------------------------------------------------------------------------------------------
      -- --------------------------------------
      -- Find Clients and projects
      -- --------------------------------------
      DECLARE @Sql NVARCHAR(Max)

      CREATE TABLE #tmp_office_id
        (
           office_id INT
        )

      IF @P_Office_Id IS NOT NULL
        BEGIN
            SET @Sql='INSERT INTO #tmp_office_id Select '
                     + REPLACE(@P_Office_Id, ',', ' UNION ALL Select ')

            EXEC sp_executesql
              @Sql
        END

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        )

      IF @P_Project_Id IS NOT NULL
        BEGIN
            SET @Sql='INSERT INTO #tmp_project_id Select '
                     + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

            EXEC sp_executesql
              @Sql
        END

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      IF @P_Client_Id IS NOT NULL
        BEGIN
            SET @Sql='INSERT INTO #tmp_client_id Select '
                     + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

            EXEC sp_executesql
              @Sql
        END

      --  --------------------------
      --  temp tables and variables
      --  --------------------------
      IF UPPER(@P_Rpt_Fmt) = 'CSV'
        SET @V_Field_Delimiter = '|'
      ELSE
        SET @V_Field_Delimiter = ''

      IF @P_Invoice_State IS NULL
        SET @P_Invoice_State = 0 --  default to 'sent to accounting'
      IF @P_Order_By IS NULL
        SET @P_Order_By = 'Invoice'

      --  --------------------------
      --  Grab the keys
      --  --------------------------
      SELECT *
      INTO   #tmpkeys
      FROM   (
             --
             --Gross
             --   
             SELECT     batch.batch_id
             FROM       Capspay.Pr_Invoice_Group prgroup
             INNER JOIN Capspay.Pr_Invoice inv ON prgroup.invoice_group_id = inv.invoice_group_id
                                                  AND inv.is_deleted = 0
             INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                  AND batch.is_deleted = 0
             INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.invoice_group_id = prgroup.invoice_group_id
                                                      AND prgroup.is_deleted = 0
             INNER JOIN Capspay.Cl_Project proj ON prgroup.project_id = proj.project_id
             INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
             INNER JOIN Capspay.Ax_Office office ON batch.office_id = office.office_id
             INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                            AND tcHed.is_deleted = 0
             INNER JOIN CapsPay.tc_timecard_gross tcGross ON tcHed.timecard_header_id = tcGross.timecard_header_id
                                                             AND tcGross.is_deleted = 0
             WHERE      prgroup.eor_id = @P_Eor
                        AND (@P_Invoice_Group_From IS NULL
                              OR (prgroup.invoice_group_id >= @P_Invoice_Group_From
                                  AND prgroup.invoice_group_id <= @P_Invoice_Group_To))
                        AND (@P_Invoice_From IS NULL
                              OR (inv.invoice_num >= @P_Invoice_From
                                  AND inv.invoice_num <= @P_Invoice_To))
                        AND (@P_Batch_From IS NULL
                              OR (batch.batch_id >= @P_Batch_From
                                  AND batch.batch_id <= @P_Batch_To))
                        AND (@P_Office_Id IS NULL
                              OR (office.office_id IN (SELECT *
                                                       FROM   #tmp_office_id)))
                        AND (@P_Client_Id IS NULL
                              OR (prgroup.client_id IN (SELECT *
                                                        FROM   #tmp_client_id)))
                        AND (@P_Project_Id IS NULL
                              OR (proj.project_id IN (SELECT *
                                                      FROM   #tmp_project_id)))
                        AND (CAST(@P_Invoice_Date_From AS VARCHAR(30)) IS NULL
                              OR (prgroup.pay_date >= CAST(@P_Invoice_Date_From AS VARCHAR(30))
                                  AND prgroup.pay_date <= CAST(@P_Invoice_Date_To AS VARCHAR(30))))
                        AND (CAST(@P_Work_Date_From AS VARCHAR(30)) IS NULL
                              OR (tcGross.work_start_date >= CAST(@P_Work_Date_From AS VARCHAR(30))
                                  AND tcGross.work_start_date <= CAST(@P_Work_Date_To AS VARCHAR(30))))
                        AND ((@P_Invoice_State = 0
                              AND prgroup.is_sent_to_accounting = 1) -- sent to A/C 
                              OR (@P_Invoice_State = 1
                                  AND (prgroup.is_finalized = 1
                                       AND prgroup.is_sent_to_accounting = 0)) -- finalized, not sent
                              OR (@P_Invoice_State = 2
                                  AND prgroup.is_finalized = 0) -- unfinalized
                              OR (isnull(@P_Invoice_State, 3) = 3)-- don't care
                            )
                        AND prgroup.is_deleted = 0
             GROUP      BY
               batch.batch_id
             --
             --Expense
             --
             UNION ALL
             SELECT     batch.batch_id
             FROM       Capspay.Pr_Invoice_Group prgroup
             INNER JOIN Capspay.Pr_Invoice inv ON prgroup.invoice_group_id = inv.invoice_group_id
                                                  AND inv.is_deleted = 0
             INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                  AND batch.is_deleted = 0
             INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.invoice_group_id = prgroup.invoice_group_id
                                                      AND prgroup.is_deleted = 0
             INNER JOIN Capspay.Cl_Project proj ON prgroup.project_id = proj.project_id
             INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
             INNER JOIN Capspay.Ax_Office office ON batch.office_id = office.office_id
             INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                            AND tcHed.is_deleted = 0
             INNER JOIN CapsPay.tc_expense expense ON tcHed.timecard_header_id = expense.timecard_header_id
                                                      AND expense.is_deleted = 0
             WHERE      prgroup.eor_id = @P_Eor
                        AND (@P_Invoice_Group_From IS NULL
                              OR (prgroup.invoice_group_id >= @P_Invoice_Group_From
                                  AND prgroup.invoice_group_id <= @P_Invoice_Group_To))
                        AND (@P_Invoice_From IS NULL
                              OR (inv.invoice_num >= @P_Invoice_From
                                  AND inv.invoice_num <= @P_Invoice_To))
                        AND (@P_Batch_From IS NULL
                              OR (batch.batch_id >= @P_Batch_From
                                  AND batch.batch_id <= @P_Batch_To))
                        AND (@P_Office_Id IS NULL
                              OR (office.office_id IN (SELECT *
                                                       FROM   #tmp_office_id)))
                        AND (@P_Client_Id IS NULL
                              OR (prgroup.client_id IN (SELECT *
                                                        FROM   #tmp_client_id)))
                        AND (@P_Project_Id IS NULL
                              OR (proj.project_id IN (SELECT *
                                                      FROM   #tmp_project_id)))
                        AND (CAST(@P_Invoice_Date_From AS VARCHAR(30)) IS NULL
                              OR (prgroup.pay_date >= CAST(@P_Invoice_Date_From AS VARCHAR(30))
                                  AND prgroup.pay_date <= CAST(@P_Invoice_Date_To AS VARCHAR(30))))
                        AND (CAST(@P_Work_Date_From AS VARCHAR(30)) IS NULL
                              OR (expense.expense_date >= CAST(@P_Work_Date_From AS VARCHAR(30))
                                  AND expense.expense_date <= CAST(@P_Work_Date_To AS VARCHAR(30))))
                        AND ((@P_Invoice_State = 0
                              AND prgroup.is_sent_to_accounting = 1) -- sent to A/C 
                              OR (@P_Invoice_State = 1
                                  AND (prgroup.is_finalized = 1
                                       AND prgroup.is_sent_to_accounting = 0)) -- finalized, not sent
                              OR (@P_Invoice_State = 2
                                  AND prgroup.is_finalized = 0) -- unfinalized
                              OR (isnull(@P_Invoice_State, 3) = 3))
                        AND prgroup.is_deleted = 0
             GROUP      BY
               batch.batch_id
             --
             --Expense
             --
             UNION ALL
             SELECT     batch.batch_id
             FROM       Capspay.Pr_Invoice_Group prgroup
             INNER JOIN Capspay.Pr_Invoice inv ON prgroup.invoice_group_id = inv.invoice_group_id
                                                  AND inv.is_deleted = 0
             INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                  AND batch.is_deleted = 0
             INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.invoice_group_id = prgroup.invoice_group_id
                                                      AND prgroup.is_deleted = 0
             INNER JOIN Capspay.Cl_Project proj ON prgroup.project_id = proj.project_id
             INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
             INNER JOIN Capspay.Ax_Office office ON batch.office_id = office.office_id
             INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                            AND tcHed.is_deleted = 0
             INNER JOIN CapsPay.Tc_Other_Pay other ON tcHed.timecard_header_id = other.timecard_header_id
                                                      AND other.is_deleted = 0
             WHERE      prgroup.eor_id = @P_Eor
                        AND (@P_Invoice_Group_From IS NULL
                              OR (prgroup.invoice_group_id >= @P_Invoice_Group_From
                                  AND prgroup.invoice_group_id <= @P_Invoice_Group_To))
                        AND (@P_Invoice_From IS NULL
                              OR (inv.invoice_num >= @P_Invoice_From
                                  AND inv.invoice_num <= @P_Invoice_To))
                        AND (@P_Batch_From IS NULL
                              OR (batch.batch_id >= @P_Batch_From
                                  AND batch.batch_id <= @P_Batch_To))
                        AND (@P_Office_Id IS NULL
                              OR (office.office_id IN (SELECT *
                                                       FROM   #tmp_office_id)))
                        AND (@P_Client_Id IS NULL
                              OR (prgroup.client_id IN (SELECT *
                                                        FROM   #tmp_client_id)))
                        AND (@P_Project_Id IS NULL
                              OR (proj.project_id IN (SELECT *
                                                      FROM   #tmp_project_id)))
                        AND (CAST(@P_Invoice_Date_From AS VARCHAR(30)) IS NULL
                              OR (prgroup.pay_date >= CAST(@P_Invoice_Date_From AS VARCHAR(30))
                                  AND prgroup.pay_date <= CAST(@P_Invoice_Date_To AS VARCHAR(30))))
                        AND (CAST(@P_Work_Date_From AS VARCHAR(30)) IS NULL
                              OR (other.other_pay_date >= CAST(@P_Work_Date_From AS VARCHAR(30))
                                  AND other.other_pay_date <= CAST(@P_Work_Date_To AS VARCHAR(30))))
                        AND ((@P_Invoice_State = 0
                              AND prgroup.is_sent_to_accounting = 1) -- sent to A/C 
                              OR (@P_Invoice_State = 1
                                  AND (prgroup.is_finalized = 1
                                       AND prgroup.is_sent_to_accounting = 0)) -- finalized, not sent
                              OR (@P_Invoice_State = 2
                                  AND prgroup.is_finalized = 0) -- unfinalized
                              OR (isnull(@P_Invoice_State, 3) = 3))
                        AND prgroup.is_deleted = 0
             GROUP      BY
               batch.batch_id
             UNION --  ignore Invoice State if Invoice Group, Invoice Number or Batch is specified (auto report or pre-check stage)
             SELECT     batch.batch_id
             FROM       Capspay.Pr_Invoice_Group prgroup
             INNER JOIN Capspay.Pr_Invoice inv ON prgroup.invoice_group_id = inv.invoice_group_id
                                                  AND inv.is_deleted = 0
             INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                  AND batch.is_deleted = 0
             WHERE      prgroup.eor_id = @P_Eor
                        AND ((prgroup.invoice_group_id >= @P_Invoice_Group_From
                              AND prgroup.invoice_group_id <= @P_Invoice_Group_To)
                              OR (inv.invoice_num >= @P_Invoice_From
                                  AND inv.invoice_num <= @P_Invoice_To)
                              OR (batch.batch_id >= @P_Batch_From
                                  AND batch.batch_id <= @P_Batch_To))
                        AND prgroup.is_deleted = 0
             GROUP      BY
               batch.batch_id
              UNION --  no gross pay (e.g., fee only invoice)
              SELECT     batch.batch_id
              FROM       Capspay.Pr_Invoice_Group prgroup
              INNER JOIN Capspay.Pr_Invoice inv ON prgroup.invoice_group_id = inv.invoice_group_id
                                                   AND inv.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                   AND batch.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON prgroup.project_id = proj.project_id
              INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
              INNER JOIN Capspay.Ax_Office office ON batch.office_id = office.office_id
              WHERE      prgroup.eor_id = @P_Eor
                         AND (@P_Invoice_Group_From IS NULL
                               OR (prgroup.invoice_group_id >= @P_Invoice_Group_From
                                   AND prgroup.invoice_group_id <= @P_Invoice_Group_To))
                         AND (@P_Invoice_From IS NULL
                               OR (inv.invoice_num >= @P_Invoice_From
                                   AND inv.invoice_num <= @P_Invoice_To))
                         AND (@P_Batch_From IS NULL
                               OR (batch.batch_id >= @P_Batch_From
                                   AND batch.batch_id <= @P_Batch_To))
                         AND (@P_Office_Id IS NULL
                               OR (office.office_id IN (SELECT *
                                                        FROM   #tmp_office_id)))
                         AND (@P_Client_Id IS NULL
                               OR (prgroup.client_id IN (SELECT *
                                                         FROM   #tmp_client_id)))
                         AND (@P_Project_Id IS NULL
                               OR (proj.project_id IN (SELECT *
                                                       FROM   #tmp_project_id)))
                         AND (CAST(@P_Invoice_Date_From AS VARCHAR(30))IS NULL
                               OR (prgroup.pay_date >= CAST(@P_Invoice_Date_From AS VARCHAR(30))
                                   AND prgroup.pay_date <= CAST(@P_Invoice_Date_To AS VARCHAR(30))))
                         AND ((@P_Invoice_State = 0
                               AND prgroup.is_sent_to_accounting = 1) -- sent to A/C 
                               OR (@P_Invoice_State = 1
                                   AND (prgroup.is_finalized = 1
                                        AND prgroup.is_sent_to_accounting = 0)) -- finalized, not sent
                               OR (@P_Invoice_State = 2
                                   AND prgroup.is_finalized = 0) -- unfinalized
                               OR (isnull(@P_Invoice_State, 3) = 3)-- don't care
                             )
                         AND prgroup.is_deleted = 0
              GROUP      BY
                batch.batch_id) AS TabAl

      -- -------------------------------------
      --  Union Fringes
      -- -------------------------------------
      SELECT     batch.batch_id,
                 concat(isnull(unLocal.description, ''), ' - ', isnull(frType.fringe_sub_type, '')) AS item_description,
                 MAX(unLocal.union_id) AS union_id,
                 unLocal.description AS union_name,
                 ctype.contract_type,
                 cont.contract_name,
                 MAX(unContBenefit.production_code) AS Signatory,
                 (SELECT SUM(pay_amount)
                  FROM   (SELECT g_gross AS pay_amount
                          FROM   CapsPay.vw_tc_timecard_gross tcgross
                          JOIN   Capspay.Pr_Pay_Type payType ON tcGross.pay_type_id = payType.pay_type_id
                          WHERE  tcgross.timecard_header_id = MAX(tcHed.timecard_header_id)
                                 AND payType.is_fringeable = 1
                                 AND tcgross.is_deleted = 0
                          UNION ALL
                          SELECT other_pay_total_gross AS pay_amount
                          FROM   CapsPay.vw_Tc_Other_Pay other
                          JOIN   Capspay.Pr_Pay_Type payType ON other.pay_type_id = payType.pay_type_id
                          WHERE  other.timecard_header_id = MAX(tcHed.timecard_header_id)
                                 AND payType.is_fringeable = 1
                                 AND other.is_deleted = 0)zz) AS pen_gross,
                 SUM(isnull(billing.fringe_quantity, 0)) AS billed_on,
                 (billing.fringe_rate * 100) AS actual_rate,
                 billing.calc_by AS rate_type,
                 SUM(isnull(billing.fringe_amount, 0)) AS amount
      INTO       #tmptx
      FROM       #tmpkeys
      INNER JOIN Capspay.Pa_Batch batch ON #tmpkeys.batch_id = batch.batch_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tcHed ON Batch.batch_id = tcHed.batch_id
                                                     AND tcHed.is_deleted = 0
      INNER JOIN Capspay.Tc_Fringe billing ON tcHed.timecard_header_id = billing.timecard_header_id
                                              AND billing.is_deleted = 0
      INNER JOIN Capspay.Fr_Fringe_Line frLine ON billing.fr_fringe_line_id = frLine.fr_fringe_line_id
                                                  AND frLine.is_bill_to_client = 1 AND frLine.Is_Info_Only=0
      INNER JOIN Capspay.Fr_Fringe_Type frType ON frLine.fr_fringe_type_id = frType.fr_fringe_type_id
      INNER JOIN Capspay.Tc_Timecard_Day tcDay ON billing.timecard_day_id = tcDay.timecard_day_id
                                                  AND tcDay.is_deleted = 0
      INNER JOIN Capspay.Hg_Schedule_Occupation hgScheduleOcc ON COALESCE(billing.schedule_occupation_id, tcDay.schedule_occupation_id) = hgScheduleOcc.schedule_occupation_id
      INNER JOIN Capspay.Hg_Schedule hgSchedule ON hgScheduleOcc.schedule_id = hgSchedule.schedule_id
      INNER JOIN Capspay.Hg_Union_Contract unCont ON hgSchedule.union_contract_id = unCont.union_contract_id
      INNER JOIN Capspay.Ax_Union_Local unLocal ON unCont.union_local_id = unLocal.union_local_id
      INNER JOIN Capspay.Hg_Contract cont ON unCont.contract_id = cont.contract_id
      LEFT JOIN  (SELECT DISTINCT
                         union_contract_id,
                         benefit_group_id,
                         MAX(production_code) AS Production_Code
                  FROM   Capspay.Hg_Union_Contract_Benefit_Group
                  WHERE  is_deleted = 0			   
                  GROUP  BY
                   union_contract_id,
                   benefit_group_id) unContBenefit ON unCont.union_contract_id = unContBenefit.union_contract_id
      LEFT JOIN  Capspay.Cc_Benefit_Group BenefitGroup ON unContBenefit.benefit_group_id = BenefitGroup.benefit_group_id
                                                          AND BenefitGroup.is_deleted = 0
      LEFT JOIN  Capspay.Su_Lookup lu ON lu.lookup_name = 'RATE_TYPE'
                                         AND lu.value = billing.calc_by
      LEFT JOIN  Capspay.Hg_Contract_Type ctype ON cont.contract_type_id = ctype.contract_type_id
      WHERE      frType.is_holiday = 0
                 AND frType.is_vacation = 0
                 AND batch.is_deleted = 0
      GROUP      BY
        batch.batch_id,
        unLocal.description,
        ctype.contract_type,
        cont.contract_name,
        concat(isnull(unLocal.description, ''), ' - ', isnull(frType.fringe_sub_type, '')),
        (billing.fringe_rate * 100),
        billing.calc_by

      --  --------------------------
      --  final resultset
      --  --------------------------
      CREATE TABLE #tmpexport
        (
           record_order  INT NOT NULL,
           ouput_sort    VARCHAR(100),
           output_record VARCHAR(1000) DEFAULT '' NOT NULL
        )

      INSERT #tmpexport
      SELECT 0,
             'aaaaa',
             concat('Inv #', @V_Field_Delimiter, 'Inv Date', @V_Field_Delimiter, 'Client', @V_Field_Delimiter, 'Batch #', @V_Field_Delimiter, 'Inv Grp #', @V_Field_Delimiter, 'Job Name',
             @V_Field_Delimiter,
             'Union #', @V_Field_Delimiter, 'Union Name', @V_Field_Delimiter, 'Amount', @V_Field_Delimiter) AS output_record

      INSERT #tmpexport
      SELECT     1,
                 concat(CASE
                          WHEN @P_Order_By = 'Invoice' THEN
                            MAX(CONVERT(VARCHAR, inv.invoice_num))
                          WHEN @P_Order_By = 'Invoice Date' THEN
                            CAST(MAX(prgroup.pay_date) AS VARCHAR(30))
                          WHEN @P_Order_By = 'Client' THEN
                            MAX(cli.client_name)
                          WHEN @P_Order_By = 'Union' THEN
                            union_id
                        END, concat(MAX(inv.invoice_num), batch.batch_id), union_id) AS ouput_sort,
                 concat(MAX(inv.invoice_num), @V_Field_Delimiter, CAST(MAX(prgroup.pay_date) AS VARCHAR(30)), @V_Field_Delimiter, MAX(cli.client_name), @V_Field_Delimiter, MAX(batch.batch_id),
                 @V_Field_Delimiter, MAX(
                 prgroup.invoice_group_id), @V_Field_Delimiter, MAX(proj.proj_name), @V_Field_Delimiter, union_id, @V_Field_Delimiter, union_name, @V_Field_Delimiter, SUM(amount)) AS output_record
      FROM       #tmpkeys
      INNER JOIN Capspay.Pa_Batch batch ON #tmpkeys.batch_id = batch.batch_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON batch.invoice_id = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group prgroup ON inv.invoice_group_id = prgroup.invoice_group_id
                                                     AND prgroup.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
      INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
      INNER JOIN #tmptx ON #tmpkeys.batch_id = #tmptx.batch_id
      GROUP      BY
        batch.batch_id,
        union_id,
        union_name
      ORDER      BY
        CASE
          WHEN @P_Order_By = 'Invoice' THEN
            MAX(CONVERT(VARCHAR, inv.invoice_num))
          WHEN @P_Order_By = 'Invoice Date' THEN
            CAST(MAX(prgroup.pay_date) AS VARCHAR(30))
          WHEN @P_Order_By = 'Client' THEN
            MAX(cli.client_name)
          WHEN @P_Order_By = 'Union' THEN
            union_id
        END,
        MAX(inv.invoice_num),
        batch.batch_id,
        union_id

      --  replace any commas with space, then replace any '|' with comma (for CSV)
      SELECT REPLACE((REPLACE(output_record, ',', ' ')), '|', ',') AS output_record
      FROM   #tmpexport
      ORDER  BY
        record_order,
        ouput_sort

      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables
      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys;

      IF OBJECT_ID('tempdb..#tmpTx') IS NOT NULL
        DROP TABLE #tmptx;

      IF OBJECT_ID('tempdb..#tmpExport') IS NOT NULL
        DROP TABLE #tmpexport;

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_office_id') IS NOT NULL
        DROP TABLE #tmp_office_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id
  ----------------------------------------------------------------------------------------------------
  END 
