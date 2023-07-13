UPDATE sp
SET sp.Total_Worked_Hours = 551.500000,
    sp.Total_Sick_Time_Availble = 18.383336,
    sp.Total_Sick_Time_Taken = 19.310000,
    sp.prev_year_sick_time_available = 0.683333,
	sp.Last_Run_Date=GETDATE()	
FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
WHERE sp.Eor_Employee_Id = 1918306
      AND sp.rule_id = 1
      AND Client_Id = 15534;


UPDATE sp
SET sp.Total_Worked_Hours = 551.500000,
    sp.Total_Sick_Time_Availble = 21.216667,
    sp.Total_Sick_Time_Taken = 19.310000,
    sp.prev_year_sick_time_available = 0.683333,
	sp.Last_Run_Date=GETDATE()
FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
WHERE sp.Eor_Employee_Id = 1918306
      AND sp.rule_id = 8
      AND Client_Id = 15534;


INSERT INTO CapsPay.Sick_Time_Accrual_Processed_History_Data
(
    Client_Id,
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
    First_Worked_Date,
    Am_Customer_Num,
    Is_Covid_Sick_Time,
    Pay_Type_Id,
    Employee_Work_Type,
    Verbiage
)
SELECT 
    Client_Id,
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
    First_Worked_Date,
    Am_Customer_Num,
    Is_Covid_Sick_Time,
    Pay_Type_Id,
    Employee_Work_Type,
    Verbiage
	FROM CapsPay.Sick_Time_Accrual_Processed_Data
	WHERE Last_Run_Date=CONVERT(DATE,GETDATE())

