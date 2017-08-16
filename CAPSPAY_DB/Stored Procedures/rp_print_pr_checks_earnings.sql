SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE [CapsPay].[rp_print_pr_checks_earnings]
    @P_Pay_Sheet_Id BIGINT ,
    @P_Is_Separate_Expense_Check BIT ,
    @P_Void_Status INT ,
    @P_Return_Rows BIGINT ,
    @P_Check_Page BIGINT
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    BEGIN
        DECLARE @V_Check_Page BIGINT;
        DECLARE @V_Return_Rows BIGINT;
        DECLARE @V_Offset BIGINT;
        DECLARE @V_Sql VARCHAR(8000);

        ----------------------------------------------------------------------------------------------------
        -- Temp tables      
        IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
            DROP TABLE #tworking;

        IF OBJECT_ID('tempdb..#tAccrual') IS NOT NULL
            DROP TABLE #taccrual;

        IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
            DROP TABLE #tmp_gross_lines;

        ----------------------------------------------------------------------------------------------------
        SELECT *
        INTO   #tmp_gross_lines
        FROM   (
                   --Gross
                   SELECT tcg.Timecard_Gross_Id ,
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
                          AND tch.Pay_Sheet_Id = @P_Pay_Sheet_Id
<<<<<<< .mine
                   UNION ALL
                   SELECT tcg.Timecard_Gross_Id ,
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
>>>>>>> .r10088
                   --Expenses
                   UNION ALL
                   SELECT NULL AS timecard_gross_id ,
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
                          LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Tk tch_tk ( NOLOCK ) ON tch_tk.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                                             AND tch_tk.Is_Deleted = 0
                   WHERE  tch.Is_Deleted = 0
                          AND tch.Pay_Sheet_Id = @P_Pay_Sheet_Id
                          AND tch.Timecard_Type_Id != 5
                   --Other Pay
                   UNION ALL
                   SELECT NULL AS timecard_gross_id ,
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

        CREATE TABLE #tworking
            (
                Pay_sheet_id BIGINT ,
                Timecard_gross_id BIGINT ,
                Work_start_date DATE ,
                Work_end_date DATE ,
                Union_number VARCHAR(50) ,
                Work_state VARCHAR(20) ,
                Earnings_description VARCHAR(100) ,
                Tk1_name VARCHAR(50) ,
                Tk1_val VARCHAR(50) ,
                Units DECIMAL(18, 2) ,
                Pen_units DECIMAL(18, 2) ,
                Rate DECIMAL(18, 6) ,
                Earnings_amount DECIMAL(18, 2) ,
                Client_check_stub_detail VARCHAR(15) ,
                Eor_id BIGINT ,
                Cost_group_id BIGINT ,
                Pay_card_gross_tk1_val VARCHAR(20) ,
                Is_hide_rate TINYINT
                    DEFAULT '0' ,
                Is_accrual TINYINT
                    DEFAULT '0' ,
                Pay_date DATE ,
                Work_state1 VARCHAR(50) ,
                City1 VARCHAR(100) ,
                Hours1 DECIMAL(8, 2) ,
                Work_state2 VARCHAR(50) ,
                City2 VARCHAR(100) ,
                Hours2 DECIMAL(8, 2) ,
                Work_state3 VARCHAR(50) ,
                City3 VARCHAR(100) ,
                Hours3 DECIMAL(8, 2)
            );

        CREATE TABLE #taccrual
            (
                Table_id INT IDENTITY ,
                Employee_accrual_id BIGINT ,
                Work_state VARCHAR(50) ,
                City VARCHAR(100) ,
                Hours DECIMAL(8, 2) ,
                Row_num INT
            );

        -- We need this here because when running report, crystal does a database verify
        -- with all NULL parameters and it takes a long time if this code isn't here
        IF @P_Pay_Sheet_Id IS NULL
            BEGIN
                SELECT Work_start_date ,
                       Work_end_date ,
                       Union_number ,
                       Work_state ,
                       Earnings_description ,
                       Tk1_name ,
                       Tk1_val ,
                       Units ,
                       Pen_units ,
                       Rate ,
                       Earnings_amount ,
                       Is_hide_rate
                FROM   #tworking;

                RETURN;
            END;

        INSERT INTO #tworking (   Pay_sheet_id ,
                                  Timecard_gross_id ,
                                  Work_start_date ,
                                  Work_end_date ,
                                  Union_number ,
                                  Work_state ,
                                  Earnings_description ,
                                  Tk1_name ,
                                  Tk1_val ,
                                  Units ,
                                  Pen_units ,
                                  Rate ,
                                  Earnings_amount ,
                                  Client_check_stub_detail ,
                                  Eor_id ,
                                  Cost_group_id ,
                                  Pay_card_gross_tk1_val ,
                                  Is_hide_rate
                              )
                    SELECT tcg.Pay_Sheet_Id ,
                           tcg.Timecard_Gross_Id ,
                           tcg.Work_Start_Date ,
                           tcg.Work_End_Date ,
                           Union_Id AS Union_number ,
                           loc.Loc_Code AS Work_state ,
                           CONCAT(RTRIM(tcg.occ_desc), '-', pt.Description) AS Earnings_description ,
                           '' AS Tk1_name ,
                           '' AS Tk1_val ,
                           tcg.pay_units AS Units ,
                           tcg.pension_hours AS Pen_units ,
                           ( CASE WHEN tcg.Scale = 1 THEN tcg.calc_rate
                                  ELSE ( tcg.calc_rate * tcg.Scale )
                             END
                           ) AS Rate ,
                           tcg.pay_amount AS Earnings_amount ,
                           cl.Check_Stub_Detail AS Client_check_stub_detail ,
                           ig.Eor_Id ,
                           cl.Cost_Group_Id ,
                           tcg.tk1_val AS Pay_card_gross_tk1_val ,
                           tcg.Is_Hide_Rate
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
                                          AND (   tcg.Is_Expense = 1
                                                  AND tcg.Is_Taxable = 0
                                              )
                                      )
                                   OR (   @P_Is_Separate_Expense_Check = 0
                                          AND NOT (   tcg.Is_Expense = 1
                                                      AND tcg.Is_Taxable = 0
                                                  )
                                      )
                               );

        IF EXISTS (   SELECT 1
                      FROM   #tworking
                      WHERE  Client_check_stub_detail = 'dailycc'
                  )
            UPDATE #tworking
            SET    Tk1_name = 'Event' ,
                   Tk1_val = cost_group_detail.Description
            FROM   #tworking
                   INNER JOIN CapsPay.Cc_Cost_Code cost_code ON cost_code.Eor_Id = #tworking.Eor_id
                                                                AND ISNULL(
                                                                              cost_code.Tk1_Val ,
                                                                              ''
                                                                          ) = ISNULL(
                                                                                        #tworking.Pay_card_gross_tk1_val ,
                                                                                        ''
                                                                                    )
                                                                AND cost_code.Is_Deleted = 0
                   INNER JOIN CapsPay.Cc_Cost_Group cost_group ON cost_group.Eor_Id = #tworking.Eor_id
                                                                  AND cost_group.Cost_Group_Id = #tworking.Cost_group_id
                                                                  AND cost_group.Acct_Type = cost_code.Acct_Type
                                                                  AND cost_group.Is_Deleted = 0
                   INNER JOIN CapsPay.Cc_Cat_Type cat_type ON cat_type.Eor_Id = #tworking.Eor_id
                                                              AND cat_type.Is_Deleted = 0
                   INNER JOIN CapsPay.Cc_Cost_Group_Detail cost_group_detail ON cost_group_detail.Cost_Group_Id = cost_group.Cost_Group_Id
                                                                                AND cost_group_detail.Cost_Code_Id = cost_code.Cost_Code_Id
                                                                                AND cost_group_detail.Cat_Type_Id = cat_type.Cat_Type_Id
                                                                                AND cost_group_detail.Is_Deleted = 0;

        INSERT INTO #taccrual (   Employee_accrual_id ,
                                  Work_state ,
                                  City ,
                                  Hours
                              )
                    SELECT stapd.Processeed_History_Id ,
                           stapd.Work_State ,
                           stapd.City ,
                           stapd.Total_Sick_Time_Availble AS Hours
                    FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data stapd
                           INNER JOIN (   SELECT   sheet.Eor_Employee_Id ,
                                                   ig.Client_Id ,
                                                   Work_State ,
                                                   City ,
                                                   MAX(stapd.Processeed_History_Id) AS Processeed_history_id
                                          FROM     CapsPay.Sick_Time_Accrual_Processed_History_Data stapd
                                                   INNER JOIN CapsPay.Ps_Pay_Sheet sheet ON sheet.Eor_Employee_Id = stapd.Eor_Employee_Id
                                                   INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = sheet.Invoice_Group_Id
                                                                                             AND ig.Client_Id = stapd.Client_Id
                                          WHERE    sheet.Is_Deleted = 0
                                                   AND ig.Is_Deleted = 0
                                                   AND sheet.Pay_Sheet_Id = @P_Pay_Sheet_Id
                                                   AND stapd.Is_Eligible = 1
                                                   AND stapd.Work_State IN (   SELECT DISTINCT SUBSTRING(
                                                                                                            Work_state ,
                                                                                                            0 ,
                                                                                                            3
                                                                                                        )
                                                                               FROM   #tworking
                                                                           )
                                          GROUP BY sheet.Eor_Employee_Id ,
                                                   ig.Client_Id ,
                                                   Work_State ,
                                                   City
                                      ) t1 ON t1.Processeed_history_id = stapd.Processeed_History_Id;

        UPDATE #taccrual
        SET    Row_num = IIF(( Table_id % 3 ) != 0, Table_id % 3, 3);

        IF EXISTS (   SELECT 1
                      FROM   #taccrual
                  )
            BEGIN
                INSERT INTO #tworking ( Is_accrual )
                            SELECT 1
                            UNION ALL
                            SELECT 1;

                INSERT INTO #tworking (   Is_accrual ,
                                          Pay_date
                                      )
                            SELECT 1 ,
                                   Pay_Date
                            FROM   CapsPay.Ps_Pay_Sheet
                            WHERE  Pay_Sheet_Id = @P_Pay_Sheet_Id;
            END;

        INSERT INTO #tworking (   Is_accrual ,
                                  Work_state1 ,
                                  City1 ,
                                  Hours1 ,
                                  Work_state2 ,
                                  City2 ,
                                  Hours2 ,
                                  Work_state3 ,
                                  City3 ,
                                  Hours3
                              )
                    SELECT 1 ,
                           a1.Work_state ,
                           a1.City ,
                           a1.Hours ,
                           a2.Work_state ,
                           a2.City ,
                           a2.Hours ,
                           a3.Work_state ,
                           a3.City ,
                           a3.Hours
                    FROM   #taccrual a1
                           LEFT OUTER JOIN #taccrual a2 ON a1.Table_id = a2.Table_id
                                                                         - 1
                                                           AND a1.Row_num = a2.Row_num
                                                                            - 1
                           LEFT OUTER JOIN #taccrual a3 ON a1.Table_id = a3.Table_id
                                                                         - 2
                                                           AND a1.Row_num = a3.Row_num
                                                                            - 2
                    WHERE  a1.Row_num = 1;

        SET @V_Check_Page = CASE WHEN @P_Check_Page IS NULL
                                      OR @P_Check_Page < 1 THEN 1
                                 ELSE @P_Check_Page
                            END;
        SET @V_Return_Rows = CASE WHEN @P_Return_Rows IS NULL THEN 1000
                                  ELSE @P_Return_Rows
                             END;
        SET @V_Offset = ( @V_Check_Page - 1 ) * @V_Return_Rows;

        SELECT   Work_start_date ,
                 Work_end_date ,
                 Union_number ,
                 Work_state ,
                 Earnings_description ,
                 Tk1_name ,
                 Tk1_val ,
                 Units ,
                 Pen_units ,
                 Rate ,
                 Earnings_amount ,
                 Is_hide_rate ,
                 Is_accrual ,
                 Pay_date ,
                 Work_state1 ,
                 City1 ,
                 Hours1 ,
                 Work_state2 ,
                 City2 ,
                 Hours2 ,
                 Work_state3 ,
                 City3 ,
                 Hours3
        FROM     #tworking
        ORDER BY Is_accrual ,
                 Work_start_date ,
                 Timecard_gross_id OFFSET @V_Offset ROWS FETCH NEXT @V_Return_Rows ROWS ONLY;

        ----------------------------------------------------------------------------------------------------
        -- Drop Temp tables    
        IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
            DROP TABLE #tworking;

        IF OBJECT_ID('tempdb..#tAccrual') IS NOT NULL
            DROP TABLE #taccrual;

        IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
            DROP TABLE #tmp_gross_lines;
    ----------------------------------------------------------------------------------------------------
    END;
GO
