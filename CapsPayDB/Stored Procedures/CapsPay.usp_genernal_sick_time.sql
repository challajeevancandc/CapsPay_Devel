SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE CapsPay.usp_genernal_sick_time
@start_date DATE,
@end_date DATE 
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ UNCOMMITTED;

 INSERT INTO CapsPay.Sick_Time_Data
SELECT Cl.Client_Id,
       proj.Project_Id,
       ps.Eor_Employee_Id,
       invg.Invoice_Group_Id,
       ps.Pay_Sheet_Id,
       pb.Batch_Id,
       tch.Timecard_Header_Id,
       tch.Timecard_Header_Adjusted_From_Id,
       siczip.sick_rule_id,
       tcg.Work_Start_Date,
       tcg.Work_End_Date,
       tcg.G_Hours AS Total_Worked_Hours,
       tcg.Sick_Time_Hours,
       CASE
           WHEN tcg.Pay_Type IN ( 'SICK', '91', '432', '328' ) THEN
               tcg.G_Hours
           ELSE
               0
       END AS Sick_Taken_Hours,
       tch.Is_Sick_Time_Accrual,
       tcg.Work_State,
       projloc.Zip,
       ps.Pay_Date,
       ps.Pay_Year,
       GETDATE() AS Last_Run_Date
FROM CapsPay.Pa_Batch AS pb
    JOIN CapsPay.Tc_Timecard_Header tch
        ON pb.Batch_Id = tch.Batch_Id
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
    JOIN CapsPay.Cl_Project proj
        ON proj.Project_Id = pb.Project_Id
    JOIN CapsPay.Cl_Client AS Cl
        ON Cl.Client_Id = proj.Client_Id
    JOIN CapsPay.Cl_Project_Location projloc
        ON projloc.Project_Location_Id = tcg.Project_Location_Id
    JOIN CapsPay.Ps_Pay_Sheet AS ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
    LEFT JOIN CapsPay.Sick_Time_City_Zip_Code_Mapping AS siczip
        ON siczip.State = projloc.State
           AND projloc.Zip IN ( siczip.zip_from, siczip.zip_to )
           AND tcg.Work_Start_Date >= siczip.effective_date
    JOIN CapsPay.Pr_Invoice_Group AS invg
        ON invg.Invoice_Group_Id = ps.Invoice_Group_Id
WHERE invg.Is_Sent_To_Accounting = 1
      AND Cl.Is_Sick_Time_Accrual = 1
      --AND ps.Pay_Date >= CONVERT(DATE, GETDATE() - 30) 
      AND ps.Pay_Date >= @start_date;

    DROP TABLE IF EXISTS #Sick_Time_Data;
    SELECT *
    INTO #Sick_Time_Data
    FROM CapsPay.Sick_Time_Data  std
             WHERE std.Is_Expired = 0
          AND std.Is_Deleted = 0
		  AND std.Work_Start_Date >=@start_date 
		  AND std.Work_End_Date <=@end_date

		  
    DROP TABLE IF EXISTS #tmp_sick_rules;
    SELECT sr.*
    INTO #tmp_sick_rules
    FROM CapsPay.Sick_Time_Accrual_Rule sr
    WHERE sr.Rule_Name = 'GENERAL SICK TIME'
          AND sr.Is_Deleted = 0
          AND sr.Is_Active = 1;


    DROP TABLE IF EXISTS #wait_period_qualified_list;
    SELECT std.Client_Id,
           std.Eor_Employee_Id
    INTO #wait_period_qualified_list
    FROM #tmp_sick_rules sr
        JOIN #Sick_Time_Data  std
            ON 1 = 1
    WHERE  DATEDIFF(DAY, std.Day_work_start, GETDATE()) >= sr.Wait_Period_Days;


    DROP TABLE IF EXISTS #work_Dates;
    SELECT DISTINCT
           std.Client_Id,
           std.Eor_Employee_Id,
           std.Work_Start_Date,
           std.Work_End_Date
    INTO #work_Dates
    FROM #Sick_Time_Data  std
    WHERE std.Is_Negative_Adjustment = 0
          AND std.Is_Expired = 0
          AND std.Is_Deleted = 0;

    DROP TABLE IF EXISTS #work_Days;
    SELECT DISTINCT
           wd.Client_Id,
           wd.Eor_Employee_Id,
           DATEDIFF(DAY, wd.Work_Start_Date, wd.Work_End_Date) + 1 AS workdays
    INTO #work_Days
    FROM #work_Dates wd;

    DROP TABLE IF EXISTS #sum_Days;
    SELECT DISTINCT
           wd.Client_Id,
           wd.Eor_Employee_Id,
           SUM(wd.workdays) AS sumworkdays
    INTO #sum_Days
    FROM #work_Days wd
    GROUP BY wd.Client_Id,
             wd.Eor_Employee_Id;

    DROP TABLE IF EXISTS #mini_workdays_qualified_list;
    SELECT DISTINCT
           sd.Client_Id,
           sd.Eor_Employee_Id,
           sumworkdays
    INTO #mini_workdays_qualified_list
    FROM #sum_Days sd
        JOIN #tmp_sick_rules sr
            ON 1 = 1
    WHERE sd.sumworkdays >= sr.Employee_Min_Work_Days;

    --------------------hours--------------------------------------


	DROP TABLE IF EXISTS  #min_hours_qualified_list
    SELECT DISTINCT
           a.Client_Id,
           a.Eor_Employee_Id
    INTO #min_hours_qualified_list
    FROM
    (
        SELECT std.Client_Id,
               std.Eor_Employee_Id,
               SUM(std.Total_Worked_Hours) AS Total_Worked_Hours
        FROM #Sick_Time_Data  std
        WHERE std.Is_Expired = 0
              AND std.Is_Deleted = 0
        GROUP BY std.Client_Id,
                 std.Eor_Employee_Id
    ) AS a
        JOIN #tmp_sick_rules sr
            ON 1 = 1
    WHERE a.Total_Worked_Hours >= sr.Employee_Min_Work_Hours;
	
    DROP TABLE IF EXISTS #sick_hours;
    SELECT DISTINCT
           std.Client_Id,
           std.Eor_Employee_Id,
		   SUM(IIF(YEAR(std.Work_Start_Date)>=YEAR (GETDATE()),std.Total_Worked_Hours,0)) AS Total_Worked_Hours,
           SUM(std.Sick_Taken_Hours) AS Sick_Taken_Hours,
           MAX(std.Work_End_Date) AS lastworkdate,
           MAX(std.Pay_Date) AS lastpaydate,
		   SUM(IIF(YEAR(std.Work_Start_Date)<YEAR (GETDATE()),std.Total_Worked_Hours,0))AS previous_year_Worked_Hours
    INTO #sick_hours
    FROM #Sick_Time_Data  std
    WHERE std.Is_Expired = 0
          AND std.Is_Deleted = 0
    GROUP BY std.Client_Id,
             std.Eor_Employee_Id;

    DROP TABLE IF EXISTS #eligile_list;
    SELECT DISTINCT
           a.Client_Id,
           a.Eor_Employee_Id
    INTO #eligile_list
    FROM
    (
        SELECT DISTINCT
               Client_Id,
               Eor_Employee_Id
        FROM #wait_period_qualified_list
        UNION
        SELECT DISTINCT
               Client_Id,
               Eor_Employee_Id
        FROM #mini_workdays_qualified_list
        UNION
        SELECT DISTINCT
               Client_Id,
               Eor_Employee_Id
        FROM #min_hours_qualified_list
    ) AS a
    WHERE EXISTS
    (
        SELECT 1
        FROM #wait_period_qualified_list w
        WHERE w.Client_Id = a.Client_Id
              AND w.Eor_Employee_Id = a.Eor_Employee_Id
    )
          AND EXISTS
    (
        SELECT 1
        FROM #wait_period_qualified_list w
        WHERE w.Client_Id = a.Client_Id
              AND w.Eor_Employee_Id = a.Eor_Employee_Id
    )
          AND EXISTS
    (
        SELECT 1
        FROM #mini_workdays_qualified_list w
        WHERE w.Client_Id = a.Client_Id
              AND w.Eor_Employee_Id = a.Eor_Employee_Id
    );


	--INSERT INTO CapsPay.Sick_Time_Accrual_Processed_Data
	--(
	--    Client_Id,
	--    Eor_Employee_Id,
	--    Work_State,
	--    City,
	--    Total_Worked_Hours,
	--    Total_Sick_Time_Availble,
	--    Total_Sick_Time_Taken,
	--    Last_Worked_Date,
	--    Last_Paid_Date,
	--    Rehire_Date,
	--    Last_Run_Date,
	--    Num_Worked_Days,
	--    Is_Eligible,
	--    prev_year_sick_time_available,
	--    partial_hours,
	--    rule_id,
	--    is_deleted,
	--    processed_week_number,
	--    tmp_id,
	--    All_Years_Worked_Hours,
	--    First_Worked_Date,
	--    Am_Customer_Num,
	--    Is_Covid_Sick_Time,
	--    Pay_Type_Id,
	--    Employee_Work_Type,
	--    Verbiage
	--)
    SELECT DISTINCT  sh.Client_Id,
           sh.Eor_Employee_Id,
           '' AS Work_State,
           '' AS City,
           sh.Total_Worked_Hours,
           IIF(((sh.Total_Worked_Hours * sr.Accrual_Rate) / sr.Accrual_Min_Hours) <= sr.Max_Accrual_Per_Year,
               ((sh.Total_Worked_Hours * sr.Accrual_Rate) / sr.Accrual_Min_Hours),
               sr.Max_Accrual_Per_Year) AS Total_Sick_Time_Available,
           sh.Sick_Taken_Hours AS Total_Sick_Time_Taken,
           sh.lastworkdate,
           sh.lastpaydate,
           NULL AS Num_Worked_Days,
           IIF(elig.Eor_Employee_Id IS NOT NULL, 1, 0) AS Is_Eligible,
          IIF(((sh.previous_year_Worked_Hours * sr.Accrual_Rate) / sr.Accrual_Min_Hours) <= sr.Max_Accrual_Per_Year,
          ((sh.previous_year_Worked_Hours * sr.Accrual_Rate) / sr.Accrual_Min_Hours),
          sr.Max_Accrual_Per_Year) AS prev_year_sick_time_available,
           0 AS Partial_Hours,
           sr.Rule_Id,
           0 AS Is_Deleted,
           NULL AS proc_week_num,
           NULL AS Tmp_Id,
           NULL AS All_Work_Hours,
           NULL AS First_Worked_Date,
           NULL AS Am_Customer_Num,
           0 AS Is_Covid_Sick_Time,
           NULL AS Pay_Type_Id,
           NULL AS Employee_Work_Type,
           NULL AS Verbiage
    FROM #sick_hours sh
        JOIN #tmp_sick_rules sr
            ON 1 = 1
        LEFT JOIN #eligile_list elig
            ON elig.Client_Id = sh.Client_Id
               AND elig.Eor_Employee_Id = sh.Eor_Employee_Id;
END;