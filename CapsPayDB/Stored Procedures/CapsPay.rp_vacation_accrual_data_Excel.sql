SET ANSI_NULLS ON;
GO

SET QUOTED_IDENTIFIER ON;

GO

CREATE PROCEDURE [CapsPay].[rp_vacation_accrual_data_Excel]
    @P_Client_Ids VARCHAR(MAX), -- Customer or Client Number     
    @P_Ssn_From   VARCHAR(50),  -- SSN
    @P_Ssn_To     VARCHAR(50),  -- SSN,
    @P_Show_SSN   BIT,
    @P_Rpt_Fmt    VARCHAR(10),
    @P_User_Id    INT,          -- USER ID 	
    @P_Eor_Id     SMALLINT      -- peor
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

        DECLARE @Sql NVARCHAR(MAX);
        DECLARE @Field_Delimiter VARCHAR(2) = ',';

        DROP TABLE IF EXISTS #tmp_client_id;
        CREATE TABLE #tmp_client_id
            (
                client_id INT
            );

        SET @Sql = N'INSERT INTO #tmp_client_id Select ' + REPLACE(@P_Client_Ids, ',', ' UNION ALL Select ');

        EXEC sp_executesql
            @Sql;




        DROP TABLE IF EXISTS #tresult;
        CREATE TABLE #tresult
            (
                id                     INT IDENTITY,
                eorEmployeeId          VARCHAR(100),
                clientId               VARCHAR(100),
                clientName             VARCHAR(100),
                customerNumber         VARCHAR(100),
                ssn                    VARCHAR(100),
                lastName               VARCHAR(100),
                firstName              VARCHAR(100),
                employeeType           VARCHAR(100),
                hireDate               VARCHAR(100),
                totalHours             VARCHAR(100),
                vacationAccrued        VARCHAR(100),
                vacationTaken          VARCHAR(100),
                TotalVacationAvailable VARCHAR(100),
                isEligible             VARCHAR(100)
            );

        DROP TABLE IF EXISTS #Vacation_Detail;
        SELECT
                ee.Eor_Employee_Id,
                cl.Client_Id,
                cl.Client_Name,
                cl.Am_Customer_Num,
                em.SSN,
                em.Last_Name,
                em.First_Name,
                emptype.Employee_Type,
                vacemp.Hire_Date,
                vacdata.Cap_Hours,
                vacdata.Is_Eligible,
                vacemp.Is_Per_Pay_Period,
                ps.Vacation_Qualified_Hours AS Pay_Sheet_Hours,
                ps.Vacation_Accrued         AS Pay_Sheet_Accrued,
                ps.Vacation_Taken           AS Pay_Sheet_Taken
        INTO    #Vacation_Detail
        FROM
                CapsPay.Vacation_Accrual_Employee     AS vacemp WITH (NOLOCK)
            INNER JOIN
                CapsPay.Vacation_Accrual_Process_Data AS vacdata WITH (NOLOCK)
                    ON vacdata.Vacation_Accrual_Employee_Id = vacemp.Vacation_Accrual_Employee_Id
                       AND vacemp.Is_Deleted = 0
                       AND vacdata.Is_Deleted = 0
                       AND vacdata.Vacation_Accrual_Processed_Data_Id =
                           (
                               SELECT
                                   MAX(p2.Vacation_Accrual_Processed_Data_Id)
                               FROM
                                   CapsPay.Vacation_Accrual_Process_Data p2
                               WHERE
                                   p2.Vacation_Accrual_Processed_Data_Id = vacdata.Vacation_Accrual_Processed_Data_Id
                                   AND p2.Is_Deleted = 0
                           )
            INNER JOIN
                CapsPay.Vacation_Accrual              AS vac
                    ON vac.Client_Id = vacemp.Client_Id
                       AND vac.Is_Deleted = 0
                       AND vac.Is_Active = 1
            INNER JOIN
                CapsPay.Ps_Pay_Sheet                  AS ps
                    ON ps.Eor_Employee_Id = vacdata.Eor_Employee_Id
                       AND ps.Is_Deleted = 0
            INNER JOIN
                CapsPay.Cl_Client                     AS cl
                    ON cl.Client_Id = vacemp.Client_Id
                       AND cl.Is_Deleted = 0
            INNER JOIN
                CapsPay.Eo_Eor_Employee               AS ee
                    ON ee.Eor_Employee_Id = vacemp.Eor_Employee_Id
                       AND ee.Is_Deleted = 0
            INNER JOIN
                CapsPay.Aa_Employee_Type              AS emptype
                    ON emptype.Employee_Type_Id = ee.Employee_Type_Id
                       AND emptype.Is_Deleted = 0
            INNER JOIN
                CapsPay.Eo_Eor_Employee_Master        AS em
                    ON em.Eor_Employee_Master_Id = ee.Eor_Employee_Master_Id
                       AND em.Is_Deleted = 0
        WHERE
                vacemp.Is_Exclude_From_Calculation = 0
                AND ee.Eor_Id = @P_Eor_Id
                AND
                    (
                        @P_Client_Ids IS NULL
                        OR cl.Client_Id IN
                               (
                                   SELECT
                                       client_id
                                   FROM
                                       #tmp_client_id
                               )
                    )
                AND
                    (
                        @P_Ssn_From IS NULL
                        OR
                            (
                                em.SSN >= @P_Ssn_From
                                AND em.SSN <= @P_Ssn_To
                            )
                    );

        DROP TABLE IF EXISTS #Vacation_Summary;
        SELECT
             Eor_Employee_Id,
             Client_Id,
             SUM(Pay_Sheet_Hours)   AS Worked_Hours,
             SUM(Pay_Sheet_Accrued) AS Vacation_Accrued,
             SUM(Pay_Sheet_Taken)   AS Vacation_Taken
        INTO #Vacation_Summary
        FROM
             #Vacation_Detail
        GROUP BY
             Eor_Employee_Id,
             Client_Id;

        INSERT INTO #tresult
                    SELECT
                        'eorEmployeeId',
                        'clientId',
                        'clientName',
                        'customerNumber',
                        'ssn',
                        'lastName',
                        'firstName',
                        'employeeType',
                        'hireDate',
                        'totalHours',
                        'vacationAccrued',
                        'vacationTaken',
                        'TotalVacationAvailable',
                        'isEligible';

        IF EXISTS
            (
                SELECT
                    '1'
                FROM
                    #Vacation_Summary WITH (NOLOCK)
            )
            BEGIN
                INSERT INTO #tresult
                    (
                        eorEmployeeId,
                        clientId,
                        clientName,
                        customerNumber,
                        ssn,
                        lastName,
                        firstName,
                        employeeType,
                        hireDate,
                        totalHours,
                        vacationAccrued,
                        vacationTaken,
                        TotalVacationAvailable,
                        isEligible
                    )
                            SELECT  DISTINCT
                                    t.Eor_Employee_Id,
                                    t.Client_Id,
                                    vac.Client_Name,
                                    vac.Am_Customer_Num,
                                    CASE
                                        WHEN ISNULL(@P_Show_SSN, 0) = 0
                                            THEN
                                            'xxx-xx-' + RIGHT(vac.SSN, 4)
                                        ELSE
                                            vac.SSN
                                    END,
                                    vac.Last_Name,
                                    vac.First_Name,
                                    vac.Employee_Type,
                                    vac.Hire_Date,
                                    CONVERT(DECIMAL(18, 2), t.Worked_Hours),
                                    CONVERT(
                                               DECIMAL(18, 2),
                                               CASE
                                                   WHEN t.Vacation_Accrued - t.Vacation_Taken > vac.Cap_Hours
                                                        AND vac.Cap_Hours > 0
                                                        AND vac.Is_Per_Pay_Period = 0
                                                       THEN
                                                       vac.Cap_Hours
                                                   ELSE
                                                       t.Vacation_Accrued
                                               END
                                           ),
                                    CONVERT(DECIMAL(18, 2), t.Vacation_Taken),
                                    CONVERT(
                                               DECIMAL(18, 2),
                                               CASE
                                                   WHEN t.Vacation_Accrued - t.Vacation_Taken > vac.Cap_Hours
                                                        AND vac.Cap_Hours > 0
                                                        AND vac.Is_Per_Pay_Period = 0
                                                       THEN
                                                       vac.Cap_Hours
                                                   ELSE
                                                       t.Vacation_Accrued
                                               END - ISNULL(t.Vacation_Taken, 0.00)
                                           ),
                                    CASE
                                        WHEN vac.Is_Eligible = 0
                                            THEN
                                            'N'
                                        ELSE
                                            'Y'
                                    END
                            FROM
                                    #Vacation_Summary t
                                JOIN
                                    #Vacation_Detail  vac
                                        ON vac.Client_Id = t.Client_Id
                                           AND vac.Eor_Employee_Id = t.Eor_Employee_Id;
            END;

        SELECT
            CONCAT(
                      eorEmployeeId, @Field_Delimiter, clientId, @Field_Delimiter, customerNumber, @Field_Delimiter,
                      ssn, @Field_Delimiter, lastName, @Field_Delimiter, firstName, @Field_Delimiter, employeeType,
                      @Field_Delimiter, hireDate, @Field_Delimiter, totalHours, @Field_Delimiter, vacationAccrued,
                      @Field_Delimiter, vacationTaken, @Field_Delimiter, TotalVacationAvailable, @Field_Delimiter,
                      isEligible, @Field_Delimiter, REPLACE(clientName, ',', ' ')
                  )
        FROM
            #tresult
        ORDER BY
            id;
    END;
GO
