INSERT INTO CapsPay.Sick_Time_Data
SELECT DISTINCT Cl.Client_Id,
       ps.Eor_Employee_Id,
       tch.Timecard_Header_Id,
       tch.Timecard_Header_Adjusted_From_Id,
	   tcg.Timecard_Gross_Id,
       siczip.sick_rule_id,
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
       tch.Is_Sick_Time_Accrual,
       tcg.Work_State,
       projloc.Zip,
	   ISNULL(tcha.Is_Negative_Adjustment,0) AS Is_Negative_Adjustment,
	   DATEDIFF(DAY,tcg.Work_End_Date,ISNULL(LEAD(tcg.Work_Start_Date)OVER(PARTITION BY Cl.Client_Id,ps.Eor_Employee_Id ORDER BY tcg.Timecard_Gross_Id),tcg.Work_End_Date)) AS Days_Gap,
	   NULL AS Day_Work_Start,
       0 AS Is_Expired,
	   ps.Pay_Date,
       ps.Pay_Year,
       GETDATE() AS Last_Run_Date,
	   0 AS Is_deleted
FROM CapsPay.Pa_Batch AS pb
    JOIN CapsPay.Tc_Timecard_Header tch
        ON pb.Batch_Id = tch.Batch_Id
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
    JOIN CapsPay.Cl_Project proj
        ON proj.Project_Id = pb.Project_Id
    JOIN CapsPay.Cl_Client AS Cl
        ON Cl.Client_Id = proj.Client_Id
    JOIN CapsPay.Cl_Project_Location projloc
        ON projloc.Project_Location_Id = tcg.Project_Location_Id
    JOIN CapsPay.Ps_Pay_Sheet AS ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
    LEFT JOIN CapsPay.Sick_Time_City_Zip_Code_Mapping AS siczip
        ON siczip.State = projloc.State
           AND projloc.Zip IN ( siczip.zip_from, siczip.zip_to )
           AND tcg.Work_Start_Date >= siczip.effective_date
    JOIN CapsPay.Pr_Invoice_Group AS invg
        ON invg.Invoice_Group_Id = ps.Invoice_Group_Id
	LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id AND tcha.Is_Deleted=0
WHERE invg.Is_Sent_To_Accounting = 1
      AND Cl.Is_Sick_Time_Accrual = 1
      AND ps.Pay_Date >= '2022-01-01';

DECLARE @generalsickruleid INT;

SELECT @generalsickruleid=Rule_Id
FROM CapsPay.Sick_Time_Accrual_Rule
WHERE Rule_Name='GENERAL SICK TIME' AND Is_Deleted=0 AND Is_Active=1

DROP TABLE IF EXISTS #tmprehiredgrossline;
SELECT sp.Client_Id,sp.Eor_Employee_Id,MAX(sp.Timecard_Gross_Id) AS Timecard_Gross_Id
INTO #tmprehiredgrossline
FROM CapsPay.Sick_Time_Data sp
JOIN CapsPay.Sick_Time_Accrual_Rule sr ON 1=1 AND sr.Rule_Id=@generalsickruleid
WHERE sp.Days_Gap>sr.Rehired_Days
GROUP BY sp.Client_Id,sp.Eor_Employee_Id

UPDATE sp SET sp.is_expired=1
FROM CapsPay.Sick_Time_Data sp
JOIN #tmprehiredgrossline rcg ON rcg.Client_Id = sp.Client_Id
AND rcg.Eor_Employee_Id = sp.Eor_Employee_Id
AND rcg.Timecard_Gross_Id >= sp.Timecard_Gross_Id;

DROP TABLE IF EXISTS #Dayworkstart
SELECT 
sp.Client_Id,
sp.Eor_Employee_Id,
MIN(sp.Work_Start_Date) AS Day_Work_start
INTO #Dayworkstart 
FROM CapsPay.Pa_Batch AS pb
    JOIN CapsPay.Tc_Timecard_Header tch
        ON pb.Batch_Id = tch.Batch_Id
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
    JOIN CapsPay.Cl_Project proj
        ON proj.Project_Id = pb.Project_Id
    JOIN CapsPay.Cl_Client AS Cl
        ON Cl.Client_Id = proj.Client_Id
    JOIN CapsPay.Cl_Project_Location projloc
        ON projloc.Project_Location_Id = tcg.Project_Location_Id
    JOIN CapsPay.Ps_Pay_Sheet AS ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
    LEFT JOIN CapsPay.Sick_Time_City_Zip_Code_Mapping AS siczip
        ON siczip.State = projloc.State
           AND projloc.Zip IN ( siczip.zip_from, siczip.zip_to )
           AND tcg.Work_Start_Date >= siczip.effective_date
    JOIN CapsPay.Pr_Invoice_Group AS invg
        ON invg.Invoice_Group_Id = ps.Invoice_Group_Id
	LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id AND tcha.Is_Deleted=0
	JOIN CapsPay.Sick_Time_Data sp ON sp.Client_Id = cl.Client_Id AND sp.Eor_Employee_Id = ps.Eor_Employee_Id 
	WHERE sp.is_expired=0 AND
	tcg.Timecard_Gross_Id >=sp.Timecard_Gross_Id
	GROUP BY sp.Client_Id,sp.Eor_Employee_Id


	UPDATE sp SET
    sp.Day_work_start=dws.Day_Work_start
	FROM CapsPay.Sick_Time_Data sp
	JOIN #Dayworkstart dws ON dws.Client_Id = sp.Client_Id
	AND dws.Eor_Employee_Id=sp.Eor_Employee_Id
	WHERE sp.Day_work_start IS null
