/*
FT - full time employee - works 5 days(40hours or above) a week, criteria to be validated in last one month
PT - similar to full time but work hours less than 40 and works consistently every week, criteria to be validated in last one month

-------------------
Variable(employees who are not FT and PT)
-------------------

PTVS - working more than six months
PTVLS - working less than six months and more than seven days
PTVLW - wroking less than seven days

*/

SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

DECLARE @today DATE=DATEADD(DAY,IIF(DATENAME(WEEKDAY,GETDATE())='Saturday',-6,
                   IIF(DATENAME(WEEKDAY,GETDATE())='Sunday',0,
				   IIF(DATENAME(WEEKDAY,GETDATE())='Monday',-1,
				   IIF(DATENAME(WEEKDAY,GETDATE())='Tuesday',-2,
				   IIF(DATENAME(WEEKDAY,GETDATE())='Wednesday',-3,
				   IIF(DATENAME(WEEKDAY,GETDATE())='Thursday',-4,
				   IIF(DATENAME(WEEKDAY,GETDATE())='Friday',-5,8))))))),GETDATE())
DECLARE @lastOneMonth DATE=DATEADD(MONTH,-1,@today);
DECLARE @lastSevenMonth DATE=DATEADD(MONTH,-7,@today);

PRINT @today;
PRINT @lastOneMonth;
PRINT @lastSevenMonth;
PRINT DATEADD(MONTH,1,@lastSevenMonth);

DROP TABLE IF EXISTS #tmp;

DECLARE @SickRuleFT INT =(SELECT Rule_Id FROM CapsPay.Sick_Time_Accrual_Rule WHERE Is_Active=1 AND Rule_Name='CA SB 114' AND Is_Deleted=0);
DECLARE @SickRulePT INT =(SELECT Rule_Id FROM CapsPay.Sick_Time_Accrual_Rule WHERE Is_Active=1 AND Rule_Name='CA SB 114 VARIABLE' AND Is_Deleted=0);

DECLARE @batchcount INT;
DECLARE @i INT =1;
DECLARE @batch_id BIGINT;

DROP TABLE IF EXISTS #tmpbatch;

CREATE TABLE #tmpbatch
(id INT IDENTITY(1,1),
 batch_id BIGINT NULL);

INSERT INTO #tmpbatch
(batch_id)
SELECT DISTINCT pb.Batch_Id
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
		  BETWEEN @lastOneMonth
		  AND @today
          AND ig.Is_Sent_To_Accounting = 1
		  AND tcg.Work_State='CA'
		  AND ps.Pay_Date>='01/01/2022'
		  --AND ps.Eor_Employee_Id=1579011

SET @batchcount = (SELECT COUNT(*) FROM #tmpbatch);
--WHILE (@i<=@batchcount)
--BEGIN
--SELECT @batch_id=batch_id
--FROM #tmpbatch WHERE id=@i;
--EXEC CapsPay.usp_update_sick_time_hours
--    @P_Batch_Id = @batch_id -- bigint

--SET @i=@i+1;

--END

DROP TABLE IF EXISTS #workDetails;

SELECT cl.Am_Customer_Num AS Am_Customer_Num,
cl.Client_Id,
           ps.Eor_Employee_Id,pb.Batch_Id,
		   tcg.Work_Start_Date,
           tcg.Work_End_Date,
           CASE
               WHEN pt.Pay_Type NOT IN ( 'SICK', '91', '432', '328', '589','728','729','004' ) THEN
                   tcg.G_Hours
               ELSE
                   0
           END AS Sick_Time_Hours,
           CASE
               WHEN pt.Pay_Type IN ( '728','729' ) THEN
                   tcg.G_Hours
               ELSE
                   0
           END AS Sick_Taken_Hours,
           CASE
               WHEN pt.Pay_Type IN ( '728','729' ) THEN
                   pt.Pay_Type
               ELSE
                   NULL
           END AS Sick_Taken_Pay_Type,
           tcg.Work_State,
           ISNULL(tcha.Is_Negative_Adjustment, 0) AS isNegativeLine,
           ps.Pay_Date,
		   CONVERT(VARCHAR(10),NULL) AS employeeType,
		   NULL AS workeddays,
		   NULL AS pthours,
		   DENSE_RANK()OVER(PARTITION BY ps.eor_employee_id,cl.Am_Customer_Num,YEAR(ps.pay_date), MONTH(ps.pay_date) ORDER BY ps.Pay_Date) AS weekNum
		   INTO #workDetails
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
		  BETWEEN @lastOneMonth
		  AND @today
          AND ig.Is_Sent_To_Accounting = 1
		  AND tcg.Work_State='CA'
		  AND ps.Pay_Date>='01/01/2022'
		  --AND ps.Eor_Employee_Id=1579011

		  --weekly average hours if it is greater than or equals to 40hrs then 'FT','PT'
		  --if then no change in total hours
		  --if PT then average hours *7
		  DROP TABLE IF EXISTS #workedHours;

		  

		  SELECT Client_Id,Am_Customer_Num,Eor_Employee_Id,SUM(Sick_Time_Hours) AS workedHours, 'PTV' AS employeeType,
		  CONVERT(DECIMAL(18,2),0.00) AS Week1Hours,CONVERT(DECIMAL(18,2),0.00) AS Week2Hours,CONVERT(DECIMAL(18,2),0.00) AS Week3Hours,CONVERT(DECIMAL(18,2),0.00) AS Week4Hours
		  INTO #workedHours
		  FROM #workDetails
		  GROUP BY Client_Id,Am_Customer_Num,Eor_Employee_Id

		  DROP TABLE IF EXISTS #workedHoursPT;
		  SELECT Client_Id,Am_Customer_Num,Eor_Employee_Id,SUM(Sick_Time_Hours) AS workedHours,weekNum
		  INTO #workedHoursPT
		  FROM #workDetails
		  WHERE Pay_Date>=DATEADD(MONTH,-1,GETDATE())
		  GROUP BY Client_Id,Am_Customer_Num,Eor_Employee_Id,weekNum
		  

		  DROP TABLE IF EXISTS #workedDays;
		  SELECT a.*,DATEDIFF(DAY,a.Work_Start_Date,a.Work_End_Date)+1 AS workDays
		  INTO #workedDays
		  FROM (
		  SELECT DISTINCT Client_Id,Am_Customer_Num,Eor_Employee_Id,Work_Start_Date,Work_End_Date
		  FROM #workDetails
		  WHERE isNegativeLine=0) AS a
		  
		  DROP TABLE IF EXISTS #maxdates;
		  SELECT Client_Id,Eor_Employee_Id,MAX(Work_End_Date) AS lastWorkedDate,MAX(Pay_Date) AS lastPaidDate
		  INTO #maxdates
		  FROM #workDetails
		  GROUP BY Client_Id,Eor_Employee_Id

		  UPDATE wh SET wh.employeeType='FT'
		  --SELECT *,(wh.workedHours/4)
		  FROM #workedHours wh
		  WHERE (wh.workedHours/4)>=40

		  UPDATE wh SET wh.Week1Hours=CONVERT(DECIMAL(18,2),ISNULL(pt.workedHours,0))
		  --SELECT *,(wh.workedHours/4),CONVERT(DECIMAL(18,2),ISNULL(pt.workedHours,0)),wh.Week1Hours
		  FROM #workedHours wh
		  JOIN #workedHoursPT pt ON pt.Am_Customer_Num = wh.Am_Customer_Num AND pt.Client_Id = wh.Client_Id
		  AND pt.Eor_Employee_Id = wh.Eor_Employee_Id
		  WHERE (wh.workedHours/4)<40
		  AND pt.weekNum=1

		  

		  UPDATE wh SET wh.Week2Hours=CONVERT(DECIMAL(18,2),ISNULL(pt.workedHours,0))
		  --SELECT *,(wh.workedHours/4)
		  FROM #workedHours wh
		  JOIN #workedHoursPT pt ON pt.Am_Customer_Num = wh.Am_Customer_Num AND pt.Client_Id = wh.Client_Id
		  AND pt.Eor_Employee_Id = wh.Eor_Employee_Id
		  WHERE (wh.workedHours/4)<40
		  AND pt.weekNum=2

		  UPDATE wh SET wh.Week3Hours=CONVERT(DECIMAL(18,2),ISNULL(pt.workedHours,0))
		  --SELECT *,(wh.workedHours/4)
		  FROM #workedHours wh
		  JOIN #workedHoursPT pt ON pt.Am_Customer_Num = wh.Am_Customer_Num AND pt.Client_Id = wh.Client_Id
		  AND pt.Eor_Employee_Id = wh.Eor_Employee_Id
		  WHERE (wh.workedHours/4)<40
		  AND pt.weekNum=3

		  UPDATE wh SET wh.Week4Hours=CONVERT(DECIMAL(18,2),ISNULL(pt.workedHours,0))
		  --SELECT *,(wh.workedHours/4)
		  FROM #workedHours wh
		  JOIN #workedHoursPT pt ON pt.Am_Customer_Num = wh.Am_Customer_Num AND pt.Client_Id = wh.Client_Id
		  AND pt.Eor_Employee_Id = wh.Eor_Employee_Id
		  WHERE (wh.workedHours/4)<40
		  AND pt.weekNum=4
		  

		  		  UPDATE wh SET wh.employeeType='PTR'
		  --SELECT *,(wh.workedHours/4)
		  FROM #workedHours wh
		  WHERE (wh.workedHours/4)<40
		  AND (wh.Week1Hours=wh.Week2Hours AND wh.Week2Hours=wh.Week3Hours AND wh.Week3Hours=wh.Week4Hours)
		  AND wh.Week1Hours!=0

		  DROP TABLE IF EXISTS #sickTakenHours;
		  SELECT Client_Id,Am_Customer_Num,Eor_Employee_Id,SUM(Sick_Taken_Hours) AS Sick_Time_Hours,Sick_Taken_Pay_Type
		  INTO #sickTakenHours
		  FROM #workDetails
		  GROUP BY Client_Id,Am_Customer_Num,Eor_Employee_Id,Sick_Taken_Pay_Type;
		  
		  DROP TABLE IF EXISTS #covidSickTime;
		  SELECT wh.Client_Id,wh.Am_Customer_Num,cl.Client_Name,RIGHT(empm.SSN,4) AS last4SSN,empm.First_Name,empm.Last_Name, wh.Eor_Employee_Id,wh.workedHours,wh.employeeType,st.Sick_Time_Hours AS sickTimeHours,st.Sick_Taken_Pay_Type AS sickTakenPayType,wd.workDays,IIF(wh.employeeType='PT',(wh.workedHours/wd.workDays)*7,0) AS ptHours,md.lastWorkedDate,md.lastPaidDate,
		  IIF(wh.employeeType='FT',40,wh.Week1Hours) AS CovidAccruedHours
		  INTO #covidSickTime
		  FROM #workedHours wh
		  JOIN (SELECT Client_Id,Am_Customer_Num,Eor_Employee_Id,SUM(workDays) AS workDays
		  FROM #workedDays 
		  GROUP BY Client_Id,Am_Customer_Num,Eor_Employee_Id) AS wd ON wh.Client_Id = wd.Client_Id AND wh.Eor_Employee_Id = wd.Eor_Employee_Id
		  JOIN #sickTakenHours st ON st.Client_Id=wh.Client_Id AND st.Eor_Employee_Id = wh.Eor_Employee_Id
		  JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = wh.Eor_Employee_Id AND emp.Is_Deleted=0
		  JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id AND empm.Is_Deleted=0
		  JOIN CapsPay.Cl_Client cl ON cl.Client_Id = wh.Client_Id AND cl.Is_Deleted=0
		  JOIN #maxdates md ON md.Client_Id = wh.Client_Id AND md.Eor_Employee_Id = wh.Eor_Employee_Id


		  SELECT @lastOneMonth AS ScriptStartDate,@today AS ScriptEndDate
		  SELECT Client_Id,Am_Customer_Num,Client_Name,last4SSN,First_Name,Last_Name,Eor_Employee_Id,workedHours,
		  CovidAccruedHours,sickTimeHours,workDays,lastWorkedDate,lastPaidDate,employeeType
		  FROM #covidSickTime
		  WHERE employeeType IN ('FT','PTR')
		  ORDER BY employeeType;
		  
		  

-------------------------------------------------------------------------------------------
DROP TABLE IF EXISTS #vtmpbatch;

CREATE TABLE #vtmpbatch
(id INT IDENTITY(1,1),
 batch_id BIGINT NULL);

INSERT INTO #vtmpbatch
(batch_id)
SELECT DISTINCT pb.Batch_Id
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
		  BETWEEN @lastSevenMonth
		  AND @today
          AND ig.Is_Sent_To_Accounting = 1
		  AND tcg.Work_State='CA'
		  AND ps.Pay_Date>='01/01/2022'
		  --AND ps.Eor_Employee_Id=1579011

SET @batchcount = (SELECT COUNT(*) FROM #vtmpbatch);
--WHILE (@i<=@batchcount)
--BEGIN
--SELECT @batch_id=batch_id
--FROM #vtmpbatch WHERE id=@i;
--EXEC CapsPay.usp_update_sick_time_hours
--    @P_Batch_Id = @batch_id -- bigint

--SET @i=@i+1;

--END

DROP TABLE IF EXISTS #vworkDetails;

SELECT cl.Am_Customer_Num AS Am_Customer_Num,
cl.Client_Id,
           ps.Eor_Employee_Id,pb.Batch_Id,
		   tcg.Work_Start_Date,
           tcg.Work_End_Date,
           CASE
               WHEN pt.Pay_Type NOT IN ( 'SICK', '91', '432', '328', '589','728','729','004' ) THEN
                   tcg.G_Hours
               ELSE
                   0
           END AS Sick_Time_Hours,
           CASE
               WHEN pt.Pay_Type IN ( '728','729' ) THEN
                   tcg.Sick_Time_Hours
               ELSE
                   0
           END AS Sick_Taken_Hours,
           CASE
               WHEN pt.Pay_Type IN ( '728','729' ) THEN
                   pt.Pay_Type
               ELSE
                   NULL
           END AS Sick_Taken_Pay_Type,
           tcg.Work_State,
           ISNULL(tcha.Is_Negative_Adjustment, 0) AS isNegativeLine,
           ps.Pay_Date,
		   CONVERT(VARCHAR(10),NULL) AS employeeType,
		   NULL AS workeddays,
		   NULL AS pthours,
		   DENSE_RANK()OVER(PARTITION BY ps.eor_employee_id,cl.Am_Customer_Num,YEAR(ps.pay_date), MONTH(ps.pay_date) ORDER BY ps.Pay_Date) AS weekNum
		   INTO #vworkDetails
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
		  BETWEEN @lastSevenMonth
		  AND @today
          AND ig.Is_Sent_To_Accounting = 1
		  AND tcg.Work_State='CA'
		  AND ps.Pay_Date>='01/01/2022'
		  AND NOT EXISTS (SELECT 1
		  FROM #covidSickTime c
		  WHERE c.Client_Id=cl.Client_Id
		  AND c.Eor_Employee_Id=ps.Eor_Employee_Id)

		  --weekly average hours if it is greater than or equals to 40hrs then 'FT','PT'
		  --if then no change in total hours
		  --if PT then average hours *7
		  DROP TABLE IF EXISTS #vwdminworkstartdate;
		  SELECT vwd.Client_Id,vwd.Eor_Employee_Id,MIN(vwd.Work_Start_Date) AS Work_Start_Date
		  INTO #vwdminworkstartdate
		  FROM #vworkDetails vwd
		  GROUP BY vwd.Client_Id,vwd.Eor_Employee_Id
		  UPDATE vwd SET vwd.employeeType='PTVS'
		  FROM #vworkDetails vwd
		  JOIN #vwdminworkstartdate vwdmn ON vwdmn.Client_Id = vwd.Client_Id
		  AND vwdmn.Eor_Employee_Id = vwd.Eor_Employee_Id
		  WHERE vwdmn.Work_Start_Date<=DATEADD(MONTH,1,@lastSevenMonth)
		  AND employeeType IS NULL;

		  UPDATE vwd SET vwd.employeeType='PTVLS'
          FROM #vworkDetails vwd
		  JOIN #vwdminworkstartdate vwdmn ON vwdmn.Client_Id = vwd.Client_Id
		  AND vwdmn.Eor_Employee_Id = vwd.Eor_Employee_Id
		  WHERE vwdmn.Work_Start_Date>DATEADD(MONTH,1,@lastSevenMonth)
		  AND vwdmn.Work_Start_Date<=DATEADD(DAY,7,@today)
		  AND employeeType IS NULL;

		  UPDATE vwd SET vwd.employeeType='PTVLW'
          FROM #vworkDetails vwd
		  JOIN #vwdminworkstartdate vwdmn ON vwdmn.Client_Id = vwd.Client_Id
		  AND vwdmn.Eor_Employee_Id = vwd.Eor_Employee_Id
		  WHERE vwdmn.Work_Start_Date>DATEADD(DAY,7,@today)
		  AND employeeType IS NULL;

		  DROP TABLE IF EXISTS #vworkedHours;		  

		  SELECT Client_Id,Am_Customer_Num,Eor_Employee_Id,SUM(Sick_Time_Hours) AS workedHours, vwd.employeeType AS employeeType,
		  CONVERT(DECIMAL(18,2),0.00) AS Week1Hours,CONVERT(DECIMAL(18,2),0.00) AS Week2Hours,CONVERT(DECIMAL(18,2),0.00) AS Week3Hours,CONVERT(DECIMAL(18,2),0.00) AS Week4Hours
		  INTO #vworkedHours
		  FROM #vworkDetails vwd
		  WHERE vwd.Pay_Date BETWEEN DATEADD(MONTH,-1,@lastSevenMonth) AND GETDATE()
		  GROUP BY Client_Id,Am_Customer_Num,Eor_Employee_Id,vwd.employeeType

		  DROP TABLE IF EXISTS #vworkedHoursPT;
		  SELECT Client_Id,Am_Customer_Num,Eor_Employee_Id,SUM(Sick_Time_Hours) AS workedHours,weekNum
		  INTO #vworkedHoursPT
		  FROM #vworkDetails vwd
		  GROUP BY Client_Id,Am_Customer_Num,Eor_Employee_Id,weekNum
		  

		  DROP TABLE IF EXISTS #vworkedDays;
		  SELECT a.*,DATEDIFF(DAY,a.Work_Start_Date,a.Work_End_Date)+1 AS workDays
		  INTO #vworkedDays
		  FROM (
		  SELECT DISTINCT Client_Id,Am_Customer_Num,Eor_Employee_Id,Work_Start_Date,Work_End_Date
		  FROM #vworkDetails vwd
		  WHERE isNegativeLine=0) AS a
		  
		  DROP TABLE IF EXISTS #vmaxdates;
		  SELECT Client_Id,Eor_Employee_Id,MAX(Work_End_Date) AS lastWorkedDate,MAX(Pay_Date) AS lastPaidDate
		  INTO #vmaxdates
		  FROM #vworkDetails vwd
		  GROUP BY Client_Id,Eor_Employee_Id

		  DROP TABLE IF EXISTS #vsickTakenHours;
		  SELECT Client_Id,Am_Customer_Num,Eor_Employee_Id,SUM(Sick_Taken_Hours) AS Sick_Time_Hours,Sick_Taken_Pay_Type
		  INTO #vsickTakenHours
		  FROM #vworkDetails
		  GROUP BY Client_Id,Am_Customer_Num,Eor_Employee_Id,Sick_Taken_Pay_Type;
		  
		  DROP TABLE IF EXISTS #vcovidSickTime;
		  SELECT wh.Client_Id,wh.Am_Customer_Num,cl.Client_Name,RIGHT(empm.SSN,4) AS last4SSN,empm.First_Name,empm.Last_Name, wh.Eor_Employee_Id,wh.workedHours,wh.employeeType,st.Sick_Time_Hours AS sickTimeHours,st.Sick_Taken_Pay_Type AS sickTakenPayType,wd.workDays,IIF(wh.employeeType='PT',(wh.workedHours/wd.workDays)*7,0) AS ptHours,md.lastWorkedDate,md.lastPaidDate,
		  IIF(wh.employeeType='PTVLW',wh.workedHours,(wh.workedHours/wd.workDays)*7) AS CovidAccruedHours
		  INTO #vcovidSickTime
		  FROM #vworkedHours wh
		  JOIN (SELECT Client_Id,Am_Customer_Num,Eor_Employee_Id,SUM(workDays) AS workDays
		  FROM #vworkedDays 
		  GROUP BY Client_Id,Am_Customer_Num,Eor_Employee_Id) AS wd ON wh.Client_Id = wd.Client_Id AND wh.Eor_Employee_Id = wd.Eor_Employee_Id
		  JOIN #vsickTakenHours st ON st.Client_Id=wh.Client_Id AND st.Eor_Employee_Id = wh.Eor_Employee_Id
		  JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = wh.Eor_Employee_Id AND emp.Is_Deleted=0
		  JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id AND empm.Is_Deleted=0
		  JOIN CapsPay.Cl_Client cl ON cl.Client_Id = wh.Client_Id AND cl.Is_Deleted=0
		  JOIN #vmaxdates md ON md.Client_Id = wh.Client_Id AND md.Eor_Employee_Id = wh.Eor_Employee_Id
		  WHERE wh.employeeType IS NOT NULL

		  UPDATE #vcovidSickTime SET employeeType='PTVLW'
		  FROM #vcovidSickTime
		  WHERE employeeType !='PTVLW'
		  AND workDays<7

		  SELECT @lastSevenMonth AS ScriptStartDate,@today AS ScriptEndDate
		  SELECT Client_Id,Am_Customer_Num,Client_Name,last4SSN,First_Name,Last_Name,Eor_Employee_Id,workedHours,
		  CovidAccruedHours,sickTimeHours,workDays,lastWorkedDate,lastPaidDate,employeeType
		  FROM #vcovidSickTime
		  WHERE employeeType NOT IN ('FT','PTR')
		  AND workedHours!=0
		  ORDER BY employeeType;

		  SELECT Client_Id,Am_Customer_Num,Client_Name,last4SSN,First_Name,Last_Name,Eor_Employee_Id,workedHours,
		  CovidAccruedHours,sickTimeHours,workDays,lastWorkedDate,lastPaidDate,employeeType
		  FROM #vcovidSickTime
		  WHERE employeeType ='PTVLW'
		  AND workedHours!=0
		  ORDER BY workedHours DESC;

		UPDATE sp
		SET sp.Total_Worked_Hours=ISNULL(t.workedHours,0),
		sp.Total_Sick_Time_Availble=ISNULL(t.workedHours,0),
		sp.Total_Sick_Time_Taken=ISNULL(t.sickTimeHours,0),
		sp.rule_id=@SickRuleFT,
		sp.Is_Eligible=1,
		sp.Last_Worked_Date=lastWorkedDate,
		sp.Last_Paid_Date=lastPaidDate,
		sp.Last_Run_Date=GETDATE()
		FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
		INNER JOIN #covidSickTime t ON sp.Eor_Employee_Id = t.Eor_Employee_Id
		AND t.Client_Id=sp.Client_Id
		where sp.rule_id IN (@SickRuleFT)
		AND ISNULL(sp.Is_Covid_Sick_Time,0)=1

		UPDATE sp
		SET sp.Total_Worked_Hours=ISNULL(t.workedHours,0),
		sp.Total_Sick_Time_Availble=ISNULL(t.workedHours,0),
		sp.Total_Sick_Time_Taken=ISNULL(t.sickTimeHours,0),
		sp.rule_id=@SickRulePT,
		sp.Is_Eligible=1,
		sp.Last_Worked_Date=lastWorkedDate,
		sp.Last_Paid_Date=lastPaidDate,
		sp.Last_Run_Date=GETDATE()
		FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
		INNER JOIN #covidSickTime t ON sp.Eor_Employee_Id = t.Eor_Employee_Id
		AND t.Client_Id=sp.Client_Id
		where sp.rule_id IN (@SickRulePT)
		AND ISNULL(sp.Is_Covid_Sick_Time,0)=1
		
		UPDATE sp
		SET sp.Total_Worked_Hours=ISNULL(t.workedHours,0),
		sp.Total_Sick_Time_Availble=ISNULL(t.workedHours,0),
		sp.Total_Sick_Time_Taken=ISNULL(t.sickTimeHours,0),
		sp.rule_id=@SickRuleFT,
		sp.Is_Eligible=1,
		sp.Last_Worked_Date=lastWorkedDate,
		sp.Last_Paid_Date=lastPaidDate,
		sp.Last_Run_Date=GETDATE()
		FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
		INNER JOIN #vcovidSickTime t ON sp.Eor_Employee_Id = t.Eor_Employee_Id
		AND t.Client_Id=sp.Client_Id
		where sp.rule_id IN (@SickRuleFT)
		AND ISNULL(sp.Is_Covid_Sick_Time,0)=1

		UPDATE sp
		SET sp.Total_Worked_Hours=ISNULL(t.workedHours,0),
		sp.Total_Sick_Time_Availble=ISNULL(t.workedHours,0),
		sp.Total_Sick_Time_Taken=ISNULL(t.sickTimeHours,0),
		sp.rule_id=@SickRulePT,
		sp.Is_Eligible=1,
		sp.Last_Worked_Date=lastWorkedDate,
		sp.Last_Paid_Date=lastPaidDate,
		sp.Last_Run_Date=GETDATE()
		FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
		INNER JOIN #vcovidSickTime t ON sp.Eor_Employee_Id = t.Eor_Employee_Id
		AND t.Client_Id=sp.Client_Id
		where sp.rule_id IN (@SickRulePT)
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
SELECT t.Client_Id AS Client_Id,
    t.Eor_Employee_Id AS Eor_Employee_Id,
    'CA' AS Work_State,
    '' AS City,
    t.workedHours AS Total_Worked_Hours,
    t.workedHours AS Total_Sick_Time_Availble,
    t.sickTimeHours AS Total_Sick_Time_Taken,
    t.LastWorkedDate AS Last_Worked_Date,
    t.LastPaidDate AS Last_Paid_Date,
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
FROM #covidSickTime t
LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data sp ON t.Client_Id=sp.Client_Id AND sp.Eor_Employee_Id = t.Eor_Employee_Id
WHERE t.employeeType='FT' AND @SickRuleFT IS NOT NULL AND sp.Employee_Accrual_Id IS NULL
ORDER BY t.Client_Id,t.Eor_Employee_Id;
SELECT * FROM #vcovidSickTime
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
    t.workedHours AS Total_Worked_Hours,
    t.workedHours AS Total_Sick_Time_Availble,
    t.sickTimeHours AS Total_Sick_Time_Taken,
    t.LastWorkedDate AS Last_Worked_Date,
    t.LastPaidDate AS Last_Paid_Date,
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
FROM #covidSickTime t
LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data sp ON t.Am_Customer_Num=sp.Am_Customer_Num AND sp.Eor_Employee_Id = t.Eor_Employee_Id
WHERE t.employeeType='PTR'  AND @SickRulePT IS NOT NULL AND sp.Employee_Accrual_Id IS NULL
ORDER BY Am_Customer_Num,t.Eor_Employee_Id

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
SELECT t.Client_Id AS Client_Id,
    t.Eor_Employee_Id AS Eor_Employee_Id,
    'CA' AS Work_State,
    '' AS City,
    t.workedHours AS Total_Worked_Hours,
    t.workedHours AS Total_Sick_Time_Availble,
    t.sickTimeHours AS Total_Sick_Time_Taken,
    t.LastWorkedDate AS Last_Worked_Date,
    t.LastPaidDate AS Last_Paid_Date,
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
FROM #vcovidSickTime t
LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data sp ON t.Client_Id=sp.Client_Id AND sp.Eor_Employee_Id = t.Eor_Employee_Id
WHERE t.employeeType='FT' AND @SickRuleFT IS NOT NULL AND sp.Employee_Accrual_Id IS NULL
ORDER BY t.Client_Id,t.Eor_Employee_Id;
SELECT * FROM #vcovidSickTime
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
    t.workedHours AS Total_Worked_Hours,
    t.workedHours AS Total_Sick_Time_Availble,
    t.sickTimeHours AS Total_Sick_Time_Taken,
    t.LastWorkedDate AS Last_Worked_Date,
    t.LastPaidDate AS Last_Paid_Date,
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
FROM #vcovidSickTime t
LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data sp ON t.Am_Customer_Num=sp.Am_Customer_Num AND sp.Eor_Employee_Id = t.Eor_Employee_Id
WHERE t.employeeType='PTR'  AND @SickRulePT IS NOT NULL AND sp.Employee_Accrual_Id IS NULL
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
