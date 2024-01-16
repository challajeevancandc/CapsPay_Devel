UPDATE sp
SET sp.Total_Sick_Time_Availble = clsr.Front_Load_Hours,
    sp.prev_year_sick_time_available = 0,
    sp.Last_Run_Date = GETDATE()
FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
    JOIN CapsPay.Client_Employee_Sick_Time_Accrual clsr
        ON clsr.Eor_Employee_Id = sp.Eor_Employee_Id
           AND clsr.Client_Id = sp.Client_Id
           AND clsr.Sick_Time_Rule_Id = sp.rule_id
           AND sp.is_deleted = 0
WHERE clsr.Is_Deleted = 0
      AND sp.Eor_Employee_Id = 1630290
      AND clsr.Is_Apply_Sick_Time = 1;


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
WHERE Eor_Employee_Id = 1630290
      AND rule_id = 1
      AND Client_Id = 11712
      AND Last_Run_Date = CONVERT(DATE, GETDATE());
