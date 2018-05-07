IF OBJECT_ID('tempdb..#impacted_employees') IS NOT NULL
DROP TABLE #impacted_employees

SELECT DISTINCT ps.Ssn,tch.Timecard_Header_Id,ig.Client_Id
INTO #impacted_employees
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
	   AND tcg.Sick_Time_Hours!=-1*tcgo.Sick_Time_Hours

UPDATE tch SET tch.Is_Sick_Time_Accrual=1
FROM #impacted_employees ic
JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Adjusted_From_Id = ic.Timecard_Header_Id AND tch.Is_Deleted=0
JOIN CapsPay.Cl_Client cl ON cl.Client_Id = ic.Client_Id AND cl.Is_Deleted=0
WHERE cl.Is_Sick_Time_Accrual=1 AND ISNULL(tch.Is_Sick_Time_Accrual,0)=0
	   
UPDATE tcg SET tcg.Sick_Time_Hours=-1*tcgo.Sick_Time_Hours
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
       AND tch.Timecard_Type_Id = 5
	   AND tcha.Is_Negative_Adjustment=1
	   AND tcg.Sick_Time_Hours!=-1*tcgo.Sick_Time_Hours

DECLARE @V_Ssn_List VARCHAR(MAX)
SELECT @V_Ssn_List=STUFF((SELECT DISTINCT CONCAT(',',ssn) FROM #impacted_employees FOR XML PATH('')),1,1,'')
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