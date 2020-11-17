IF OBJECT_ID('tempdb..#tmp_sick') IS NOT NULL
DROP TABLE #tmp_sick;

IF OBJECT_ID('tempdb..#tmp_pool_sick') IS NOT NULL
DROP TABLE #tmp_pool_sick;

SELECT DISTINCT cl.Client_Name AS ClientName,cl.Am_Customer_Num AS AmCustomerNum,RIGHT(empm.SSN,4) AS last4SSN,emp.eor_employee_id,empm.First_Name AS FirstName,empm.Last_Name AS LastName,IIF(cl.Eor_Id=1,'Caps','PAI') AS Eor,sp.Employee_Accrual_Id
INTO #tmp_sick
FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
JOIN CapsPay.Cl_Client cl ON cl.Client_Id = sp.Client_Id AND cl.Is_Deleted=0
JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = sp.Eor_Employee_Id AND emp.Is_Deleted=0
JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id AND empm.Is_Deleted=0
WHERE sp.rule_id=5 AND ISNULL(sp.Is_Eligible,0)=0 AND cl.Client_Sick_Time_Pool_Id IS NULL
ORDER BY Eor,AmCustomerNum,last4SSN,FirstName,LastName


SELECT sickpool.Pool_Name SickPoolName,RIGHT(empm.SSN,4) AS last4SSN,emp.eor_employee_id,empm.First_Name AS FirstName,empm.Last_Name AS LastName,IIF(emp.Eor_Id=1,'Caps','PAI') AS Eor,sp.Pool_Accrual_Id
INTO #tmp_pool_sick
FROM CapsPay.Pool_Sick_Time_Accrual_Processed_Data sp
JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = sp.Eor_Employee_Id AND emp.Is_Deleted=0
JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id AND empm.Is_Deleted=0
JOIN CapsPay.Cl_Client_Sick_Time_Pool sickpool ON sickpool.Client_Sick_Time_Pool_Id = sp.Client_Sick_Time_Pool_Id
WHERE sp.rule_id=5 AND ISNULL(sp.Is_Eligible,0)=0
ORDER BY Eor,sickpool.Pool_Name,last4SSN,FirstName,LastName

UPDATE sp SET sp.Is_Eligible=1
FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
JOIN #tmp_sick sick ON sick.Employee_Accrual_Id = sp.Employee_Accrual_Id


UPDATE sp SET sp.Is_Eligible=1
FROM CapsPay.Pool_Sick_Time_Accrual_Processed_Data sp
JOIN #tmp_pool_sick poolsick ON poolsick.Pool_Accrual_Id = sp.Pool_Accrual_Id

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
    First_Worked_Date
)
SELECT sp.Client_Id,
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
FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
JOIN #tmp_sick sick ON sick.Employee_Accrual_Id = sp.Employee_Accrual_Id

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
JOIN #tmp_pool_sick poolsick ON poolsick.Pool_Accrual_Id = sp.Pool_Accrual_Id

/*
SELECT sp.ClientName,sp.AmCustomerNum,sp.last4SSN,emptype.Employee_Type,sp.FirstName,sp.LastName,sp.Eor
FROM #tmp_sick sp
JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = sp.Eor_Employee_Id AND emp.Is_Deleted=0
LEFT JOIN CapsPay.Aa_Employee_Type emptype ON emptype.Employee_Type_Id = emp.Employee_Type_Id

SELECT sp.SickPoolName,sp.last4SSN,emptype.Employee_Type,sp.FirstName,sp.LastName,sp.Eor
FROM #tmp_pool_sick sp
JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = sp.Eor_Employee_Id AND emp.Is_Deleted=0
LEFT JOIN CapsPay.Aa_Employee_Type emptype ON emptype.Employee_Type_Id = emp.Employee_Type_Id
*/