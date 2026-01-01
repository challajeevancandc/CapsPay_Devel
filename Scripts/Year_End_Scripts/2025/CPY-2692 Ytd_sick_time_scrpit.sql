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
               AND cl.Client_Sick_Time_Pool_Id IS NULL
WHERE
        sp.is_deleted = 0
        AND
            (
                sp.Total_Worked_Hours != 0.00
                OR sp.Total_Sick_Time_Availble != 0.00
                OR sp.Total_Sick_Time_Taken != 0.00
            );

DROP TABLE IF EXISTS #pooltmp;
SELECT
        sp.Client_Sick_Time_Pool_Id,
        sp.Eor_Employee_Id,
        sp.rule_id,
        cl.Eor_Id
INTO    #pooltmp
FROM
        CapsPay.Pool_Sick_Time_Accrual_Processed_Data sp
    JOIN
        CapsPay.Cl_Client                             cl
            ON cl.Client_Sick_Time_Pool_Id = sp.Client_Sick_Time_Pool_Id
               AND cl.Is_Deleted = 0
               AND cl.Client_Sick_Time_Pool_Id IS NOT NULL
WHERE
        sp.is_deleted = 0
        AND
            (
                sp.Total_Worked_Hours != 0.00
                OR sp.Total_Sick_Time_Availble != 0.00
                OR sp.Total_Sick_Time_Taken != 0.00
            );

			/*SELECT  DISTINCT
        CASE
            WHEN cl.Eor_Id = 1
                THEN
                'CAPS'
            ELSE
                'PAI'
        END                                                                                         AS eor,
        t.Client_Id,
        t.Eor_Employee_Id,
        t.rule_id,
        cl.Client_Name,
        cl.Am_Customer_Num,
        sr.Rule_Name,
        sr.State,
        RIGHT(empm.SSN, 4)                                                                          AS last4ssn,
        empm.First_Name,
        empm.Last_Name,
        sp.Total_Worked_Hours,
        sp.Total_Sick_Time_Availble,
        sp.Total_Sick_Time_Taken,
        sp.prev_year_sick_time_available,
        (sp.Total_Sick_Time_Availble + sp.prev_year_sick_time_available) - sp.Total_Sick_Time_Taken AS avliablesicktime,
        sp.Is_Eligible
FROM
        #tmp                                     t
    JOIN
        CapsPay.Sick_Time_Accrual_Processed_Data sp
            ON sp.Client_Id = t.Client_Id
               AND sp.Eor_Employee_Id = t.Eor_Employee_Id
               AND sp.rule_id = t.rule_id
    JOIN
        CapsPay.Sick_Time_Accrual_Rule           sr
            ON sr.Rule_Id = sp.rule_id
               AND sr.Is_Deleted = 0
    JOIN
        CapsPay.Cl_Client                        cl
            ON cl.Client_Id = t.Client_Id
               AND cl.Is_Deleted = 0
    JOIN
        CapsPay.Eo_Eor_Employee                  emp
            ON emp.Eor_Employee_Id = sp.Eor_Employee_Id
               AND emp.Is_Deleted = 0
    JOIN
        CapsPay.Eo_Eor_Employee_Master           empm
            ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
               AND empm.Is_Deleted = 0;






SELECT  DISTINCT
        CASE
            WHEN t.Eor_Id = 1
                THEN
                'CAPS'
            ELSE
                'PAI'
        END                                                                                         AS eor,
        cl.Client_Id,
        t.Eor_Employee_Id,
        t.rule_id,
        cl.Client_Name,
        cl.Am_Customer_Num,
        sr.Rule_Name,
        sr.State,
        RIGHT(empm.SSN, 4)                                                                          AS last4ssn,
        empm.First_Name,
        empm.Last_Name,
        sp.Total_Worked_Hours,
        sp.Total_Sick_Time_Availble,
        sp.Total_Sick_Time_Taken,
        sp.prev_year_sick_time_available,
        (sp.Total_Sick_Time_Availble + sp.prev_year_sick_time_available) - sp.Total_Sick_Time_Taken AS avliablesicktime,
        sp.Is_Eligible
FROM
        #pooltmp                                      t
    JOIN
        CapsPay.Pool_Sick_Time_Accrual_Processed_Data sp
            ON sp.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
               AND sp.Eor_Employee_Id = t.Eor_Employee_Id
               AND sp.rule_id = t.rule_id
    JOIN
        CapsPay.Sick_Time_Accrual_Rule                sr
            ON sr.Rule_Id = sp.rule_id
               AND sr.Is_Deleted = 0
    JOIN
        CapsPay.Cl_Client                             cl
            ON cl.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
               AND cl.Is_Deleted = 0
    JOIN
        CapsPay.Eo_Eor_Employee                       emp
            ON emp.Eor_Employee_Id = sp.Eor_Employee_Id
               AND emp.Is_Deleted = 0
    JOIN
        CapsPay.Eo_Eor_Employee_Master                empm
            ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
               AND empm.Is_Deleted = 0;

			   */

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
                                                            AND (sp.Total_Sick_Time_Availble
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
            ON sr.Rule_Id = sp.rule_id
WHERE
        NOT EXISTS
    (
        SELECT
            1
        FROM
            CapsPay.Client_Sick_Time_Accrual_Rule csr
        WHERE
            csr.Client_Id = sp.Client_Id
            AND csr.Sick_Time_Rule_Id = sr.Rule_Id
            AND csr.Is_Active = 1
            AND csr.Is_Deleted = 0
    )
        AND NOT EXISTS
    (
        SELECT
            1
        FROM
            CapsPay.Client_Employee_Sick_Time_Accrual csr
        WHERE
            csr.Client_Id = sp.Client_Id
            AND csr.Sick_Time_Rule_Id = sr.Rule_Id
            AND csr.Eor_Employee_Id = sp.Eor_Employee_Id
            AND csr.Is_Apply_Sick_Time = 1
            AND csr.Is_Deleted = 0
    );

UPDATE
        sp
SET
        sp.prev_year_sick_time_available = CASE
                                               WHEN clsr.Is_Balance_Carry_Over = 0
                                                   THEN
                                                   0
                                               ELSE
                                                   CASE
                                                       WHEN clsr.Balance_Carry_Over_Cap > 0
                                                            AND (sp.Total_Sick_Time_Availble
                                                                 + sp.prev_year_sick_time_available
                                                                 - sp.Total_Sick_Time_Taken
                                                                ) > clsr.Balance_Carry_Over_Cap
                                                           THEN
                                                           clsr.Balance_Carry_Over_Cap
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
                                            ) > clsr.Balance_Carry_Over_Cap
                                           THEN
                                           clsr.Balance_Carry_Over_Cap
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
        CapsPay.Client_Sick_Time_Accrual_Rule    clsr
            ON clsr.Client_Id = sp.Client_Id
               AND clsr.Sick_Time_Rule_Id = sp.rule_id
               AND clsr.Is_Active = 1
               AND clsr.Is_Deleted = 0
    JOIN
        CapsPay.Sick_Time_Accrual_Rule           sr
            ON sr.Rule_Id = sp.rule_id
WHERE
        NOT EXISTS
    (
        SELECT
            1
        FROM
            CapsPay.Client_Employee_Sick_Time_Accrual csr
        WHERE
            csr.Client_Id = sp.Client_Id
            AND csr.Sick_Time_Rule_Id = sr.Rule_Id
            AND csr.Eor_Employee_Id = sp.Eor_Employee_Id
            AND csr.Is_Apply_Sick_Time = 1
            AND csr.Is_Deleted = 0
    );

UPDATE
        sp
SET
        sp.prev_year_sick_time_available = CASE
                                               WHEN (sp.Total_Sick_Time_Availble + sp.prev_year_sick_time_available
                                                     - sp.Total_Sick_Time_Taken
                                                    ) > sr.Balance_Carry_Over_Cap
                                                   THEN
                                                   sr.Balance_Carry_Over_Cap
                                               ELSE
    (sp.Total_Sick_Time_Availble + sp.prev_year_sick_time_available - sp.Total_Sick_Time_Taken)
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
        #tmp                                      t
    JOIN
        CapsPay.Sick_Time_Accrual_Processed_Data  sp
            ON sp.Client_Id = t.Client_Id
               AND sp.Eor_Employee_Id = t.Eor_Employee_Id
               AND sp.rule_id = t.rule_id
               AND sp.is_deleted = 0
    JOIN
        CapsPay.Client_Employee_Sick_Time_Accrual clsr
            ON clsr.Client_Id = sp.Client_Id
               AND clsr.Sick_Time_Rule_Id = sp.rule_id
               AND clsr.Eor_Employee_Id = sp.Eor_Employee_Id
               AND clsr.Is_Apply_Sick_Time = 1
               AND clsr.Is_Deleted = 0
    JOIN
        CapsPay.Sick_Time_Accrual_Rule            sr
            ON sr.Rule_Id = sp.rule_id;




UPDATE
        sp
SET
        sp.prev_year_sick_time_available = CASE
                                               WHEN psr.Is_Balance_Carry_Over = 0
                                                   THEN
                                                   0
                                               ELSE
                                                   CASE
                                                       WHEN psr.Balance_Carry_Over_Cap > 0
                                                            AND (sp.Total_Sick_Time_Availble
                                                                 + sp.prev_year_sick_time_available
                                                                 - sp.Total_Sick_Time_Taken
                                                                ) > psr.Balance_Carry_Over_Cap
                                                           THEN
                                                           psr.Balance_Carry_Over_Cap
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
                                            ) > psr.Balance_Carry_Over_Cap
                                           THEN
                                           psr.Balance_Carry_Over_Cap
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
        #pooltmp                                      t
    JOIN
        CapsPay.Pool_Sick_Time_Accrual_Processed_Data sp
            ON sp.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
               AND sp.Eor_Employee_Id = t.Eor_Employee_Id
               AND sp.rule_id = t.rule_id
               AND sp.is_deleted = 0
    JOIN
        CapsPay.Pool_Sick_Time_Accrual_Rule           psr
            ON psr.Sick_Time_Rule_Id = sp.rule_id
               AND psr.Client_Sick_Time_Pool_Id = sp.Client_Sick_Time_Pool_Id
               AND psr.Is_Active = 1
               AND psr.Is_Deleted = 0
WHERE
        NOT EXISTS
    (
        SELECT
            1
        FROM
            CapsPay.Pool_Employee_Sick_Time_Accrual pesr
        WHERE
            pesr.Client_Sick_Time_Pool_Id = sp.Client_Sick_Time_Pool_Id
            AND pesr.Sick_Time_Rule_Id = sp.rule_id
            AND pesr.Eor_Employee_Id = sp.Eor_Employee_Id
            AND pesr.Is_Apply_Sick_Time = 1
            AND pesr.Is_Deleted = 0
    );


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
                                                            AND (sp.Total_Sick_Time_Availble
                                                                 + sp.prev_year_sick_time_available
                                                                 - sp.Total_Sick_Time_Taken
                                                                ) > psr.Balance_Carry_Over_Cap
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
                                            ) > psr.Balance_Carry_Over_Cap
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
        #pooltmp                                      t
    JOIN
        CapsPay.Pool_Sick_Time_Accrual_Processed_Data sp
            ON sp.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
               AND sp.Eor_Employee_Id = t.Eor_Employee_Id
               AND sp.rule_id = t.rule_id
               AND sp.is_deleted = 0
    JOIN
        CapsPay.Pool_Sick_Time_Accrual_Rule           psr
            ON psr.Sick_Time_Rule_Id = sp.rule_id
               AND psr.Client_Sick_Time_Pool_Id = sp.Client_Sick_Time_Pool_Id
               AND psr.Is_Active = 0
               AND psr.Is_Deleted = 0
    JOIN
        CapsPay.Sick_Time_Accrual_Rule                sr
            ON sr.Rule_Id = sp.rule_id
               AND sr.Is_Active = 1
               AND sr.Is_Deleted = 0
WHERE
        NOT EXISTS
    (
        SELECT
            1
        FROM
            CapsPay.Pool_Employee_Sick_Time_Accrual pesr
        WHERE
            pesr.Client_Sick_Time_Pool_Id = sp.Client_Sick_Time_Pool_Id
            AND pesr.Sick_Time_Rule_Id = sp.rule_id
            AND pesr.Eor_Employee_Id = sp.Eor_Employee_Id
            AND pesr.Is_Apply_Sick_Time = 1
            AND pesr.Is_Deleted = 0
    );



UPDATE
        sp
SET
        sp.prev_year_sick_time_available = CASE
                                               WHEN pr.Is_Balance_Carry_Over = 0
                                                   THEN
                                                   0
                                               ELSE
                                                   CASE
                                                       WHEN pr.Balance_Carry_Over_Cap > 0
                                                            AND (sp.Total_Sick_Time_Availble
                                                                 + sp.prev_year_sick_time_available
                                                                 - sp.Total_Sick_Time_Taken
                                                                ) > pr.Balance_Carry_Over_Cap
                                                           THEN
                                                           pr.Balance_Carry_Over_Cap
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
                                            ) > pr.Balance_Carry_Over_Cap
                                           THEN
                                           pr.Balance_Carry_Over_Cap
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
        #pooltmp                                      t
    JOIN
        CapsPay.Pool_Sick_Time_Accrual_Processed_Data sp
            ON sp.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
               AND sp.Eor_Employee_Id = t.Eor_Employee_Id
               AND sp.rule_id = t.rule_id
               AND sp.is_deleted = 0
    JOIN
        CapsPay.Pool_Employee_Sick_Time_Accrual       pesr
            ON pesr.Client_Sick_Time_Pool_Id = sp.Client_Sick_Time_Pool_Id
               AND pesr.Sick_Time_Rule_Id = sp.rule_id
               AND pesr.Eor_Employee_Id = sp.Eor_Employee_Id
               AND pesr.Is_Apply_Sick_Time = 1
               AND pesr.Is_Deleted = 0
    JOIN
        CapsPay.Pool_Sick_Time_Accrual_Rule           pr
            ON pr.Client_Sick_Time_Pool_Id = sp.Client_Sick_Time_Pool_Id
               AND pr.Sick_Time_Rule_Id = sp.rule_id
               AND pr.Is_Active = 1
               AND pr.Is_Deleted = 0;


			   /*





SELECT  DISTINCT
        CASE
            WHEN cl.Eor_Id = 1
                THEN
                'CAPS'
            ELSE
                'PAI'
        END                                                                                         AS eor,
        t.Client_Id,
        t.Eor_Employee_Id,
        t.rule_id,
        cl.Client_Name,
        cl.Am_Customer_Num,
        sr.Rule_Name,
        sr.State,
        RIGHT(empm.SSN, 4)                                                                          AS last4ssn,
        empm.First_Name,
        empm.Last_Name,
        sp.Total_Worked_Hours,
        sp.Total_Sick_Time_Availble,
        sp.Total_Sick_Time_Taken,
        sp.prev_year_sick_time_available,
        (sp.Total_Sick_Time_Availble + sp.prev_year_sick_time_available) - sp.Total_Sick_Time_Taken AS avliablesicktime,
        sp.Is_Eligible
FROM
        #tmp                                     t
    JOIN
        CapsPay.Sick_Time_Accrual_Processed_Data sp
            ON sp.Client_Id = t.Client_Id
               AND sp.Eor_Employee_Id = t.Eor_Employee_Id
               AND sp.rule_id = t.rule_id
    JOIN
        CapsPay.Sick_Time_Accrual_Rule           sr
            ON sr.Rule_Id = sp.rule_id
               AND sr.Is_Deleted = 0
    JOIN
        CapsPay.Cl_Client                        cl
            ON cl.Client_Id = t.Client_Id
               AND cl.Is_Deleted = 0
    JOIN
        CapsPay.Eo_Eor_Employee                  emp
            ON emp.Eor_Employee_Id = sp.Eor_Employee_Id
               AND emp.Is_Deleted = 0
    JOIN
        CapsPay.Eo_Eor_Employee_Master           empm
            ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
               AND empm.Is_Deleted = 0;






SELECT  DISTINCT
        CASE
            WHEN t.Eor_Id = 1
                THEN
                'CAPS'
            ELSE
                'PAI'
        END                                                                                         AS eor,
        cl.Client_Id,
        t.Eor_Employee_Id,
        t.rule_id,
        cl.Client_Name,
        cl.Am_Customer_Num,
        sr.Rule_Name,
        sr.State,
        RIGHT(empm.SSN, 4)                                                                          AS last4ssn,
        empm.First_Name,
        empm.Last_Name,
        sp.Total_Worked_Hours,
        sp.Total_Sick_Time_Availble,
        sp.Total_Sick_Time_Taken,
        sp.prev_year_sick_time_available,
        (sp.Total_Sick_Time_Availble + sp.prev_year_sick_time_available) - sp.Total_Sick_Time_Taken AS avliablesicktime,
        sp.Is_Eligible
FROM
        #pooltmp                                      t
    JOIN
        CapsPay.Pool_Sick_Time_Accrual_Processed_Data sp
            ON sp.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
               AND sp.Eor_Employee_Id = t.Eor_Employee_Id
               AND sp.rule_id = t.rule_id
    JOIN
        CapsPay.Sick_Time_Accrual_Rule                sr
            ON sr.Rule_Id = sp.rule_id
               AND sr.Is_Deleted = 0
    JOIN
        CapsPay.Cl_Client                             cl
            ON cl.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
               AND cl.Is_Deleted = 0
    JOIN
        CapsPay.Eo_Eor_Employee                       emp
            ON emp.Eor_Employee_Id = sp.Eor_Employee_Id
               AND emp.Is_Deleted = 0
    JOIN
        CapsPay.Eo_Eor_Employee_Master                empm
            ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
               AND empm.Is_Deleted = 0;
			   */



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
                tmp_id,
                All_Years_Worked_Hours,
                First_Worked_Date
            FROM
                CapsPay.Pool_Sick_Time_Accrual_Processed_Data
            WHERE
                Last_Run_Date = CONVERT(DATE, GETDATE());