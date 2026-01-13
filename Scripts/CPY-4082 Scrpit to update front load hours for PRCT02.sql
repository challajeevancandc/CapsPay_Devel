/*
SELECT
    Client_Sick_Time_Pool_Id,
    Parent_Client_Org_Id,
    Client_Parent_Id,
    *
FROM
    CapsPay.Cl_Client
WHERE
    Am_Customer_Num = 'PRCT02';


SELECT
    Front_Load_All_Employees,
    *
FROM
    CapsPay.Client_Sick_Time_Accrual_Rule
WHERE
    Client_Id = 12304;




SELECT
    *
FROM
    CapsPay.Sick_Time_Accrual_Processed_Data
WHERE
    Client_Id = 12304
    AND is_deleted = 0
    AND rule_id = 1
    AND Is_Eligible = 1
    AND eor_employee_id=1930573


    
SELECT
    *
FROM
    CapsPay.Sick_Time_Accrual_Processed_History_Data
WHERE
    Client_Id = 12304
    AND is_deleted = 0
    AND rule_id = 1
    AND Is_Eligible = 1
    AND eor_employee_id=1930573
    ORDER BY 1 DESC 

    

--SELECT *
--FROM CapsPay.Sick_Time_Accrual_Processed_History_Data sp
--JOIN CapsPay.Client_Sick_Time_Accrual_Rule clsr
--ON clsr.Client_Id = sp.Client_Id
--AND clsr.Is_Deleted=0
--WHERE sp.is_deleted=0 AND sp.Eor_Employee_Id=1930573
--AND sp.rule_id=1
--ORDER BY 1 DESC 
*/

UPDATE
        sp
SET
        sp.Total_Sick_Time_Availble = clsr.Front_Load_All_Employees,
        sp.prev_year_sick_time_available = 0,
        sp.Total_Sick_Time_Taken = 0,
        sp.Last_Run_Date = GETDATE(),
        sp.Is_Eligible = 1

--SELECT *
FROM
        CapsPay.Sick_Time_Accrual_Processed_Data sp
    JOIN
        CapsPay.Client_Sick_Time_Accrual_Rule    clsr
            ON clsr.Client_Id = sp.Client_Id
               AND clsr.Sick_Time_Rule_Id = sp.rule_id
               AND clsr.Is_Deleted = 0
WHERE
        sp.is_deleted = 0
        AND sp.Client_Id = 12304
        AND sp.rule_id = 1;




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
            FROM
                CapsPay.Sick_Time_Accrual_Processed_Data
            WHERE
                Last_Run_Date = CONVERT(DATE, GETDATE())
                AND Client_Id = 12304;