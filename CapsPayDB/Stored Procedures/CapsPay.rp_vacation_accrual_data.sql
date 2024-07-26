SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE PROCEDURE [CapsPay].[rp_vacation_accrual_data]
    @P_Client_Ids                VARCHAR(MAX),  -- Customer or Client Number
    @P_Ssn_From                  VARCHAR(50),   -- SSN
    @P_Ssn_To                    VARCHAR(50),   -- SSN,
    @P_Show_SSN                  BIT,
    @P_Eor_Id                    SMALLINT       -- peor
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

        DECLARE @Sql NVARCHAR(MAX);

        CREATE TABLE #tmp_client_id
            (
                client_id INT
            );

        SET @Sql = N'INSERT INTO #tmp_client_id Select ' + REPLACE(@P_Client_Ids, ',', ' UNION ALL Select ');

        EXEC sp_executesql
            @Sql;

      
        SELECT
                ee.Eor_Employee_Id                                         AS eorEmployeeId,
                cl.Client_Id                                               AS clientId,
                cl.Client_Name                                             AS clientName,
                cl.Am_Customer_Num                                         AS customerNumber,
                CASE
                    WHEN ISNULL(@P_Show_SSN, 0) = 0
                        THEN
                        'xxx-xx-' + CONVERT(VARCHAR(4), RIGHT(em.SSN, 4))
                    ELSE
                        em.SSN
                END                                                        AS ssn,
                em.Last_Name                                               AS lastName,
                em.First_Name                                              AS firstName,
                emptype.Employee_Type                                      AS employeeType,
                vacemp.Hire_Date                                           AS hireDate,
                CONVERT(DECIMAL(18, 2), vacemp.Worked_Hours)     AS workedHours,
                CONVERT(DECIMAL(18, 2), vacemp.Vacation_Accrued) AS vacationAccrued,
                CONVERT(DECIMAL(18, 2), vacemp.Vacation_Taken)   AS vacationTaken,
                CONVERT(
                           DECIMAL(18, 2),
                           ISNULL(vacemp.Vacation_Accrued, 0.00) - ISNULL(vacemp.Vacation_Taken, 0.00)
                       )                                                   AS TotalVacctionAvailable,
                CASE
                    WHEN vacemp.Is_Eligible=0
                        THEN
                        'N'
                    ELSE
                        'Y'
                END                                                        AS isEligible
        FROM
                CapsPay.Vacation_Accrual_Employee vacemp
			JOIN CapsPay.Vacation_Accrual vac 
					ON vac.Client_Id = vacemp.Client_Id
					    AND vac.Is_Deleted=0 AND vac.Is_Active=1
            JOIN
                CapsPay.Cl_Client                 cl
                    ON cl.Client_Id              = vacemp.Client_Id
                       AND  cl.Is_Deleted        = 0
            JOIN
                CapsPay.Eo_Eor_Employee           ee
                    ON ee.Eor_Employee_Id        = vacemp.Eor_Employee_Id
                       AND  ee.Is_Deleted        = 0
            JOIN
                CapsPay.Aa_Employee_Type          emptype
                    ON emptype.Employee_Type_Id  = ee.Employee_Type_Id
                       AND  emptype.Is_Deleted   = 0
            JOIN
                CapsPay.Eo_Eor_Employee_Master    em
                    ON em.Eor_Employee_Master_Id = ee.Eor_Employee_Master_Id
                       AND  em.Is_Deleted        = 0
        WHERE
                vacemp.Is_Deleted          = 0
                AND ee.Eor_Id              = @P_Eor_Id
				--AND vacemp.Is_Exclude_From_Calculation=0
                AND
                    (
                        (
                            @P_Client_Ids IS NULL
                            
                        )
                        OR  (cl.Client_Id IN
                                 (
                                     SELECT
                                            client_id
                                     FROM
                                            #tmp_client_id
                                 )
                            )
                    )
                AND
                    (
                        @P_Ssn_From IS NULL
                        OR
                            (
                                em.SSN     >= @P_Ssn_From
                                AND em.SSN <= @P_Ssn_To
                            )
                    );

        DROP TABLE IF EXISTS #tmp_client_id;
        DROP TABLE IF EXISTS #tmp_client_sick_time_pool_id;


    END;




