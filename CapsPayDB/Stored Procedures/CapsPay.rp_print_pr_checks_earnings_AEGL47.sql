CREATE PROCEDURE [CapsPay].[rp_print_pr_checks_earnings_aegl47] @P_Pay_Sheet_Id              BIGINT,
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
      DECLARE @V_Sql NVARCHAR(4000);

      ----------------------------------------------------------------------------------------------------
      -- Temp tables      
      IF OBJECT_ID('tempdb..#tworking1') IS NOT NULL
        DROP TABLE #tworking1

      IF OBJECT_ID('tempdb..#tAccrual') IS NOT NULL
        DROP TABLE #taccrual

      IF OBJECT_ID('tempdb..#tAccrual2') IS NOT NULL
        DROP TABLE #taccrual2

      IF OBJECT_ID('tempdb..#tAccrual3') IS NOT NULL
        DROP TABLE #taccrual3

      IF OBJECT_ID('tempdb..#tmp_gross_lines1') IS NOT NULL
        DROP TABLE #tmp_gross_lines1

      IF OBJECT_ID('tempdb..#accrued_hours') IS NOT NULL
        DROP TABLE #accrued_hours

      ----------------------------------------------------------------------------------------------------
      SELECT *
      INTO   #tmp_gross_lines1
      FROM   (
             --Gross
             SELECT          Tcg.timecard_gross_id,
                             Tch.batch_id,
                             Tcg.pay_type_id,
                             Loc.location_id,
                             Proj_loc.project_location_id,
                             Tch.timecard_header_id,
                             Tcg.is_expense,
                             Tcg.is_taxable,
                             Un.union_id,
                             Sched_occ.[description] AS Occ_desc,
                             ISNULL(Tcg.work_start_date, Tcd.g_date) AS Work_start_date,
                             ISNULL(Tcg.work_end_date, Tcd.g_date) AS Work_end_date,
                             Tcg.work_state,
                             COALESCE(Tcg.tk1_val, Tcd.tk1_val, Tch_tk.tk1_val) AS Tk1_val,
                             Tcg.g_calc_pay_rate AS Calc_rate,
                             Tcg.g_hours AS Pay_units,
                             Tcg.g_gross AS Pay_amount,
                             Tcg.g_pension_hours AS Pension_hours,
                             Tcg.scale,
                             Tch.pay_sheet_id,
                             Tcg.is_hide_rate
             FROM            Capspay.Tc_Timecard_Header tch ( NOLOCK )
             INNER JOIN      Capspay.Tc_Timecard_Day tcd ON Tcd.timecard_header_id = Tch.timecard_header_id
                                                            AND Tcd.is_deleted = 0
             INNER JOIN      Capspay.Tc_Timecard_Gross tcg ( NOLOCK ) ON Tcg.timecard_header_id = Tch.timecard_header_id
                                                                         AND Tcd.timecard_day_id = Tcg.timecard_day_id
                                                                         AND Tcg.is_deleted = 0
             INNER JOIN      Capspay.Em_Occupation occ ( NOLOCK ) ON Occ.occupation_id = COALESCE(Tcg.occupation_id, Tcd.occupation_id, Tch.occupation_id)
             --   AND occ.is_deleted = 0
             INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                                    AND Sched_occ.is_deleted = 0
             INNER JOIN      Capspay.Ax_Union_Local un ( NOLOCK ) ON Un.union_local_id = ISNULL(Tcg.union_local_id, Tch.union_local_id)
                                                                     AND Un.is_deleted = 0
             INNER JOIN      Capspay.Cl_Project_Location proj_loc (NOLOCK) ON Proj_loc.project_location_id = COALESCE(Tcg.project_location_id, Tcd.project_location_id, Tch.project_location_id)
             INNER JOIN      Capspay.Su_Location loc (NOLOCK) ON Loc.location_id = COALESCE(Proj_loc.location_id, Tcd.location_id)
                                                                 AND Loc.is_deleted = 0
             LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ( NOLOCK ) ON Tch_tk.timecard_header_id = Tch.timecard_header_id
                                                                                AND Tch_tk.is_deleted = 0
             WHERE           Tch.is_deleted = 0
                             AND Tch.pay_sheet_id = @P_Pay_Sheet_Id
             UNION ALL
             SELECT          Tcg.timecard_gross_id,
                             Tch.batch_id,
                             Tcg.pay_type_id,
                             Loc.location_id,
                             Proj_loc.project_location_id,
                             Tch.timecard_header_id,
                             Tcg.is_expense,
                             Tcg.is_taxable,
                             Un.union_id,
                             Sched_occ.[description] AS Occ_desc,
                             Tcg.work_start_date AS Work_start_date,
                             Tcg.work_end_date AS Work_end_date,
                             Tcg.work_state,
                             COALESCE(Tcg.tk1_val, Tch_tk.tk1_val) AS Tk1_val,
                             Tcg.g_calc_pay_rate AS Calc_rate,
                             Tcg.g_hours AS Pay_units,
                             Tcg.g_gross AS Pay_amount,
                             Tcg.g_pension_hours AS Pension_hours,
                             Tcg.scale,
                             Tch.pay_sheet_id,
                             Tcg.is_hide_rate
             FROM            Capspay.Tc_Timecard_Header tch ( NOLOCK )
             INNER JOIN      Capspay.Tc_Timecard_Gross tcg ( NOLOCK ) ON Tcg.timecard_header_id = Tch.timecard_header_id
                                                                         AND Tcg.is_deleted = 0
             INNER JOIN      Capspay.Em_Occupation occ ( NOLOCK ) ON Occ.occupation_id = COALESCE(Tcg.occupation_id, Tch.occupation_id)
             --AND occ.is_deleted = 0
             INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                                    AND Sched_occ.is_deleted = 0
             INNER JOIN      Capspay.Ax_Union_Local un ( NOLOCK ) ON Un.union_local_id = ISNULL(Tcg.union_local_id, Tch.union_local_id)
                                                                     AND Un.is_deleted = 0
             INNER JOIN      Capspay.Cl_Project_Location proj_loc (NOLOCK) ON Proj_loc.project_location_id = ISNULL(Tcg.project_location_id, Tch.project_location_id)
             INNER JOIN      Capspay.Su_Location loc (NOLOCK) ON Loc.location_id = Proj_loc.location_id
                                                                 AND Loc.is_deleted = 0
             LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ( NOLOCK ) ON Tch_tk.timecard_header_id = Tch.timecard_header_id
                                                                                AND Tch_tk.is_deleted = 0
             WHERE           Tch.is_deleted = 0
                             AND Tcg.timecard_day_id IS NULL
                             AND Tch.pay_sheet_id = @P_Pay_Sheet_Id
             --Expenses
             UNION ALL
             SELECT          NULL AS Timecard_gross_id,
                             Tch.batch_id,
                             Tce.pay_type_id,
                             Loc.location_id,
                             Proj_loc.project_location_id,
                             Tch.timecard_header_id,
                             Tce.is_expense,
                             Tce.is_taxable,
                             Un.union_id,
                             Sched_occ.[description] AS Occ_desc,
                             Tce.expense_date AS Work_start_date,
                             Tce.expense_date AS Work_end_date,
                             Loc.loc_state AS Work_state,
                             COALESCE(Tce.tk1_val, Tch_tk.tk1_val) AS Tk1_val,
                             Tce.expense_rate AS Calc_rate,
                             Tce.expense_quantity AS Pay_units,
                             Tce.expense_amount AS Pay_amount,
                             IIF(Tce.is_fringeable = 1, IIF(Tce.expense_quantity = 0, 1.0, Tce.expense_quantity), 0) AS Pension_hours,
                             scale AS Scale,
                             Tch.pay_sheet_id,
                             0 AS Is_hide_rate
             FROM            Capspay.Tc_Timecard_Header tch ( NOLOCK )
             INNER JOIN      Capspay.Tc_Expense tce ( NOLOCK ) ON Tce.timecard_header_id = Tch.timecard_header_id
                                                                  AND Tce.is_deleted = 0
             INNER JOIN      Capspay.Cl_Project_Location proj_loc ( NOLOCK ) ON Proj_loc.project_location_id = ISNULL(Tce.project_location_id, Tch.project_location_id)
             INNER JOIN      Capspay.Su_Location loc ( NOLOCK ) ON Loc.location_id = COALESCE(Tce.location_id, Proj_loc.location_id, Tch.location_id)
                                                                   AND Loc.is_deleted = 0
             INNER JOIN      Capspay.Em_Occupation occ ( NOLOCK ) ON Occ.occupation_id = Tch.occupation_id
             INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                                    AND Sched_occ.is_deleted = 0
             INNER JOIN      Capspay.Ax_Union_Local un ( NOLOCK ) ON Un.union_local_id = Tch.union_local_id
                                                                     AND Un.is_deleted = 0
             LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ( NOLOCK ) ON Tch_tk.timecard_header_id = Tch.timecard_header_id
                                                                                AND Tch_tk.is_deleted = 0
             WHERE           Tch.is_deleted = 0
                             AND Tch.pay_sheet_id = @P_Pay_Sheet_Id
                             AND ISNULL(Tch.timecard_type_id, 0) != 5
              --Other Pay
              UNION ALL
              SELECT          NULL AS Timecard_gross_id,
                              Tch.batch_id,
                              Tco.pay_type_id,
                              Loc.location_id,
                              Proj_loc.project_location_id,
                              Tch.timecard_header_id,
                              Tco.is_expense,
                              Tco.is_taxable,
                              Un.union_id,
                              Sched_occ.[description] AS Occ_desc,
                              Tco.other_pay_date AS Work_start_date,
                              Tco.other_pay_date AS Work_end_date,
                              Loc.loc_state AS Work_state,
                              COALESCE(Tco.tk1_val, Tch_tk.tk1_val) AS Tk1_val,
                              Tco.other_pay_rate AS Calc_rate,
                              Tco.other_pay_quantity AS Pay_units,
                              Tco.other_pay_total_gross AS Pay_amount,
                              IIF(Tco.is_fringeable = 1, IIF(Tco.other_pay_quantity = 0, 1.0, Tco.other_pay_quantity), 0) AS Pension_hours,
                              scale AS Scale,
                              Tch.pay_sheet_id,
                              0 AS Is_hide_rate
              FROM            Capspay.Tc_Timecard_Header tch ( NOLOCK )
              INNER JOIN      Capspay.Tc_Other_Pay tco ( NOLOCK ) ON Tco.timecard_header_id = Tch.timecard_header_id
                                                                     AND Tco.is_deleted = 0
              INNER JOIN      Capspay.Em_Occupation occ ( NOLOCK ) ON Occ.occupation_id = Tch.occupation_id
              INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                                     AND Sched_occ.is_deleted = 0
              INNER JOIN      Capspay.Cl_Project_Location proj_loc ( NOLOCK ) ON Proj_loc.project_location_id = Tch.project_location_id
              INNER JOIN      Capspay.Su_Location loc ( NOLOCK ) ON Loc.location_id = Proj_loc.location_id
                                                                    AND Loc.is_deleted = 0
              INNER JOIN      Capspay.Ax_Union_Local un ( NOLOCK ) ON Un.union_local_id = Tch.union_local_id
                                                                      AND Un.is_deleted = 0
              LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ( NOLOCK ) ON Tch_tk.timecard_header_id = Tch.timecard_header_id
                                                                                 AND Tch_tk.is_deleted = 0
              WHERE           Tch.is_deleted = 0
                              AND Tch.pay_sheet_id = @P_Pay_Sheet_Id
                              AND ISNULL(Tch.timecard_type_id, 0) != 5) AS A;

      CREATE INDEX Ix_#tmp_gross_lines1_batch_id
        ON #tmp_gross_lines1(batch_id)

      CREATE INDEX Ix_#tmp_gross_lines1_pay_type_id
        ON #tmp_gross_lines1(pay_type_id)

      CREATE INDEX Ix_#tmp_gross_lines1_location_id
        ON #tmp_gross_lines1(location_id)

      CREATE INDEX Ix_#tmp_gross_lines1_timecard_header_id
        ON #tmp_gross_lines1(timecard_header_id)

      CREATE INDEX Ix_#tmp_gross_lines1_pay_sheet_id
        ON #tmp_gross_lines1(pay_sheet_id)

      CREATE TABLE #tworking1
        (
           pay_sheet_id             BIGINT,
           timecard_gross_id        BIGINT,
           work_start_date          DATE,
           work_end_date            DATE,
           union_number             VARCHAR(50),
           work_state               VARCHAR(20),
           city                     VARCHAR(20),
           earnings_description     VARCHAR(100),
           tk1_name                 VARCHAR(50),
           tk1_val                  VARCHAR(250),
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
           accrued_hours            DECIMAL(8, 2),
           taken_hours              DECIMAL(8, 2)
        )

      CREATE TABLE #taccrual
        (
           table_id            INT IDENTITY,
           employee_accrual_id BIGINT,
           work_state          VARCHAR(50),
           city                VARCHAR(100),
           hours               DECIMAL(8, 2),
           accrued_hours       DECIMAL(8, 2),
           taken_hours         DECIMAL(8, 2),
           row_num             INT
        )

      CREATE TABLE #taccrual2
        (
           employee_accrual_id BIGINT,
           work_state          VARCHAR(50),
           city                VARCHAR(100),
           hours               DECIMAL(8, 2),
           accrued_hours       DECIMAL(8, 2),
           taken_hours         DECIMAL(8, 2),
           rule_id             INT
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
            FROM   #tworking1

            RETURN
        END

      INSERT INTO #tworking1
                  (pay_sheet_id,
                   timecard_gross_id,
                   work_start_date,
                   work_end_date,
                   union_number,
                   work_state,
                   city,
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
                 Tcg.union_id AS Union_number,
                 Loc.loc_code AS Work_state,
                 Szip.city AS City,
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
      FROM       #tmp_gross_lines1 tcg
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
                                            AND Loc.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Project_Location ploc ON Ploc.project_id = Ig.project_id
                                                     AND Ploc.project_location_id = Tcg.project_location_id
                                                     AND Ploc.is_deleted = 0
      LEFT JOIN  Capspay.Sick_Time_City_Zip_Code_Mapping szip ON Szip.state = Ploc.state
                                                                 AND Ploc.zip BETWEEN Szip.zip_from AND Szip.zip_to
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
                FROM   #tworking1
                WHERE  client_check_stub_detail = 'dailycc')
        UPDATE #tworking1
        SET    tk1_name = 'Event',
               tk1_val = Cost_group_detail.description
        FROM   #tworking1
               INNER JOIN Capspay.Cc_Cost_Code cost_code ON Cost_code.eor_id = #tworking1.eor_id
                                                            AND ISNULL(Cost_code.tk1_val, '') = ISNULL(#tworking1.pay_card_gross_tk1_val, '')
                                                            AND Cost_code.is_deleted = 0
               INNER JOIN Capspay.Cc_Cost_Group cost_group ON Cost_group.eor_id = #tworking1.eor_id
                                                              AND Cost_group.cost_group_id = #tworking1.cost_group_id
                                                              AND Cost_group.acct_type = Cost_code.acct_type
                                                              AND Cost_group.is_deleted = 0
               INNER JOIN Capspay.Cc_Cat_Type cat_type ON Cat_type.eor_id = #tworking1.eor_id
                                                          AND Cat_type.is_deleted = 0
               INNER JOIN Capspay.Cc_Cost_Group_Detail cost_group_detail ON Cost_group_detail.cost_group_id = Cost_group.cost_group_id
                                                                            AND Cost_group_detail.cost_code_id = Cost_code.cost_code_id
                                                                            AND Cost_group_detail.cat_type_id = Cat_type.cat_type_id
                                                                            AND Cost_group_detail.is_deleted = 0

      SELECT psph.client_id,
             psph.eor_employee_id,
             psph.rule_id,
             psph.work_state,
             psph.city,
             psph.total_worked_hours,
             psph.total_sick_time_availble,
             psph.total_sick_time_taken,
             psph.prev_year_sick_time_available,
             psph.last_paid_date,
             psph.last_run_date,0 AS is_pool
      INTO   #accrued_hours
      FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data psph
      JOIN   (SELECT isph.client_id,
                     isph.eor_employee_id,
                     isph.rule_id,
                     MAX(isph.processeed_history_id) AS Processeed_History_Id
              FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data isph
              JOIN   (SELECT sph.client_id,
                             sph.eor_employee_id,
                             sph.rule_id,
                             sph.last_paid_date AS Last_Paid_Date,
                             a.last_run_date AS Last_Run_Date
                      FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data sph
                      JOIN   (SELECT sp.client_id,
                                     ps.eor_employee_id,
                                     sp.rule_id,
                                     MAX(sp.last_run_date) AS Last_Run_Date,
                                     MAX(sp.processeed_history_id) AS Processeed_History_Id
                              FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data sp
                              JOIN   CapsPay.Ps_Pay_Sheet ps ON ps.eor_employee_id = sp.eor_employee_id
                                                                AND ps.is_deleted = 0
                              JOIN   Capspay.Cl_Client cl ON cl.client_id = sp.client_id
                                                             AND cl.is_deleted = 0
                              WHERE  ps.pay_sheet_id = @P_Pay_Sheet_Id
                                     AND cl.am_customer_num = 'AEGL47'
                                     AND sp.work_state = 'WA'
                                     AND SP.city = 'SEATTLE'
                                     AND sp.last_paid_date < ps.pay_date
                              GROUP  BY
                               sp.client_id,
                               ps.eor_employee_id,
                               sp.rule_id) AS a ON a.processeed_history_id = sph.processeed_history_id) AS b ON b.client_id = isph.client_id
                                                                                                                AND b.eor_employee_id = isph.eor_employee_id
                                                                                                                AND b.rule_id = isph.rule_id
                                                                                                                AND b.last_paid_date > isph.last_paid_date
              GROUP  BY
               isph.client_id,
               isph.eor_employee_id,
               isph.rule_id) AS c ON c.processeed_history_id = psph.processeed_history_id;


	  INSERT INTO #accrued_hours
      SELECT psph.Client_Sick_Time_Pool_Id,
             psph.eor_employee_id,
             psph.rule_id,
             psph.work_state,
             psph.city,
             psph.total_worked_hours,
             psph.total_sick_time_availble,
             psph.total_sick_time_taken,
             psph.prev_year_sick_time_available,
             psph.last_paid_date,
             psph.last_run_date,1 AS is_pool
      FROM   CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data psph
      JOIN   (SELECT isph.Client_Sick_Time_Pool_Id,
                     isph.eor_employee_id,
                     isph.rule_id,
                     MAX(isph.Pool_Processeed_History_Id) AS Pool_Processeed_History_Id
              FROM   CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data isph
              JOIN   (SELECT sph.Client_Sick_Time_Pool_Id,
                             sph.eor_employee_id,
                             sph.rule_id,
                             sph.last_paid_date AS Last_Paid_Date,
                             a.last_run_date AS Last_Run_Date
                      FROM   CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data sph
                      JOIN   (SELECT sp.Client_Sick_Time_Pool_Id,
                                     ps.eor_employee_id,
                                     sp.rule_id,
                                     MAX(sp.last_run_date) AS Last_Run_Date,
                                     MAX(sp.Pool_Processeed_History_Id) AS Pool_Processeed_History_Id
                              FROM   CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data sp
                              JOIN   CapsPay.Ps_Pay_Sheet ps ON ps.eor_employee_id = sp.eor_employee_id
                                                                AND ps.is_deleted = 0
                              JOIN   Capspay.Cl_Client cl ON cl.Client_Sick_Time_Pool_Id = sp.Client_Sick_Time_Pool_Id
                                                             AND cl.is_deleted = 0
                              WHERE  ps.pay_sheet_id = @P_Pay_Sheet_Id
                                     AND cl.am_customer_num = 'AEGL47'
                                     AND sp.work_state = 'WA'
                                     AND SP.city = 'SEATTLE'
                                     AND sp.last_paid_date < ps.pay_date
                              GROUP  BY
                               sp.Client_Sick_Time_Pool_Id,
                               ps.eor_employee_id,
                               sp.rule_id) AS a ON a.Pool_Processeed_History_Id = sph.Pool_Processeed_History_Id) AS b ON b.Client_Sick_Time_Pool_Id = isph.Client_Sick_Time_Pool_Id
                                                                                                                AND b.eor_employee_id = isph.eor_employee_id
                                                                                                                AND b.rule_id = isph.rule_id
                                                                                                                AND b.last_paid_date > isph.last_paid_date
              GROUP  BY
               isph.Client_Sick_Time_Pool_Id,
               isph.eor_employee_id,
               isph.rule_id) AS c ON c.Pool_Processeed_History_Id = psph.Pool_Processeed_History_Id;

      INSERT INTO #taccrual2
                  (employee_accrual_id,
                   work_state,
                   city,
                   hours,
                   accrued_hours,
                   taken_hours,
                   rule_id)
      SELECT     MAX(Stapd.processeed_history_id) AS Employee_accrual_id,
                 Stapd.work_state,
                 Stapd.city,
                 SUM((IIF(((Stapd.prev_year_sick_time_available
                            + Stapd.total_sick_time_availble) > (CASE
																	WHEN poolclrule.available_balance_cap IS NOT NULL
																		AND poolclrule.available_balance_cap > 0 THEN
																		poolclrule.available_balance_cap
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
                                    WHEN poolclrule.available_balance_cap IS NOT NULL
                                        AND poolclrule.available_balance_cap > 0 THEN
                                        poolclrule.available_balance_cap
                                  WHEN cesr.available_balance_cap IS NOT NULL
                                       AND cesr.available_balance_cap > 0 THEN
                                    cesr.available_balance_cap
                                  WHEN csr.available_balance_cap IS NOT NULL
                                       AND csr.available_balance_cap > 0 THEN
                                    csr.available_balance_cap
                                  ELSE
                                    sick.available_balance_cap
                                END) != 0), (CASE
                                    WHEN poolclrule.available_balance_cap IS NOT NULL
                                        AND poolclrule.available_balance_cap > 0 THEN
                                        poolclrule.available_balance_cap
                                               WHEN cesr.available_balance_cap IS NOT NULL
                                                    AND cesr.available_balance_cap > 0 THEN
                                                 cesr.available_balance_cap
                                               WHEN csr.available_balance_cap IS NOT NULL
                                                    AND csr.available_balance_cap > 0 THEN
                                                 csr.available_balance_cap
                                               ELSE
                                                 sick.available_balance_cap
                                             END) - Stapd.total_sick_time_taken, Stapd.prev_year_sick_time_available
                                                                                 + Stapd.total_sick_time_availble - Stapd.total_sick_time_taken))) AS Hours,
                 SUM(IIF(acc_hours.total_sick_time_availble IS NOT NULL, Stapd.total_sick_time_availble - acc_hours.total_sick_time_availble, Stapd.total_sick_time_availble)) AS accrued_hours,
                 SUM(IIF(acc_hours.total_sick_time_taken IS NOT NULL, Stapd.total_sick_time_taken - acc_hours.total_sick_time_taken, Stapd.total_sick_time_taken)) AS taken_hours,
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
                  INNER JOIN Capspay.Ps_Pay_Sheet sheet ON Sheet.eor_employee_id = Stapd.eor_employee_id
                  INNER JOIN Capspay.Pr_Invoice_Group ig ON Ig.invoice_group_id = Sheet.invoice_group_id
                                                            AND Ig.client_id = Stapd.client_id
                  INNER JOIN Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                                     AND cl.is_deleted = 0
                  WHERE      Sheet.is_deleted = 0
                             AND Ig.is_deleted = 0
                             AND Stapd.is_deleted = 0
                             AND am_customer_num = 'AEGL47'
                             AND Sheet.pay_sheet_id = @P_Pay_Sheet_Id
                             AND Stapd.last_paid_date < Sheet.pay_date
                             AND Sickrule.is_show_on_check_stub = 1
                             AND Stapd.work_state IN (SELECT DISTINCT
                                                             SUBSTRING(work_state, 0, 3)
                                                      FROM   #tworking1)
                             AND Stapd.work_state = 'WA'
                             AND (Stapd.city IN (SELECT DISTINCT
                                                        city
                                                 FROM   #tworking1)
                                   OR Stapd.city = '')
                             AND Stapd.city = 'SEATTLE'
                  GROUP      BY
                   Sheet.eor_employee_id,
                   Ig.client_id,
                   work_state,
                   Stapd.city,
                   Stapd.rule_id) t1 ON T1.employee_accrual_id = Stapd.processeed_history_id
                                        AND Stapd.is_eligible = 1
      LEFT JOIN  #accrued_hours acc_hours ON acc_hours.eor_employee_id = stapd.eor_employee_id
                                             AND acc_hours.client_id = stapd.client_id
                                             AND acc_hours.city = stapd.city AND acc_hours.is_pool=0
      INNER JOIN Capspay.Sick_Time_Accrual_Rule sick ON Sick.rule_id = Stapd.rule_id
                                                        AND ISNULL(Sick.city, '') = ISNULL(Stapd.city, '')
                                                        AND Sick.is_deleted = 0
      LEFT JOIN  CapsPay.Client_Sick_Time_Accrual_Rule csr ON csr.sick_time_rule_id = sick.rule_id
                                                              AND csr.client_id = t1.client_id
                                                              AND csr.is_active = 1
                                                              AND t1.last_worked_date >= csr.effective_date
      LEFT JOIN  CapsPay.Client_Employee_Sick_Time_Accrual cesr ON cesr.client_id = t1.client_id
                                                                   AND cesr.eor_employee_id = t1.eor_employee_id
                                                                   AND cesr.sick_time_rule_id = sick.rule_id
                                                                   AND cesr.is_deleted = 0
                                                                   AND cesr.is_apply_sick_time = 1
      LEFT JOIN CapsPay.Cl_Client cl ON cl.Client_Id = stapd.Client_Id AND cl.Is_Deleted=0
	  LEFT JOIN CapsPay.Cl_Client_Sick_Time_Pool clpool ON clpool.Client_Sick_Time_Pool_Id=cl.Client_Sick_Time_Pool_Id AND clpool.Is_Deleted=0 AND clpool.Eor_Id=cl.Eor_Id AND clpool.Is_Active=1
	  LEFT JOIN CapsPay.Pool_Sick_Time_Accrual_Rule poolclrule ON poolclrule.Client_Sick_Time_Pool_Id = clpool.Client_Sick_Time_Pool_Id  AND poolclrule.Sick_Time_Rule_Id=stapd.rule_id AND poolclrule.Is_Active=1 AND poolclrule.Is_Deleted=0	  AND t1.last_worked_date >= poolclrule.effective_date
      GROUP      BY
        Stapd.work_state,
        Stapd.city,
        Stapd.rule_id

      INSERT INTO #taccrual2
                  (employee_accrual_id,
                   work_state,
                   city,
                   hours,
                   accrued_hours,
                   taken_hours,
                   rule_id)
      SELECT     MAX(Stapd.Pool_Processeed_History_Id) AS Pool_Processeed_History_Id,
                 Stapd.work_state,
                 Stapd.city,
                 SUM((IIF(((Stapd.prev_year_sick_time_available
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
                                                                                 + Stapd.total_sick_time_availble - Stapd.total_sick_time_taken))) AS Hours,
                 SUM(IIF(acc_hours.total_sick_time_availble IS NOT NULL, Stapd.total_sick_time_availble - acc_hours.total_sick_time_availble, Stapd.total_sick_time_availble)) AS accrued_hours,
                 SUM(IIF(acc_hours.total_sick_time_taken IS NOT NULL, Stapd.total_sick_time_taken - acc_hours.total_sick_time_taken, Stapd.total_sick_time_taken)) AS taken_hours,
                 Stapd.rule_id
      FROM       Capspay.Pool_Sick_Time_Accrual_Processed_History_Data stapd
      INNER JOIN (SELECT     Sheet.eor_employee_id,
                             stapd.Client_Sick_Time_Pool_Id,
                             work_state,
                             Stapd.city,
                             MAX(Stapd.Pool_Processeed_History_Id) AS Pool_Processeed_History_Id,
                             MAX(Stapd.last_paid_date) AS Last_paid_date,
                             MAX(Stapd.last_worked_date) AS Last_Worked_Date
                  FROM       Capspay.Pool_Sick_Time_Accrual_Processed_History_Data stapd
                  INNER JOIN Capspay.Sick_Time_Accrual_Rule sickrule ON Sickrule.rule_id = Stapd.rule_id
                                                                        AND Sickrule.is_deleted = 0
                  INNER JOIN Capspay.Ps_Pay_Sheet sheet ON Sheet.eor_employee_id = Stapd.eor_employee_id
                  INNER JOIN Capspay.Pr_Invoice_Group ig ON Ig.invoice_group_id = Sheet.invoice_group_id
				  INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = ig.Client_Id AND cl.Is_Deleted=0
                                                            AND cl.Client_Sick_Time_Pool_Id = stapd.Client_Sick_Time_Pool_Id
                  WHERE      Sheet.is_deleted = 0
                             AND Ig.is_deleted = 0
                             AND Stapd.is_deleted = 0
                             AND am_customer_num = 'AEGL47'
                             AND Sheet.pay_sheet_id = @P_Pay_Sheet_Id
                             AND Stapd.last_paid_date < Sheet.pay_date
                             AND Sickrule.is_show_on_check_stub = 1
                             AND Stapd.work_state IN (SELECT DISTINCT
                                                             SUBSTRING(work_state, 0, 3)
                                                      FROM   #tworking1)
                             AND Stapd.work_state = 'WA'
                             AND (Stapd.city IN (SELECT DISTINCT
                                                        city
                                                 FROM   #tworking1)
                                   OR Stapd.city = '')
                             AND Stapd.city = 'SEATTLE'
                  GROUP      BY
                   Sheet.eor_employee_id,
                   stapd.Client_Sick_Time_Pool_Id,
                   work_state,
                   Stapd.city,
                   Stapd.rule_id) t1 ON T1.Pool_Processeed_History_Id = Stapd.Pool_Processeed_History_Id
                                        AND Stapd.is_eligible = 1
      LEFT JOIN  #accrued_hours acc_hours ON acc_hours.eor_employee_id = stapd.eor_employee_id
                                             AND acc_hours.Client_Id = stapd.Client_Sick_Time_Pool_Id
                                             AND acc_hours.city = stapd.city AND acc_hours.is_pool=1
      INNER JOIN Capspay.Sick_Time_Accrual_Rule sick ON Sick.rule_id = Stapd.rule_id
                                                        AND ISNULL(Sick.city, '') = ISNULL(Stapd.city, '')
                                                        AND Sick.is_deleted = 0
	  LEFT JOIN CapsPay.Cl_Client_Sick_Time_Pool clpool ON clpool.Client_Sick_Time_Pool_Id=stapd.Client_Sick_Time_Pool_Id AND clpool.Is_Deleted=0 AND clpool.Is_Active=1
	  LEFT JOIN CapsPay.Pool_Sick_Time_Accrual_Rule poolclrule ON poolclrule.Client_Sick_Time_Pool_Id = clpool.Client_Sick_Time_Pool_Id AND poolclrule.Sick_Time_Rule_Id=stapd.rule_id AND poolclrule.Is_Active=1 AND poolclrule.Is_Deleted=0	  AND t1.last_worked_date >= poolclrule.effective_date
      GROUP      BY
        Stapd.work_state,
        Stapd.city,
        Stapd.rule_id
		
      IF NOT EXISTS (SELECT 1
                     FROM   #taccrual2)
        BEGIN
            INSERT INTO #taccrual2 (   employee_accrual_id ,
                                       work_state ,
                                       city ,
                                       hours ,
                                       accrued_hours ,
                                       taken_hours ,
                                       rule_id
                                   )
            SELECT NULL,
                   state,
                   city,
                   0,
                   0,
                   0,
                   rule_id
            FROM   CapsPay.Sick_Time_Accrual_Rule
            WHERE  state = 'WA'
                   AND city = 'SEATTLE'
                   AND is_deleted = 0
                   AND is_active = 1;
        END;

      INSERT INTO #taccrual
                  (employee_accrual_id,
                   work_state,
                   city,
                   hours,
                   accrued_hours,
                   taken_hours)
      SELECT employee_accrual_id,
             work_state,
             city,
             hours,
             accrued_hours,
             taken_hours
      FROM   #taccrual2
      ORDER  BY
        work_state

      UPDATE #taccrual
      SET    row_num = IIF((table_id % 3) != 0, table_id % 3, 3)

      IF EXISTS(SELECT 1
                FROM   #taccrual)
        BEGIN
            INSERT INTO #tworking1
                        (is_accrual)
            SELECT 1
            UNION ALL
            SELECT 1;

            INSERT INTO #tworking1
                        (is_accrual,
                         pay_date)
            SELECT 1,
                   pay_date
            FROM   Capspay.Ps_Pay_Sheet
            WHERE  pay_sheet_id = @P_Pay_Sheet_Id
        END

      INSERT INTO #tworking1
                  (is_accrual,
                   work_state1,
                   city1,
                   hours1,
                   accrued_hours,
                   taken_hours)
      SELECT 1,
             A1.work_state,
             A1.city,
             A1.hours,
             A1.accrued_hours,
             A1.taken_hours
      FROM   #taccrual a1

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

      CREATE TABLE #tresults
        (
           id                   INT IDENTITY,
           work_start_date      DATE,
           work_end_date        DATE,
           union_number         VARCHAR(50),
           work_state           VARCHAR(20),
           earnings_description VARCHAR(128),
           tk1_name             VARCHAR(50),
           tk1_val              VARCHAR(250),
           units                DECIMAL(18, 2),
           pen_units            DECIMAL(18, 2),
           rate                 DECIMAL(20, 6),
           earnings_amount      DECIMAL(20, 6),
           is_hide_rate         SMALLINT,
           is_accrual           TINYINT DEFAULT '0',
           pay_date             DATE,
           work_state1          VARCHAR(50),
           city1                VARCHAR(100),
           hours1               DECIMAL(8, 2),
           accrued_hours        DECIMAL(8, 2)
        );

      INSERT INTO #tresults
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
             accrued_hours
      FROM   #tworking1
      WHERE  is_accrual = 0
              OR (is_accrual = 1
                  AND (pay_date IS NOT NULL
                        OR work_state1 IS NOT NULL))
      ORDER  BY
        is_accrual,
        work_start_date,
        timecard_gross_id
      OFFSET  @V_Offset ROWS  FETCH NEXT  @V_Return_Rows ROWS ONLY

      SET @V_Sql = 'Select * From #tresults'

      EXEC sp_executesql
        @Statement = @V_Sql;
  END 
