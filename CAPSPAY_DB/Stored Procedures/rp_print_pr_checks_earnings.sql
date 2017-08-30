SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[rp_print_pr_checks_earnings] @P_Pay_Sheet_Id              BIGINT,
                                                         @P_Is_Separate_Expense_Check BIT,
                                                         @P_Void_Status               INT,
                                                         @P_Return_Rows               BIGINT,
                                                         @P_Check_Page                BIGINT
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

  BEGIN
      DECLARE @V_Check_Page BIGINT
      DECLARE @V_Return_Rows BIGINT
      DECLARE @V_Offset BIGINT
      DECLARE @V_Sql VARCHAR(8000)

      ----------------------------------------------------------------------------------------------------
      -- Temp tables      
      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking

      IF OBJECT_ID('tempdb..#tAccrual') IS NOT NULL
        DROP TABLE #taccrual

      IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines

      ----------------------------------------------------------------------------------------------------
      SELECT *
      INTO   #tmp_gross_lines
      FROM   (
             --Gross
             SELECT          tcg.timecard_gross_id,
                             tch.batch_id,
                             tcg.pay_type_id,
                             loc.location_id,
                             tch.timecard_header_id,
                             tcg.is_expense,
                             tcg.is_taxable,
                             un.union_id,
                             sched_occ.[description] AS occ_desc,
                             ISNULL(tcg.work_start_date, tcd.g_date) AS Work_Start_Date,
                             ISNULL(tcg.work_end_date, tcd.g_date) AS Work_End_Date,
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
                                                                  --   AND occ.is_deleted = 0
             INNER JOIN      CapsPay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                    AND sched_occ.is_deleted = 0
             INNER JOIN      CapsPay.Ax_Union_Local un ( NOLOCK ) ON un.union_local_id = ISNULL(tcg.union_local_id, tch.union_local_id)
                                                                     AND un.is_deleted = 0
             INNER JOIN      Capspay.Cl_Project_Location proj_loc (NOLOCK) ON proj_loc.project_location_id = COALESCE(tcg.project_location_id, tcd.project_location_id, tch.project_location_id)
                                                                              AND proj_loc.is_deleted = 0
             INNER JOIN      Capspay.Su_Location loc (NOLOCK) ON loc.location_id = COALESCE(proj_loc.location_id, tcd.location_id)
                                                                 AND loc.is_deleted = 0
             LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Tk tch_tk ( NOLOCK ) ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                                AND tch_tk.is_deleted = 0
             WHERE           tch.is_deleted = 0
                             AND tch.pay_sheet_id = @P_Pay_Sheet_Id
             UNION ALL
             SELECT          tcg.timecard_gross_id,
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
                                                                     --AND occ.is_deleted = 0
             INNER JOIN      CapsPay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                    AND sched_occ.is_deleted = 0
             INNER JOIN      CapsPay.Ax_Union_Local un ( NOLOCK ) ON un.union_local_id = ISNULL(tcg.union_local_id, tch.union_local_id)
                                                                     AND un.is_deleted = 0
             INNER JOIN      Capspay.Cl_Project_Location proj_loc (NOLOCK) ON proj_loc.project_location_id = ISNULL(tcg.project_location_id, tch.project_location_id)
                                                                              AND proj_loc.is_deleted = 0
             INNER JOIN      Capspay.Su_Location loc (NOLOCK) ON loc.location_id = proj_loc.location_id
                                                                 AND loc.is_deleted = 0
             LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Tk tch_tk ( NOLOCK ) ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                                AND tch_tk.is_deleted = 0
             WHERE           tch.is_deleted = 0
                             AND tcg.timecard_day_id IS NULL
                             AND tch.pay_sheet_id = @P_Pay_Sheet_Id
             --Expenses
             UNION ALL
             SELECT          NULL AS timecard_gross_id,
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
                             IIF(tce.is_fringeable = 1, IIF(tce.expense_quantity = 0, 1.0, tce.expense_quantity), 0) AS pension_hours,
                             scale AS scale,
                             tch.pay_sheet_id,
                             0 AS is_hide_rate
             FROM            CapsPay.Tc_Timecard_Header tch ( NOLOCK )
             INNER JOIN      CapsPay.Tc_Expense tce ( NOLOCK ) ON tce.timecard_header_id = tch.timecard_header_id
                                                                  AND tce.is_deleted = 0
             INNER JOIN      CapsPay.Cl_Project_Location proj_loc ( NOLOCK ) ON proj_loc.project_location_id = ISNULL(tce.project_location_id, tch.project_location_id)
                                                                                AND proj_loc.is_deleted = 0
             INNER JOIN      CapsPay.Su_Location loc ( NOLOCK ) ON loc.location_id = COALESCE(tce.location_id, proj_loc.location_id, tch.location_id)
                                                                   AND loc.is_deleted = 0
             INNER JOIN      CapsPay.Em_Occupation occ ( NOLOCK ) ON occ.occupation_id = tch.occupation_id
             INNER JOIN      CapsPay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                    AND sched_occ.is_deleted = 0
             INNER JOIN      CapsPay.Ax_Union_Local un ( NOLOCK ) ON un.union_local_id = tch.union_local_id
                                                                     AND un.is_deleted = 0
             LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Tk tch_tk ( NOLOCK ) ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                                AND tch_tk.is_deleted = 0
             WHERE           tch.is_deleted = 0
                             AND tch.pay_sheet_id = @P_Pay_Sheet_Id
                             AND ISNULL(tch.timecard_type_id, 0) != 5
              --Other Pay
              UNION ALL
              SELECT          NULL AS timecard_gross_id,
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
                              IIF(tco.is_fringeable = 1, IIF(tco.other_pay_quantity = 0, 1.0, tco.other_pay_quantity), 0) AS pension_hours,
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
                                                                                 AND proj_loc.is_deleted = 0
              INNER JOIN      CapsPay.Su_Location loc ( NOLOCK ) ON loc.location_id = proj_loc.location_id
                                                                    AND loc.is_deleted = 0
              INNER JOIN      CapsPay.Ax_Union_Local un ( NOLOCK ) ON un.union_local_id = tch.union_local_id
                                                                      AND un.is_deleted = 0
              LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Tk tch_tk ( NOLOCK ) ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                                 AND tch_tk.is_deleted = 0
              WHERE           tch.is_deleted = 0
                              AND tch.pay_sheet_id = @P_Pay_Sheet_Id
                              AND ISNULL(tch.timecard_type_id, 0) != 5) AS a;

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
           earnings_description     VARCHAR(100),
           tk1_name                 VARCHAR(50),
           tk1_val                  VARCHAR(50),
           units                    DECIMAL(18, 2),
           pen_units                DECIMAL(18, 2),
           rate                     DECIMAL(18, 6),
           earnings_amount          DECIMAL(18, 2),
           client_check_stub_detail VARCHAR(15),
           eor_id                   BIGINT,
           cost_group_id            BIGINT,
           pay_card_gross_tk1_val   VARCHAR(20),
           is_hide_rate             TINYINT DEFAULT '0',
           is_accrual               TINYINT DEFAULT '0',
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

      CREATE TABLE #taccrual
        (
           table_id            INT IDENTITY,
           employee_accrual_id BIGINT,
           work_state          VARCHAR(50),
           city                VARCHAR(100),
           hours               DECIMAL(8, 2),
           row_num             INT
        )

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
                   earnings_amount,
                   is_hide_rate
            FROM   #tworking

            RETURN
        END

      INSERT INTO #tworking
                  (pay_sheet_id,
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
                   earnings_amount,
                   client_check_stub_detail,
                   eor_id,
                   cost_group_id,
                   pay_card_gross_tk1_val,
                   is_hide_rate)
      SELECT     Tcg.pay_sheet_id,
                 Tcg.timecard_gross_id,
                 Tcg.work_start_date,
                 Tcg.work_end_date,
                 union_id AS Union_number,
                 Loc.loc_code AS Work_state,
                 CONCAT(RTRIM(Tcg.occ_desc), '-', Pt.description) AS Earnings_description,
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
                 Tcg.pay_amount AS Earnings_amount,
                 Cl.check_stub_detail AS Client_check_stub_detail,
                 Ig.eor_id,
                 Cl.cost_group_id,
                 Tcg.tk1_val AS Pay_card_gross_tk1_val,
                 Tcg.is_hide_rate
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
      LEFT JOIN  Capspay.Su_Location loc ON Tcg.location_id = Loc.location_id
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tcg.timecard_header_id
      WHERE      (@P_Pay_Sheet_Id = Tcg.pay_sheet_id)
                 AND (@P_Void_Status IS NULL
                       OR @P_Void_Status = ISNULL(Tcha.is_void_check, 0))
                 AND (@P_Is_Separate_Expense_Check IS NULL
                       OR (@P_Is_Separate_Expense_Check = 1
                           AND (Tcg.is_expense = 1
                                AND Tcg.is_taxable = 0))
                       OR (@P_Is_Separate_Expense_Check = 0
                           AND NOT (Tcg.is_expense = 1
                                    AND Tcg.is_taxable = 0)))

      IF EXISTS(SELECT 1
                FROM   #tworking
                WHERE  client_check_stub_detail = 'dailycc')
        UPDATE #tworking
        SET    tk1_name = 'Event',
               tk1_val = Cost_group_detail.description
        FROM   #tworking
               INNER JOIN Capspay.Cc_Cost_Code cost_code ON Cost_code.eor_id = #tworking.eor_id
                                                            AND ISNULL(Cost_code.tk1_val, '') = ISNULL(#tworking.pay_card_gross_tk1_val, '')
                                                            AND Cost_code.is_deleted = 0
               INNER JOIN Capspay.Cc_Cost_Group cost_group ON Cost_group.eor_id = #tworking.eor_id
                                                              AND Cost_group.cost_group_id = #tworking.cost_group_id
                                                              AND Cost_group.acct_type = Cost_code.acct_type
                                                              AND Cost_group.is_deleted = 0
               INNER JOIN Capspay.Cc_Cat_Type cat_type ON Cat_type.eor_id = #tworking.eor_id
                                                          AND Cat_type.is_deleted = 0
               INNER JOIN Capspay.Cc_Cost_Group_Detail cost_group_detail ON Cost_group_detail.cost_group_id = Cost_group.cost_group_id
                                                                            AND Cost_group_detail.cost_code_id = Cost_code.cost_code_id
                                                                            AND Cost_group_detail.cat_type_id = Cat_type.cat_type_id
                                                                            AND Cost_group_detail.is_deleted = 0

       INSERT INTO #taccrual
                  (Employee_accrual_id,
                   Work_state,
                   City,
                   Hours)
      SELECT     Stapd.Employee_Accrual_Id,
                 Stapd.Work_state,
                 Stapd.City,
                 Stapd.prev_year_sick_time_available + Stapd.Total_sick_time_availble - Stapd.Total_sick_time_taken AS Hours
      FROM       Capspay.Sick_Time_Accrual_Processed_Data stapd
      INNER JOIN (SELECT     Sheet.Eor_employee_id,
                             Ig.Client_id,
                             Work_state,
                             City,
                             MAX(Stapd.Employee_Accrual_Id) AS Employee_Accrual_Id
                  FROM       Capspay.Sick_Time_Accrual_Processed_Data stapd
                  INNER JOIN Capspay.Ps_pay_sheet sheet ON Sheet.Eor_employee_id = Stapd.Eor_employee_id
                  INNER JOIN Capspay.Pr_invoice_group ig ON Ig.Invoice_group_id = Sheet.Invoice_group_id
                                                            AND Ig.Client_id = Stapd.Client_id
                  WHERE      Sheet.Is_deleted = 0
                             AND Ig.Is_deleted = 0
                             AND Sheet.Pay_sheet_id = @P_Pay_Sheet_Id                             
							 AND stapd.Work_State IN (SELECT DISTINCT SUBSTRING(Work_state, 0, 3) FROM #tworking)
                  GROUP      BY
                   Sheet.Eor_employee_id,
                   Ig.Client_id,
				   Work_state,
                   City) t1 ON t1.Employee_Accrual_Id = Stapd.Employee_Accrual_Id AND Stapd.Is_eligible = 1;

      UPDATE #taccrual
      SET    row_num = IIF((table_id % 3) != 0, table_id % 3, 3);

      IF EXISTS(SELECT 1
                FROM   #taccrual)
        BEGIN
            INSERT INTO #tworking
                        (is_accrual)
            SELECT 1
            UNION ALL
            SELECT 1;

            INSERT INTO #tworking
                        (is_accrual,
                         pay_date)
            SELECT 1,
                   pay_date
            FROM   Capspay.Ps_Pay_Sheet
            WHERE  pay_sheet_id = @P_Pay_Sheet_Id
        END

      INSERT INTO #tworking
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
      WHERE           A1.row_num = 1;

      SET @V_Check_Page = CASE
                            WHEN @P_Check_Page IS NULL
                                  OR @P_Check_Page < 1 THEN
                              1
                            ELSE
                              @P_Check_Page
                          END
      SET @V_Return_Rows = CASE
                             WHEN @P_Return_Rows IS NULL THEN
                               1000
                             ELSE
                               @P_Return_Rows
                           END
      SET @V_Offset = (@V_Check_Page - 1) * @V_Return_Rows;

   	UPDATE #tworking
   	SET    work_state1 = (SELECT work_state1
   						  FROM   #tworking
   						  WHERE  work_state1 IS NOT NULL),
   		   work_state2 = (SELECT work_state2
   						  FROM   #tworking
   						  WHERE  work_state2 IS NOT NULL),
   		   work_state3 = (SELECT work_state3
   						  FROM   #tworking
   						  WHERE  work_state3 IS NOT NULL)
   	WHERE  pay_date IS NOT NULL
   
   	UPDATE #tworking
   	SET    work_state1 = NULL
   	WHERE  work_state1 NOT IN ('AZ', 'CA', 'CA-LAC', 'CA-SF',
   							   'Chicago', 'CT', 'MA', 'MN',
   							   'St', 'Paul', 'MN', 'OR',
   							   'Seattle', 'WA') 
   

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
             earnings_amount,
             is_hide_rate,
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
      FROM   #tworking
      ORDER  BY
        is_accrual,
        work_start_date,
        timecard_gross_id
	 OFFSET  @V_Offset Rows  FETCH Next  @V_Return_Rows Rows Only
      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables    
      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking

      IF OBJECT_ID('tempdb..#tAccrual') IS NOT NULL
        DROP TABLE #taccrual

      IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines
  ----------------------------------------------------------------------------------------------------
  END

GO 
