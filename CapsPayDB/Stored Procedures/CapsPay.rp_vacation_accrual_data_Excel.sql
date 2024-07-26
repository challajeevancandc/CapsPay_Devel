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
                totalHours            VARCHAR(100),
                vacationAccrued        VARCHAR(100),
                vacationTaken          VARCHAR(100),
                TotalVacationAvailable VARCHAR(100),
                isEligible             VARCHAR(100)
            );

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
                            CONVERT(DECIMAL(18, 2), ROUND(vacemp.Worked_Hours, 2))     AS totalHours,
                            CONVERT(DECIMAL(18, 2), ROUND(vacemp.Vacation_Accrued, 2)) AS vacationAccrued,
                            CONVERT(DECIMAL(18, 2), ROUND(vacemp.Vacation_Taken, 2))   AS vacationTaken,
                            CONVERT(
                                       DECIMAL(18, 2),
                                       ROUND(ISNULL(vacemp.Vacation_Accrued, 0.00) - ISNULL(vacemp.Vacation_Taken, 0.00), 2)
                                   )                                                   AS TotalVacationAvailable,
                            CASE
                                WHEN vacemp.Is_Eligible = 0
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
							AND vacemp.Is_Exclude_From_Calculation=0
                            AND
                                (
                                    (@P_Client_Ids IS NULL)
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


        SELECT
            CONCAT(
                      eorEmployeeId, @Field_Delimiter, clientId, @Field_Delimiter, customerNumber, @Field_Delimiter,
                      ssn, @Field_Delimiter, lastName, @Field_Delimiter, firstName, @Field_Delimiter, employeeType,
                      @Field_Delimiter, hireDate, @Field_Delimiter, totalHours, @Field_Delimiter,
                      vacationAccrued, @Field_Delimiter, vacationTaken, @Field_Delimiter, TotalVacationAvailable,
                      @Field_Delimiter, isEligible, @Field_Delimiter, REPLACE(clientName, ',', ' ')
                  )
        FROM
            #tresult
        ORDER BY
            id;

    END;




