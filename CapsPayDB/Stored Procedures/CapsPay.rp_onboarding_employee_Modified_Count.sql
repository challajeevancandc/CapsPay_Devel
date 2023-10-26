SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE PROCEDURE [CapsPay].[rp_onboarding_employee_Modified_Count]
    @P_Batch_Id BIGINT,
    @P_Employee_Type BIT, --0 -Onboarding Employess,1-Direct Depostit Employees
    @P_Output_Id INT
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN


    DROP TABLE IF EXISTS #payroll_list;
    CREATE TABLE #payroll_list
    (
        Id BIGINT IDENTITY(1, 1) NOT FOR REPLICATION NOT NULL,
        Batch_Id BIGINT,
        Payroll_Input_Id INT,
        Payroll_Input VARCHAR(MAX),
        Payroll_Input_Type VARCHAR(50)
    );

    DROP TABLE IF EXISTS #emp_list;
    CREATE TABLE #emp_list
    (
        Id BIGINT IDENTITY(1, 1) NOT FOR REPLICATION NOT NULL,
        ssn VARCHAR(30),
        employeeStatus VARCHAR(10),
        lastName VARCHAR(50),
        firstName VARCHAR(50),
        middleInitial VARCHAR(50),
        eorEmployeeId VARCHAR(100),
        isReviewRequired BIT,
        isSkipped BIT,
        fileType VARCHAR(5)
    );
    DROP TABLE IF EXISTS #pdfPageNumber;
    CREATE TABLE #pdfPageNumber
    (
        Id BIGINT IDENTITY(1, 1) NOT FOR REPLICATION NOT NULL,
        pdfPageNumber VARCHAR(15)
    );

    INSERT INTO #payroll_list
    (
        Batch_Id,
        Payroll_Input_Id,
        Payroll_Input,
        Payroll_Input_Type
    )
    SELECT pb.Batch_Id,
           cpinp.Payroll_Input_Id,
           cpinp.Payroll_Input,
           cpinp.Payroll_Input_Type
    FROM CapsPay.Pa_Batch pb
        JOIN CapsPay.Payroll_Input pinp
            ON pinp.Payroll_Input_Id = pb.Payroll_Input_Id
               AND pinp.Is_Deleted = 0
               AND pb.Is_Deleted = 0
        JOIN CapsPay.Payroll_Input cpinp
            ON pinp.Package_Tracking_Id = cpinp.Package_Tracking_Id
               AND cpinp.Is_Deleted = 0
    WHERE pb.Batch_Id = @P_Batch_Id
          AND cpinp.Payroll_Input IS NOT NULL;

    DECLARE @count INT =
            (
                SELECT COUNT(1)FROM #payroll_list
            );

    DECLARE @j INT = 1;
    WHILE (@j <= @count)
    BEGIN
        DECLARE @json VARCHAR(MAX) =
                (
                    SELECT Payroll_Input FROM #payroll_list WHERE Id = @j
                );
        INSERT INTO #emp_list
        (
            ssn,
            employeeStatus,
            lastName,
            firstName,
            middleInitial,
            eorEmployeeId,
            isReviewRequired,
            isSkipped,
            fileType
        )
        SELECT ssn,
               employeeStatus,
               lastName,
               firstName,
               middleInitial,
               eorEmployeeId,
               isReviewRequired,
               isSkipped,
               'W4'
        FROM
            OPENJSON(@json, '$.w4FormDto')
            WITH
            (
                ssn VARCHAR(20) '$.ssn',
                employeeStatus VARCHAR(10) '$.employeeStatus',
                lastName VARCHAR(50) '$.lastName',
                firstName VARCHAR(50) '$.firstName',
                middleInitial VARCHAR(50) '$.middleInitial',
                eorEmployeeId INT '$.eorEmployeeId',
                isReviewRequired INT '$.isReviewRequired',
                isSkipped INT '$.isSkipped'
            )
        UNION ALL
        SELECT ssn,
               employeeStatus,
               lastName,
               firstName,
               middleInitial,
               eorEmployeeId,
               isReviewRequired,
               isSkipped,
               'I9'
        FROM
            OPENJSON(@json, '$.i9FormDto')
            WITH
            (
                ssn VARCHAR(20) '$.ssn',
                employeeStatus VARCHAR(10) '$.employeeStatus',
                lastName VARCHAR(50) '$.lastName',
                firstName VARCHAR(50) '$.firstName',
                middleInitial VARCHAR(50) '$.middleInitial',
                eorEmployeeId INT '$.eorEmployeeId',
                isReviewRequired INT '$.isReviewRequired',
                isSkipped INT '$.isSkipped'
            )
        UNION ALL
        SELECT ssn,
               NULL AS employeeStatus,
               lastName,
               firstName,
               middleInitial,
               NULL AS eorEmployeeId,
               isReviewRequired,
               isSkipped,
               'DD'
        FROM
            OPENJSON(@json, '$.ddFormDto')
            WITH
            (
                ssn VARCHAR(20) '$.ssn',
                --employeeStatus VARCHAR(10) '$.employeeStatus',
                lastName VARCHAR(50) '$.lastName',
                firstName VARCHAR(50) '$.firstName',
                middleInitial VARCHAR(50) '$.middleInitial',
                --eorEmployeeId INT '$.eorEmployeeId',
                isReviewRequired INT '$.isDDReviewRequired',
                isSkipped INT '$.isDDSkipped'
            );

        SET @j = @j + 1;

    END;

    DECLARE @count2 INT =
            (
                SELECT COUNT(1)FROM #payroll_list
            );

    DECLARE @k INT = 1;
    WHILE (@k <= @count2)
    BEGIN
        DECLARE @json2 VARCHAR(MAX) =
                (
                    SELECT Payroll_Input FROM #payroll_list WHERE Id = @k
                );
        INSERT INTO #pdfPageNumber
        (
            pdfPageNumber
        )
        SELECT pdfPageNumber
        FROM
            OPENJSON(@json2, '$.packageTrackingDetailsDto')
            WITH
            (
                pdfPageNumber NVARCHAR(10) '$.documentPageNumbers'
            )
        UNION
        SELECT pdfPageNumber
        FROM
            OPENJSON(@json2, '$.packageTrackingDetailsDto')
            WITH
            (
                pdfPageNumber NVARCHAR(10) '$.documentPageNumbers'
            );


        SET @k = @k + 1;

    END;

    IF (@P_Output_Id = 1 AND @P_Employee_Type = 0)
    BEGIN
        SELECT DISTINCT
               CONCAT('XXX-XX-', SUBSTRING(ssn, 6, 4)) AS ssn,
               UPPER(lastName) AS lastName,
               UPPER(firstName) AS firstName,
               UPPER(middleInitial) AS middleInitial,
               UPPER(CONCAT(
                               ISNULL(CONCAT(lastName, ', '), ''),
                               ISNULL(firstName, ''),
                               ISNULL(CONCAT(' ', middleInitial), '')
                           )
                    ) AS Employee_Name,
               CASE
                   WHEN
                   (
                       isReviewRequired IS NULL
                       OR isReviewRequired = 0
                   ) THEN
                       'N'
                   ELSE
                       'Y'
               END AS needReview,
               emp.fileType,
               CASE
                   WHEN
                   (
                       isSkipped IS NULL
                       OR isSkipped = 0
                   ) THEN
                       'N'
                   ELSE
                       'Y'
               END AS isSkipped,
               CASE
                   WHEN eorEmployeeId IS NULL THEN
                       'Y'
                   WHEN eorEmployeeId IS NULL
                        AND ssn IN
                            (
                                SELECT ssn FROM #emp_list WHERE eorEmployeeId IS NOT NULL
                            ) THEN
                       'Y'
                   WHEN eorEmployeeId IS NOT NULL
                        AND ssn IN
                            (
                                SELECT ssn FROM #emp_list WHERE eorEmployeeId IS NULL
                            ) THEN
                       'Y'
                   ELSE
                       'N'
               END AS newEmployee,
               CASE
                   WHEN eorEmployeeId IS NOT NULL
                        AND ssn NOT IN
                            (
                                SELECT ssn FROM #emp_list WHERE eorEmployeeId IS NULL
                            ) THEN
                       'Y'
                   ELSE
                       'N'
               END AS updatedEmployee,
               pdf.pdfPageNumber AS pdfPageNumber
        FROM #emp_list emp
            JOIN #pdfPageNumber pdf
                ON pdf.Id = emp.Id
        WHERE emp.fileType != 'DD';

    END;

    ELSE IF (@P_Output_Id = 2 AND @P_Employee_Type = 0)
    BEGIN

        DECLARE @totalOnboardedEmployees INT;
        DECLARE @newEmployee INT;
        DECLARE @updatedEmployee INT;

        SELECT @totalOnboardedEmployees = COUNT(DISTINCT ssn)
        FROM #emp_list;

        SELECT @newEmployee = COUNT(DISTINCT ssn)
        FROM #emp_list
        WHERE eorEmployeeId IS NULL;

        SELECT @updatedEmployee = COUNT(*)
        FROM
        (
            SELECT DISTINCT
                   emp.lastName,
                   emp.firstName,
                   emp.ssn
            FROM #emp_list emp
            WHERE emp.eorEmployeeId IS NOT NULL
                  AND emp.fileType = 'I9'
            INTERSECT
            SELECT DISTINCT
                   emp.lastName,
                   emp.firstName,
                   emp.ssn
            FROM #emp_list emp
            WHERE emp.eorEmployeeId IS NOT NULL
                  AND emp.fileType = 'W4'
        ) a;
        SELECT DISTINCT @totalOnboardedEmployees AS totalOnboardedEmployees,
               @newEmployee AS newEmployee,
               @updatedEmployee AS updatedEmployee,
			   fileType
			   FROM #emp_list
			   WHERE fileType IN ('I9','W4');
    END;
    ELSE IF (@P_Output_Id = 1 AND @P_Employee_Type = 1)
    BEGIN
        SELECT CONCAT('XXX-XX-', SUBSTRING(ssn, 6, 4)) AS ssn,
               lastName,
               firstName,
               middleInitial,
               CONCAT(ISNULL(CONCAT(lastName, ', '), ''), ISNULL(firstName, ''), ISNULL(CONCAT(' ', middleInitial), '')) AS Employee_Name,
               CASE
                   WHEN
                   (
                       isReviewRequired IS NULL
                       OR isReviewRequired = 0
                   ) THEN
                       'N'
                   ELSE
                       'Y'
               END AS needReview,
               'DD Form' AS fileType,
               CASE
                   WHEN
                   (
                       isSkipped IS NULL
                       OR isSkipped = 0
                   ) THEN
                       'N'
                   ELSE
                       'Y'
               END AS isSkipped,
               CASE
                   WHEN eorEmployeeId IS NOT NULL THEN
                       'Y'
                   ELSE
                       'N'
               END AS updatedEmployee,
               pdf.pdfPageNumber AS pdfPageNumber
        FROM #emp_list emp
            JOIN #pdfPageNumber pdf
                ON pdf.Id = emp.Id
        WHERE emp.fileType = 'DD';

    END;
    IF (@P_Output_Id = 2 AND @P_Employee_Type = 1)
    BEGIN

        DECLARE @DDsuccessfully_ingested INT;
        DECLARE @totalcount INT;
        DECLARE @DDskipped INT;
        DECLARE @DDreviewRequired INT;

        SELECT @DDsuccessfully_ingested = COUNT(Source_Id)
         FROM CapsPay.File_Review_Log
        WHERE Source_Id = @P_Batch_Id
              AND Process_Type like 'DD Completed%';

        SELECT @totalcount = COUNT(DISTINCT ssn)
        FROM #emp_list;

        SELECT @DDskipped = COUNT(DISTINCT ssn)
        FROM #emp_list
        WHERE isSkipped = 1;


        SELECT @DDreviewRequired = COUNT(DISTINCT ssn)
        FROM #emp_list
        WHERE isReviewRequired = 1;

        SELECT @totalcount AS Total_Employees,
               @DDsuccessfully_ingested AS successfully_ingested,
               @DDskipped AS skipped_Employees,
               @DDreviewRequired AS reviewRequired;

    END;

    DROP TABLE IF EXISTS #payroll_list;
    DROP TABLE IF EXISTS #emp_list;
    DROP TABLE IF EXISTS #pdfPageNumber;



END;
GO