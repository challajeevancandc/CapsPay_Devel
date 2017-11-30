CREATE PROCEDURE [CapsPay].[rp_print_pr_checks_earnings] @P_Pay_Sheet_Id              BIGINT,
                                                         @P_Is_Separate_Expense_Check BIT,
                                                         @P_Void_Status               INT,
                                                         @P_Return_Rows               BIGINT,
                                                         @P_Check_Page                BIGINT
AS
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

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
             SELECT          Tcg.Timecard_gross_id,
                             Tch.Batch_id,
                             Tcg.Pay_type_id,
                             Loc.Location_id,
							 Proj_loc.Project_location_id,
                             Tch.Timecard_header_id,
                             Tcg.Is_expense,
                             Tcg.Is_taxable,
                             Un.Union_id,
                             Sched_occ.[description] AS Occ_desc,
                             isnull(Tcg.Work_start_date, Tcd.G_date) AS Work_start_date,
                             isnull(Tcg.Work_end_date, Tcd.G_date) AS Work_end_date,
                             Tcg.Work_state,
                             COALESCE(Tcg.Tk1_val, Tcd.Tk1_val, Tch_tk.Tk1_val) AS Tk1_val,
                             Tcg.G_calc_pay_rate AS Calc_rate,
                             Tcg.G_hours AS Pay_units,
                             Tcg.G_gross AS Pay_amount,
                             Tcg.G_pension_hours AS Pension_hours,
                             Tcg.Scale,
                             Tch.Pay_sheet_id,
                             Tcg.Is_hide_rate
             FROM            Capspay.Tc_timecard_header tch ( Nolock )
             INNER JOIN      Capspay.Tc_timecard_day tcd ON Tcd.Timecard_header_id = Tch.Timecard_header_id
                                                            AND Tcd.Is_deleted = 0
             INNER JOIN      Capspay.Tc_timecard_gross tcg ( Nolock ) ON Tcg.Timecard_header_id = Tch.Timecard_header_id
                                                                         AND Tcd.Timecard_day_id = Tcg.Timecard_day_id
                                                                         AND Tcg.Is_deleted = 0
             INNER JOIN      Capspay.Em_occupation occ ( Nolock ) ON Occ.Occupation_id = COALESCE(Tcg.Occupation_id, Tcd.Occupation_id, Tch.Occupation_id)
                                                                  --   AND occ.is_deleted = 0
             INNER JOIN      Capspay.Hg_schedule_occupation sched_occ ( Nolock ) ON Sched_occ.Schedule_occupation_id = Occ.Schedule_occupation_id
                                                                                    AND Sched_occ.Is_deleted = 0
             INNER JOIN      Capspay.Ax_union_local un ( Nolock ) ON Un.Union_local_id = isnull(Tcg.Union_local_id, Tch.Union_local_id)
                                                                     AND Un.Is_deleted = 0
             INNER JOIN      Capspay.Cl_project_location proj_loc (Nolock) ON Proj_loc.Project_location_id = COALESCE(Tcg.Project_location_id, Tcd.Project_location_id, Tch.Project_location_id)
             INNER JOIN      Capspay.Su_location loc (Nolock) ON Loc.Location_id = COALESCE(Proj_loc.Location_id, Tcd.Location_id)
                                                                 AND Loc.Is_deleted = 0
             LEFT OUTER JOIN Capspay.Tc_timecard_header_tk tch_tk ( Nolock ) ON Tch_tk.Timecard_header_id = Tch.Timecard_header_id
                                                                                AND Tch_tk.Is_deleted = 0
             WHERE           Tch.Is_deleted = 0
                             AND Tch.Pay_sheet_id = @P_Pay_Sheet_Id
             UNION ALL
             SELECT          Tcg.Timecard_gross_id,
                             Tch.Batch_id,
                             Tcg.Pay_type_id,
                             Loc.Location_id,
							 Proj_loc.Project_location_id,
                             Tch.Timecard_header_id,
                             Tcg.Is_expense,
                             Tcg.Is_taxable,
                             Un.Union_id,
                             Sched_occ.[description] AS Occ_desc,
                             Tcg.Work_start_date AS Work_start_date,
                             Tcg.Work_end_date AS Work_end_date,
                             Tcg.Work_state,
                             COALESCE(Tcg.Tk1_val, Tch_tk.Tk1_val) AS Tk1_val,
                             Tcg.G_calc_pay_rate AS Calc_rate,
                             Tcg.G_hours AS Pay_units,
                             Tcg.G_gross AS Pay_amount,
                             Tcg.G_pension_hours AS Pension_hours,
                             Tcg.Scale,
                             Tch.Pay_sheet_id,
                             Tcg.Is_hide_rate
             FROM            Capspay.Tc_timecard_header tch ( Nolock )
             INNER JOIN      Capspay.Tc_timecard_gross tcg ( Nolock ) ON Tcg.Timecard_header_id = Tch.Timecard_header_id
                                                                         AND Tcg.Is_deleted = 0
             INNER JOIN      Capspay.Em_occupation occ ( Nolock ) ON Occ.Occupation_id = COALESCE(Tcg.Occupation_id, Tch.Occupation_id)
                                                                     --AND occ.is_deleted = 0
             INNER JOIN      Capspay.Hg_schedule_occupation sched_occ ( Nolock ) ON Sched_occ.Schedule_occupation_id = Occ.Schedule_occupation_id
                                                                                    AND Sched_occ.Is_deleted = 0
             INNER JOIN      Capspay.Ax_union_local un ( Nolock ) ON Un.Union_local_id = isnull(Tcg.Union_local_id, Tch.Union_local_id)
                                                                     AND Un.Is_deleted = 0
             INNER JOIN      Capspay.Cl_project_location proj_loc (Nolock) ON Proj_loc.Project_location_id = isnull(Tcg.Project_location_id, Tch.Project_location_id)
             INNER JOIN      Capspay.Su_location loc (Nolock) ON Loc.Location_id = Proj_loc.Location_id
                                                                 AND Loc.Is_deleted = 0
             LEFT OUTER JOIN Capspay.Tc_timecard_header_tk tch_tk ( Nolock ) ON Tch_tk.Timecard_header_id = Tch.Timecard_header_id
                                                                                AND Tch_tk.Is_deleted = 0
             WHERE           Tch.Is_deleted = 0
                             AND Tcg.Timecard_day_id IS NULL
                             AND Tch.Pay_sheet_id = @P_Pay_Sheet_Id
             --Expenses
             UNION ALL
             SELECT          NULL AS Timecard_gross_id,
                             Tch.Batch_id,
                             Tce.Pay_type_id,
                             Loc.Location_id,
							 Proj_loc.Project_location_id,
                             Tch.Timecard_header_id,
                             Tce.Is_expense,
                             Tce.Is_taxable,
                             Un.Union_id,
                             Sched_occ.[description] AS Occ_desc,
                             Tce.Expense_date AS Work_start_date,
                             Tce.Expense_date AS Work_end_date,
                             Loc.Loc_state AS Work_state,
                             COALESCE(Tce.Tk1_val, Tch_tk.Tk1_val) AS Tk1_val,
                             Tce.Expense_rate AS Calc_rate,
                             Tce.Expense_quantity AS Pay_units,
                             Tce.Expense_amount AS Pay_amount,
                             iif(Tce.Is_fringeable = 1, iif(Tce.Expense_quantity = 0, 1.0, Tce.Expense_quantity), 0) AS Pension_hours,
                             Scale AS Scale,
                             Tch.Pay_sheet_id,
                             0 AS Is_hide_rate
             FROM            Capspay.Tc_timecard_header tch ( Nolock )
             INNER JOIN      Capspay.Tc_expense tce ( Nolock ) ON Tce.Timecard_header_id = Tch.Timecard_header_id
                                                                  AND Tce.Is_deleted = 0
             INNER JOIN      Capspay.Cl_project_location proj_loc ( Nolock ) ON Proj_loc.Project_location_id = isnull(Tce.Project_location_id, Tch.Project_location_id)
             INNER JOIN      Capspay.Su_location loc ( Nolock ) ON Loc.Location_id = COALESCE(Tce.Location_id, Proj_loc.Location_id, Tch.Location_id)
                                                                   AND Loc.Is_deleted = 0
             INNER JOIN      Capspay.Em_occupation occ ( Nolock ) ON Occ.Occupation_id = Tch.Occupation_id
             INNER JOIN      Capspay.Hg_schedule_occupation sched_occ ( Nolock ) ON Sched_occ.Schedule_occupation_id = Occ.Schedule_occupation_id
                                                                                    AND Sched_occ.Is_deleted = 0
             INNER JOIN      Capspay.Ax_union_local un ( Nolock ) ON Un.Union_local_id = Tch.Union_local_id
                                                                     AND Un.Is_deleted = 0
             LEFT OUTER JOIN Capspay.Tc_timecard_header_tk tch_tk ( Nolock ) ON Tch_tk.Timecard_header_id = Tch.Timecard_header_id
                                                                                AND Tch_tk.Is_deleted = 0
             WHERE           Tch.Is_deleted = 0
                             AND Tch.Pay_sheet_id = @P_Pay_Sheet_Id
                             AND isnull(Tch.Timecard_type_id, 0) != 5
              --Other Pay
              UNION ALL
              SELECT          NULL AS Timecard_gross_id,
                              Tch.Batch_id,
                              Tco.Pay_type_id,
                              Loc.Location_id,
							  Proj_loc.Project_location_id,
                              Tch.Timecard_header_id,
                              Tco.Is_expense,
                              Tco.Is_taxable,
                              Un.Union_id,
                              Sched_occ.[description] AS Occ_desc,
                              Tco.Other_pay_date AS Work_start_date,
                              Tco.Other_pay_date AS Work_end_date,
                              Loc.Loc_state AS Work_state,
                              COALESCE(Tco.Tk1_val, Tch_tk.Tk1_val) AS Tk1_val,
                              Tco.Other_pay_rate AS Calc_rate,
                              Tco.Other_pay_quantity AS Pay_units,
                              Tco.Other_pay_total_gross AS Pay_amount,
                              iif(Tco.Is_fringeable = 1, iif(Tco.Other_pay_quantity = 0, 1.0, Tco.Other_pay_quantity), 0) AS Pension_hours,
                              Scale AS Scale,
                              Tch.Pay_sheet_id,
                              0 AS Is_hide_rate
              FROM            Capspay.Tc_timecard_header tch ( Nolock )
              INNER JOIN      Capspay.Tc_other_pay tco ( Nolock ) ON Tco.Timecard_header_id = Tch.Timecard_header_id
                                                                     AND Tco.Is_deleted = 0
              INNER JOIN      Capspay.Em_occupation occ ( Nolock ) ON Occ.Occupation_id = Tch.Occupation_id
              INNER JOIN      Capspay.Hg_schedule_occupation sched_occ ( Nolock ) ON Sched_occ.Schedule_occupation_id = Occ.Schedule_occupation_id
                                                                                     AND Sched_occ.Is_deleted = 0
              INNER JOIN      Capspay.Cl_project_location proj_loc ( Nolock ) ON Proj_loc.Project_location_id = Tch.Project_location_id
              INNER JOIN      Capspay.Su_location loc ( Nolock ) ON Loc.Location_id = Proj_loc.Location_id
                                                                    AND Loc.Is_deleted = 0
              INNER JOIN      Capspay.Ax_union_local un ( Nolock ) ON Un.Union_local_id = Tch.Union_local_id
                                                                      AND Un.Is_deleted = 0
              LEFT OUTER JOIN Capspay.Tc_timecard_header_tk tch_tk ( Nolock ) ON Tch_tk.Timecard_header_id = Tch.Timecard_header_id
                                                                                 AND Tch_tk.Is_deleted = 0
              WHERE           Tch.Is_deleted = 0
                              AND Tch.Pay_sheet_id = @P_Pay_Sheet_Id
                              AND isnull(Tch.Timecard_type_id, 0) != 5) AS A;

      CREATE INDEX Ix_#tmp_gross_lines_batch_id
        ON #tmp_gross_lines(Batch_id)

      CREATE INDEX Ix_#tmp_gross_lines_pay_type_id
        ON #tmp_gross_lines(Pay_type_id)

      CREATE INDEX Ix_#tmp_gross_lines_location_id
        ON #tmp_gross_lines(Location_id)

      CREATE INDEX Ix_#tmp_gross_lines_timecard_header_id
        ON #tmp_gross_lines(Timecard_header_id)

      CREATE INDEX Ix_#tmp_gross_lines_pay_sheet_id
        ON #tmp_gross_lines(Pay_sheet_id)

      CREATE TABLE #tworking
        (
           Pay_sheet_id             BIGINT,
           Timecard_gross_id        BIGINT,
           Work_start_date          DATE,
           Work_end_date            DATE,
           Union_number             VARCHAR(50),
           Work_state               VARCHAR(20),
		   City						VARCHAR(20),
           Earnings_description     VARCHAR(100),
           Tk1_name                 VARCHAR(50),
           Tk1_val                  VARCHAR(250),
           Units                    DECIMAL(18, 2),
           Pen_units                DECIMAL(18, 2),
           Rate                     DECIMAL(18, 6),
           Earnings_amount          DECIMAL(18, 2),
           Client_check_stub_detail VARCHAR(15),
           Eor_id                   BIGINT,
           Cost_group_id            BIGINT,
           Pay_card_gross_tk1_val   VARCHAR(20),
           Is_hide_rate             TINYINT DEFAULT '0',
           Is_accrual               TINYINT DEFAULT '0',
           Pay_date                 DATE,
           Work_state1              VARCHAR(50),
           City1                    VARCHAR(100),
           Hours1                   DECIMAL(8, 2),
           Work_state2              VARCHAR(50),
           City2                    VARCHAR(100),
           Hours2                   DECIMAL(8, 2),
           Work_state3              VARCHAR(50),
           City3                    VARCHAR(100),
           Hours3                   DECIMAL(8, 2)
        )

      CREATE TABLE #taccrual
        (
           Table_id            INT IDENTITY,
           Employee_accrual_id BIGINT,
           Work_state          VARCHAR(50),
           City                VARCHAR(100),
           Hours               DECIMAL(8, 2),
           Row_num             INT
        )
      CREATE TABLE #taccrual2
        (
           Employee_accrual_id BIGINT,
           Work_state          VARCHAR(50),
           City                VARCHAR(100),
           Hours               DECIMAL(8, 2),
           Rule_id             INT
        )
      -- We need this here because when running report, crystal does a database verify
      -- with all NULL parameters and it takes a long time if this code isn't here
      IF @P_Pay_Sheet_Id IS NULL
        BEGIN
            SELECT Work_start_date,
                   Work_end_date,
                   Union_number,
                   Work_state,
                   Earnings_description,
                   Tk1_name,
                   Tk1_val,
                   Units,
                   Pen_units,
                   Rate,
                   Earnings_amount,
                   Is_hide_rate
            FROM   #tworking

            RETURN
        END

      INSERT INTO #tworking
                  (Pay_sheet_id,
                   Timecard_gross_id,
                   Work_start_date,
                   Work_end_date,
                   Union_number,
                   Work_state,
				   City,
                   Earnings_description,
                   Tk1_name,
                   Tk1_val,
                   Units,
                   Pen_units,
                   Rate,
                   Earnings_amount,
                   Client_check_stub_detail,
                   Eor_id,
                   Cost_group_id,
                   Pay_card_gross_tk1_val,
                   Is_hide_rate)
      SELECT     Tcg.Pay_sheet_id,
                 Tcg.Timecard_gross_id,
                 Tcg.Work_start_date,
                 Tcg.Work_end_date,
                 Tcg.Union_id AS Union_number,
                 Loc.Loc_code AS Work_state,
				 Szip.City AS City,
                 concat(RTRIM(Tcg.Occ_desc), '-', Pt.Description) AS Earnings_description,
                 '' AS Tk1_name,
                 '' AS Tk1_val,
                 Tcg.Pay_units AS Units,
                 Tcg.Pension_hours AS Pen_units,
                 (CASE
                    WHEN Tcg.Scale = 1 THEN
                      Tcg.Calc_rate
                    ELSE
                      (Tcg.Calc_rate * Tcg.Scale)
                  END) AS Rate,
                 Tcg.Pay_amount AS Earnings_amount,
                 Cl.Check_stub_detail AS Client_check_stub_detail,
                 Ig.Eor_id,
                 Cl.Cost_group_id,
                 Tcg.Tk1_val AS Pay_card_gross_tk1_val,
                 Tcg.Is_hide_rate
      FROM       #tmp_gross_lines tcg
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
                 AND (@P_Void_Status IS NULL
                       OR @P_Void_Status = isnull(Tcha.Is_void_check, 0))
                 AND (@P_Is_Separate_Expense_Check IS NULL
                       OR (@P_Is_Separate_Expense_Check = 1
                           AND (Tcg.Is_expense = 1
                                AND Tcg.Is_taxable = 0))
                       OR (@P_Is_Separate_Expense_Check = 0
                           AND NOT (Tcg.Is_expense = 1
                                    AND Tcg.Is_taxable = 0)))
      IF EXISTS(SELECT 1
                FROM   #tworking
                WHERE  Client_check_stub_detail = 'dailycc')
        UPDATE #tworking
        SET    Tk1_name = 'Event',
               Tk1_val = Cost_group_detail.Description
        FROM   #tworking
               INNER JOIN Capspay.Cc_cost_code cost_code ON Cost_code.Eor_id = #tworking.Eor_id
                                                            AND isnull(Cost_code.Tk1_val, '') = isnull(#tworking.Pay_card_gross_tk1_val, '')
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


       INSERT INTO #taccrual2
                  (Employee_accrual_id,
                   Work_state,
                   City,
                   Hours,Rule_id)
		SELECT MAX(Stapd.Processeed_history_id) AS Employee_accrual_id,
			   Stapd.Work_state,
			   Stapd.City,
			   SUM((iif(((Stapd.Prev_year_sick_time_available
						  + Stapd.Total_sick_time_availble) > isnull(Sick.Available_balance_cap, 0.00)
						 AND Sick.Available_balance_cap != 0), Sick.Available_balance_cap - Stapd.Total_sick_time_taken, Stapd.Prev_year_sick_time_available
																														 + Stapd.Total_sick_time_availble - Stapd.Total_sick_time_taken))) AS Hours,
			   Stapd.Rule_id
		FROM   Capspay.Sick_time_accrual_processed_history_data stapd

	  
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
                  GROUP      BY
                   Sheet.Eor_employee_id,
                   Ig.Client_id,
				   Work_state,
                   Stapd.City,
                   Stapd.Rule_id) t1 ON T1.Employee_accrual_id = Stapd.Processeed_history_id AND Stapd.Is_eligible = 1
				   INNER JOIN  Capspay.Sick_time_accrual_rule sick ON Sick.Rule_id = Stapd.Rule_id AND isnull(Sick.City,'') = isnull(Stapd.City ,'') AND Sick.Is_deleted =0
				   GROUP BY Stapd.Work_state,Stapd.City,Stapd.Rule_id
		SELECT T1.Hours AS Hours,
			   T1.Employee_accrual_id AS Employee_accrual_id,
			   T1.Work_state,
			   T1.City
		INTO   #taccrual3
		FROM   #taccrual2 t1
		JOIN   (SELECT MAX(Hours) AS Hours,
					   Work_state
				FROM   #taccrual2
				WHERE  Work_state IS NOT NULL
				GROUP  BY
				 Work_state) AS A ON A.Hours = T1.Hours
									 AND A.Work_state = T1.Work_state
		WHERE  T1.Work_state IS NOT NULL

		DELETE #taccrual2
		WHERE  Employee_accrual_id NOT IN(SELECT T.Employee_accrual_id
										  FROM   (SELECT T1.Hours AS Hours,
														 T1.Employee_accrual_id AS Employee_accrual_id,
														 T1.Work_state
												  FROM   #taccrual2 t1
												  JOIN   (SELECT DISTINCT
                                                                 A.*
                                                          FROM   (SELECT DISTINCT
                                                                         isnull(C.Work_state, B.Work_state) AS Work_state,
                                                                         iif(B.Hours > C.Hours, B.Hours, C.Hours) AS Hours
                                                                  FROM   #taccrual2 b
                                                                  JOIN   #taccrual2 c ON C.Work_state = B.Work_state
                                                                  WHERE  B.City = ''
                                                                         AND C.City != ''
                                                                  UNION ALL
                                                                  SELECT DISTINCT
                                                                         Work_state,
                                                                         Hours
                                                                  FROM   #taccrual2
                                                                  WHERE  (SELECT COUNT(*)
                                                                          FROM   #taccrual2) = 1
                                                                  UNION ALL
                                                                  SELECT DISTINCT
                                                                         B.Work_state,
                                                                         B.Hours AS Hours
                                                                  FROM   #taccrual2 b
                                                                  JOIN   #taccrual2 c ON C.Work_state != B.Work_state
                                                                  WHERE  B.City != ''
                                                                         AND C.City = ''
                                                                  --       AND B.Work_state != 'CA'
                                                                  --UNION ALL
                                                                  --SELECT DISTINCT
                                                                  --       B.Work_state,
                                                                  --       B.Hours AS Hours
                                                                  --FROM   #taccrual2 b
                                                                  --JOIN   #taccrual2 c ON C.Work_state != B.Work_state
                                                                  --WHERE  B.City = ''
                                                                  --UNION ALL
                                                                  --SELECT DISTINCT
                                                                  --       B.Work_state,
                                                                  --       B.Hours AS Hours
                                                                  --FROM   #taccrual2 b
                                                                  --JOIN   #taccrual2 c ON C.Work_state != B.Work_state
                                                                  --WHERE  B.City != ''
                                                                  --       AND B.Work_state != 'CA'
																  ) a) AS A ON A.Hours = T1.Hours
																			   AND A.Work_state = T1.Work_state
												  WHERE  T1.Work_state IS NOT NULL
												 )t
										  WHERE  T.Employee_accrual_id NOT IN (SELECT     T1.Employee_accrual_id
																			   FROM       #taccrual2 t1
																			   INNER JOIN (SELECT Work_state
																						   FROM   #taccrual3
																						   GROUP  BY
																							Work_state
																						   HAVING
																							COUNT(Employee_accrual_id) = 2) AS T2 ON isnull(T2.Work_state, '') = T1.Work_state
																																	 AND T1.City = ''
																			   UNION ALL
																			   SELECT     T1.Employee_accrual_id
																			   FROM       #taccrual2 t1
																			   INNER JOIN (SELECT Work_state
																						   FROM   #taccrual3
																						   GROUP  BY
																							Work_state
																						   HAVING
																							COUNT(Employee_accrual_id) = 3) AS T2 ON isnull(T2.Work_state, '') = T1.Work_state
																																	 AND T1.City != ''))
	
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
		  

      UPDATE #taccrual
      SET    Row_num = iif((Table_id % 3) != 0, Table_id % 3, 3)


      IF EXISTS(SELECT 1
                FROM   #taccrual)
        BEGIN
            INSERT INTO #tworking
                        (Is_accrual)
            SELECT 1
            UNION ALL
            SELECT 1;

            INSERT INTO #tworking
                        (Is_accrual,
                         Pay_date)
            SELECT 1,
                   Pay_date
            FROM   Capspay.Ps_pay_sheet
            WHERE  Pay_sheet_id = @P_Pay_Sheet_Id
        END

      INSERT INTO #tworking
                  (Is_accrual,
                   Work_state1,
                   City1,
                   Hours1,
                   Work_state2,
                   City2,
                   Hours2,
                   Work_state3,
                   City3,
                   Hours3)
      SELECT          1,
                      A1.Work_state,
                      A1.City,
                      A1.Hours,
                      A2.Work_state,
                      A2.City,
                      A2.Hours,
                      A3.Work_state,
                      A3.City,
                      A3.Hours
      FROM            #taccrual a1
      LEFT OUTER JOIN #taccrual a2 ON A1.Table_id = A2.Table_id - 1
                                      AND A1.Row_num = A2.Row_num - 1
      LEFT OUTER JOIN #taccrual a3 ON A1.Table_id = A3.Table_id - 2
                                      AND A1.Row_num = A3.Row_num - 2
	  LEFT OUTER JOIN #taccrual a4 ON A1.Table_id = A4.Table_id - 3
                                      AND A1.Row_num = A4.Row_num - 3
	  LEFT OUTER JOIN #taccrual a5 ON A1.Table_id = A5.Table_id - 4
                                      AND A1.Row_num = A5.Row_num - 4
      WHERE           A1.Row_num = 1;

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

      SELECT Work_start_date,
             Work_end_date,
             Union_number,
             Work_state,
             Earnings_description,
             Tk1_name,
             Tk1_val,
             Units,
             Pen_units,
             Rate,
             Earnings_amount,
             Is_hide_rate,
             Is_accrual,
             Pay_date,
             Work_state1,
             City1,
             Hours1,
             Work_state2,
             City2,
             Hours2,
             Work_state3,
             City3,
             Hours3
      FROM   #tworking
      ORDER  BY
        Is_accrual,
        Work_start_date,
        Timecard_gross_id
	 Offset  @V_Offset Rows  FETCH Next  @V_Return_Rows Rows Only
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
