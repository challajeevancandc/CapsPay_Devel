SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

DROP TABLE IF EXISTS #test_sick_data;
SELECT DISTINCT sp.*
INTO #test_sick_data
FROM CapsPay.Sick_Time_Accrual_Processed_Data sp

WHERE sp.Eor_Employee_Id=1918306
--WHERE sp.Client_Id IN (5991) 
--AND  sp.Eor_Employee_Id=1041021
--AND sp.rule_id=8
--WHERE sp.Eor_Employee_Id  IN (1818866,1337433,1907089,1861062,1459094,1869141,1835150,1459094,1802706
--,1893455,1866728,1858297,1672655,1483754,1041021,635288,1793636,1672655,1652798,1487726,841145,1233536,607567,1002502,1429677,1041021,1251880)
--AND sp.Client_Id NOT IN (12551)

DROP TABLE IF EXISTS #tempsickhourdetails
SELECT ROW_NUMBER()OVER(PARTITION BY ps.pay_date,cl.Client_Id,ps.Eor_Employee_Id,sr.Rule_Id ORDER BY tcg.Work_End_Date) AS rowNum,
ps.Eor_Employee_Id,
       cl.Client_Id,
	   sr.rule_id,
	   tcg.Timecard_Gross_Id,
ISNULL(LAG(tcg.Work_End_Date) OVER (PARTITION BY cl.Client_Id,
                                                                                ps.Eor_Employee_Id,sr.Rule_Id,ps.Pay_Date
                                                                   ORDER BY tcg.work_end_date
                                                                  ),
                                   tcg.Work_Start_Date
                               ) AS Previous_Work_End_Date,
	   tcg.Work_Start_Date,
	   tcg.Work_End_Date,
	                  DATEDIFF(
                       DAY,
                      
                       ISNULL(   LAG(tcg.Work_End_Date) OVER (PARTITION BY cl.Client_Id,
                                                                                ps.Eor_Employee_Id,sr.Rule_Id
                                                                   ORDER BY tcg.Work_End_Date
                                                                  ),
                                   tcg.Work_Start_Date
                               ),
									    tcg.Work_Start_Date
                   ) AS Days_Gap,
				   CONVERT(DECIMAL(18,6),CASE WHEN YEAR(tcg.Work_Start_Date)=YEAR(GETDATE()) AND pay.Is_Sicktime_Accrual=1  THEN tcg.Sick_Time_Hours ELSE 0 END) AS totalWorkedHours,
				   CONVERT(DECIMAL(18,6),CASE WHEN YEAR(tcg.Work_Start_Date)=YEAR(GETDATE()) AND pay.Is_Sicktime_Accrual=1 THEN IIF((tcg.Sick_Time_Hours*sr.Accrual_Rate)=0,0,(tcg.Sick_Time_Hours*sr.Accrual_Rate))/sr.Accrual_Min_Hours ELSE 0 END) AS totalAccruedHours,
				   CONVERT(DECIMAL(18,6),CASE WHEN YEAR(tcg.Work_Start_Date)=YEAR(GETDATE()) AND ISNULL(pay.Is_Sicktime_Accrual,0)=0 THEN tcg.Sick_Time_Hours ELSE 0 END) AS totalSickTakenHours,
				   --(CASE WHEN YEAR(tcg.Work_Start_Date)<YEAR(GETDATE()) AND pay.Is_Sicktime_Accrual=1  THEN IIF((tcg.Sick_Time_Hours*sr.Accrual_Rate)=0,0,(tcg.Sick_Time_Hours*sr.Accrual_Rate))/sr.Accrual_Min_Hours ELSE 0 END)-
				   --(CASE WHEN YEAR(tcg.Work_Start_Date)<YEAR(GETDATE()) AND ISNULL(pay.Is_Sicktime_Accrual,0)=0 THEN tcg.Sick_Time_Hours ELSE 0 END) AS PYC,
				   CONVERT(DECIMAL(18,6),CASE WHEN YEAR(tcg.Work_Start_Date)<YEAR(GETDATE()) AND pay.Is_Sicktime_Accrual=1  THEN tcg.Sick_Time_Hours ELSE 0 END) AS totalPrevWorkedHours,
				   CONVERT(DECIMAL(18,6),CASE WHEN YEAR(tcg.Work_Start_Date)<YEAR(GETDATE()) AND pay.Is_Sicktime_Accrual=1 THEN IIF((tcg.Sick_Time_Hours*sr.Accrual_Rate)=0,0,(tcg.Sick_Time_Hours*sr.Accrual_Rate))/sr.Accrual_Min_Hours ELSE 0 END) AS totalPrevAccruedHours,
				   CONVERT(DECIMAL(18,6),CASE WHEN YEAR(tcg.Work_Start_Date)<YEAR(GETDATE()) AND ISNULL(pay.Is_Sicktime_Accrual,0)=0 THEN tcg.Sick_Time_Hours ELSE 0 END) AS totalPrevSickTakenHours,
				   CONVERT(DECIMAL(18,6),0) AS PYC,
       CONVERT(DECIMAL(18,6),0) AS modifiedAccruedHours,
	   tcg.G_Hours AS workedhours,
	   0 AS rehire,
	   CONVERT(DATE,NULL) AS rehireDate,
	   CONVERT(BIT,0) AS isDeleted,
	   IIF( YEAR(tcg.Work_Start_Date)<YEAR(GETDATE()),0,1) AS isCurrentYear
	   INTO #tempsickhourdetails	   
	   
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
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
           AND ig.Is_Deleted = 0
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
	LEFT JOIN CapsPay.Client_Sick_Time_Accrual_Rule csr ON csr.Client_Id = cl.Client_Id
	AND csr.Sick_Time_Rule_Id = sr.Rule_Id AND csr.Is_Deleted=0 AND csr.Is_Active=1
	LEFT JOIN CapsPay.Client_Employee_Sick_Time_Accrual cesr ON cesr.Client_Id = cl.Client_Id
	AND cesr.Sick_Time_Rule_Id = sr.Rule_Id AND cesr.Is_Deleted=0 AND cesr.Is_Apply_Sick_Time=1
	JOIN CapsPay.Sick_Time_City_Zip_Code_Mapping zip
        ON zip.State = tcg.Work_State
           AND projloc.Zip
           BETWEEN zip.zip_from AND zip.zip_to
		   AND zip.is_deleted=0
		   AND tcg.Work_Start_Date>=zip.effective_date
		   AND tcg.Work_End_Date>=zip.effective_date
		   AND sr.Rule_Id=zip.sick_rule_id           
WHERE cl.Client_Sick_Time_Pool_Id IS NULL 
AND csr.Client_Sick_Time_Accrual_Rule_Id IS NULL
AND cesr.Client_Employee_Sick_Time_Accrual_Id IS NULL
AND tch.Is_Sick_Time_Processed=1
      AND ig.Is_Sent_To_Accounting = 1
	 AND
      (
          pay.Is_Sicktime_Accrual = 1
          OR pay.Pay_Type IN ( 'SICK', '91', '432', '328', '004' )
      )
	  AND (zip.Sick_Time_City_Zip_Code_Mapping_Id IS NULL OR ISNULL(sr.City,'')=zip.City)
	  AND sr.Rule_Id!=45

INSERT INTO #tempsickhourdetails
SELECT ROW_NUMBER()OVER(PARTITION BY ps.pay_date,cl.Client_Id,ps.Eor_Employee_Id,sr.Rule_Id ORDER BY tcg.Work_End_Date) AS rowNum,
ps.Eor_Employee_Id,
       cl.Client_Id,
	   sr.rule_id,
	   tcg.Timecard_Gross_Id,
ISNULL(LAG(tcg.Work_End_Date) OVER (PARTITION BY cl.Client_Id,
                                                                                ps.Eor_Employee_Id,sr.Rule_Id,ps.Pay_Date
                                                                   ORDER BY tcg.work_end_date
                                                                  ),
                                   tcg.Work_Start_Date
                               ) AS Previous_Work_End_Date,
	   tcg.Work_Start_Date,
	   tcg.Work_End_Date,
	                  DATEDIFF(
                       DAY,
                      
                       ISNULL(   LAG(tcg.Work_End_Date) OVER (PARTITION BY cl.Client_Id,
                                                                                ps.Eor_Employee_Id,sr.Rule_Id
                                                                   ORDER BY tcg.Work_End_Date
                                                                  ),
                                   tcg.Work_Start_Date
                               ),
									    tcg.Work_Start_Date
                   ) AS Days_Gap,
				   CONVERT(DECIMAL(18,6),CASE WHEN YEAR(tcg.Work_Start_Date)=YEAR(GETDATE()) AND pay.Is_Sicktime_Accrual=1  THEN tcg.Sick_Time_Hours ELSE 0 END) AS totalWorkedHours,
				   CONVERT(DECIMAL(18,6),CASE WHEN YEAR(tcg.Work_Start_Date)=YEAR(GETDATE()) AND pay.Is_Sicktime_Accrual=1 THEN IIF((tcg.Sick_Time_Hours*sr.Accrual_Rate)=0,0,(tcg.Sick_Time_Hours*sr.Accrual_Rate))/sr.Accrual_Min_Hours ELSE 0 END) AS totalAccruedHours,
				   CONVERT(DECIMAL(18,6),CASE WHEN YEAR(tcg.Work_Start_Date)=YEAR(GETDATE()) AND ISNULL(pay.Is_Sicktime_Accrual,0)=0 THEN tcg.Sick_Time_Hours ELSE 0 END) AS totalSickTakenHours,
				   --(CASE WHEN YEAR(tcg.Work_Start_Date)<YEAR(GETDATE()) AND pay.Is_Sicktime_Accrual=1  THEN IIF((tcg.Sick_Time_Hours*sr.Accrual_Rate)=0,0,(tcg.Sick_Time_Hours*sr.Accrual_Rate))/sr.Accrual_Min_Hours ELSE 0 END)-
				   --(CASE WHEN YEAR(tcg.Work_Start_Date)<YEAR(GETDATE()) AND ISNULL(pay.Is_Sicktime_Accrual,0)=0 THEN tcg.Sick_Time_Hours ELSE 0 END) AS PYC,
				   CONVERT(DECIMAL(18,6),CASE WHEN YEAR(tcg.Work_Start_Date)<YEAR(GETDATE()) AND pay.Is_Sicktime_Accrual=1  THEN tcg.Sick_Time_Hours ELSE 0 END) AS totalPrevWorkedHours,
				   CONVERT(DECIMAL(18,6),CASE WHEN YEAR(tcg.Work_Start_Date)<YEAR(GETDATE()) AND pay.Is_Sicktime_Accrual=1 THEN IIF((tcg.Sick_Time_Hours*sr.Accrual_Rate)=0,0,(tcg.Sick_Time_Hours*sr.Accrual_Rate))/sr.Accrual_Min_Hours ELSE 0 END) AS totalPrevAccruedHours,
				   CONVERT(DECIMAL(18,6),CASE WHEN YEAR(tcg.Work_Start_Date)<YEAR(GETDATE()) AND ISNULL(pay.Is_Sicktime_Accrual,0)=0 THEN tcg.Sick_Time_Hours ELSE 0 END) AS totalPrevSickTakenHours,
				   CONVERT(DECIMAL(18,6),0) AS PYC,
       CONVERT(DECIMAL(18,6),0) AS modifiedAccruedHours,
	   tcg.G_Hours AS workedhours,
	   0 AS rehire,
	   CONVERT(DATE,NULL) AS rehireDate,
	   CONVERT(BIT,0) AS isDeleted,
	   IIF( YEAR(tcg.Work_Start_Date)<YEAR(GETDATE()),0,1) AS isCurrentYear
	   	   
	   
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
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
           AND ig.Is_Deleted = 0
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
WHERE cl.Client_Sick_Time_Pool_Id IS NULL 
AND tch.Is_Sick_Time_Processed=1
      AND ig.Is_Sent_To_Accounting = 1
	 AND
      (
          pay.Is_Sicktime_Accrual = 1
          OR pay.Pay_Type IN ( 'SICK', '91', '432', '328', '004' )
      )
	  AND ISNULL(sr.City,'')=''
	  AND sr.Rule_Id!=45



UPDATE t SET t.rehireDate=Work_Start_Date,t.rehire=1
FROM #tempsickhourdetails t
JOIN CapsPay.Sick_Time_Accrual_Rule sr
ON sr.Rule_Id = t.Rule_Id
AND sr.Is_Carry_On_Rehire=1 AND sr.Rehired_Days>0
AND Days_Gap>sr.Rehired_Days





DROP TABLE IF EXISTS #rehiredate
SELECT t.Client_Id,t.Eor_Employee_Id,t.Rule_Id,MAX(t.rehireDate) AS rehireDate
INTO #rehiredate
FROM #tempsickhourdetails t
WHERE t.rehire=1
GROUP BY t.Client_Id,t.Eor_Employee_Id,t.Rule_Id

UPDATE t SET t.isDeleted=1
FROM #tempsickhourdetails t
JOIN #rehiredate r ON r.Client_Id = t.Client_Id AND r.Eor_Employee_Id = t.Eor_Employee_Id
AND r.Rule_Id = t.Rule_Id
AND t.Work_End_Date<r.rehireDate

DROP TABLE IF EXISTS #rehiredList2
SELECT t.Client_Id,t.Eor_Employee_Id,t.Rule_Id,MAX(t.Work_End_Date) AS lastWorkedDate
INTO #rehiredList2
FROM #tempsickhourdetails t
JOIN CapsPay.Sick_Time_Accrual_Rule sr
ON sr.Rule_Id = t.Rule_Id
WHERE t.isDeleted=0
GROUP BY t.Client_Id,t.Eor_Employee_Id,t.Rule_Id
HAVING DATEDIFF(DAY,MAX(t.Work_End_Date),CONVERT(DATE,concat('01/03/',YEAR(GETDATE()))))>MAX(sr.Rehired_Days)

UPDATE t SET t.rehireDate=lastWorkedDate,t.rehire=1
FROM #tempsickhourdetails t
JOIN #rehiredList2 r
ON r.Rule_Id = t.Rule_Id AND r.Eor_Employee_Id = t.Eor_Employee_Id AND r.Client_Id = t.Client_Id

DROP TABLE IF EXISTS #rehiredate2
SELECT t.Client_Id,t.Eor_Employee_Id,t.Rule_Id,MAX(t.rehireDate) AS rehireDate
INTO #rehiredate2
FROM #tempsickhourdetails t
WHERE t.rehire=1 AND t.isDeleted=0
GROUP BY t.Client_Id,t.Eor_Employee_Id,t.Rule_Id

UPDATE t SET t.isDeleted=1
FROM #tempsickhourdetails t
JOIN #rehiredate2 r ON r.Client_Id = t.Client_Id AND r.Eor_Employee_Id = t.Eor_Employee_Id
AND r.Rule_Id = t.Rule_Id
AND t.Work_End_Date<=r.rehireDate
AND t.isDeleted=0

DROP TABLE IF EXISTS #tempsickhours
SELECT t.Eor_Employee_Id,
       t.Client_Id,
	   t.rule_id,	  
       CONVERT(DECIMAL(18,6),SUM(t.totalWorkedHours)) AS totalWorkedHours,
	   CONVERT(DECIMAL(18,6),SUM(t.totalAccruedHours)) AS totalAccruedHours,
	   CONVERT(DECIMAL(18,6),SUM(t.totalSickTakenHours)) AS totalSickTakenHours,
	   CONVERT(DECIMAL(18,6),SUM(t.totalPrevAccruedHours-t.totalPrevSickTakenHours)) AS PYC,
       CONVERT(DECIMAL(18,6),0) AS modifiedAccruedHours,
	   SUM(t.workedhours) AS workedhours
	   INTO #tempsickhours
FROM #tempsickhourdetails t
WHERE t.isDeleted=0

GROUP BY t.Eor_Employee_Id,
       t.Client_Id,
	   t.rule_id
	   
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

--SELECT * FROM #tempsickhourdetails WHERE Eor_Employee_Id=1866949 AND totalSickTakenHours>0
--SELECT * FROM #tempsickhours WHERE Eor_Employee_Id=1866949
--SELECT * FROM #test_sick_data

--SELECT * FROM #test_sick_data
--UPDATE CapsPay.Sick_Time_Accrual_Processed_Data
--SET prev_year_sick_time_available=71.033333,Total_Sick_Time_Availble=72-71.033333,Total_Worked_Hours=1080.000000
--WHERE Employee_Accrual_Id=2733739

--SELECT sp.*
--FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
--JOIN #test_sick_data t ON sp.Employee_Accrual_Id=t.Employee_Accrual_Id
--WHERE t.Employee_Accrual_Id NOT IN(


--UPDATE sp
--SET sp.Total_Sick_Time_Taken=t.totalSickTakenHours,sp.Last_Run_Date=GETDATE()
--SET sp.Total_Worked_Hours=t.totalWorkedHours,sp.Total_Sick_Time_Availble=t.totalAccruedHours,sp.prev_year_sick_time_available=t.PYC,sp.Last_Run_Date=GETDATE()
SELECT t.totalAccruedHours-sp.Total_Sick_Time_Availble,sp.Employee_Accrual_Id,sp.Client_Id,sp.Eor_Employee_Id,sp.rule_id,t.totalWorkedHours,sp.Total_Worked_Hours,t.totalAccruedHours,t.modifiedAccruedHours,sp.Total_Sick_Time_Availble,
t.totalSickTakenHours,
sp.Total_Sick_Time_Taken,t.PYC,sp.prev_year_sick_time_available,sr.Max_Accrual_Per_Year,sr.Balance_Carry_Over_Cap,sr.Is_Balance_Carry_Over,sp.Rehire_Date
FROM #tempsickhours t
JOIN CapsPay.Sick_Time_Accrual_Processed_Data sp
ON sp.Client_Id = t.Client_Id
AND sp.Eor_Employee_Id = t.Eor_Employee_Id
AND sp.rule_id = t.Rule_Id
JOIN #test_sick_data ts ON ts.Employee_Accrual_Id=sp.Employee_Accrual_Id
JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id = sp.rule_id AND sr.Is_Deleted=0 AND sr.Is_Active=1
--WHERE sp.Eor_Employee_Id=1868110
WHERE --sp.Client_Id IN (15281,13099) AND
((t.PYC!=sp.prev_year_sick_time_available
AND (t.PYC-sp.prev_year_sick_time_available)>0.1) or
(t.totalAccruedHours!=sp.Total_Sick_Time_Availble AND (t.totalAccruedHours-sp.Total_Sick_Time_Availble)>0.1) or

T.totalWorkedHours!=SP.Total_Worked_Hours)
--t.totalSickTakenHours!=sp.Total_Sick_Time_Taken



--(((t.totalAccruedHours!=sp.Total_Sick_Time_Availble or
--t.modifiedAccruedHours!=sp.Total_Sick_Time_Availble) AND (t.totalAccruedHours-sp.Total_Sick_Time_Availble)>0.1) or
--T.totalWorkedHours!=SP.Total_Worked_Hours or
--(t.PYC!=sp.prev_year_sick_time_available
--AND (t.PYC-sp.prev_year_sick_time_available)>0.1))
----AND sp.Eor_Employee_Id=1868110
----ORDER BY t.PYC
----AND sp.Eor_Employee_Id=800710
--AND NOT EXISTS(SELECT 1
--FROM CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sw
--WHERE sw.Eor_Employee_Id=sp.Eor_Employee_Id
--AND sw.Client_Id=sp.Client_Id
--AND sw.rule_id=sp.Rule_Id
--AND sw.Last_Run_Date='01/05/2023')
--AND NOT EXISTS(SELECT 1
--FROM CapsPay.Sick_Time_Accrual_Processed_History_Data sw2
--WHERE sw2.Eor_Employee_Id=sp.Eor_Employee_Id
--AND sw2.Client_Id=sp.Client_Id
--AND sw2.rule_id=sp.Rule_Id
--AND sw2.Last_Run_Date='05/12/2023')
--AND NOT EXISTS(SELECT 1
--FROM CapsPay.Sick_Time_Accrual_Processed_Data isp
--WHERE YEAR(isp.Last_Paid_Date)<YEAR(GETDATE())
--AND  YEAR(isp.Last_Worked_Date)<YEAR(GETDATE())
--AND isp.Total_Worked_Hours!=0
--AND isp.is_deleted=0
--AND isp.Eor_Employee_Id=sp.Eor_Employee_Id
--AND isp.Client_Id=sp.Client_Id
--AND isp.rule_id=sp.rule_id)


--UPDATE sp SET sp.Total_Sick_Time_Taken=0
--FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
--WHERE sp.Employee_Accrual_Id IN (2771864,2803647)
