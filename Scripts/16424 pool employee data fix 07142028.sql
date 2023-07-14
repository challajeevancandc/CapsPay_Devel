UPDATE CapsPay.Pool_Sick_Time_Accrual_Processed_Data
SET Total_Worked_Hours = 728.000000,
    Last_Run_Date = GETDATE()
WHERE Eor_Employee_Id = 1525571
      AND Client_Sick_Time_Pool_Id = 5
      AND rule_id = 1;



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
SELECT Client_Sick_Time_Pool_Id,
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
FROM CapsPay.Pool_Sick_Time_Accrual_Processed_Data
WHERE Eor_Employee_Id = 1525571
      AND rule_id = 1
      AND Last_Run_Date = CONVERT(DATE, GETDATE());




-----------------------------------------------------------------------------------------------------------------------------------


UPDATE CapsPay.Pool_Sick_Time_Accrual_Processed_Data
SET Total_Worked_Hours = 996.000000,
    Last_Run_Date = GETDATE()
WHERE Eor_Employee_Id = 1608673
      AND Client_Sick_Time_Pool_Id = 5
      AND rule_id = 1;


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
SELECT Client_Sick_Time_Pool_Id,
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
FROM CapsPay.Pool_Sick_Time_Accrual_Processed_Data
WHERE Eor_Employee_Id = 1608673
      AND rule_id = 1
      AND Last_Run_Date = CONVERT(DATE, GETDATE());