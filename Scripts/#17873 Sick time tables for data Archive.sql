DECLARE @archivedate DATE = DATEADD(YEAR, -10, GETDATE());

DROP TABLE IF EXISTS #Pool_Sick_Time_Accrual_Processed_Data;
SELECT
        *,
        GETDATE() AS Archived_On
INTO    #Pool_Sick_Time_Accrual_Processed_Data
FROM
        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pool_Sick_Time_Accrual_Processed_Data sp
WHERE
        sp.is_deleted        = 0
        AND sp.Last_Run_Date < @archivedate;

DROP TABLE IF EXISTS #Pool_Sick_Time_Accrual_Processed_Data_Repair;
SELECT
        *,
        GETDATE() AS Archived_On
INTO    #Pool_Sick_Time_Accrual_Processed_Data_Repair
FROM
        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pool_Sick_Time_Accrual_Processed_Data_Repair sp
WHERE
        sp.is_deleted        = 0
        AND sp.Last_Run_Date < @archivedate;

DROP TABLE IF EXISTS #Pool_Sick_Time_Accrual_Processed_History_Data;
SELECT
        *,
        GETDATE() AS Archived_On
INTO    #Pool_Sick_Time_Accrual_Processed_History_Data
FROM
        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data sp
WHERE
        sp.is_deleted        = 0
        AND sp.Last_Run_Date < @archivedate;

DROP TABLE IF EXISTS #Pool_Sick_Time_Accrual_Processed_History_Data_Repair;
SELECT
        *,
        GETDATE() AS Archived_On
INTO    #Pool_Sick_Time_Accrual_Processed_History_Data_Repair
FROM
        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data_Repair sp
WHERE
        sp.is_deleted        = 0
        AND sp.Last_Run_Date < @archivedate;


DROP TABLE IF EXISTS #Sick_Time_Accrual_Caps_Weekly_Data;
SELECT
        *,
        GETDATE() AS Archived_On
INTO    #Sick_Time_Accrual_Caps_Weekly_Data
FROM
        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Sick_Time_Accrual_Caps_Weekly_Data sp
WHERE
        sp.is_deleted        = 0
        AND sp.Last_Run_Date < CONVERT(DATE, @archivedate);

DROP TABLE IF EXISTS #Sick_Time_Accrual_Caps_Weekly_Data_Repair;
SELECT
        *,
        GETDATE() AS Archived_On
INTO    #Sick_Time_Accrual_Caps_Weekly_Data_Repair
FROM
        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Sick_Time_Accrual_Caps_Weekly_Data_Repair sp
WHERE
        sp.Is_Deleted        = 0
        AND sp.Last_Run_Date < CONVERT(DATE, @archivedate);


DROP TABLE IF EXISTS #Sick_Time_Accrual_Processed_Data;
SELECT
        *,
        GETDATE() AS Archived_On
INTO    #Sick_Time_Accrual_Processed_Data
FROM
        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Sick_Time_Accrual_Processed_Data sp
WHERE
        sp.is_deleted        = 0
        AND sp.Last_Run_Date < CONVERT(DATE, @archivedate);


DROP TABLE IF EXISTS #Sick_Time_Accrual_Processed_Data_Repair;
SELECT
        *,
        GETDATE() AS Archived_On
INTO    #Sick_Time_Accrual_Processed_Data_Repair
FROM
        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Sick_Time_Accrual_Processed_Data_Repair sp
WHERE
        sp.Is_Deleted        = 0
        AND sp.Last_Run_Date < CONVERT(DATE, @archivedate);

DROP TABLE IF EXISTS #Sick_Time_Accrual_Processed_History_Data;
SELECT
        *,
        GETDATE() AS Archived_On
INTO    #Sick_Time_Accrual_Processed_History_Data
FROM
        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Sick_Time_Accrual_Processed_History_Data sp
WHERE
        sp.is_deleted        = 0
        AND sp.Last_Run_Date < CONVERT(DATE, @archivedate);


DROP TABLE IF EXISTS #Sick_Time_Accrual_Processed_History_Data_Repair;
SELECT
        *,
        GETDATE() AS Archived_On
INTO    #Sick_Time_Accrual_Processed_History_Data_Repair
FROM
        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Sick_Time_Accrual_Processed_History_Data_Repair sp
WHERE
        sp.Is_Deleted        = 0
        AND sp.Last_Run_Date < CONVERT(DATE, @archivedate);


DROP TABLE IF EXISTS #Sick_Time_Accrual_Processed_History_Data_Revised;
SELECT
        *,
        GETDATE() AS Archived_On
INTO    #Sick_Time_Accrual_Processed_History_Data_Revised
FROM
        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Sick_Time_Accrual_Processed_History_Data_Revised sp
WHERE
        sp.is_deleted        = 0
        AND sp.Last_Run_Date < CONVERT(DATE, @archivedate);



DROP TABLE IF EXISTS #Sick_Time_Data;
SELECT
        *,
        GETDATE() AS Archived_On
INTO    #Sick_Time_Data
FROM
        Caps_Pay_Payroll_Dev_Redesign.CapsPay.Sick_Time_Data sp
WHERE
        sp.Is_Deleted        = 0
        AND sp.Last_Run_Date < CONVERT(DATE, @archivedate);


SET IDENTITY_INSERT CapsPay.Sick_Time_Data ON;
INSERT INTO CapsPay.Sick_Time_Data
    (
        Sick_Time_Data_Id,
        Client_Id,
        Eor_Employee_Id,
        Timecard_Gross_Id,
        Work_Start_Date,
        Work_End_Date,
        Total_Worked_Hours,
        Sick_Taken_Hours,
        Is_Negative_Adjustment,
        Days_Gap,
        Day_Work_Start,
        Is_Expired,
        Pay_Date,
        Pay_Year,
        Last_Run_Date,
        Is_Deleted,
        Is_Processed,
        Client_Sick_Time_Pool_Id,
        Created_On,
        Archived_On
    )
            SELECT
                sp.Sick_Time_Data_Id,
                sp.Client_Id,
                sp.Eor_Employee_Id,
                sp.Timecard_Gross_Id,
                sp.Work_Start_Date,
                sp.Work_End_Date,
                sp.Total_Worked_Hours,
                sp.Sick_Taken_Hours,
                sp.Is_Negative_Adjustment,
                sp.Days_Gap,
                sp.Day_Work_Start,
                sp.Is_Expired,
                sp.Pay_Date,
                sp.Pay_Year,
                sp.Last_Run_Date,
                sp.Is_Deleted,
                sp.Is_Processed,
                sp.Client_Sick_Time_Pool_Id,
                sp.Created_On,
                sp.Archived_On
            FROM
                #Sick_Time_Data sp;
SET IDENTITY_INSERT CapsPay.Sick_Time_Data OFF;

SET IDENTITY_INSERT CapsPay.Sick_Time_Accrual_Processed_History_Data_Revised ON;

INSERT INTO CapsPay.Sick_Time_Accrual_Processed_History_Data_Revised
    (
        Processeed_History_Id,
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
        Archived_On
    )
            SELECT
                Processeed_History_Id,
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
                Archived_On
            FROM
                #Sick_Time_Accrual_Processed_History_Data_Revised;

SET IDENTITY_INSERT CapsPay.Sick_Time_Accrual_Processed_History_Data_Revised OFF;

SET IDENTITY_INSERT CapsPay.Sick_Time_Accrual_Processed_History_Data_Repair ON;


INSERT INTO CapsPay.Sick_Time_Accrual_Processed_History_Data_Repair
    (
        Processeed_History_Id,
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
        Prev_Year_Sick_Time_Available,
        Partial_Hours,
        Rule_Id,
        Is_Deleted,
        Processed_Week_Number,
        All_Years_Worked_Hours,
        First_Worked_Date,
        Archived_On
    )
            SELECT
                Processeed_History_Id,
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
                Prev_Year_Sick_Time_Available,
                Partial_Hours,
                Rule_Id,
                Is_Deleted,
                Processed_Week_Number,
                All_Years_Worked_Hours,
                First_Worked_Date,
                Archived_On
            FROM
                #Sick_Time_Accrual_Processed_History_Data_Repair;
SET IDENTITY_INSERT CapsPay.Sick_Time_Accrual_Processed_History_Data_Repair OFF;

SET IDENTITY_INSERT CapsPay.Sick_Time_Accrual_Processed_History_Data ON;


INSERT INTO CapsPay.Sick_Time_Accrual_Processed_History_Data
    (
        Processeed_History_Id,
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
        Verbiage,
        Archived_On
    )
            SELECT
                Processeed_History_Id,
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
                Verbiage,
                Archived_On
            FROM
                #Sick_Time_Accrual_Processed_History_Data;
SET IDENTITY_INSERT CapsPay.Sick_Time_Accrual_Processed_History_Data OFF;

SET IDENTITY_INSERT CapsPay.Sick_Time_Accrual_Processed_Data_Repair ON;


INSERT INTO CapsPay.Sick_Time_Accrual_Processed_Data_Repair
    (
        Employee_Accrual_Id,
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
        Prev_Year_Sick_Time_Available,
        Partial_Hours,
        Rule_Id,
        Is_Deleted,
        Processed_Week_Number,
        Tmp_id,
        All_Years_Worked_Hours,
        First_Worked_Date,
        Archived_On
    )
            SELECT
                SP.Employee_Accrual_Id,
                SP.Client_Id,
                SP.Eor_Employee_Id,
                SP.Work_State,
                SP.City,
                SP.Total_Worked_Hours,
                SP.Total_Sick_Time_Availble,
                SP.Total_Sick_Time_Taken,
                SP.Last_Worked_Date,
                SP.Last_Paid_Date,
                SP.Rehire_Date,
                SP.Last_Run_Date,
                SP.Num_Worked_Days,
                SP.Is_Eligible,
                SP.Prev_Year_Sick_Time_Available,
                SP.Partial_Hours,
                SP.Rule_Id,
                SP.Is_Deleted,
                SP.Processed_Week_Number,
                SP.Tmp_id,
                SP.All_Years_Worked_Hours,
                SP.First_Worked_Date,
                SP.Archived_On
            FROM
                #Sick_Time_Accrual_Processed_Data_Repair SP;
SET IDENTITY_INSERT CapsPay.Sick_Time_Accrual_Processed_Data_Repair OFF;

SET IDENTITY_INSERT CapsPay.Sick_Time_Accrual_Processed_Data ON;


INSERT INTO CapsPay.Sick_Time_Accrual_Processed_Data
    (
        Employee_Accrual_Id,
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
        Verbiage,
        Archived_On
    )
            SELECT
                SP.Employee_Accrual_Id,
                SP.Client_Id,
                SP.Eor_Employee_Id,
                SP.Work_State,
                SP.City,
                SP.Total_Worked_Hours,
                SP.Total_Sick_Time_Availble,
                SP.Total_Sick_Time_Taken,
                SP.Last_Worked_Date,
                SP.Last_Paid_Date,
                SP.Rehire_Date,
                SP.Last_Run_Date,
                SP.Num_Worked_Days,
                SP.Is_Eligible,
                SP.prev_year_sick_time_available,
                SP.partial_hours,
                SP.rule_id,
                SP.is_deleted,
                SP.processed_week_number,
                SP.tmp_id,
                SP.All_Years_Worked_Hours,
                SP.First_Worked_Date,
                SP.Am_Customer_Num,
                SP.Is_Covid_Sick_Time,
                SP.Pay_Type_Id,
                SP.Employee_Work_Type,
                SP.Verbiage,
                SP.Archived_On
            FROM
                #Sick_Time_Accrual_Processed_Data SP;
SET IDENTITY_INSERT CapsPay.Sick_Time_Accrual_Processed_Data OFF;

SET IDENTITY_INSERT CapsPay.Sick_Time_Accrual_Caps_Weekly_Data_Repair ON;

INSERT INTO CapsPay.Sick_Time_Accrual_Caps_Weekly_Data_Repair
    (
        Accrual_Data_Id,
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
        Is_Deleted,
        First_Worked_Date,
        Processed_Week_Number,
        Total_Worked_Hours,
        Total_Worked_Days,
        Rule_Id,
        Client_Sick_Time_Rule_Id,
        Client_Employee_Sick_Time_Accrual_Id,
        Pool_Sick_Time_Accrual_Rule_Id,
        Client_Sick_Time_Pool_Id,
        Archived_On
    )
            SELECT
                sp.Accrual_Data_Id,
                sp.Client_Id,
                sp.Eor_Employee_Id,
                sp.Work_State,
                sp.City,
                sp.Worked_Hours,
                sp.Sick_Time_Applied_Hours,
                sp.Last_Worked_Date,
                sp.Hire_Date,
                sp.Rehire_Date,
                sp.Last_Paid_Date,
                sp.Client_Employee_Count,
                sp.Employee_Work_Days,
                sp.Is_Processed,
                sp.Last_Run_Date,
                sp.Is_Deleted,
                sp.First_Worked_Date,
                sp.Processed_Week_Number,
                sp.Total_Worked_Hours,
                sp.Total_Worked_Days,
                sp.Rule_Id,
                sp.Client_Sick_Time_Rule_Id,
                sp.Client_Employee_Sick_Time_Accrual_Id,
                sp.Pool_Sick_Time_Accrual_Rule_Id,
                sp.Client_Sick_Time_Pool_Id,
                sp.Archived_On
            FROM
                #Sick_Time_Accrual_Caps_Weekly_Data_Repair sp;
SET IDENTITY_INSERT CapsPay.Sick_Time_Accrual_Caps_Weekly_Data_Repair OFF;

SET IDENTITY_INSERT CapsPay.Sick_Time_Accrual_Caps_Weekly_Data ON;


INSERT INTO CapsPay.Sick_Time_Accrual_Caps_Weekly_Data
    (
        Accrual_Data_Id,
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
        Client_Sick_Time_Pool_Id,
        Archived_On
    )
            SELECT
                sp.Accrual_Data_Id,
                sp.Client_Id,
                sp.Eor_Employee_Id,
                sp.Work_State,
                sp.City,
                sp.Worked_Hours,
                sp.Sick_Time_Applied_Hours,
                sp.Last_Worked_Date,
                sp.Hire_Date,
                sp.Rehire_Date,
                sp.Last_Paid_Date,
                sp.Client_Employee_Count,
                sp.Employee_Work_Days,
                sp.Is_Processed,
                sp.Last_Run_Date,
                sp.is_deleted,
                sp.first_worked_date,
                sp.processed_week_number,
                sp.total_worked_hours,
                sp.Total_Worked_Days,
                sp.Rule_Id,
                sp.Client_Sick_Time_Rule_Id,
                sp.Client_Employee_Sick_Time_Accrual_Id,
                sp.Pool_Sick_Time_Accrual_Rule_Id,
                sp.Client_Sick_Time_Pool_Id,
                sp.Archived_On
            FROM
                #Sick_Time_Accrual_Caps_Weekly_Data sp;
SET IDENTITY_INSERT CapsPay.Sick_Time_Accrual_Caps_Weekly_Data OFF;

SET IDENTITY_INSERT CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data_Repair ON;

INSERT INTO CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data_Repair
    (
        Pool_Processeed_History_Id,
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
        First_Worked_Date,
        Archived_On
    )
            SELECT
                sp.Pool_Processeed_History_Id,
                sp.Client_Sick_Time_Pool_Id,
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
                sp.First_Worked_Date,
                sp.Archived_On
            FROM
                #Pool_Sick_Time_Accrual_Processed_History_Data_Repair sp;
SET IDENTITY_INSERT CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data_Repair OFF;

SET IDENTITY_INSERT CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data ON;


INSERT INTO CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data
    (
        Pool_Processeed_History_Id,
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
        First_Worked_Date,
        Archived_On
    )
            SELECT
                sp.Pool_Processeed_History_Id,
                sp.Client_Sick_Time_Pool_Id,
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
                sp.First_Worked_Date,
                sp.Archived_On
            FROM
                #Pool_Sick_Time_Accrual_Processed_History_Data sp;
SET IDENTITY_INSERT CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data OFF;

SET IDENTITY_INSERT CapsPay.Pool_Sick_Time_Accrual_Processed_Data_Repair ON;


INSERT INTO CapsPay.Pool_Sick_Time_Accrual_Processed_Data_Repair
    (
        Pool_Accrual_Id,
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
        First_Worked_Date,
        Archived_On
    )
            SELECT
                sp.Pool_Accrual_Id,
                sp.Client_Sick_Time_Pool_Id,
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
                sp.tmp_id,
                sp.All_Years_Worked_Hours,
                sp.First_Worked_Date,
                sp.Archived_On
            FROM
                #Pool_Sick_Time_Accrual_Processed_Data_Repair sp;
SET IDENTITY_INSERT CapsPay.Pool_Sick_Time_Accrual_Processed_Data_Repair OFF;

SET IDENTITY_INSERT CapsPay.Pool_Sick_Time_Accrual_Processed_Data ON;

INSERT INTO CapsPay.Pool_Sick_Time_Accrual_Processed_Data
    (
        Pool_Accrual_Id,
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
        First_Worked_Date,
        Archived_On
    )
            SELECT
                sp.Pool_Accrual_Id,
                sp.Client_Sick_Time_Pool_Id,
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
                sp.tmp_id,
                sp.All_Years_Worked_Hours,
                sp.First_Worked_Date,
                sp.Archived_On
            FROM
                #Pool_Sick_Time_Accrual_Processed_Data sp;
SET IDENTITY_INSERT CapsPay.Pool_Sick_Time_Accrual_Processed_Data OFF;