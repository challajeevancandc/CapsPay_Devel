
DECLARE @eoremployeeid int=1928883,
@clientid INT = 13099,
@ruleid INT=9


SELECT ps.Eor_Employee_Id,
    --   cl.Am_Customer_Num,
       cl.Client_Id,
	   sr.rule_id,
	   pay.Is_Sicktime_Accrual,
	   CASE WHEN pay.Pay_Type  IN ( 'SICK', '91', '432', '328', '004' ) THEN 1 ELSE 0 END AS sicktaken,
	   tcg.Work_Start_Date,
	   tcg.Work_End_Date,
	   ps.Pay_Date,
	   ing.Pay_Date,
	   tcg.Work_State,
	   zip.City,
	   CONVERT(DECIMAL(18,6),SUM(CASE WHEN YEAR(tcg.Work_Start_Date)=YEAR(GETDATE()) THEN tcg.Sick_Time_Hours ELSE 0 END)) AS totalWorkedHours,
	   SUM(tcg.G_Hours),
	   SUM(tcg.Sick_Time_Hours)

FROM CapsPay.Ps_Pay_Sheet ps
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
	JOIN CapsPay.Sick_Time_City_Zip_Code_Mapping zip
        ON zip.State = tcg.Work_State
           AND projloc.Zip
           BETWEEN zip.zip_from AND zip.zip_to
		   AND zip.is_deleted=0
		   AND tcg.Work_Start_Date>=zip.effective_date
		   AND tcg.Work_End_Date>=zip.effective_date
		   --AND zip.effective_date BETWEEN tcg.Work_Start_Date AND tcg.Work_End_Date
		   AND sr.Rule_Id=zip.sick_rule_id           
WHERE cl.Client_Sick_Time_Pool_Id IS NULL AND
cl.Client_Id=@clientid AND sr.rule_id=@ruleid
AND ps.Eor_Employee_Id=@eoremployeeid

      AND ing.Is_Sent_To_Accounting = 1
      AND
      (
          pay.Is_Sicktime_Accrual = 1
          OR pay.Pay_Type  IN ( 'SICK', '91', '432', '328', '004' )
      )
GROUP BY ps.Eor_Employee_Id,
       cl.Client_Id,
	   sr.rule_id,
	   pay.Is_Sicktime_Accrual,
	   CASE WHEN pay.Pay_Type  IN ( 'SICK', '91', '432', '328', '004' ) THEN 1 ELSE 0 END,
	   tcg.Work_Start_Date,
	   tcg.Work_End_Date,
	   ps.Pay_Date,
	   ing.Pay_Date,
	   tcg.Work_State,
	   zip.City
ORDER BY tcg.Work_Start_Date,tcg.Work_End_Date

SELECT * FROM CapsPay.Sick_Time_Accrual_Rule WHERE Rule_Id=9

--SELECT *
--FROM CapsPay.Sick_Time_Accrual_Caps_Weekly_Data
--WHERE Eor_Employee_Id=@eoremployeeid AND Client_Id=@clientid AND Rule_Id=@ruleid

--SELECT *
--FROM CapsPay.Sick_Time_Accrual_Processed_Data
--WHERE Eor_Employee_Id=@eoremployeeid AND Client_Id=@clientid AND Rule_Id=@ruleid

--SELECT *
--FROM CapsPay.Sick_Time_Accrual_Processed_History_Data
--WHERE Eor_Employee_Id=@eoremployeeid AND Client_Id=@clientid AND Rule_Id=@ruleid


--SELECT *
--FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
--WHERE YEAR(sp.Last_Paid_Date)<YEAR(GETDATE())
--AND  YEAR(sp.Last_Worked_Date)<YEAR(GETDATE())
--AND sp.Total_Worked_Hours!=0
--AND sp.is_deleted=0