SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

DECLARE @today DATE= '09/25/2020'
DECLARE @lastsixmonths DATE='03/25/2020';
DECLARE @last14days DATE = '09/11/2020'
DECLARE @parentClientId INT = 8447;
DECLARE @eoremployeeid INT;

IF OBJECT_ID('tempdb..#tmp') IS NOT NULL
DROP TABLE #tmp;

;WITH workDetails
AS (SELECT ISNULL(cl.Client_Parent_Id,cl.Client_Id) AS Client_Parent_Id,
           ps.Eor_Employee_Id,
		   tcg.Work_Start_Date,
           tcg.Work_End_Date,
           CASE
               WHEN pt.Pay_Type NOT IN ( 'SICK', '91', '432', '328', '586' ) THEN
                   tcg.Sick_Time_Hours
               ELSE
                   0
           END AS Sick_Time_Hours,
           CASE
               WHEN pt.Pay_Type IN ( '586' ) THEN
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
		  BETWEEN @lastsixmonths  
		  AND @today
          AND ig.Is_Sent_To_Accounting = 1
		  AND ps.Pay_Date<=@today
		  AND tcg.Work_End_Date>=@lastsixmonths
		  AND (@eoremployeeid IS NULL OR ps.Eor_Employee_Id=@eoremployeeid)
		  AND (@parentClientId IS NULL OR cl.Client_Id=@parentClientId OR cl.Client_Parent_Id=@parentClientId)
		  ),
     maxDates
AS (SELECT workDetails.Client_Parent_Id,
           workDetails.Eor_Employee_Id,
           MAX(workDetails.Work_End_Date) AS Last_Worked_Date,
           MAX(workDetails.Pay_Date) AS Last_Paid_Date
    FROM workDetails
    WHERE isNegativeLine = 0
    GROUP BY workDetails.Client_Parent_Id,
             workDetails.Eor_Employee_Id),
     workDays1
AS (SELECT workDetails.Client_Parent_Id,
           workDetails.Eor_Employee_Id,
           MAX(workDetails.Work_End_Date) AS Work_End_Date,
           1 AS Category
    FROM workDetails
    WHERE isNegativeLine = 0
          AND EXISTS
    (
        SELECT 1
        FROM workDetails id
        WHERE id.Client_Parent_Id = workDetails.Client_Parent_Id
              AND id.Eor_Employee_Id = workDetails.Eor_Employee_Id
              AND id.Work_End_Date < @last14days
    )
		  AND Work_End_Date >= @lastsixmonths
    GROUP BY workDetails.Client_Parent_Id,
             workDetails.Eor_Employee_Id),
     workDays
AS (SELECT workDetails.Client_Parent_Id,
           workDetails.Eor_Employee_Id,
           MAX(workDetails.Work_End_Date) AS Work_End_Date,
           2 AS Category
    FROM workDetails
    WHERE workDetails.isNegativeLine = 0
          AND NOT EXISTS
    (
        SELECT 1
        FROM workDays1
        WHERE workDays1.Client_Parent_Id = workDetails.Client_Parent_Id
              AND workDays1.Eor_Employee_Id = workDetails.Eor_Employee_Id
    )
    GROUP BY workDetails.Client_Parent_Id,
             workDetails.Eor_Employee_Id
    HAVING MAX(workDetails.Work_End_Date) >= @last14days
    UNION ALL
    SELECT workDays1.Client_Parent_Id,
           workDays1.Eor_Employee_Id,
           workDays1.Work_End_Date,
           workDays1.Category
    FROM workDays1),
     workHours
AS (SELECT Client_Parent_Id,
           Eor_Employee_Id,
           SUM(workDetails.Sick_Time_Hours) AS totalNumberOfworkHours,
           SUM(workDetails.Sick_Taken_Hours) AS Sick_Taken_Hours
    FROM workDetails
    WHERE workDetails.Work_State = 'CA'
    GROUP BY Client_Parent_Id,
             Eor_Employee_Id),
     distinctlist
AS (SELECT DISTINCT
           workDetails.Eor_Employee_Id,
           workDetails.Client_Parent_Id
    FROM workDetails)
SELECT DISTINCT
       wd.Client_Parent_Id AS ClientId,
       cl.Client_Name AS ClientName,
       cl.Am_Customer_Num AS AmCustomerNum,
       IIF(cl.Eor_Id = 1, 'Caps', 'PAI') AS EOR,
       'xxx-xx-' + RIGHT(empm.SSN, 4) AS Last4SSN,
       empm.First_Name AS FirstName,
       empm.Last_Name AS LastName,
       wd.Eor_Employee_Id EorEmployeeId,
       wd.Work_End_Date AS LastWorkStartDatePrior14days,
       md.Last_Worked_Date,
       md.Last_Paid_Date,
       @last14days AS Last14thDay,
       wh.totalNumberOfworkHours,
       wd.Category,
       IIF((CASE
                WHEN wd.Category = 1 THEN
           (wh.totalNumberOfworkHours / 182) * 14
                ELSE
           (wh.totalNumberOfworkHours / 14) * 14
            END
           )  > 80,
           80,
           (CASE
                WHEN wd.Category = 1 THEN
           (wh.totalNumberOfworkHours / 182) * 14
                ELSE
           (wh.totalNumberOfworkHours / 14) * 14
            END
           )) AS CovidSuppSickLeave,
       wh.Sick_Taken_Hours AS "SickTakenHours(payment type 586)",
	   CONVERT(DECIMAL(18,2),IIF((CASE
                WHEN wd.Category = 1 THEN
           (wh.totalNumberOfworkHours / 182) * 14
                ELSE
           (wh.totalNumberOfworkHours / 14) * 14
            END
           )  > 80,
           80,
           (CASE
                WHEN wd.Category = 1 THEN
           (wh.totalNumberOfworkHours / 182) * 14
                ELSE
           (wh.totalNumberOfworkHours / 14) * 14
            END
           ))-wh.Sick_Taken_Hours) AS AvailableSickHours
		   INTO #tmp
FROM distinctlist
    JOIN workDays wd
        ON wd.Client_Parent_Id = distinctlist.Client_Parent_Id
           AND wd.Eor_Employee_Id = distinctlist.Eor_Employee_Id
    JOIN workHours wh
        ON wh.Client_Parent_Id = wd.Client_Parent_Id
           AND wh.Eor_Employee_Id = wd.Eor_Employee_Id
    JOIN maxDates md
        ON md.Client_Parent_Id = wd.Client_Parent_Id
           AND md.Eor_Employee_Id = wd.Eor_Employee_Id
    JOIN CapsPay.Cl_Client cl
        ON cl.Client_Id = wd.Client_Parent_Id
    JOIN CapsPay.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = wd.Eor_Employee_Id
    JOIN CapsPay.Eo_Eor_Employee_Master empm
        ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
WHERE wd.Work_End_Date >= @lastsixmonths
ORDER BY CovidSuppSickLeave DESC;

SELECT * FROM #tmp ORDER BY CovidSuppSickLeave DESC



UPDATE emp SET emp.Check_Memo='“CA-COVID-19 Supplemental Paid Sick Leave* '+CONVERT(VARCHAR,AvailableSickHours)+' Hours Available"'
FROM #tmp t
JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = t.EorEmployeeId AND emp.Is_Deleted=0