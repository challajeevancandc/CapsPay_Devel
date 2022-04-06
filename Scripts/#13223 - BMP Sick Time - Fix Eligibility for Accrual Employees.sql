SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

DROP TABLE IF EXISTS #bmpsickdata;
SELECT sickpool.Pool_Name,empm.First_Name,empm.Last_Name,RIGHT(empm.SSN,4) AS last4SSN,sp.Eor_Employee_Id,sp.Total_Worked_Hours AS Current_Year_Worked_Hours,
sp.Total_Sick_Time_Availble AS Current_Year_Sick_Accrued,
sp.Total_Sick_Time_Taken AS Current_Year_Sick_Taken,
sp.prev_year_sick_time_available AS PYC,
sp.Last_Worked_Date,
sp.Last_Paid_Date,
sp.Is_Eligible,
0 AS Revised_Eligibility,
0 AS Worked_Days,
CONVERT(DECIMAL(18,2),0) AS Worked_Hours
INTO #bmpsickdata
FROM CapsPay.Pool_Sick_Time_Accrual_Processed_Data sp
JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = sp.Eor_Employee_Id AND emp.Is_Deleted=0
JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id AND empm.Is_Deleted=0
JOIN CapsPay.Cl_Client_Sick_Time_Pool sickpool ON sickpool.Client_Sick_Time_Pool_Id = sp.Client_Sick_Time_Pool_Id AND sickpool.Is_Deleted=0
WHERE sp.is_deleted=0 AND sp.Client_Sick_Time_Pool_Id=5 AND sp.rule_id=1
AND sp.Eor_Employee_Id NOT IN (1579011,
1631828,
1678822,
1623662,
1464438,
1526612,
1754379,
1704201,
1492465,
1492663,
1492480,
1492463,
1492737,
1492426,
1492750,
1727751,
1492915,
1492427,
1492870,
1763454,
1829306,
1492501,
1492994,
1508126,
1608673,
1806929,
1492356,
1492691,
1492608,
1492914,
1492819,
1492728,
1492987,
1631284,
1830598,
1492981,
1817906,
1518465,
1537928,
1496153,
1851145,
1525571,
1492588,
1812372,
1746463,
1492872,
1618087,
1492365,
1505966,
1492603,
1633351,
1493026,
1492680)
--AND sp.Eor_Employee_Id=1492610

DROP TABLE IF EXISTS #grossdetails;
SELECT tcg.Timecard_Gross_Id
,ps.Eor_Employee_Id,tcg.Sick_Time_Hours,tcg.Work_Start_Date,tcg.Work_End_Date,
LAG(tcg.Work_End_Date) OVER(PARTITION BY ps.Eor_Employee_Id ORDER BY tcg.Timecard_Gross_Id) AS Prev_Work_End_Date,
DATEDIFF(DAY,LAG(tcg.Work_End_Date) OVER(PARTITION BY ps.Eor_Employee_Id ORDER BY tcg.Timecard_Gross_Id),tcg.Work_Start_Date) AS Days_Gap,
0 AS is_deleted
INTO #grossdetails
FROM #bmpsickdata sp
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Eor_Employee_Id = sp.Eor_Employee_Id AND ps.Is_Deleted=0
JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0
JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id AND tcg.Is_Deleted=0
JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id AND pb.Is_Deleted=0
JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id AND proj.Is_Deleted=0
JOIN CapsPay.Cl_Client cl ON cl.Client_Sick_Time_Pool_Id=5
AND cl.Client_Id = proj.Client_Id AND cl.Is_Deleted=0
JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted=0
JOIN CapsPay.Cl_Project_Location projloc ON projloc.Project_Location_Id = tcg.Project_Location_Id AND projloc.Is_Deleted=0
LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id AND tcha.Is_Deleted=0
JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.State=tcg.Work_State AND sr.Is_Deleted=0 AND sr.Is_Active=1
WHERE tcg.Work_State='CA' AND ig.Is_Sent_To_Accounting=1 AND ISNULL(tcha.Is_Negative_Adjustment,0)=0
AND ig.Pay_Date<='04/03/2022' AND tcg.Work_Start_Date>=sr.Effective_Date
AND sr.Rule_Id=1

UPDATE tcg SET tcg.is_deleted=1
FROM #grossdetails tcg
JOIN (
SELECT Eor_Employee_Id,MAX(Timecard_Gross_Id) AS Timecard_Gross_Id
FROM #grossdetails
WHERE Days_Gap>=365
GROUP BY Eor_Employee_Id) AS a ON a.Eor_Employee_Id = tcg.Eor_Employee_Id
AND tcg.Timecard_Gross_Id<=a.Timecard_Gross_Id

DROP TABLE IF EXISTS #empdays;
SELECT d.*,DATEDIFF(DAY,d.Work_Start_Date,d.Work_End_Date)+1 AS daysCount
INTO #empdays
FROM (
SELECT DISTINCT Eor_Employee_Id,Work_Start_Date,Work_End_Date
FROM #grossdetails
WHERE is_deleted=0) AS d

DROP TABLE IF EXISTS #emphours;
SELECT Eor_Employee_Id,SUM(Sick_Time_Hours) AS Sick_Time_Hours
INTO #emphours
FROM #grossdetails
WHERE is_deleted=0
GROUP BY Eor_Employee_Id

UPDATE bmp SET bmp.Worked_Days=ds.daysCount
--SELECT ds.daysCount,bmp.*
FROM #bmpsickdata bmp
JOIN (SELECT Eor_Employee_Id,SUM(daysCount) AS daysCount
FROM #empdays
GROUP BY Eor_Employee_Id) ds ON ds.Eor_Employee_Id = bmp.Eor_Employee_Id

UPDATE bmp SET bmp.Worked_Hours=ds.Sick_Time_Hours
--SELECT ds.daysCount,bmp.*
FROM #bmpsickdata bmp
JOIN #emphours ds ON ds.Eor_Employee_Id = bmp.Eor_Employee_Id

UPDATE bmp SET bmp.Revised_Eligibility=1
FROM #bmpsickdata bmp
WHERE bmp.Worked_Hours>=30 AND Worked_Days>=90


DROP TABLE IF EXISTS #emplwd;
SELECT d.Eor_Employee_Id,MAX(d.Work_End_Date) AS Last_Work_End_Date
INTO #emplwd
FROM (
SELECT DISTINCT gd.Eor_Employee_Id,Work_Start_Date,Work_End_Date
FROM #grossdetails gd
JOIN #bmpsickdata bmp ON bmp.Eor_Employee_Id = gd.Eor_Employee_Id
WHERE gd.is_deleted=0 AND bmp.Is_Eligible=1) AS d
GROUP BY d.Eor_Employee_Id

UPDATE bmp SET bmp.Revised_Eligibility=0
FROM #bmpsickdata bmp
JOIN #emplwd lwd ON lwd.Eor_Employee_Id = bmp.Eor_Employee_Id
WHERE DATEDIFF(DAY,lwd.Last_Work_End_Date,GETDATE())>365
AND bmp.Revised_Eligibility=1


--SELECT bmp.*
----UPDATE bmp SET bmp.Revised_Eligibility=0
--FROM #bmpsickdata bmp
--JOIN #emplwd lwd ON lwd.Eor_Employee_Id = bmp.Eor_Employee_Id
--WHERE  bmp.Revised_Eligibility=1
--and ((bmp.Current_Year_Sick_Accrued+bmp.PYC)-bmp.Current_Year_Sick_Taken)=0
--and bmp.Current_Year_Worked_Hours=0
--AND bmp.Eor_Employee_Id=1835605

UPDATE sp SET sp.Is_Eligible=bmp.Revised_Eligibility,sp.Last_Run_Date= CONVERT(DATE,GETDATE())
FROM #bmpsickdata bmp
JOIN capspay.Pool_Sick_Time_Accrual_Processed_Data sp ON sp.Eor_Employee_Id = bmp.Eor_Employee_Id AND sp.is_deleted=0
WHERE sp.Client_Sick_Time_Pool_Id=5 AND sp.rule_id=1

INSERT INTO CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data
    (
        Client_Sick_Time_Pool_Id,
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
        First_Worked_Date
    )

SELECT  Client_Sick_Time_Pool_Id,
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
        First_Worked_Date
FROM CapsPay.Pool_Sick_Time_Accrual_Processed_Data sp
WHERE Client_Sick_Time_Pool_Id=5 AND rule_id=1 AND Last_Run_Date=CONVERT(DATE,GETDATE())

--SELECT * FROM #grossdetails WHERE Eor_Employee_Id=1663761 AND is_deleted=0


--SELECT * FROM #emplwd WHERE Eor_Employee_Id=1663761



--SELECT ps.First_Name,ps.Last_Name,RIGHT(ps.Ssn,4) AS last4SSN,ps.Eor_Employee_Id,MIN(tcg.Work_Start_Date) AS First_Work_Start_Date
--FROM #bmpsickdata sp
--JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Eor_Employee_Id = sp.Eor_Employee_Id AND ps.Is_Deleted=0
--JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0
--JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id AND tcg.Is_Deleted=0
--JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id AND pb.Is_Deleted=0
--JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id AND proj.Is_Deleted=0
--JOIN CapsPay.Cl_Client cl ON cl.Client_Sick_Time_Pool_Id=5
--AND cl.Client_Id = proj.Client_Id AND cl.Is_Deleted=0
--JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted=0
--JOIN CapsPay.Cl_Project_Location projloc ON projloc.Project_Location_Id = tcg.Project_Location_Id AND projloc.Is_Deleted=0
--LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id AND tcha.Is_Deleted=0
--JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.State=tcg.Work_State AND sr.Is_Deleted=0 AND sr.Is_Active=1
--WHERE tcg.Work_State='CA' AND ig.Is_Sent_To_Accounting=1 AND ISNULL(tcha.Is_Negative_Adjustment,0)=0
--AND ig.Pay_Date<='03/27/2022' --AND tcg.Work_Start_Date>='01/01/2022' 
--AND sr.Rule_Id=1
--GROUP BY ps.First_Name,ps.Last_Name,RIGHT(ps.Ssn,4),ps.Eor_Employee_Id