SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[rp_print_pr_checks_earnings_BMP] (@pid_paysheet                 VARCHAR(50),
                                                         @pseparate_expense_check_flag INT,
                                                         @pvoid_status                 INT,
                                                         @preturn_rows                 BIGINT,
                                                         @pcheck_page                  BIGINT)
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      -- --------------------------------------------------------------------------------
      -- Target DB:   CAPS_PAYROLL
      --
      -- Description: Returns payroll checks to print
      --
      -- Params:     
      --
      -- Test:        call rp_print_pr_checks_earnings (NULL, NULL, NULL, NULL)
      -- 				call rp_print_pr_checks_earnings (NULL, NULL, NULL, NULL, NULL)
      --		
      --
      DECLARE @SWGV_check_page INT
      DECLARE @SWGV_return_rows INT
      DECLARE @SWGV_offset INT
      DECLARE @SWGV_sql NVARCHAR(4000)

      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tAccrual') IS NOT NULL
        DROP TABLE #tAccrual

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tWorking

      IF OBJECT_ID('tempdb..#tWorkingt') IS NOT NULL
        DROP TABLE #tWorkingt

      IF OBJECT_ID('tempdb..#working_table') IS NOT NULL
        DROP TABLE #working_table

      IF OBJECT_ID('tempdb..#tWorkingCons') IS NOT NULL
        DROP TABLE #tWorkingCons

      ----------------------------------------------------------------------------------------------------
      CREATE TABLE #tWorking
        (
           idpay_sheet              BIGINT,
           idpay_card_gross         BIGINT,
           work_start_date          DATE,
           work_end_date            DATE,
           union_number             VARCHAR(50),
           work_state               VARCHAR(20),
           sort_order               SMALLINT,
           earnings_description     VARCHAR(128),
           tk1_name                 VARCHAR(50),
           tk1_val                  VARCHAR(60),
           units                    DECIMAL(18, 2),
           pen_units                DECIMAL(18, 2),
           rate                     DECIMAL(20, 6),
           is_hide_rate             SMALLINT,
           earnings_amount          DECIMAL(20, 6),
           client_check_stub_detail VARCHAR(15),
           ideor                    BIGINT,
           idcost_group             BIGINT,
           pay_card_gross_tk1_val   VARCHAR(20),
           is_negative_adjustment   SMALLINT
        )

      CREATE INDEX IX_tWorking
        ON #tWorking(idPay_card_gross, work_start_date, work_end_date, union_number, work_state, earnings_description)

      CREATE TABLE #tWorkingt
        (
           Idtable                  INT IDENTITY,
           idConsecutive_group      BIGINT,
           prev_work_end_date       DATE,
           idpay_sheet              BIGINT,
           idpay_card_gross         BIGINT,
           work_start_date          DATE,
           work_end_date            DATE,
           union_number             VARCHAR(50),
           work_state               VARCHAR(20),
           sort_order               SMALLINT,
           earnings_description     VARCHAR(128),
           tk1_name                 VARCHAR(50),
           tk1_val                  VARCHAR(60),
           units                    DECIMAL(18, 2),
           pen_units                DECIMAL(18, 2),
           rate                     DECIMAL(20, 6),
           is_hide_rate             SMALLINT,
           earnings_amount          DECIMAL(20, 6),
           client_check_stub_detail VARCHAR(15),
           ideor                    BIGINT,
           idcost_group             BIGINT,
           pay_card_gross_tk1_val   VARCHAR(20),
           is_negative_adjustment   SMALLINT
        )

      CREATE INDEX IX_tWorkingt
        ON #tWorkingt(idPay_card_gross, prev_work_end_date, work_start_date, work_end_date, union_number, work_state, earnings_description)

      CREATE TABLE #working_table
        (
           IDTable                  INT,
           IdConsecutive_Sets       INT,
           IdConsecutive_SubSet     INT,
           IdConsecutive_Group_calc INT,
           prev_work_end_date       DATE,
           work_start_date          DATE,
		   isExempt					BIT
        )

      CREATE TABLE #tWorkingCons
        (
           idConsecutive_group      BIGINT,
           idpay_sheet              BIGINT,
           idpay_card_gross         BIGINT,
           work_start_date          DATE,
           work_end_date            DATE,
           union_number             VARCHAR(50),
           work_state               VARCHAR(20),
           sort_order               SMALLINT,
           earnings_description     VARCHAR(128),
           tk1_name                 VARCHAR(50),
           tk1_val                  VARCHAR(60),
           units                    DECIMAL(18, 2),
           pen_units                DECIMAL(18, 2),
           rate                     DECIMAL(20, 6),
           is_hide_rate             SMALLINT,
           earnings_amount          DECIMAL(20, 6),
           client_check_stub_detail VARCHAR(15),
           ideor                    BIGINT,
           idcost_group             BIGINT,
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

      CREATE INDEX IX_tWorkingCons
        ON #tWorkingCons(idPay_card_gross, work_start_date, work_end_date, union_number, work_state, earnings_description)

      -- We need this here because when running report, crystal does a database verify
      -- with all NULL parameters and it takes a long time if this code isn't here
      IF @pid_paysheet IS NULL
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
            FROM   #tWorking;

            RETURN
        END;

      INSERT INTO #tWorking
                  (idpay_sheet,
                   idpay_card_gross,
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
                   ideor,
                   idcost_group,
                   pay_card_gross_tk1_val,
                   is_negative_adjustment)
      SELECT     DISTINCT
                 pc_pay_card_gross.idpay_sheet,
                 pc_pay_card_gross.idpay_card_gross,
                 pc_pay_card_gross.work_start_date,
                 pc_pay_card_gross.work_end_date,
                 union_id AS union_number,
                 location.loc_code as work_state,
                 pr_pay_type.sort_order,
                 concat(RTRIM(pc_pay_card_gross.occ_description), '-', pr_pay_type.description) AS earnings_description,
                 --	(CASE WHEN su_tracking_key_set.TK1_name IS NULL OR su_tracking_key_set.TK1_name='' THEN '' ELSE su_tracking_key_set.TK1_name END) AS TK1_name,
                 '' AS tk1_name,
                 --	cc_cost_group_detail.description as tk1_val,
                 '' AS tk1_val,
                 pc_pay_card_gross.pay_units AS units,
                 pc_pay_card_gross.pension_hours AS pen_units,
                 -- 	pc_pay_card_gross.calc_rate AS rate,
                 (CASE
                    WHEN pc_pay_card_gross.scale = 1 THEN
                      pc_pay_card_gross.calc_rate
                    ELSE
                      (pc_pay_card_gross.calc_rate * pc_pay_card_gross.scale)
                  END) AS rate,
                 pc_pay_card_gross.is_hide_rate,
                 pc_pay_card_gross.pay_amount AS earnings_amount,
                 cl_client.check_stub_detail AS client_check_stub_detail,
                 pr_invoice_group.ideor,
                 cl_client.idcost_group,
                 pc_pay_card_gross.tk1_val AS pay_card_gross_tk1_val,
                 pc_pay_card.is_negative_adjustment
      FROM       pc_pay_card_gross
      INNER JOIN pc_pay_card ON pc_pay_card.idPay_Card = pc_pay_card_gross.idPay_card
                                AND pc_pay_card.Deleted = 0
                                AND pc_pay_card_gross.Deleted = 0
      INNER JOIN pa_batch ON pa_batch.idbatch = pc_pay_card.idbatch
                             AND pa_batch.deleted = 0
      INNER JOIN pr_invoice ON pr_invoice.idinvoice = pa_batch.idinvoice
                               AND pr_invoice.deleted = 0
      INNER JOIN pr_invoice_group ON pr_invoice_group.idinvoice_group = pr_invoice.idinvoice_group
                                     AND pr_invoice_group.deleted = 0
      INNER JOIN cl_client ON cl_client.idclient = pr_invoice_group.idclient
                              AND cl_client.Deleted = 0
      INNER JOIN pr_pay_type ON pc_pay_card_gross.idpay_type = pr_pay_type.idpay_type
                                AND pr_pay_type.deleted = 0
      LEFT JOIN  su_tracking_key_set ON su_tracking_key_set.idTracking_key_set = cl_client.idTracking_key_set
                                        AND su_tracking_key_set.Deleted = 0
      -- Added by Patil to fix separate check issue		
      LEFT JOIN  tc_expense expense ON expense.idTimecard_header = pc_pay_card_gross.idTimecard_header
                                       AND expense.deleted = 0
                                       AND expense.idExpense_Definition IS NOT NULL
      LEFT JOIN  as_expense_definition edef ON edef.am_pay_code = pc_pay_card_gross.am_pay_code
                                               AND expense.idExpense_Definition = edef.idExpense_Definition
                                               AND edef.deleted = 0
                                               AND pc_pay_card_gross.idTimecard_expense IS NOT NULL
	  LEFT JOIN su_location location ON pc_pay_card_gross.idLocation = location.idLocation
      -- left JOIN cc_cost_group_detail
      -- 	ON cc_cost_group_detail.idcost_group = cl_client.idcost_group
      -- left JOIN cc_cost_code
      -- 	ON cc_cost_code.idcost_code = cc_cost_group_detail.idcost_code
      -- 	AND cc_cost_code.idEor = pr_invoice_group.ideor
      -- 	AND ISNULL(cc_cost_code.tk1_val,'') = ISNULL(pc_pay_card_gross.tk1_val,'')
      -- left JOIN cc_cat_type
      -- 	ON cc_cat_type.idcat_type = cc_cost_group_detail.idcat_type
      -- 	AND cc_cat_type.ideor = pr_invoice_group.idEor
      WHERE      (@pid_paysheet IS NULL
                   OR @pid_paysheet = pc_pay_card_gross.idpay_sheet)
                 AND (@pvoid_status IS NULL
                       OR @pvoid_status = isnull(pc_pay_card.is_void_check, 0))
                 AND (@pseparate_expense_check_flag IS NULL
                       OR (@pseparate_expense_check_flag = 1
                           AND (edef.is_allow_pay_sep_check = 1
                                AND pc_pay_card_gross.is_taxable = 0))
                       OR (@pseparate_expense_check_flag = 0
                           AND NOT (edef.is_allow_pay_sep_check = 1
                                    AND pc_pay_card_gross.is_taxable = 0))
                       OR (edef.is_allow_pay_sep_check IS NULL
                           AND @pseparate_expense_check_flag = 0));

      IF EXISTS (SELECT 1
                 FROM   #tWorking
                 WHERE  client_check_stub_detail = 'dailycc')
        BEGIN
            UPDATE #tWorking
            SET    tk1_name = 'Event',
                   tk1_val = cc_cost_group_detail.description
            FROM   #tWorking
                   INNER JOIN cc_cost_code ON cc_cost_code.idEor = #tWorking.ideor
                                              AND isnull(cc_cost_code.tk1_val, '') = isnull(#tWorking.pay_card_gross_tk1_val, '')
                                              AND cc_cost_code.Deleted = 0
                   INNER JOIN cc_cost_group ON cc_cost_group.idEor = #tWorking.idEor
                                               AND cc_cost_group.idcost_group = #tWorking.idcost_group
                                               AND cc_cost_group.acct_type = cc_cost_code.acct_type
                                               AND cc_cost_group.Deleted = 0
                   INNER JOIN cc_cat_type ON cc_cat_type.idEor = #tWorking.idEor
                                             AND cc_cat_type.Deleted = 0
                   INNER JOIN cc_cost_group_detail ON cc_cost_group_detail.idcost_group = cc_cost_group.idcost_group
                                                      AND cc_cost_group_detail.idcost_code = cc_cost_code.idcost_code
                                                      AND cc_cost_group_detail.idcat_type = cc_cat_type.idcat_type
                                                      AND cc_cost_group_detail.Deleted = 0
        END

      INSERT INTO #tWorkingt
      SELECT NULL,
             lag(work_end_date)
               OVER(
                 Partition BY Union_number, work_state, earnings_description, rate, is_negative_adjustment
                 ORDER BY work_start_date, work_end_date, idpay_card_gross) prev_work_end_date,
             *
      FROM   #tWorking
      ORDER  BY
        work_start_date,
        work_end_date

      INSERT INTO #working_table
      SELECT idTable,
             idConsecutive_group,
             row_number()
               OVER(
                 Partition BY idConsecutive_group
                 ORDER BY work_start_date),
             idConsecutive_group,
             prev_work_end_date,
             work_start_date,
             1 AS isExempt
      FROM   (SELECT dense_rank()
                       OVER(
                         ORDER BY Union_number, work_state, earnings_description, rate, is_negative_adjustment) AS idConsecutive_group,
                     idtable,
                     prev_work_end_date,
                     idpay_sheet,
                     idpay_card_gross,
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
                     ideor,
                     idcost_group,
                     pay_card_gross_tk1_val
              FROM   #tWorkingt) AS temp1

      EXEC rp_consecutive_day_grouping

      UPDATE #tWorkingt
      SET    idConsecutive_Group = #working_table.IdConsecutive_Group_calc
      FROM   #tWorkingt
             JOIN #working_table ON #tWorkingt.idtable = #working_table.idtable

      ----------------------------------------------------------
      INSERT INTO #tWorkingCons
                  (idConsecutive_group,
                   idpay_sheet,
                   idpay_card_gross,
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
                   ideor,
                   idcost_group,
                   pay_card_gross_tk1_val)
      SELECT idConsecutive_group,
             idpay_sheet,
             idpay_card_gross,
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
             ideor,
             idcost_group,
             pay_card_gross_tk1_val
      FROM   #tWorkingt --, (SELECT @SWGV_n=0) r*/
      ORDER  BY
        /*CONCAT(union_number, work_state, earnings_description),
        is_hide_rate,
        idPay_Card_gross,*/
        work_start_date,
        work_end_date;

      INSERT INTO #tWorkingCons
                  (is_accrual,
                   accrual_order)
      SELECT 1,
             1
      UNION ALL
      SELECT 1,
             2;

      INSERT INTO #tWorkingCons
                  (is_accrual,
                   pay_date,
                   accrual_order)
      SELECT 1,
             pay_date,
             3
      FROM   ps_pay_sheet
      WHERE  idpay_sheet = @pid_paysheet

      CREATE TABLE #tResults
        (
           id                   INT IDENTITY,
           work_start_date      DATE,
           work_end_date        DATE,
           union_number         VARCHAR(50),
           work_state           VARCHAR(20),
           sort_order           SMALLINT,
           earnings_description VARCHAR(128),
           tk1_name             VARCHAR(50),
           tk1_val              VARCHAR(60),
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

      INSERT INTO #tResults
      SELECT MIN(work_start_date) AS work_start_date,
             MAX(work_end_date) AS work_end_date,
             union_number,
             work_state,
             sort_order,
             earnings_description,
             MAX(tk1_name) AS tk1_name,
             MAX(tk1_val) AS tk1_val,
             SUM(units) AS units,
             SUM(pen_units) AS pen_units,
             MAX(rate) AS rate,
             is_hide_rate,
             SUM(earnings_amount) AS earnings_amount,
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
      FROM   #tWorkingCons
      GROUP  BY
        union_number,
        work_state,
        sort_order,
        earnings_description,
        is_hide_rate,
        idConsecutive_group,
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
        work_start_date /*, idConsecutive_group*/,
        is_hide_rate,
        sort_order

      SET @SWGV_check_page = (CASE
                                WHEN @pcheck_page IS NULL
                                      OR @pcheck_page < 1 THEN
                                  1
                                ELSE
                                  @pcheck_page
                              END);
      SET @SWGV_return_rows = (CASE
                                 WHEN @preturn_rows IS NULL THEN
                                   1000
                                 ELSE
                                   @preturn_rows
                               END);
      SET @SWGV_offset = ((@SWGV_check_page - 1) * @SWGV_return_rows);
      SET @SWGV_sql = concat('Select * From #tResults Order By id OFFSET ', @SWGV_offset, ' ROWS FETCH NEXT ', @SWGV_return_rows, ' ROWS ONLY');

      --Print(@SWGV_sql)
      EXEC sp_executesql
        @statement=@SWGV_sql

      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables
      IF OBJECT_ID('tempdb..#tAccrual') IS NOT NULL
        DROP TABLE #tAccrual

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tWorking

      IF OBJECT_ID('tempdb..#tWorkingt') IS NOT NULL
        DROP TABLE #tWorkingt

      IF OBJECT_ID('tempdb..#working_table') IS NOT NULL
        DROP TABLE #working_table

      IF OBJECT_ID('tempdb..#tWorkingCons') IS NOT NULL
        DROP TABLE #tWorkingCons
  ----------------------------------------------------------------------------------------------------
  END



GO
GRANT EXECUTE ON  [dbo].[rp_print_pr_checks_earnings_BMP] TO [db_executor]
GO
