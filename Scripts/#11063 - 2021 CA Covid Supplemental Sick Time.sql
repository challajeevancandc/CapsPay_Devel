SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

DECLARE @today DATE= DATEADD(DAY,IIF(DATENAME(WEEKDAY,getdate())='Saturday',-6,
                   IIF(DATENAME(WEEKDAY,getdate())='Sunday',-7,
				   IIF(DATENAME(WEEKDAY,getdate())='Monday',-1,
				   IIF(DATENAME(WEEKDAY,getdate())='Tuesday',-2,
				   IIF(DATENAME(WEEKDAY,getdate())='Wednesday',-3,
				   IIF(DATENAME(WEEKDAY,getdate())='Thursday',-4,
				   IIF(DATENAME(WEEKDAY,getdate())='Friday',-5,8))))))),getdate())
DECLARE @lastTwoWeeks DATE=DATEADD(WEEK,-2,@today);



DROP TABLE IF EXISTS #tmp;

DECLARE @SickRuleFT INT =(SELECT Rule_Id FROM CapsPay.Sick_Time_Accrual_Rule WHERE Is_Active=1 AND Rule_Name='CA SB 95' AND Is_Deleted=0);
DECLARE @SickRulePT INT =(SELECT Rule_Id FROM CapsPay.Sick_Time_Accrual_Rule WHERE Is_Active=1 AND Rule_Name='CA SB 95 Variable' AND Is_Deleted=0);
--DELETE FROM CapsPay.Sick_Time_Accrual_Processed_Data WHERE rule_id IN (@SickRuleFT,@SickRulePT)
--DELETE FROM CapsPay.Sick_Time_Accrual_Processed_History_Data WHERE rule_id IN (@SickRuleFT,@SickRulePT)
;WITH workDetails
AS (SELECT cl.Am_Customer_Num AS Am_Customer_Num,
           ps.Eor_Employee_Id,
		   tcg.Work_Start_Date,
           tcg.Work_End_Date,
           CASE
               WHEN pt.Pay_Type NOT IN ( 'SICK', '91', '432', '328', '589' ) THEN
                   tcg.Sick_Time_Hours
               ELSE
                   0
           END AS Sick_Time_Hours,
           CASE
               WHEN pt.Pay_Type IN ( '589' ) THEN
                   tcg.G_Hours
               ELSE
                   0
           END AS Sick_Taken_Hours,
           tcg.Work_State,
           ISNULL(tcha.Is_Negative_Adjustment, 0) AS isNegativeLine,
           ps.Pay_Date
    FROM CapsPay.Cl_Client cl
        JOIN CapsPay.Cl_Project proj
            ON proj.Client_Id = cl.Client_Id
               AND proj.Is_Deleted = 0
        JOIN CapsPay.Pa_Batch pb
            ON pb.Project_Id = proj.Project_Id
               AND pb.Is_Deleted = 0
        JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Batch_Id = pb.Batch_Id
               AND tch.Is_Deleted = 0
        JOIN CapsPay.Ps_Pay_Sheet ps
            ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
               AND ps.Is_Deleted = 0
        JOIN CapsPay.Tc_Timecard_Gross tcg
            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcg.Is_Deleted = 0
        LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
            ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcha.Is_Deleted = 0
        JOIN CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
               AND ig.Is_Deleted = 0
        JOIN CapsPay.Pr_Pay_Type pt
            ON pt.Pay_Type_Id = tcg.Pay_Type_Id
               AND pt.Is_Deleted = 0
    WHERE cl.Is_Deleted = 0
          AND cl.Is_Active = 1
          AND ISNULL(cl.Is_Sick_Time_Accrual, 0) = 1
          AND ps.Pay_Date
		  BETWEEN @lastTwoWeeks  
		  AND @today
          AND ig.Is_Sent_To_Accounting = 1
		  AND tcg.Work_State='CA'
		  ),
     workHours
AS (SELECT workDetails.Am_Customer_Num,
           Eor_Employee_Id,
           SUM(workDetails.Sick_Time_Hours) AS totalNumberOfworkHours,
           SUM(workDetails.Sick_Taken_Hours) AS Sick_Taken_Hours
    FROM workDetails
    GROUP BY workDetails.Am_Customer_Num,
             Eor_Employee_Id),
     maxDates
AS (SELECT workDetails.Am_Customer_Num,
           workDetails.Eor_Employee_Id,
           MAX(workDetails.Work_End_Date) AS Last_Worked_Date,
           MAX(workDetails.Pay_Date) AS Last_Paid_Date
    FROM workDetails
    WHERE isNegativeLine = 0
    GROUP BY workDetails.Am_Customer_Num,
             workDetails.Eor_Employee_Id),
     distinctlist
AS (SELECT DISTINCT
           workDetails.Eor_Employee_Id,
           workDetails.Am_Customer_Num
    FROM workDetails)
SELECT DISTINCT
       distinctlist.Am_Customer_Num,
       distinctlist.Eor_Employee_Id,
       md.Last_Worked_Date,
       md.Last_Paid_Date,
       wh.totalNumberOfworkHours AS totalNumberOfworkHours,
       IIF(wh.totalNumberOfworkHours>=80,1,2) AS Category,
       IIF(wh.totalNumberOfworkHours>=80,80,wh.totalNumberOfworkHours) AS CovidSuppSickLeave,
       wh.Sick_Taken_Hours AS "SickTakenHours(payment type 589)",
	   CONVERT(DECIMAL(18,2),IIF(wh.totalNumberOfworkHours>=80,80,wh.totalNumberOfworkHours)-wh.Sick_Taken_Hours) AS AvailableSickHours
		   INTO #tmp
FROM distinctlist
    JOIN workHours wh
        ON wh.Am_Customer_Num = distinctlist.Am_Customer_Num
           AND wh.Eor_Employee_Id = distinctlist.Eor_Employee_Id
    JOIN maxDates md
        ON md.Am_Customer_Num = distinctlist.Am_Customer_Num
           AND md.Eor_Employee_Id = distinctlist.Eor_Employee_Id

UPDATE sp
SET sp.Total_Worked_Hours=ISNULL(t.totalNumberOfworkHours,0),
sp.Total_Sick_Time_Availble=ISNULL(t.CovidSuppSickLeave,0),
sp.Total_Sick_Time_Taken=ISNULL(t.[SickTakenHours(payment type 589)],0),
sp.rule_id=IIF(ISNULL(t.Category,0)=1,@SickRuleFT,@SickRulePT),
sp.Is_Eligible=IIF(t.Eor_Employee_Id IS NOT NULL,1,0),
sp.Last_Worked_Date=ISNULL(t.Last_Worked_Date,sp.Last_Worked_Date),
sp.Last_Paid_Date=ISNULL(t.Last_Paid_Date,sp.Last_Paid_Date),
sp.Last_Run_Date=IIF(t.Eor_Employee_Id IS NOT NULL,CONVERT(DATE,GETDATE()),sp.Last_Run_Date)
FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
LEFT JOIN #tmp t ON sp.Eor_Employee_Id = t.Eor_Employee_Id
AND t.Am_Customer_Num=sp.Am_Customer_Num
where sp.rule_id IN (@SickRuleFT,@SickRulePT)
AND ISNULL(sp.Is_Covid_Sick_Time,0)=1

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
	Is_Covid_Sick_Time
)
SELECT NULL AS Client_Id,
    t.Eor_Employee_Id AS Eor_Employee_Id,
    'CA' AS Work_State,
    '' AS City,
    t.totalNumberOfworkHours AS Total_Worked_Hours,
    t.CovidSuppSickLeave AS Total_Sick_Time_Availble,
    t.[SickTakenHours(payment type 589)] AS Total_Sick_Time_Taken,
    t.Last_Worked_Date AS Last_Worked_Date,
    t.Last_Paid_Date AS Last_Paid_Date,
    NULL AS Rehire_Date,
    CONVERT(DATE,GETDATE()) AS Last_Run_Date,
    NULL AS Num_Worked_Days,
    1 AS Is_Eligible,
    0 AS prev_year_sick_time_available,
    0 AS partial_hours,
    @SickRuleFT AS rule_id,
    0 AS is_deleted,
    NULL AS processed_week_number,
    NULL AS tmp_id,
    NULL AS All_Years_Worked_Hours,
    NULL AS First_Worked_Date,
	t.Am_Customer_Num AS Am_Customer_Num,
	1
FROM #tmp t
LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data sp ON t.Am_Customer_Num=sp.Am_Customer_Num AND sp.Eor_Employee_Id = t.Eor_Employee_Id
WHERE t.Category=1 AND @SickRuleFT IS NOT NULL AND sp.Employee_Accrual_Id IS NULL
ORDER BY Am_Customer_Num,t.Eor_Employee_Id;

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
	Is_Covid_Sick_Time
)
SELECT NULL AS Client_Id,
    t.Eor_Employee_Id AS Eor_Employee_Id,
    'CA' AS Work_State,
    '' AS City,
    t.totalNumberOfworkHours AS Total_Worked_Hours,
    t.CovidSuppSickLeave AS Total_Sick_Time_Availble,
    t.[SickTakenHours(payment type 589)] AS Total_Sick_Time_Taken,
    t.Last_Worked_Date AS Last_Worked_Date,
    t.Last_Paid_Date AS Last_Paid_Date,
    NULL AS Rehire_Date,
    CONVERT(DATE,GETDATE()) AS Last_Run_Date,
    NULL AS Num_Worked_Days,
    1 AS Is_Eligible,
    0 AS prev_year_sick_time_available,
    0 AS partial_hours,
    @SickRulePT AS rule_id,
    0 AS is_deleted,
    NULL AS processed_week_number,
    NULL AS tmp_id,
    NULL AS All_Years_Worked_Hours,
    NULL AS First_Worked_Date,
	t.Am_Customer_Num AS Am_Customer_Num,
	1
FROM #tmp t
LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data sp ON t.Am_Customer_Num=sp.Am_Customer_Num AND sp.Eor_Employee_Id = t.Eor_Employee_Id
WHERE t.Category=2 AND @SickRulePT IS NOT NULL AND sp.Employee_Accrual_Id IS NULL
ORDER BY Am_Customer_Num,t.Eor_Employee_Id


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
	Is_Covid_Sick_Time
)
SELECT     Client_Id,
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
	Is_Covid_Sick_Time
FROM CapsPay.Sick_Time_Accrual_Processed_Data
WHERE Is_Covid_Sick_Time=1 AND rule_id IN (@SickRuleFT,@SickRulePT)
AND Last_Run_Date=CONVERT(DATE,GETDATE())
AND Is_Covid_Sick_Time=1