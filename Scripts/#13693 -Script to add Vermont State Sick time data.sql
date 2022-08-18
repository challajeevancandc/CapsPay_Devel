DECLARE @sickruleid INT =
        (
            SELECT Rule_Id
            FROM CapsPay.Sick_Time_Accrual_Rule
            WHERE State = 'VT'
                  AND Is_Deleted = 0
				  --AND Rule_Id=1
        );
DECLARE @startDate DATE = '01/01/2017';
DECLARE @endDate DATE
    = DATEADD(
                 DAY,
                 IIF(DATENAME(WEEKDAY, GETDATE()) = 'Saturday',
                     -6,
                     IIF(DATENAME(WEEKDAY, GETDATE()) = 'Sunday',
                         -7,
                         IIF(DATENAME(WEEKDAY, GETDATE()) = 'Monday',
                             -1,
                             IIF(DATENAME(WEEKDAY, GETDATE()) = 'Tuesday',
                                 -2,
                                 IIF(DATENAME(WEEKDAY, GETDATE()) = 'Wednesday',
                                     -3,
                                     IIF(DATENAME(WEEKDAY, GETDATE()) = 'Thursday',
                                         -4,
                                         IIF(DATENAME(WEEKDAY, GETDATE()) = 'Friday', -5, 8))))))),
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
      AND tcg.Work_State = 'VT'
      AND YEAR(ig.Pay_Date) >= 2017
	  AND MONTH(ig.Pay_Date) >=1
      AND ig.Is_Sent_To_Accounting = 1
      AND cl.Is_Sick_Time_Accrual = 1
	  --AND cl.Client_Sick_Time_Pool_Id=5 /*BMP*/
      --AND cl.Client_Sick_Time_Pool_Id IS NULL 
      --AND ps.Eor_Employee_Id = 1821306 
      --AND tcg.Work_Start_Date >= @startDate
	 
GROUP BY IIF(ig.Eor_Id = 1, 'CAPS', 'PAI'),
         cl.Am_Customer_Num,
         LEFT(ps.Ssn, 4),
         ps.Last_Name,
         ps.First_Name,
         cl.Client_Id,
         ps.Eor_Employee_Id,
         cl.Client_Sick_Time_Pool_Id;

DELETE FROM  CapsPay.Sick_Time_Accrual_Caps_Weekly_Data_Repair;
DELETE FROM  CapsPay.Sick_Time_Accrual_Processed_Data_Repair;
DELETE FROM  CapsPay.Sick_Time_Accrual_Processed_History_Data_Repair;
DELETE FROM  CapsPay.Pool_Sick_Time_Accrual_Processed_Data_Repair;
DELETE FROM  CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data_Repair;

--SELECT COUNT(*) FROM  CapsPay.Sick_Time_Accrual_Caps_Weekly_Data_Repair;
--SELECT COUNT(*) FROM  CapsPay.Sick_Time_Accrual_Processed_Data_Repair;
--SELECT COUNT(*) FROM  CapsPay.Sick_Time_Accrual_Processed_History_Data_Repair;
--SELECT COUNT(*) FROM  CapsPay.Pool_Sick_Time_Accrual_Processed_Data_Repair;
--SELECT COUNT(*) FROM  CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data_Repair;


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

--SELECT * FROM #tmp_impacted_employee_list

--/*
IF OBJECT_ID('tempdb..#yeprocess') IS NOT NULL
    DROP TABLE #yeprocess;

SELECT 1 AS yeprocess
INTO #yeprocess;

PRINT 'start date';
PRINT @startDate;
PRINT 'end date';
PRINT @endDate;
PRINT 'Starting sp..'
EXEC CapsPay.usp_sick_time_process_data_repair @P_Invoice_Group_Ids = NULL,
                                               @P_Rerun_Start_Date = @startDate,
                                               @P_Rerun_End_Date = '12/31/2017',
                                               @P_Is_Delete_Data = 1; /* Will reset tables , it should be only be applied for the first execution*/

PRINT 'Ending sp..'

PRINT 'Starting sp1..'
EXEC CapsPay.usp_sick_time_process_data_repair @P_Invoice_Group_Ids = NULL,
                                               @P_Rerun_Start_Date = '01/01/2018',
                                               @P_Rerun_End_Date = '12/31/2018',
                                               @P_Is_Delete_Data = 0; 
PRINT 'Ending sp1..'

PRINT 'Starting sp2..'
EXEC CapsPay.usp_sick_time_process_data_repair @P_Invoice_Group_Ids = NULL,
                                               @P_Rerun_Start_Date = '01/01/2019',
                                               @P_Rerun_End_Date = '12/31/2019',
                                               @P_Is_Delete_Data = 0; 

PRINT 'Ending sp2..'

PRINT 'Starting sp3..'
EXEC CapsPay.usp_sick_time_process_data_repair @P_Invoice_Group_Ids = NULL,
                                               @P_Rerun_Start_Date = '01/01/2020',
                                               @P_Rerun_End_Date = '12/31/2020',
                                               @P_Is_Delete_Data = 0;
PRINT 'Ending sp3..'

PRINT 'Starting sp4..'
EXEC CapsPay.usp_sick_time_process_data_repair @P_Invoice_Group_Ids = NULL,
                                               @P_Rerun_Start_Date = '01/01/2021',
                                               @P_Rerun_End_Date = '12/31/2021',
                                               @P_Is_Delete_Data = 0;
PRINT 'Ending sp4..'

PRINT 'Starting sp5..'
EXEC CapsPay.usp_sick_time_process_data_repair @P_Invoice_Group_Ids = NULL,
                                               @P_Rerun_Start_Date = '01/01/2022',
                                               @P_Rerun_End_Date = @endDate,
                                               @P_Is_Delete_Data = 0;
PRINT 'Ending sp5..'

--SELECT * FROM CapsPay.Sick_Time_Accrual_Processed_Data_Repair WHERE Work_State = 'MI'

UPDATE sp set
        sp.Total_Worked_Hours=spr.Total_Worked_Hours,
        sp.Total_Sick_Time_Availble=spr.Total_Sick_Time_Availble,
        sp.Total_Sick_Time_Taken=spr.Total_Sick_Time_Taken,
        sp.Last_Worked_Date=spr.Last_Worked_Date,
        sp.Last_Paid_Date=spr.Last_Paid_Date,
        sp.Rehire_Date=spr.Rehire_Date,
        sp.Last_Run_Date=spr.Last_Run_Date,
        sp.Num_Worked_Days=spr.Num_Worked_Days,
        sp.Is_Eligible=spr.Is_Eligible,
        sp.prev_year_sick_time_available=spr.prev_year_sick_time_available,
        sp.partial_hours=spr.partial_hours,
        sp.is_deleted=spr.is_deleted,
        sp.processed_week_number=spr.processed_week_number,
        sp.tmp_id=spr.tmp_id,
        sp.All_Years_Worked_Hours=spr.All_Years_Worked_Hours,
        sp.First_Worked_Date=spr.First_Worked_Date
FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
JOIN CapsPay.Sick_Time_Accrual_Processed_Data_Repair spr ON sp.Eor_Employee_Id=spr.Eor_Employee_Id
AND sp.Client_Id=spr.Client_Id AND sp.rule_id=spr.rule_id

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
SELECT      
	spr.Client_Id,
    spr.Eor_Employee_Id,
    spr.Work_State,
    spr.City,
    spr.Total_Worked_Hours,
    spr.Total_Sick_Time_Availble,
    spr.Total_Sick_Time_Taken,
    spr.Last_Worked_Date,
    spr.Last_Paid_Date,
    spr.Rehire_Date,
    spr.Last_Run_Date,
    spr.Num_Worked_Days,
    spr.Is_Eligible,
    spr.prev_year_sick_time_available,
    spr.partial_hours,
    spr.rule_id,
    spr.is_deleted,
    spr.processed_week_number,
    spr.tmp_id,
    spr.All_Years_Worked_Hours,
    spr.First_Worked_Date,
    NULL AS Am_Customer_Num,
    0	 AS Is_Covid_Sick_Time,
    NULL AS Pay_Type_Id,
    NULL AS Employee_Work_Type,
    NULL AS Verbiage
FROM CapsPay.Sick_Time_Accrual_Processed_Data_Repair spr
LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_Data sp ON sp.Eor_Employee_Id = spr.Eor_Employee_Id
AND sp.Client_Id = spr.Client_Id AND sp.rule_id = spr.rule_id
WHERE sp.Employee_Accrual_Id IS NULL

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
FROM CapsPay.Sick_Time_Accrual_Processed_Data spd 
WHERE spd.rule_id = @sickruleid
AND CAST(Last_Run_Date AS DATE) = CAST(GETDATE() AS DATE)

UPDATE sp set
        sp.Total_Worked_Hours=spr.Total_Worked_Hours,
        sp.Total_Sick_Time_Availble=spr.Total_Sick_Time_Availble,
        sp.Total_Sick_Time_Taken=spr.Total_Sick_Time_Taken,
        sp.Last_Worked_Date=spr.Last_Worked_Date,
        sp.Last_Paid_Date=spr.Last_Paid_Date,
        sp.Rehire_Date=spr.Rehire_Date,
        sp.Last_Run_Date=spr.Last_Run_Date,
        sp.Num_Worked_Days=spr.Num_Worked_Days,
        sp.Is_Eligible=spr.Is_Eligible,
        sp.prev_year_sick_time_available=spr.prev_year_sick_time_available,
        sp.partial_hours=spr.partial_hours,
        sp.is_deleted=spr.is_deleted,
        sp.processed_week_number=spr.processed_week_number,
        sp.tmp_id=spr.tmp_id,
        sp.All_Years_Worked_Hours=spr.All_Years_Worked_Hours,
        sp.First_Worked_Date=spr.First_Worked_Date
FROM CapsPay.Pool_Sick_Time_Accrual_Processed_Data sp
JOIN CapsPay.Pool_Sick_Time_Accrual_Processed_Data_Repair spr ON sp.Eor_Employee_Id=spr.Eor_Employee_Id
AND sp.Client_Sick_Time_Pool_Id=spr.Client_Sick_Time_Pool_Id AND sp.rule_id=spr.rule_id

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
SELECT  spr.Client_Sick_Time_Pool_Id,
        spr.Eor_Employee_Id,
        spr.Work_State,
        spr.City,
        spr.Total_Worked_Hours,
        spr.Total_Sick_Time_Availble,
        spr.Total_Sick_Time_Taken,
        spr.Last_Worked_Date,
        spr.Last_Paid_Date,
        spr.Rehire_Date,
        spr.Last_Run_Date,
        spr.Num_Worked_Days,
        spr.Is_Eligible,
        spr.prev_year_sick_time_available,
        spr.partial_hours,
        spr.rule_id,
        spr.is_deleted,
        spr.processed_week_number,
        spr.tmp_id,
        spr.All_Years_Worked_Hours,
        spr.First_Worked_Date
FROM CapsPay.Pool_Sick_Time_Accrual_Processed_Data_Repair spr
LEFT JOIN CapsPay.Pool_Sick_Time_Accrual_Processed_Data sp ON sp.Eor_Employee_Id = spr.Eor_Employee_Id
AND sp.Client_Sick_Time_Pool_Id = spr.Client_Sick_Time_Pool_Id AND sp.rule_id = spr.rule_id
WHERE sp.Pool_Accrual_Id IS NULL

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
FROM CapsPay.Pool_Sick_Time_Accrual_Processed_Data psd
WHERE rule_id = @sickruleid
AND CAST(Last_Run_Date AS DATE) = CAST(GETDATE() AS DATE)
AND Client_Sick_Time_Pool_Id IS NOT NULL
