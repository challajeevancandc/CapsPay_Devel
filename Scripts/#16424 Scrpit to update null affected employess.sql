DROP TABLE IF EXISTS #test_sick_data;
SELECT *
INTO #test_sick_data
FROM CapsPay.Pool_Sick_Time_Accrual_Processed_Data
WHERE Total_Sick_Time_Availble IS NULL;

DROP TABLE IF EXISTS #previous_data;
SELECT stdata.Client_Sick_Time_Pool_Id,
       stdata.rule_id,
       stdata.Eor_Employee_Id,
       MAX(sthis.Pool_Processeed_History_Id) AS Pool_Processeed_History_Id
INTO #previous_data
FROM #test_sick_data stdata
    JOIN CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data sthis
        ON sthis.Eor_Employee_Id = stdata.Eor_Employee_Id
           AND stdata.Client_Sick_Time_Pool_Id = sthis.Client_Sick_Time_Pool_Id
           AND sthis.rule_id = stdata.rule_id
WHERE stdata.Last_Run_Date > sthis.Last_Run_Date
GROUP BY stdata.Client_Sick_Time_Pool_Id,
         stdata.rule_id,
         stdata.Eor_Employee_Id;

UPDATE sp
SET sp.Total_Worked_Hours = ISNULL(sph.Total_Worked_Hours, 0),
    sp.Total_Sick_Time_Availble = ISNULL(sph.Total_Sick_Time_Availble, 0),
    sp.Total_Sick_Time_Taken = ISNULL(sph.Total_Sick_Time_Taken, 0),
    sp.Last_Worked_Date = sph.Last_Worked_Date,
    sp.Last_Paid_Date = sph.Last_Paid_Date,
    sp.Rehire_Date = sph.Rehire_Date,
    sp.Last_Run_Date = sph.Last_Run_Date,
    sp.Num_Worked_Days = ISNULL(sph.Num_Worked_Days, 0),
    sp.Is_Eligible = ISNULL(sph.Is_Eligible, 0),
    sp.prev_year_sick_time_available = ISNULL(sph.prev_year_sick_time_available, 0),
    sp.partial_hours = ISNULL(sph.partial_hours, 0),
    sp.processed_week_number = ISNULL(sph.processed_week_number, 0),
    sp.All_Years_Worked_Hours = ISNULL(sph.All_Years_Worked_Hours, 0),
    sp.First_Worked_Date = sph.First_Worked_Date,
    --sp.Am_Customer_Num = sph.Am_Customer_Num,
    --sp.Is_Covid_Sick_Time = ISNULL(sph.Is_Covid_Sick_Time, 0),
    --sp.Pay_Type_Id = sph.Pay_Type_Id,
    --sp.Employee_Work_Type = sph.Employee_Work_Type,
    --sp.Verbiage = sph.Verbiage,
    sp.City = sph.City,
    sp.Work_State = sph.Work_State
FROM CapsPay.Pool_Sick_Time_Accrual_Processed_Data sp
    LEFT JOIN #previous_data p
        ON p.Eor_Employee_Id = sp.Eor_Employee_Id
           AND p.Client_Sick_Time_Pool_Id = sp.Client_Sick_Time_Pool_Id
           AND p.rule_id = sp.rule_id
    LEFT JOIN CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data sph
        ON p.Pool_Processeed_History_Id = sph.Pool_Processeed_History_Id
WHERE sp.Total_Sick_Time_Availble IS NULL;

UPDATE tch
SET tch.Is_Sick_Time_Processed = 0
FROM #test_sick_data t
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Eor_Employee_Id = t.Eor_Employee_Id
           AND ps.Is_Deleted = 0
           AND ps.Pay_Date = t.Last_Paid_Date
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Pa_Batch pb
        ON pb.Batch_Id = tch.Batch_Id
           AND pb.Is_Deleted = 0
    JOIN CapsPay.Cl_Project proj
        ON proj.Project_Id = pb.Project_Id
		AND proj.Is_Deleted = 0
	JOIN CapsPay.Cl_Client cl ON cl.Client_Id = proj.Client_Id AND cl.Is_Deleted=0
           AND cl.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
           


SELECT stdwee.Accrual_Data_Id
INTO #deleted_data
FROM CapsPay.Sick_Time_Accrual_Caps_Weekly_Data stdwee
    JOIN #test_sick_data t
        ON t.Eor_Employee_Id = stdwee.Eor_Employee_Id
           AND t.Client_Sick_Time_Pool_Id = stdwee.Client_Sick_Time_Pool_Id
           AND t.rule_id = stdwee.Rule_Id
           AND stdwee.is_deleted = 0
WHERE stdwee.Last_Run_Date >= t.Last_Run_Date;

DELETE FROM CapsPay.Sick_Time_Accrual_Caps_Weekly_Data
WHERE Accrual_Data_Id IN
      (
          SELECT * FROM #deleted_data
      );





EXEC CapsPay.usp_sick_time_process @P_Invoice_Group_Ids = NULL,        -- varchar(max)
                                   @P_Rerun_Start_Date = '04/24/2023', -- varchar(100)
                                   @P_Rerun_End_Date = '04/30/2023',   -- varchar(100)
                                   @P_SSN = NULL;                      -- varchar(20)


EXEC CapsPay.usp_sick_time_process @P_Invoice_Group_Ids = NULL,        -- varchar(max)
                                   @P_Rerun_Start_Date = '05/01/2023', -- varchar(100)
                                   @P_Rerun_End_Date = '05/07/2023',   -- varchar(100)
                                   @P_SSN = NULL;                      -- varchar(20)

EXEC CapsPay.usp_sick_time_process @P_Invoice_Group_Ids = NULL,        -- varchar(max)
                                   @P_Rerun_Start_Date = '05/08/2023', -- varchar(100)
                                   @P_Rerun_End_Date = '05/14/2023',   -- varchar(100)
                                   @P_SSN = NULL;                      -- varchar(20)


--SELECT std.* 
--FROM #test_sick_data st
--JOIN CapsPay.Sick_Time_Accrual_Processed_Data std 
--ON std.Employee_Accrual_Id = st.Employee_Accrual_Id
--WHERE std.Total_Sick_Time_Availble>0
