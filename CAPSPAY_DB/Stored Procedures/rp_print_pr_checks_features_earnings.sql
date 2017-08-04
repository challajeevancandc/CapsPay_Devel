SET Quoted_identifier ON

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[rp_print_pr_checks_features_earnings] (@P_Pay_Sheet_Id              BIGINT,
                                                                   @P_Is_Separate_Expense_Check BIT,
                                                                   @P_Void_Status               INT,
                                                                   @P_Return_Rows               BIGINT,
                                                                   @P_Check_Page                BIGINT)
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @V_Check_Page INT
      DECLARE @V_Return_Rows INT
      DECLARE @V_Offset INT
      DECLARE @V_Sql NVARCHAR(4000)

      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tAccrual') IS NOT NULL
        DROP TABLE #taccrual

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking

      IF OBJECT_ID('tempdb..#tWorkingt') IS NOT NULL
        DROP TABLE #tworkingt

      IF OBJECT_ID('tempdb..#working_table') IS NOT NULL
        DROP TABLE #working_table

      IF OBJECT_ID('tempdb..#tWorkingCons') IS NOT NULL
        DROP TABLE #tworkingcons

      IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines

      ----------------------------------------------------------------------------------------------------
      SELECT *
      INTO   #tmp_gross_lines
      FROM   Capspay.Vw_Gross_Lines
      WHERE  pay_sheet_id = @P_Pay_Sheet_Id

      CREATE INDEX Ix_#tmp_gross_lines_batch_id
        ON #tmp_gross_lines(batch_id)

      CREATE INDEX Ix_#tmp_gross_lines_pay_type_id
        ON #tmp_gross_lines(pay_type_id)

      CREATE INDEX Ix_#tmp_gross_lines_location_id
        ON #tmp_gross_lines(location_id)

      CREATE INDEX Ix_#tmp_gross_lines_timecard_header_id
        ON #tmp_gross_lines(timecard_header_id)

      CREATE INDEX Ix_#tmp_gross_lines_pay_sheet_id
        ON #tmp_gross_lines(pay_sheet_id)

      CREATE TABLE #taccrual
        (
           idtable             INT IDENTITY,
           employee_accrual_id BIGINT,
           work_state          VARCHAR(50),
           city                VARCHAR(100),
           hours               DECIMAL(8, 2),
           row_num             INT
        )

      CREATE TABLE #tworking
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
        )

      CREATE INDEX Ix_tworking
        ON #tworking(timecard_gross_id, work_start_date, work_end_date, union_number, work_state, earnings_description)

      CREATE TABLE #tworkingt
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
        )

      CREATE INDEX Ix_tworkingt
        ON #tworkingt(timecard_gross_id, prev_work_end_date, work_start_date, work_end_date, union_number, work_state, earnings_description)

      CREATE TABLE #working_table
        (
           table_id                  INT,
           consecutive_sets_id       INT,
           consecutive_subset_id     INT,
           consecutive_group_calc_id INT,
           prev_work_end_date        DATE,
           work_start_date           DATE,
           is_exempt                 BIT
        )

      CREATE TABLE #tworkingcons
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
        )

      CREATE INDEX Ix_tworkingcons
        ON #tworkingcons(timecard_gross_id, work_start_date, work_end_date, union_number, work_state, earnings_description)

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
            FROM   #tworking;

            RETURN
        END;

      INSERT INTO #tworking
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
                 Tcg.pay_sheet_id,
                 Tcg.timecard_gross_id,
                 Tcg.work_start_date,
                 Tcg.work_end_date,
                 union_id AS Union_number,
                 Loc.loc_code AS Work_state,
                 pt.sort_order,
                 concat(RTRIM(Tcg.occ_desc), '-', Pt.description) AS Earnings_description,
                 '' AS Tk1_name,
                 '' AS Tk1_val,
                 Tcg.pay_units AS Units,
                 Tcg.pension_hours AS Pen_units,
                 (CASE
                    WHEN Tcg.scale = 1 THEN
                      Tcg.calc_rate
                    ELSE
                      (Tcg.calc_rate * Tcg.scale)
                  END) AS Rate,
                 Tcg.is_hide_rate,
                 Tcg.pay_amount AS Earnings_amount,
                 Cl.check_stub_detail AS Client_check_stub_detail,
                 Ig.eor_id,
                 Cl.cost_group_id,
                 Tcg.tk1_val AS Pay_card_gross_tk1_val,
                 tcha.is_negative_adjustment
      FROM       #tmp_gross_lines tcg
      INNER JOIN Capspay.Pa_Batch ON Pa_Batch.batch_id = Tcg.batch_id
                                     AND Pa_Batch.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON Inv.invoice_id = Pa_Batch.invoice_id
                                           AND Inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group ig ON Ig.invoice_group_id = Inv.invoice_group_id
                                                AND Ig.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cl ON Cl.client_id = Ig.client_id
                                         AND Cl.is_deleted = 0
      INNER JOIN Capspay.Pr_Pay_Type pt ON Tcg.pay_type_id = Pt.pay_type_id
                                           AND Pt.is_deleted = 0
      LEFT JOIN  Capspay.Su_Tracking_Key_Set tk_set ON Tk_set.tracking_key_set_id = Cl.tracking_key_set_id
                                                       AND Tk_set.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Expense tce ON Tce.timecard_header_id = Tcg.timecard_header_id
                                           AND Tce.is_deleted = 0
                                           AND Tce.expense_definition_id IS NOT NULL
      LEFT JOIN  Capspay.As_Expense_Definition exp_def ON Exp_def.am_pay_code = Tcg.pay_type
                                                          AND Tce.expense_definition_id = Exp_def.expense_definition_id
                                                          AND Exp_def.is_deleted = 0
                                                          AND Tcg.timecard_expense_id IS NOT NULL
      LEFT JOIN  Capspay.Su_Location loc ON Tcg.location_id = Loc.location_id
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tcg.timecard_header_id
      WHERE      (@P_Pay_Sheet_Id = Tcg.pay_sheet_id)
                 AND (@P_Void_Status IS NULL
                       OR @P_Void_Status = isnull(Tcha.is_void_check, 0))
                 AND (@P_Is_Separate_Expense_Check IS NULL
                       OR (@P_Is_Separate_Expense_Check = 1
                           AND (Exp_def.is_allow_pay_sep_check = 1
                                AND Tcg.is_taxable = 0))
                       OR (@P_Is_Separate_Expense_Check = 0
                           AND NOT (Exp_def.is_allow_pay_sep_check = 1
                                    AND Tcg.is_taxable = 0))
                       OR (@P_Is_Separate_Expense_Check = 0
                           AND Exp_def.is_allow_pay_sep_check IS NULL))

      IF EXISTS (SELECT 1
                 FROM   #tworking
                 WHERE  client_check_stub_detail = 'dailycc')
        BEGIN
            UPDATE #tworking
            SET    tk1_name = 'Event',
                   tk1_val = ccgd.description
            FROM   #tworking
                   INNER JOIN Capspay.Cc_Cost_Code ccd ON Ccd.eor_id = #tworking.eor_id
                                                          AND isnull(Ccd.tk1_val, '') = isnull(#tworking.pay_card_gross_tk1_val, '')
                                                          AND Ccd.is_deleted = 0
                   INNER JOIN Capspay.Cc_Cost_Group ccg ON Ccg.eor_id = #tworking.eor_id
                                                           AND Ccg.cost_group_id = #tworking.cost_group_id
                                                           AND Ccg.acct_type = Ccd.acct_type
                                                           AND Ccg.is_deleted = 0
                   INNER JOIN Capspay.Cc_Cat_Type cct ON Cct.eor_id = #tworking.eor_id
                                                         AND Cct.is_deleted = 0
                   INNER JOIN Capspay.Cc_Cost_Group_Detail ccgd ON ccgd.cost_group_id = Ccg.cost_group_id
                                                                   AND ccgd.cost_code_id = Ccd.cost_code_id
                                                                   AND ccgd.cat_type_id = Cct.cat_type_id
                                                                   AND ccgd.is_deleted = 0
        END

      INSERT INTO #tworkingt
      SELECT NULL,
             lag(work_end_date)
               OVER(
                 Partition BY union_number, work_state, earnings_description, rate, is_negative_adjustment
                 ORDER BY work_start_date, work_end_date, timecard_gross_id) Prev_work_end_date,
             *
      FROM   #tworking
      ORDER  BY
        work_start_date,
        work_end_date

      INSERT INTO #working_table
      SELECT table_id,
             consecutive_group_id,
             row_number()
               OVER(
                 Partition BY consecutive_group_id
                 ORDER BY work_start_date),
             consecutive_group_id,
             prev_work_end_date,
             work_start_date,
             1 AS is_exempt
      FROM   (SELECT dense_rank()
                       OVER(
                         ORDER BY union_number, work_state, earnings_description, rate, is_negative_adjustment) AS Consecutive_group_id,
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
              FROM   #tworkingt) AS Temp1

      EXEC Capspay.rp_consecutive_day_grouping

      UPDATE #tworkingt
      SET    consecutive_group_id = #working_Table.consecutive_group_calc_id
      FROM   #tworkingt
             JOIN #working_table ON #tworkingt.table_id = #working_Table.table_id

      ----------------------------------------------------------
      INSERT INTO #tworkingcons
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
      SELECT     consecutive_group_id,
                 t1.pay_sheet_id,
                 timecard_gross_id,
                 t2.work_start_date,
                 t2.work_end_date,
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
      FROM       #tworkingt t1
      INNER JOIN (SELECT pay_sheet_id,
                         MIN(work_start_date) AS work_start_date,
                         MAX(work_end_date) AS work_end_date
                  FROM   #tworkingt
                  GROUP  BY
                   pay_sheet_id) AS t2 ON t2.pay_sheet_id = t1.pay_sheet_id
      ORDER      BY
        work_start_date,
        work_end_date;

      INSERT INTO #taccrual
                  (employee_accrual_id,
                   work_state,
                   city,
                   hours)
      SELECT     stapd.processeed_history_id,
                 stapd.work_state,
                 stapd.city,
                 (stapd.prev_year_sick_time_available
                  + stapd.total_sick_time_availble - stapd.total_sick_time_taken) AS hours
      FROM       Sick_Time_Accrual_Processed_History_Data stapd
      INNER JOIN (SELECT     stapd.eor_employee_id,
                             stapd.client_id,
                             work_state,
                             city,
                             MAX(stapd.processeed_history_id) AS processeed_history_id
                  FROM       Capspay.Sick_Time_Accrual_Processed_History_Data stapd
                  INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.eor_employee_id = stapd.eor_employee_id
                  INNER JOIN Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                            AND ig.client_id = stapd.client_id
                  WHERE      ps.is_deleted = 0
                             AND ig.is_deleted = 0
                             AND ps.pay_sheet_id = @P_Pay_Sheet_Id
                             AND stapd.is_eligible = 1
                             AND stapd.last_run_date <= ps.pay_date
                             AND stapd.work_state IN (SELECT DISTINCT SUBSTRING(Work_state, 0, 3) FROM #tworking)
                  GROUP      BY
                   stapd.eor_employee_id,
                   stapd.client_id,
                   work_state,
                   city) t1 ON t1.processeed_history_id = stapd.processeed_history_id;

      UPDATE #taccrual
      SET    row_num = iif((idtable % 3) != 0, idtable % 3, 3);

      IF EXISTS(SELECT 1
                FROM   #taccrual)
        BEGIN
            INSERT INTO #tworkingcons
                        (is_accrual)
            SELECT 1
            UNION ALL
            SELECT 1;

            INSERT INTO #tworkingcons
                        (is_accrual,
                         pay_date)
            SELECT 1,
                   pay_date
            FROM   Capspay.Ps_Pay_Sheet
            WHERE  pay_sheet_id = @P_Pay_Sheet_Id
        END

      INSERT INTO #tworkingcons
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
                      a1.work_state,
                      a1.city,
                      a1.hours,
                      a2.work_state,
                      a2.city,
                      a2.hours,
                      a3.work_state,
                      a3.city,
                      a3.hours
      FROM            #taccrual a1
      LEFT OUTER JOIN #taccrual a2 ON a1.idtable = a2.idtable - 1
                                      AND a1.row_num = a2.row_num - 1
      LEFT OUTER JOIN #taccrual a3 ON a1.idtable = a3.idtable - 2
                                      AND a1.row_num = a3.row_num - 2
      WHERE           a1.row_num = 1;

      CREATE TABLE #tresults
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
        )

      INSERT INTO #tresults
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
      FROM   #tworkingcons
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
        accrual_order,
        work_start_date,
        is_hide_rate,
        sort_order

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
      SET @V_Sql = concat('Select * From #tResults Order By id OFFSET ', @V_Offset, ' ROWS FETCH NEXT ', @V_Return_Rows, ' ROWS ONLY');

      --Print(@V_Sql)
      EXEC sp_executesql
        @Statement=@V_Sql

      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables
      IF OBJECT_ID('tempdb..#tAccrual') IS NOT NULL
        DROP TABLE #taccrual

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking

      IF OBJECT_ID('tempdb..#tWorkingt') IS NOT NULL
        DROP TABLE #tworkingt

      IF OBJECT_ID('tempdb..#working_table') IS NOT NULL
        DROP TABLE #working_table

      IF OBJECT_ID('tempdb..#tWorkingCons') IS NOT NULL
        DROP TABLE #tworkingcons
  ----------------------------------------------------------------------------------------------------
  END

Go 
