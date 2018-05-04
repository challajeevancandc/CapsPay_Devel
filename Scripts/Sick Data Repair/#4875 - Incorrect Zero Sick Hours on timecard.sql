USE Caps_Pay_Payroll_Test
GO
IF OBJECT_ID('tempdb..#tmp_impcated_gross_ids') IS NOT NULL
    DROP TABLE #tmp_impcated_gross_ids;

SELECT DISTINCT tcg.Timecard_Header_Id,tcg.Timecard_Gross_Id,ps.Ssn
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
       AND tcg.Work_State IN (   SELECT State
                                 FROM   CapsPay.Sick_Time_Accrual_Rule
                             );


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
       pt.Is_Sicktime_Accrual
INTO   #tmp
FROM   CapsPay.Pa_Batch pb
       INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Batch_Id = pb.Batch_Id
                                                    AND tch.Is_Deleted = 0
       INNER JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
                                                 AND tcd.Is_Deleted = 0
       INNER JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                                   AND tcg.Is_Deleted = 0
                                                   AND tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
       JOIN #tmp_impcated_gross_ids tcgid ON tcgid.Timecard_Gross_Id=tcg.Timecard_Gross_Id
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
WHERE  (   pt.Is_Sicktime_Accrual = 1
           OR pt.Pay_Type IN ( 'SICK', '91', '432', '328', '004' )
       )
       AND ISNULL(tcha.Is_Negative_Adjustment, 0) = 0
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

UPDATE tcg
SET    tcg.Sick_Time_Hours = #tmp.Sick_Time_Hours
FROM   CapsPay.Tc_Timecard_Gross tcg
       JOIN #tmp ON #tmp.Timecard_Gross_Id = tcg.Timecard_Gross_Id
WHERE  tcg.Sick_Time_Hours != #tmp.Sick_Time_Hours;



DECLARE @V_Ssn_List VARCHAR(MAX)
SET @V_Ssn_List=(SELECT STUFF((SELECT DISTINCT CONCAT(',',ssn) FROM #tmp_impcated_gross_ids FOR XML PATH('')),1,1,''))
DECLARE @V_Last_Run_Date DATE=(SELECT MAX(last_run_date) FROM CapsPay.Sick_Time_Accrual_Processed_Data)

EXEC CapsPay.usp_sick_time_process_data_repair @P_Invoice_Group_Ids = NULL , -- varchar(max)
                                               @P_Rerun_Start_Date = '01/01/2014' ,  -- varchar(100)
                                               @P_Rerun_End_Date = '12/31/2014' ,    -- varchar(100)
                                               @P_SSN = @V_Ssn_List ,               -- varchar(20)
                                               @P_Client_Id = NULL ,         -- varchar(1000)
                                               @P_Is_Delete_Data = 1    -- bit

EXEC CapsPay.usp_sick_time_process_data_repair @P_Invoice_Group_Ids = NULL , -- varchar(max)
                                               @P_Rerun_Start_Date = '01/01/2015' ,  -- varchar(100)
                                               @P_Rerun_End_Date = '12/31/2015' ,    -- varchar(100)
                                               @P_SSN = @V_Ssn_List ,               -- varchar(20)
                                               @P_Client_Id = NULL ,         -- varchar(1000)
                                               @P_Is_Delete_Data = 0    -- bit

EXEC CapsPay.usp_sick_time_process_data_repair @P_Invoice_Group_Ids = NULL , -- varchar(max)
                                               @P_Rerun_Start_Date = '01/01/2016' ,  -- varchar(100)
                                               @P_Rerun_End_Date = '12/31/2016' ,    -- varchar(100)
                                               @P_SSN = @V_Ssn_List ,               -- varchar(20)
                                               @P_Client_Id = NULL ,         -- varchar(1000)
                                               @P_Is_Delete_Data = 0    -- bit

EXEC CapsPay.usp_sick_time_process_data_repair @P_Invoice_Group_Ids = NULL , -- varchar(max)
                                               @P_Rerun_Start_Date = '01/01/2017' ,  -- varchar(100)
                                               @P_Rerun_End_Date = '12/31/2017' ,    -- varchar(100)
                                               @P_SSN = @V_Ssn_List ,               -- varchar(20)
                                               @P_Client_Id = NULL ,         -- varchar(1000)
                                               @P_Is_Delete_Data = 0    -- bit

EXEC CapsPay.usp_sick_time_process_data_repair @P_Invoice_Group_Ids = NULL , -- varchar(max)
                                               @P_Rerun_Start_Date = '01/01/2018' ,  -- varchar(100)
                                               @P_Rerun_End_Date = @V_Last_Run_Date ,    -- varchar(100)
                                               @P_SSN = @V_Ssn_List ,               -- varchar(20)
                                               @P_Client_Id = NULL ,         -- varchar(1000)
                                               @P_Is_Delete_Data = 0    -- bit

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
                                 JOIN (   SELECT   isph.Client_Id ,
                                                   isph.Eor_Employee_Id ,
                                                   isph.rule_id ,
                                                   MAX(isph.Processeed_History_Id) AS Processeed_History_Id
                                          FROM     CapsPay.Sick_Time_Accrual_Processed_History_Data isph
                                          GROUP BY isph.Client_Id ,
                                                   isph.Eor_Employee_Id ,
                                                   isph.rule_id
                                      ) AS b ON b.Processeed_History_Id = sph.Processeed_History_Id
                          WHERE  sph.Last_Run_Date >= CONVERT(DATE,GETDATE())
                                 AND sph.Client_Id = sp.Client_Id
                                 AND sph.Eor_Employee_Id = sp.Eor_Employee_Id
                                 AND sph.rule_id = sp.rule_id
                      )
					  AND sp.Last_Run_Date=CONVERT(DATE,GETDATE())