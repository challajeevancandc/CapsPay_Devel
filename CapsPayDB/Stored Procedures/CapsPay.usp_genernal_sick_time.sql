SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE CapsPay.usp_genernal_sick_time
(
    @P_Start_Date DATE,
    @P_End_Date DATE
)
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

    INSERT INTO CapsPay.Sick_Time_Data
    (
        Client_Id,
        Eor_Employee_Id,
        Timecard_Gross_Id,
        Work_Start_Date,
        Work_End_Date,
        Total_Worked_Hours,
        Sick_Time_Hours,
        Sick_Taken_Hours,
        Is_Negative_Adjustment,
        Days_Gap,
        Day_Work_Start,
        Is_Expired,
        Pay_Date,
        Pay_Year,
        Last_Run_Date,
        Is_Deleted,
        Is_Processed
    )
    SELECT DISTINCT
           cl.Client_Id,
           ps.Eor_Employee_Id,
           tcg.Timecard_Gross_Id,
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
           ISNULL(tcha.Is_Negative_Adjustment, 0) AS Is_Negative_Adjustment,
           DATEDIFF(
                       DAY,
                       tcg.Work_End_Date,
                       ISNULL(   LEAD(tcg.Work_Start_Date) OVER (PARTITION BY cl.Client_Id,
                                                                              ps.Eor_Employee_Id
                                                                 ORDER BY tcg.Timecard_Gross_Id
                                                                ),
                                 tcg.Work_End_Date
                             )
                   ) AS Days_Gap,
           CONVERT(DATE, NULL) AS Day_Work_Start,
           0 AS Is_Expired,
           ps.Pay_Date,
           ps.Pay_Year,
           GETDATE() AS Last_Run_Date,
           0 AS Is_deleted,
           0 AS Is_Processed
    FROM CapsPay.Pr_Invoice_Group ig
        JOIN CapsPay.Ps_Pay_Sheet ps
            ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
               AND ps.Is_Deleted = 0
        JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        JOIN CapsPay.Pa_Batch pb
            ON pb.Batch_Id = tch.Batch_Id
               AND pb.Is_Deleted = 0
        JOIN CapsPay.Cl_Project proj
            ON proj.Project_Id = pb.Project_Id
               AND proj.Is_Deleted = 0
        JOIN CapsPay.Cl_Client cl
            ON cl.Client_Id = proj.Client_Id
               AND cl.Is_Deleted = 0
        JOIN CapsPay.Tc_Timecard_Gross tcg
            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcg.Is_Deleted = 0
        LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
            ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcha.Is_Deleted = 0
    WHERE ig.Is_Sent_To_Accounting = 1
          AND cl.Is_Sick_Time_Accrual = 1
          AND ps.Pay_Date >= @P_Start_Date
		  AND ps.Pay_Date <= @P_End_Date
          AND NOT EXISTS
    (
        SELECT 1
        FROM CapsPay.Sick_Time_Data std
        WHERE std.Client_Id = cl.Client_Id
              AND std.Eor_Employee_Id = ps.Eor_Employee_Id
              AND std.Timecard_Gross_Id = tcg.Timecard_Gross_Id
    );

DROP TABLE IF EXISTS #tmprehiredgrossline;
SELECT
        sp.Client_Id,
        sp.Eor_Employee_Id,
        MAX(sp.Timecard_Gross_Id) AS Timecard_Gross_Id
INTO
        #tmprehiredgrossline
FROM
        CapsPay.Sick_Time_Data sp
    JOIN
        #tmp_sick_rules        sr
            ON 1 = 1
WHERE
        sp.Days_Gap       > sr.Rehired_Days
        AND sp.Is_Expired = 0
GROUP BY
        sp.Client_Id,
        sp.Eor_Employee_Id;

UPDATE
        sp
SET
        sp.Is_Expired = 1
FROM
        CapsPay.Sick_Time_Data sp
    JOIN
        #tmprehiredgrossline   rcg
            ON rcg.Client_Id              = sp.Client_Id
               AND  rcg.Eor_Employee_Id   = sp.Eor_Employee_Id
               AND  rcg.Timecard_Gross_Id >= sp.Timecard_Gross_Id;

DROP TABLE IF EXISTS #Dayworkstart;
SELECT
        sp.Client_Id,
        sp.Eor_Employee_Id,
        MIN(sp.Work_Start_Date) AS Day_Work_start
INTO
        #Dayworkstart
FROM
        CapsPay.Pr_Invoice_Group              ig
    JOIN
        CapsPay.Ps_Pay_Sheet                  ps
            ON ps.Invoice_Group_Id     = ig.Invoice_Group_Id
               AND  ps.Is_Deleted      = 0
    JOIN
        CapsPay.Tc_Timecard_Header            tch
            ON tch.Pay_Sheet_Id        = ps.Pay_Sheet_Id
               AND  tch.Is_Deleted     = 0
    JOIN
        CapsPay.Pa_Batch                      pb
            ON pb.Batch_Id             = tch.Batch_Id
               AND  pb.Is_Deleted      = 0
    JOIN
        CapsPay.Cl_Project                    proj
            ON proj.Project_Id         = pb.Project_Id
               AND  proj.Is_Deleted    = 0
    JOIN
        CapsPay.Cl_Client                     cl
            ON cl.Client_Id            = proj.Client_Id
               AND  cl.Is_Deleted      = 0
    JOIN
        CapsPay.Tc_Timecard_Gross             tcg
            ON tcg.Timecard_Header_Id  = tch.Timecard_Header_Id
               AND  tcg.Is_Deleted     = 0
    LEFT JOIN
        CapsPay.Tc_Timecard_Header_Adjustment tcha
            ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
               AND  tcha.Is_Deleted    = 0
    JOIN
        CapsPay.Sick_Time_Data                sp
            ON sp.Client_Id            = cl.Client_Id
               AND  sp.Eor_Employee_Id = ps.Eor_Employee_Id
WHERE
        sp.Is_Expired             = 0
        AND tcg.Timecard_Gross_Id >= sp.Timecard_Gross_Id
GROUP BY
        sp.Client_Id,
        sp.Eor_Employee_Id;


UPDATE
        sp
SET
        sp.Day_Work_Start = dws.Day_Work_start
FROM
        CapsPay.Sick_Time_Data sp
    JOIN
        #Dayworkstart          dws
            ON dws.Client_Id            = sp.Client_Id
               AND  dws.Eor_Employee_Id = sp.Eor_Employee_Id
WHERE
        sp.Day_Work_Start IS NULL;


    DROP TABLE IF EXISTS #Sick_Time_Data;
    SELECT *
    INTO #Sick_Time_Data_Details
    FROM CapsPay.Sick_Time_Data std
    WHERE std.Is_Expired = 0
          AND std.Is_Deleted = 0
          AND std.Is_Processed = 0

    SELECT std.*,
           sr.Rule_Id
    INTO #Sick_Time_Data
    FROM #Sick_Time_Data_Details std
        JOIN #tmp_sick_rules sr
            ON 1 = 1;

    DROP TABLE IF EXISTS #work_Dates;
    SELECT DISTINCT
           std.Client_Id,
           std.Eor_Employee_Id,
           std.Work_Start_Date,
           std.Work_End_Date,
           std.Rule_Id
    INTO #work_Dates
    FROM #Sick_Time_Data std
    WHERE std.Is_Negative_Adjustment = 0
          AND std.Is_Expired = 0
          AND std.Is_Deleted = 0;


    DROP TABLE IF EXISTS #work_Days;
    SELECT DISTINCT
           wd.Client_Id,
           wd.Eor_Employee_Id,
           DATEDIFF(DAY, wd.Work_Start_Date, wd.Work_End_Date) + 1 AS workdays,
           wd.Rule_Id
    INTO #work_Days
    FROM #work_Dates wd;


    DROP TABLE IF EXISTS #sum_Days;
    SELECT DISTINCT
           wd.Client_Id,
           wd.Eor_Employee_Id,
           SUM(wd.workdays) AS sumworkdays,
           wd.Rule_Id
    INTO #sum_Days
    FROM #work_Days wd
    GROUP BY wd.Client_Id,
             wd.Eor_Employee_Id,
             wd.Rule_Id;


    DROP TABLE IF EXISTS #mini_workdays_qualified_list;
    SELECT DISTINCT
           sd.Client_Id,
           sd.Eor_Employee_Id,
           sumworkdays,
           sd.Rule_Id
    INTO #mini_workdays_qualified_list
    FROM #sum_Days sd
        JOIN #tmp_sick_rules sr
            ON sr.Rule_Id = sd.Rule_Id
    WHERE sd.sumworkdays >= sr.Employee_Min_Work_Days;


    --------------------hours--------------------------------------
    DROP TABLE IF EXISTS #min_hours_qualified_list;
    SELECT DISTINCT
           a.Client_Id,
           a.Eor_Employee_Id,
           sr.Rule_Id
    INTO #min_hours_qualified_list
    FROM
    (
        SELECT std.Client_Id,
               std.Eor_Employee_Id,
               SUM(std.Total_Worked_Hours) AS Total_Worked_Hours,
               std.Rule_Id
        FROM #Sick_Time_Data std
        WHERE std.Is_Expired = 0
              AND std.Is_Deleted = 0
        GROUP BY std.Client_Id,
                 std.Eor_Employee_Id,
                 std.Rule_Id
    ) AS a
        JOIN #tmp_sick_rules sr
            ON sr.Rule_Id = a.Rule_Id
    WHERE a.Total_Worked_Hours >= sr.Employee_Min_Work_Hours;

    DROP TABLE IF EXISTS #sick_hours;
    SELECT DISTINCT
           std.Client_Id,
           std.Eor_Employee_Id,
           SUM(IIF(YEAR(std.Work_Start_Date) >= YEAR(GETDATE()), std.Total_Worked_Hours, 0)) AS Total_Worked_Hours,
           SUM(std.Sick_Taken_Hours) AS Sick_Taken_Hours,
           MAX(std.Work_End_Date) AS lastworkdate,
           MAX(std.Pay_Date) AS lastpaydate,
           SUM(IIF(YEAR(std.Work_Start_Date) < YEAR(GETDATE()), std.Total_Worked_Hours, 0)) AS previous_year_Worked_Hours,
           MIN(std.Work_Start_Date) AS Day_work_start,
           std.Rule_Id
    INTO #sick_hours
    FROM #Sick_Time_Data std
    WHERE std.Is_Expired = 0
          AND std.Is_Deleted = 0
    GROUP BY std.Client_Id,
             std.Eor_Employee_Id,
             std.Rule_Id;



    DROP TABLE IF EXISTS #wait_period_qualified_list;
    SELECT std.Client_Id,
           std.Eor_Employee_Id,
           std.Rule_Id
    INTO #wait_period_qualified_list
    FROM #tmp_sick_rules sr
        JOIN #sick_hours std
            ON std.Rule_Id = sr.Rule_Id
    WHERE DATEDIFF(DAY, std.Day_work_start, GETDATE()) >= sr.Wait_Period_Days;



    DROP TABLE IF EXISTS #eligile_list;
    SELECT DISTINCT
           a.Client_Id,
           a.Eor_Employee_Id,
           a.Rule_Id
    INTO #eligile_list
    FROM
    (
        SELECT DISTINCT
               Client_Id,
               Eor_Employee_Id,
               Rule_Id
        FROM #wait_period_qualified_list
        UNION
        SELECT DISTINCT
               Client_Id,
               Eor_Employee_Id,
               Rule_Id
        FROM #mini_workdays_qualified_list
        UNION
        SELECT DISTINCT
               Client_Id,
               Eor_Employee_Id,
               Rule_Id
        FROM #min_hours_qualified_list
    ) AS a
    WHERE EXISTS
    (
        SELECT 1
        FROM #wait_period_qualified_list w
        WHERE w.Client_Id = a.Client_Id
              AND w.Eor_Employee_Id = a.Eor_Employee_Id
              AND w.Rule_Id = a.Rule_Id
    )
          AND EXISTS
    (
        SELECT 1
        FROM #wait_period_qualified_list w
        WHERE w.Client_Id = a.Client_Id
              AND w.Eor_Employee_Id = a.Eor_Employee_Id
              AND w.Rule_Id = a.Rule_Id
    )
          AND EXISTS
    (
        SELECT 1
        FROM #mini_workdays_qualified_list w
        WHERE w.Client_Id = a.Client_Id
              AND w.Eor_Employee_Id = a.Eor_Employee_Id
              AND w.Rule_Id = a.Rule_Id
    );

    DROP TABLE IF EXISTS #accrual_hours;
    SELECT sh.Client_Id,
           sh.Eor_Employee_Id,
           sr.Rule_Id,
           IIF(((sh.Total_Worked_Hours * sr.Accrual_Rate) / sr.Accrual_Min_Hours) <= sr.Max_Accrual_Per_Year,
               ((sh.Total_Worked_Hours * sr.Accrual_Rate) / sr.Accrual_Min_Hours),
               sr.Max_Accrual_Per_Year) AS totalsicktimeavailable,
           CASE
               WHEN sr.Is_Balance_Carry_Over = 1
                    AND ISNULL(sr.Balance_Carry_Over_Cap, 0) > 0 THEN
                   IIF(((sh.previous_year_Worked_Hours * sr.Accrual_Rate) / sr.Accrual_Min_Hours) <= sr.Balance_Carry_Over_Cap,
                       ((sh.previous_year_Worked_Hours * sr.Accrual_Rate) / sr.Accrual_Min_Hours),
                       sr.Balance_Carry_Over_Cap)
               ELSE
                   0
           END AS prevyearsicktimeavailable
    INTO #accrual_hours
    FROM #sick_hours sh
        JOIN #tmp_sick_rules sr
            ON sr.Rule_Id = sh.Rule_Id;


    UPDATE sp
    SET sp.Total_Worked_Hours = sh.Total_Worked_Hours,
        sp.Total_Sick_Time_Availble = IIF(
                                          sp.Total_Sick_Time_Availble + ach.totalsicktimeavailable >= sr.Max_Accrual_Per_Year,
                                          sr.Max_Accrual_Per_Year,
                                          sp.Total_Sick_Time_Availble + ach.totalsicktimeavailable),
        sp.Total_Sick_Time_Taken = sh.Sick_Taken_Hours,
        sp.Is_Eligible = IIF(elig.Eor_Employee_Id IS NOT NULL, 1, 0),
        sp.Last_Worked_Date = sh.lastworkdate,
        sp.Last_Paid_Date = sh.lastpaydate,
        sp.Last_Run_Date = GETDATE(),
        sp.prev_year_sick_time_available = CASE
                                               WHEN sr.Is_Balance_Carry_Over = 1
                                                    AND ISNULL(sr.Balance_Carry_Over_Cap, 0) > 0 THEN
                                                   IIF(((sp.prev_year_sick_time_available
                                                         + ach.prevyearsicktimeavailable
                                                        ) - sh.Sick_Taken_Hours
                                                       ) >= ISNULL(
                                                                      sr.Balance_Carry_Over_Cap,
                                                                      0
                                                                  ),
                                                       ISNULL(sr.Balance_Carry_Over_Cap, 0),
                                                       ((sp.prev_year_sick_time_available
                                                         + ach.prevyearsicktimeavailable
                                                        ) - sh.Sick_Taken_Hours
                                                       ))
                                               ELSE
                                                   0
                                           END
    FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
        JOIN #sick_hours sh
            ON sh.Client_Id = sp.Client_Id
               AND sh.Eor_Employee_Id = sp.Eor_Employee_Id
        JOIN #tmp_sick_rules sr
            ON sp.rule_id = sr.Rule_Id
        LEFT JOIN #eligile_list elig
            ON elig.Client_Id = sh.Client_Id
               AND elig.Eor_Employee_Id = sh.Eor_Employee_Id
               AND elig.Rule_Id = sh.Rule_Id
        JOIN #accrual_hours ach
            ON ach.Client_Id = sh.Client_Id
               AND ach.Eor_Employee_Id = sh.Eor_Employee_Id
               AND ach.Rule_Id = sr.Rule_Id;

    INSERT INTO CapsPay.Sick_Time_Accrual_Processed_Data
    (
        Client_Id,
        Eor_Employee_Id,
        Work_State,
        City,
        Total_Worked_Hours,
        Total_Sick_Time_Availble,
        Total_Sick_Time_Taken,
        Last_Worked_Date,
        Last_Paid_Date,
        Rehire_Date,
        Last_Run_Date,
        Num_Worked_Days,
        Is_Eligible,
        prev_year_sick_time_available,
        partial_hours,
        rule_id,
        is_deleted,
        processed_week_number,
        tmp_id,
        All_Years_Worked_Hours,
        First_Worked_Date,
        Am_Customer_Num,
        Is_Covid_Sick_Time,
        Pay_Type_Id,
        Employee_Work_Type,
        Verbiage
    )
    SELECT DISTINCT
           sh.Client_Id,
           sh.Eor_Employee_Id,
           sr.State AS Work_State,
           sr.City AS City,
           sh.Total_Worked_Hours,
           ach.totalsicktimeavailable AS Total_Sick_Time_Available,
           sh.Sick_Taken_Hours AS Total_Sick_Time_Taken,
           sh.lastworkdate AS Last_Worked_Date,
           sh.lastpaydate AS Last_Paid_Date,
           null AS Rehire_Date,
           GETDATE() AS Last_Run_Date,
           NULL AS Num_Worked_Days,
           IIF(elig.Eor_Employee_Id IS NOT NULL, 1, 0) AS Is_Eligible,
           ach.prevyearsicktimeavailable AS prev_year_sick_time_available,
           0 AS Partial_Hours,
           sr.Rule_Id,
           0 AS Is_Deleted,
           NULL AS proc_week_num,
           NULL AS Tmp_Id,
           NULL AS All_Work_Hours,
           sh.Day_work_start AS First_Worked_Date,
           NULL AS Am_Customer_Num,
           0 AS Is_Covid_Sick_Time,
           NULL AS Pay_Type_Id,
           NULL AS Employee_Work_Type,
           NULL AS Verbiage
    FROM #sick_hours sh
        JOIN #tmp_sick_rules sr
            ON sr.Rule_Id = sh.Rule_Id
        LEFT JOIN #eligile_list elig
            ON elig.Client_Id = sh.Client_Id
               AND elig.Eor_Employee_Id = sh.Eor_Employee_Id
               AND elig.Rule_Id = sh.Rule_Id
        JOIN #accrual_hours ach
            ON ach.Client_Id = sh.Client_Id
               AND ach.Eor_Employee_Id = sh.Eor_Employee_Id
               AND ach.Rule_Id = sr.Rule_Id
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
            JOIN #sick_hours sh
                ON sh.Client_Id = sp.Client_Id
                   AND sh.Eor_Employee_Id = sp.Eor_Employee_Id
                   AND sp.rule_id = sr.Rule_Id
    );

    INSERT INTO CapsPay.Sick_Time_Accrual_Processed_History_Data
    (
        Client_Id,
        Eor_Employee_Id,
        Work_State,
        City,
        Total_Worked_Hours,
        Total_Sick_Time_Availble,
        Total_Sick_Time_Taken,
        Last_Worked_Date,
        Last_Paid_Date,
        Rehire_Date,
        Last_Run_Date,
        Num_Worked_Days,
        Is_Eligible,
        prev_year_sick_time_available,
        partial_hours,
        rule_id,
        is_deleted,
        processed_week_number,
        All_Years_Worked_Hours,
        First_Worked_Date,
        Am_Customer_Num,
        Is_Covid_Sick_Time,
        Pay_Type_Id,
        Employee_Work_Type,
        Verbiage
    )
    SELECT sp.Client_Id,
           sp.Eor_Employee_Id,
           sp.Work_State,
           sp.City,
           sp.Total_Worked_Hours,
           +sp.Total_Sick_Time_Availble,
           sp.Total_Sick_Time_Taken,
           sp.Last_Worked_Date,
           sp.Last_Paid_Date,
           sp.Rehire_Date,
           sp.Last_Run_Date,
           sp.Num_Worked_Days,
           sp.Is_Eligible,
           sp.prev_year_sick_time_available,
           sp.partial_hours,
           sr.Rule_Id,
           sp.is_deleted,
           sp.processed_week_number,
           sp.All_Years_Worked_Hours,
           sp.First_Worked_Date,
           sp.Am_Customer_Num,
           sp.Is_Covid_Sick_Time,
           sp.Pay_Type_Id,
           sp.Employee_Work_Type,
           sp.Verbiage
    FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
        JOIN #tmp_sick_rules sr
            ON sr.Rule_Id = sp.rule_id
               AND sr.Is_Deleted = 0
    WHERE sp.Last_Run_Date = CONVERT(DATE, GETDATE())
          AND sp.is_deleted = 0;

    UPDATE sp
    SET sp.Is_Processed = 1
    FROM CapsPay.Sick_Time_Data sp
        JOIN #Sick_Time_Data tsp
            ON tsp.Timecard_Gross_Id = sp.Timecard_Gross_Id;

END;