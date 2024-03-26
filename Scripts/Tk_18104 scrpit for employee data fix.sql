--"Total PYC: "-30.000000
 UPDATE sp SET sp.prev_year_sick_time_available=31.600140, last_run_date=getdate() FROM CapsPay.Pool_Sick_Time_Accrual_Processed_Data sp WHERE Client_Sick_Time_Pool_Id=7 AND Eor_Employee_Id=1482829 AND rule_id=8
GO
--"Total Worked Hours: "1708.000000
 UPDATE sp SET sp.Total_Worked_Hours=240.000000, last_run_date=getdate() FROM CapsPay.Pool_Sick_Time_Accrual_Processed_Data sp WHERE Client_Sick_Time_Pool_Id=7 AND Eor_Employee_Id=1482829 AND rule_id=8
GO
--"Total Accrued Hours: "56.933330
 UPDATE sp SET sp.Total_Sick_Time_Availble=8.000015, last_run_date=getdate() FROM CapsPay.Pool_Sick_Time_Accrual_Processed_Data sp WHERE Client_Sick_Time_Pool_Id=7 AND Eor_Employee_Id=1482829 AND rule_id=8
GO
--"Total Taken Hours: "72.000000
 UPDATE sp SET sp.Total_Sick_Time_Taken=0.000000, last_run_date=getdate() FROM CapsPay.Pool_Sick_Time_Accrual_Processed_Data sp WHERE Client_Sick_Time_Pool_Id=7 AND Eor_Employee_Id=1482829 AND rule_id=8
GO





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
SELECT sp.Client_Sick_Time_Pool_Id,
    sp.Eor_Employee_Id,
    sp.Work_State,
    sp.City,
    sp.Total_Worked_Hours,
    sp.Total_Sick_Time_Availble,
    sp.Total_Sick_Time_Taken,
    sp.Last_Worked_Date,
    sp.Last_Paid_Date,
    sp.Rehire_Date,
    sp.Last_Run_Date,
    sp.Num_Worked_Days,
    sp.Is_Eligible,
    sp.prev_year_sick_time_available,
    sp.partial_hours,
    sp.rule_id,
    sp.is_deleted,
    sp.processed_week_number,
    sp.All_Years_Worked_Hours,
    sp.First_Worked_Date
FROM CapsPay.Pool_Sick_Time_Accrual_Processed_Data sp
WHERE Last_Run_Date=CONVERT(DATE,GETDATE())
AND NOT EXISTS(SELECT 1
FROM CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data sph
WHERE Last_Run_Date=CONVERT(DATE,GETDATE())
	AND sp.Client_Sick_Time_Pool_Id=sph.Client_Sick_Time_Pool_Id
    and sp.Eor_Employee_Id=sph.Eor_Employee_Id
    and sp.rule_id=sph.rule_id
	AND (sp.Total_Worked_Hours=sph.Total_Worked_Hours
	OR sp.Total_Sick_Time_Availble=sph.Total_Sick_Time_Availble
	OR sp.Total_Sick_Time_Taken=sph.Total_Sick_Time_Taken)
	)