SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE [CapsPay].[usp_htg_calc_Nondiscretionary_gross]
	@P_Timecard_Header_Id BIGINT,
    @P_User_Id INT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    BEGIN TRY
        DROP TABLE IF EXISTS #tmp_keys;
        DROP TABLE IF EXISTS #tmp_nondisc_gross;
        DROP TABLE IF EXISTS #tmp_total_gross;
        DROP TABLE IF EXISTS #tmp_final;

        IF @P_User_Id IS NULL
            SET @P_User_Id =
        (
            SELECT Updated_By
            FROM CapsPay.Tc_Timecard_Header
            WHERE Timecard_Header_Id = @P_Timecard_Header_Id
        )   ;

        SELECT tch.Timecard_Header_Id,
               tcg.Timecard_Day_Id,
               tcd.G_Date AS G_Date,
               IIF(tcd.Pay_Rate > 0, tcd.Pay_Rate, tch.Pay_Rate) AS Pay_Rate,
               IIF(tcd.G_Guarantee_Hours > 0, tcd.G_Guarantee_Hours, tch.Guarantee_Hours) AS Guarantee_Hours,
               SUM(tcg.G_Hours) AS work_hours,
               tch.Rate_Units,
               tcg.Union_Local_Id,
               st.Is_Affects_MP_Rule,
               st.Is_Affects_OT_Rule
        INTO #tmp_keys
        FROM CapsPay.Tc_Timecard_Header tch
            JOIN CapsPay.Tc_Timecard_Day tcd
                ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcd.Is_Deleted = 0
            JOIN CapsPay.Pa_Batch pb
                ON pb.Batch_Id = tch.Batch_Id
                   AND pb.Is_Deleted = 0
            JOIN CapsPay.Cl_Project proj
                ON proj.Project_Id = pb.Project_Id
                   AND proj.Is_Deleted = 0
                   AND proj.Is_Use_Nondiscretionary_Paycodes = 1
            JOIN CapsPay.Cl_Client cl
                ON cl.Client_Id = proj.Client_Id
                   AND cl.Is_Deleted = 0
                   AND cl.Is_Use_Nondiscretionary_Paycodes = 1
            JOIN CapsPay.Ax_Union_Local un
                ON un.Union_Local_Id = tch.Union_Local_Id
                   AND un.Is_Deleted = 0
                   AND un.Is_Use_Nondiscretionary_Paycodes = 1
            JOIN CapsPay.vw_Tc_Timecard_Gross tcg
                ON tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
                   AND tcg.Is_Deleted = 0
            JOIN CapsPay.Pr_Tax_States st
                ON tcg.Work_State = st.State_Code
                   AND st.Is_Deleted = 0
                   AND st.Is_Nondiscretionary = 1
        WHERE tcg.Timecard_Header_Id = @P_Timecard_Header_Id
              AND tcg.Is_Actual_Work = 1
        GROUP BY tch.Timecard_Header_Id,
                 tcg.Timecard_Day_Id,
                 tcd.G_Date,
                 IIF(tcd.Pay_Rate > 0, tcd.Pay_Rate, tch.Pay_Rate),
                 IIF(tcd.G_Guarantee_Hours > 0, tcd.G_Guarantee_Hours, tch.Guarantee_Hours),
                 tch.Rate_Units,
                 tcg.Union_Local_Id,
                 st.Is_Affects_MP_Rule,
                 st.Is_Affects_OT_Rule
        ORDER BY 1;

        SELECT DISTINCT
               tmp.Timecard_Day_Id,
               tmp.Work_Start_Date,
               tmp.G_Gross
        INTO #tmp_nondisc_gross
        FROM
        (
            SELECT tcg.Timecard_Day_Id,
                   tcg.Work_Start_Date,
                   tcg.G_Gross
            FROM #tmp_keys tkey
                JOIN CapsPay.vw_Tc_Timecard_Gross tcg
                    ON tcg.Timecard_Header_Id = tkey.Timecard_Header_Id
                       AND tcg.Is_Deleted = 0
                JOIN CapsPay.Pr_Pay_Type pt
                    ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                       AND pt.Is_Deleted = 0
                       AND pt.Is_Nondiscretionary = 1
            UNION ALL
            SELECT tcd.Timecard_Day_Id,
                   tcg.Expense_Date,
                   tcg.Expense_Amount
            FROM #tmp_keys tkey
                JOIN CapsPay.vw_Tc_Expense tcg
                    ON tcg.Timecard_Header_Id = tkey.Timecard_Header_Id
                       AND tcg.Is_Deleted = 0
                JOIN CapsPay.Tc_Timecard_Day tcd
                    ON tcd.Timecard_Header_Id = tkey.Timecard_Header_Id
                       AND tcd.Is_Deleted = 0
                JOIN CapsPay.Pr_Pay_Type pt
                    ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                       AND pt.Is_Deleted = 0
                       AND pt.Is_Nondiscretionary = 1
            UNION ALL
            SELECT tcg.Timecard_Day_Id,
                   tcg.Other_Pay_Date,
                   tcg.Other_Pay_Total_Gross
            FROM #tmp_keys tkey
                JOIN CapsPay.vw_Tc_Other_Pay tcg
                    ON tcg.Timecard_Header_Id = tkey.Timecard_Header_Id
                       AND tcg.Is_Deleted = 0
                JOIN CapsPay.Tc_Timecard_Day tcd
                    ON tcd.Timecard_Header_Id = tkey.Timecard_Header_Id
                       AND tcd.Is_Deleted = 0
                JOIN CapsPay.Pr_Pay_Type pt
                    ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                       AND pt.Is_Deleted = 0
                       AND pt.Is_Nondiscretionary = 1
        ) tmp;


        SELECT Timecard_Day_Id,
               Work_Start_Date,
               SUM(G_Gross) AS nondiscgross
        INTO #tmp_total_gross
        FROM #tmp_nondisc_gross
        GROUP BY Work_Start_Date,
                 Timecard_Day_Id;

        SELECT tmpkey.Timecard_Day_Id,
               tcg.Work_Start_Date,
               tmpkey.Pay_Rate,
               tcg.nondiscgross,
               IIF(tmpkey.Guarantee_Hours > 0, tmpkey.Guarantee_Hours, tmpkey.work_hours) AS g_hours,
               (tmpkey.Pay_Rate + tcg.nondiscgross) AS a,
               Rate_Units,
               CASE
                   WHEN Rate_Units IN ( 'D', 'W' ) THEN
               (tmpkey.Pay_Rate + tcg.nondiscgross)
               / IIF(tmpkey.Guarantee_Hours > 0, tmpkey.Guarantee_Hours, tmpkey.work_hours)
                   ELSE
                       tmpkey.Pay_Rate
                       + (tcg.nondiscgross / IIF(tmpkey.Guarantee_Hours > 0, tmpkey.Guarantee_Hours, tmpkey.work_hours))
               END AS new_payrate
        INTO #tmp_final
        FROM #tmp_total_gross tcg
            JOIN #tmp_keys tmpkey
                ON tcg.Timecard_Day_Id = tmpkey.Timecard_Day_Id;
				SELECT * FROM #tmp_final
        UPDATE tcg
        SET tcg.G_Calc_Pay_Rate = final.new_payrate,
            tcg.G_Gross = tcg.G_Hours * final.new_payrate * tcg.Scale,
            tcg.Updated_On = GETDATE(),
            tcg.Updated_By = @P_User_Id,
			tcg.Hourly_Ot_Rate=new_payrate,
			tcg.Hourly_Pay_Rate=new_payrate
   FROM CapsPay.Tc_Timecard_Gross tcg
            JOIN #tmp_final final
                ON final.Timecard_Day_Id = tcg.Timecard_Day_Id
            JOIN #tmp_keys KEys
                ON KEys.Timecard_Day_Id = tcg.Timecard_Day_Id
                   AND KEys.Is_Affects_MP_Rule = 1
        WHERE tcg.Timecard_Header_Id = @P_Timecard_Header_Id
              AND tcg.Is_Deleted = 0
              AND tcg.Is_Meal_Penalty = 1;

        UPDATE tcg
        SET tcg.G_Calc_Pay_Rate = final.new_payrate,
            tcg.G_Gross = tcg.G_Hours * final.new_payrate * tcg.Scale,
            tcg.Updated_On = GETDATE(),
            tcg.Updated_By = @P_User_Id,
			tcg.Hourly_Ot_Rate=new_payrate,
			tcg.Hourly_Pay_Rate=new_payrate
       FROM CapsPay.Tc_Timecard_Gross tcg
            JOIN CapsPay.Tc_Timecard_Day tcd
                ON tcd.Timecard_Day_Id = tcg.Timecard_Day_Id
                   AND tcd.Is_Deleted = 0
            JOIN #tmp_final final
                ON final.Timecard_Day_Id = tcg.Timecard_Day_Id
            JOIN #tmp_keys keys
                ON keys.Timecard_Day_Id = tcd.Timecard_Day_Id
                   AND keys.Is_Affects_OT_Rule = 1
        WHERE tcg.Timecard_Header_Id = @P_Timecard_Header_Id
              AND tcg.Is_Deleted = 0
              AND tcg.G_Mult != 100
              AND tcg.Is_Meal_Penalty != 1;


    END TRY
    BEGIN CATCH
        THROW;
    END CATCH;
END;

GO
