SET TRAN ISOLATION LEVEL READ UNCOMMITTED;
SET NOCOUNT ON;

UPDATE tch SET tch.Is_Sick_Time_Accrual=1
FROM CapsPay.Tc_Timecard_Header tch
JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id AND pb.Is_Deleted=0
JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id AND proj.Is_Deleted=0
JOIN CapsPay.Cl_Client cl ON cl.Client_Id = proj.Client_Id AND cl.Is_Deleted=0
WHERE ISNULL(tch.Is_Sick_Time_Accrual,0)=0 AND (cl.Is_Sick_Time_Accrual=1 and proj.Is_Sick_Time_Accrual=1)
GO


IF OBJECT_ID('tempdb..#tmp') IS NOT NULL
DROP TABLE #tmp

SELECT ig.Invoice_Group_Id ,
       inv.Invoice_Id ,
       inv.Invoice_Num ,
       pb.Batch_Id ,
       tch.Timecard_Header_Id ,
       tcg.Timecard_Gross_Id ,
       tcg.G_Hours ,
       tcg.Pay_Type_Id ,
       tcg.Sick_Time_Hours ,
       CASE WHEN ((sched_occ.Description LIKE '%exempt%'
                 AND sched_occ.Description NOT LIKE '%non-exempt%')
				 OR ig.eor_id=3) THEN 1
            ELSE 0
       END IsExempt ,
       tcg.Work_Start_Date ,
       tcg.Work_End_Date,
	   ps.Eor_Employee_Id,emp.Eor_Id,
	   0 AS IsCalculated,
	   0 AS SickTimeHours,
	   pt.Is_Sicktime_Accrual
INTO #tmp
FROM   CapsPay.Pr_Invoice_Group ig
       INNER JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                                            AND inv.Is_Deleted = 0
       INNER JOIN CapsPay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id
                                         AND pb.Is_Deleted = 0
       INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Batch_Id = pb.Batch_Id
                                                    AND tch.Is_Deleted = 0
       INNER JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
                                                 AND tcd.Is_Deleted = 0
       INNER JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                                   AND tcg.Is_Deleted = 0
                                                   AND tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
       INNER JOIN CapsPay.Pr_Pay_Type pt ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                                            AND pt.Is_Deleted = 0
       INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ON sched_occ.Schedule_Occupation_Id = ISNULL(
                                                                                                           tcg.Schedule_Occupation_Id ,
                                                                                                           tcd.Schedule_Occupation_Id
                                                                                                       )
       INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                             AND ps.Is_Deleted = 0
INNER JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = ps.Eor_Employee_Id AND emp.Is_Deleted=0
	   
WHERE  (pt.Is_Sicktime_Accrual = 1 OR pt.pay_type IN ('SICK', '91', '432', '328', '004'))
       AND ig.Is_Sent_To_Accounting = 1
GO

SELECT Eor_Employee_Id,Work_Start_Date
INTO #tmp_emp_greater_1_pay
FROM #tmp
WHERE (IsExempt=1 OR Eor_Id=3)
GROUP BY Eor_Employee_Id,Work_Start_Date
HAVING SUM(G_Hours)>1
GO
UPDATE #tmp
SET Sick_Time_Hours=G_Hours,IsCalculated=1
WHERE IsExempt=0 AND Eor_Id!=3
GO
UPDATE #tmp
SET Sick_Time_Hours=G_Hours,IsCalculated=1
FROM #tmp
JOIN #tmp_emp_greater_1_pay ON #tmp_emp_greater_1_pay.Eor_Employee_Id = #tmp.Eor_Employee_Id AND #tmp_emp_greater_1_pay.Work_Start_Date = #tmp.Work_Start_Date
WHERE (IsExempt=1 OR Eor_Id=3) AND IsCalculated=0
GO
UPDATE #tmp
SET Sick_Time_Hours=G_Hours*8*IIF(Work_Start_Date!=Work_End_Date,DATEDIFF(DAY,Work_Start_Date,Work_End_Date)+1,1),IsCalculated=1
FROM #tmp
WHERE (IsExempt=1 OR Eor_Id=3) AND IsCalculated=0 and G_Hours<=1
GO
UPDATE tcg
SET tcg.Sick_Time_Hours=#tmp.Sick_Time_Hours
FROM CapsPay.Tc_Timecard_Gross tcg
JOIN #tmp ON #tmp.Timecard_Gross_Id = tcg.Timecard_Gross_Id
GO
/*
/*Not required as the sick time weekly sp takes care the parameters*/
SELECT tcg.timecard_gross_id
INTO #tmp_gross_id_sick_zero
FROM   CapsPay.Pr_Invoice_Group ig
       INNER JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                                            AND inv.Is_Deleted = 0
       INNER JOIN CapsPay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id
                                         AND pb.Is_Deleted = 0
       INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Batch_Id = pb.Batch_Id
                                                    AND tch.Is_Deleted = 0
       INNER JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
                                                 AND tcd.Is_Deleted = 0
       INNER JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                                   AND tcg.Is_Deleted = 0
                                                   AND tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
       INNER JOIN CapsPay.Pr_Pay_Type pt ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                                            AND pt.Is_Deleted = 0
       INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ON sched_occ.Schedule_Occupation_Id = ISNULL(
                                                                                                           tcg.Schedule_Occupation_Id ,
                                                                                                           tcd.Schedule_Occupation_Id
                                                                                                       )
       INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                             AND ps.Is_Deleted = 0
INNER JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = ps.Eor_Employee_Id AND emp.Is_Deleted=0
	   
WHERE  (pt.Is_Sicktime_Accrual = 0 OR pt.pay_type NOT IN ('SICK', '91', '432', '328', '004'))
       AND ig.Is_Sent_To_Accounting = 1 AND tcg.Sick_Time_Hours!=0
GO
UPDATE tcg
SET tcg.Sick_Time_Hours=0
FROM   CapsPay.Tc_Timecard_Gross tcg 
JOIN #tmp_gross_id_sick_zero gis ON tcg.timecard_gross_id=gis.timecard_gross_id
GO*/