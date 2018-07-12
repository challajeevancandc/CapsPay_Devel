ALTER TABLE CapsPay.Sick_Time_Accrual_Caps_Weekly_Data ADD Total_Worked_Days INT NULL
GO
UPDATE CapsPay.Sick_Time_Accrual_Caps_Weekly_Data SET Total_Worked_Days=Employee_Work_Days
GO
-------------------------------------------------------------------------------------------

IF OBJECT_ID('tempdb..#tmp_impcated_gross_ids') IS NOT NULL
    DROP TABLE #tmp_impcated_gross_ids;

SELECT DISTINCT tcg.Timecard_Header_Id,ps.Eor_Employee_Id
INTO   #tmp_impcated_gross_ids
FROM   CapsPay.Ps_Pay_Sheet ps WITH ( NOLOCK )
       JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                                              AND tch.Is_Deleted = 0
       JOIN CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK ) ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                                             AND tcg.Is_Deleted = 0
       JOIN CapsPay.Pr_Invoice_Group ig WITH ( NOLOCK ) ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                                                           AND ig.Is_Deleted = 0
       JOIN CapsPay.Pr_Pay_Type pt WITH ( NOLOCK ) ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                                                      AND pt.Is_Deleted = 0
       JOIN CapsPay.Cl_Client cl ON cl.Client_Id = ig.Client_Id
                                    AND cl.Is_Deleted = 0
       JOIN CapsPay.Hg_Schedule_Occupation schecocc ON schecocc.Schedule_Occupation_Id = tcg.Schedule_Occupation_Id
WHERE  ig.Is_Sent_To_Accounting = 1       
       AND tcg.Sick_Time_Hours = 0
       AND tcg.G_Hours != 0
       AND pt.Is_Sicktime_Accrual = 1
       AND cl.Is_Sick_Time_Accrual=1
	   AND cl.Client_Id=10057
	   
SELECT *
INTO       #tmp_aggrt
FROM (
SELECT     tcg.work_start_date,
           ps.eor_employee_id,
           ps.ssn,
           cc.client_id,
           cc.eor_id,
           SUM(tcg.g_hours) AS G_Hours,
           SUM(tcg.sick_time_hours) AS Sick_Time_Hours
FROM       CapsPay.Tc_Timecard_Gross tcg
JOIN       CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
                                             AND tch.is_deleted = 0
JOIN       CapsPay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                     AND pt.is_deleted = 0
                                     AND pt.is_sicktime_accrual = 1
JOIN       CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                  AND pb.is_deleted = 0
JOIN       CapsPay.Cl_Project cp ON cp.project_id = pb.project_id
                                    AND cp.is_deleted = 0
JOIN       CapsPay.Cl_Client cc ON cc.client_id = cp.client_id
                                   AND cc.is_deleted = 0
                                   AND cc.is_sick_time_accrual = 1
INNER JOIN CapsPay.Hg_Schedule_Occupation hso ON hso.schedule_occupation_id = tcg.schedule_occupation_id
                                                 AND hso.is_deleted = 0
JOIN       CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                      AND ps.is_deleted = 0
JOIN       CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                          AND ig.is_deleted = 0
LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id AND tcha.Is_Deleted=0
WHERE      tcg.is_deleted = 0
           AND ig.is_sent_to_accounting = 1
		   --AND ISNULL(tcha.Is_Negative_Adjustment,0)=0
           --AND tcg.work_state IN (SELECT state
           --                       FROM   CapsPay.Sick_Time_Accrual_Rule)
           AND ((hso.[description] LIKE '%EXEMPT%'
                 AND hso.[description] NOT LIKE '%NON EXEMPT%')
                 OR cc.eor_id = 3)
				 AND cc.Client_Id=10057
GROUP      BY
  tcg.work_start_date,
  ps.eor_employee_id,
  ps.ssn,
  cc.client_id,ISNULL(tcha.Is_Negative_Adjustment,0),
  cc.eor_id
HAVING
  SUM(tcg.g_hours) > 1
  AND SUM(tcg.g_hours) != SUM(tcg.sick_time_hours)
UNION ALL
SELECT     tcg.work_start_date,
           ps.eor_employee_id,
           ps.ssn,
           cc.client_id,
           cc.eor_id,
           SUM(tcg.g_hours) AS G_Hours,
           SUM(tcg.sick_time_hours) AS Sick_Time_Hours
FROM       CapsPay.Tc_Timecard_Gross tcg
JOIN       CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
                                             AND tch.is_deleted = 0
JOIN       CapsPay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                     AND pt.is_deleted = 0
                                     AND pt.is_sicktime_accrual = 1
JOIN       CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                  AND pb.is_deleted = 0
JOIN       CapsPay.Cl_Project cp ON cp.project_id = pb.project_id
                                    AND cp.is_deleted = 0
JOIN       CapsPay.Cl_Client cc ON cc.client_id = cp.client_id
                                   AND cc.is_deleted = 0
                                   AND cc.is_sick_time_accrual = 1
INNER JOIN CapsPay.Hg_Schedule_Occupation hso ON hso.schedule_occupation_id = tcg.schedule_occupation_id
                                                 AND hso.is_deleted = 0
JOIN       CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                      AND ps.is_deleted = 0
JOIN       CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                          AND ig.is_deleted = 0
LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id AND tcha.Is_Deleted=0
WHERE      tcg.is_deleted = 0
           AND ig.is_sent_to_accounting = 1
           --AND tcg.work_state IN (SELECT state
           --                       FROM   CapsPay.Sick_Time_Accrual_Rule)
           AND ((hso.[description] LIKE '%EXEMPT%'
                 AND hso.[description] NOT LIKE '%NON EXEMPT%')
                 OR cc.eor_id = 3)
				 AND cc.Client_Id=10057
GROUP      BY
  tcg.work_start_date,
  ps.eor_employee_id,
  ps.ssn,
  cc.client_id,ISNULL(tcha.Is_Negative_Adjustment,0),
  cc.eor_id
HAVING
  SUM(tcg.g_hours) <= 1 AND SUM(tcg.g_hours)>=0
  AND SUM(tcg.g_hours) = SUM(tcg.sick_time_hours)) AS a

INSERT INTO #tmp_impcated_gross_ids
SELECT     DISTINCT
           tcg.timecard_gross_id,
           aggrt.Eor_Employee_Id
FROM       #tmp_aggrt aggrt
JOIN       CapsPay.Pr_Invoice_Group ig ON ig.client_id = aggrt.client_id
                                          AND ig.is_deleted = 0
                                          AND ig.eor_id = aggrt.eor_id
                                          AND ig.is_sent_to_accounting = 1
JOIN       CapsPay.Ps_Pay_Sheet ps ON ps.eor_employee_id = aggrt.eor_employee_id
                                      AND ps.invoice_group_id = ig.invoice_group_id
                                      AND ps.is_deleted = 0
                                      AND ig.eor_id = aggrt.eor_id
JOIN       CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                             AND tch.is_deleted = 0
JOIN       CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                            AND tcg.is_deleted = 0
                                            AND tcg.work_start_date = aggrt.work_start_date
INNER JOIN CapsPay.Hg_Schedule_Occupation hso ON hso.schedule_occupation_id = tcg.schedule_occupation_id
                                                 AND hso.is_deleted = 0
JOIN       CapsPay.Cl_Client cc ON cc.client_id = ig.client_id
                                   AND cc.is_deleted = 0


INSERT INTO #tmp_impcated_gross_ids
SELECT DISTINCT tcg.Timecard_Header_Id,ps.Eor_Employee_Id
FROM   CapsPay.Ps_Pay_Sheet ps
       JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                              AND tch.Is_Deleted = 0
       JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                             AND tcg.Is_Deleted = 0
       JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                                           AND ig.Is_Deleted = 0
       JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id
                                   AND pb.Is_Deleted = 0
       JOIN CapsPay.Tc_Timecard_Header tcho ON tch.Timecard_Header_Adjusted_From_Id = tcho.Timecard_Header_Id
	   JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id AND tcha.Is_Deleted=0
	   JOIN CapsPay.Tc_Timecard_Gross tcgo ON tcgo.Timecard_Header_Id = tcho.Timecard_Header_Id AND tcgo.Is_Deleted=0
	   AND tcgo.Work_Start_Date = tcg.Work_Start_Date AND tcgo.Work_End_Date = tcg.Work_End_Date
	   AND -1*tcgo.G_Hours=tcg.G_Hours AND tcgo.Pay_Type_Id = tcg.Pay_Type_Id
WHERE   ig.Is_Sent_To_Accounting = 1
       AND pb.Batch_Type IN ( 'Adjustment', 'Reissue-Checks' )
       --AND tch.Timecard_Type_Id = 5
	   AND tcha.Is_Negative_Adjustment=1
	   AND (tcg.Sick_Time_Hours!=-1*tcgo.Sick_Time_Hours
	   AND NOT (tcg.Sick_Time_Hours=0 AND tcgo.Sick_Time_Hours=0))
	   AND ig.Client_Id=10057

UPDATE tch SET tch.Is_Sick_Time_Accrual=1
FROM CapsPay.Tc_Timecard_Header tch
JOIN (SELECT DISTINCT Timecard_Header_Id FROM #tmp_impcated_gross_ids) itc ON tch.Timecard_Header_Id=itc.Timecard_Header_Id
WHERE tch.Is_Deleted=0 AND ISNULL(tch.Is_Sick_Time_Accrual,0)=0	   


IF OBJECT_ID('tempdb..#tmp') IS NOT NULL
    DROP TABLE #tmp;

SELECT tch.Timecard_Header_Id ,
       tcg.Timecard_Gross_Id ,
       tcg.G_Hours ,
       tcg.Pay_Type_Id ,
       tcg.Sick_Time_Hours ,
       CASE WHEN (   (   sched_occ.Description LIKE '%exempt%'
                         AND sched_occ.Description NOT LIKE '%non-exempt%'
                     )
                     OR cl.Eor_Id = 3
                 ) THEN 1
            ELSE 0
       END IsExempt ,
       tcg.Work_Start_Date ,
       tcg.Work_End_Date ,
       tch.Eor_Employee_Id ,
       cl.Eor_Id ,
       0 AS IsCalculated ,
       0 AS SickTimeHours ,
       pt.Is_Sicktime_Accrual,
	   ISNULL(tcha.Is_Negative_Adjustment, 0) AS Is_Negative_Adjustment,
	   tch.Timecard_Header_Adjusted_From_Id
INTO   #tmp
FROM   CapsPay.Ps_Pay_Sheet ps
JOIN (SELECT DISTINCT Eor_Employee_Id FROM #tmp_impcated_gross_ids) tcgid ON tcgid.Eor_Employee_Id=ps.Eor_Employee_Id
JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0

INNER JOIN CapsPay.Pa_Batch pb ON tch.Batch_Id = pb.Batch_Id
                                                    AND pb.Is_Deleted = 0
	   JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted=0
	   INNER JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
                                                 AND tcd.Is_Deleted = 0
       INNER JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                                   AND tcg.Is_Deleted = 0
                                                   AND tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
       
	   INNER JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id
                                             AND proj.Is_Deleted = 0
       INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = proj.Client_Id
                                          AND cl.Is_Deleted = 0
       INNER JOIN CapsPay.Pr_Pay_Type pt ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                                            AND pt.Is_Deleted = 0
       INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ON sched_occ.Schedule_Occupation_Id = ISNULL(
                                                                                                           tcg.Schedule_Occupation_Id ,
                                                                                                           tcd.Schedule_Occupation_Id
                                                                                                       )
       LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                                                               AND tcha.Is_Deleted = 0
WHERE  ig.Is_Sent_To_Accounting=1 AND (   pt.Is_Sicktime_Accrual = 1
           OR pt.Pay_Type IN ( 'SICK', '91', '432', '328', '004' )
       )
       --AND ISNULL(tcha.Is_Negative_Adjustment, 0) = 0
       AND pb.Is_Deleted = 0
	   AND cl.Client_Id=10057

SELECT   Eor_Employee_Id ,
         Work_Start_Date
INTO     #tmp_emp_greater_1_pay
FROM     #tmp
WHERE    (   IsExempt = 1
             OR Eor_Id = 3
         )
GROUP BY Eor_Employee_Id ,
         Work_Start_Date
HAVING   SUM(G_Hours) > 1;

UPDATE #tmp
SET    Sick_Time_Hours = G_Hours ,
       IsCalculated = 1
WHERE  IsExempt = 0
       AND Eor_Id != 3;

UPDATE #tmp
SET    Sick_Time_Hours = G_Hours ,
       IsCalculated = 1
FROM   #tmp
       JOIN #tmp_emp_greater_1_pay ON #tmp_emp_greater_1_pay.Eor_Employee_Id = #tmp.Eor_Employee_Id
                                      AND #tmp_emp_greater_1_pay.Work_Start_Date = #tmp.Work_Start_Date
WHERE  (   IsExempt = 1
           OR Eor_Id = 3
       )
       AND IsCalculated = 0;

UPDATE #tmp
SET    Sick_Time_Hours = G_Hours * 8
                         * IIF(Work_Start_Date != Work_End_Date ,
                               DATEDIFF(DAY, Work_Start_Date, Work_End_Date) + 1,
                               1) ,
       IsCalculated = 1
FROM   #tmp
WHERE  (   IsExempt = 1
           OR Eor_Id = 3
       )
       AND IsCalculated = 0
       AND G_Hours <= 1;

UPDATE neg
SET    neg.Sick_Time_Hours = -1 * tcgo.Sick_Time_Hours
FROM   #tmp neg
		JOIN CapsPay.Tc_Timecard_Header tcho ON neg.Timecard_Header_Adjusted_From_Id = tcho.Timecard_Header_Id
		JOIN CapsPay.Tc_Timecard_Gross tcgo ON tcgo.Timecard_Header_Id = tcho.Timecard_Header_Id
												AND tcgo.Is_Deleted = 0
												AND tcgo.Work_Start_Date = neg.Work_Start_Date
												AND tcgo.Work_End_Date = neg.Work_End_Date
												AND -1 * tcgo.G_Hours = neg.G_Hours
												AND tcgo.Pay_Type_Id = neg.Pay_Type_Id
WHERE  neg.Is_Negative_Adjustment = 1
		AND -1 * tcgo.Sick_Time_Hours != neg.Sick_Time_Hours;

UPDATE tcg
SET    tcg.Sick_Time_Hours = #tmp.Sick_Time_Hours
FROM   CapsPay.Tc_Timecard_Gross tcg
       JOIN #tmp ON #tmp.Timecard_Gross_Id = tcg.Timecard_Gross_Id
WHERE  tcg.Sick_Time_Hours != #tmp.Sick_Time_Hours;

UPDATE tcg SET tcg.Sick_Time_Hours=tcg.G_Hours
--SELECT DISTINCT cl.Am_Customer_Num,cl.Client_Name,ps.Ssn,tch.Batch_Id,CONCAT(ps.Ssn,',')
FROM   CapsPay.Ps_Pay_Sheet ps
       JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                                           AND ig.Is_Deleted = 0
       JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                              AND tch.Is_Deleted = 0
       JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                             AND tcg.Is_Deleted = 0
       JOIN CapsPay.Pr_Pay_Type pt ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                                      AND pt.Is_Deleted = 0
       JOIN CapsPay.Cl_Client cl ON cl.Client_Id = ig.Client_Id
                                    AND cl.Is_Deleted = 0
LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id AND tcha.Is_Deleted=0
               INNER JOIN CapsPay.Em_Occupation eo WITH ( NOLOCK ) ON eo.Occupation_Id = tch.Occupation_Id
                                                                      AND eo.Is_Deleted = 0
               INNER JOIN CapsPay.Hg_Schedule_Occupation hso WITH ( NOLOCK ) ON hso.Schedule_Occupation_Id = COALESCE(tcg.Schedule_Occupation_Id, eo.Schedule_Occupation_Id)
WHERE pt.Pay_Type IN ( 'SICK', '91', '432', '328', '004' ) AND tcg.Sick_Time_Hours=0 AND ig.Is_Sent_To_Accounting=1
AND cl.Client_Id=10057

-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IF OBJECT_ID('tempdb..#tmp_emp_greater_1_pay2') IS NOT NULL
DROP TABLE #tmp_emp_greater_1_pay2

SELECT Eor_Employee_Id ,
         Work_Start_Date,Timecard_Gross_Id
INTO #tmp_emp_greater_1_pay2
FROM #tmp
WHERE G_Hours>1
AND (   IsExempt = 1
             OR Eor_Id = 3
         )

UPDATE t SET t.IsCalculated=0
FROM #tmp t
JOIN #tmp_emp_greater_1_pay2 gp ON gp.Timecard_Gross_Id = t.Timecard_Gross_Id



UPDATE #tmp
SET    Sick_Time_Hours = G_Hours ,
       IsCalculated = 1
WHERE  IsExempt = 0
       AND Eor_Id != 3
	   AND IsCalculated=0;

UPDATE #tmp
SET    Sick_Time_Hours = G_Hours ,
       IsCalculated = 1
FROM   #tmp
       JOIN #tmp_emp_greater_1_pay2 ON #tmp_emp_greater_1_pay2.Timecard_Gross_Id = #tmp.Timecard_Gross_Id
WHERE  (   IsExempt = 1
           OR Eor_Id = 3
       )
       AND IsCalculated = 0;

UPDATE #tmp
SET    Sick_Time_Hours = G_Hours * 8
                         * IIF(Work_Start_Date != Work_End_Date ,
                               DATEDIFF(DAY, Work_Start_Date, Work_End_Date) + 1,
                               1) ,
       IsCalculated = 1
FROM   #tmp
WHERE  (   IsExempt = 1
           OR Eor_Id = 3
       )
       AND IsCalculated = 0
       AND G_Hours <= 1;

UPDATE neg
SET    neg.Sick_Time_Hours = -1 * tcgo.Sick_Time_Hours
FROM   #tmp neg
		JOIN CapsPay.Tc_Timecard_Header tcho ON neg.Timecard_Header_Adjusted_From_Id = tcho.Timecard_Header_Id
		JOIN CapsPay.Tc_Timecard_Gross tcgo ON tcgo.Timecard_Header_Id = tcho.Timecard_Header_Id
												AND tcgo.Is_Deleted = 0
												AND tcgo.Work_Start_Date = neg.Work_Start_Date
												AND tcgo.Work_End_Date = neg.Work_End_Date
												AND -1 * tcgo.G_Hours = neg.G_Hours
												AND tcgo.Pay_Type_Id = neg.Pay_Type_Id
WHERE  neg.Is_Negative_Adjustment = 1
		AND -1 * tcgo.Sick_Time_Hours != neg.Sick_Time_Hours;

UPDATE tcg
SET    tcg.Sick_Time_Hours = #tmp.Sick_Time_Hours
FROM   CapsPay.Tc_Timecard_Gross tcg
       JOIN #tmp ON #tmp.Timecard_Gross_Id = tcg.Timecard_Gross_Id
WHERE  tcg.Sick_Time_Hours != #tmp.Sick_Time_Hours;
-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------


UPDATE tcg
SET    tcg.Project_Location_Id = batchloc.Project_Location_Id
--SELECT DISTINCT --tch.Timecard_Header_Id
--pb.Batch_Id,projloc.Project_Id,batchloc.Project_Id
--cl.Am_Customer_Num,proj.Proj_Name,pb.Batch_Id,pb.Pay_Date,ps.Ssn,tcg.Timecard_Header_Id,tcg.Timecard_Gross_Id,tcg.Pay_Type,tcg.Work_Start_Date,tcg.Work_End_Date,batchloc.Project_Location_Id AS correct_Project_Location_Id,projloc.Project_Location_Id incorrect_project_locationid_mapped_to_gross,batchloc.Zip
FROM   CapsPay.Tc_Timecard_Header tch
       JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                             AND tcg.Is_Deleted = 0
       JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id
                                   AND pb.Is_Deleted = 0
       JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id
                                       AND proj.Is_Deleted = 0
       JOIN CapsPay.Cl_Project_Location projloc ON projloc.Project_Location_Id = tcg.Project_Location_Id
                                                   AND projloc.Is_Deleted = 0
       JOIN CapsPay.Cl_Project_Location batchloc ON batchloc.Project_Id = pb.Project_Id
       JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                       AND ps.Is_Deleted = 0
       JOIN CapsPay.Cl_Client cl ON cl.Client_Id = proj.Client_Id
                                    AND cl.Is_Deleted = 0
WHERE  ISNULL(projloc.Project_Id, 0) != ISNULL(pb.Project_Id, 0)
       AND projloc.Location_Id = batchloc.Location_Id
       AND projloc.Zip = batchloc.Zip
	   AND cl.Client_Id=10057

IF OBJECT_ID('tempdb..#tmp_impacted_employee_list') IS NOT NULL
DROP TABLE #tmp_impacted_employee_list
CREATE TABLE #tmp_impacted_employee_list(eor_employee_id BIGINT)

INSERT INTO #tmp_impacted_employee_list
SELECT DISTINCT ps.Eor_Employee_Id
FROM CapsPay.Ps_Pay_Sheet ps
JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0
JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id AND tcg.Is_Deleted=0
JOIN CapsPay.Pr_Pay_Type pt ON pt.Pay_Type_Id = tcg.Pay_Type_Id AND pt.Is_Deleted=0
JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted=0
JOIN CapsPay.Cl_Client cl ON cl.Client_Id = ig.Client_Id AND cl.Is_Deleted=0
WHERE ig.Is_Sent_To_Accounting=1 
AND (pt.Is_Sicktime_Accrual=1 OR pt.Pay_Type IN ( 'SICK', '91', '432', '328', '004' ))
AND YEAR(ig.Pay_Date)=2018
AND cl.Client_Id=10057


SELECT DISTINCT ps.Ssn
FROM CapsPay.Ps_Pay_Sheet ps
JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0
JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id AND tcg.Is_Deleted=0
JOIN CapsPay.Pr_Pay_Type pt ON pt.Pay_Type_Id = tcg.Pay_Type_Id AND pt.Is_Deleted=0
JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted=0
JOIN CapsPay.Cl_Client cl ON cl.Client_Id = ig.Client_Id AND cl.Is_Deleted=0
WHERE ig.Is_Sent_To_Accounting=1 
AND (pt.Is_Sicktime_Accrual=1 OR pt.Pay_Type IN ( 'SICK', '91', '432', '328', '004' ))
AND YEAR(ig.Pay_Date)=2018
AND cl.Client_Id=10057


UPDATE sp SET sp.Total_Worked_Hours=0,sp.Total_Sick_Time_Availble=0, sp.Total_Sick_Time_Taken=0
FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
JOIN #tmp_impacted_employee_list ip ON ip.eor_employee_id = sp.Eor_Employee_Id
WHERE sp.Client_Id=10057 AND sp.rule_id=1

UPDATE sp SET prev_year_sick_time_available=-8 FROM CapsPay.Sick_Time_Accrual_Processed_Data sp WHERE sp.Eor_Employee_Id =1285009 AND Client_Id=10057 AND rule_id=1
UPDATE sp SET prev_year_sick_time_available=5.1 FROM CapsPay.Sick_Time_Accrual_Processed_Data sp WHERE sp.Eor_Employee_Id =1313887 AND Client_Id=10057 AND rule_id=1
UPDATE sp SET prev_year_sick_time_available=8 FROM CapsPay.Sick_Time_Accrual_Processed_Data sp WHERE sp.Eor_Employee_Id =1323343 AND Client_Id=10057 AND rule_id=1
UPDATE sp SET prev_year_sick_time_available=2.175 FROM CapsPay.Sick_Time_Accrual_Processed_Data sp WHERE sp.Eor_Employee_Id =1461935 AND Client_Id=10057 AND rule_id=1
UPDATE sp SET prev_year_sick_time_available=12 FROM CapsPay.Sick_Time_Accrual_Processed_Data sp WHERE sp.Eor_Employee_Id =1549125 AND Client_Id=10057 AND rule_id=1
UPDATE sp SET prev_year_sick_time_available=0 FROM CapsPay.Sick_Time_Accrual_Processed_Data sp WHERE sp.Eor_Employee_Id =1622737 AND Client_Id=10057 AND rule_id=1
UPDATE sp SET prev_year_sick_time_available=22.25 FROM CapsPay.Sick_Time_Accrual_Processed_Data sp WHERE sp.Eor_Employee_Id =1639907 AND Client_Id=10057 AND rule_id=1
UPDATE sp SET prev_year_sick_time_available=19.314 FROM CapsPay.Sick_Time_Accrual_Processed_Data sp WHERE sp.Eor_Employee_Id =1664026 AND Client_Id=10057 AND rule_id=1

DELETE FROM CapsPay.Sick_Time_Accrual_Caps_Weekly_Data 
WHERE Accrual_Data_Id IN (
SELECT sp.Accrual_Data_Id
FROM CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sp
JOIN #tmp_impacted_employee_list ip ON ip.eor_employee_id = sp.Eor_Employee_Id
WHERE sp.Client_Id=10057 AND sp.Work_State='CA' AND City=''
AND YEAR(Last_Paid_Date)=2018)

DELETE FROM CapsPay.Sick_Time_Accrual_Processed_History_Data_Revised 
WHERE Processeed_History_Id IN (
SELECT sp.Processeed_History_Id
FROM CapsPay.Sick_Time_Accrual_Processed_History_Data_Revised sp
JOIN #tmp_impacted_employee_list ip ON ip.eor_employee_id = sp.Eor_Employee_Id
WHERE sp.Client_Id=10057 AND sp.rule_id=1
AND YEAR(Last_Paid_Date)=2018)

UPDATE tch SET tch.Is_Sick_Time_Processed=0
FROM CapsPay.Ps_Pay_Sheet ps
JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0
JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id AND tcg.Is_Deleted=0
JOIN CapsPay.Pr_Pay_Type pt ON pt.Pay_Type_Id = tcg.Pay_Type_Id AND pt.Is_Deleted=0
JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted=0
JOIN CapsPay.Cl_Client cl ON cl.Client_Id = ig.Client_Id AND cl.Is_Deleted=0
WHERE ig.Is_Sent_To_Accounting=1 
AND (pt.Is_Sicktime_Accrual=1 OR pt.Pay_Type IN ( 'SICK', '91', '432', '328', '004' ))
AND YEAR(ig.Pay_Date)=2018
AND cl.Client_Id=10057


EXEC CapsPay.usp_sick_time_process_data_repair @P_Invoice_Group_Ids = NULL , 
                                               @P_Rerun_Start_Date = '01/01/2018' , 
                                               @P_Rerun_End_Date = '07/08/2018' ,
                                               @P_SSN = NULL ,               
                                               @P_Client_Id = 10057 ,
                                               @P_Is_Delete_Data = 0,
											   @P_YE_Process=0
GO

IF OBJECT_ID('tempdb..#tmp_hist_records') IS NOT NULL
DROP TABLE #tmp_hist_records
SELECT   isph.Client_Id ,
         isph.Eor_Employee_Id ,
         isph.rule_id ,
         MAX(isph.Processeed_History_Id) AS Processeed_History_Id
INTO     #tmp_hist_records
FROM     CapsPay.Sick_Time_Accrual_Processed_History_Data isph
WHERE isph.Client_Id=10057
GROUP BY isph.Client_Id ,
         isph.Eor_Employee_Id ,
         isph.rule_id

INSERT INTO CapsPay.Sick_Time_Accrual_Processed_History_Data (   Client_Id ,
                                                                 Eor_Employee_Id ,
                                                                 Work_State ,
                                                                 City ,
                                                                 Total_Worked_Hours ,
                                                                 Total_Sick_Time_Availble ,
                                                                 Total_Sick_Time_Taken ,
                                                                 Last_Worked_Date ,
                                                                 Last_Paid_Date ,
                                                                 Rehire_Date ,
                                                                 Last_Run_Date ,
                                                                 Num_Worked_Days ,
                                                                 Is_Eligible ,
                                                                 prev_year_sick_time_available ,
                                                                 partial_hours ,
                                                                 rule_id ,
                                                                 is_deleted ,
                                                                 processed_week_number
                                                             )
SELECT sp.Client_Id ,
                   sp.Eor_Employee_Id ,
                   sp.Work_State ,
                   sp.City ,
                   sp.Total_Worked_Hours ,
                   sp.Total_Sick_Time_Availble ,
                   sp.Total_Sick_Time_Taken ,
                   sp.Last_Worked_Date ,
                   sp.Last_Paid_Date AS Last_Paid_Date ,
                   sp.Rehire_Date ,
                   sp.Last_Run_Date ,
                   sp.Num_Worked_Days ,
                   sp.Is_Eligible ,
                   sp.prev_year_sick_time_available ,
                   sp.partial_hours ,
                   sp.rule_id ,
                   sp.is_deleted ,
                   365
FROM   CapsPay.Sick_Time_Accrual_Processed_Data sp
WHERE  NOT EXISTS (   SELECT 1
                          FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data sph
                                 JOIN #tmp_hist_records AS b ON b.Processeed_History_Id = sph.Processeed_History_Id
                          WHERE  sph.Last_Run_Date >= CONVERT(DATE,GETDATE())
                                 AND sph.Client_Id = sp.Client_Id
                                 AND sph.Eor_Employee_Id = sp.Eor_Employee_Id
                                 AND sph.rule_id = sp.rule_id
                      )
					  AND sp.Last_Run_Date=CONVERT(DATE,GETDATE())
AND sp.Client_Id=10057
GO