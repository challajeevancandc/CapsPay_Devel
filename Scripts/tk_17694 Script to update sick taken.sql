UPDATE sp
SET sp.Total_Sick_Time_Taken = 0,
    sp.Last_Run_Date = GETDATE()
FROM CapsPay.Pool_Sick_Time_Accrual_Processed_Data sp
WHERE sp.Eor_Employee_Id = 1930701
      AND sp.rule_id = 1;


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
WHERE sp.Eor_Employee_Id = 1930701
      AND sp.rule_id = 1;