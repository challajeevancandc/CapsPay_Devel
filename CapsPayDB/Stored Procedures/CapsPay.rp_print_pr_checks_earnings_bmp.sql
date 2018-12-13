SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[rp_print_pr_checks_earnings_bmp] (@P_Pay_Sheet_Id              BIGINT,
                                                              @P_Is_Separate_Expense_Check BIT,
                                                              @P_Void_Status               INT,
                                                              @P_Return_Rows               BIGINT,
                                                              @P_Check_Page                BIGINT)
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @V_Check_Page INT;
      DECLARE @V_Return_Rows INT;
      DECLARE @V_Offset INT;
      DECLARE @V_Sql NVARCHAR(4000);

      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tAccrual') IS NOT NULL
        DROP TABLE #taccrual;

      IF OBJECT_ID('tempdb..#tAccrual2') IS NOT NULL
        DROP TABLE #taccrual2

      IF OBJECT_ID('tempdb..#tWorkinger') IS NOT NULL
        DROP TABLE #tWorkinger;

      IF OBJECT_ID('tempdb..#tWorkingert') IS NOT NULL
        DROP TABLE #tWorkingert;

      IF OBJECT_ID('tempdb..#working_table') IS NOT NULL
        DROP TABLE #working_table;

      IF OBJECT_ID('tempdb..#tWorkingerCons') IS NOT NULL
        DROP TABLE #tWorkingercons;

      IF OBJECT_ID('tempdb..#tmp_gross_lineser') IS NOT NULL
        DROP TABLE #tmp_gross_lineser;

      IF OBJECT_ID('tempdb..#tresultser') IS NOT NULL
        DROP TABLE #tresultser;

      ----------------------------------------------------------------------------------------------------
      SELECT *
      INTO   #tmp_gross_lineser
      FROM   (
             --Gross
             SELECT          tcg.timecard_gross_id,
                             tcg.pay_type,
                             NULL AS Timecard_Expense_Id,
                             tch.batch_id,
                             tcg.pay_type_id,
                             loc.location_id,
                             tch.timecard_header_id,
                             tcg.is_expense,
                             tcg.is_taxable,
                             un.union_id,
                             sched_occ.[description] AS occ_desc,
                             isnull(tcg.work_start_date, tcd.g_date) AS Work_Start_Date,
                             isnull(tcg.work_end_date, tcd.g_date) AS Work_End_Date,
                             tcg.work_state,
                             COALESCE(tcg.tk1_val, tcd.tk1_val, tch_tk.tk1_val) AS tk1_val,
                             tcg.g_calc_pay_rate AS calc_rate,
                             tcg.g_hours AS pay_units,
                             tcg.g_gross AS pay_amount,
                             tcg.g_pension_hours AS pension_hours,
                             tcg.scale,
                             tch.pay_sheet_id,
                             tcg.is_hide_rate
             FROM            CapsPay.Tc_Timecard_Header tch ( NOLOCK )
             INNER JOIN      CapsPay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                            AND tcd.is_deleted = 0
             INNER JOIN      CapsPay.Tc_Timecard_Gross tcg ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                         AND tcd.timecard_day_id = tcg.timecard_day_id
                                                                         AND tcg.is_deleted = 0
             INNER JOIN      CapsPay.Em_Occupation occ ( NOLOCK ) ON occ.occupation_id = COALESCE(tcg.occupation_id, tcd.occupation_id, tch.occupation_id)
             -- AND occ.Is_Deleted = 0
             INNER JOIN      CapsPay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                    AND sched_occ.is_deleted = 0
             INNER JOIN      CapsPay.Ax_Union_Local un ( NOLOCK ) ON un.union_local_id = isnull(tcg.union_local_id, tch.union_local_id)
                                                                     AND un.is_deleted = 0
             INNER JOIN      CapsPay.Cl_Project_Location proj_loc ( NOLOCK ) ON proj_loc.project_location_id = COALESCE(tcg.project_location_id, tcd.project_location_id, tch.project_location_id)
             INNER JOIN      CapsPay.Su_Location loc ( NOLOCK ) ON loc.location_id = COALESCE(proj_loc.location_id, tcd.location_id)
                                                                   AND loc.is_deleted = 0
             LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Tk tch_tk ( NOLOCK ) ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                                AND tch_tk.is_deleted = 0
             WHERE           tch.is_deleted = 0
                             AND tch.pay_sheet_id = @P_Pay_Sheet_Id
             UNION ALL
             SELECT          tcg.timecard_gross_id,
                             tcg.pay_type,
                             NULL AS Timecard_Expense_Id,
                             tch.batch_id,
                             tcg.pay_type_id,
                             loc.location_id,
                             tch.timecard_header_id,
                             tcg.is_expense,
                             tcg.is_taxable,
                             un.union_id,
                             sched_occ.[description] AS occ_desc,
                             tcg.work_start_date AS Work_Start_Date,
                             tcg.work_end_date AS Work_End_Date,
                             tcg.work_state,
                             COALESCE(tcg.tk1_val, tch_tk.tk1_val) AS tk1_val,
                             tcg.g_calc_pay_rate AS calc_rate,
                             tcg.g_hours AS pay_units,
                             tcg.g_gross AS pay_amount,
                             tcg.g_pension_hours AS pension_hours,
                             tcg.scale,
                             tch.pay_sheet_id,
                             tcg.is_hide_rate
             FROM            CapsPay.Tc_Timecard_Header tch ( NOLOCK )
             INNER JOIN      CapsPay.Tc_Timecard_Gross tcg ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                         AND tcg.is_deleted = 0
             INNER JOIN      CapsPay.Em_Occupation occ ( NOLOCK ) ON occ.occupation_id = COALESCE(tcg.occupation_id, tch.occupation_id)
             -- AND occ.Is_Deleted = 0
             INNER JOIN      CapsPay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                    AND sched_occ.is_deleted = 0
             INNER JOIN      CapsPay.Ax_Union_Local un ( NOLOCK ) ON un.union_local_id = isnull(tcg.union_local_id, tch.union_local_id)
                                                                     AND un.is_deleted = 0
             INNER JOIN      CapsPay.Cl_Project_Location proj_loc ( NOLOCK ) ON proj_loc.project_location_id = isnull(tcg.project_location_id, tch.project_location_id)
             INNER JOIN      CapsPay.Su_Location loc ( NOLOCK ) ON loc.location_id = proj_loc.location_id
                                                                   AND loc.is_deleted = 0
             LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Tk tch_tk ( NOLOCK ) ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                                AND tch_tk.is_deleted = 0
             WHERE           tch.is_deleted = 0
                             AND tcg.timecard_day_id IS NULL
                             AND tch.pay_sheet_id = @P_Pay_Sheet_Id
             --Expenses
             UNION ALL
             SELECT          NULL AS timecard_gross_id,
                             exp_def.am_pay_code,
                             tce.timecard_expense_id,
                             tch.batch_id,
                             tce.pay_type_id,
                             loc.location_id,
                             tch.timecard_header_id,
                             tce.is_expense,
                             tce.is_taxable,
                             un.union_id,
                             sched_occ.[description] AS occ_desc,
                             tce.expense_date AS Work_Start_Date,
                             tce.expense_date AS Work_End_Date,
                             loc.loc_state AS work_state,
                             COALESCE(tce.tk1_val, tch_tk.tk1_val) AS tk1_val,
                             tce.expense_rate AS calc_rate,
                             tce.expense_quantity AS pay_units,
                             tce.expense_amount AS pay_amount,
                             iif(tce.is_fringeable = 1, iif(tce.expense_quantity = 0, 1.0, tce.expense_quantity), 0) AS pension_hours,
                             scale AS scale,
                             tch.pay_sheet_id,
                             0 AS is_hide_rate
             FROM            CapsPay.Tc_Timecard_Header tch ( NOLOCK )
             INNER JOIN      CapsPay.Tc_Expense tce ( NOLOCK ) ON tce.timecard_header_id = tch.timecard_header_id
                                                                  AND tce.is_deleted = 0
             INNER JOIN      CapsPay.Cl_Project_Location proj_loc ( NOLOCK ) ON proj_loc.project_location_id = isnull(tce.project_location_id, tch.project_location_id)
             INNER JOIN      CapsPay.Su_Location loc ( NOLOCK ) ON loc.location_id = COALESCE(tce.location_id, proj_loc.location_id, tch.location_id)
                                                                   AND loc.is_deleted = 0
             INNER JOIN      CapsPay.Em_Occupation occ ( NOLOCK ) ON occ.occupation_id = tch.occupation_id
             INNER JOIN      CapsPay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                    AND sched_occ.is_deleted = 0
             INNER JOIN      CapsPay.Ax_Union_Local un ( NOLOCK ) ON un.union_local_id = tch.union_local_id
                                                                     AND un.is_deleted = 0
             INNER JOIN      CapsPay.As_Expense_Definition exp_def ( NOLOCK ) ON exp_def.expense_definition_id = tce.expense_definition_id
                                                                                 AND exp_def.is_deleted = 0
             LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Tk tch_tk ( NOLOCK ) ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                                AND tch_tk.is_deleted = 0
             WHERE           tch.is_deleted = 0
                             AND tch.pay_sheet_id = @P_Pay_Sheet_Id
                             AND isnull(tch.timecard_type_id, 0) != 5
              --Other Pay
              UNION ALL
              SELECT          NULL AS timecard_gross_id,
                              other_pay_def.am_pay_code AS Pay_type,
                              NULL AS Timecard_Expense_Id,
                              tch.batch_id,
                              tco.pay_type_id,
                              loc.location_id,
                              tch.timecard_header_id,
                              tco.is_expense,
                              tco.is_taxable,
                              un.union_id,
                              sched_occ.[description] AS occ_desc,
                              tco.other_pay_date AS Work_Start_Date,
                              tco.other_pay_date AS Work_End_Date,
                              loc.loc_state AS work_state,
                              COALESCE(tco.tk1_val, tch_tk.tk1_val) AS tk1_val,
                              tco.other_pay_rate AS calc_rate,
                              tco.other_pay_quantity AS pay_units,
                              tco.other_pay_total_gross AS pay_amount,
                              iif(tco.is_fringeable = 1, iif(tco.other_pay_quantity = 0, 1.0, tco.other_pay_quantity), 0) AS pension_hours,
                              scale AS scale,
                              tch.pay_sheet_id,
                              0 AS is_hide_rate
              FROM            CapsPay.Tc_Timecard_Header tch ( NOLOCK )
              INNER JOIN      CapsPay.Tc_Other_Pay tco ( NOLOCK ) ON tco.timecard_header_id = tch.timecard_header_id
                                                                     AND tco.is_deleted = 0
              INNER JOIN      CapsPay.Em_Occupation occ ( NOLOCK ) ON occ.occupation_id = tch.occupation_id
              INNER JOIN      CapsPay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                     AND sched_occ.is_deleted = 0
              INNER JOIN      CapsPay.Cl_Project_Location proj_loc ( NOLOCK ) ON proj_loc.project_location_id = tch.project_location_id
              INNER JOIN      CapsPay.Su_Location loc ( NOLOCK ) ON loc.location_id = proj_loc.location_id
                                                                    AND loc.is_deleted = 0
              INNER JOIN      CapsPay.Ax_Union_Local un ( NOLOCK ) ON un.union_local_id = tch.union_local_id
                                                                      AND un.is_deleted = 0
              INNER JOIN      CapsPay.As_Other_Pay_Definition other_pay_def ( NOLOCK ) ON other_pay_def.other_pay_definition_id = tco.other_pay_definition_id
                                                                                          AND other_pay_def.is_deleted = 0
              LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Tk tch_tk ( NOLOCK ) ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                                 AND tch_tk.is_deleted = 0
              WHERE           tch.is_deleted = 0
                              AND tch.pay_sheet_id = @P_Pay_Sheet_Id
                              AND isnull(tch.timecard_type_id, 0) != 5) AS a;

      CREATE INDEX Ix_#tmp_gross_lineser_batch_id
        ON #tmp_gross_lineser ( batch_id );

      CREATE INDEX Ix_#tmp_gross_lineser_pay_type_id
        ON #tmp_gross_lineser ( pay_type_id );

      CREATE INDEX Ix_#tmp_gross_lineser_location_id
        ON #tmp_gross_lineser ( location_id );

      CREATE INDEX Ix_#tmp_gross_lineser_timecard_header_id
        ON #tmp_gross_lineser ( timecard_header_id );

      CREATE INDEX Ix_#tmp_gross_lineser_pay_sheet_id
        ON #tmp_gross_lineser ( pay_sheet_id );

      CREATE TABLE #tWorkinger
        (
           pay_sheet_id             BIGINT,
           timecard_gross_id        BIGINT,
           work_start_date          DATE,
           work_end_date            DATE,
           union_number             VARCHAR(50),
           work_state               VARCHAR(20),
           sort_order               SMALLINT,
           earnings_description     VARCHAR(128),
           tk1_name                 VARCHAR(50),
           tk1_val                  VARCHAR(250),
           units                    DECIMAL(18, 2),
           pen_units                DECIMAL(18, 2),
           rate                     DECIMAL(20, 6),
           is_hide_rate             SMALLINT,
           earnings_amount          DECIMAL(20, 6),
           client_check_stub_detail VARCHAR(15),
           eor_id                   BIGINT,
           cost_group_id            BIGINT,
           pay_card_gross_tk1_val   VARCHAR(20),
           is_negative_adjustment   SMALLINT
        );

      CREATE INDEX Ix_tworking
        ON #tWorkinger ( timecard_gross_id, work_start_date, work_end_date, union_number, work_state, earnings_description );

      CREATE TABLE #tWorkingert
        (
           table_id                 INT IDENTITY,
           consecutive_group_id     BIGINT,
           prev_work_end_date       DATE,
           pay_sheet_id             BIGINT,
           timecard_gross_id        BIGINT,
           work_start_date          DATE,
           work_end_date            DATE,
           union_number             VARCHAR(50),
           work_state               VARCHAR(20),
           sort_order               SMALLINT,
           earnings_description     VARCHAR(128),
           tk1_name                 VARCHAR(50),
           tk1_val                  VARCHAR(250),
           units                    DECIMAL(18, 2),
           pen_units                DECIMAL(18, 2),
           rate                     DECIMAL(20, 6),
           is_hide_rate             SMALLINT,
           earnings_amount          DECIMAL(20, 6),
           client_check_stub_detail VARCHAR(15),
           eor_id                   BIGINT,
           cost_group_id            BIGINT,
           pay_card_gross_tk1_val   VARCHAR(20),
           is_negative_adjustment   SMALLINT
        );

      CREATE INDEX Ix_tworkingt
        ON #tWorkingert ( timecard_gross_id, prev_work_end_date, work_start_date, work_end_date, union_number, work_state, earnings_description );

      CREATE TABLE #working_table
        (
           table_id                  INT,
           consecutive_sets_id       INT,
           consecutive_subset_id     INT,
           consecutive_group_calc_id INT,
           prev_work_end_date        DATE,
           work_start_date           DATE,
           is_exempt                 BIT
        );

      CREATE TABLE #taccrual
        (
           table_id            INT IDENTITY,
           employee_accrual_id BIGINT,
           work_state          VARCHAR(50),
           city                VARCHAR(100),
           hours               DECIMAL(8, 2),
           row_num             INT
        )

      CREATE TABLE #taccrual2
        (
           employee_accrual_id BIGINT,
           work_state          VARCHAR(50),
           city                VARCHAR(100),
           hours               DECIMAL(8, 2),
           rule_id             INT
        )

      CREATE TABLE #tWorkingercons
        (
           consecutive_group_id     BIGINT,
           pay_sheet_id             BIGINT,
           timecard_gross_id        BIGINT,
           work_start_date          DATE,
           work_end_date            DATE,
           union_number             VARCHAR(50),
           work_state               VARCHAR(20),
           sort_order               SMALLINT,
           earnings_description     VARCHAR(128),
           tk1_name                 VARCHAR(50),
           tk1_val                  VARCHAR(250),
           units                    DECIMAL(18, 2),
           pen_units                DECIMAL(18, 2),
           rate                     DECIMAL(20, 6),
           is_hide_rate             SMALLINT,
           earnings_amount          DECIMAL(20, 6),
           client_check_stub_detail VARCHAR(15),
           eor_id                   BIGINT,
           cost_group_id            BIGINT,
           pay_card_gross_tk1_val   VARCHAR(20),
           is_accrual               TINYINT DEFAULT '0',
           accrual_order            TINYINT DEFAULT '0',
           pay_date                 DATE,
           work_state1              VARCHAR(50),
           city1                    VARCHAR(100),
           hours1                   DECIMAL(8, 2),
           work_state2              VARCHAR(50),
           city2                    VARCHAR(100),
           hours2                   DECIMAL(8, 2),
           work_state3              VARCHAR(50),
           city3                    VARCHAR(100),
           hours3                   DECIMAL(8, 2)
        );

      CREATE INDEX Ix_tworkingcons
        ON #tWorkingercons ( timecard_gross_id, work_start_date, work_end_date, union_number, work_state, earnings_description );

      -- We need this here because when running report, crystal does a database verify
      -- with all NULL parameters and it takes a long time if this code isn't here
      IF @P_Pay_Sheet_Id IS NULL
        BEGIN
            SELECT work_start_date,
                   work_end_date,
                   union_number,
                   work_state,
                   earnings_description,
                   tk1_name,
                   tk1_val,
                   units,
                   pen_units,
                   rate,
                   earnings_amount
            FROM   #tWorkinger;

            RETURN;
        END;

      INSERT INTO #tWorkinger
                  (pay_sheet_id,
                   timecard_gross_id,
                   work_start_date,
                   work_end_date,
                   union_number,
                   work_state,
                   sort_order,
                   earnings_description,
                   tk1_name,
                   tk1_val,
                   units,
                   pen_units,
                   rate,
                   is_hide_rate,
                   earnings_amount,
                   client_check_stub_detail,
                   eor_id,
                   cost_group_id,
                   pay_card_gross_tk1_val,
                   is_negative_adjustment)
      SELECT     DISTINCT
                 tcg.pay_sheet_id,
                 tcg.timecard_gross_id,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 union_id AS Union_number,
                 loc.loc_code AS Work_state,
                 pt.sort_order,
                 concat(RTRIM(tcg.occ_desc), '-', pt.description) AS Earnings_description,
                 '' AS Tk1_name,
                 '' AS Tk1_val,
                 tcg.pay_units AS Units,
                 tcg.pension_hours AS Pen_units,
                 (CASE
                    WHEN tcg.scale = 1 THEN
                      tcg.calc_rate
                    ELSE
                      (tcg.calc_rate * tcg.scale)
                  END) AS Rate,
                 tcg.is_hide_rate,
                 tcg.pay_amount AS Earnings_amount,
                 cl.check_stub_detail AS Client_check_stub_detail,
                 ig.eor_id,
                 cl.cost_group_id,
                 tcg.tk1_val AS Pay_card_gross_tk1_val,
                 tcha.is_negative_adjustment
      FROM       #tmp_gross_lineser tcg
      INNER JOIN CapsPay.Pa_Batch ON Pa_Batch.batch_id = tcg.batch_id
                                     AND Pa_Batch.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice inv ON inv.invoice_id = Pa_Batch.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                AND ig.is_deleted = 0
      INNER JOIN CapsPay.Cl_Client cl ON cl.client_id = ig.client_id
                                         AND cl.is_deleted = 0
      INNER JOIN CapsPay.Pr_Pay_Type pt ON tcg.pay_type_id = pt.pay_type_id
                                           AND pt.is_deleted = 0
      LEFT JOIN  CapsPay.Su_Tracking_Key_Set tk_set ON tk_set.tracking_key_set_id = cl.tracking_key_set_id
                                                       AND tk_set.is_deleted = 0
      LEFT JOIN  CapsPay.Tc_Expense tce ON tce.timecard_header_id = tcg.timecard_header_id
                                           AND tce.is_deleted = 0
                                           AND tce.expense_definition_id IS NOT NULL
      LEFT JOIN  CapsPay.As_Expense_Definition exp_def ON exp_def.am_pay_code = tcg.pay_type
                                                          AND tce.expense_definition_id = exp_def.expense_definition_id
                                                          AND exp_def.is_deleted = 0
                                                          AND tcg.timecard_expense_id IS NOT NULL
      LEFT JOIN  CapsPay.Su_Location loc ON tcg.location_id = loc.location_id
      LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tcg.timecard_header_id
      WHERE      (@P_Pay_Sheet_Id = tcg.pay_sheet_id)
                 AND (@P_Void_Status IS NULL
                       OR @P_Void_Status = isnull(tcha.is_void_check, 0))
                 AND (@P_Is_Separate_Expense_Check IS NULL
                       OR (@P_Is_Separate_Expense_Check = 1
                           AND (exp_def.is_allow_pay_sep_check = 1
                                AND tcg.is_taxable = 0))
                       OR (@P_Is_Separate_Expense_Check = 0
                           AND NOT (exp_def.is_allow_pay_sep_check = 1
                                    AND tcg.is_taxable = 0))
                       OR (@P_Is_Separate_Expense_Check = 0
                           AND exp_def.is_allow_pay_sep_check IS NULL));

      IF EXISTS (SELECT 1
                 FROM   #tWorkinger
                 WHERE  client_check_stub_detail = 'dailycc')
        BEGIN
            UPDATE #tWorkinger
            SET    tk1_name = 'Event',
                   tk1_val = ccgd.description
            FROM   #tWorkinger
                   INNER JOIN CapsPay.Cc_Cost_Code ccd ON ccd.eor_id = #tworkinger.eor_id
                                                          AND isnull(ccd.tk1_val, '') = isnull(#tworkinger.pay_card_gross_tk1_val, '')
                                                          AND ccd.is_deleted = 0
                   INNER JOIN CapsPay.Cc_Cost_Group ccg ON ccg.eor_id = #tworkinger.eor_id
                                                           AND ccg.cost_group_id = #tworkinger.cost_group_id
                                                           AND ccg.acct_type = ccd.acct_type
                                                           AND ccg.is_deleted = 0
                   INNER JOIN CapsPay.Cc_Cat_Type cct ON cct.eor_id = #tworkinger.eor_id
                                                         AND cct.is_deleted = 0
                   INNER JOIN CapsPay.Cc_Cost_Group_Detail ccgd ON ccgd.cost_group_id = ccg.cost_group_id
                                                                   AND ccgd.cost_code_id = ccd.cost_code_id
                                                                   AND ccgd.cat_type_id = cct.cat_type_id
                                                                   AND ccgd.is_deleted = 0;
        END;

      INSERT INTO #tWorkingert
      SELECT NULL,
             lag(work_end_date)
               OVER (
                 PARTITION BY union_number, work_state, earnings_description, rate, is_negative_adjustment
                 ORDER BY work_start_date, work_end_date, timecard_gross_id ) Prev_work_end_date,
             *
      FROM   #tWorkinger
      ORDER  BY
        work_start_date,
        work_end_date;

      INSERT INTO #working_table
      SELECT table_id,
             consecutive_group_id,
             row_number()
               OVER (
                 PARTITION BY consecutive_group_id
                 ORDER BY work_start_date ),
             consecutive_group_id,
             prev_work_end_date,
             work_start_date,
             1 AS is_exempt
      FROM   (SELECT dense_rank()
                       OVER (
                         ORDER BY union_number, work_state, earnings_description, rate, is_negative_adjustment ) AS Consecutive_group_id,
                     table_id,
                     prev_work_end_date,
                     pay_sheet_id,
                     timecard_gross_id,
                     work_start_date,
                     work_end_date,
                     union_number,
                     work_state,
                     earnings_description,
                     tk1_name,
                     tk1_val,
                     units,
                     pen_units,
                     rate,
                     is_hide_rate,
                     earnings_amount,
                     client_check_stub_detail,
                     eor_id,
                     cost_group_id,
                     pay_card_gross_tk1_val
              FROM   #tWorkingert) AS Temp1;

      EXEC CapsPay.rp_consecutive_day_grouping;

      UPDATE #tWorkingert
      SET    consecutive_group_id = #working_Table.consecutive_group_calc_id
      FROM   #tWorkingert
             JOIN #working_table ON #tworkingert.table_id = #working_Table.table_id;

      ----------------------------------------------------------
      INSERT INTO #tWorkingercons
                  (consecutive_group_id,
                   pay_sheet_id,
                   timecard_gross_id,
                   work_start_date,
                   work_end_date,
                   union_number,
                   work_state,
                   sort_order,
                   earnings_description,
                   tk1_name,
                   tk1_val,
                   units,
                   pen_units,
                   rate,
                   is_hide_rate,
                   earnings_amount,
                   client_check_stub_detail,
                   eor_id,
                   cost_group_id,
                   pay_card_gross_tk1_val)
      SELECT consecutive_group_id,
             pay_sheet_id,
             timecard_gross_id,
             work_start_date,
             work_end_date,
             union_number,
             work_state,
             sort_order,
             earnings_description,
             tk1_name,
             tk1_val,
             units,
             pen_units,
             rate,
             is_hide_rate,
             earnings_amount,
             client_check_stub_detail,
             eor_id,
             cost_group_id,
             pay_card_gross_tk1_val
      FROM   #tWorkingert --, (SELECT @SWGV_n=0) r*/
      ORDER  BY
        work_start_date,
        work_end_date;

      INSERT INTO #taccrual2
                  (employee_accrual_id,
                   work_state,
                   city,
                   hours,
                   rule_id)
      SELECT     MAX(Stapd.processeed_history_id) AS Employee_accrual_id,
                 Stapd.work_state,
                 Stapd.city,
                 SUM (iif(((Stapd.prev_year_sick_time_available
                            + Stapd.total_sick_time_availble) > (CASE
                                                                   WHEN cesr.available_balance_cap IS NOT NULL
                                                                        AND cesr.available_balance_cap > 0 THEN
                                                                     cesr.available_balance_cap
                                                                   WHEN csr.available_balance_cap IS NOT NULL
                                                                        AND csr.available_balance_cap > 0 THEN
                                                                     csr.available_balance_cap
                                                                   ELSE
                                                                     sick.available_balance_cap
                                                                 END)
                           AND (CASE
                                  WHEN cesr.available_balance_cap IS NOT NULL
                                       AND cesr.available_balance_cap > 0 THEN
                                    cesr.available_balance_cap
                                  WHEN csr.available_balance_cap IS NOT NULL
                                       AND csr.available_balance_cap > 0 THEN
                                    csr.available_balance_cap
                                  ELSE
                                    sick.available_balance_cap
                                END) != 0), (CASE
                                               WHEN cesr.available_balance_cap IS NOT NULL
                                                    AND cesr.available_balance_cap > 0 THEN
                                                 cesr.available_balance_cap
                                               WHEN csr.available_balance_cap IS NOT NULL
                                                    AND csr.available_balance_cap > 0 THEN
                                                 csr.available_balance_cap
                                               ELSE
                                                 sick.available_balance_cap
                                             END) - Stapd.total_sick_time_taken, Stapd.prev_year_sick_time_available
                                                                                 + Stapd.total_sick_time_availble - Stapd.total_sick_time_taken)) AS Hours,
                 Stapd.rule_id
      FROM       Capspay.Sick_Time_Accrual_Processed_History_Data stapd
      INNER JOIN (SELECT     Sheet.eor_employee_id,
                             Ig.client_id,
                             work_state,
                             Stapd.city,
                             MAX(Stapd.processeed_history_id) AS Employee_accrual_id,
                             MAX(Stapd.last_paid_date) AS Last_paid_date,
                             MAX(Stapd.last_worked_date) AS Last_Worked_Date
                  FROM       Capspay.Sick_Time_Accrual_Processed_History_Data stapd
                  INNER JOIN Capspay.Sick_Time_Accrual_Rule sickrule ON Sickrule.rule_id = Stapd.rule_id
                                                                        AND Sickrule.is_deleted = 0
                                                                        AND sickrule.is_active = 1
                  INNER JOIN Capspay.Ps_Pay_Sheet sheet ON Sheet.eor_employee_id = Stapd.eor_employee_id
                  INNER JOIN Capspay.Pr_Invoice_Group ig ON Ig.invoice_group_id = Sheet.invoice_group_id
                                                            AND Ig.client_id = Stapd.client_id
                  WHERE      Sheet.is_deleted = 0
                             AND Ig.is_deleted = 0
                             AND Stapd.is_deleted = 0
                             AND Sheet.pay_sheet_id = @P_Pay_Sheet_Id
                             --AND Stapd.last_paid_date < Sheet.pay_date
                             AND stapd.work_state = 'CA'
                             AND isnull(stapd.city, '') = ''
                  --AND Stapd.work_state IN (SELECT DISTINCT
                  --                                SUBSTRING(work_state, 0, 3)
                  --                         FROM   #tworking1)
                  --AND (Stapd.city IN (SELECT DISTINCT
                  --                           city
                  --                    FROM   #tworking1)
                  --      OR Stapd.city = '')
                  GROUP      BY
                   Sheet.eor_employee_id,
                   Ig.client_id,
                   work_state,
                   Stapd.city,
                   Stapd.rule_id) t1 ON T1.employee_accrual_id = Stapd.processeed_history_id
                                        AND Stapd.is_eligible = 1
      INNER JOIN Capspay.Sick_Time_Accrual_Rule sick ON Sick.rule_id = Stapd.rule_id
                                                        AND isnull(Sick.city, '') = isnull(Stapd.city, '')
                                                        AND Sick.is_deleted = 0
                                                        AND sick.is_active = 1
      LEFT JOIN  CapsPay.Client_Sick_Time_Accrual_Rule csr ON csr.sick_time_rule_id = sick.rule_id
                                                              AND csr.client_id = stapd.client_id
                                                              AND csr.is_deleted = 0
                                                              AND csr.is_active = 1
                                                              AND t1.last_worked_date >= csr.effective_date
      LEFT JOIN  CapsPay.Client_Employee_Sick_Time_Accrual cesr ON cesr.eor_employee_id = stapd.eor_employee_id
                                                                   AND Sick.rule_id = cesr.sick_time_rule_id
                                                                   AND cesr.is_deleted = 0
                                                                   AND cesr.is_apply_sick_time = 1
      LEFT JOIN  CapsPay.Cl_Client cl ON cl.client_id = stapd.client_id
                                         AND cl.is_deleted = 0
      WHERE      cl.client_sick_time_pool_id IS NULL
                 AND ((csr.client_sick_time_accrual_rule_id IS NULL
                       AND sick.is_show_on_check_stub = 1)
                       OR csr.is_show_on_check_stub = 1)
      GROUP      BY
        Stapd.work_state,
        Stapd.city,
        Stapd.rule_id
      UNION ALL
      SELECT     MAX(Stapd.pool_processeed_history_id) AS Employee_accrual_id,
                 Stapd.work_state,
                 Stapd.city,
                 SUM (iif(((Stapd.prev_year_sick_time_available
                            + Stapd.total_sick_time_availble) > (CASE
                                                                   WHEN poolclrule.available_balance_cap IS NOT NULL
                                                                        AND poolclrule.available_balance_cap > 0 THEN
                                                                     poolclrule.available_balance_cap
                                                                   ELSE
                                                                     sick.available_balance_cap
                                                                 END)
                           AND (CASE
                                  WHEN poolclrule.available_balance_cap IS NOT NULL
                                       AND poolclrule.available_balance_cap > 0 THEN
                                    poolclrule.available_balance_cap
                                  ELSE
                                    sick.available_balance_cap
                                END) != 0), (CASE
                                               WHEN poolclrule.available_balance_cap IS NOT NULL
                                                    AND poolclrule.available_balance_cap > 0 THEN
                                                 poolclrule.available_balance_cap
                                               ELSE
                                                 sick.available_balance_cap
                                             END) - Stapd.total_sick_time_taken, Stapd.prev_year_sick_time_available
                                                                                 + Stapd.total_sick_time_availble - Stapd.total_sick_time_taken)) AS Hours,
                 Stapd.rule_id
      FROM       Capspay.Pool_Sick_Time_Accrual_Processed_History_Data stapd
      INNER JOIN (SELECT     Sheet.eor_employee_id,
                             stapd.client_sick_time_pool_id,
                             work_state,
                             Stapd.city,
                             MAX(Stapd.pool_processeed_history_id) AS Employee_accrual_id,
                             MAX(Stapd.last_paid_date) AS Last_paid_date,
                             MAX(Stapd.last_worked_date) AS Last_Worked_Date
                  FROM       Capspay.Pool_Sick_Time_Accrual_Processed_History_Data stapd
                  INNER JOIN Capspay.Sick_Time_Accrual_Rule sickrule ON Sickrule.rule_id = Stapd.rule_id
                                                                        AND Sickrule.is_deleted = 0
                                                                        AND sickrule.is_active = 1
                  INNER JOIN Capspay.Ps_Pay_Sheet sheet ON Sheet.eor_employee_id = Stapd.eor_employee_id
                  INNER JOIN Capspay.Pr_Invoice_Group ig ON Ig.invoice_group_id = Sheet.invoice_group_id
                  INNER JOIN CapsPay.Cl_Client cl ON cl.client_id = ig.client_id
                                                     AND cl.is_deleted = 0
                                                     AND cl.client_sick_time_pool_id = Stapd.client_sick_time_pool_id
                  WHERE      Sheet.is_deleted = 0
                             AND Ig.is_deleted = 0
                             AND Stapd.is_deleted = 0
                             AND Sheet.pay_sheet_id = @P_Pay_Sheet_Id
                             --AND Stapd.last_paid_date < Sheet.pay_date
                             AND stapd.work_state = 'CA'
                             AND isnull(stapd.city, '') = ''
                  --AND Stapd.work_state IN (SELECT DISTINCT
                  --                                SUBSTRING(work_state, 0, 3)
                  --                         FROM   #tworking1)
                  --AND (Stapd.city IN (SELECT DISTINCT
                  --                           city
                  --                    FROM   #tworking1)
                  --      OR Stapd.city = '')
                  GROUP      BY
                   Sheet.eor_employee_id,
                   stapd.client_sick_time_pool_id,
                   work_state,
                   Stapd.city,
                   Stapd.rule_id) t1 ON T1.employee_accrual_id = Stapd.pool_processeed_history_id
                                        AND Stapd.is_eligible = 1
      INNER JOIN Capspay.Sick_Time_Accrual_Rule sick ON Sick.rule_id = Stapd.rule_id
                                                        AND isnull(Sick.city, '') = isnull(Stapd.city, '')
                                                        AND sick.is_active = 1
                                                        AND Sick.is_deleted = 0
      INNER JOIN CapsPay.Cl_Client_Sick_Time_Pool clpool ON clpool.client_sick_time_pool_id = stapd.client_sick_time_pool_id
                                                            AND clpool.is_deleted = 0
                                                            AND clpool.is_active = 1
      LEFT JOIN  CapsPay.Pool_Sick_Time_Accrual_Rule poolclrule ON poolclrule.client_sick_time_pool_id = clpool.client_sick_time_pool_id
                                                                   AND poolclrule.sick_time_rule_id = stapd.rule_id
                                                                   AND poolclrule.is_active = 1
                                                                   AND poolclrule.is_deleted = 0
                                                                   AND t1.last_worked_date >= poolclrule.effective_date
      WHERE      clpool.client_sick_time_pool_id IS NOT NULL
                 AND ((poolclrule.pool_sick_time_accrual_rule_id IS NULL
                       AND sick.is_show_on_check_stub = 1)
                       OR isnull(poolclrule.is_show_on_check_stub, 0) = 1)
      GROUP      BY
        Stapd.work_state,
        Stapd.city,
        Stapd.rule_id

      INSERT INTO #taccrual
                  (employee_accrual_id,
                   work_state,
                   city,
                   hours)
      SELECT employee_accrual_id,
             work_state,
             city,
             hours
      FROM   #taccrual2
      ORDER  BY
        work_state

      UPDATE #taccrual
      SET    row_num = iif((table_id % 3) != 0, table_id % 3, 3)

      IF EXISTS(SELECT 1
                FROM   #taccrual)
        BEGIN
            --INSERT INTO #tWorkingercons
            --            (is_accrual)
            --SELECT 1
            --UNION ALL
            --SELECT 1;
            INSERT INTO #tWorkingercons
                        (is_accrual,
                         pay_date)
            SELECT 1,
                   pay_date
            FROM   Capspay.Ps_Pay_Sheet
            WHERE  pay_sheet_id = @P_Pay_Sheet_Id
        END

      INSERT INTO #tWorkingercons
                  (is_accrual,
                   work_state1,
                   city1,
                   hours1,
                   work_state2,
                   city2,
                   hours2,
                   work_state3,
                   city3,
                   hours3)
      SELECT          1,
                      A1.work_state,
                      A1.city,
                      A1.hours,
                      A2.work_state,
                      A2.city,
                      A2.hours,
                      A3.work_state,
                      A3.city,
                      A3.hours
      FROM            #taccrual a1
      LEFT OUTER JOIN #taccrual a2 ON A1.table_id = A2.table_id - 1
                                      AND A1.row_num = A2.row_num - 1
      LEFT OUTER JOIN #taccrual a3 ON A1.table_id = A3.table_id - 2
                                      AND A1.row_num = A3.row_num - 2
      LEFT OUTER JOIN #taccrual a4 ON A1.table_id = A4.table_id - 3
                                      AND A1.row_num = A4.row_num - 3
      LEFT OUTER JOIN #taccrual a5 ON A1.table_id = A5.table_id - 4
                                      AND A1.row_num = A5.row_num - 4
      WHERE           A1.row_num = 1;

      CREATE TABLE #tresultser
        (
           id                   INT IDENTITY,
           work_start_date      DATE,
           work_end_date        DATE,
           union_number         VARCHAR(50),
           work_state           VARCHAR(20),
           sort_order           SMALLINT,
           earnings_description VARCHAR(128),
           tk1_name             VARCHAR(50),
           tk1_val              VARCHAR(250),
           units                DECIMAL(18, 2),
           pen_units            DECIMAL(18, 2),
           rate                 DECIMAL(20, 6),
           is_hide_rate         SMALLINT,
           earnings_amount      DECIMAL(20, 6),
           is_accrual           TINYINT DEFAULT '0',
           pay_date             DATE,
           work_state1          VARCHAR(50),
           city1                VARCHAR(100),
           hours1               DECIMAL(8, 2),
           work_state2          VARCHAR(50),
           city2                VARCHAR(100),
           hours2               DECIMAL(8, 2),
           work_state3          VARCHAR(50),
           city3                VARCHAR(100),
           hours3               DECIMAL(8, 2)
        );

      INSERT INTO #tresultser
      SELECT MIN(work_start_date) AS Work_start_date,
             MAX(work_end_date) AS Work_end_date,
             union_number,
             work_state,
             sort_order,
             earnings_description,
             MAX(tk1_name) AS Tk1_name,
             MAX(tk1_val) AS Tk1_val,
             SUM(units) AS Units,
             SUM(pen_units) AS Pen_units,
             MAX(rate) AS Rate,
             is_hide_rate,
             SUM(earnings_amount) AS Earnings_amount,
             is_accrual,
             pay_date,
             work_state1,
             city1,
             hours1,
             work_state2,
             city2,
             hours2,
             work_state3,
             city3,
             hours3
      FROM   #tWorkingercons
      WHERE  is_accrual = 0
              OR (is_accrual = 1
                  AND (pay_date IS NOT NULL
                        OR work_state1 IS NOT NULL))
      GROUP  BY
        union_number,
        work_state,
        sort_order,
        earnings_description,
        is_hide_rate,
        consecutive_group_id,
        is_accrual,
        accrual_order,
        pay_date,
        work_state1,
        city1,
        hours1,
        work_state2,
        city2,
        hours2,
        work_state3,
        city3,
        hours3
      ORDER  BY
        is_accrual,
        work_start_date,
        is_hide_rate,
        sort_order;

      SET @V_Check_Page = (CASE
                             WHEN @P_Check_Page IS NULL
                                   OR @P_Check_Page < 1 THEN
                               1
                             ELSE
                               @P_Check_Page
                           END);
      SET @V_Return_Rows = (CASE
                              WHEN @P_Return_Rows IS NULL THEN
                                1000
                              ELSE
                                @P_Return_Rows
                            END);
      SET @V_Offset = ((@V_Check_Page - 1) * @V_Return_Rows);
      SET @V_Sql = concat('Select * From #tresultser Order By id OFFSET ', @V_Offset, ' ROWS FETCH NEXT ', @V_Return_Rows, ' ROWS ONLY');

      --Print(@V_Sql)
      EXEC sp_executesql
        @Statement = @V_Sql;

      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables
      IF OBJECT_ID('tempdb..#tresultser') IS NOT NULL
        DROP TABLE #tresultser;

      IF OBJECT_ID('tempdb..#tAccrual') IS NOT NULL
        DROP TABLE #taccrual;

      IF OBJECT_ID('tempdb..#tWorkinger') IS NOT NULL
        DROP TABLE #tWorkinger;

      IF OBJECT_ID('tempdb..#tWorkingert') IS NOT NULL
        DROP TABLE #tWorkingert;

      IF OBJECT_ID('tempdb..#working_table') IS NOT NULL
        DROP TABLE #working_table;

      IF OBJECT_ID('tempdb..#tWorkingerCons') IS NOT NULL
        DROP TABLE #tWorkingercons;
  ----------------------------------------------------------------------------------------------------
  END;

GO 
