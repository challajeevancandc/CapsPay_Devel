DROP TABLE IF EXISTS #tmp
SELECT
        cl.Client_Id,
        tch.Eor_Employee_Id,
        tcg.Work_State,
        ''                AS City,
        0                 AS Total_Worked_Hours,
        0                 AS Total_Sick_Time_Available,
        SUM(tcg.G_Hours)       AS Total_Sick_Time_Taken,
        MAX(tcg.Work_End_Date) AS Last_Worked_Date,
        MAX(ps.Pay_Date) AS Last_Paid_Date,
		CONVERT(DATE,NULL) AS Rehire_Date,
        CONVERT(DATE,GETDATE())         AS last_run_date,
        0                 AS Num_Worked_Days,
        1                 AS Is_Eligible,
        0                 AS Prev_Year_Sick_Time_Available,
        0                 AS Partial_Hours,
        IIF(tcg.Pay_Type = '728', 29, 30)                 AS Rule_Id,
        0                 AS Is_Deleted,
        0                 AS Processed_Week_Number,
        NULL              AS tmp_Id,
        NULL              AS All_Years_Worked_Hours,
        CONVERT(DATE,NULL)              AS First_Worked_Date,
        cl.Am_Customer_Num,
        1                 AS Is_Covid_Sick_Time,
        tcg.Pay_Type_Id,
        'FT' AS Employee_Work_Type,
        IIF(tcg.Pay_Type = '728', 'CA COVID-19 Supp Sick - COVID-19', 'CA COVID-19 Supp Sick - Covered Reason') AS Verbiage
		INTO #tmp
FROM
        CapsPay.Pa_Batch               pb
    JOIN
        CapsPay.Tc_Timecard_Header     tch
            ON tch.Batch_Id                    = pb.Batch_Id
               AND  tch.Is_Deleted             = 0
    JOIN
        CapsPay.Tc_Timecard_Gross      tcg
            ON tcg.Timecard_Header_Id          = tch.Timecard_Header_Id
               AND  tcg.Is_Deleted             = 0
    JOIN
        CapsPay.Cl_Project             proj
            ON proj.Project_Id                 = pb.Project_Id
               AND  proj.Is_Deleted            = 0
    JOIN
        CapsPay.Cl_Client              cl
            ON cl.Client_Id                    = proj.Client_Id
               AND  cl.Is_Deleted              = 0
    JOIN
        CapsPay.Hg_Schedule_Occupation schedocc
            ON schedocc.Schedule_Occupation_Id = tcg.Schedule_Occupation_Id
               AND  schedocc.Is_Deleted        = 0
    JOIN
        CapsPay.Ps_Pay_Sheet           ps
            ON ps.Pay_Sheet_Id                 = tch.Pay_Sheet_Id
               AND  ps.Is_Deleted              = 0
    JOIN
        CapsPay.Pr_Invoice_Group       ig
            ON ig.Invoice_Group_Id             = ps.Invoice_Group_Id
               AND  ig.Is_Deleted              = 0
WHERE
        pb.Is_Deleted            = 0
        AND ig.Is_Sent_To_Accounting = 1
		AND tcg.Work_State='CA'
        AND tcg.Pay_Type IN (
                                '728', '729'
                            )
							AND ps.Pay_Date>=DATEADD(DAY,-8,CONVERT(DATE,GETDATE()))

GROUP BY cl.Client_Id,
        tch.Eor_Employee_Id,
        tcg.Work_State,
        cl.Am_Customer_Num,
		IIF(tcg.Pay_Type = '728', 29, 30),
        tcg.Pay_Type_Id,
		IIF(tcg.Pay_Type = '728', 'CA COVID-19 Supp Sick - COVID-19', 'CA COVID-19 Supp Sick - Covered Reason')

UPDATE sp
SET sp.Total_Sick_Time_Taken=a.Total_Sick_Time_Taken,
sp.Last_Worked_Date=a.Last_Worked_Date,
sp.Last_Paid_Date=a.Last_Paid_Date,
sp.Last_Run_Date=a.last_run_date
FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
JOIN #tmp a ON a.Client_Id = sp.Client_Id
AND a.Eor_Employee_Id = sp.Eor_Employee_Id
AND sp.rule_id=a.Rule_Id
AND a.Pay_Type_Id=sp.Pay_Type_Id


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
SELECT Client_Id,
       Eor_Employee_Id,
       Work_State,
       City,
       Total_Worked_Hours,
       Total_Sick_Time_Available,
       Total_Sick_Time_Taken,
       Last_Worked_Date,
       Last_Paid_Date,
		Rehire_Date,
        last_run_date,
        Num_Worked_Days,
        Is_Eligible,
        Prev_Year_Sick_Time_Available,
        Partial_Hours,
        Rule_Id,
        Is_Deleted,
        Processed_Week_Number,
        tmp_Id,
        All_Years_Worked_Hours,
        First_Worked_Date,
        Am_Customer_Num,
        Is_Covid_Sick_Time,
        Pay_Type_Id,
        Employee_Work_Type,
        Verbiage
FROM #tmp a
WHERE NOT EXISTS
(Select 1 From
 CapsPay.Sick_Time_Accrual_Processed_Data sp 
 WHERE a.client_id=sp.client_id
and a.eor_employee_id=sp.eor_employee_id and a.rule_id=sp.rule_id and ISNULL(sp.Is_Covid_Sick_Time,0)=1
AND a.Pay_Type_Id=sp.Pay_Type_Id
AND rule_id IN (29,30))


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
SELECT  sp.Client_Id,
        sp.Eor_Employee_Id,
        sp.Work_State,
        sp.City,
        sp.Total_Worked_Hours,
        sp.Total_Sick_Time_Availble,
        sp.Total_Sick_Time_Taken,
        sp.Last_Worked_Date,
        sp.Last_Paid_Date,
        sp.Rehire_Date,
        sp.Last_Run_Date,
        sp.Num_Worked_Days,
        sp.Is_Eligible,
        sp.prev_year_sick_time_available,
        sp.partial_hours,
        sp.rule_id,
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
JOIN #tmp ON #tmp.Client_Id = sp.Client_Id
AND #tmp.Eor_Employee_Id=sp.Eor_Employee_Id
WHERE sp.Last_Run_Date=CONVERT(DATE,GETDATE())
AND sp.Is_Covid_Sick_Time=1
AND sp.rule_id IN (29,30)
