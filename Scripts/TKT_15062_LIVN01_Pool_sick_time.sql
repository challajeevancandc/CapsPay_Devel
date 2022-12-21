/*
SELECT cl.client_sick_time_pool_id, cl.Client_Id,cl.Client_Name,cl.Am_Customer_Num,sp.rule_id,sr.Rule_Name,SUM(sp.Total_Sick_Time_Availble)
FROM CapsPay.Cl_Client cl
JOIN CapsPay.Sick_Time_Accrual_Processed_Data sp ON sp.Client_Id = cl.Client_Id AND sp.is_deleted= 0
JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id = sp.rule_id
WHERE cl.Am_Customer_Num LIKE 'LIVN02%'
GROUP BY cl.client_sick_time_pool_id, cl.Client_Id,cl.Client_Name,cl.Am_Customer_Num,sp.rule_id,sr.Rule_Name,cl.Client_Billing_Pool_Id
*/


INSERT INTO CapsPay.Pool_Sick_Time_Accrual_Processed_Data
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
    tmp_id,
    All_Years_Worked_Hours,
    First_Worked_Date
)
SELECT 	
    11 AS Client_Sick_Time_Pool_Id,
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
    First_Worked_Date
FROM CapsPay.Sick_Time_Accrual_Processed_Data  (NOLOCK)
WHERE Client_Id = 13106
and rule_id not in (27,28,29,30)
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
SELECT 
    11 AS Client_Sick_Time_Pool_Id,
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
FROM CapsPay.Sick_Time_Accrual_Processed_History_Data  (NOLOCK)
WHERE Client_Id = 13106
and rule_id not in (27,28,29,30)
GO

--DELETE FROM CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data
--WHERE Client_Sick_Time_Pool_Id = 11


