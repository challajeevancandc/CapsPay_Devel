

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
DECLARE @lastOneYear DATE=DATEADD(YEAR,-1,@today);

SET @today=GETDATE()
PRINT @today;
PRINT @lastOneMonth;
PRINT @lastOneYear;
PRINT DATEADD(MONTH,1,@lastOneYear);

DROP TABLE IF EXISTS #tmp;

DECLARE @SickRuleFT INT =(SELECT Rule_Id FROM CapsPay.Sick_Time_Accrual_Rule WHERE Is_Active=1 AND Rule_Name='SF PUBLIC HEALTH EMERGENCY LEAVE' AND Is_Deleted=0);
--DECLARE @SickRulePT INT =(SELECT Rule_Id FROM CapsPay.Sick_Time_Accrual_Rule WHERE Is_Active=1 AND Rule_Name='CA SB 114 VARIABLE' AND Is_Deleted=0);

DECLARE @batchcount INT;
DECLARE @i INT =1;
DECLARE @batch_id BIGINT;
DECLARE @V_Pay_Type_Id INT =(SELECT Pay_Type_Id FROM CapsPay.Pr_Pay_Type WHERE Pay_Type='675' AND Is_Deleted=0)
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
		JOIN CapsPay.Cl_Project_Location proj_loc ON proj_loc.Project_Location_Id = tcg.Project_Location_Id 
				AND proj_loc.Is_Deleted=0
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
      	  AND ig.Is_Sent_To_Accounting = 1
		  AND tcg.Work_State='CA'
		  AND tcg.Work_Start_Date BETWEEN '01/01/2022' AND '12/31/2022'
		  AND tcg.Work_End_Date BETWEEN '01/01/2022' AND '12/31/2022'
		   ---AND tch.Is_Sick_Time_Processed=0
		  AND EXISTS(
		  SELECT  1
		  FROM CapsPay.Sick_Time_City_Zip_Code_Mapping  sick_zip
		  WHERE sick_zip.State='CA'  AND sick_zip.City='SAN FRANCISCO' 
		  AND proj_loc.Zip BETWEEN sick_zip.zip_from AND sick_zip.zip_to)

SET @batchcount = (SELECT COUNT(*) FROM #tmpbatch);
WHILE (@i<=@batchcount)
BEGIN
SELECT @batch_id=batch_id
FROM #tmpbatch WHERE id=@i;
EXEC CapsPay.usp_update_sick_time_hours
    @P_Batch_Id = @batch_id -- bigint

SET @i=@i+1;

END

DROP TABLE IF EXISTS #workDetails;

SELECT cl.Am_Customer_Num AS Am_Customer_Num,
cl.Client_Id,
           ps.Eor_Employee_Id,pb.Batch_Id,
		   tcg.Work_Start_Date,
           tcg.Work_End_Date,
           CASE
               WHEN pt.Pay_Type NOT IN ( 'SICK', '91', '432', '328', '589','728','729','004','675' ) THEN
                   tcg.Sick_Time_Hours
               ELSE
                   0
           END AS Sick_Time_Hours,
           CASE
               WHEN pt.Pay_Type IN ( '675' ) THEN
                   tcg.Sick_Time_Hours
               ELSE
                   0
           END AS Sick_Taken_Hours,
           CASE
               WHEN pt.Pay_Type IN ( '675' ) THEN
                   pt.Pay_Type
               ELSE
                   NULL
           END AS Sick_Taken_Pay_Type,
           tcg.Work_State,
		   tch.Start_Of_Week,
           ISNULL(tcha.Is_Negative_Adjustment, 0) AS isNegativeLine,
           ps.Pay_Date,
		   CONVERT(VARCHAR(10),NULL) AS employeeType,
		   NULL AS workeddays
		   --NULL AS pthours,
		   --DENSE_RANK()OVER(PARTITION BY ps.eor_employee_id,cl.Am_Customer_Num,YEAR(ps.pay_date), MONTH(ps.pay_date) ORDER BY ps.Pay_Date) AS weekNum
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
		JOIN CapsPay.Cl_Project_Location proj_loc ON proj_loc.Project_Location_Id = tcg.Project_Location_Id 
				AND proj_loc.Is_Deleted=0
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
     
		 AND ig.Is_Sent_To_Accounting = 1
		  AND tcg.Work_State='CA'
		   AND tcg.Work_Start_Date BETWEEN '01/01/2022' AND '12/31/2022'
		   AND tcg.Work_End_Date BETWEEN '01/01/2022' AND '12/31/2022'
		  ----AND tch.Is_Sick_Time_Processed=0
		  AND EXISTS(
		  SELECT  1
		  FROM CapsPay.Sick_Time_City_Zip_Code_Mapping  sick_zip
		  WHERE sick_zip.State='CA'  AND sick_zip.City='SAN FRANCISCO'
		  AND proj_loc.Zip BETWEEN sick_zip.zip_from AND sick_zip.zip_to)

		  --weekly average hours if it is greater than or equals to 40hrs then 'FT','PT'
		  --if then no change in total hours
		  --if PT then average hours *7
		  DROP TABLE IF EXISTS #workedHours;

		  

		  --SELECT Client_Id,Am_Customer_Num,Eor_Employee_Id,SUM(Sick_Time_Hours) AS workedHours, CONVERT(VARCHAR(10),NULL) AS employeeType,
		  --CONVERT(DECIMAL(18,2),0.00) AS Week1Hours,CONVERT(DECIMAL(18,2),0.00) AS Week2Hours,CONVERT(DECIMAL(18,2),0.00) AS Week3Hours,CONVERT(DECIMAL(18,2),0.00) AS Week4Hours
		  --INTO #workedHours
		  --FROM #workDetails
		  --GROUP BY Client_Id,Am_Customer_Num,Eor_Employee_Id

		  SELECT Client_Id,Am_Customer_Num,Eor_Employee_Id,SUM(Sick_Time_Hours) AS workedHours, CONVERT(VARCHAR(10),NULL) AS employeeType,Start_Of_Week
		  INTO #workedHours
		  FROM #workDetails
		  GROUP BY Client_Id,Am_Customer_Num,Eor_Employee_Id,Start_Of_Week

		  --DROP TABLE IF EXISTS #workedHoursPT;
		  --SELECT Client_Id,Am_Customer_Num,Eor_Employee_Id,SUM(Sick_Time_Hours) AS workedHours,weekNum
		  --INTO #workedHoursPT
		  --FROM #workDetails
		  --WHERE Pay_Date>=DATEADD(MONTH,-1,GETDATE())
		  --GROUP BY Client_Id,Am_Customer_Num,Eor_Employee_Id,weekNum
	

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

		  DROP TABLE IF EXISTS #workedDays_eligile
		  SELECT Client_Id,Am_Customer_Num,Eor_Employee_Id,SUM(workDays) AS workedHours, 'yes' AS eligile
		  INTO #workedDays_eligile
		  FROM #workedDays
		  GROUP BY Client_Id,Am_Customer_Num,Eor_Employee_Id
		  HAVING SUM(workDays)>300

		    DROP TABLE IF EXISTS #work_start_eligile
		    SELECT Client_Id,Am_Customer_Num,Eor_Employee_Id,Work_Start_Date AS workedHours, 'yes' AS eligile
		  INTO #work_start_eligile
		  FROM #workedDays
		 WHERE
		  Work_Start_Date<'10/01/2022'

	
		  UPDATE wh SET wh.employeeType='FT'
		  FROM #workedHours wh 
		  JOIN #workDetails wd ON wd.Client_Id = wh.Client_Id
		  AND wd.Eor_Employee_Id = wh.Eor_Employee_Id
		  WHERE workedHours>=40
		  AND NOT EXISTS(SELECT 1
		  FROM #workedHours iwh
		  WHERE iwh.Client_Id=wh.Client_Id
		  AND iwh.Eor_Employee_Id=wh.Eor_Employee_Id
		  AND iwh.workedHours<40)
		  AND EXISTS (SELECT 1
		  FROM #work_start_eligile iwh
		  WHERE iwh.Client_Id=wh.Client_Id
		  AND iwh.Eor_Employee_Id=wh.Eor_Employee_Id)
		    AND EXISTS (SELECT 1
		  FROM #workedDays_eligile iwh
		  WHERE iwh.Client_Id=wh.Client_Id
		  AND iwh.Eor_Employee_Id=wh.Eor_Employee_Id)

		  
		  		  UPDATE wh SET wh.employeeType='PT'
		  --SELECT *,(wh.workedHours/4)
		  FROM #workedHours wh
		  WHERE wh.employeeType IS NULL
		  
		  DROP TABLE IF EXISTS #workedHours_new
			  SELECT Client_Id,Am_Customer_Num,Eor_Employee_Id,SUM(workedHours) AS workedHours,wh.employeeType
		  INTO #workedHours_new
		  FROM #workedHours wh
		  GROUP BY Client_Id,Am_Customer_Num,Eor_Employee_Id,wh.employeeType


		  DROP TABLE IF EXISTS #week_eligile
		  SELECT Client_Id,Am_Customer_Num,Eor_Employee_Id,'yes' AS eligile
		  INTO #week_eligile
		   	 from   #workedHours wh1 
		    WHERE wh1.workedHours>=40
		  AND NOT EXISTS(SELECT 1
		  FROM #workedHours iwh
		  WHERE iwh.Client_Id=wh1.Client_Id
		  AND iwh.Eor_Employee_Id=wh1.Eor_Employee_Id
		  AND iwh.workedHours<40)
		 
		  DROP TABLE IF EXISTS #sickTakenHours; 
		  SELECT Client_Id,Am_Customer_Num,Eor_Employee_Id,SUM(Sick_Taken_Hours) AS Sick_Time_Hours,Sick_Taken_Pay_Type
		  INTO #sickTakenHours
		  FROM #workDetails
		  GROUP BY Client_Id,Am_Customer_Num,Eor_Employee_Id,Sick_Taken_Pay_Type;
		  
		  DROP TABLE IF EXISTS #covidSickTime;
SELECT DISTINCT wh.Client_Id, wh.Am_Customer_Num, cl.Client_Name,RIGHT(empm.SSN, 4) AS last4SSN, empm.First_Name, empm.Last_Name, wh.Eor_Employee_Id, wh.workedHours, wh.employeeType, st.Sick_Time_Hours AS sickTimeHours, 
st.Sick_Taken_Pay_Type AS sickTakenPayType, wd.workDays, md.lastWorkedDate, md.lastPaidDate, 
IIF(wh.employeeType='FT', 80, IIF(wh.workedHours / 52*2>80,80,wh.workedHours / 52*2)) AS sickaccured
,we.eligile AS everyweek40hrsormore,de.eligile AS workday60ormore,se.eligile AS workedbeforeoctober1st
INTO #covidSickTime
FROM #workedHours_new wh
     JOIN(SELECT Client_Id, Am_Customer_Num, Eor_Employee_Id, SUM(workDays) AS workDays
          FROM #workedDays
          GROUP BY Client_Id, Am_Customer_Num, Eor_Employee_Id) AS wd ON wh.Client_Id=wd.Client_Id AND wh.Eor_Employee_Id=wd.Eor_Employee_Id
     JOIN #sickTakenHours st ON st.Client_Id=wh.Client_Id AND st.Eor_Employee_Id=wh.Eor_Employee_Id
     JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id=wh.Eor_Employee_Id AND emp.Is_Deleted=0
     JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.Eor_Employee_Master_Id=emp.Eor_Employee_Master_Id AND empm.Is_Deleted=0
     JOIN CapsPay.Cl_Client cl ON cl.Client_Id=wh.Client_Id AND cl.Is_Deleted=0
     JOIN #maxdates md ON md.Client_Id=wh.Client_Id AND md.Eor_Employee_Id=wh.Eor_Employee_Id
left	 JOIN #workedDays_eligile de ON md.Client_Id=de.Client_Id AND md.Eor_Employee_Id=de.Eor_Employee_Id
left	 JOIN #work_start_eligile se ON md.Client_Id=se.Client_Id AND md.Eor_Employee_Id=se.Eor_Employee_Id
left	 JOIN #week_eligile we ON md.Client_Id=we.Client_Id AND md.Eor_Employee_Id=we.Eor_Employee_Id

--SELECT * FROM #covidSickTime
--WHERE employeeType='ft'
	
	UPDATE sp
		SET sp.Total_Worked_Hours=0,
		sp.Total_Sick_Time_Availble=ISNULL(sp.Total_Sick_Time_Availble,0),
		sp.Total_Sick_Time_Taken=ISNULL(sp.Total_Sick_Time_Taken,0)+ISNULL(t.sickTimeHours,0),
		sp.rule_id=@SickRuleFT,
		sp.Is_Eligible=1,
		sp.Last_Worked_Date=lastWorkedDate,
		sp.Last_Paid_Date=lastPaidDate,
		sp.Last_Run_Date=GETDATE(),
		sp.Pay_Type_Id=@V_Pay_Type_Id,
		sp.Employee_Work_Type=t.employeeType,
		sp.Verbiage='Available SF Emergency Leave Hours'
		FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
		INNER JOIN #covidSickTime t ON sp.Eor_Employee_Id = t.Eor_Employee_Id
		AND t.Client_Id=sp.Client_Id AND sp.rule_id=@SickRuleFT AND sp.is_deleted=0
		    WHERE  EXISTS
    (
        SELECT 1
        FROM CapsPay.Sick_Time_Accrual_Processed_Data sph
           WHERE 
                 sph.Client_Id = sp.Client_Id
                   AND sph.Eor_Employee_Id = sp.Eor_Employee_Id
                   AND sp.rule_id = @SickRuleFT
				   AND sp.is_deleted=0
    )



		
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
	Verbiage--,
	--Is_SF_Hem_Sick_Time
)
SELECT t.Client_Id AS Client_Id,
    t.Eor_Employee_Id AS Eor_Employee_Id,
    'CA' AS Work_State,
    'SAN FRANCISCO' AS City,
    0 AS Total_Worked_Hours,
    ISNULL(t.sickaccured,0) AS Total_Sick_Time_Availble,
    ISNULL(t.sickTimeHours,0) AS Total_Sick_Time_Taken,
    t.LastWorkedDate AS Last_Worked_Date,
    t.LastPaidDate AS Last_Paid_Date,
    '' AS Rehire_Date,
    CONVERT(DATE,GETDATE()) AS Last_Run_Date,
    0 AS Num_Worked_Days,
    1 AS Is_Eligible,
    0 AS prev_year_sick_time_available,
    0 AS partial_hours,
    sr.Rule_Id AS rule_id,
    0 AS is_deleted,
    0 AS processed_week_number,
    NULL AS tmp_id,
    0 AS All_Years_Worked_Hours,
    '' AS First_Worked_Date,
	t.Am_Customer_Num AS Am_Customer_Num,
	0,
	@V_Pay_Type_Id AS Pay_Type_Id,
	t.employeeType,
	'Available SF Emergency Leave Hours' AS Verbiage
FROM #covidSickTime t
LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data sp ON t.Client_Id=sp.Client_Id AND sp.Eor_Employee_Id = t.Eor_Employee_Id
AND sp.rule_id=@SickRuleFT AND sp.is_deleted=0
JOIN CapsPay.Sick_Time_Accrual_Rule sr ON 1=1 AND sr.Rule_Id=@SickRuleFT
     WHERE NOT EXISTS
    (
        SELECT 1
        FROM CapsPay.Sick_Time_Accrual_Processed_Data sph
                      WHERE  sph.Client_Id = sp.Client_Id
                   AND sph.Eor_Employee_Id = sp.Eor_Employee_Id
                   AND sph.rule_id = @SickRuleFT
				   AND sph.is_deleted=0
    )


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
SELECT     sp.Client_Id,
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
        JOIN #covidSickTime sh
            ON sh.Client_Id = sp.Client_Id
               AND sh.Eor_Employee_Id = sp.Eor_Employee_Id
               AND  sp.rule_id =@SickRuleFT
    WHERE sp.Last_Run_Date = CONVERT(DATE, GETDATE())
          AND sp.is_deleted = 0;
--*/