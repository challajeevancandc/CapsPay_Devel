IF OBJECT_ID('tempdb..#tmp_impcated_gross_ids') IS NOT NULL
DROP TABLE #tmp_impcated_gross_ids

SELECT DISTINCT ps.Eor_Employee_Id,ig.Client_Id,ps.Ssn,cl.Am_Customer_Num,cl.Client_Name
INTO #tmp_impcated_gross_ids
FROM CapsPay.Sick_Time_City_Zip_Code_Mapping zip
JOIN CapsPay.Cl_Project_Location projloc ON projloc.State = zip.State AND projloc.Is_Deleted=0
JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Project_Location_Id = projloc.Project_Location_Id AND tcg.Is_Deleted=0
JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id AND tch.Is_Deleted=0
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted=0
JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id AND pb.Is_Deleted=0
JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id AND proj.Is_Deleted=0
JOIN CapsPay.Cl_Client cl ON cl.Client_Id = proj.Client_Id AND cl.Is_Deleted=0
JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted=0
WHERE zip.State='NY' AND projloc.Zip BETWEEN zip.zip_from AND zip.zip_to
AND cl.Client_Name LIKE 'aeg%' AND zip.is_deleted=0 AND zip.Sick_Time_City_Zip_Code_Mapping_Id!=715 AND ig.Is_Sent_To_Accounting=1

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

                -----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
                SELECT *
                INTO   #tmp_emp_greater_1_pay_3
                FROM   (SELECT eor_employee_id,
                               Work_End_Date
                        FROM   #tmp
                        WHERE  (isexempt = 1
                                 OR eor_id = 3)
                               AND is_negative_adjustment = 0
                               AND EXISTS(SELECT 1
                                          FROM   CapsPay.Tc_Timecard_Header tch
                                          WHERE  tch.timecard_header_id = #tmp.timecard_header_adjusted_from_id
                                                 AND tch.is_deleted = 0
                                                 AND tch.is_sick_time_processed = 1)
                        GROUP  BY
                          eor_employee_id,
                          Work_End_Date
                        HAVING
                          SUM(g_hours) > 1
                        UNION
                        SELECT eor_employee_id,
                               Work_End_Date
                        FROM   #tmp
                        WHERE  (isexempt = 1
                                 OR eor_id = 3)
                        GROUP  BY
                          eor_employee_id,
                          Work_End_Date
                        HAVING
                          SUM(g_hours) > 1) AS a
						  
                UPDATE #tmp
                SET    sick_time_hours = g_hours,
                       iscalculated = 1
                WHERE  isexempt = 0 --AND is_negative_adjustment=0
                       AND eor_id != 3;

                UPDATE #tmp
                SET    sick_time_hours = g_hours,
                       iscalculated = 2
                FROM   #tmp
                       JOIN #tmp_emp_greater_1_pay_3 ON #tmp_emp_greater_1_pay_3.eor_employee_id = #tmp.eor_employee_id
                                                      AND #tmp_emp_greater_1_pay_3.Work_End_Date = #tmp.Work_End_Date
                WHERE  (isexempt = 1
                         OR eor_id = 3) --AND is_negative_adjustment=0
                       AND iscalculated = 1;

                UPDATE tcg
                SET    tcg.Sick_Time_Hours = #tmp.sick_time_hours
                FROM   CapsPay.Tc_Timecard_Gross tcg
                       JOIN #tmp ON #tmp.timecard_gross_id = tcg.timecard_gross_id
                WHERE  tcg.sick_time_hours != #tmp.sick_time_hours
				AND IsCalculated=2;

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


IF OBJECT_ID('tempdb..#tmp_impacted_employee_list') IS NOT NULL
DROP TABLE #tmp_impacted_employee_list
CREATE TABLE #tmp_impacted_employee_list(eor_employee_id BIGINT,client_id INT,rule_id int)

INSERT INTO #tmp_impacted_employee_list
SELECT Eor_Employee_Id,Client_Id,5 FROM #tmp_impcated_gross_ids

SELECT 1 AS yeprocess
INTO #yeprocess

EXEC CapsPay.usp_sick_time_process_data_repair @P_Invoice_Group_Ids = NULL , 
                                               @P_Rerun_Start_Date = '01/01/2014' ,  
                                               @P_Rerun_End_Date = '12/31/2014' ,          
                                               @P_Is_Delete_Data = 1
GO
EXEC CapsPay.usp_sick_time_process_data_repair @P_Invoice_Group_Ids = NULL , 
                                               @P_Rerun_Start_Date = '01/01/2015' ,  
                                               @P_Rerun_End_Date = '12/31/2015' ,             
                                               @P_Is_Delete_Data = 0
GO
EXEC CapsPay.usp_sick_time_process_data_repair @P_Invoice_Group_Ids = NULL , 
                                               @P_Rerun_Start_Date = '01/01/2016' ,  
                                               @P_Rerun_End_Date = '12/31/2016' ,             
                                               @P_Is_Delete_Data = 0
GO
EXEC CapsPay.usp_sick_time_process_data_repair @P_Invoice_Group_Ids = NULL , 
                                               @P_Rerun_Start_Date = '01/01/2017' ,  
                                               @P_Rerun_End_Date = '12/31/2017' ,             
                                               @P_Is_Delete_Data = 0
GO
EXEC CapsPay.usp_sick_time_process_data_repair @P_Invoice_Group_Ids = NULL , 
                                               @P_Rerun_Start_Date = '01/01/2018' ,  
                                               @P_Rerun_End_Date = '12/31/2018' ,         
                                               @P_Is_Delete_Data = 0
GO
EXEC CapsPay.usp_sick_time_process_data_repair @P_Invoice_Group_Ids = NULL , 
                                               @P_Rerun_Start_Date = '01/01/2019' ,  
                                               @P_Rerun_End_Date = '07/14/2019' ,
                                               @P_Is_Delete_Data = 0
GO


DELETE FROM CapsPay.Sick_Time_Accrual_Processed_Data
WHERE Employee_Accrual_Id IN (
SELECT sp.Employee_Accrual_Id
FROM CapsPay.Sick_Time_Accrual_Processed_Data_Repair spr
JOIN CapsPay.Sick_Time_Accrual_Processed_Data sp ON sp.Client_Id=spr.client_id
AND sp.Eor_Employee_Id=spr.Eor_Employee_Id AND sp.rule_id=spr.rule_id)


DELETE FROM CapsPay.Sick_Time_Accrual_Caps_Weekly_Data
WHERE Accrual_Data_Id IN (
SELECT sp.Accrual_Data_Id
FROM CapsPay.Sick_Time_Accrual_Caps_Weekly_Data_Repair spr
JOIN CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sp ON sp.Client_Id=spr.client_id
AND sp.Eor_Employee_Id=spr.Eor_Employee_Id AND sp.rule_id=spr.rule_id)




INSERT INTO CapsPay.Sick_Time_Accrual_Processed_Data (Client_Id ,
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
                                                 processed_week_number ,
                                                 tmp_id ,
                                                 All_Years_Worked_Hours ,
                                                 First_Worked_Date
                                             )
SELECT Client_Id ,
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
                                                 processed_week_number ,
                                                 tmp_id ,
                                                 All_Years_Worked_Hours ,
                                                 First_Worked_Date
FROM   CapsPay.Sick_Time_Accrual_Processed_Data_Repair sp
WHERE  sp.Last_Run_Date=CONVERT(DATE,GETDATE())
ORDER BY sp.Employee_Accrual_Id

INSERT INTO CapsPay.Sick_Time_Accrual_Caps_Weekly_Data (   Client_Id ,
                                                           Eor_Employee_Id ,
                                                           Work_State ,
                                                           City ,
                                                           Worked_Hours ,
                                                           Sick_Time_Applied_Hours ,
                                                           Last_Worked_Date ,
                                                           Hire_Date ,
                                                           Rehire_Date ,
                                                           Last_Paid_Date ,
                                                           Client_Employee_Count ,
                                                           Employee_Work_Days ,
                                                           Is_Processed ,
                                                           Last_Run_Date ,
                                                           is_deleted ,
                                                           first_worked_date ,
                                                           processed_week_number ,
                                                           total_worked_hours ,
                                                           Total_Worked_Days ,
                                                           Rule_Id ,
                                                           Client_Sick_Time_Rule_Id ,
                                                           Client_Employee_Sick_Time_Accrual_Id ,
                                                           Pool_Sick_Time_Accrual_Rule_Id ,
                                                           Client_Sick_Time_Pool_Id
                                                       )
SELECT Client_Id ,
                                                           Eor_Employee_Id ,
                                                           Work_State ,
                                                           City ,
                                                           Worked_Hours ,
                                                           Sick_Time_Applied_Hours ,
                                                           Last_Worked_Date ,
                                                           Hire_Date ,
                                                           Rehire_Date ,
                                                           Last_Paid_Date ,
                                                           Client_Employee_Count ,
                                                           Employee_Work_Days ,
                                                           Is_Processed ,
                                                           Last_Run_Date ,
                                                           is_deleted ,
                                                           first_worked_date ,
                                                           processed_week_number ,
                                                           total_worked_hours ,
                                                           Total_Worked_Days ,
                                                           Rule_Id ,
                                                           Client_Sick_Time_Rule_Id ,
                                                           Client_Employee_Sick_Time_Accrual_Id ,
                                                           Pool_Sick_Time_Accrual_Rule_Id ,
                                                           Client_Sick_Time_Pool_Id
FROM CapsPay.Sick_Time_Accrual_Caps_Weekly_Data_Repair
WHERE  Last_Run_Date=CONVERT(DATE,GETDATE())
ORDER BY Accrual_Data_Id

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
                                                                 processed_week_number ,
                                                                 All_Years_Worked_Hours ,
                                                                 First_Worked_Date
                                                             )
SELECT Client_Id ,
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
                                                                 processed_week_number ,
                                                                 All_Years_Worked_Hours ,
                                                                 First_Worked_Date
FROM CapsPay.Sick_Time_Accrual_Processed_Data_Repair
WHERE  Last_Run_Date=CONVERT(DATE,GETDATE())
ORDER BY Employee_Accrual_Id