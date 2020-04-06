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
SELECT DISTINCT csp.Client_Sick_Time_Pool_Id AS Client_Sick_Time_Pool_Id, cl.Client_Id,ps.Eor_Employee_Id,NULL AS rule_id
FROM CapsPay.Ps_Pay_Sheet ps
JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted=0
JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0
JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id AND pb.Is_Deleted=0
JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id AND proj.Is_Deleted=0
JOIN CapsPay.Cl_Client cl ON cl.Client_Id = proj.Client_Id AND cl.Is_Deleted=0
JOIN CapsPay.Cl_Client_Sick_Time_Pool csp ON csp.Client_Sick_Time_Pool_Id = cl.Client_Sick_Time_Pool_Id AND csp.Is_Deleted=0
WHERE ps.Is_Deleted=0 
--AND cl.Client_Name LIKE '%4wall%'
--AND csp.Client_Sick_Time_Pool_Id=9
AND csp.Pool_Name LIKE '%4WALL SICK TIME%'
AND ps.Ssn='001861107'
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
                                               @P_Is_Delete_Data = 0
GO
EXEC CapsPay.usp_sick_time_process_data_repair @P_Invoice_Group_Ids = NULL , 
                                               @P_Rerun_Start_Date = '01/01/2019' ,  
                                               @P_Rerun_End_Date = '12/31/2019' ,
                                               @P_Is_Delete_Data = 0
GO
EXEC CapsPay.usp_sick_time_process_data_repair @P_Invoice_Group_Ids = NULL , 
                                               @P_Rerun_Start_Date = '01/01/2020' ,  
                                               @P_Rerun_End_Date = '04/05/2020' ,
                                               @P_Is_Delete_Data = 0
GO

DELETE FROM CapsPay.Pool_Sick_Time_Accrual_Processed_Data
WHERE Pool_Accrual_Id IN (SELECT sp.Pool_Accrual_Id
FROM CapsPay.Pool_Sick_Time_Accrual_Processed_Data sp
JOIN CapsPay.Pool_Sick_Time_Accrual_Processed_Data_Repair spd ON spd.Client_Sick_Time_Pool_Id = sp.Client_Sick_Time_Pool_Id
AND spd.Eor_Employee_Id = sp.Eor_Employee_Id AND spd.rule_id = sp.rule_id
JOIN CapsPay.Cl_Client_Sick_Time_Pool csp ON csp.Client_Sick_Time_Pool_Id = spd.Client_Sick_Time_Pool_Id AND csp.Is_Deleted=0
WHERE csp.Pool_Name LIKE '%4WALL SICK TIME%')

DELETE FROM CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data
WHERE Pool_Processeed_History_Id IN (SELECT sp.Pool_Processeed_History_Id
FROM CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data sp
JOIN CapsPay.Pool_Sick_Time_Accrual_Processed_Data_Repair spd ON spd.Client_Sick_Time_Pool_Id = sp.Client_Sick_Time_Pool_Id
AND spd.Eor_Employee_Id = sp.Eor_Employee_Id AND spd.rule_id = sp.rule_id
JOIN CapsPay.Cl_Client_Sick_Time_Pool csp ON csp.Client_Sick_Time_Pool_Id = spd.Client_Sick_Time_Pool_Id AND csp.Is_Deleted=0
WHERE csp.Pool_Name LIKE '%4WALL SICK TIME%')

INSERT INTO CapsPay.Pool_Sick_Time_Accrual_Processed_Data
(
Client_Sick_Time_Pool_Id
,Eor_Employee_Id
,Work_State
,City
,Total_Worked_Hours
,Total_Sick_Time_Availble
,Total_Sick_Time_Taken
,Last_Worked_Date
,Last_Paid_Date
,Rehire_Date
,Last_Run_Date
,Num_Worked_Days
,Is_Eligible
,prev_year_sick_time_available
,partial_hours
,rule_id
,is_deleted
,processed_week_number
,tmp_id
,All_Years_Worked_Hours
,First_Worked_Date
)
SELECT     
sp.Client_Sick_Time_Pool_Id
,sp.Eor_Employee_Id
,sp.Work_State
,sp.City
,sp.Total_Worked_Hours
,sp.Total_Sick_Time_Availble
,sp.Total_Sick_Time_Taken
,sp.Last_Worked_Date
,sp.Last_Paid_Date
,sp.Rehire_Date
,sp.Last_Run_Date
,sp.Num_Worked_Days
,sp.Is_Eligible
,sp.prev_year_sick_time_available
,sp.partial_hours
,sp.rule_id
,sp.is_deleted
,sp.processed_week_number
,sp.tmp_id
,sp.All_Years_Worked_Hours
,sp.First_Worked_Date
FROM CapsPay.Pool_Sick_Time_Accrual_Processed_Data_Repair sp
JOIN CapsPay.Cl_Client_Sick_Time_Pool csp ON csp.Client_Sick_Time_Pool_Id = sp.Client_Sick_Time_Pool_Id AND csp.Is_Deleted=0
WHERE csp.Pool_Name LIKE '%4WALL SICK TIME%'

INSERT INTO CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data
(
Client_Sick_Time_Pool_Id
,Eor_Employee_Id
,Work_State
,City
,Total_Worked_Hours
,Total_Sick_Time_Availble
,Total_Sick_Time_Taken
,Last_Worked_Date
,Last_Paid_Date
,Rehire_Date
,Last_Run_Date
,Num_Worked_Days
,Is_Eligible
,prev_year_sick_time_available
,partial_hours
,rule_id
,is_deleted
,processed_week_number
,All_Years_Worked_Hours
,First_Worked_Date
)
SELECT sp.Client_Sick_Time_Pool_Id
,sp.Eor_Employee_Id
,sp.Work_State
,sp.City
,sp.Total_Worked_Hours
,sp.Total_Sick_Time_Availble
,sp.Total_Sick_Time_Taken
,sp.Last_Worked_Date
,sp.Last_Paid_Date
,sp.Rehire_Date
,sp.Last_Run_Date
,sp.Num_Worked_Days
,sp.Is_Eligible
,sp.prev_year_sick_time_available
,sp.partial_hours
,sp.rule_id
,sp.is_deleted
,sp.processed_week_number
,sp.All_Years_Worked_Hours
,sp.First_Worked_Date
FROM CapsPay.Pool_Sick_Time_Accrual_Processed_Data_Repair sp
JOIN CapsPay.Cl_Client_Sick_Time_Pool csp ON csp.Client_Sick_Time_Pool_Id = sp.Client_Sick_Time_Pool_Id AND csp.Is_Deleted=0
WHERE csp.Pool_Name LIKE '%4WALL SICK TIME%'