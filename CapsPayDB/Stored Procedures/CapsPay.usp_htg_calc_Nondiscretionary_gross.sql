SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[usp_htg_calc_Nondiscretionary_gross] 
    @P_Timecard_Header_Id BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	   BEGIN TRY
   DROP TABLE IF EXISTS #tmp_gross_lines;
    SELECT tcg.*
    INTO #tmp_gross_lines
    FROM
    (
        SELECT DISTINCT
               tcd.Timecard_Header_Id,
               tcd.Timecard_Day_Id,
               tcd.G_Date,
               tcd.Pay_Rate AS Pay_rate,
               tcg.Pay_Type_Id,
               tcg.G_Calc_Pay_Rate,
               CASE
                   WHEN tcg.G_Mult > 4000 THEN
                       '1.00X'
                   ELSE
                       CONCAT(CONVERT(VARCHAR, ROUND(CAST(CAST(tcg.G_Mult AS FLOAT) / 100 AS DECIMAL(5, 2)), 2)), 'X')
               END AS G_mult,
               CASE
                   WHEN tcd.G_Guarantee_Hours > 0 THEN
                       tcd.G_Guarantee_Hours
                   ELSE
                       CASE
                           WHEN ISNULL(tcg.Pay_Type_Code, '') LIKE 'FR-%' THEN
                               '1.00'
                           ELSE
                               ISNULL(tch.Guarantee_Hours, 0)
                       END
               END AS Pay_units,
               ISNULL(tcg.G_Mp1units, 0) AS Mp1_units,
               ISNULL(tcg.G_Mp2units, 0) AS Mp2_units,
               tcg.Pay_Type AS Sortorder,
               ISNULL(tch.Pay_Rate, tcg.G_Gross) AS G_gross,
               0 AS Expense_Amount,
               0 AS other_pay_total_gross,
               tch.Rate_Units,
               tcd.G_Time_In,
               tcd.G_Time_Out
        FROM CapsPay.Tc_Timecard_Header tch
            INNER JOIN CapsPay.Tc_Timecard_Day tcd
                ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
                   AND tcd.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Timecard_Gross tcg
                ON tcd.Timecard_Day_Id = tcg.Timecard_Day_Id
                   AND tcg.Is_Deleted = 0
            LEFT JOIN CapsPay.Su_Location loc
                ON tcd.Location_Id = loc.Location_Id
                   AND loc.Is_Deleted = 0
            LEFT JOIN CapsPay.Em_Occupation occ
                ON tcd.Occupation_Id = occ.Occupation_Id
                   AND occ.Is_Deleted = 0
            LEFT JOIN CapsPay.Hg_Schedule_Occupation sched_occ
                ON occ.Schedule_Occupation_Id = sched_occ.Schedule_Occupation_Id
                   AND sched_occ.Is_Deleted = 0
            LEFT JOIN CapsPay.Hg_Schedule_Occupation sched_occ2
                ON tcg.Schedule_Occupation_Id = sched_occ2.Schedule_Occupation_Id
                   AND sched_occ2.Is_Deleted = 0
			INNER JOIN CapsPay.Tc_Timecard_Type typ 
				ON typ.Timecard_Type_Id = tch.Timecard_Type_Id
					AND typ.Is_Deleted=0
					AND typ.Timecard_Type NOT IN('VENUE','HRC')
        WHERE tch.Timecard_Header_Id = @P_Timecard_Header_Id
              AND tch.Is_Deleted = 0
              AND tcg.Is_Nondiscretionary = 1
        UNION ALL
        SELECT DISTINCT
               tch.Timecard_Header_Id,
               NULL AS Timecard_Day_Id,
               tce.Expense_Date,
               NULL AS Pay_rate,
               tce.Pay_Type_Id,
               CONVERT(DECIMAL(20, 6), Expense_Rate) AS G_calc_pay_rate,
               CONCAT(CONVERT(VARCHAR, ROUND(CAST(CAST(exp_def.Scale_Rate AS FLOAT) AS DECIMAL(5, 2)), 2)), 'X') AS G_mult,
               -- tce.Scale
               0 AS Pay_units,
               0 AS Mp1_units,
               0 AS Mp2_units,
               0 AS Sortorder,
               0 AS G_gross,
               CONVERT(DECIMAL(20, 6), ISNULL(tce.Expense_Amount, 0)) AS Expense_Amount,
               CONVERT(DECIMAL(20, 6), 0.00) AS other_pay_total_gross,
               tch.Rate_Units,
               0 AS G_Time_In,
               0 AS G_Time_out
        FROM CapsPay.Tc_Timecard_Header tch
            INNER JOIN CapsPay.Tc_Timecard_Day tcd
                ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
                   AND tcd.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Expense tce
                ON tcd.Timecard_Header_Id = tce.Timecard_Header_Id
                   AND tce.Is_Deleted = 0
            INNER JOIN CapsPay.As_Expense_Definition exp_def
                ON exp_def.Expense_Definition_Id = tce.Expense_Definition_Id
                   AND exp_def.Is_Deleted = 0
            LEFT JOIN CapsPay.Su_Location loc
                ON tcd.Location_Id = loc.Location_Id
                   AND loc.Is_Deleted = 0
            LEFT JOIN CapsPay.Em_Occupation occ
                ON tcd.Occupation_Id = occ.Occupation_Id
                   AND occ.Is_Deleted = 0
            LEFT JOIN CapsPay.Hg_Schedule_Occupation sched_occ
                ON occ.Schedule_Occupation_Id = sched_occ.Schedule_Occupation_Id
                   AND 0 = sched_occ.Is_Deleted
            LEFT JOIN CapsPay.Hg_Schedule_Occupation sched_occ2
                ON tce.Schedule_Occupation_Id = sched_occ2.Schedule_Occupation_Id
                   AND 0 = sched_occ2.Is_Deleted
			INNER JOIN CapsPay.Tc_Timecard_Type typ 
				ON typ.Timecard_Type_Id = tch.Timecard_Type_Id
					AND typ.Is_Deleted=0
					AND typ.Timecard_Type NOT IN('VENUE','HRC')
        WHERE tch.Timecard_Header_Id = @P_Timecard_Header_Id
              AND tch.Is_Deleted = 0
              AND tce.Is_Nondiscretionary = 1
        UNION ALL
        SELECT DISTINCT
               tco.Timecard_Header_Id,
               NULL AS Timecard_Day_Id,
               tco.Other_Pay_Date,
               tco.Other_Pay_Rate AS Pay_rate,
               tco.Pay_Type_Id,
               CASE
                   WHEN other_pay_def.Is_Pay_Using_Occ_Scale_Rate = 0 THEN
                       CONVERT(DECIMAL(20, 6), tco.Other_Pay_Rate)
                   ELSE
                       tch.Pay_Rate
               END AS G_calc_pay_rate,
               CASE
                   WHEN other_pay_def.Is_Pay_Using_Occ_Scale_Rate = 0 THEN
                       '1.00X'
                   ELSE
                       CONCAT(CAST(ROUND(other_pay_def.Scale_Rate, 2) AS CHAR(10)), 'X')
               END AS G_mult,
               0 AS Pay_units,
               0 AS Mp1_units,
               0 AS Mp2_units,
               CONCAT(4000, other_pay_def.Am_Pay_Code) AS Sortorder,
               0 AS G_gross,
               0 AS Expense_Amount,
               CONVERT(DECIMAL(20, 6), ISNULL(tco.Other_Pay_Total_Gross, 0)) AS other_pay_total_gross,
               tch.Rate_Units,
               0 AS G_Time_In,
               0 AS G_Time_out
        FROM CapsPay.Tc_Timecard_Header tch
            INNER JOIN CapsPay.Tc_Other_Pay tco
                ON tch.Timecard_Header_Id = tco.Timecard_Header_Id
                   AND tco.Is_Deleted = 0
            INNER JOIN CapsPay.As_Other_Pay_Definition other_pay_def
                ON tco.Other_Pay_Definition_Id = other_pay_def.Other_Pay_Definition_Id
            LEFT OUTER JOIN CapsPay.Tc_Timecard_Day tcd
                ON tco.Timecard_Day_Id = tcd.Timecard_Day_Id
                   AND tcd.Is_Deleted = 0
            LEFT JOIN CapsPay.Su_Location loc
                ON tch.Location_Id = loc.Location_Id
                   AND loc.Is_Deleted = 0
            LEFT JOIN CapsPay.Em_Occupation occ
                ON tch.Occupation_Id = occ.Occupation_Id
                   AND 0 = occ.Is_Deleted
            LEFT JOIN CapsPay.Hg_Schedule_Occupation sched_occ
                ON occ.Schedule_Occupation_Id = sched_occ.Schedule_Occupation_Id
                   AND sched_occ.Is_Deleted = 0
			INNER JOIN CapsPay.Tc_Timecard_Type typ 
				ON typ.Timecard_Type_Id = tch.Timecard_Type_Id
					AND typ.Is_Deleted=0
					AND typ.Timecard_Type NOT IN ('VENUE','HRC')
        WHERE tch.Timecard_Header_Id = @P_timecard_header_id
              AND tco.Is_Nondiscretionary = 1
    ) AS tcg;

	DROP TABLE IF EXISTS #tmp_final
    SELECT Timecard_Header_Id,
		   G_Date,
		   Rate_Units,
           SUM(G_gross) AS g_gross,
           SUM(Pay_units)AS units,
		   sum(Expense_Amount+other_pay_total_gross) AS expense_amount,
           CASE
               WHEN Rate_Units IN ('D','W') THEN
                   SUM(G_gross+Expense_Amount+other_pay_total_gross) / NULLIF(SUM(Pay_units),0)
           END AS hourly_pay_rate
		   ,
           CASE
               WHEN Rate_Units = 'H' THEN
                 SUM(G_gross)+ (SUM(Expense_Amount + other_pay_total_gross) / NULLIF(SUM(G_Time_Out - G_Time_In),0))
           END AS hourgross
	INTO #tmp_final
    FROM #tmp_gross_lines
    GROUP BY Timecard_Header_Id,
             G_Date,
             Rate_Units;

UPDATE tcg
SET tcg.G_Calc_Pay_Rate = IIF(t1.Rate_Units = 'H', t1.hourgross, t1.hourly_pay_rate)
FROM #tmp_final t1
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON t1.G_Date = tcg.Work_Start_Date
           AND tcg.Is_Deleted = 0
           AND tcg.Timecard_Header_Id = t1.Timecard_Header_Id
           AND tcg.Is_Nondiscretionary = 1;
		   
UPDATE tcg
SET tcg.G_Gross = CONVERT(DECIMAL(20,6),ISNULL( tcg.G_Calc_Pay_Rate,0)*(ISNULL(tcg.G_Mult,0)/100)*ISNULL(tcg.G_Hours,0)) FROM #tmp_final t1
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON t1.G_Date = tcg.Work_Start_Date
           AND tcg.Is_Deleted = 0
           AND tcg.Timecard_Header_Id = t1.Timecard_Header_Id
           AND tcg.Is_Nondiscretionary = 1;

			 END TRY

    BEGIN CATCH
        THROW;
    END CATCH;
END;
 
GO
