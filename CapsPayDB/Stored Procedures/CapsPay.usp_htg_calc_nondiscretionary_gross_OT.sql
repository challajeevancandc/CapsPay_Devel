SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE [CapsPay].[usp_htg_calc_nondiscretionary_gross_OT]
    @P_Timecard_Header_Id BIGINT,
    @P_User_Id            INT
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

        BEGIN TRY
            DROP TABLE IF EXISTS #tmp_keys;
            DROP TABLE IF EXISTS #tmp_nondisc_gross;
            DROP TABLE IF EXISTS #tmp_total_nondisc_gross;
            DROP TABLE IF EXISTS #tmp_nondisc_gross_one;
            DROP TABLE IF EXISTS #tmp_nondisc_gross_two;
            DROP TABLE IF EXISTS #tmp_final;
            DROP TABLE IF EXISTS #tmp_total_work_hours;

            IF @P_User_Id IS NULL
                SET @P_User_Id =
                (
                    SELECT
                        Updated_By
                    FROM
                        CapsPay.Tc_Timecard_Header
                    WHERE
                        Timecard_Header_Id = @P_Timecard_Header_Id
                );

            -- Tmp Key insert  
            SELECT
                    tch.Timecard_Header_Id,
                    tcg.Timecard_Day_Id,
                    tcd.G_Date                                                                 AS G_Date,
                    IIF(tcd.Pay_Rate > 0, tcd.Pay_Rate, tch.Pay_Rate)                          AS Pay_Rate,
                    IIF(tcd.G_Guarantee_Hours > 0, tcd.G_Guarantee_Hours, tch.Guarantee_Hours) AS Guarantee_Hours,
                    SUM(tcg.G_Hours)                                                           AS work_hours,
                    tch.Rate_Units,
                    tcg.Union_Local_Id,
                    tcg.Work_State
            INTO    #tmp_keys
            FROM
                    CapsPay.Tc_Timecard_Header tch
                JOIN
                    CapsPay.Tc_Timecard_Day    tcd
                        ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
                           AND tcd.Is_Deleted = 0
                JOIN
                    CapsPay.Pa_Batch           pb
                        ON pb.Batch_Id = tch.Batch_Id
                           AND pb.Is_Deleted = 0
                JOIN
                    CapsPay.Cl_Project         proj
                        ON proj.Project_Id = pb.Project_Id
                           AND proj.Is_Deleted = 0
                           AND proj.Is_Use_Nondiscretionary_Paycodes = 1
                JOIN
                    CapsPay.Cl_Client          cl
                        ON cl.Client_Id = proj.Client_Id
                           AND cl.Is_Deleted = 0
                           AND cl.Is_Use_Nondiscretionary_Paycodes = 1
                JOIN
                    CapsPay.Ax_Union_Local     un
                        ON un.Union_Local_Id = tch.Union_Local_Id
                           AND un.Is_Deleted = 0
                           AND un.Is_Use_Nondiscretionary_Paycodes = 1
                JOIN
                    CapsPay.Tc_Timecard_Gross  tcg
                        ON tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
                           AND tcg.Is_Deleted = 0
                           AND tcg.Work_State = 'CA'
                           AND tcg.Union_Id = 'NON'
                JOIN
                    CapsPay.Pr_Pay_Type        pt
                        ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                           AND pt.Is_Regular_Pay = 1
            WHERE
                    tcg.Timecard_Header_Id = @P_Timecard_Header_Id
                    AND tcg.Is_Actual_Work = 1
            GROUP BY
                    tch.Timecard_Header_Id,
                    tcg.Timecard_Day_Id,
                    tcd.G_Date,
                    IIF(tcd.Pay_Rate > 0, tcd.Pay_Rate, tch.Pay_Rate),
                    IIF(tcd.G_Guarantee_Hours > 0, tcd.G_Guarantee_Hours, tch.Guarantee_Hours),
                    tch.Rate_Units,
                    tcg.Union_Local_Id,
                    tcg.Work_State;

            -- exempt insert  
            DROP TABLE IF EXISTS #tmp_keys_exempt;
            SELECT
                    tch.Timecard_Header_Id,
                    tcg.Timecard_Day_Id,
                    tcd.G_Date                                                                 AS G_Date,
                    IIF(tcd.Pay_Rate > 0, tcd.Pay_Rate, tch.Pay_Rate)                          AS Pay_Rate,
                    IIF(tcd.G_Guarantee_Hours > 0, tcd.G_Guarantee_Hours, tch.Guarantee_Hours) AS Guarantee_Hours,
                    SUM(tcg.G_Hours)                                                           AS work_hours,
                    tch.Rate_Units,
                    tcg.Union_Local_Id,
                    tcg.Work_State,
                    CASE
                        WHEN
                            (
                                Eor_Id = 3
                                OR
                                    (
                                        sched_occ.Description LIKE '%exempt%'
                                        AND sched_occ.Description NOT LIKE '%non-exempt%'
                                    )
                            )
                            THEN
                            1
                        ELSE
                            0
                    END                                                                        IsExempt
            INTO    #tmp_keys_exempt
            FROM
                    CapsPay.Tc_Timecard_Header     tch
                JOIN
                    CapsPay.Tc_Timecard_Day        tcd
                        ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
                           AND tcd.Is_Deleted = 0
                JOIN
                    CapsPay.Pa_Batch               pb
                        ON pb.Batch_Id = tch.Batch_Id
                           AND pb.Is_Deleted = 0
                JOIN
                    CapsPay.Cl_Project             proj
                        ON proj.Project_Id = pb.Project_Id
                           AND proj.Is_Deleted = 0
                           AND proj.Is_Use_Nondiscretionary_Paycodes = 1
                JOIN
                    CapsPay.Cl_Client              cl
                        ON cl.Client_Id = proj.Client_Id
                           AND cl.Is_Deleted = 0
                           AND cl.Is_Use_Nondiscretionary_Paycodes = 1
                JOIN
                    CapsPay.Ax_Union_Local         un
                        ON un.Union_Local_Id = tch.Union_Local_Id
                           AND un.Is_Deleted = 0
                           AND un.Is_Use_Nondiscretionary_Paycodes = 1
                JOIN
                    CapsPay.Tc_Timecard_Gross      tcg
                        ON tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
                           AND tcg.Is_Deleted = 0
                           AND tcg.Work_State = 'CA'
                           AND tcg.Union_Id = 'NON'
                JOIN
                    CapsPay.Pr_Pay_Type            pt
                        ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                           AND pt.Is_Deleted = 0
                JOIN
                    CapsPay.Hg_Schedule_Occupation sched_occ
                        ON sched_occ.Schedule_Occupation_Id = ISNULL(
                                                                        tcg.Schedule_Occupation_Id,
                                                                        tcd.Schedule_Occupation_Id
                                                                    )
            WHERE
                    tch.Timecard_Header_Id = @P_Timecard_Header_Id
            GROUP BY
                    tch.Timecard_Header_Id,
                    tcg.Timecard_Day_Id,
                    tcd.G_Date,
                    IIF(tcd.Pay_Rate > 0, tcd.Pay_Rate, tch.Pay_Rate),
                    IIF(tcd.G_Guarantee_Hours > 0, tcd.G_Guarantee_Hours, tch.Guarantee_Hours),
                    tch.Rate_Units,
                    tcg.Union_Local_Id,
                    tcg.Work_State,
                    CASE
                        WHEN
                            (
                                Eor_Id = 3
                                OR
                                    (
                                        sched_occ.Description LIKE '%exempt%'
                                        AND sched_occ.Description NOT LIKE '%non-exempt%'
                                    )
                            )
                            THEN
                            1
                        ELSE
                            0
                    END;

            -- non union insert  

            DROP TABLE IF EXISTS #tmp_keys_Overtime_non;
            SELECT
                    tch.Timecard_Header_Id,
                    tcg.Timecard_Day_Id,
                    tcd.G_Date                                                                 AS G_Date,
                    IIF(tcd.Pay_Rate > 0, tcd.Pay_Rate, tch.Pay_Rate)                          AS Pay_Rate,
                    IIF(tcd.G_Guarantee_Hours > 0, tcd.G_Guarantee_Hours, tch.Guarantee_Hours) AS Guarantee_Hours,
                    SUM(tcg.G_Hours)                                                           AS work_hours,
                    tch.Rate_Units,
                    tcg.Union_Local_Id,
                    tcg.Work_State,
                    CASE
                        WHEN
                            (
                                Eor_Id = 3
                                OR
                                    (
                                        sched_occ.Description LIKE '%exempt%'
                                        AND sched_occ.Description NOT LIKE '%non-exempt%'
                                    )
                            )
                            THEN
                            1
                        ELSE
                            0
                    END                                                                        AS IsExempt
            INTO    #tmp_keys_Overtime_non
            FROM
                    CapsPay.Tc_Timecard_Header     tch
                JOIN
                    CapsPay.Tc_Timecard_Day        tcd
                        ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
                           AND tcd.Is_Deleted = 0
                JOIN
                    CapsPay.Pa_Batch               pb
                        ON pb.Batch_Id = tch.Batch_Id
                           AND pb.Is_Deleted = 0
                JOIN
                    CapsPay.Cl_Project             proj
                        ON proj.Project_Id = pb.Project_Id
                           AND proj.Is_Deleted = 0
                           AND proj.Is_Use_Nondiscretionary_Paycodes = 1
                JOIN
                    CapsPay.Cl_Client              cl
                        ON cl.Client_Id = proj.Client_Id
                           AND cl.Is_Deleted = 0
                           AND cl.Is_Use_Nondiscretionary_Paycodes = 1
                JOIN
                    CapsPay.Ax_Union_Local         un
                        ON un.Union_Local_Id = tch.Union_Local_Id
                           AND un.Is_Deleted = 0
                           AND un.Is_Use_Nondiscretionary_Paycodes = 1
                JOIN
                    CapsPay.Tc_Timecard_Gross      tcg
                        ON tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
                           AND tcg.Is_Deleted = 0
                           AND tcg.Work_State = 'CA'
                           AND tcg.Union_Id = 'NON'
                JOIN
                    CapsPay.Pr_Pay_Type            pt
                        ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                           AND pt.Is_Deleted = 0
                JOIN
                    CapsPay.Hg_Schedule_Occupation sched_occ
                        ON sched_occ.Schedule_Occupation_Id = ISNULL(
                                                                        tcg.Schedule_Occupation_Id,
                                                                        tcd.Schedule_Occupation_Id
                                                                    )
            WHERE
                    tch.Timecard_Header_Id = @P_Timecard_Header_Id
            GROUP BY
                    tch.Timecard_Header_Id,
                    tcg.Timecard_Day_Id,
                    tcd.G_Date,
                    IIF(tcd.Pay_Rate > 0, tcd.Pay_Rate, tch.Pay_Rate),
                    IIF(tcd.G_Guarantee_Hours > 0, tcd.G_Guarantee_Hours, tch.Guarantee_Hours),
                    tch.Rate_Units,
                    tcg.Union_Local_Id,
                    tcg.Work_State,
                    CASE
                        WHEN
                            (
                                Eor_Id = 3
                                OR
                                    (
                                        sched_occ.Description LIKE '%exempt%'
                                        AND sched_occ.Description NOT LIKE '%non-exempt%'
                                    )
                            )
                            THEN
                            1
                        ELSE
                            0
                    END;

            -- Temp key gross  

            DROP TABLE IF EXISTS #tmp_nondisc_gross1;

            SELECT DISTINCT
                   tmp.Timecard_Header_Id,
                   tmp.Work_Start_Date,
                   tmp.G_Gross,
                   tmp.Pay_Rate,
                   tmp.source,
                   tmp.Pay_Type_Id
            INTO   #tmp_nondisc_gross1
            FROM
                   (
                       SELECT  DISTINCT
                               tcg.Timecard_Header_Id,
                               tcg.Work_Start_Date,
                               tcg.G_Gross,
                               tcg.Pay_Rate,
                               'gross' AS source,
                               tcg.Pay_Type_Id
                       FROM
                               (
                                   SELECT DISTINCT
                                          Timecard_Header_Id
                                   FROM
                                          #tmp_keys
                               )                         tkey
                           JOIN
                               CapsPay.Tc_Timecard_Gross tcg
                                   ON tcg.Timecard_Header_Id = tkey.Timecard_Header_Id
                                      AND tcg.Is_Deleted = 0
                           JOIN
                               CapsPay.Pr_Pay_Type       pt
                                   ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                                      AND pt.Is_Deleted = 0
                                      AND pt.Is_Nondiscretionary = 1
                       UNION ALL
                       SELECT  DISTINCT
                               tkey.Timecard_Header_Id,
                               tcg.Expense_Date,
                               tcg.Expense_Amount,
                               tcg.Expense_Rate,
                               'expense' AS source,
                               tcg.Pay_Type_Id
                       FROM
                               (
                                   SELECT DISTINCT
                                          Timecard_Header_Id
                                   FROM
                                          #tmp_keys
                               )                   tkey
                           JOIN
                               CapsPay.Tc_Expense  tcg
                                   ON tcg.Timecard_Header_Id = tkey.Timecard_Header_Id
                                      AND tcg.Is_Deleted = 0
                           JOIN
                               CapsPay.Pr_Pay_Type pt
                                   ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                                      AND pt.Is_Deleted = 0
                                      AND pt.Is_Nondiscretionary = 1
                       UNION ALL
                       SELECT  DISTINCT
                               tcg.Timecard_Header_Id,
                               tcg.Other_Pay_Date,
                               tcg.Other_Pay_Total_Gross,
                               tcg.Other_Pay_Rate,
                               'otherpay' AS source,
                               tcg.Pay_Type_Id
                       FROM
                               (
                                   SELECT DISTINCT
                                          Timecard_Header_Id
                                   FROM
                                          #tmp_keys
                               )                    tkey
                           JOIN
                               CapsPay.Tc_Other_Pay tcg
                                   ON tcg.Timecard_Header_Id = tkey.Timecard_Header_Id
                                      AND tcg.Is_Deleted = 0
                           JOIN
                               CapsPay.Pr_Pay_Type  pt
                                   ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                                      AND pt.Is_Deleted = 0
                                      AND pt.Is_Nondiscretionary = 1
                   ) tmp;


            -- exempt gross  

            DROP TABLE IF EXISTS #tmp_nondisc_gross2;

            SELECT DISTINCT
                   tmp.Timecard_Header_Id,
                   tmp.Work_Start_Date,
                   tmp.G_Gross,
                   tmp.Pay_Rate,
                   tmp.source,
                   tmp.Pay_Type_Id
            INTO   #tmp_nondisc_gross2
            FROM
                   (
                       SELECT  DISTINCT
                               tcg.Timecard_Header_Id,
                               tcg.Work_Start_Date,
                               tcg.G_Gross,
                               tcg.Pay_Rate,
                               'gross' AS source,
                               tcg.Pay_Type_Id
                       FROM
                               (
                                   SELECT DISTINCT
                                          Timecard_Header_Id
                                   FROM
                                          #tmp_keys_exempt
                               )                         tkey
                           JOIN
                               CapsPay.Tc_Timecard_Gross tcg
                                   ON tcg.Timecard_Header_Id = tkey.Timecard_Header_Id
                                      AND tcg.Is_Deleted = 0
                           JOIN
                               CapsPay.Pr_Pay_Type       pt
                                   ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                                      AND pt.Is_Deleted = 0
                                      AND pt.Is_Nondiscretionary = 1
                       UNION ALL
                       SELECT  DISTINCT
                               tkey.Timecard_Header_Id,
                               tcg.Expense_Date,
                               tcg.Expense_Amount,
                               tcg.Expense_Rate,
                               'expense' AS source,
                               tcg.Pay_Type_Id
                       FROM
                               (
                                   SELECT DISTINCT
                                          Timecard_Header_Id
                                   FROM
                                          #tmp_keys_exempt
                               )                   tkey
                           JOIN
                               CapsPay.Tc_Expense  tcg
                                   ON tcg.Timecard_Header_Id = tkey.Timecard_Header_Id
                                      AND tcg.Is_Deleted = 0
                           JOIN
                               CapsPay.Pr_Pay_Type pt
                                   ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                                      AND pt.Is_Deleted = 0
                                      AND pt.Is_Nondiscretionary = 1
                       UNION ALL
                       SELECT  DISTINCT
                               tcg.Timecard_Header_Id,
                               tcg.Other_Pay_Date,
                               tcg.Other_Pay_Total_Gross,
                               tcg.Other_Pay_Rate,
                               'otherpay' AS source,
                               tcg.Pay_Type_Id
                       FROM
                               (
                                   SELECT DISTINCT
                                          Timecard_Header_Id
                                   FROM
                                          #tmp_keys_exempt
                               )                    tkey
                           JOIN
                               CapsPay.Tc_Other_Pay tcg
                                   ON tcg.Timecard_Header_Id = tkey.Timecard_Header_Id
                                      AND tcg.Is_Deleted = 0
                           JOIN
                               CapsPay.Pr_Pay_Type  pt
                                   ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                                      AND pt.Is_Deleted = 0
                                      AND pt.Is_Nondiscretionary = 1
                   ) tmp;

            -- Non union gross  

            DROP TABLE IF EXISTS #tmp_nondisc_gross3;

            SELECT DISTINCT
                   tmp.Timecard_Header_Id,
                   tmp.Work_Start_Date,
                   tmp.G_Gross,
                   tmp.Pay_Rate,
                   tmp.source,
                   tmp.Pay_Type_Id
            INTO   #tmp_nondisc_gross3
            FROM
                   (
                       SELECT  DISTINCT
                               tcg.Timecard_Header_Id,
                               tcg.Work_Start_Date,
                               tcg.G_Gross,
                               tcg.Pay_Rate,
                               'gross' AS source,
                               tcg.Pay_Type_Id
                       FROM
                               (
                                   SELECT DISTINCT
                                          Timecard_Header_Id
                                   FROM
                                          #tmp_keys_Overtime_non
                               )                         tkey
                           JOIN
                               CapsPay.Tc_Timecard_Gross tcg
                                   ON tcg.Timecard_Header_Id = tkey.Timecard_Header_Id
                                      AND tcg.Is_Deleted = 0
                           JOIN
                               CapsPay.Pr_Pay_Type       pt
                                   ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                                      AND pt.Is_Deleted = 0
                                      AND pt.Is_Nondiscretionary = 1
                       UNION ALL
                       SELECT  DISTINCT
                               tkey.Timecard_Header_Id,
                               tcg.Expense_Date,
                               tcg.Expense_Amount,
                               tcg.Expense_Rate,
                               'expense' AS source,
                               tcg.Pay_Type_Id
                       FROM
                               (
                                   SELECT DISTINCT
                                          Timecard_Header_Id
                                   FROM
                                          #tmp_keys_Overtime_non
                               )                   tkey
                           JOIN
                               CapsPay.Tc_Expense  tcg
                                   ON tcg.Timecard_Header_Id = tkey.Timecard_Header_Id
                                      AND tcg.Is_Deleted = 0
                           JOIN
                               CapsPay.Pr_Pay_Type pt
                                   ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                                      AND pt.Is_Deleted = 0
                                      AND pt.Is_Nondiscretionary = 1
                       UNION ALL
                       SELECT  DISTINCT
                               tcg.Timecard_Header_Id,
                               tcg.Other_Pay_Date,
                               tcg.Other_Pay_Total_Gross,
                               tcg.Other_Pay_Rate,
                               'otherpay' AS source,
                               tcg.Pay_Type_Id
                       FROM
                               (
                                   SELECT DISTINCT
                                          Timecard_Header_Id
                                   FROM
                                          #tmp_keys_Overtime_non
                               )                    tkey
                           JOIN
                               CapsPay.Tc_Other_Pay tcg
                                   ON tcg.Timecard_Header_Id = tkey.Timecard_Header_Id
                                      AND tcg.Is_Deleted = 0
                           JOIN
                               CapsPay.Pr_Pay_Type  pt
                                   ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                                      AND pt.Is_Deleted = 0
                                      AND pt.Is_Nondiscretionary = 1
                   ) tmp;


            -- Overal gross  

            DROP TABLE IF EXISTS #tmp_nondisc_gross;
            SELECT
                 a.Timecard_Header_Id,
                 a.Work_Start_Date,
                 a.G_Gross,
                 a.Pay_Rate,
                 a.source,
                 a.Pay_Type_Id
            INTO #tmp_nondisc_gross
            FROM
                 (
                     SELECT
                         Timecard_Header_Id,
                         Work_Start_Date,
                         G_Gross,
                         Pay_Rate,
                         source,
                         Pay_Type_Id
                     FROM
                         #tmp_nondisc_gross1
                     UNION
                     SELECT
                         Timecard_Header_Id,
                         Work_Start_Date,
                         G_Gross,
                         Pay_Rate,
                         source,
                         Pay_Type_Id
                     FROM
                         #tmp_nondisc_gross2
                     UNION
                     SELECT
                         Timecard_Header_Id,
                         Work_Start_Date,
                         G_Gross,
                         Pay_Rate,
                         source,
                         Pay_Type_Id
                     FROM
                         #tmp_nondisc_gross3
                 ) AS a;

            DROP TABLE IF EXISTS #tmp_total_nondisc_gross;
            SELECT
                 Timecard_Header_Id,
                 SUM(G_Gross) AS nondiscgross
            INTO #tmp_total_nondisc_gross
            FROM
                 #tmp_nondisc_gross
            GROUP BY
                 Timecard_Header_Id;

            DROP TABLE IF EXISTS #tmp_total_work_hours;
            SELECT
                 Timecard_Header_Id,
                 SUM(work_hours) AS total_work_hours
            INTO #tmp_total_work_hours
            FROM
                 #tmp_keys
            GROUP BY
                 Timecard_Header_Id;

            -- Checking wages for  non-exempt employee  

            DROP TABLE IF EXISTS #tmp_distinct_records;
            SELECT DISTINCT
                   Timecard_Header_Id,
                   Pay_Rate
            INTO   #tmp_distinct_records
            FROM
                   #tmp_nondisc_gross2;


            DROP TABLE IF EXISTS #tmp_total_Pay_Rate;
            SELECT
                 Timecard_Header_Id,
                 SUM(Pay_Rate) AS Pay_Rate
            INTO #tmp_total_Pay_Rate
            FROM
                 #tmp_distinct_records
            GROUP BY
                 Timecard_Header_Id;

            -- non-exempt employee  
            -- Overtime rate will change when a non-exempt employee is paid non discretionary payment in addition to their wages  

            IF EXISTS
                (
                    SELECT
                        '1'
                    FROM
                        #tmp_distinct_records (NOLOCK)
                )
                BEGIN

                    SELECT  DISTINCT
                            tmpkey.Timecard_Header_Id,
                            tmpkey.Pay_Rate,
                            tcg.nondiscgross,
                            tch.Work_Start_Date,
                            IIF(tmpkey.Guarantee_Hours > 0, tmpkey.Guarantee_Hours, twh.total_work_hours) AS g_hours,
                            tmpkey.Rate_Units,
                            CASE
                                WHEN guar_hour.Rate_Units IN (
                                                                 'D', 'W'
                                                             )
                                    THEN
                            (guar_hour.Pay_Rate / guar_hour.Guarantee_Hours) + (tcg.nondiscgross / twh.total_work_hours)
                                ELSE
                                    guar_hour.Pay_Rate + (tcg.nondiscgross / twh.total_work_hours)
                            END                                                                           AS new_payrate
                    INTO    #tmp_final
                    FROM
                            #tmp_total_nondisc_gross  tcg
                        JOIN
                            CapsPay.Tc_Timecard_Gross tch
                                ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                   AND tch.Is_Deleted = 0
                        JOIN
                            #tmp_keys_exempt          tmpkey
                                ON tmpkey.Timecard_Header_Id = tcg.Timecard_Header_Id
                        JOIN
                            #tmp_keys                 guar_hour
                                ON guar_hour.Timecard_Header_Id = tcg.Timecard_Header_Id
                                   AND guar_hour.G_Date = tch.Work_Start_Date
                        JOIN
                            #tmp_total_work_hours     twh
                                ON twh.Timecard_Header_Id = tcg.Timecard_Header_Id;

                    UPDATE
                            tcg
                    SET
                            tcg.G_Calc_Pay_Rate = final.new_payrate,
                            tcg.G_Gross = CONVERT(DECIMAL(20, 2), (tcg.G_Hours * final.new_payrate * tcg.Scale)),
                            tcg.Updated_On = GETDATE(),
                            tcg.Updated_By = @P_User_Id,
                            tcg.Hourly_Ot_Rate = new_payrate,
                            tcg.Hourly_Pay_Rate = new_payrate
                    FROM
                            CapsPay.Tc_Timecard_Gross tcg
                        JOIN
                            CapsPay.Tc_Timecard_Day   tcd
                                ON tcd.Timecard_Header_Id = tcg.Timecard_Header_Id
                                   AND tcd.Is_Deleted = 0
                        JOIN
                            #tmp_final                final
                                ON final.Timecard_Header_Id = tcg.Timecard_Header_Id
                                   AND final.Work_Start_Date = tcg.Work_Start_Date
                        JOIN
                            #tmp_keys_exempt          keys
                                ON keys.Timecard_Header_Id = tcd.Timecard_Header_Id
                        JOIN
                            CapsPay.Pr_Tax_States     st
                                ON keys.Work_State = st.State_Code
                                   AND st.Is_Deleted = 0
                                   AND st.Is_Nondiscretionary = 1
                                   AND st.Is_Affects_OT_Rule = 1
                                   AND st.State_Code = 'CA'
                        JOIN
                            CapsPay.Pr_Pay_Type       pt
                                ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                                   AND Is_Overtime_Pay = 1
                                   AND pt.Is_Deleted = 0
                    WHERE
                            tcg.Timecard_Header_Id = @P_Timecard_Header_Id
                            AND tcg.Is_Deleted = 0
                            AND tcg.Is_Meal_Penalty != 1
                            AND keys.IsExempt = 0;
                END;

            -- Non union  
            -- Non union workers in CA only when they are getting paid overtime  

            IF EXISTS
                (
                    SELECT
                        '1'
                    FROM
                        #tmp_keys_Overtime_non
                    WHERE
                        IsExempt = 1
                )
                BEGIN

                    DROP TABLE IF EXISTS #tmp_final1;
                    SELECT  DISTINCT
                            tmpkey.Timecard_Header_Id,
                            tmpkey.Pay_Rate,
                            tcg.nondiscgross,
                            tch.Work_Start_Date,
                            IIF(tmpkey.Guarantee_Hours > 0, tmpkey.Guarantee_Hours, twh.total_work_hours) AS g_hours,
                            tmpkey.Rate_Units,
                            CASE
                                WHEN guar_hour.Rate_Units IN (
                                                                 'D', 'W'
                                                             )
                                    THEN
                            (guar_hour.Pay_Rate / guar_hour.Guarantee_Hours) + (tcg.nondiscgross / twh.total_work_hours)
                                ELSE
                                    guar_hour.Pay_Rate + (tcg.nondiscgross / twh.total_work_hours)
                            END                                                                           AS new_payrate
                    INTO    #tmp_final1
                    FROM
                            #tmp_total_nondisc_gross  tcg
                        JOIN
                            CapsPay.Tc_Timecard_Gross tch
                                ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                   AND tch.Is_Deleted = 0
                        JOIN
                            #tmp_keys_Overtime_non    tmpkey
                                ON tmpkey.Timecard_Header_Id = tcg.Timecard_Header_Id
                        JOIN
                            #tmp_keys                 guar_hour
                                ON guar_hour.Timecard_Header_Id = tcg.Timecard_Header_Id
                                   AND guar_hour.G_Date = tch.Work_Start_Date
                        JOIN
                            #tmp_total_work_hours     twh
                                ON twh.Timecard_Header_Id = tcg.Timecard_Header_Id;

                    UPDATE
                            tcg
                    SET
                            tcg.G_Calc_Pay_Rate = final.new_payrate,
                            tcg.G_Gross = CONVERT(DECIMAL(20, 2), (tcg.G_Hours * final.new_payrate * tcg.Scale)),
                            tcg.Updated_On = GETDATE(),
                            tcg.Updated_By = @P_User_Id,
                            tcg.Hourly_Ot_Rate = new_payrate,
                            tcg.Hourly_Pay_Rate = new_payrate
                    FROM
                            CapsPay.Tc_Timecard_Gross tcg
                        JOIN
                            CapsPay.Tc_Timecard_Day   tcd
                                ON tcd.Timecard_Header_Id = tcg.Timecard_Header_Id
                                   AND tcd.Is_Deleted = 0
                        JOIN
                            #tmp_final1               final
                                ON final.Timecard_Header_Id = tcg.Timecard_Header_Id
                                   AND final.Work_Start_Date = tcg.Work_Start_Date
                        JOIN
                            #tmp_keys_Overtime_non    keys
                                ON keys.Timecard_Header_Id = tcd.Timecard_Header_Id
                        JOIN
                            CapsPay.Pr_Tax_States     st
                                ON keys.Work_State = st.State_Code
                                   AND st.Is_Deleted = 0
                                   AND st.Is_Nondiscretionary = 1
                                   AND st.Is_Affects_OT_Rule = 1
                                   AND st.State_Code = 'CA'
                        JOIN
                            CapsPay.Pr_Pay_Type       pt
                                ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                                   AND Is_Overtime_Pay = 1
                                   AND pt.Is_Deleted = 0
                    WHERE
                            tcg.Timecard_Header_Id = @P_Timecard_Header_Id
                            AND tcg.Is_Deleted = 0
                            AND tcg.Is_Meal_Penalty != 1;

                END;

        END TRY
        BEGIN CATCH
            DECLARE @ErrorMessage NVARCHAR(4000);
            DECLARE @ErrorSeverity INT;
            DECLARE @ErrorState INT;

            SET @ErrorMessage
                = CONCAT(
                            'Error occured in procedure ', ISNULL(ERROR_PROCEDURE(), 'no sproc'), ' at line number ',
                            ISNULL(ERROR_LINE(), '0'), ' and error message is ', ERROR_MESSAGE()
                        );
            SET @ErrorSeverity = ERROR_SEVERITY();
            SET @ErrorState = ERROR_STATE();

            RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
        END CATCH;
    END;
