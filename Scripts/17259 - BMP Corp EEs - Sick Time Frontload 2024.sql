UPDATE sp SET sp.prev_year_sick_time_available=0,sp.Last_Run_Date=GETDATE()
FROM CapsPay.Pool_Sick_Time_Accrual_Processed_Data sp
WHERE sp.Eor_Employee_Id IN (1610058
,1633179
,1907983
,1930701
,1940783
) AND sp.rule_id=1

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
WHERE sp.Eor_Employee_Id IN (1610058
,1633179
,1907983
,1930701
,1940783
) AND sp.rule_id=1


UPDATE sp SET sp.prev_year_sick_time_available=0,sp.Last_Run_Date=GETDATE()
FROM CapsPay.Pool_Sick_Time_Accrual_Processed_Data sp
WHERE sp.rule_id=1
AND sp.Eor_Employee_Id IN (1492356,
1492365,
1492426,
1492463,
1492480,
1492588,
1492608,
1492728,
1492737,
1492750,
1492819,
1492870,
1492914,
1492981,
1492987,
1493026,
1496153,
1508126,
1518465,
1525571,
1526612,
1537928,
1554678,
1579011,
1608673,
1623662,
1633351,
1678822,
1704201,
1741214,
1763454,
1817906,
1829306,
1830598,
1870018,
1871684,
1877385,
1878311,
1890525)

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
WHERE sp.Eor_Employee_Id IN (1492356,
1492365,
1492426,
1492463,
1492480,
1492588,
1492608,
1492728,
1492737,
1492750,
1492819,
1492870,
1492914,
1492981,
1492987,
1493026,
1496153,
1508126,
1518465,
1525571,
1526612,
1537928,
1554678,
1579011,
1608673,
1623662,
1633351,
1678822,
1704201,
1741214,
1763454,
1817906,
1829306,
1830598,
1870018,
1871684,
1877385,
1878311,
1890525) AND sp.rule_id=1


SELECT *
FROM CapsPay.Pool_Sick_Time_Accrual_Processed_Data sp
WHERE sp.rule_id=1
AND sp.Eor_Employee_Id IN (1492512,
1492613,
1492872,
1492994,
1550436,
1612344,
1806929,
1811174,
1851145,
1857183,
1864629,
1868599,
1875653,
1891550,
1906761)



UPDATE sp SET sp.Is_Eligible=1,sp.Last_Run_Date=GETDATE()
FROM CapsPay.Pool_Sick_Time_Accrual_Processed_Data sp
WHERE sp.rule_id=1
AND sp.Eor_Employee_Id = 1811174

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
WHERE sp.Eor_Employee_Id = 1811174