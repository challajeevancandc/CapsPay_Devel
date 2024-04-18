SET ANSI_NULLS ON;
GO

SET QUOTED_IDENTIFIER ON;

GO

CREATE PROCEDURE [CapsPay].[rp_vacation_accrual_data_Excel]
    @P_Client_Sick_Time_Pool_Ids VARCHAR(MAX),
    @P_Client_Ids                VARCHAR(MAX),  -- Customer or Client Number
    @P_Invoice_Date_From         DATE,          -- invoice date
    @P_Invoice_Date_To           DATE,          -- invoice date    
    @P_Ssn_From                  VARCHAR(50),   -- SSN
    @P_Ssn_To                    VARCHAR(50),   -- SSN,
    @P_Show_SSN                  BIT,
	   @P_Rpt_Fmt VARCHAR(10) ,-- Report Format                                                             
    @P_User_Id INT ,-- USER ID 	
    @P_Eor_Id                    SMALLINT       -- peor
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

        DECLARE @Sql NVARCHAR(MAX);
        DECLARE @Field_Delimiter VARCHAR(2) = ',';

        IF @P_Invoice_Date_From IS NULL
            SET @P_Invoice_Date_From = '2014-01-01';

        IF @P_Invoice_Date_To IS NULL
            SET @P_Invoice_Date_To = FORMAT(GETDATE(), 'yyyy-MM-dd');

        CREATE TABLE #tmp_client_id
            (
                client_id INT
            );

        SET @Sql = N'INSERT INTO #tmp_client_id Select ' + REPLACE(@P_Client_Ids, ',', ' UNION ALL Select ');

        EXEC sp_executesql
            @Sql;

        CREATE TABLE #tmp_client_sick_time_pool_id
            (
                client_sick_time_pool_id INT
            );

        SET @Sql
            = N'INSERT INTO #tmp_client_sick_time_pool_id Select '
              + REPLACE(@P_Client_Sick_Time_Pool_Ids, ',', ' UNION ALL Select ');

        EXEC sp_executesql
            @Sql;


        DROP TABLE IF EXISTS #tresult;
        CREATE TABLE #tresult
            (
                id                              INT IDENTITY,
                eorEmployeeId                   VARCHAR(100),
                clientId                        VARCHAR(100),
                clientName                      VARCHAR(100),
                customerNumber                  VARCHAR(100),
                ssn                             VARCHAR(100),
                lastName                        VARCHAR(100),
                firstName                       VARCHAR(100),
                clientDateOfJoining             VARCHAR(100),
                currentHours                    VARCHAR(100),
                currentAccrued                  VARCHAR(100),
                currentTaken                    VARCHAR(100),
                previousBalance                 VARCHAR(100),
                currentVacctionAvailableBalance VARCHAR(100),
                isEligible                      VARCHAR(100)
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
                        'clientDateOfJoining',
                        'currentHours',
                        'currentAccrued',
                        'currentTaken',
                        'previousBalance',
                        'currentVacctionAvailableBalance',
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
                clientDateOfJoining,
                currentHours,
                currentAccrued,
                currentTaken,
                previousBalance,
                currentVacctionAvailableBalance,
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
                            vacemp.Client_Date_Of_Joining                              AS clientDateOfJoining,
                            CONVERT(DECIMAL(18, 2), ROUND(vacemp.Current_Hours, 2))    AS currentHours,
                            CONVERT(DECIMAL(18, 2), ROUND(vacemp.Current_Accrued, 2))  AS currentAccrued,
                            CONVERT(DECIMAL(18, 2), ROUND(vacemp.Current_Taken, 2))    AS currentTaken,
                            CONVERT(DECIMAL(18, 2), ROUND(vacemp.Previous_Balance, 2)) AS previousBalance,
                            CONVERT(
                                       DECIMAL(18, 2),
                                       ROUND((vacemp.Current_Accrued + vacemp.Previous_Balance) - vacemp.Current_Taken, 2)
                                   )                                                   AS currentVacctionAvailableBalance,
                            CASE
                                WHEN DATEDIFF(DAY, vacemp.Client_Date_Of_Joining, GETDATE()) < 90
                                    THEN
                                    'N'
                                ELSE
                                    'Y'
                            END                                                        AS isEligible
                    FROM
                            CapsPay.Vacation_Accrual_Employee vacemp
                        JOIN
                            CapsPay.Cl_Client                 cl
                                ON cl.Client_Id              = vacemp.Client_Id
                                   AND  cl.Is_Deleted        = 0
                        JOIN
                            CapsPay.Eo_Eor_Employee           ee
                                ON ee.Eor_Employee_Id        = vacemp.Eor_Employee_Id
                                   AND  ee.Is_Deleted        = 0
                        JOIN
                            CapsPay.Eo_Eor_Employee_Master    em
                                ON em.Eor_Employee_Master_Id = ee.Eor_Employee_Master_Id
                                   AND  em.Is_Deleted        = 0
                    WHERE
                            vacemp.Is_Deleted          = 0
                            AND ee.Eor_Id              = @P_Eor_Id
                            AND
                                (
                                    (
                                        @P_Client_Ids IS NULL
                                        AND @P_Client_Sick_Time_Pool_Ids IS NULL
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
                                )
                            AND vacemp.Updated_On      > @P_Invoice_Date_From
                            AND vacemp.Updated_On      <= @P_Invoice_Date_To;


        SELECT
            CONCAT(
                      eorEmployeeId, @Field_Delimiter, clientId, @Field_Delimiter, customerNumber, @Field_Delimiter,
                      ssn, @Field_Delimiter, lastName, @Field_Delimiter, firstName, @Field_Delimiter,
                      clientDateOfJoining, @Field_Delimiter, currentHours, @Field_Delimiter, currentAccrued,
                      @Field_Delimiter, currentTaken, @Field_Delimiter, previousBalance, @Field_Delimiter,
                      currentVacctionAvailableBalance, @Field_Delimiter, isEligible, @Field_Delimiter,
					   REPLACE(clientname, ',', ' ')
                  )
        FROM
            #tresult
        ORDER BY
            id;

    END;




