UPDATE sp
SET sp.Total_Worked_Hours = 1146.000000,
    sp.Total_Sick_Time_Taken = 0.000000,
    Last_Run_Date = GETDATE()
FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
WHERE Client_Id = 12914
      AND Eor_Employee_Id = 1842101
      AND rule_id = 1;
GO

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
SELECT Client_Id,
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
WHERE Eor_Employee_Id = 1842101
      AND Last_Run_Date = CONVERT(DATE, GETDATE());