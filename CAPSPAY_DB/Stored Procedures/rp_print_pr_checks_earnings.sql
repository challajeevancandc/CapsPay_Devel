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

      IF OBJECT_ID('tempdb..#tAccrual2') IS NOT NULL
        DROP TABLE #taccrual2

      IF OBJECT_ID('tempdb..#tAccrual3') IS NOT NULL
        DROP TABLE #taccrual3

      IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines

      ----------------------------------------------------------------------------------------------------
      SELECT *
      INTO   #tmp_gross_lines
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

      CREATE TABLE #taccrual2
        (
           employee_accrual_id BIGINT,
           work_state          VARCHAR(50),
           city                VARCHAR(100),
           hours               DECIMAL(8, 2),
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
      FROM       #tmp_gross_lines tcg
<<<<<<< HEAD
<<<<<<< HEAD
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
||||||| parent of 8312c296d6... re #3714 Changes for Available Balance cap on Checks
      INNER JOIN Capspay.Pa_batch ON Pa_batch.Batch_id = Tcg.Batch_id
                                     AND Pa_batch.Is_deleted = 0
      INNER JOIN Capspay.Pr_invoice inv ON Inv.Invoice_id = Pa_batch.Invoice_id
                                           AND Inv.Is_deleted = 0
      INNER JOIN Capspay.Pr_invoice_group ig ON Ig.Invoice_group_id = Inv.Invoice_group_id
                                                AND Ig.Is_deleted = 0
      INNER JOIN Capspay.Cl_client cl ON Cl.Client_id = Ig.Client_id
                                         AND Cl.Is_deleted = 0
      INNER JOIN Capspay.Pr_pay_type pt ON Tcg.Pay_type_id = Pt.Pay_type_id
                                           AND Pt.Is_deleted = 0
      LEFT JOIN  Capspay.Su_tracking_key_set tk_set ON Tk_set.Tracking_key_set_id = Cl.Tracking_key_set_id
                                                       AND Tk_set.Is_deleted = 0
      LEFT JOIN  Capspay.Su_location loc ON Tcg.Location_id = Loc.Location_id AND Loc.Is_deleted=0
	  INNER JOIN Capspay.Cl_project_location ploc ON Ploc.Project_id=Ig.Project_id AND Ploc.Project_location_id = Tcg.Project_location_id AND Ploc.Is_deleted=0
	  LEFT JOIN Capspay.Sick_time_city_zip_code_mapping szip ON Szip.State = Ploc.State AND Ploc.Zip BETWEEN Szip.Zip_from AND Szip.Zip_to
      LEFT JOIN  Capspay.Tc_timecard_header_adjustment tcha ON Tcha.Timecard_header_id = Tcg.Timecard_header_id
      WHERE      (@P_Pay_Sheet_Id = Tcg.Pay_sheet_id)
=======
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
      INNER JOIN Capspay.Cl_Project_Location ploc ON Ploc.project_id = Ig.project_id
                                                     AND Ploc.project_location_id = Tcg.project_location_id
                                                     AND Ploc.is_deleted = 0
      LEFT JOIN  Capspay.Sick_Time_City_Zip_Code_Mapping szip ON Szip.state = Ploc.state
                                                                 AND Ploc.zip BETWEEN Szip.zip_from AND Szip.zip_to
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tcg.timecard_header_id
      WHERE      (@P_Pay_Sheet_Id = Tcg.pay_sheet_id)
>>>>>>> 8312c296d6... re #3714 Changes for Available Balance cap on Checks
||||||| parent of 0c6f5ec1a7... re #3714 Changes for Available Balance cap on Checks
      INNER JOIN Capspay.Pa_batch ON Pa_batch.Batch_id = Tcg.Batch_id
                                     AND Pa_batch.Is_deleted = 0
      INNER JOIN Capspay.Pr_invoice inv ON Inv.Invoice_id = Pa_batch.Invoice_id
                                           AND Inv.Is_deleted = 0
      INNER JOIN Capspay.Pr_invoice_group ig ON Ig.Invoice_group_id = Inv.Invoice_group_id
                                                AND Ig.Is_deleted = 0
      INNER JOIN Capspay.Cl_client cl ON Cl.Client_id = Ig.Client_id
                                         AND Cl.Is_deleted = 0
      INNER JOIN Capspay.Pr_pay_type pt ON Tcg.Pay_type_id = Pt.Pay_type_id
                                           AND Pt.Is_deleted = 0
      LEFT JOIN  Capspay.Su_tracking_key_set tk_set ON Tk_set.Tracking_key_set_id = Cl.Tracking_key_set_id
                                                       AND Tk_set.Is_deleted = 0
      LEFT JOIN  Capspay.Su_location loc ON Tcg.Location_id = Loc.Location_id AND Loc.Is_deleted=0
	  INNER JOIN Capspay.Cl_project_location ploc ON Ploc.Project_id=Ig.Project_id AND Ploc.Project_location_id = Tcg.Project_location_id AND Ploc.Is_deleted=0
	  LEFT JOIN Capspay.Sick_time_city_zip_code_mapping szip ON Szip.State = Ploc.State AND Ploc.Zip BETWEEN Szip.Zip_from AND Szip.Zip_to
      LEFT JOIN  Capspay.Tc_timecard_header_adjustment tcha ON Tcha.Timecard_header_id = Tcg.Timecard_header_id
      WHERE      (@P_Pay_Sheet_Id = Tcg.Pay_sheet_id)
=======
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
      INNER JOIN Capspay.Cl_Project_Location ploc ON Ploc.project_id = Ig.project_id
                                                     AND Ploc.project_location_id = Tcg.project_location_id
                                                     AND Ploc.is_deleted = 0
      LEFT JOIN  Capspay.Sick_Time_City_Zip_Code_Mapping szip ON Szip.state = Ploc.state
                                                                 AND Ploc.zip BETWEEN Szip.zip_from AND Szip.zip_to
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tcg.timecard_header_id
      WHERE      (@P_Pay_Sheet_Id = Tcg.pay_sheet_id)
>>>>>>> 0c6f5ec1a7... re #3714 Changes for Available Balance cap on Checks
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
<<<<<<< HEAD
<<<<<<< HEAD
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

      INSERT INTO #taccrual2
                  (employee_accrual_id,
                   work_state,
                   city,
                   hours,
                   rule_id)
      SELECT     MAX(Stapd.processeed_history_id) AS Employee_accrual_id,
                 Stapd.work_state,
                 Stapd.city,
                 SUM(IIF(((Stapd.prev_year_sick_time_available
                           + Stapd.total_sick_time_availble) > COALESCE(ce_srle.available_balance_cap, csrle.available_balance_cap, Sick.available_balance_cap)
                          AND COALESCE(ce_srle.available_balance_cap, csrle.available_balance_cap, sick.available_balance_cap) != 0),
                         COALESCE(ce_srle.available_balance_cap, csrle.available_balance_cap, Sick.available_balance_cap) - Stapd.total_sick_time_taken, Stapd.prev_year_sick_time_available
                     + Stapd.total_sick_time_availble - Stapd.total_sick_time_taken)) AS Hours,
                 Stapd.rule_id
      FROM       Capspay.Sick_Time_Accrual_Processed_History_Data stapd
      INNER JOIN (SELECT     Sheet.eor_employee_id,
                             Ig.client_id,
                             work_state,
                             Stapd.city,
                             MAX(Stapd.processeed_history_id) AS Employee_accrual_id,
                             MAX(Stapd.last_paid_date) AS Last_paid_date
                  FROM       Capspay.Sick_Time_Accrual_Processed_History_Data stapd
                  INNER JOIN Capspay.Sick_Time_Accrual_Rule sickrule ON Sickrule.rule_id = Stapd.rule_id
                                                                        AND Sickrule.is_deleted = 0
                                                                        AND sickrule.is_active = 1
                  LEFT JOIN  CapsPay.Client_Sick_Time_Accrual_Rule csrle ON csrle.sick_time_rule_id = sickrule.rule_id
                                                                            AND csrle.client_id = stapd.client_id
                                                                            AND csrle.is_active = 1
                                                                            AND csrle.is_deleted = 0
                  INNER JOIN Capspay.Ps_Pay_Sheet sheet ON Sheet.eor_employee_id = Stapd.eor_employee_id
                  INNER JOIN Capspay.Pr_Invoice_Group ig ON Ig.invoice_group_id = Sheet.invoice_group_id
                                                            AND Ig.client_id = Stapd.client_id
                  WHERE      Sheet.is_deleted = 0
                             AND Ig.is_deleted = 0
                             AND Stapd.is_deleted = 0
                             AND Sheet.pay_sheet_id = @P_Pay_Sheet_Id
                             AND Stapd.last_paid_date < Sheet.pay_date
                             AND (sickrule.is_show_on_check_stub = 1
                                   OR ISNULL(csrle.is_show_on_check_stub, 0) = 1)
                             AND ((csrle.client_sick_time_accrual_rule_id IS NOT NULL
                                   AND csrle.is_show_on_check_stub = 1)
                                   OR csrle.client_sick_time_accrual_rule_id IS NULL)
                             AND Stapd.work_state IN (SELECT DISTINCT
                                                             SUBSTRING(work_state, 0, 3)
                                                      FROM   #tworking)
                             AND (Stapd.city IN (SELECT DISTINCT
                                                        city
                                                 FROM   #tworking)
                                   OR Stapd.city = '')
                  GROUP      BY
                   Sheet.eor_employee_id,
                   Ig.client_id,
                   work_state,
                   Stapd.city,
                   Stapd.rule_id) t1 ON T1.employee_accrual_id = Stapd.processeed_history_id
                                        AND Stapd.is_eligible = 1
      INNER JOIN Capspay.Sick_Time_Accrual_Rule sick ON Sick.rule_id = Stapd.rule_id
                                                        AND ISNULL(Sick.city, '') = ISNULL(Stapd.city, '')
                                                        AND Sick.is_deleted = 0
<<<<<<< HEAD
<<<<<<< HEAD
											 AND sick.Is_Active = 1
      LEFT JOIN  CapsPay.Client_Sick_Time_Accrual_Rule csrle ON csrle.sick_time_rule_id = sick.rule_id
                                                                AND csrle.client_id = stapd.client_id
                                                                AND csrle.is_active = 1
                                                                AND csrle.is_deleted = 0
      LEFT JOIN  CapsPay.Client_Employee_Sick_Time_Accrual ce_srle ON ce_srle.sick_time_rule_id = sick.rule_id
                                                                      AND ce_srle.client_id = stapd.client_id
                                                                      AND ce_srle.is_deleted = 0
                                                                      AND ce_srle.eor_employee_id = stapd.eor_employee_id
                                                                      AND ce_srle.is_apply_sick_time = 1
||||||| parent of 14f2e7576e... re #3711 Fixed Check stub Sick Time Display and prior year Carry over Scenarios
=======
      LEFT JOIN  CapsPay.Client_Sick_Time_Accrual_Rule csrle ON csrle.sick_time_rule_id = sick.rule_id
                                                                AND csrle.client_id = stapd.client_id
                                                                AND csrle.is_active = 1
                                                                AND csrle.is_deleted = 0
      LEFT JOIN  CapsPay.Client_Employee_Sick_Time_Accrual ce_srle ON ce_srle.sick_time_rule_id = sick.rule_id
                                                                      AND ce_srle.client_id = stapd.client_id
                                                                      AND ce_srle.is_deleted = 0
                                                                      AND ce_srle.eor_employee_id = stapd.eor_employee_id
                                                                      AND ce_srle.is_apply_sick_time = 1
>>>>>>> 14f2e7576e... re #3711 Fixed Check stub Sick Time Display and prior year Carry over Scenarios
||||||| parent of fc60ee85ae... re #3711 Fixed Check stub Sick Time Display and prior year Carry over Scenarios
=======
      LEFT JOIN  CapsPay.Client_Sick_Time_Accrual_Rule csrle ON csrle.sick_time_rule_id = sick.rule_id
                                                                AND csrle.client_id = stapd.client_id
                                                                AND csrle.is_active = 1
                                                                AND csrle.is_deleted = 0
      LEFT JOIN  CapsPay.Client_Employee_Sick_Time_Accrual ce_srle ON ce_srle.sick_time_rule_id = sick.rule_id
                                                                      AND ce_srle.client_id = stapd.client_id
                                                                      AND ce_srle.is_deleted = 0
                                                                      AND ce_srle.eor_employee_id = stapd.eor_employee_id
                                                                      AND ce_srle.is_apply_sick_time = 1
>>>>>>> fc60ee85ae... re #3711 Fixed Check stub Sick Time Display and prior year Carry over Scenarios
      GROUP      BY
        Stapd.work_state,
        Stapd.city,
        Stapd.rule_id
||||||| parent of 8312c296d6... re #3714 Changes for Available Balance cap on Checks
               INNER JOIN Capspay.Cc_cost_code cost_code ON Cost_code.Eor_id = #tworking.Eor_id
                                                            AND ISNULL(Cost_code.Tk1_val, '') = ISNULL(#tworking.Pay_card_gross_tk1_val, '')
                                                            AND Cost_code.Is_deleted = 0
               INNER JOIN Capspay.Cc_cost_group cost_group ON Cost_group.Eor_id = #tworking.Eor_id
                                                              AND Cost_group.Cost_group_id = #tworking.Cost_group_id
                                                              AND Cost_group.Acct_type = Cost_code.Acct_type
                                                              AND Cost_group.Is_deleted = 0
               INNER JOIN Capspay.Cc_cat_type cat_type ON Cat_type.Eor_id = #tworking.Eor_id
                                                          AND Cat_type.Is_deleted = 0
               INNER JOIN Capspay.Cc_cost_group_detail cost_group_detail ON Cost_group_detail.Cost_group_id = Cost_group.Cost_group_id
                                                                            AND Cost_group_detail.Cost_code_id = Cost_code.Cost_code_id
                                                                            AND Cost_group_detail.Cat_type_id = Cat_type.Cat_type_id
                                                                            AND Cost_group_detail.Is_deleted = 0

=======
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
>>>>>>> 8312c296d6... re #3714 Changes for Available Balance cap on Checks
||||||| parent of 0c6f5ec1a7... re #3714 Changes for Available Balance cap on Checks
               INNER JOIN Capspay.Cc_cost_code cost_code ON Cost_code.Eor_id = #tworking.Eor_id
                                                            AND ISNULL(Cost_code.Tk1_val, '') = ISNULL(#tworking.Pay_card_gross_tk1_val, '')
                                                            AND Cost_code.Is_deleted = 0
               INNER JOIN Capspay.Cc_cost_group cost_group ON Cost_group.Eor_id = #tworking.Eor_id
                                                              AND Cost_group.Cost_group_id = #tworking.Cost_group_id
                                                              AND Cost_group.Acct_type = Cost_code.Acct_type
                                                              AND Cost_group.Is_deleted = 0
               INNER JOIN Capspay.Cc_cat_type cat_type ON Cat_type.Eor_id = #tworking.Eor_id
                                                          AND Cat_type.Is_deleted = 0
               INNER JOIN Capspay.Cc_cost_group_detail cost_group_detail ON Cost_group_detail.Cost_group_id = Cost_group.Cost_group_id
                                                                            AND Cost_group_detail.Cost_code_id = Cost_code.Cost_code_id
                                                                            AND Cost_group_detail.Cat_type_id = Cat_type.Cat_type_id
                                                                            AND Cost_group_detail.Is_deleted = 0

=======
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
>>>>>>> 0c6f5ec1a7... re #3714 Changes for Available Balance cap on Checks

<<<<<<< HEAD
<<<<<<< HEAD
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
||||||| parent of 8312c296d6... re #3714 Changes for Available Balance cap on Checks
       INSERT INTO #taccrual2
                  (Employee_accrual_id,
                   Work_state,
                   City,
                   Hours,Rule_id)
		SELECT MAX(Stapd.Processeed_history_id) AS Employee_accrual_id,
			   Stapd.Work_state,
			   Stapd.City,
			   SUM((IIF(((Stapd.Prev_year_sick_time_available
						  + Stapd.Total_sick_time_availble) > ISNULL(Sick.Available_balance_cap, 0.00)
						 AND Sick.Available_balance_cap != 0), Sick.Available_balance_cap - Stapd.Total_sick_time_taken, Stapd.Prev_year_sick_time_available
																														 + Stapd.Total_sick_time_availble - Stapd.Total_sick_time_taken))) AS Hours,
			   Stapd.Rule_id
		FROM   Capspay.Sick_time_accrual_processed_history_data stapd
||||||| parent of 0c6f5ec1a7... re #3714 Changes for Available Balance cap on Checks
       INSERT INTO #taccrual2
                  (Employee_accrual_id,
                   Work_state,
                   City,
                   Hours,Rule_id)
		SELECT MAX(Stapd.Processeed_history_id) AS Employee_accrual_id,
			   Stapd.Work_state,
			   Stapd.City,
			   SUM((IIF(((Stapd.Prev_year_sick_time_available
						  + Stapd.Total_sick_time_availble) > ISNULL(Sick.Available_balance_cap, 0.00)
						 AND Sick.Available_balance_cap != 0), Sick.Available_balance_cap - Stapd.Total_sick_time_taken, Stapd.Prev_year_sick_time_available
																														 + Stapd.Total_sick_time_availble - Stapd.Total_sick_time_taken))) AS Hours,
			   Stapd.Rule_id
		FROM   Capspay.Sick_time_accrual_processed_history_data stapd
=======
      INSERT INTO #taccrual2
                  (employee_accrual_id,
                   work_state,
                   city,
                   hours,
                   rule_id)
      SELECT     MAX(Stapd.processeed_history_id) AS Employee_accrual_id,
                 Stapd.work_state,
                 Stapd.city,
                 SUM((IIF(((Stapd.prev_year_sick_time_available
                            + Stapd.total_sick_time_availble) > COALESCE(csrle.available_balance_cap, ce_srle.available_balance_cap, Sick.available_balance_cap)
                           AND COALESCE(csrle.available_balance_cap, ce_srle.available_balance_cap, Sick.available_balance_cap) != 0),
                           COALESCE(csrle.available_balance_cap, ce_srle.available_balance_cap, Sick.available_balance_cap) - Stapd.total_sick_time_taken, Stapd.prev_year_sick_time_available
                      + Stapd.total_sick_time_availble - Stapd.total_sick_time_taken))) AS Hours,
                 Stapd.rule_id
      FROM       Capspay.Sick_Time_Accrual_Processed_History_Data stapd
      INNER JOIN (SELECT     Sheet.eor_employee_id,
                             Ig.client_id,
                             work_state,
                             Stapd.city,
                             MAX(Stapd.processeed_history_id) AS Employee_accrual_id,
                             MAX(Stapd.last_paid_date) AS Last_paid_date
                  FROM       Capspay.Sick_Time_Accrual_Processed_History_Data stapd
                  INNER JOIN Capspay.Sick_Time_Accrual_Rule sickrule ON Sickrule.rule_id = Stapd.rule_id
                                                                        AND Sickrule.is_deleted = 0
                                                                        AND sickrule.is_active = 1
                  LEFT JOIN  CapsPay.Client_Sick_Time_Accrual_Rule csrle ON csrle.sick_time_rule_id = sickrule.rule_id
                                                                            AND csrle.client_id = stapd.client_id
                                                                            AND csrle.is_active = 1
                                                                            AND csrle.is_deleted = 0
                  INNER JOIN Capspay.Ps_Pay_Sheet sheet ON Sheet.eor_employee_id = Stapd.eor_employee_id
                  INNER JOIN Capspay.Pr_Invoice_Group ig ON Ig.invoice_group_id = Sheet.invoice_group_id
                                                            AND Ig.client_id = Stapd.client_id
                  WHERE      Sheet.is_deleted = 0
                             AND Ig.is_deleted = 0
                             AND Stapd.is_deleted = 0
                             AND Sheet.pay_sheet_id = @P_Pay_Sheet_Id
                             AND Stapd.last_paid_date < Sheet.pay_date
                             AND Sickrule.is_show_on_check_stub = 1
                             AND ((csrle.client_sick_time_accrual_rule_id IS NOT NULL
                                   AND csrle.is_show_on_check_stub = 1)
                                   OR csrle.client_sick_time_accrual_rule_id IS NULL)
                             AND Stapd.work_state IN (SELECT DISTINCT
                                                             SUBSTRING(work_state, 0, 3)
                                                      FROM   #tworking)
                             AND (Stapd.city IN (SELECT DISTINCT
                                                        city
                                                 FROM   #tworking)
                                   OR Stapd.city = '')
                             AND Stapd.work_state NOT IN ('OR', 'NY')
                  GROUP      BY
                   Sheet.eor_employee_id,
                   Ig.client_id,
                   work_state,
                   Stapd.city,
                   Stapd.rule_id) t1 ON T1.employee_accrual_id = Stapd.processeed_history_id
                                        AND Stapd.is_eligible = 1
      INNER JOIN Capspay.Sick_Time_Accrual_Rule sick ON Sick.rule_id = Stapd.rule_id
                                                        AND ISNULL(Sick.city, '') = ISNULL(Stapd.city, '')
                                                        AND Sick.is_deleted = 0
      LEFT JOIN  CapsPay.Client_Sick_Time_Accrual_Rule csrle ON csrle.sick_time_rule_id = sick.rule_id
                                                                AND csrle.client_id = stapd.client_id
                                                                AND csrle.is_active = 1
                                                                AND csrle.is_deleted = 0
      LEFT JOIN  CapsPay.Client_Employee_Sick_Time_Accrual ce_srle ON ce_srle.sick_time_rule_id = sick.rule_id
                                                                      AND ce_srle.client_id = stapd.client_id
                                                                      AND ce_srle.is_deleted = 0
                                                                      AND ce_srle.is_apply_sick_time = 1
      GROUP      BY
        Stapd.work_state,
        Stapd.city,
        Stapd.rule_id
>>>>>>> 0c6f5ec1a7... re #3714 Changes for Available Balance cap on Checks

<<<<<<< HEAD
	  
      INNER JOIN (SELECT     Sheet.Eor_employee_id,
                             Ig.Client_id,
                             Work_state,
                             Stapd.City,
                             MAX(Stapd.Processeed_history_id) AS Employee_accrual_id,
							 MAX(Stapd.Last_paid_date) AS Last_paid_date
                  FROM       Capspay.Sick_time_accrual_processed_history_data stapd
				  INNER JOIN Capspay.Sick_time_accrual_rule sickrule ON Sickrule.Rule_id = Stapd.Rule_id AND Sickrule.Is_deleted = 0
                  INNER JOIN Capspay.Ps_pay_sheet sheet ON Sheet.Eor_employee_id = Stapd.Eor_employee_id
                  INNER JOIN Capspay.Pr_invoice_group ig ON Ig.Invoice_group_id = Sheet.Invoice_group_id
                                                            AND Ig.Client_id = Stapd.Client_id
                  WHERE      Sheet.Is_deleted = 0
                             AND Ig.Is_deleted = 0
							 AND Stapd.Is_deleted = 0
                             AND Sheet.Pay_sheet_id = @P_Pay_Sheet_Id
							 AND Stapd.Last_paid_date < Sheet.Pay_date
							 AND Sickrule.Is_show_on_check_stub = 1
							 AND Stapd.Work_state IN (SELECT DISTINCT SUBSTRING(Work_state, 0, 3) FROM #tworking)
							 AND (Stapd.City IN (SELECT DISTINCT City FROM #tworking ) OR Stapd.City ='')
							 AND Stapd.Work_state NOT IN ('OR','NY')
                  GROUP      BY                   Sheet.Eor_employee_id,
                   Ig.Client_id,
				   Work_state,
                   Stapd.City,
                   Stapd.Rule_id) t1 ON T1.Employee_accrual_id = Stapd.Processeed_history_id AND Stapd.Is_eligible = 1
				   INNER JOIN  Capspay.Sick_time_accrual_rule sick ON Sick.Rule_id = Stapd.Rule_id AND ISNULL(Sick.City,'') = ISNULL(Stapd.City ,'') AND Sick.Is_deleted =0
				   GROUP BY Stapd.Work_state,Stapd.City,Stapd.Rule_id
	
	INSERT INTO #taccrual
				(Employee_accrual_id,
				 Work_state,
				 City,
				 Hours)
	SELECT Employee_accrual_id,
		   Work_state,
		   City,
		   Hours
	FROM   #taccrual2 ORDER BY Work_state
		  
=======
      INSERT INTO #taccrual2
                  (employee_accrual_id,
                   work_state,
                   city,
                   hours,
                   rule_id)
      SELECT     MAX(Stapd.processeed_history_id) AS Employee_accrual_id,
                 Stapd.work_state,
                 Stapd.city,
                 SUM((IIF(((Stapd.prev_year_sick_time_available
                            + Stapd.total_sick_time_availble) > COALESCE(csrle.available_balance_cap, ce_srle.available_balance_cap, Sick.available_balance_cap)
                           AND COALESCE(csrle.available_balance_cap, ce_srle.available_balance_cap, Sick.available_balance_cap) != 0),
                           COALESCE(csrle.available_balance_cap, ce_srle.available_balance_cap, Sick.available_balance_cap) - Stapd.total_sick_time_taken, Stapd.prev_year_sick_time_available
                      + Stapd.total_sick_time_availble - Stapd.total_sick_time_taken))) AS Hours,
                 Stapd.rule_id
      FROM       Capspay.Sick_Time_Accrual_Processed_History_Data stapd
      INNER JOIN (SELECT     Sheet.eor_employee_id,
                             Ig.client_id,
                             work_state,
                             Stapd.city,
                             MAX(Stapd.processeed_history_id) AS Employee_accrual_id,
                             MAX(Stapd.last_paid_date) AS Last_paid_date
                  FROM       Capspay.Sick_Time_Accrual_Processed_History_Data stapd
                  INNER JOIN Capspay.Sick_Time_Accrual_Rule sickrule ON Sickrule.rule_id = Stapd.rule_id
                                                                        AND Sickrule.is_deleted = 0
                                                                        AND sickrule.is_active = 1
                  LEFT JOIN  CapsPay.Client_Sick_Time_Accrual_Rule csrle ON csrle.sick_time_rule_id = sickrule.rule_id
                                                                            AND csrle.client_id = stapd.client_id
                                                                            AND csrle.is_active = 1
                                                                            AND csrle.is_deleted = 0
                  INNER JOIN Capspay.Ps_Pay_Sheet sheet ON Sheet.eor_employee_id = Stapd.eor_employee_id
                  INNER JOIN Capspay.Pr_Invoice_Group ig ON Ig.invoice_group_id = Sheet.invoice_group_id
                                                            AND Ig.client_id = Stapd.client_id
                  WHERE      Sheet.is_deleted = 0
                             AND Ig.is_deleted = 0
                             AND Stapd.is_deleted = 0
                             AND Sheet.pay_sheet_id = @P_Pay_Sheet_Id
                             AND Stapd.last_paid_date < Sheet.pay_date
                             AND Sickrule.is_show_on_check_stub = 1
                             AND ((csrle.client_sick_time_accrual_rule_id IS NOT NULL
                                   AND csrle.is_show_on_check_stub = 1)
                                   OR csrle.client_sick_time_accrual_rule_id IS NULL)
                             AND Stapd.work_state IN (SELECT DISTINCT
                                                             SUBSTRING(work_state, 0, 3)
                                                      FROM   #tworking)
                             AND (Stapd.city IN (SELECT DISTINCT
                                                        city
                                                 FROM   #tworking)
                                   OR Stapd.city = '')
                             AND Stapd.work_state NOT IN ('OR', 'NY')
                  GROUP      BY
                   Sheet.eor_employee_id,
                   Ig.client_id,
                   work_state,
                   Stapd.city,
                   Stapd.rule_id) t1 ON T1.employee_accrual_id = Stapd.processeed_history_id
                                        AND Stapd.is_eligible = 1
      INNER JOIN Capspay.Sick_Time_Accrual_Rule sick ON Sick.rule_id = Stapd.rule_id
                                                        AND ISNULL(Sick.city, '') = ISNULL(Stapd.city, '')
                                                        AND Sick.is_deleted = 0
      LEFT JOIN  CapsPay.Client_Sick_Time_Accrual_Rule csrle ON csrle.sick_time_rule_id = sick.rule_id
                                                                AND csrle.client_id = stapd.client_id
                                                                AND csrle.is_active = 1
                                                                AND csrle.is_deleted = 0
      LEFT JOIN  CapsPay.Client_Employee_Sick_Time_Accrual ce_srle ON ce_srle.sick_time_rule_id = sick.rule_id
                                                                      AND ce_srle.client_id = stapd.client_id
                                                                      AND ce_srle.is_deleted = 0
                                                                      AND ce_srle.is_apply_sick_time = 1
      GROUP      BY
        Stapd.work_state,
        Stapd.city,
        Stapd.rule_id
||||||| parent of 0c6f5ec1a7... re #3714 Changes for Available Balance cap on Checks
	  
      INNER JOIN (SELECT     Sheet.Eor_employee_id,
                             Ig.Client_id,
                             Work_state,
                             Stapd.City,
                             MAX(Stapd.Processeed_history_id) AS Employee_accrual_id,
							 MAX(Stapd.Last_paid_date) AS Last_paid_date
                  FROM       Capspay.Sick_time_accrual_processed_history_data stapd
				  INNER JOIN Capspay.Sick_time_accrual_rule sickrule ON Sickrule.Rule_id = Stapd.Rule_id AND Sickrule.Is_deleted = 0
                  INNER JOIN Capspay.Ps_pay_sheet sheet ON Sheet.Eor_employee_id = Stapd.Eor_employee_id
                  INNER JOIN Capspay.Pr_invoice_group ig ON Ig.Invoice_group_id = Sheet.Invoice_group_id
                                                            AND Ig.Client_id = Stapd.Client_id
                  WHERE      Sheet.Is_deleted = 0
                             AND Ig.Is_deleted = 0
							 AND Stapd.Is_deleted = 0
                             AND Sheet.Pay_sheet_id = @P_Pay_Sheet_Id
							 AND Stapd.Last_paid_date < Sheet.Pay_date
							 AND Sickrule.Is_show_on_check_stub = 1
							 AND Stapd.Work_state IN (SELECT DISTINCT SUBSTRING(Work_state, 0, 3) FROM #tworking)
							 AND (Stapd.City IN (SELECT DISTINCT City FROM #tworking ) OR Stapd.City ='')
							 AND Stapd.Work_state NOT IN ('OR','NY')
                  GROUP      BY                   Sheet.Eor_employee_id,
                   Ig.Client_id,
				   Work_state,
                   Stapd.City,
                   Stapd.Rule_id) t1 ON T1.Employee_accrual_id = Stapd.Processeed_history_id AND Stapd.Is_eligible = 1
				   INNER JOIN  Capspay.Sick_time_accrual_rule sick ON Sick.Rule_id = Stapd.Rule_id AND ISNULL(Sick.City,'') = ISNULL(Stapd.City ,'') AND Sick.Is_deleted =0
				   GROUP BY Stapd.Work_state,Stapd.City,Stapd.Rule_id
	
	INSERT INTO #taccrual
				(Employee_accrual_id,
				 Work_state,
				 City,
				 Hours)
	SELECT Employee_accrual_id,
		   Work_state,
		   City,
		   Hours
	FROM   #taccrual2 ORDER BY Work_state
		  
=======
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
>>>>>>> 0c6f5ec1a7... re #3714 Changes for Available Balance cap on Checks

<<<<<<< HEAD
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
>>>>>>> 8312c296d6... re #3714 Changes for Available Balance cap on Checks

      UPDATE #taccrual
      SET    row_num = IIF((table_id % 3) != 0, table_id % 3, 3)
||||||| parent of 0c6f5ec1a7... re #3714 Changes for Available Balance cap on Checks
      UPDATE #taccrual
      SET    Row_num = IIF((Table_id % 3) != 0, Table_id % 3, 3)

=======
      UPDATE #taccrual
      SET    row_num = IIF((table_id % 3) != 0, table_id % 3, 3)
>>>>>>> 0c6f5ec1a7... re #3714 Changes for Available Balance cap on Checks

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
      LEFT OUTER JOIN #taccrual a4 ON A1.table_id = A4.table_id - 3
                                      AND A1.row_num = A4.row_num - 3
      LEFT OUTER JOIN #taccrual a5 ON A1.table_id = A5.table_id - 4
                                      AND A1.row_num = A5.row_num - 4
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
<<<<<<< HEAD
<<<<<<< HEAD
        is_accrual,
        work_start_date,
        timecard_gross_id
	 OFFSET  @V_Offset ROWS  FETCH NEXT  @V_Return_Rows ROWS ONLY
||||||| parent of 8312c296d6... re #3714 Changes for Available Balance cap on Checks
        Is_accrual,
        Work_start_date,
        Timecard_gross_id
	 OFFSET  @V_Offset ROWS  FETCH NEXT  @V_Return_Rows ROWS ONLY
=======
        is_accrual,
        work_start_date,
        timecard_gross_id

      OFFSET  @V_Offset ROWS  FETCH NEXT  @V_Return_Rows ROWS ONLY
>>>>>>> 8312c296d6... re #3714 Changes for Available Balance cap on Checks
||||||| parent of 0c6f5ec1a7... re #3714 Changes for Available Balance cap on Checks
        Is_accrual,
        Work_start_date,
        Timecard_gross_id
	 OFFSET  @V_Offset ROWS  FETCH NEXT  @V_Return_Rows ROWS ONLY
=======
        is_accrual,
        work_start_date,
        timecard_gross_id

      OFFSET  @V_Offset ROWS  FETCH NEXT  @V_Return_Rows ROWS ONLY
>>>>>>> 0c6f5ec1a7... re #3714 Changes for Available Balance cap on Checks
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
