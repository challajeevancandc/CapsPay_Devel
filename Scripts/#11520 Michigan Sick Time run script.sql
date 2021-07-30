DECLARE @sickruleid INT =
        (
            SELECT Rule_Id
            FROM CapsPay.Sick_Time_Accrual_Rule
            WHERE State = 'MI'
                  AND Is_Deleted = 0
        );
DECLARE @startDate DATE = '03/29/2019';
DECLARE @endDate DATE
    = DATEADD(
                 DAY,
                 IIF(DATENAME(WEEKDAY, GETDATE()) = 'Saturday',
                     -7,
                     IIF(DATENAME(WEEKDAY, GETDATE()) = 'Sunday',
                         -1,
                         IIF(DATENAME(WEEKDAY, GETDATE()) = 'Monday',
                             -2,
                             IIF(DATENAME(WEEKDAY, GETDATE()) = 'Tuesday',
                                 -3,
                                 IIF(DATENAME(WEEKDAY, GETDATE()) = 'Wednesday',
                                     -4,
                                     IIF(DATENAME(WEEKDAY, GETDATE()) = 'Thursday',
                                         -5,
                                         IIF(DATENAME(WEEKDAY, GETDATE()) = 'Friday', -6, 8))))))),
                 GETDATE()
             );
PRINT @endDate;
IF OBJECT_ID('tempdb..#report') IS NOT NULL
    DROP TABLE #report;

SELECT IIF(ig.Eor_Id = 1, 'CAPS', 'PAI') AS EOR,
       cl.Am_Customer_Num,
       LEFT(ps.Ssn, 4) AS Last4SSN,
       ps.Last_Name,
       ps.First_Name,
       SUM(tcg.Sick_Time_Hours) AS Hours,
       cl.Client_Id,
       ps.Eor_Employee_Id,
       cl.Client_Sick_Time_Pool_Id
INTO #report
FROM CapsPay.Tc_Timecard_Header tch
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
           AND ps.Is_Deleted = 0
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
           AND ig.Is_Deleted = 0
    JOIN CapsPay.Pa_Batch pb
        ON pb.Batch_Id = tch.Batch_Id
           AND pb.Is_Deleted = 0
    JOIN CapsPay.Cl_Project proj
        ON proj.Project_Id = pb.Project_Id
           AND proj.Is_Deleted = 0
    JOIN CapsPay.Cl_Client cl
        ON cl.Client_Id = proj.Client_Id
           AND cl.Is_Deleted = 0
WHERE tch.Is_Deleted = 0
      AND tcg.Work_State = 'MI'
      AND YEAR(ig.Pay_Date) >= 2014
      AND ig.Is_Sent_To_Accounting = 1
      AND cl.Is_Sick_Time_Accrual = 1
      --AND cl.Client_Sick_Time_Pool_Id IS NULL 
      --AND ps.Eor_Employee_Id = 1297929
      AND tcg.Work_Start_Date >= @startDate
GROUP BY IIF(ig.Eor_Id = 1, 'CAPS', 'PAI'),
         cl.Am_Customer_Num,
         LEFT(ps.Ssn, 4),
         ps.Last_Name,
         ps.First_Name,
         cl.Client_Id,
         ps.Eor_Employee_Id,
         cl.Client_Sick_Time_Pool_Id;

DELETE FROM CapsPay.Sick_Time_Accrual_Caps_Weekly_Data_Repair;
DELETE FROM CapsPay.Sick_Time_Accrual_Processed_Data_Repair;
DELETE FROM CapsPay.Sick_Time_Accrual_Processed_History_Data_Repair;

DELETE FROM CapsPay.Pool_Sick_Time_Accrual_Processed_Data_Repair;
DELETE FROM CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data_Repair;


IF OBJECT_ID('tempdb..#tmp_impcated_gross_ids') IS NOT NULL
    DROP TABLE #tmp_impcated_gross_ids;

SELECT DISTINCT
       Client_Sick_Time_Pool_Id,
       Client_Id,
       Eor_Employee_Id,
       @sickruleid AS rule_id
INTO #tmp_impcated_gross_ids
FROM #report;

IF OBJECT_ID('tempdb..#tmp_impacted_employee_list') IS NOT NULL
    DROP TABLE #tmp_impacted_employee_list;

CREATE TABLE #tmp_impacted_employee_list
(
    eor_employee_id BIGINT,
    client_id INT,
    rule_id INT,
    Client_Sick_Time_Pool_Id INT
);

INSERT INTO #tmp_impacted_employee_list
SELECT Eor_Employee_Id,
       Client_Id,
       rule_id,
       Client_Sick_Time_Pool_Id
FROM #tmp_impcated_gross_ids;

IF OBJECT_ID('tempdb..#yeprocess') IS NOT NULL
    DROP TABLE #yeprocess;

SELECT 1 AS yeprocess
INTO #yeprocess;

PRINT 'start date';
PRINT @startDate;
PRINT 'end date';
PRINT @endDate;
EXEC CapsPay.usp_sick_time_process_data_repair @P_Invoice_Group_Ids = NULL,
                                               @P_Rerun_Start_Date = '01/01/2019',
                                               @P_Rerun_End_Date = '12/31/2019',
                                               @P_Is_Delete_Data = 1;

EXEC CapsPay.usp_sick_time_process_data_repair @P_Invoice_Group_Ids = NULL,
                                               @P_Rerun_Start_Date = '01/01/2020',
                                               @P_Rerun_End_Date = '12/31/2020',
                                               @P_Is_Delete_Data = 0;

EXEC CapsPay.usp_sick_time_process_data_repair @P_Invoice_Group_Ids = NULL,
                                               @P_Rerun_Start_Date = '01/01/2021',
                                               @P_Rerun_End_Date = @endDate,
                                               @P_Is_Delete_Data = 0;


INSERT INTO CapsPay.Sick_Time_Accrual_Caps_Weekly_Data
(
    Client_Id,
    Eor_Employee_Id,
    Work_State,
    City,
    Worked_Hours,
    Sick_Time_Applied_Hours,
    Last_Worked_Date,
    Hire_Date,
    Rehire_Date,
    Last_Paid_Date,
    Client_Employee_Count,
    Employee_Work_Days,
    Is_Processed,
    Last_Run_Date,
    is_deleted,
    first_worked_date,
    processed_week_number,
    total_worked_hours,
    Total_Worked_Days,
    Rule_Id,
    Client_Sick_Time_Rule_Id,
    Client_Employee_Sick_Time_Accrual_Id,
    Pool_Sick_Time_Accrual_Rule_Id,
    Client_Sick_Time_Pool_Id
)
SELECT Client_Id,
    Eor_Employee_Id,
    Work_State,
    City,
    Worked_Hours,
    Sick_Time_Applied_Hours,
    Last_Worked_Date,
    Hire_Date,
    Rehire_Date,
    Last_Paid_Date,
    Client_Employee_Count,
    Employee_Work_Days,
    Is_Processed,
    Last_Run_Date,
    is_deleted,
    first_worked_date,
    processed_week_number,
    total_worked_hours,
    Total_Worked_Days,
    Rule_Id,
    Client_Sick_Time_Rule_Id,
    Client_Employee_Sick_Time_Accrual_Id,
    Pool_Sick_Time_Accrual_Rule_Id,
    Client_Sick_Time_Pool_Id
FROM CapsPay.Sick_Time_Accrual_Caps_Weekly_Data_Repair
WHERE Rule_Id=@sickruleid;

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
WHERE rule_id=@sickruleid;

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
    All_Years_Worked_Hours,
    First_Worked_Date
FROM CapsPay.Sick_Time_Accrual_Processed_Data
WHERE rule_id=@sickruleid;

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
SELECT     Client_Sick_Time_Pool_Id,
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
FROM CapsPay.Pool_Sick_Time_Accrual_Processed_Data_Repair
WHERE rule_id=@sickruleid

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
SELECT     Client_Sick_Time_Pool_Id,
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
FROM CapsPay.Pool_Sick_Time_Accrual_Processed_Data
WHERE rule_id=@sickruleid;


update CapsPay.Sick_Time_Accrual_Processed_History_Data set is_eligible=1 where eor_employee_id in (1729288) and work_state='MI' and client_id=12739

update CapsPay.Sick_Time_Accrual_Processed_Data set prev_year_sick_time_available=-86.857142,is_eligible=1 where eor_employee_id in (1757649) and work_state='MI' and client_id=12739

update CapsPay.Sick_Time_Accrual_Processed_History_Data set prev_year_sick_time_available=-86.857142,is_eligible=1 where eor_employee_id in (1757649) and work_state='MI' and client_id=12739



Select distinct IIF(cl.eor_id=1,'CAPS','PAI') as EOR,cl.am_customer_num as Am_Customer_Num,right(empm.ssn,4) as last4SSN,empm.First_Name,empm.Last_Name,
			sp.Total_Worked_Hours as WorkedHours,
			sp.Total_Sick_Time_Availble As SickTimeAccrued,
			sp.Total_Sick_Time_Taken As SickTimeTaken,
			sp.Is_Eligible As IsEligible
From CapsPay.Sick_Time_Accrual_Processed_Data sp
INNER JOIN CapsPay.Eo_Eor_Employee emp on sp.eor_employee_id=emp.eor_employee_id and emp.is_deleted=0
INNER JOIN CapsPay.Eo_Eor_Employee_Master empm on empm.Eor_Employee_Master_Id=emp.Eor_Employee_Master_Id
INNER JOIN CapsPay.Cl_Client cl on cl.client_id=sp.client_id
Where sp.work_state='MI' and cl.client_sick_time_pool_id is null;

Select distinct IIF(cl.eor_id=1,'CAPS','PAI') as EOR,sickpool.Pool_Name,right(empm.ssn,4) as last4SSN,empm.First_Name,empm.Last_Name,
			sp.Total_Worked_Hours as WorkedHours,
			sp.Total_Sick_Time_Availble As SickTimeAccrued,
			sp.Total_Sick_Time_Taken As SickTimeTaken,
			sp.Is_Eligible As IsEligible
From CapsPay.Pool_Sick_Time_Accrual_Processed_Data sp
INNER JOIN CapsPay.Eo_Eor_Employee emp on sp.eor_employee_id=emp.eor_employee_id and emp.is_deleted=0
INNER JOIN CapsPay.Eo_Eor_Employee_Master empm on empm.Eor_Employee_Master_Id=emp.Eor_Employee_Master_Id
INNER JOIN CapsPay.Cl_Client cl on cl.Client_Sick_Time_Pool_Id=sp.Client_Sick_Time_Pool_Id
INNER JOIN CapsPay.Cl_Client_Sick_Time_Pool sickpool on sickpool.Client_Sick_Time_Pool_Id=sp.Client_Sick_Time_Pool_Id
Where sp.work_state='MI' and cl.client_sick_time_pool_id is not null;