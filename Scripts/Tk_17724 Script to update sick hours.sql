UPDATE CapsPay.Sick_Time_Accrual_Processed_Data
SET prev_year_sick_time_available = 49.083412,
    Total_Worked_Hours = 10,
    Total_Sick_Time_Availble = 0.333333,
    Last_Run_Date = GETDATE()
WHERE Eor_Employee_Id = 1439044
      AND rule_id IN ( 5, 26 );

INSERT INTO CapsPay.Sick_Time_Accrual_Processed_Data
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
    tmp_id,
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
       tmp_id,
       All_Years_Worked_Hours,
       First_Worked_Date,
       Am_Customer_Num,
       Is_Covid_Sick_Time,
       Pay_Type_Id,
       Employee_Work_Type,
       Verbiage
FROM CapsPay.Sick_Time_Accrual_Processed_Data
WHERE Eor_Employee_Id = 1439044
      AND rule_id IN ( 5, 26 );