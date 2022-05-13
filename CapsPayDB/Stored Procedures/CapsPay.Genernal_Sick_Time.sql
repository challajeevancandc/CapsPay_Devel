CREATE PROCEDURE CapsPay.Genernal_Sick_Time
AS
BEGIN

    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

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
        JOIN CapsPay.Sick_Time_Data std
            ON 1 = 1
    WHERE std.Is_Expired = 0
          AND std.Is_Deleted = 0
          AND DATEDIFF(DAY, std.Day_work_start, GETDATE()) >= sr.Wait_Period_Days;


    DROP TABLE IF EXISTS #work_Dates;
    SELECT DISTINCT
           std.Client_Id,
           std.Eor_Employee_Id,
           std.Work_Start_Date,
           std.Work_End_Date
    INTO #work_Dates
    FROM CapsPay.Sick_Time_Data std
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
    SELECT DISTINCT
           a.Client_Id,
           a.Eor_Employee_Id
    INTO #min_hours_qualified_list
    FROM
    (
        SELECT std.Client_Id,
               std.Eor_Employee_Id,
               SUM(std.Total_Worked_Hours) AS Total_Worked_Hours
        FROM CapsPay.Sick_Time_Data std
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
           SUM(std.Total_Worked_Hours) AS Total_Worked_Hours,
           SUM(std.Sick_Taken_Hours) AS Sick_Taken_Hours,
           MAX(std.Work_End_Date) AS lastworkdate,
           MAX(std.Pay_Date) AS lastpaydate
    INTO #sick_hours
    FROM CapsPay.Sick_Time_Data std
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

    SELECT sh.Client_Id,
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
           0 AS PYC,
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