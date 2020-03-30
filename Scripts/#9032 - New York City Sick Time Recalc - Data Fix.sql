DELETE FROM CapsPay.Sick_Time_Accrual_Caps_Weekly_Data_Repair;
DELETE FROM CapsPay.Sick_Time_Accrual_Processed_Data_Repair;
DELETE FROM CapsPay.Sick_Time_Accrual_Processed_History_Data_Repair;

DELETE FROM CapsPay.Pool_Sick_Time_Accrual_Processed_Data_Repair;
DELETE FROM CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data_Repair;

IF OBJECT_ID('tempdb..#tmp_impcated_gross_ids') IS NOT NULL
DROP TABLE #tmp_impcated_gross_ids;

SELECT *
INTO #tmp_impcated_gross_ids
FROM (
SELECT DISTINCT NULL AS Client_Sick_Time_Pool_Id, sw.Client_Id,sw.Eor_Employee_Id,sw.rule_id
FROM CAPSPAYPROD.Caps_Pay_Payroll_Prod.CapsPay.Sick_Time_Accrual_Processed_Data sw
JOIN CAPSPAYPROD.Caps_Pay_Payroll_Prod.capspay.cl_client cl ON sw.client_id=cl.client_id
WHERE sw.rule_id=5 AND sw.Is_Deleted=0 AND cl.client_parent_id=8447
) AS a

IF OBJECT_ID('tempdb..#tmp_impacted_employee_list') IS NOT NULL
DROP TABLE #tmp_impacted_employee_list;

CREATE TABLE #tmp_impacted_employee_list(eor_employee_id BIGINT,client_id INT,rule_id INT, Client_Sick_Time_Pool_Id INT);

INSERT INTO #tmp_impacted_employee_list
SELECT Eor_Employee_Id,Client_Id,rule_id,Client_Sick_Time_Pool_Id FROM #tmp_impcated_gross_ids;

If OBJECT_ID('tempdb..#yeprocess') is not null
drop table #yeprocess;

SELECT 1 AS yeprocess
INTO #yeprocess

EXEC CapsPay.usp_sick_time_process_data_repair @P_Invoice_Group_Ids = NULL , 
                                               @P_Rerun_Start_Date = '01/01/2014' ,  
                                               @P_Rerun_End_Date = '12/31/2014' ,          
                                               @P_Is_Delete_Data = 1
GO
EXEC CapsPay.usp_sick_time_process_data_repair @P_Invoice_Group_Ids = NULL , 
                                               @P_Rerun_Start_Date = '01/01/2015' ,  
                                               @P_Rerun_End_Date = '12/31/2015' ,             
                                               @P_Is_Delete_Data = 0
GO
EXEC CapsPay.usp_sick_time_process_data_repair @P_Invoice_Group_Ids = NULL , 
                                               @P_Rerun_Start_Date = '01/01/2016' ,  
                                               @P_Rerun_End_Date = '12/31/2016' ,             
                                               @P_Is_Delete_Data = 0
GO
EXEC CapsPay.usp_sick_time_process_data_repair @P_Invoice_Group_Ids = NULL , 
                                               @P_Rerun_Start_Date = '01/01/2017' ,  
                                               @P_Rerun_End_Date = '12/31/2017' ,             
                                               @P_Is_Delete_Data = 0
GO
EXEC CapsPay.usp_sick_time_process_data_repair @P_Invoice_Group_Ids = NULL , 
                                               @P_Rerun_Start_Date = '01/01/2018' ,  
                                               @P_Rerun_End_Date = '12/31/2018' ,         
                                               @P_Is_Delete_Data = 1
GO
EXEC CapsPay.usp_sick_time_process_data_repair @P_Invoice_Group_Ids = NULL , 
                                               @P_Rerun_Start_Date = '01/01/2019' ,  
                                               @P_Rerun_End_Date = '12/31/2019' ,
                                               @P_Is_Delete_Data = 0
GO
EXEC CapsPay.usp_sick_time_process_data_repair @P_Invoice_Group_Ids = NULL , 
                                               @P_Rerun_Start_Date = '01/01/2020' ,  
                                               @P_Rerun_End_Date = '03/22/2020' ,
                                               @P_Is_Delete_Data = 0
GO

DELETE FROM CapsPay.Sick_Time_Accrual_Processed_Data
WHERE Employee_Accrual_Id IN (SELECT sp.Employee_Accrual_Id
FROM CapsPay.Cl_Client cl
JOIN CapsPay.Sick_Time_Accrual_Processed_Data sp ON sp.Client_Id = cl.Client_Id
WHERE cl.Client_Parent_Id=8447 AND sp.rule_id=5)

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
    First_Worked_Date
)
SELECT     Client_Id,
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
FROM CapsPay.Sick_Time_Accrual_Processed_Data_Repair
WHERE rule_id=5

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
    First_Worked_Date
FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
JOIN CapsPay.Cl_Client cl ON cl.Client_Id = sp.Client_Id
WHERE sp.rule_id=5 AND cl.Client_Parent_Id=8447