DROP TABLE IF EXISTS #tmp;
SELECT
     Client_Id,
     Eor_Employee_Id,
     rule_id
INTO #tmp
FROM
     CapsPay.Sick_Time_Accrual_Processed_Data
WHERE
     is_deleted = 0
     AND
         (
             Total_Worked_Hours != 0.00
             OR Total_Sick_Time_Availble != 0.00
             OR Total_Sick_Time_Taken != 0.00
         );

DROP TABLE IF EXISTS #pooltmp;
SELECT
     Client_Sick_Time_Pool_Id,
     Eor_Employee_Id,
     rule_id
INTO #pooltmp
FROM
     CapsPay.Pool_Sick_Time_Accrual_Processed_Data
WHERE
     is_deleted = 0
     AND
         (
             Total_Worked_Hours != 0.00
             OR Total_Sick_Time_Availble != 0.00
             OR Total_Sick_Time_Taken != 0.00
         );

SELECT  DISTINCT
        CASE
            WHEN ig.Eor_Id = 1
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
        RIGHT(ps.Ssn, 4)                                                                            AS last4ssn,
        ps.First_Name,
        ps.Last_Name,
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
        CapsPay.Pr_Invoice_Group                 ig
            ON ig.Client_Id = t.Client_Id
               AND ig.Is_Deleted = 0
    JOIN
        CapsPay.Ps_Pay_Sheet                     ps
            ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
               AND ps.Eor_Employee_Id = t.Eor_Employee_Id
               AND ps.Is_Deleted = 0
WHERE
        ps.Pay_Date < '2025-12-29'
        AND ig.Is_Sent_To_Accounting = 1;




SELECT  DISTINCT
        CASE
            WHEN ig.Eor_Id = 1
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
        RIGHT(ps.Ssn, 4)                                                                            AS last4ssn,
        ps.First_Name,
        ps.Last_Name,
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
        CapsPay.Pr_Invoice_Group                      ig
            ON ig.Client_Id = cl.Client_Id
               AND ig.Is_Deleted = 0
    JOIN
        CapsPay.Ps_Pay_Sheet                          ps
            ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
               AND ps.Eor_Employee_Id = t.Eor_Employee_Id
               AND ps.Is_Deleted = 0
WHERE
        ps.Pay_Date < '2025-12-29'
        AND ig.Is_Sent_To_Accounting = 1;


UPDATE
        p
SET
        prev_year_sick_time_available = CASE
                                            WHEN r.Is_Balance_Carry_Over = 0
                                                THEN
                                                0
                                            ELSE
                                                CASE
                                                    WHEN r.Balance_Carry_Over_Cap > 0
                                                         AND (p.Total_Sick_Time_Availble + p.prev_year_sick_time_available
                                                              - p.Total_Sick_Time_Taken
                                                             ) > r.Balance_Carry_Over_Cap
                                                        THEN
                                                        r.Balance_Carry_Over_Cap
                                                    ELSE
    (p.Total_Sick_Time_Availble + p.prev_year_sick_time_available - p.Total_Sick_Time_Taken)
                                                END
                                        END,
        Total_Worked_Hours = 0,
        Total_Sick_Time_Availble = 0,
        Total_Sick_Time_Taken = 0,
        partial_hours = 0,
        Last_Run_Date = GETDATE(),
        Is_Eligible = CASE
                          WHEN p.Last_Worked_Date IS NOT NULL
                               AND DATEDIFF(DAY, p.Last_Worked_Date, GETDATE()) > r.Rehired_Days
                               AND r.Is_Carry_On_Rehire = 1
                              THEN
                              0
                          ELSE
                              1
                      END
FROM
        CapsPay.Sick_Time_Accrual_Processed_Data p
    JOIN
        CapsPay.Sick_Time_Accrual_Rule           r
            ON r.Rule_Id = p.rule_id
    JOIN
        CapsPay.Cl_Client                        cl
            ON cl.Client_Id = p.Client_Id
               AND cl.Is_Deleted = 0
               AND cl.Client_Sick_Time_Pool_Id IS NULL
    JOIN
        #tmp                                     t
            ON t.Client_Id = p.Client_Id
               AND t.Eor_Employee_Id = p.Eor_Employee_Id
               AND t.rule_id = p.rule_id
               --AND r.Rule_Id != 47
               AND p.is_deleted = 0
               AND NOT EXISTS
                           (
                               SELECT
                                   1
                               FROM
                                   CapsPay.Client_Sick_Time_Accrual_Rule csr
                               WHERE
                                   csr.Client_Id = p.Client_Id
                                   AND r.Rule_Id = csr.Sick_Time_Rule_Id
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
                                   csr.Client_Id = p.Client_Id
                                   AND r.Rule_Id = csr.Sick_Time_Rule_Id
                                   AND p.Eor_Employee_Id = csr.Eor_Employee_Id
                                   AND csr.Is_Apply_Sick_Time = 1
                                   AND csr.Is_Deleted = 0
                           );





UPDATE
        p
SET
        prev_year_sick_time_available = CASE
                                            WHEN clsr.Is_Balance_Carry_Over = 0
                                                THEN
                                                0
                                            ELSE
                                                CASE
                                                    WHEN clsr.Balance_Carry_Over_Cap > 0
                                                         AND (p.Total_Sick_Time_Availble + p.prev_year_sick_time_available
                                                              - p.Total_Sick_Time_Taken
                                                             ) > clsr.Balance_Carry_Over_Cap
                                                        THEN
                                                        clsr.Balance_Carry_Over_Cap
                                                    ELSE
    (p.Total_Sick_Time_Availble + p.prev_year_sick_time_available - p.Total_Sick_Time_Taken)
                                                END
                                        END,
        Total_Worked_Hours = 0,
        Total_Sick_Time_Availble = 0,
        Total_Sick_Time_Taken = 0,
        partial_hours = 0,
        Last_Run_Date = GETDATE(),
        Is_Eligible = CASE
                          WHEN p.Last_Worked_Date IS NOT NULL
                               AND DATEDIFF(DAY, p.Last_Worked_Date, GETDATE()) > clsr.Rehired_Days
                               AND clsr.Is_Carry_On_Rehire = 1
                              THEN
                              0
                          ELSE
                              1
                      END
FROM
        CapsPay.Sick_Time_Accrual_Processed_Data p
    JOIN
        CapsPay.Sick_Time_Accrual_Rule           r
            ON r.Rule_Id = p.rule_id
    JOIN
        CapsPay.Client_Sick_Time_Accrual_Rule    clsr
            ON clsr.Client_Id = p.Client_Id
               AND clsr.Sick_Time_Rule_Id = p.rule_id
               AND clsr.Is_Deleted = 0
               AND clsr.Is_Active = 1
    JOIN
        CapsPay.Cl_Client                        cl
            ON cl.Client_Id = p.Client_Id
               AND cl.Is_Deleted = 0
               AND cl.Client_Sick_Time_Pool_Id IS NULL
               AND r.Rule_Id != 47
               AND p.is_deleted = 0
    JOIN
        #tmp                                     t
            ON t.Client_Id = p.Client_Id
               AND t.Eor_Employee_Id = p.Eor_Employee_Id
               AND t.rule_id = p.rule_id
               AND NOT EXISTS
                           (
                               SELECT
                                   1
                               FROM
                                   CapsPay.Client_Employee_Sick_Time_Accrual csr
                               WHERE
                                   csr.Client_Id = p.Client_Id
                                   AND r.Rule_Id = csr.Sick_Time_Rule_Id
                                   AND p.Eor_Employee_Id = csr.Eor_Employee_Id
                                   AND csr.Is_Apply_Sick_Time = 1
                                   AND csr.Is_Deleted = 0
                           );






UPDATE
        p
SET
        prev_year_sick_time_available = CASE
                                            WHEN (p.Total_Sick_Time_Availble + p.prev_year_sick_time_available
                                                  - p.Total_Sick_Time_Taken
                                                 ) > r.Balance_Carry_Over_Cap
                                                THEN
                                                r.Balance_Carry_Over_Cap
                                            ELSE
    (p.Total_Sick_Time_Availble + p.prev_year_sick_time_available - p.Total_Sick_Time_Taken)
                                        END,
        Total_Worked_Hours = 0,
        Total_Sick_Time_Availble = 0,
        Total_Sick_Time_Taken = 0,
        partial_hours = 0,
        Last_Run_Date = GETDATE(),
        Is_Eligible = CASE
                          WHEN p.Last_Worked_Date IS NOT NULL
                               AND DATEDIFF(DAY, p.Last_Worked_Date, GETDATE()) > r.Rehired_Days
                              --AND cls
                              THEN
                              0
                          ELSE
                              1
                      END
FROM
        CapsPay.Sick_Time_Accrual_Processed_Data  p
    JOIN
        CapsPay.Sick_Time_Accrual_Rule            r
            ON r.Rule_Id = p.rule_id
    JOIN
        CapsPay.Client_Employee_Sick_Time_Accrual clsr
            ON clsr.Client_Id = p.Client_Id
               AND clsr.Sick_Time_Rule_Id = p.rule_id
               AND clsr.Eor_Employee_Id = p.Eor_Employee_Id
               AND clsr.Is_Deleted = 0
               AND clsr.Is_Apply_Sick_Time = 1
    JOIN
        CapsPay.Cl_Client                         cl
            ON cl.Client_Id = p.Client_Id
               AND cl.Is_Deleted = 0
               AND cl.Client_Sick_Time_Pool_Id IS NULL
               AND r.Rule_Id != 47
               AND p.is_deleted = 0
    JOIN
        #tmp                                      t
            ON t.Client_Id = p.Client_Id
               AND t.Eor_Employee_Id = p.Eor_Employee_Id
               AND t.rule_id = p.rule_id
               AND NOT EXISTS
                           (
                               SELECT
                                   1
                               FROM
                                   CapsPay.Client_Sick_Time_Accrual_Rule csr
                               WHERE
                                   csr.Client_Id = p.Client_Id
                                   AND r.Rule_Id = csr.Sick_Time_Rule_Id
                                   AND csr.Is_Active = 1
                                   AND csr.Is_Deleted = 0
                           );



UPDATE
        p
SET
        prev_year_sick_time_available = CASE
                                            WHEN psr.Is_Balance_Carry_Over = 0
                                                THEN
                                                0
                                            ELSE
                                                CASE
                                                    WHEN psr.Balance_Carry_Over_Cap > 0
                                                         AND (p.Total_Sick_Time_Availble + p.prev_year_sick_time_available
                                                              - p.Total_Sick_Time_Taken
                                                             ) > psr.Balance_Carry_Over_Cap
                                                        THEN
                                                        psr.Balance_Carry_Over_Cap
                                                    ELSE
    (p.Total_Sick_Time_Availble + p.prev_year_sick_time_available - p.Total_Sick_Time_Taken)
                                                END
                                        END,
        Total_Worked_Hours = 0,
        Total_Sick_Time_Availble = 0,
        Total_Sick_Time_Taken = 0,
        partial_hours = 0,
        Last_Run_Date = GETDATE(),
        Is_Eligible = CASE
                          WHEN p.Last_Worked_Date IS NOT NULL
                               AND DATEDIFF(DAY, p.Last_Worked_Date, GETDATE()) > psr.Rehired_Days
                               AND psr.Is_Carry_On_Rehire = 1
                              THEN
                              0
                          ELSE
                              1
                      END
FROM
        CapsPay.Pool_Sick_Time_Accrual_Processed_Data p
    JOIN
        CapsPay.Pool_Sick_Time_Accrual_Rule           psr
            ON psr.Sick_Time_Rule_Id = p.rule_id
               AND psr.Is_Deleted = 0
               AND psr.Is_Active = 1
    JOIN
        CapsPay.Cl_Client                             cl
            ON cl.Client_Sick_Time_Pool_Id = p.Client_Sick_Time_Pool_Id
               AND cl.Is_Deleted = 0
               AND p.is_deleted = 0
    JOIN
        #pooltmp                                      t
            ON t.Client_Sick_Time_Pool_Id = p.Client_Sick_Time_Pool_Id
               AND t.Eor_Employee_Id = p.Eor_Employee_Id
               AND t.rule_id = p.rule_id
               AND NOT EXISTS
                           (
                               SELECT
                                   1
                               FROM
                                   CapsPay.Pool_Employee_Sick_Time_Accrual pesr
                               WHERE
                                   pesr.Client_Sick_Time_Pool_Id = p.Client_Sick_Time_Pool_Id
                                   AND pesr.Sick_Time_Rule_Id = p.rule_id
                                   AND pesr.Eor_Employee_Id = p.Eor_Employee_Id
                                   AND pesr.Is_Apply_Sick_Time = 1
                                   AND pesr.Is_Deleted = 0
                           );



UPDATE
        p
SET
        prev_year_sick_time_available = CASE
                                            WHEN pr.Is_Balance_Carry_Over = 0
                                                THEN
                                                0
                                            ELSE
                                                CASE
                                                    WHEN pr.Balance_Carry_Over_Cap > 0
                                                         AND (p.Total_Sick_Time_Availble + p.prev_year_sick_time_available
                                                              - p.Total_Sick_Time_Taken
                                                             ) > pr.Balance_Carry_Over_Cap
                                                        THEN
                                                        pr.Balance_Carry_Over_Cap
                                                    ELSE
    (p.Total_Sick_Time_Availble + p.prev_year_sick_time_available - p.Total_Sick_Time_Taken)
                                                END
                                        END,
        Total_Worked_Hours = 0,
        Total_Sick_Time_Availble = 0,
        Total_Sick_Time_Taken = 0,
        partial_hours = 0,
        Last_Run_Date = GETDATE(),
        Is_Eligible = CASE
                          WHEN p.Last_Worked_Date IS NOT NULL
                               AND DATEDIFF(DAY, p.Last_Worked_Date, GETDATE()) > pr.Rehired_Days
                              --AND pesr.is_ = 1
                              THEN
                              0
                          ELSE
                              1
                      END
FROM
        CapsPay.Pool_Sick_Time_Accrual_Processed_Data p
    JOIN
        CapsPay.Pool_Employee_Sick_Time_Accrual       pesr
            ON pesr.Client_Sick_Time_Pool_Id = p.Client_Sick_Time_Pool_Id
               AND pesr.Sick_Time_Rule_Id = p.rule_id
               AND pesr.Eor_Employee_Id = p.Eor_Employee_Id
               AND pesr.Is_Deleted = 0
               AND pesr.Is_Apply_Sick_Time = 1
    JOIN
        CapsPay.Cl_Client                             cl
            ON cl.Client_Sick_Time_Pool_Id = p.Client_Sick_Time_Pool_Id
               AND cl.Is_Deleted = 0
               AND p.is_deleted = 0
    JOIN
        CapsPay.Pool_Sick_Time_Accrual_Rule           pr
            ON pr.Client_Sick_Time_Pool_Id = cl.Client_Sick_Time_Pool_Id
               AND pesr.Sick_Time_Rule_Id = pr.Sick_Time_Rule_Id
               AND pr.Is_Deleted = 0
               AND pr.Is_Active = 1
    JOIN
        #pooltmp                                      t
            ON t.Client_Sick_Time_Pool_Id = p.Client_Sick_Time_Pool_Id
               AND t.Eor_Employee_Id = p.Eor_Employee_Id
               AND t.rule_id = p.rule_id;






SELECT  DISTINCT
        CASE
            WHEN ig.Eor_Id = 1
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
        RIGHT(ps.Ssn, 4)                                                                            AS last4ssn,
        ps.First_Name,
        ps.Last_Name,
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
        CapsPay.Pr_Invoice_Group                 ig
            ON ig.Client_Id = t.Client_Id
               AND ig.Is_Deleted = 0
    JOIN
        CapsPay.Ps_Pay_Sheet                     ps
            ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
               AND ps.Eor_Employee_Id = t.Eor_Employee_Id
               AND ps.Is_Deleted = 0
WHERE
        ps.Pay_Date < '2025-12-29'
        AND ig.Is_Sent_To_Accounting = 1;




SELECT  DISTINCT
        CASE
            WHEN ig.Eor_Id = 1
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
        RIGHT(ps.Ssn, 4)                                                                            AS last4ssn,
        ps.First_Name,
        ps.Last_Name,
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
        CapsPay.Pr_Invoice_Group                      ig
            ON ig.Client_Id = cl.Client_Id
               AND ig.Is_Deleted = 0
    JOIN
        CapsPay.Ps_Pay_Sheet                          ps
            ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
               AND ps.Eor_Employee_Id = t.Eor_Employee_Id
               AND ps.Is_Deleted = 0
WHERE
        ps.Pay_Date < '2025-12-29'
        AND ig.Is_Sent_To_Accounting = 1;

