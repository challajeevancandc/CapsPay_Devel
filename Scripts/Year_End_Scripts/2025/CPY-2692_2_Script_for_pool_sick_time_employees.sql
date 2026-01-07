
DROP TABLE IF EXISTS #tmp;
SELECT
        sp.Client_Id,
        sp.Eor_Employee_Id,
        sp.rule_id,
        cl.Eor_Id
INTO    #tmp
FROM
        CapsPay.Sick_Time_Accrual_Processed_Data sp
    JOIN
        CapsPay.Cl_Client                        cl
            ON cl.Client_Id = sp.Client_Id
               AND cl.Is_Deleted = 0
--AND cl.Client_Sick_Time_Pool_Id IS NULL
WHERE
        sp.is_deleted = 0
        --AND Last_Run_Date != '2026-01-02'
        AND sp.Client_Id IN (
                                8805, 11530, 10938, 13005, 8501, 10575, 10572, 13106, 15708, 10909, 8112, 10570
                            );



--SELECT
--    *
--FROM
--    CapsPay.Sick_Time_Accrual_Processed_Data
--WHERE
--    is_deleted = 0
--    AND Total_Worked_Hours != 0
--    --AND Last_Run_Date != '2026-01-02';
--	AND Client_Id  NOT IN (
--                     8805, 11530, 10938, 13005, 8501, 10575, 10572, 13106, 15708, 10909, 8112, 10570
--                 )
--    AND Is_Deleted = 0;



UPDATE
        sp
SET
        sp.prev_year_sick_time_available = CASE
                                               WHEN sr.Is_Balance_Carry_Over = 0
                                                   THEN
                                                   0
                                               ELSE
                                                   CASE
                                                       WHEN sr.Balance_Carry_Over_Cap > 0
                                                            AND IIF(sp.Total_Sick_Time_Availble = 0,
                                                                0,
                                                                (sp.Total_Sick_Time_Availble * sr.Accrual_Rate)
                                                                / sr.Accrual_Min_Hours)
                                                                + (sp.Total_Sick_Time_Availble
                                                                   + sp.prev_year_sick_time_available
                                                                   - sp.Total_Sick_Time_Taken
                                                                  ) > sr.Balance_Carry_Over_Cap
                                                           THEN
                                                           sr.Balance_Carry_Over_Cap
                                                       ELSE
    (sp.Total_Sick_Time_Availble + sp.prev_year_sick_time_available - sp.Total_Sick_Time_Taken)
                                                   END
                                           END,
        sp.Total_Worked_Hours = 0,
        sp.Total_Sick_Time_Availble = 0,
        sp.Total_Sick_Time_Taken = 0,
        sp.partial_hours = 0,
        sp.Last_Run_Date = GETDATE(),
        sp.Is_Eligible = CASE
                             WHEN (CASE
                                       WHEN (sp.Total_Sick_Time_Availble + sp.prev_year_sick_time_available
                                             - sp.Total_Sick_Time_Taken
                                            ) > sr.Balance_Carry_Over_Cap
                                           THEN
                                           sr.Balance_Carry_Over_Cap
                                       ELSE
        (sp.Total_Sick_Time_Availble + sp.prev_year_sick_time_available - sp.Total_Sick_Time_Taken)
                                   END
                                  ) = 0
                                 THEN
                                 0
                             ELSE
                                 sp.Is_Eligible
                         END
FROM
        #tmp                                     t
    JOIN
        CapsPay.Sick_Time_Accrual_Processed_Data sp
            ON sp.Client_Id = t.Client_Id
               AND sp.Eor_Employee_Id = t.Eor_Employee_Id
               AND sp.rule_id = t.rule_id
               AND sp.is_deleted = 0
    JOIN
        CapsPay.Sick_Time_Accrual_Rule           sr
            ON sr.Rule_Id = sp.rule_id;



			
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
                Last_Run_Date = CONVERT(DATE, GETDATE());