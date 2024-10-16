DECLARE @P_Show_SSN BIT;
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;


    DECLARE @tmp_employee_sick_time_data TABLE
        (
            client_id                     INT,
            client_sick_time_pool_id      INT,
            eor_employee_id               INT,
            work_state                    VARCHAR(50),
            city                          VARCHAR(100),
            total_worked_hours            DECIMAL(18, 6),
            total_worked_days             INT,
            total_sick_time_availble      DECIMAL(18, 6),
            total_sick_time_taken         DECIMAL(18, 6),
            prev_year_sick_time_available DECIMAL(18, 6),
            is_eligible                   BIT,
            rule_id                       INT,
            last_worked_date              DATE,
            is_pool                       BIT
        );

    INSERT INTO @tmp_employee_sick_time_data
                SELECT
                        s_data.Client_Id,
                        CONVERT(INT, NULL)                        AS client_sick_time_pool_id,
                        s_data.Eor_Employee_Id,
                        s_data.Work_State,
                        s_data.City,
                        SUM(s_data.Total_Worked_Hours)            AS total_worked_hours,
                        SUM(s_data.Num_Worked_Days)               AS total_worked_days,
                        SUM(s_data.Total_Sick_Time_Availble)      AS total_sick_time_availble,
                        SUM(s_data.Total_Sick_Time_Taken)         total_sick_time_taken,
                        SUM(s_data.prev_year_sick_time_available) AS prev_year_sick_time_available,
                        s_data.Is_Eligible,
                        s_data.rule_id,
                        s_data.Last_Worked_Date,
                        0                                         AS is_pool
                FROM
                        CapsPay.Sick_Time_Accrual_Processed_Data s_data
                    INNER JOIN
                        CapsPay.Eo_Eor_Employee                  emp
                            ON emp.Eor_Employee_Id = s_data.Eor_Employee_Id
                    INNER JOIN
                        CapsPay.Eo_Eor_Employee_Master           emp_master
                            ON emp_master.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                               AND emp_master.Is_Deleted = 0
                    INNER JOIN
                        CapsPay.Cl_Client                        cl
                            ON cl.Client_Id = s_data.Client_Id
                WHERE
                        emp.Is_Deleted = 0
                        AND s_data.rule_id NOT IN (
                                                      32, 33, 34, 45, 47
                                                  )
                        AND cl.Client_Sick_Time_Pool_Id IS NULL
                        AND cl.Is_Deleted = 0
                        AND s_data.is_deleted = 0
                        AND cl.Am_Customer_Num LIKE 'AEGP%'
                        --------------------------------------------------------------------
                        AND NOT EXISTS
                    (
                        SELECT
                                1
                        FROM
                                ETC.dbo.Employee            etcemp
                            JOIN
                                ETC.dbo.DeactivateEmployees termemp
                                    ON termemp.EmployeeID = etcemp.EmployeeID
                                       AND termemp.IsActive = 1
                            JOIN
                                ETC.dbo.Client              etcclient
                                    ON etcclient.ClientID = termemp.ClientID
                                       AND etcclient.CapsPayClientID = cl.Client_Id
                                       AND termemp.IsActive = 1
                        WHERE
                                etcemp.VerifiedEorEmployeeId = emp.Eor_Employee_Id
                                AND etcemp.IsDeleted = 0
                                AND termemp.LastDayOfWork <= CONVERT(DATE, GETDATE())
                                AND NOT EXISTS
                            (
                                SELECT
                                    1
                                FROM
                                    ETC.dbo.RehireDeactivateEmployees rehire
                                WHERE
                                    rehire.EmployeeID = termemp.EmployeeID
                                    AND rehire.ClientID = termemp.ClientID
                                    AND rehire.IsActive = 1
                                    AND rehire.RehireDate > termemp.LastDayOfWork
                            )
                    )
                --------------------------------------------------------------------

                GROUP BY
                        s_data.Client_Id,
                        s_data.Eor_Employee_Id,
                        s_data.Work_State,
                        s_data.City,
                        s_data.Is_Eligible,
                        s_data.Last_Run_Date,
                        s_data.rule_id,
                        s_data.Last_Worked_Date;

    DECLARE @tmp_bal_cap TABLE
        (
            client_id                INT,
            client_sick_time_pool_id INT,
            eor_employee_id          INT,
            available_balance_cap    DECIMAL(18, 6),
            work_state               VARCHAR(50),
            rule_id                  INT,
            city                     VARCHAR(100),
            is_pool                  BIT
        );

    INSERT INTO @tmp_bal_cap
                SELECT  DISTINCT
                        sr.client_id,
                        sr.client_sick_time_pool_id,
                        sr.eor_employee_id,
                        CASE
                            WHEN cesr.Available_Balance_Cap IS NOT NULL
                                THEN
                                cesr.Available_Balance_Cap
                            WHEN csr.Available_Balance_Cap IS NOT NULL
                                THEN
                                csr.Available_Balance_Cap
                            ELSE
                                srle.Available_Balance_Cap
                        END AS available_balance_cap,
                        sr.work_state,
                        sr.rule_id,
                        sr.city,
                        sr.is_pool
                FROM
                        @tmp_employee_sick_time_data              sr
                    JOIN
                        CapsPay.Sick_Time_Accrual_Rule            srle
                            ON srle.Rule_Id = sr.rule_id
                               AND srle.Is_Deleted = 0
                               AND srle.Is_Active = 1 -- new addition #15517
                    LEFT JOIN
                        CapsPay.Client_Sick_Time_Accrual_Rule     csr
                            ON csr.Client_Id = sr.client_id
                               AND sr.rule_id = csr.Sick_Time_Rule_Id
                               AND csr.Is_Deleted = 0
                               AND csr.Is_Active = 1
                               AND sr.last_worked_date >= csr.Effective_Date
                    LEFT JOIN
                        CapsPay.Client_Employee_Sick_Time_Accrual cesr
                            ON cesr.Client_Id = sr.client_id
                               AND cesr.Eor_Employee_Id = sr.eor_employee_id
                               AND cesr.Is_Deleted = 0
                               AND cesr.Sick_Time_Rule_Id = sr.rule_id
                               AND cesr.Is_Apply_Sick_Time = 1
                WHERE
                        sr.is_pool = 0;

    INSERT INTO @tmp_bal_cap
                SELECT  DISTINCT
                        sr.client_id,
                        sr.client_sick_time_pool_id,
                        sr.eor_employee_id,
                        CASE
                            WHEN poolemprule.Pool_Employee_Sick_Time_Accrual_Id IS NOT NULL
                                THEN
                                poolemprule.Available_Balance_Cap
                            WHEN poolclrule.Pool_Sick_Time_Accrual_Rule_Id IS NOT NULL
                                THEN
                                poolclrule.Available_Balance_Cap
                            ELSE
                                srle.Available_Balance_Cap
                        END AS available_balance_cap,
                        sr.work_state,
                        sr.rule_id,
                        sr.city,
                        sr.is_pool
                FROM
                        @tmp_employee_sick_time_data            sr
                    JOIN
                        CapsPay.Sick_Time_Accrual_Rule          srle
                            ON srle.Rule_Id = sr.rule_id
                               AND srle.Is_Deleted = 0
                    LEFT JOIN
                        CapsPay.Pool_Sick_Time_Accrual_Rule     poolclrule
                            ON poolclrule.Client_Sick_Time_Pool_Id = sr.client_sick_time_pool_id
                               AND sr.rule_id = poolclrule.Sick_Time_Rule_Id
                               AND poolclrule.Is_Deleted = 0
                               AND sr.last_worked_date >= poolclrule.Effective_Date
                               AND poolclrule.Sick_Time_Rule_Id = sr.rule_id
                               AND poolclrule.Is_Active = 1
                    LEFT JOIN
                        CapsPay.Pool_Employee_Sick_Time_Accrual poolemprule
                            ON poolemprule.Client_Sick_Time_Pool_Id = sr.client_sick_time_pool_id
                               AND sr.rule_id = poolemprule.Sick_Time_Rule_Id
                               AND poolemprule.Is_Deleted = 0
                               --AND sr.last_worked_date >= poolemprule.Effective_Date
                               AND poolemprule.Sick_Time_Rule_Id = sr.rule_id
                               AND poolemprule.Eor_Employee_Id = sr.eor_employee_id
                               AND poolemprule.Is_Apply_Sick_Time = 1
                WHERE
                        sr.is_pool = 1
                        AND 1 = 2;

    DECLARE @ResultSet TABLE
        (
            [clientId]                     INT,
            [client_sick_time_pool_id]     INT,
            [eorEmployeeId]                INT,
            [ssn]                          VARCHAR(11),
            [workState]                    VARCHAR(50),
            [city]                         VARCHAR(100),
            [workedHours]                  DECIMAL(9),
            [totalHoursAccrued]            DECIMAL(9),
            [totalSickTimeAvailable]       DECIMAL(9),
            [totalSickTimeTaken]           DECIMAL(9),
            [remainingSickTime]            DECIMAL(9),
            [lastName]                     VARCHAR(50),
            [firstName]                    VARCHAR(50),
            [clientName]                   VARCHAR(100),
            [customerNumber]               VARCHAR(40),
            [isEligible]                   VARCHAR(1),
            [Client_Employee_Alternate_Id] INT,
            [Client_Parent_Id]             INT,
            [Eor_Employee_Id]              INT
        );

    INSERT INTO @ResultSet
        (
            clientId,
            client_sick_time_pool_id,
            eorEmployeeId,
            ssn,
            workState,
            city,
            workedHours,
            totalHoursAccrued,
            totalSickTimeAvailable,
            totalSickTimeTaken,
            remainingSickTime,
            lastName,
            firstName,
            clientName,
            customerNumber,
            isEligible,
            Client_Employee_Alternate_Id,
            Client_Parent_Id,
            Eor_Employee_Id
        )
                SELECT
                        tmp_sdata.client_id                                                        AS clientId,
                        tmp_sdata.client_sick_time_pool_id,
                        tmp_sdata.eor_employee_id                                                  AS eorEmployeeId,
                        CASE
                            WHEN ISNULL(@P_Show_SSN, 0) = 0
                                THEN
                                'xxx-xx-' + CONVERT(VARCHAR(4), RIGHT(emp_master.SSN, 4))
                            ELSE
                                emp_master.SSN
                        END                                                                        AS ssn,
                        tmp_sdata.work_state                                                       AS workState,
                        tmp_sdata.city                                                             AS city,
                        CONVERT(DECIMAL(18, 2), ROUND(tmp_sdata.total_worked_hours, 2))            AS workedHours,
                        CONVERT(DECIMAL(18, 2), ROUND(tmp_sdata.total_sick_time_availble, 2))      AS totalHoursAccrued,
                        CONVERT(
                                   DECIMAL(18, 2),
                                   ROUND(
                                            IIF(
                                                (
                                                    (tmp_sdata.prev_year_sick_time_available
                                                     + tmp_sdata.total_sick_time_availble
                                                    ) > COALESCE(
                                                                    sick.available_balance_cap,
                                                                    0.00
                                                                )
                                                    AND COALESCE(sick.available_balance_cap, 0.00) != 0
                                                ),
                                                COALESCE(sick.available_balance_cap, 0.00)
                                                - tmp_sdata.total_sick_time_taken,
                                                tmp_sdata.prev_year_sick_time_available
                                                + tmp_sdata.total_sick_time_availble - tmp_sdata.total_sick_time_taken), 2
                                        )
                               )                                                                   AS totalSickTimeAvailable,
                        CONVERT(DECIMAL(18, 2), ROUND(tmp_sdata.total_sick_time_taken, 2))         AS totalSickTimeTaken,
                        CONVERT(DECIMAL(18, 2), ROUND(tmp_sdata.prev_year_sick_time_available, 2)) AS remainingSickTime,
                        emp_master.Last_Name                                                       AS lastName,
                        emp_master.First_Name                                                      AS firstName,
                        cl.Client_Name                                                             AS clientName,
                        cl.Am_Customer_Num                                                         AS customerNumber,
                        CASE
                            WHEN tmp_sdata.is_eligible = 1
                                THEN
                                'Y'
                            ELSE
                                'N'
                        END                                                                        AS isEligible,
                        eec.Client_Employee_Alternate_Id,
                        cl.Client_Parent_Id,
                        emp.Eor_Employee_Id
                FROM
                        @tmp_employee_sick_time_data   tmp_sdata
                    INNER JOIN
                        @tmp_bal_cap                   sick
                            ON sick.rule_id = tmp_sdata.rule_id
                               AND sick.eor_employee_id = tmp_sdata.eor_employee_id
                               AND sick.client_id = tmp_sdata.client_id
                               AND sick.is_pool = tmp_sdata.is_pool
                    INNER JOIN
                        CapsPay.Eo_Eor_Employee        emp
                            ON emp.Eor_Employee_Id = tmp_sdata.eor_employee_id
                    LEFT JOIN
                        CapsPay.Eo_Eor_Employee_Master emp_master
                            ON emp_master.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                               AND emp_master.Is_Deleted = 0
                    INNER JOIN
                        CapsPay.Cl_Client              cl
                            ON cl.Client_Id = tmp_sdata.client_id
                    LEFT JOIN
                        CapsPay.Eo_Eor_Employee_Client eec
                            ON eec.Client_Id = cl.Client_Id
                               AND eec.Eor_Employee_Id = emp.Eor_Employee_Id
                               AND eec.Is_Deleted = 0
                WHERE
                        emp.Is_Deleted = 0
                        AND cl.Is_Deleted = 0
                        AND tmp_sdata.is_pool = 0
                UNION ALL
                SELECT
                        tmp_sdata.client_id                                                        AS clientId,
                        tmp_sdata.client_sick_time_pool_id,
                        tmp_sdata.eor_employee_id                                                  AS eorEmployeeId,
                        CASE
                            WHEN ISNULL(@P_Show_SSN, 0) = 0
                                THEN
                                'xxx-xx-' + CONVERT(VARCHAR(4), RIGHT(emp_master.SSN, 4))
                            ELSE
                                emp_master.SSN
                        END                                                                        AS ssn,
                        tmp_sdata.work_state                                                       AS workState,
                        tmp_sdata.city                                                             AS city,
                        CONVERT(DECIMAL(18, 2), ROUND(tmp_sdata.total_worked_hours, 2))            AS workedHours,
                        CONVERT(DECIMAL(18, 2), ROUND(tmp_sdata.total_sick_time_availble, 2))      AS totalHoursAccrued,
                        CONVERT(
                                   DECIMAL(18, 2),
                                   ROUND(
                                            IIF(
                                                (
                                                    (tmp_sdata.prev_year_sick_time_available
                                                     + tmp_sdata.total_sick_time_availble
                                                    ) > COALESCE(
                                                                    sick.available_balance_cap,
                                                                    0.00
                                                                )
                                                    AND COALESCE(sick.available_balance_cap, 0.00) != 0
                                                ),
                                                COALESCE(sick.available_balance_cap, 0.00)
                                                - tmp_sdata.total_sick_time_taken,
                                                tmp_sdata.prev_year_sick_time_available
                                                + tmp_sdata.total_sick_time_availble - tmp_sdata.total_sick_time_taken), 2
                                        )
                               )                                                                   AS totalSickTimeAvailable,
                        CONVERT(DECIMAL(18, 2), ROUND(tmp_sdata.total_sick_time_taken, 2))         AS totalSickTimeTaken,
                        CONVERT(DECIMAL(18, 2), ROUND(tmp_sdata.prev_year_sick_time_available, 2)) AS remainingSickTime,
                        emp_master.Last_Name                                                       AS lastName,
                        emp_master.First_Name                                                      AS firstName,
                        cl_sick_pool.Pool_Name                                                     AS clientName,
                        cl_sick_pool.Pool_Name                                                     AS customerNumber,
                        CASE
                            WHEN tmp_sdata.is_eligible = 1
                                THEN
                                'Y'
                            ELSE
                                'N'
                        END                                                                        AS isEligible,
                        NULL                                                                       AS 'Client_Employee_Alternate_Id',
                        NULL                                                                       AS 'Client_Parent_Id',
                        emp.Eor_Employee_Id
                FROM
                        @tmp_employee_sick_time_data     tmp_sdata
                    INNER JOIN
                        @tmp_bal_cap                     sick
                            ON sick.rule_id = tmp_sdata.rule_id
                               AND sick.eor_employee_id = tmp_sdata.eor_employee_id
                               AND sick.client_sick_time_pool_id = tmp_sdata.client_sick_time_pool_id
                               AND sick.is_pool = tmp_sdata.is_pool
                    INNER JOIN
                        CapsPay.Eo_Eor_Employee          emp
                            ON emp.Eor_Employee_Id = tmp_sdata.eor_employee_id
                    INNER JOIN
                        CapsPay.Eo_Eor_Employee_Master   emp_master
                            ON emp_master.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                               AND emp_master.Is_Deleted = 0
                    INNER JOIN
                        CapsPay.Cl_Client_Sick_Time_Pool cl_sick_pool
                            ON cl_sick_pool.Client_Sick_Time_Pool_Id = tmp_sdata.client_sick_time_pool_id
                WHERE
                        emp.Is_Deleted = 0
                        AND tmp_sdata.is_pool = 1
                        AND 1 = 2
                ORDER BY
                    emp_master.Last_Name,
                    emp_master.First_Name;


    /* Update if Client Employee Alternate ID is Zero/NULL */
    UPDATE
            R
    SET
            R.Client_Employee_Alternate_Id = eec.Client_Employee_Alternate_Id
    --SELECT eec.* 
    FROM
            @ResultSet                     R
        JOIN
            CapsPay.Eo_Eor_Employee_Client eec
                ON R.Client_Parent_Id = eec.Client_Id
                   AND eec.Eor_Employee_Id = R.Eor_Employee_Id
                   AND eec.Is_Deleted = 0
    WHERE
            (
                R.Client_Employee_Alternate_Id IS NULL
                OR R.Client_Employee_Alternate_Id = ''
            );



    SELECT
        customerNumber                                                          AS 'CUST NUMBER',
        clientName                                                              AS 'CLIENT NAME',
        ssn,
        ISNULL(CAST(Client_Employee_Alternate_Id AS VARCHAR(15)), 'Pending')    AS 'CLIENT EMPLOYEE ALTERNATE ID',
        lastName                                                                AS 'LAST NAME',
        firstName                                                               AS 'FIRST NAME',
        workState                                                               AS 'WORK STATE',
        city                                                                    AS 'CITY',
        ISNULL(CONVERT(DECIMAL(18, 2), ROUND(totalSickTimeAvailable, 2)), 0.00) AS 'TOTAL SICK TIME AVAILABLE',
        ISNULL(totalSickTimeTaken, 0)                                           AS 'CURRENT YEAR SICK TIME TAKEN',
        isEligible                                                              AS 'IS ELIGIBLE'
    FROM
        @ResultSet;


END;