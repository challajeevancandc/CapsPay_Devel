USE Caps_Pay_Payroll_Dev_Redesign
GO
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

DROP TABLE IF EXISTS #test_sick_data;
SELECT DISTINCT sp.*
INTO #test_sick_data
FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
	JOIN (SELECT DISTINCT sp.Client_Id,sp.Eor_Employee_Id,sp.rule_id
FROM CapsPay.Sick_Time_Accrual_Processed_History_Data sp
WHERE sp.Total_Sick_Time_Availble IS NULL) AS a
ON a.Client_Id = sp.Client_Id AND a.Eor_Employee_Id = sp.Eor_Employee_Id
AND a.rule_id = sp.rule_id
--WHERE sp.Client_Id IN (15281,13099)
--WHERE sp.Eor_Employee_Id=1447534
DROP TABLE IF EXISTS #tempsickhours
SELECT ps.Eor_Employee_Id,
    --   cl.Am_Customer_Num,
       cl.Client_Id,
	   sr.rule_id,
	   tcg.Work_Start_Date,
	   tcg.Work_End_Date,
	                  DATEDIFF(
                       DAY,
                      
                       COALESCE(   LAG(tcg.Work_End_Date) OVER (PARTITION BY cl.Client_Id,
                                                                                ps.Eor_Employee_Id
                                                                   ORDER BY tcg.Timecard_Gross_Id
                                                                  ),
                                   tcg.Work_Start_Date
                               ),
							    tcg.Work_Start_Date
                   ) AS Days_Gap,
       CONVERT(DECIMAL(18,6),SUM(CASE WHEN YEAR(tcg.Work_Start_Date)=YEAR(GETDATE()) THEN tcg.Sick_Time_Hours ELSE 0 END)) AS totalWorkedHours,
	   CONVERT(DECIMAL(18,6),SUM(CASE WHEN YEAR(tcg.Work_Start_Date)=YEAR(GETDATE()) AND pay.Is_Sicktime_Accrual=1 THEN IIF((tcg.Sick_Time_Hours*sr.Accrual_Rate)=0,0,(tcg.Sick_Time_Hours*sr.Accrual_Rate))/sr.Accrual_Min_Hours ELSE 0 END)) AS totalAccruedHours,
	   CONVERT(DECIMAL(18,6),SUM(CASE WHEN YEAR(tcg.Work_Start_Date)=YEAR(GETDATE()) AND ISNULL(pay.Is_Sicktime_Accrual,0)=0 THEN tcg.Sick_Time_Hours ELSE 0 END)) AS totalSickTakenHours,
	   CONVERT(DECIMAL(18,6),SUM(CASE WHEN YEAR(tcg.Work_Start_Date)<YEAR(GETDATE()) AND pay.Is_Sicktime_Accrual=1  THEN IIF((tcg.Sick_Time_Hours*sr.Accrual_Rate)=0,0,(tcg.Sick_Time_Hours*sr.Accrual_Rate))/sr.Accrual_Min_Hours ELSE 0 END)) 
	   - CONVERT(DECIMAL(18,6),SUM(CASE WHEN YEAR(tcg.Work_Start_Date)<YEAR(GETDATE()) AND ISNULL(pay.Is_Sicktime_Accrual,0)=0 THEN tcg.Sick_Time_Hours ELSE 0 END))
	   AS PYC,
       CONVERT(DECIMAL(18,6),0) AS modifiedAccruedHours,
	   SUM(tcg.G_Hours) AS workedhours,
	   0 AS rehire
	   INTO #tempsickhours
FROM #test_sick_data t
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Eor_Employee_Id = t.Eor_Employee_Id
AND ps.Is_Deleted=0
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
    JOIN CapsPay.Pa_Batch pb
        ON pb.Batch_Id = tch.Batch_Id
           AND pb.Is_Deleted = 0
    JOIN CapsPay.Cl_Project proj
        ON proj.Project_Id = pb.Project_Id
		AND proj.Client_Id=t.Client_Id
           AND proj.Is_Deleted = 0
    JOIN CapsPay.Cl_Client cl
        ON cl.Client_Id = proj.Client_Id		
           AND cl.Is_Deleted = 0
    JOIN CapsPay.Pr_Invoice_Group ing
        ON ing.Invoice_Group_Id = ps.Invoice_Group_Id
           AND ing.Is_Deleted = 0
    JOIN CapsPay.Pr_Pay_Type pay
        ON pay.Pay_Type_Id = tcg.Pay_Type_Id
           AND pay.Is_Deleted = 0
    JOIN CapsPay.Cl_Project_Location projloc
        ON projloc.Project_Location_Id = tcg.Project_Location_Id
           AND projloc.Is_Deleted = 0
           AND projloc.Project_Id = proj.Project_Id
    JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.State=tcg.Work_State
	AND sr.Effective_Date<=tcg.Work_Start_Date
	AND sr.Effective_Date<=tcg.Work_End_Date
	AND sr.Is_Deleted=0 AND sr.Is_Active=1
	AND sr.Rule_Id=t.rule_id
	JOIN CapsPay.Sick_Time_City_Zip_Code_Mapping zip
        ON zip.State = tcg.Work_State
           AND projloc.Zip
           BETWEEN zip.zip_from AND zip.zip_to
		   AND zip.is_deleted=0
		   AND tcg.Work_Start_Date>=zip.effective_date
		   AND tcg.Work_End_Date>=zip.effective_date
		   AND sr.Rule_Id=zip.sick_rule_id           
WHERE cl.Client_Sick_Time_Pool_Id IS NULL 
AND tch.Is_Sick_Time_Processed=1
      AND ing.Is_Sent_To_Accounting = 1

      AND
      (
          pay.Is_Sicktime_Accrual = 1
          OR pay.Pay_Type IN ( 'SICK', '91', '432', '328', '004' )
      )

GROUP BY ps.Eor_Employee_Id,
         cl.Client_Id,
		 sr.rule_id,
		 tcg.Timecard_Gross_Id,
		 tcg.Work_Start_Date,
		 tcg.Work_End_Date

		 --ALTER TABLE CapsPay.Pr_Invoice_Group ADD Auto_Invoice_Report_Sent_On DATETIME



--		 UPDATE t 
--SET t.rehire=1
SELECT sr.Rehired_Days,sp.prev_year_sick_time_available,Balance_Carry_Over_Cap,t.*
FROM #tempsickhours t
JOIN CapsPay.Sick_Time_Accrual_Processed_Data sp
ON sp.Client_Id = t.Client_Id
AND sp.Eor_Employee_Id = t.Eor_Employee_Id
AND sp.rule_id = t.Rule_Id
JOIN #test_sick_data ts ON ts.Employee_Accrual_Id=sp.Employee_Accrual_Id
JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id = sp.rule_id AND sr.Is_Deleted=0 AND sr.Is_Active=1
WHERE  sr.Is_Carry_On_Rehire=1 AND 
sr.Rehired_Days < t.Days_Gap AND t.Rule_Id=5
UPDATE t 
SET t.rehire=1
--SELECT sr.Rehired_Days,sp.prev_year_sick_time_available,Balance_Carry_Over_Cap,t.*
FROM #tempsickhours t
JOIN CapsPay.Sick_Time_Accrual_Processed_Data sp
ON sp.Client_Id = t.Client_Id
AND sp.Eor_Employee_Id = t.Eor_Employee_Id
AND sp.rule_id = t.Rule_Id
JOIN #test_sick_data ts ON ts.Employee_Accrual_Id=sp.Employee_Accrual_Id
JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id = sp.rule_id AND sr.Is_Deleted=0 AND sr.Is_Active=1
WHERE sr.Is_Carry_On_Rehire=1 AND 
sr.Rehired_Days < t.Days_Gap --AND t.Rule_Id=5


DROP TABLE IF EXISTS #rehiredate
SELECT Eor_Employee_Id,Client_Id,Rule_Id,MAX(Work_End_Date) AS Work_End_Date
INTO #rehiredate
FROM #tempsickhours
WHERE rehire=1
GROUP BY Eor_Employee_Id,Client_Id,Rule_Id

DROP TABLE IF EXISTS #rehireupdate
SELECT t.Eor_Employee_Id,t.Client_Id,t.Rule_Id,SUM(totalWorkedHours) AS totalWorkedHours,SUM(totalAccruedHours) AS totalAccruedHours,
SUM(totalSickTakenHours) AS totalSickTakenHours,SUM(PYC) AS PYC
INTO #rehireupdate
FROM #tempsickhours t 
JOIN #rehiredate re ON re.Client_Id = t.Client_Id
AND re.Eor_Employee_Id = t.Eor_Employee_Id AND re.Rule_Id = t.Rule_Id
AND re.Work_End_Date <= t.Work_End_Date
GROUP BY 
t.Eor_Employee_Id,t.Client_Id,t.Rule_Id


--SELECT * FROM #rehireupdate ORDER BY Eor_Employee_Id 
--SELECT * FROM #test_sick_data  WHERE Eor_Employee_Id IN (SELECT Eor_Employee_Id FROM #rehireupdate) ORDER BY Eor_Employee_Id
UPDATE t
SET t.PYC =sr.Balance_Carry_Over_Cap
--SELECT sp.prev_year_sick_time_available,Balance_Carry_Over_Cap,t.*
FROM #tempsickhours t
JOIN CapsPay.Sick_Time_Accrual_Processed_Data sp
ON sp.Client_Id = t.Client_Id
AND sp.Eor_Employee_Id = t.Eor_Employee_Id
AND sp.rule_id = t.Rule_Id
JOIN #test_sick_data ts ON ts.Employee_Accrual_Id=sp.Employee_Accrual_Id
JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id = sp.rule_id AND sr.Is_Deleted=0 AND sr.Is_Active=1
WHERE 
T.PYC!=SP.prev_year_sick_time_available 
AND sr.Is_Balance_Carry_Over=1 AND sr.Balance_Carry_Over_Cap>0 AND sr.Balance_Carry_Over_Cap<t.PYC

UPDATE t
SET t.modifiedAccruedHours=sr.Max_Accrual_Per_Year-sp.prev_year_sick_time_available
FROM #tempsickhours t
JOIN CapsPay.Sick_Time_Accrual_Processed_Data sp
ON sp.Client_Id = t.Client_Id
AND sp.Eor_Employee_Id = t.Eor_Employee_Id
AND sp.rule_id = t.Rule_Id
JOIN #test_sick_data ts ON ts.Employee_Accrual_Id=sp.Employee_Accrual_Id
JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id = sp.rule_id AND sr.Is_Deleted=0 AND sr.Is_Active=1
WHERE T.totalAccruedHours!=SP.Total_Sick_Time_Availble
AND sr.Max_Accrual_Per_Year>0 AND sr.Max_Accrual_Per_Year<(sp.Total_Sick_Time_Availble+sp.prev_year_sick_time_available)




--SELECT * FROM #test_sick_data
--UPDATE CapsPay.Sick_Time_Accrual_Processed_Data
--SET prev_year_sick_time_available=71.033333,Total_Sick_Time_Availble=72-71.033333,Total_Worked_Hours=1080.000000
--WHERE Employee_Accrual_Id=2733739

--SELECT sp.*
--FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
--JOIN #test_sick_data t ON sp.Employee_Accrual_Id=t.Employee_Accrual_Id
--WHERE t.Employee_Accrual_Id NOT IN(
SELECT sp.Employee_Accrual_Id,sp.Client_Id,sp.Eor_Employee_Id,sp.rule_id,t.totalWorkedHours,sp.Total_Worked_Hours,t.totalAccruedHours,t.modifiedAccruedHours,sp.Total_Sick_Time_Availble,
t.totalSickTakenHours,sp.Total_Sick_Time_Taken,t.PYC,sp.prev_year_sick_time_available,sr.Max_Accrual_Per_Year,sr.Balance_Carry_Over_Cap,sr.Is_Balance_Carry_Over
FROM #tempsickhours t
JOIN CapsPay.Sick_Time_Accrual_Processed_Data sp
ON sp.Client_Id = t.Client_Id
AND sp.Eor_Employee_Id = t.Eor_Employee_Id
AND sp.rule_id = t.Rule_Id
JOIN #test_sick_data ts ON ts.Employee_Accrual_Id=sp.Employee_Accrual_Id
JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id = sp.rule_id AND sr.Is_Deleted=0 AND sr.Is_Active=1
WHERE (--t.totalWorkedHours!=sp.Total_Worked_Hours or
--t.modifiedAccruedHours!=sp.Total_Sick_Time_Availble
--T.totalAccruedHours!=SP.Total_Sick_Time_Availble
t.PYC!=sp.prev_year_sick_time_available
AND (t.PYC-sp.prev_year_sick_time_available)>0.1)
--ORDER BY t.PYC
--AND sp.Eor_Employee_Id=800710
AND NOT EXISTS(SELECT 1
FROM CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw
WHERE sw.Eor_Employee_Id=sp.Eor_Employee_Id
AND sw.Client_Id=sp.Client_Id
AND sw.rule_id=sp.Rule_Id
AND sw.Last_Run_Date='01/05/2023')
AND NOT EXISTS(SELECT 1
FROM CapsPay.Sick_Time_Accrual_Processed_History_Data sw2
WHERE sw2.Eor_Employee_Id=sp.Eor_Employee_Id
AND sw2.Client_Id=sp.Client_Id
AND sw2.rule_id=sp.Rule_Id
AND sw2.Last_Run_Date='05/12/2023')
AND NOT EXISTS(SELECT 1
FROM CapsPay.Sick_Time_Accrual_Processed_Data isp
WHERE YEAR(isp.Last_Paid_Date)<YEAR(GETDATE())
AND  YEAR(isp.Last_Worked_Date)<YEAR(GETDATE())
AND isp.Total_Worked_Hours!=0
AND isp.is_deleted=0
AND isp.Eor_Employee_Id=sp.Eor_Employee_Id
AND isp.Client_Id=sp.Client_Id
AND isp.rule_id=sp.rule_id)


--UPDATE sp SET sp.Total_Sick_Time_Taken=0
--FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
--WHERE sp.Employee_Accrual_Id IN (2771864,2803647)