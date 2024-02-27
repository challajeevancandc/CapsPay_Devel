SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE [CapsPay].[usp_htg_calc_Nondiscretionary_gross]  @P_Timecard_Header_Id BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    BEGIN TRY
        DROP TABLE IF EXISTS #tmp_keys;
        DROP TABLE IF EXISTS #tmp_gross;
        DROP TABLE IF EXISTS #tmp_total_gross;
        DROP TABLE IF EXISTS #tmp_final;

        SELECT tcd.G_Date AS G_Date,
               IIF(tcd.Pay_Rate > 0, tcd.Pay_Rate, tch.Pay_Rate) AS Pay_Rate,
               IIF(tcd.G_Guarantee_Hours > 0, tcd.G_Guarantee_Hours, tch.Guarantee_Hours) AS Guarantee_Hours,
               SUM(tcg.G_Hours) AS work_hours,
               tch.Rate_Units
        INTO #tmp_keys
        FROM CapsPay.Tc_Timecard_Header tch
            JOIN CapsPay.Tc_Timecard_Day tcd
                ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcd.Is_Deleted = 0
            JOIN CapsPay.vw_Tc_Timecard_Gross tcg
                ON tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
                   AND tcg.Is_Deleted = 0
        WHERE tcg.Timecard_Header_Id = @P_Timecard_Header_Id
              AND tcg.Is_Actual_Work = 1
        GROUP BY tcd.G_Date,
                 IIF(tcd.Pay_Rate > 0, tcd.Pay_Rate, tch.Pay_Rate),
                 IIF(tcd.G_Guarantee_Hours > 0, tcd.G_Guarantee_Hours, tch.Guarantee_Hours),
                 tch.Rate_Units
        ORDER BY 1;

        SELECT tmp.Work_Start_Date,
               tmp.G_Gross
        INTO #tmp_gross
        FROM
        (
            SELECT tcg.Work_Start_Date,
                   tcg.G_Gross
            FROM CapsPay.vw_Tc_Timecard_Gross tcg
			JOIN CapsPay.Ax_Union_Local loc ON loc.Union_Local_Id = tcg.Union_Local_Id AND loc.Is_Deleted=0
            WHERE tcg.Timecard_Header_Id = @P_Timecard_Header_Id
                  AND tcg.Is_Deleted = 0
                  AND tcg.Is_Nondiscretionary = 1
				  AND tcg.Work_State='CA'
				  AND loc.Union_Id='NON'
            UNION ALL
            SELECT tcg.Expense_Date,
                   tcg.Expense_Amount
            FROM CapsPay.Tc_Timecard_Header tch
			JOIN CapsPay.vw_Tc_Expense tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id AND tcg.Is_Deleted=0
			JOIN CapsPay.Ax_Union_Local loc ON loc.Union_Local_Id = tch.Union_Local_Id AND loc.Is_Deleted=0
            WHERE tcg.Timecard_Header_Id = @P_Timecard_Header_Id
                  AND tch.Is_Deleted = 0
                  AND tcg.Is_Nondiscretionary = 1
				  AND loc.Union_Id='NON'
				  AND tcg.Work_State='CA'
            UNION ALL
            SELECT tcg.Other_Pay_Date,
                   tcg.Other_Pay_Total_Gross
            FROM CapsPay.Tc_Timecard_Header tch 
			JOIN CapsPay.vw_Tc_Other_Pay tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id AND tcg.Is_Deleted=0
			JOIN CapsPay.Ax_Union_Local loc ON loc.Union_Local_Id = tch.Union_Local_Id AND loc.Is_Deleted=0 
            WHERE tcg.Timecard_Header_Id = @P_Timecard_Header_Id
                  AND tch.Is_Deleted = 0
                  AND tcg.Is_Nondiscretionary = 1
				  AND loc.Union_Id='NON'
				  AND tcg.Work_State='CA'
        ) tmp;

        SELECT Work_Start_Date,
               SUM(G_Gross) AS nondiscgross
        INTO #tmp_total_gross
        FROM #tmp_gross
        GROUP BY Work_Start_Date;


        SELECT tcg.Work_Start_Date,
               tmpkey.Pay_Rate,
               tcg.nondiscgross,
               IIF(tmpkey.Guarantee_Hours > 0, tmpkey.Guarantee_Hours, tmpkey.work_hours) AS g_hours,
			   (tmpkey.Pay_Rate + tcg.nondiscgross) AS a,Rate_Units,
               CASE
                   WHEN Rate_Units IN ( 'D', 'W' ) THEN
               (tmpkey.Pay_Rate + tcg.nondiscgross)
               / IIF(tmpkey.Guarantee_Hours > 0, tmpkey.Guarantee_Hours, tmpkey.work_hours)
				  else
                       tmpkey.Pay_Rate
                       + (tcg.nondiscgross / IIF(tmpkey.Guarantee_Hours > 0, tmpkey.Guarantee_Hours, tmpkey.work_hours))
               END AS new_payrate
        INTO #tmp_final
        FROM #tmp_total_gross tcg
            JOIN #tmp_keys tmpkey
                ON tcg.Work_Start_Date = tmpkey.G_Date;
			
        UPDATE tcg
        SET tcg.G_Calc_Pay_Rate = final.new_payrate,
            tcg.G_Gross = tcg.G_Hours * final.new_payrate * (tcg.G_Mult / 100)
        FROM CapsPay.Tc_Timecard_Gross tcg
            JOIN #tmp_final final
                ON final.Work_Start_Date = tcg.Work_Start_Date
        WHERE tcg.Timecard_Header_Id = @P_Timecard_Header_Id
              AND tcg.Is_Deleted = 0
              AND tcg.Is_Nondiscretionary = 1
			  AND tcg.Work_State='CA'
			  AND tcg.Union_Id='NON';

        DROP TABLE IF EXISTS #tmp_keys;
        DROP TABLE IF EXISTS #tmp_gross;
        DROP TABLE IF EXISTS #tmp_total_gross;
        DROP TABLE IF EXISTS #tmp_final;

    END TRY
    BEGIN CATCH
        THROW;
    END CATCH;
END;

GO
