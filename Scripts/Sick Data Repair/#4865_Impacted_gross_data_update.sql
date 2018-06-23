IF OBJECT_ID('tempdb..#tmp_aggrt') IS NOT NULL
  DROP TABLE #tmp_aggrt;

IF OBJECT_ID('tempdb..#tmp_impacted_tcg') IS NOT NULL
  DROP TABLE #tmp_impacted_tcg;
  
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
		   --AND ISNULL(tcha.Is_Negative_Adjustment,0)=0
           --AND tcg.work_state IN (SELECT state
           --                       FROM   CapsPay.Sick_Time_Accrual_Rule)
           AND ((hso.[description] LIKE '%EXEMPT%'
                 AND hso.[description] NOT LIKE '%NON EXEMPT%')
                 OR cc.eor_id = 3)
GROUP      BY
  tcg.work_start_date,
  ps.eor_employee_id,
  ps.ssn,
  cc.client_id,ISNULL(tcha.Is_Negative_Adjustment,0),
  cc.eor_id
HAVING
  SUM(tcg.g_hours) <= 1 AND SUM(tcg.g_hours)>=0
  AND SUM(tcg.g_hours) = SUM(tcg.sick_time_hours)) AS a

SELECT     DISTINCT
           tcg.timecard_gross_id,
           tcg.timecard_header_id,aggrt.Eor_Employee_Id
INTO       #tmp_impacted_tcg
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

UPDATE tch
SET    tch.Is_Sick_Time_Accrual = 1
FROM   CapsPay.Tc_Timecard_Header tch
       JOIN (SELECT DISTINCT
                    timecard_header_id
             FROM   #tmp_impacted_tcg) AS tc ON tc.timecard_header_id = tch.timecard_header_id
WHERE  ISNULL(tch.is_sick_time_accrual, 0) = 0

GO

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
INNER JOIN (SELECT DISTINCT Eor_Employee_Id FROM #tmp_impacted_tcg) tcgid ON tcgid.Eor_Employee_Id = ps.Eor_Employee_Id
INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted=0
INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0
       INNER JOIN CapsPay.Pa_Batch pb ON tch.Batch_Id = pb.Batch_Id
                                                    AND pb.Is_Deleted = 0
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

DECLARE @V_Ssn_List VARCHAR(MAX);

SET @V_Ssn_List = (SELECT STUFF((SELECT DISTINCT
                                        CONCAT(',', ssn)
                                 FROM   #tmp_aggrt
                                 FOR XML PATH ('')), 1, 1, ''))

EXEC CapsPay.usp_sick_time_process_data_repair
  @P_Invoice_Group_Ids = NULL,-- varchar(max)
  @P_Rerun_Start_Date = '01/01/2014',-- varchar(100)
  @P_Rerun_End_Date = '12/31/2014',-- varchar(100)
  @P_SSN = @V_Ssn_List,-- varchar(20)
  @P_Client_Id = NULL,-- varchar(1000)
  @P_Is_Delete_Data = 1

GO

DECLARE @V_Ssn_List VARCHAR(MAX);

SET @V_Ssn_List = (SELECT STUFF((SELECT DISTINCT
                                        CONCAT(',', ssn)
                                 FROM   #tmp_aggrt
                                 FOR XML PATH ('')), 1, 1, ''))

EXEC CapsPay.usp_sick_time_process_data_repair
  @P_Invoice_Group_Ids = NULL,-- varchar(max)
  @P_Rerun_Start_Date = '01/01/2015',-- varchar(100)
  @P_Rerun_End_Date = '12/31/2015',-- varchar(100)
  @P_SSN = @V_Ssn_List,-- varchar(20)
  @P_Client_Id = NULL,-- varchar(1000)
  @P_Is_Delete_Data = 0

GO

DECLARE @V_Ssn_List VARCHAR(MAX);

SET @V_Ssn_List = (SELECT STUFF((SELECT DISTINCT
                                        CONCAT(',', ssn)
                                 FROM   #tmp_aggrt
                                 FOR XML PATH ('')), 1, 1, ''))

EXEC CapsPay.usp_sick_time_process_data_repair
  @P_Invoice_Group_Ids = NULL,-- varchar(max)
  @P_Rerun_Start_Date = '01/01/2016',-- varchar(100)
  @P_Rerun_End_Date = '12/31/2016',-- varchar(100)
  @P_SSN = @V_Ssn_List,-- varchar(20)
  @P_Client_Id = NULL,-- varchar(1000)
  @P_Is_Delete_Data = 0

GO

DECLARE @V_Ssn_List VARCHAR(MAX);

SET @V_Ssn_List = (SELECT STUFF((SELECT DISTINCT
                                        CONCAT(',', ssn)
                                 FROM   #tmp_aggrt
                                 FOR XML PATH ('')), 1, 1, ''))

EXEC CapsPay.usp_sick_time_process_data_repair
  @P_Invoice_Group_Ids = NULL,-- varchar(max)
  @P_Rerun_Start_Date = '01/01/2017',-- varchar(100)
  @P_Rerun_End_Date = '12/31/2017',-- varchar(100)
  @P_SSN = @V_Ssn_List,-- varchar(20)
  @P_Client_Id = NULL,-- varchar(1000)
  @P_Is_Delete_Data = 0

GO

DECLARE @V_Last_Run_Date VARCHAR(100)

SET @V_Last_Run_Date = (SELECT MAX(last_run_date)
                        FROM   CapsPay.Sick_Time_Accrual_Processed_Data)

DECLARE @V_Ssn_List VARCHAR(MAX);

SET @V_Ssn_List = (SELECT STUFF((SELECT DISTINCT
                                        CONCAT(',', ssn)
                                 FROM   #tmp_aggrt
                                 FOR XML PATH ('')), 1, 1, ''))

EXEC CapsPay.usp_sick_time_process_data_repair
  @P_Invoice_Group_Ids = NULL,-- varchar(max)
  @P_Rerun_Start_Date = '01/01/2018',-- varchar(100)
  @P_Rerun_End_Date = @V_Last_Run_Date,-- varchar(100)
  @P_SSN = @V_Ssn_List,-- varchar(20)
  @P_Client_Id = NULL,-- varchar(1000)
  @P_Is_Delete_Data = 0

GO

INSERT INTO CapsPay.Sick_Time_Accrual_Processed_History_Data
            (client_id,
             eor_employee_id,
             work_state,
             city,
             total_worked_hours,
             total_sick_time_availble,
             total_sick_time_taken,
             last_worked_date,
             last_paid_date,
             rehire_date,
             last_run_date,
             num_worked_days,
             is_eligible,
             prev_year_sick_time_available,
             partial_hours,
             rule_id,
             is_deleted,
             processed_week_number)
SELECT sp.client_id,
       sp.eor_employee_id,
       sp.work_state,
       sp.city,
       sp.total_worked_hours,
       sp.total_sick_time_availble,
       sp.total_sick_time_taken,
       sp.last_worked_date,
       sp.last_paid_date AS Last_Paid_Date,
       sp.rehire_date,
       sp.last_run_date,
       sp.num_worked_days,
       sp.is_eligible,
       sp.prev_year_sick_time_available,
       sp.partial_hours,
       sp.rule_id,
       sp.is_deleted,
       365
FROM   CapsPay.Sick_Time_Accrual_Processed_Data sp
WHERE  NOT EXISTS (SELECT 1
                   FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data sph
                   JOIN   (SELECT isph.client_id,
                                  isph.eor_employee_id,
                                  isph.rule_id,
                                  MAX(isph.processeed_history_id) AS Processeed_History_Id
                           FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data isph
                           GROUP  BY
                            isph.client_id,
                            isph.eor_employee_id,
                            isph.rule_id) AS b ON b.processeed_history_id = sph.processeed_history_id
                   WHERE  sph.last_run_date >= CONVERT(DATE, GETDATE())
                          AND sph.client_id = sp.client_id
                          AND sph.eor_employee_id = sp.eor_employee_id
                          AND sph.rule_id = sp.rule_id)
       AND sp.last_run_date >= CONVERT(DATE, GETDATE()) 
