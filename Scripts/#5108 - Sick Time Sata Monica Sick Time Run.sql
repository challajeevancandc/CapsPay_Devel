IF OBJECT_ID('tempdb..#tmp_impcated_gross_ids') IS NOT NULL
DROP TABLE #tmp_impcated_gross_ids

SELECT DISTINCT ps.Eor_Employee_Id,ig.Client_Id,ps.Ssn,cl.Am_Customer_Num,cl.Client_Name
#tmp_impcated_gross_ids
FROM CapsPay.Ps_Pay_Sheet ps
JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0
JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id AND tcg.Is_Deleted=0
JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted=0
JOIN CapsPay.Cl_Project_Location projloc ON projloc.Project_Location_Id = tcg.Project_Location_Id AND projloc.Is_Deleted=0
JOIN CapsPay.Cl_Client cl ON cl.Client_Id = ig.Client_Id AND cl.Is_Deleted=0
WHERE ps.Is_Deleted=0 AND ig.Is_Sent_To_Accounting=1
AND projloc.Zip IN ('90402','90401','90403','90404','90405')
AND YEAR(ig.Pay_Date) IN (2017,2018)

IF OBJECT_ID('tempdb..#tmp_impacted_employee_list') IS NOT NULL
DROP TABLE #tmp_impacted_employee_list
CREATE TABLE #tmp_impacted_employee_list(eor_employee_id BIGINT)

INSERT INTO #tmp_impacted_employee_list
SELECT DISTINCT Eor_Employee_Id FROM #tmp_impcated_gross_ids


EXEC CapsPay.usp_sick_time_process_data_repair_sm @P_Invoice_Group_Ids = NULL , 
                                               @P_Rerun_Start_Date = '01/01/2014' ,  
                                               @P_Rerun_End_Date = '12/31/2014' ,    
                                               @P_SSN = NULL,               
                                               @P_Client_Id = NULL ,         
                                               @P_Is_Delete_Data = 1,
											   @P_YE_Process=1
GO
EXEC CapsPay.usp_sick_time_process_data_repair_sm @P_Invoice_Group_Ids = NULL , 
                                               @P_Rerun_Start_Date = '01/01/2015' ,  
                                               @P_Rerun_End_Date = '12/31/2015' ,    
                                               @P_SSN = NULL,               
                                               @P_Client_Id = NULL ,         
                                               @P_Is_Delete_Data = 0,
											   @P_YE_Process=1    
GO
EXEC CapsPay.usp_sick_time_process_data_repair_sm @P_Invoice_Group_Ids = NULL , 
                                               @P_Rerun_Start_Date = '01/01/2016' ,  
                                               @P_Rerun_End_Date = '12/31/2016' ,    
                                               @P_SSN = NULL,               
                                               @P_Client_Id = NULL ,         
                                               @P_Is_Delete_Data = 0,
											   @P_YE_Process=1    
GO
EXEC CapsPay.usp_sick_time_process_data_repair_sm @P_Invoice_Group_Ids = NULL , 
                                               @P_Rerun_Start_Date = '01/01/2017' ,  
                                               @P_Rerun_End_Date = '12/31/2017' ,    
                                               @P_SSN = NULL ,               
                                               @P_Client_Id = NULL ,         
                                               @P_Is_Delete_Data = 0,
											   @P_YE_Process=1    
GO
EXEC CapsPay.usp_sick_time_process_data_repair_sm @P_Invoice_Group_Ids = NULL , 
                                               @P_Rerun_Start_Date = '01/01/2018' ,  
                                               @P_Rerun_End_Date = '07/22/2018' ,
                                               @P_SSN = NULL ,               
                                               @P_Client_Id = NULL ,         
                                               @P_Is_Delete_Data = 0,
											   @P_YE_Process=1
GO

DELETE FROM CapsPay.Sick_Time_Accrual_Processed_Data WHERE Employee_Accrual_Id IN (
SELECT DISTINCT sp.Employee_Accrual_Id
FROM CapsPay.Sick_Time_Accrual_Processed_Data_Santa_Monica spsm
JOIN CapsPay.Sick_Time_Accrual_Processed_Data sp ON sp.Eor_Employee_Id = spsm.Eor_Employee_Id
AND sp.Client_Id = spsm.Client_Id AND sp.rule_id = spsm.rule_id
WHERE spsm.rule_id IN (1,14))




INSERT INTO CapsPay.Sick_Time_Accrual_Processed_Data (   Client_Id ,
                                                 Eor_Employee_Id ,
                                                 Work_State ,
                                                 City ,
                                                 Total_Worked_Hours ,
                                                 Total_Sick_Time_Availble ,
                                                 Total_Sick_Time_Taken ,
                                                 Last_Worked_Date ,
                                                 Last_Paid_Date ,
                                                 Rehire_Date ,
                                                 Last_Run_Date ,
                                                 Num_Worked_Days ,
                                                 Is_Eligible ,
                                                 prev_year_sick_time_available ,
                                                 partial_hours ,
                                                 rule_id ,
                                                 is_deleted ,
                                                 processed_week_number ,
                                                 tmp_id
                                             )
SELECT sp.Client_Id ,
                   sp.Eor_Employee_Id ,
                   sp.Work_State ,
                   sp.City ,
                   sp.Total_Worked_Hours ,
                   sp.Total_Sick_Time_Availble ,
                   sp.Total_Sick_Time_Taken ,
                   sp.Last_Worked_Date ,
                   sp.Last_Paid_Date AS Last_Paid_Date ,
                   sp.Rehire_Date ,
                   sp.Last_Run_Date ,
                   sp.Num_Worked_Days ,
                   sp.Is_Eligible ,
                   sp.prev_year_sick_time_available ,
                   sp.partial_hours ,
                   sp.rule_id ,
                   sp.is_deleted ,
                   365,null
FROM   CapsPay.Sick_Time_Accrual_Processed_Data_Santa_Monica sp
WHERE  sp.Last_Run_Date=CONVERT(DATE,GETDATE())
AND sp.rule_id IN (1,14)


IF OBJECT_ID('tempdb..#tmp_hist_records') IS NOT NULL
DROP TABLE #tmp_hist_records
SELECT   isph.Client_Id ,
         isph.Eor_Employee_Id ,
         isph.rule_id ,
         MAX(isph.Processeed_History_Id) AS Processeed_History_Id
INTO     #tmp_hist_records
FROM     CapsPay.Sick_Time_Accrual_Processed_History_Data isph
GROUP BY isph.Client_Id ,
         isph.Eor_Employee_Id ,
         isph.rule_id

INSERT INTO CapsPay.Sick_Time_Accrual_Processed_History_Data (   Client_Id ,
                                                                 Eor_Employee_Id ,
                                                                 Work_State ,
                                                                 City ,
                                                                 Total_Worked_Hours ,
                                                                 Total_Sick_Time_Availble ,
                                                                 Total_Sick_Time_Taken ,
                                                                 Last_Worked_Date ,
                                                                 Last_Paid_Date ,
                                                                 Rehire_Date ,
                                                                 Last_Run_Date ,
                                                                 Num_Worked_Days ,
                                                                 Is_Eligible ,
                                                                 prev_year_sick_time_available ,
                                                                 partial_hours ,
                                                                 rule_id ,
                                                                 is_deleted ,
                                                                 processed_week_number
                                                             )
SELECT sp.Client_Id ,
                   sp.Eor_Employee_Id ,
                   sp.Work_State ,
                   sp.City ,
                   sp.Total_Worked_Hours ,
                   sp.Total_Sick_Time_Availble ,
                   sp.Total_Sick_Time_Taken ,
                   sp.Last_Worked_Date ,
                   sp.Last_Paid_Date AS Last_Paid_Date ,
                   sp.Rehire_Date ,
                   sp.Last_Run_Date ,
                   sp.Num_Worked_Days ,
                   sp.Is_Eligible ,
                   sp.prev_year_sick_time_available ,
                   sp.partial_hours ,
                   sp.rule_id ,
                   sp.is_deleted ,
                   365
FROM   CapsPay.Sick_Time_Accrual_Processed_Data sp
WHERE  NOT EXISTS (   SELECT 1
                          FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data sph
                                 JOIN #tmp_hist_records AS b ON b.Processeed_History_Id = sph.Processeed_History_Id
                          WHERE  sph.Last_Run_Date >= '07/23/2018'
                                 AND sph.Client_Id = sp.Client_Id
                                 AND sph.Eor_Employee_Id = sp.Eor_Employee_Id
                                 AND sph.rule_id = sp.rule_id
                      )
					  AND sp.Last_Run_Date>='07/23/2018'
GO