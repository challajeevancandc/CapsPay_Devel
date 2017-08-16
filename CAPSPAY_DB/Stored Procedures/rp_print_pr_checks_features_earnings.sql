SET QUOTED_IDENTIFIER ON;

GO

SET ANSI_NULLS ON;

GO

CREATE PROCEDURE [CapsPay].[rp_print_pr_checks_features_earnings]
    (
        @P_Pay_Sheet_Id BIGINT ,
        @P_Is_Separate_Expense_Check BIT ,
        @P_Void_Status INT ,
        @P_Return_Rows BIGINT ,
        @P_Check_Page BIGINT
    )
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

        IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
            DROP TABLE #tworking;

        IF OBJECT_ID('tempdb..#tWorkingt') IS NOT NULL
            DROP TABLE #tworkingt;

        IF OBJECT_ID('tempdb..#working_table') IS NOT NULL
            DROP TABLE #working_table;

        IF OBJECT_ID('tempdb..#tWorkingCons') IS NOT NULL
            DROP TABLE #tworkingcons;

        IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
            DROP TABLE #tmp_gross_lines;

        ----------------------------------------------------------------------------------------------------
        SELECT *
        INTO   #tmp_gross_lines
        FROM   (
                   --Gross
                   SELECT tcg.Timecard_Gross_Id ,
                          tcg.Pay_Type ,
                          NULL AS Timecard_Expense_Id ,
                          tch.Batch_Id ,
                          tcg.Pay_Type_Id ,
                          loc.Location_Id ,
                          tch.Timecard_Header_Id ,
                          tcg.Is_Expense ,
                          tcg.Is_Taxable ,
                          un.Union_Id ,
                          sched_occ.[Description] AS occ_desc ,
                          ISNULL(tcg.Work_Start_Date, tcd.G_Date) AS Work_Start_Date ,
                          ISNULL(tcg.Work_End_Date, tcd.G_Date) AS Work_End_Date ,
                          tcg.Work_State ,
                          COALESCE(tcg.Tk1_Val, tcd.Tk1_Val, tch_tk.Tk1_Val) AS tk1_val ,
                          tcg.G_Calc_Pay_Rate AS calc_rate ,
                          tcg.G_Hours AS pay_units ,
                          tcg.G_Gross AS pay_amount ,
                          tcg.G_Pension_Hours AS pension_hours ,
                          tcg.Scale ,
                          tch.Pay_Sheet_Id ,
                          tcg.Is_Hide_Rate
                   FROM   CapsPay.Tc_Timecard_Header tch ( NOLOCK )
                          INNER JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                    AND tcd.Is_Deleted = 0
                          INNER JOIN CapsPay.Tc_Timecard_Gross tcg ( NOLOCK ) ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                                 AND tcd.Timecard_Day_Id = tcg.Timecard_Day_Id
                                                                                 AND tcg.Is_Deleted = 0
                          INNER JOIN CapsPay.Em_Occupation occ ( NOLOCK ) ON occ.Occupation_Id = COALESCE(tcg.Occupation_Id, tcd.Occupation_Id, tch.Occupation_Id)
                                                                             AND occ.Is_Deleted = 0
                          INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
                                                                                            AND sched_occ.Is_Deleted = 0
                          INNER JOIN CapsPay.Ax_Union_Local un ( NOLOCK ) ON un.Union_Local_Id = ISNULL(
                                                                                                           tcg.Union_Local_Id ,
                                                                                                           tch.Union_Local_Id
                                                                                                       )
                                                                             AND un.Is_Deleted = 0
                          INNER JOIN CapsPay.Cl_Project_Location proj_loc ( NOLOCK ) ON proj_loc.Project_Location_Id = COALESCE(tcg.Project_Location_Id, tcd.Project_Location_Id, tch.Project_Location_Id)
                                                                                        AND proj_loc.Is_Deleted = 0
                          INNER JOIN CapsPay.Su_Location loc ( NOLOCK ) ON loc.Location_Id = COALESCE(proj_loc.Location_Id, tcd.Location_Id)
                                                                           AND loc.Is_Deleted = 0
                          LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Tk tch_tk ( NOLOCK ) ON tch_tk.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                                             AND tch_tk.Is_Deleted = 0
                   WHERE  tch.Is_Deleted = 0
<<<<<<< .mine
                          AND tch.Pay_Sheet_Id = @P_Pay_Sheet_Id
                   UNION ALL
                   SELECT tcg.Timecard_Gross_Id ,
                          tcg.Pay_Type ,
                          NULL AS Timecard_Expense_Id ,
                          tch.Batch_Id ,
                          tcg.Pay_Type_Id ,
                          loc.Location_Id ,
                          tch.Timecard_Header_Id ,
                          tcg.Is_Expense ,
                          tcg.Is_Taxable ,
                          un.Union_Id ,
                          sched_occ.[Description] AS occ_desc ,
                          tcg.Work_Start_Date AS Work_Start_Date ,
                          tcg.Work_End_Date AS Work_End_Date ,
                          tcg.Work_State ,
                          COALESCE(tcg.Tk1_Val, tch_tk.Tk1_Val) AS tk1_val ,
                          tcg.G_Calc_Pay_Rate AS calc_rate ,
                          tcg.G_Hours AS pay_units ,
                          tcg.G_Gross AS pay_amount ,
                          tcg.G_Pension_Hours AS pension_hours ,
                          tcg.Scale ,
                          tch.Pay_Sheet_Id ,
                          tcg.Is_Hide_Rate
                   FROM   CapsPay.Tc_Timecard_Header tch ( NOLOCK )
                          INNER JOIN CapsPay.Tc_Timecard_Gross tcg ( NOLOCK ) ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                                 AND tcg.Is_Deleted = 0
                          INNER JOIN CapsPay.Em_Occupation occ ( NOLOCK ) ON occ.Occupation_Id = COALESCE(tcg.Occupation_Id, tch.Occupation_Id)
                                                                             AND occ.Is_Deleted = 0
                          INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
                                                                                            AND sched_occ.Is_Deleted = 0
                          INNER JOIN CapsPay.Ax_Union_Local un ( NOLOCK ) ON un.Union_Local_Id = ISNULL(
                                                                                                           tcg.Union_Local_Id ,
                                                                                                           tch.Union_Local_Id
                                                                                                       )
                                                                             AND un.Is_Deleted = 0
                          INNER JOIN CapsPay.Cl_Project_Location proj_loc ( NOLOCK ) ON proj_loc.Project_Location_Id = ISNULL(
                                                                                                                                 tcg.Project_Location_Id ,
                                                                                                                                 tch.Project_Location_Id
                                                                                                                             )
                                                                                        AND proj_loc.Is_Deleted = 0
                          INNER JOIN CapsPay.Su_Location loc ( NOLOCK ) ON loc.Location_Id = proj_loc.Location_Id
                                                                           AND loc.Is_Deleted = 0
                          LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Tk tch_tk ( NOLOCK ) ON tch_tk.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                                             AND tch_tk.Is_Deleted = 0
                   WHERE  tch.Is_Deleted = 0
                          AND tcg.Timecard_Day_Id IS NULL
                          AND tch.Pay_Sheet_Id = @P_Pay_Sheet_Id
||||||| .r10083
                          AND tch.Pay_Sheet_Id = @P_Pay_Sheet_Id
                   UNION ALL
                   SELECT tcg.Timecard_Gross_Id ,
                          un.Union_Id ,
                          sched_occ.[Description] AS occ_desc ,
                          tcg.Work_Start_Date AS Work_Start_Date ,
                          tcg.Work_End_Date AS Work_End_Date ,
                          tcg.Work_State ,
                          COALESCE(tcg.Tk1_Val, tch_tk.Tk1_Val) AS tk1_val ,
                          tcg.G_Calc_Pay_Rate AS calc_rate ,
                          tcg.G_Hours AS pay_units ,
                          tcg.G_Gross AS pay_amount ,
                          tcg.G_Pension_Hours AS pension_hours ,
                          tcg.Scale ,
                          tch.Pay_Sheet_Id ,
                          tcg.Is_Hide_Rate
                   FROM   CapsPay.Tc_Timecard_Header tch ( NOLOCK )
                          INNER JOIN CapsPay.Tc_Timecard_Gross tcg ( NOLOCK ) ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                                 AND tcg.Is_Deleted = 0
                          INNER JOIN CapsPay.Em_Occupation occ ( NOLOCK ) ON occ.Occupation_Id = COALESCE(tcg.Occupation_Id, tch.Occupation_Id)
                                                                             AND occ.Is_Deleted = 0
                          INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
                                                                                            AND sched_occ.Is_Deleted = 0
                          INNER JOIN CapsPay.Ax_Union_Local un ( NOLOCK ) ON un.Union_Local_Id = ISNULL(
                                                                                                           tcg.Union_Local_Id ,
                                                                                                           tch.Union_Local_Id
                                                                                                       )
                                                                             AND un.Is_Deleted = 0
                          LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Tk tch_tk ( NOLOCK ) ON tch_tk.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                                             AND tch_tk.Is_Deleted = 0
                   WHERE  tch.Is_Deleted = 0
                          AND tcg.Timecard_Day_Id IS NULL
                          AND tch.Pay_Sheet_Id = @P_Pay_Sheet_Id
=======
                          AND tch.Pay_Sheet_Id = @P_Pay_Sheet_Id                   
>>>>>>> .r10088
                   --Expenses
                   UNION ALL
                   SELECT NULL AS timecard_gross_id ,
                          exp_def.Am_Pay_Code ,
                          tce.Timecard_Expense_Id ,
                          tch.Batch_Id ,
                          tce.Pay_Type_Id ,
                          loc.Location_Id ,
                          tch.Timecard_Header_Id ,
                          tce.Is_Expense ,
                          tce.Is_Taxable ,
                          un.Union_Id ,
                          sched_occ.[Description] AS occ_desc ,
                          tce.Expense_Date AS Work_Start_Date ,
                          tce.Expense_Date AS Work_End_Date ,
                          loc.Loc_State AS work_state ,
                          COALESCE(tce.Tk1_Val, tch_tk.Tk1_Val) AS tk1_val ,
                          tce.Expense_Rate AS calc_rate ,
                          tce.Expense_Quantity AS pay_units ,
                          tce.Expense_Amount AS pay_amount ,
                          IIF(tce.Is_Fringeable = 1 ,
                              IIF(tce.Expense_Quantity = 0 ,
                                  1.0 ,
                                  tce.Expense_Quantity),
                              0) AS pension_hours ,
                          Scale AS scale ,
                          tch.Pay_Sheet_Id ,
                          0 AS is_hide_rate
                   FROM   CapsPay.Tc_Timecard_Header tch ( NOLOCK )
                          INNER JOIN CapsPay.Tc_Expense tce ( NOLOCK ) ON tce.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                          AND tce.Is_Deleted = 0
                          INNER JOIN CapsPay.Cl_Project_Location proj_loc ( NOLOCK ) ON proj_loc.Project_Location_Id = ISNULL(
                                                                                                                                 tce.Project_Location_Id ,
                                                                                                                                 tch.Project_Location_Id
                                                                                                                             )
                                                                                        AND proj_loc.Is_Deleted = 0
                          INNER JOIN CapsPay.Su_Location loc ( NOLOCK ) ON loc.Location_Id = COALESCE(tce.Location_Id, proj_loc.Location_Id, tch.Location_Id)
                                                                           AND loc.Is_Deleted = 0
                          INNER JOIN CapsPay.Em_Occupation occ ( NOLOCK ) ON occ.Occupation_Id = tch.Occupation_Id
                          INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
                                                                                            AND sched_occ.Is_Deleted = 0
                          INNER JOIN CapsPay.Ax_Union_Local un ( NOLOCK ) ON un.Union_Local_Id = tch.Union_Local_Id
                                                                             AND un.Is_Deleted = 0
                          INNER JOIN CapsPay.As_Expense_Definition exp_def ( NOLOCK ) ON exp_def.Expense_Definition_Id = tce.Expense_Definition_Id
                                                                                         AND exp_def.Is_Deleted = 0
                          LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Tk tch_tk ( NOLOCK ) ON tch_tk.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                                             AND tch_tk.Is_Deleted = 0
                   WHERE  tch.Is_Deleted = 0
                          AND tch.Pay_Sheet_Id = @P_Pay_Sheet_Id
                          AND tch.Timecard_Type_Id != 5
                   --Other Pay
                   UNION ALL
                   SELECT NULL AS timecard_gross_id ,
                          other_pay_def.Am_Pay_Code AS Pay_type ,
                          NULL AS Timecard_Expense_Id ,
                          tch.Batch_Id ,
                          tco.Pay_Type_Id ,
                          loc.Location_Id ,
                          tch.Timecard_Header_Id ,
                          tco.Is_Expense ,
                          tco.Is_Taxable ,
                          un.Union_Id ,
                          sched_occ.[Description] AS occ_desc ,
                          tco.Other_Pay_Date AS Work_Start_Date ,
                          tco.Other_Pay_Date AS Work_End_Date ,
                          loc.Loc_State AS work_state ,
                          COALESCE(tco.Tk1_Val, tch_tk.Tk1_Val) AS tk1_val ,
                          tco.Other_Pay_Rate AS calc_rate ,
                          tco.Other_Pay_Quantity AS pay_units ,
                          tco.Other_Pay_Total_Gross AS pay_amount ,
                          IIF(tco.Is_Fringeable = 1 ,
                              IIF(tco.Other_Pay_Quantity = 0 ,
                                  1.0 ,
                                  tco.Other_Pay_Quantity),
                              0) AS pension_hours ,
                          Scale AS scale ,
                          tch.Pay_Sheet_Id ,
                          0 AS is_hide_rate
                   FROM   CapsPay.Tc_Timecard_Header tch ( NOLOCK )
                          INNER JOIN CapsPay.Tc_Other_Pay tco ( NOLOCK ) ON tco.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                            AND tco.Is_Deleted = 0
                          INNER JOIN CapsPay.Em_Occupation occ ( NOLOCK ) ON occ.Occupation_Id = tch.Occupation_Id
                          INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ( NOLOCK ) ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
                                                                                            AND sched_occ.Is_Deleted = 0
                          INNER JOIN CapsPay.Cl_Project_Location proj_loc ( NOLOCK ) ON proj_loc.Project_Location_Id = tch.Project_Location_Id
                                                                                        AND proj_loc.Is_Deleted = 0
                          INNER JOIN CapsPay.Su_Location loc ( NOLOCK ) ON loc.Location_Id = proj_loc.Location_Id
                                                                           AND loc.Is_Deleted = 0
                          INNER JOIN CapsPay.Ax_Union_Local un ( NOLOCK ) ON un.Union_Local_Id = tch.Union_Local_Id
                                                                             AND un.Is_Deleted = 0
                          INNER JOIN CapsPay.As_Other_Pay_Definition other_pay_def ( NOLOCK ) ON other_pay_def.Other_Pay_Definition_Id = tco.Other_Pay_Definition_Id
                                                                                                 AND other_pay_def.Is_Deleted = 0
                          LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Tk tch_tk ( NOLOCK ) ON tch_tk.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                                             AND tch_tk.Is_Deleted = 0
                   WHERE  tch.Is_Deleted = 0
                          AND tch.Pay_Sheet_Id = @P_Pay_Sheet_Id
                          AND tch.Timecard_Type_Id != 5
               ) AS a;

        CREATE INDEX Ix_#tmp_gross_lines_batch_id
            ON #tmp_gross_lines ( Batch_Id );

        CREATE INDEX Ix_#tmp_gross_lines_pay_type_id
            ON #tmp_gross_lines ( Pay_Type_Id );

        CREATE INDEX Ix_#tmp_gross_lines_location_id
            ON #tmp_gross_lines ( Location_Id );

        CREATE INDEX Ix_#tmp_gross_lines_timecard_header_id
            ON #tmp_gross_lines ( Timecard_Header_Id );

        CREATE INDEX Ix_#tmp_gross_lines_pay_sheet_id
            ON #tmp_gross_lines ( Pay_Sheet_Id );

        CREATE TABLE #taccrual
            (
                idtable INT IDENTITY ,
                employee_accrual_id BIGINT ,
                work_state VARCHAR(50) ,
                city VARCHAR(100) ,
                hours DECIMAL(8, 2) ,
                row_num INT
            );

        CREATE TABLE #tworking
            (
                pay_sheet_id BIGINT ,
                timecard_gross_id BIGINT ,
                work_start_date DATE ,
                work_end_date DATE ,
                union_number VARCHAR(50) ,
                work_state VARCHAR(20) ,
                sort_order SMALLINT ,
                earnings_description VARCHAR(128) ,
                tk1_name VARCHAR(50) ,
                tk1_val VARCHAR(250) ,
                units DECIMAL(18, 2) ,
                pen_units DECIMAL(18, 2) ,
                rate DECIMAL(20, 6) ,
                is_hide_rate SMALLINT ,
                earnings_amount DECIMAL(20, 6) ,
                client_check_stub_detail VARCHAR(15) ,
                eor_id BIGINT ,
                cost_group_id BIGINT ,
                pay_card_gross_tk1_val VARCHAR(20) ,
                is_negative_adjustment SMALLINT
            );

        CREATE INDEX Ix_tworking
            ON #tworking
            (
                timecard_gross_id ,
                work_start_date ,
                work_end_date ,
                union_number ,
                work_state ,
                earnings_description
            );

        CREATE TABLE #tworkingt
            (
                table_id INT IDENTITY ,
                consecutive_group_id BIGINT ,
                prev_work_end_date DATE ,
                pay_sheet_id BIGINT ,
                timecard_gross_id BIGINT ,
                work_start_date DATE ,
                work_end_date DATE ,
                union_number VARCHAR(50) ,
                work_state VARCHAR(20) ,
                sort_order SMALLINT ,
                earnings_description VARCHAR(128) ,
                tk1_name VARCHAR(50) ,
                tk1_val VARCHAR(250) ,
                units DECIMAL(18, 2) ,
                pen_units DECIMAL(18, 2) ,
                rate DECIMAL(20, 6) ,
                is_hide_rate SMALLINT ,
                earnings_amount DECIMAL(20, 6) ,
                client_check_stub_detail VARCHAR(15) ,
                eor_id BIGINT ,
                cost_group_id BIGINT ,
                pay_card_gross_tk1_val VARCHAR(20) ,
                is_negative_adjustment SMALLINT
            );

        CREATE INDEX Ix_tworkingt
            ON #tworkingt
            (
                timecard_gross_id ,
                prev_work_end_date ,
                work_start_date ,
                work_end_date ,
                union_number ,
                work_state ,
                earnings_description
            );

        CREATE TABLE #working_table
            (
                table_id INT ,
                consecutive_sets_id INT ,
                consecutive_subset_id INT ,
                consecutive_group_calc_id INT ,
                prev_work_end_date DATE ,
                work_start_date DATE ,
                is_exempt BIT
            );

        CREATE TABLE #tworkingcons
            (
                consecutive_group_id BIGINT ,
                pay_sheet_id BIGINT ,
                timecard_gross_id BIGINT ,
                work_start_date DATE ,
                work_end_date DATE ,
                union_number VARCHAR(50) ,
                work_state VARCHAR(20) ,
                sort_order SMALLINT ,
                earnings_description VARCHAR(128) ,
                tk1_name VARCHAR(50) ,
                tk1_val VARCHAR(250) ,
                units DECIMAL(18, 2) ,
                pen_units DECIMAL(18, 2) ,
                rate DECIMAL(20, 6) ,
                is_hide_rate SMALLINT ,
                earnings_amount DECIMAL(20, 6) ,
                client_check_stub_detail VARCHAR(15) ,
                eor_id BIGINT ,
                cost_group_id BIGINT ,
                pay_card_gross_tk1_val VARCHAR(20) ,
                is_accrual TINYINT
                    DEFAULT '0' ,
                accrual_order TINYINT
                    DEFAULT '0' ,
                pay_date DATE ,
                work_state1 VARCHAR(50) ,
                city1 VARCHAR(100) ,
                hours1 DECIMAL(8, 2) ,
                work_state2 VARCHAR(50) ,
                city2 VARCHAR(100) ,
                hours2 DECIMAL(8, 2) ,
                work_state3 VARCHAR(50) ,
                city3 VARCHAR(100) ,
                hours3 DECIMAL(8, 2)
            );

        CREATE INDEX Ix_tworkingcons
            ON #tworkingcons
            (
                timecard_gross_id ,
                work_start_date ,
                work_end_date ,
                union_number ,
                work_state ,
                earnings_description
            );

        -- We need this here because when running report, crystal does a database verify
        -- with all NULL parameters and it takes a long time if this code isn't here
        IF @P_Pay_Sheet_Id IS NULL
            BEGIN
                SELECT work_start_date ,
                       work_end_date ,
                       union_number ,
                       work_state ,
                       earnings_description ,
                       tk1_name ,
                       tk1_val ,
                       units ,
                       pen_units ,
                       rate ,
                       earnings_amount
                FROM   #tworking;

                RETURN;
            END;

        INSERT INTO #tworking (   pay_sheet_id ,
                                  timecard_gross_id ,
                                  work_start_date ,
                                  work_end_date ,
                                  union_number ,
                                  work_state ,
                                  sort_order ,
                                  earnings_description ,
                                  tk1_name ,
                                  tk1_val ,
                                  units ,
                                  pen_units ,
                                  rate ,
                                  is_hide_rate ,
                                  earnings_amount ,
                                  client_check_stub_detail ,
                                  eor_id ,
                                  cost_group_id ,
                                  pay_card_gross_tk1_val ,
                                  is_negative_adjustment
                              )
                    SELECT DISTINCT tcg.Pay_Sheet_Id ,
                           tcg.Timecard_Gross_Id ,
                           tcg.Work_Start_Date ,
                           tcg.Work_End_Date ,
                           Union_Id AS Union_number ,
                           loc.Loc_Code AS Work_state ,
                           pt.Sort_Order ,
                           CONCAT(RTRIM(tcg.occ_desc), '-', pt.Description) AS Earnings_description ,
                           '' AS Tk1_name ,
                           '' AS Tk1_val ,
                           tcg.pay_units AS Units ,
                           tcg.pension_hours AS Pen_units ,
                           ( CASE WHEN tcg.Scale = 1 THEN tcg.calc_rate
                                  ELSE ( tcg.calc_rate * tcg.Scale )
                             END
                           ) AS Rate ,
                           tcg.Is_Hide_Rate ,
                           tcg.pay_amount AS Earnings_amount ,
                           cl.Check_Stub_Detail AS Client_check_stub_detail ,
                           ig.Eor_Id ,
                           cl.Cost_Group_Id ,
                           tcg.tk1_val AS Pay_card_gross_tk1_val ,
                           tcha.Is_Negative_Adjustment
                    FROM   #tmp_gross_lines tcg
                           INNER JOIN CapsPay.Pa_Batch ON Pa_Batch.Batch_Id = tcg.Batch_Id
                                                          AND Pa_Batch.Is_Deleted = 0
                           INNER JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Id = Pa_Batch.Invoice_Id
                                                                AND inv.Is_Deleted = 0
                           INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                                                                     AND ig.Is_Deleted = 0
                           INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = ig.Client_Id
                                                              AND cl.Is_Deleted = 0
                           INNER JOIN CapsPay.Pr_Pay_Type pt ON tcg.Pay_Type_Id = pt.Pay_Type_Id
                                                                AND pt.Is_Deleted = 0
                           LEFT JOIN CapsPay.Su_Tracking_Key_Set tk_set ON tk_set.Tracking_Key_Set_Id = cl.Tracking_Key_Set_Id
                                                                           AND tk_set.Is_Deleted = 0
                           LEFT JOIN CapsPay.Tc_Expense tce ON tce.Timecard_Header_Id = tcg.Timecard_Header_Id
                                                               AND tce.Is_Deleted = 0
                                                               AND tce.Expense_Definition_Id IS NOT NULL
                           LEFT JOIN CapsPay.As_Expense_Definition exp_def ON exp_def.Am_Pay_Code = tcg.Pay_Type
                                                                              AND tce.Expense_Definition_Id = exp_def.Expense_Definition_Id
                                                                              AND exp_def.Is_Deleted = 0
                                                                              AND tcg.Timecard_Expense_Id IS NOT NULL
                           LEFT JOIN CapsPay.Su_Location loc ON tcg.Location_Id = loc.Location_Id
                           LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tcg.Timecard_Header_Id
                    WHERE  ( @P_Pay_Sheet_Id = tcg.Pay_Sheet_Id )
                           AND (   @P_Void_Status IS NULL
                                   OR @P_Void_Status = ISNULL(
                                                                 tcha.Is_Void_Check ,
                                                                 0
                                                             )
                               )
                           AND (   @P_Is_Separate_Expense_Check IS NULL
                                   OR (   @P_Is_Separate_Expense_Check = 1
                                          AND (   exp_def.Is_Allow_Pay_Sep_Check = 1
                                                  AND tcg.Is_Taxable = 0
                                              )
                                      )
                                   OR (   @P_Is_Separate_Expense_Check = 0
                                          AND NOT (   exp_def.Is_Allow_Pay_Sep_Check = 1
                                                      AND tcg.Is_Taxable = 0
                                                  )
                                      )
                                   OR (   @P_Is_Separate_Expense_Check = 0
                                          AND exp_def.Is_Allow_Pay_Sep_Check IS NULL
                                      )
                               );

        IF EXISTS (   SELECT 1
                      FROM   #tworking
                      WHERE  client_check_stub_detail = 'dailycc'
                  )
            BEGIN
                UPDATE #tworking
                SET    tk1_name = 'Event' ,
                       tk1_val = ccgd.Description
                FROM   #tworking
                       INNER JOIN CapsPay.Cc_Cost_Code ccd ON ccd.Eor_Id = #tworking.eor_id
                                                              AND ISNULL(
                                                                            ccd.Tk1_Val ,
                                                                            ''
                                                                        ) = ISNULL(
                                                                                      #tworking.pay_card_gross_tk1_val ,
                                                                                      ''
                                                                                  )
                                                              AND ccd.Is_Deleted = 0
                       INNER JOIN CapsPay.Cc_Cost_Group ccg ON ccg.Eor_Id = #tworking.eor_id
                                                               AND ccg.Cost_Group_Id = #tworking.cost_group_id
                                                               AND ccg.Acct_Type = ccd.Acct_Type
                                                               AND ccg.Is_Deleted = 0
                       INNER JOIN CapsPay.Cc_Cat_Type cct ON cct.Eor_Id = #tworking.eor_id
                                                             AND cct.Is_Deleted = 0
                       INNER JOIN CapsPay.Cc_Cost_Group_Detail ccgd ON ccgd.Cost_Group_Id = ccg.Cost_Group_Id
                                                                       AND ccgd.Cost_Code_Id = ccd.Cost_Code_Id
                                                                       AND ccgd.Cat_Type_Id = cct.Cat_Type_Id
                                                                       AND ccgd.Is_Deleted = 0;
            END;

        INSERT INTO #tworkingt
                    SELECT   NULL ,
                             LAG(work_end_date) OVER ( PARTITION BY union_number ,
                                                                    work_state ,
                                                                    earnings_description ,
                                                                    rate ,
                                                                    is_negative_adjustment
                                                       ORDER BY work_start_date ,
                                                                work_end_date ,
                                                                timecard_gross_id
                                                     ) Prev_work_end_date ,
                             *
                    FROM     #tworking
                    ORDER BY work_start_date ,
                             work_end_date;

        INSERT INTO #working_table
                    SELECT table_id ,
                           Consecutive_group_id ,
                           ROW_NUMBER() OVER ( PARTITION BY Consecutive_group_id
                                               ORDER BY work_start_date
                                             ) ,
                           Consecutive_group_id ,
                           prev_work_end_date ,
                           work_start_date ,
                           1 AS is_exempt
                    FROM   (   SELECT DENSE_RANK() OVER ( ORDER BY union_number ,
                                                                   work_state ,
                                                                   earnings_description ,
                                                                   rate ,
                                                                   is_negative_adjustment
                                                        ) AS Consecutive_group_id ,
                                      table_id ,
                                      prev_work_end_date ,
                                      pay_sheet_id ,
                                      timecard_gross_id ,
                                      work_start_date ,
                                      work_end_date ,
                                      union_number ,
                                      work_state ,
                                      earnings_description ,
                                      tk1_name ,
                                      tk1_val ,
                                      units ,
                                      pen_units ,
                                      rate ,
                                      is_hide_rate ,
                                      earnings_amount ,
                                      client_check_stub_detail ,
                                      eor_id ,
                                      cost_group_id ,
                                      pay_card_gross_tk1_val
                               FROM   #tworkingt
                           ) AS Temp1;

        EXEC CapsPay.rp_consecutive_day_grouping;

        UPDATE #tworkingt
        SET    consecutive_group_id = #working_table.consecutive_group_calc_id
        FROM   #tworkingt
               JOIN #working_table ON #tworkingt.table_id = #working_table.table_id;

        ----------------------------------------------------------
        INSERT INTO #tworkingcons (   consecutive_group_id ,
                                      pay_sheet_id ,
                                      timecard_gross_id ,
                                      work_start_date ,
                                      work_end_date ,
                                      union_number ,
                                      work_state ,
                                      sort_order ,
                                      earnings_description ,
                                      tk1_name ,
                                      tk1_val ,
                                      units ,
                                      pen_units ,
                                      rate ,
                                      is_hide_rate ,
                                      earnings_amount ,
                                      client_check_stub_detail ,
                                      eor_id ,
                                      cost_group_id ,
                                      pay_card_gross_tk1_val
                                  )
                    SELECT   consecutive_group_id ,
                             t1.pay_sheet_id ,
                             timecard_gross_id ,
                             t2.work_start_date ,
                             t2.work_end_date ,
                             union_number ,
                             work_state ,
                             sort_order ,
                             earnings_description ,
                             tk1_name ,
                             tk1_val ,
                             units ,
                             pen_units ,
                             rate ,
                             is_hide_rate ,
                             earnings_amount ,
                             client_check_stub_detail ,
                             eor_id ,
                             cost_group_id ,
                             pay_card_gross_tk1_val
                    FROM     #tworkingt t1
                             INNER JOIN (   SELECT   pay_sheet_id ,
                                                     MIN(work_start_date) AS work_start_date ,
                                                     MAX(work_end_date) AS work_end_date
                                            FROM     #tworkingt
                                            GROUP BY pay_sheet_id
                                        ) AS t2 ON t2.pay_sheet_id = t1.pay_sheet_id
                    ORDER BY work_start_date ,
                             work_end_date;

        INSERT INTO #taccrual (   employee_accrual_id ,
                                  work_state ,
                                  city ,
                                  hours
                              )
                    SELECT stapd.Processeed_History_Id ,
                           stapd.Work_State ,
                           stapd.City ,
                           stapd.Total_Sick_Time_Availble AS hours
                    FROM   Sick_Time_Accrual_Processed_History_Data stapd
                           INNER JOIN (   SELECT   stapd.Eor_Employee_Id ,
                                                   stapd.Client_Id ,
                                                   Work_State ,
                                                   City ,
                                                   MAX(stapd.Processeed_History_Id) AS processeed_history_id
                                          FROM     CapsPay.Sick_Time_Accrual_Processed_History_Data stapd
                                                   INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Eor_Employee_Id = stapd.Eor_Employee_Id
                                                   INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                                                                                             AND ig.Client_Id = stapd.Client_Id
                                          WHERE    ps.Is_Deleted = 0
                                                   AND ig.Is_Deleted = 0
                                                   AND ps.Pay_Sheet_Id = @P_Pay_Sheet_Id
                                                   AND stapd.Is_Eligible = 1
                                                   AND stapd.Last_Run_Date <= ps.Pay_Date
                                                   AND stapd.Work_State IN (   SELECT DISTINCT SUBSTRING(
                                                                                                            work_state ,
                                                                                                            0 ,
                                                                                                            3
                                                                                                        )
                                                                               FROM   #tworking
                                                                           )
                                          GROUP BY stapd.Eor_Employee_Id ,
                                                   stapd.Client_Id ,
                                                   Work_State ,
                                                   City
                                      ) t1 ON t1.processeed_history_id = stapd.Processeed_History_Id;

        UPDATE #taccrual
        SET    row_num = IIF(( idtable % 3 ) != 0, idtable % 3, 3);

        IF EXISTS (   SELECT 1
                      FROM   #taccrual
                  )
            BEGIN
                INSERT INTO #tworkingcons ( is_accrual )
                            SELECT 1
                            UNION ALL
                            SELECT 1;

                INSERT INTO #tworkingcons (   is_accrual ,
                                              pay_date
                                          )
                            SELECT 1 ,
                                   Pay_Date
                            FROM   CapsPay.Ps_Pay_Sheet
                            WHERE  Pay_Sheet_Id = @P_Pay_Sheet_Id;
            END;

        INSERT INTO #tworkingcons (   is_accrual ,
                                      work_state1 ,
                                      city1 ,
                                      hours1 ,
                                      work_state2 ,
                                      city2 ,
                                      hours2 ,
                                      work_state3 ,
                                      city3 ,
                                      hours3
                                  )
                    SELECT 1 ,
                           a1.work_state ,
                           a1.city ,
                           a1.hours ,
                           a2.work_state ,
                           a2.city ,
                           a2.hours ,
                           a3.work_state ,
                           a3.city ,
                           a3.hours
                    FROM   #taccrual a1
                           LEFT OUTER JOIN #taccrual a2 ON a1.idtable = a2.idtable
                                                                        - 1
                                                           AND a1.row_num = a2.row_num
                                                                            - 1
                           LEFT OUTER JOIN #taccrual a3 ON a1.idtable = a3.idtable
                                                                        - 2
                                                           AND a1.row_num = a3.row_num
                                                                            - 2
                    WHERE  a1.row_num = 1;

        CREATE TABLE #tresults
            (
                id INT IDENTITY ,
                work_start_date DATE ,
                work_end_date DATE ,
                union_number VARCHAR(50) ,
                work_state VARCHAR(20) ,
                sort_order SMALLINT ,
                earnings_description VARCHAR(128) ,
                tk1_name VARCHAR(50) ,
                tk1_val VARCHAR(250) ,
                units DECIMAL(18, 2) ,
                pen_units DECIMAL(18, 2) ,
                rate DECIMAL(20, 6) ,
                is_hide_rate SMALLINT ,
                earnings_amount DECIMAL(20, 6) ,
                is_accrual TINYINT
                    DEFAULT '0' ,
                pay_date DATE ,
                work_state1 VARCHAR(50) ,
                city1 VARCHAR(100) ,
                hours1 DECIMAL(8, 2) ,
                work_state2 VARCHAR(50) ,
                city2 VARCHAR(100) ,
                hours2 DECIMAL(8, 2) ,
                work_state3 VARCHAR(50) ,
                city3 VARCHAR(100) ,
                hours3 DECIMAL(8, 2)
            );

        INSERT INTO #tresults
                    SELECT   MIN(work_start_date) AS Work_start_date ,
                             MAX(work_end_date) AS Work_end_date ,
                             union_number ,
                             work_state ,
                             sort_order ,
                             earnings_description ,
                             MAX(tk1_name) AS Tk1_name ,
                             MAX(tk1_val) AS Tk1_val ,
                             SUM(units) AS Units ,
                             SUM(pen_units) AS Pen_units ,
                             MAX(rate) AS Rate ,
                             is_hide_rate ,
                             SUM(earnings_amount) AS Earnings_amount ,
                             is_accrual ,
                             pay_date ,
                             work_state1 ,
                             city1 ,
                             hours1 ,
                             work_state2 ,
                             city2 ,
                             hours2 ,
                             work_state3 ,
                             city3 ,
                             hours3
                    FROM     #tworkingcons
                    GROUP BY union_number ,
                             work_state ,
                             sort_order ,
                             earnings_description ,
                             is_hide_rate ,
                             consecutive_group_id ,
                             is_accrual ,
                             accrual_order ,
                             pay_date ,
                             work_state1 ,
                             city1 ,
                             hours1 ,
                             work_state2 ,
                             city2 ,
                             hours2 ,
                             work_state3 ,
                             city3 ,
                             hours3
                    ORDER BY is_accrual ,
                             accrual_order ,
                             Work_start_date ,
                             is_hide_rate ,
                             sort_order;

        SET @V_Check_Page = ( CASE WHEN @P_Check_Page IS NULL
                                        OR @P_Check_Page < 1 THEN 1
                                   ELSE @P_Check_Page
                              END
                            );
        SET @V_Return_Rows = ( CASE WHEN @P_Return_Rows IS NULL THEN 1000
                                    ELSE @P_Return_Rows
                               END
                             );
        SET @V_Offset = (( @V_Check_Page - 1 ) * @V_Return_Rows );
        SET @V_Sql = CONCAT(
                               'Select * From #tResults Order By id OFFSET ' ,
                               @V_Offset ,
                               ' ROWS FETCH NEXT ' ,
                               @V_Return_Rows ,
                               ' ROWS ONLY'
                           );

        --Print(@V_Sql)
        EXEC sp_executesql @Statement = @V_Sql;

        ----------------------------------------------------------------------------------------------------
        -- Drop Temp tables
        IF OBJECT_ID('tempdb..#tAccrual') IS NOT NULL
            DROP TABLE #taccrual;

        IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
            DROP TABLE #tworking;

        IF OBJECT_ID('tempdb..#tWorkingt') IS NOT NULL
            DROP TABLE #tworkingt;

        IF OBJECT_ID('tempdb..#working_table') IS NOT NULL
            DROP TABLE #working_table;

        IF OBJECT_ID('tempdb..#tWorkingCons') IS NOT NULL
            DROP TABLE #tworkingcons;
    ----------------------------------------------------------------------------------------------------
    END;

GO
