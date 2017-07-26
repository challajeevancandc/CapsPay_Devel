SET Quoted_identifier ON

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[rp_print_pr_checks_earnings_bmp] (@P_Pay_Sheet_Id              BIGINT,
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
           is_exempt                  BIT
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
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.Timecard_Header_Id = Tcg.timecard_header_id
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
                   tk1_val = ccgd.Description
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
                   INNER JOIN Capspay.Cc_Cost_Group_Detail ccgd ON ccgd.Cost_group_id = Ccg.cost_group_id
                                                                  AND ccgd.Cost_code_id = Ccd.cost_code_id
                                                                  AND ccgd.Cat_type_id = Cct.cat_type_id
                                                                  AND ccgd.Is_deleted = 0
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
      FROM   #tworkingt --, (SELECT @SWGV_n=0) r*/
      ORDER  BY
        work_start_date,
        work_end_date;

      INSERT INTO #tworkingcons
                  (is_accrual,
                   accrual_order)
      SELECT 1,
             1
      UNION ALL
      SELECT 1,
             2;

      INSERT INTO #tworkingcons
                  (is_accrual,
                   pay_date,
                   accrual_order)
      SELECT 1,
             pay_date,
             3
      FROM   Capspay.Ps_Pay_Sheet
      WHERE  pay_sheet_id = @P_Pay_Sheet_Id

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
	  IF OBJECT_ID('tempdb..#tresults') IS NOT NULL
        DROP TABLE #tresults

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
