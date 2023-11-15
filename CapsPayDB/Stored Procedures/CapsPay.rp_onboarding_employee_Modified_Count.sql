SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE PROCEDURE [CapsPay].[rp_onboarding_employee_Modified_Count]
    @P_Batch_Id BIGINT,
    @P_Employee_Type INT, --0 -Onboarding Employess,1-Direct Depostit Employees, 2 --W9 Employee 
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
                middleInitial VARCHAR(50) '$.middleName',
                --eorEmployeeId INT '$.eorEmployeeId',
                isReviewRequired INT '$.isDDReviewRequired',
                isSkipped INT '$.isDDSkipped'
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
               'W9'
        FROM
            OPENJSON(@json, '$.w9FormDto')
            WITH
            (
                ssn VARCHAR(20) '$.ssn',
                --employeeStatus VARCHAR(10) '$.employeeStatus',
                lastName VARCHAR(50) '$.lastName',
                firstName VARCHAR(50) '$.firstName',
                middleInitial VARCHAR(50) '$.middleInitial',
                --eorEmployeeId INT '$.eorEmployeeId',
                isReviewRequired INT '$.isReviewRequired',
                isSkipped INT '$.isSkipped'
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
                   WHEN eorEmployeeId IS NOT NULL AND isskipped = 0
							THEN
                       'Y'
                   ELSE
                       'N'
               END AS updatedEmployee,
               pdf.pdfPageNumber AS pdfPageNumber
        FROM #emp_list emp
            JOIN #pdfPageNumber pdf
                ON pdf.Id = emp.Id
        WHERE emp.fileType IN ('I9','W4');

    END;

    ELSE IF (@P_Output_Id = 2 AND @P_Employee_Type = 0)
    BEGIN

        DECLARE @totalOnboardedEmployees INT;
        DECLARE @newEmployee INT;
        DECLARE @updatedEmployee INT;

        SELECT @totalOnboardedEmployees = COUNT(DISTINCT ssn)
        FROM #emp_list
		WHERE fileType IN ('I9','W4');

        SELECT @newEmployee = COUNT(DISTINCT ssn)
        FROM #emp_list
        WHERE eorEmployeeId IS NULL
		AND fileType IN ('I9','W4');

        SELECT @updatedEmployee = COUNT(*)
        FROM
        (
             SELECT DISTINCT
                   emp.lastName,
                   emp.firstName,
                   emp.ssn
            FROM #emp_list emp
            WHERE emp.eorEmployeeId IS NOT NULL AND isskipped = 0
        ) a;
        SELECT DISTINCT @totalOnboardedEmployees AS totalOnboardedEmployees,
               @newEmployee AS newEmployee,
               @updatedEmployee AS updatedEmployee
			   FROM #emp_list
			   WHERE fileType IN ('I9','W4')
    END;
    ELSE IF (@P_Output_Id = 1 AND @P_Employee_Type = 1)
    BEGIN
	DROP TABLE IF EXISTS #tmp_modified
	CREATE TABLE #tmp_modified
	( 
			ssn VARCHAR(12),
			unmaskSSN VARCHAR(10),
			lastName VARCHAR(50),
			firstName VARCHAR(50),
			employeeName VARCHAR(500),
            eorEmployeeId INT,
            currentRecordTimeStamp DATETIME,
            PreviousRecordTimeStamp DATETIME,
            TableName VARCHAR(200),
            modifiedFieldName VARCHAR(200),
            CurrentfieldValue VARCHAR(500),
            PreviousfieldValue VARCHAR(500)
        );

		INSERT INTO #tmp_modified
		EXEC CapsPay.rp_onboarding_employee_modified_master_data @P_Batch_Id , -- int
		                                                         1    -- tinyint
		
	DROP TABLE IF EXISTS #tmp_DD
	SELECT DISTINCT
			pb.Batch_Id,
               NULL AS Eor_Employee_id,
               cpinp.Payroll_Input_Id,
			   jsonarray.ddSSN AS ssn
			   INTO #tmp_DD
        FROM CapsPay.Pa_Batch pb
            JOIN CapsPay.Payroll_Input pinp
                ON pinp.Payroll_Input_Id = pb.Payroll_Input_Id
                   AND pinp.Is_Deleted = 0
            JOIN CapsPay.Payroll_Input cpinp
                ON cpinp.Package_Tracking_Id = pinp.Package_Tracking_Id
		    CROSS APPLY
            OPENJSON(cpinp.Payroll_Input)
            WITH
            (
                ddSSN VARCHAR(10) '$.ddFormDto.ssn'
            ) AS jsonarray
        WHERE pb.Is_Deleted = 0
			  AND cpinp.Payroll_Input_Type ='DD_BY_FORM'
              AND pb.Batch_Id = @P_Batch_Id
					
			 
             UPDATE t 
			 SET t.Eor_employee_id=emp.Eor_Employee_Id
			 FROM #tmp_DD t
			 JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.SSN = t.SSN AND empm.Is_Deleted=0
			  JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Master_Id = empm.Eor_Employee_Master_Id 
			  AND emp.Is_Deleted=0

        SELECT DISTINCT CONCAT('XXX-XX-',IIF( LEN(emp.ssn)=4,emp.ssn,SUBSTRING(emp.ssn, 6, 4))) AS ssn,
               emp.lastName,
               emp.firstName,
               emp.middleInitial,
               CONCAT(ISNULL(CONCAT(emp.lastName, ' '), ''), ISNULL(emp.firstName, ''), ISNULL(CONCAT(' ', emp.middleInitial), '')) AS Employee_Name,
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
                IIF(tmpm.unmaskSSN=emp.ssn,'Y','N') AS updatedEmployee, 
               pdf.pdfPageNumber AS pdfPageNumber
        FROM #emp_list emp
            JOIN #pdfPageNumber pdf
                ON pdf.Id = emp.Id
			LEFT JOIN #tmp_modified tmpm
			ON tmpm.unmaskSSN = emp.ssn
        WHERE emp.fileType = 'DD';

    END;
    IF (@P_Output_Id = 2 AND @P_Employee_Type = 1)
    BEGIN

        DECLARE @DDsuccessfully_ingested INT;
        DECLARE @totalcount INT;
        DECLARE @DDskipped INT;
        DECLARE @DDreviewRequired INT;

	   DROP TABLE IF EXISTS #tmp_isreview;
	   SELECT DISTINCT
	          fi.Process_Type AS step,
	          SUBSTRING(fi.Process_Type, PATINDEX('%SSN : %', fi.Process_Type) + 6, 4) AS ssN
	   INTO #tmp_isreview
	   FROM CapsPay.File_Review_Log fi
	       JOIN CapsPay.Pa_Batch pb
	           ON pb.Batch_Id = fi.Source_Id
	              AND pb.Is_Deleted = 0
	       JOIN #payroll_list pin
	           ON pin.Batch_Id = pb.Batch_Id
	   WHERE pin.Payroll_Input_Type = 'DD_BY_FORM'
	         AND fi.Source_Id = @P_Batch_Id
	         AND fi.Process_Type LIKE 'DD Completed%';
	   
	   SELECT @DDsuccessfully_ingested = COUNT(emp.isReviewRequired)
	   FROM #emp_list emp
	       JOIN #tmp_isreview treview
	           ON SUBSTRING(emp.ssn, 6, 4) = treview.ssN
	   WHERE emp.isReviewRequired = 0
	   AND fileType IN ('DD');
		 
        --SELECT @DDsuccessfully_ingested = COUNT(Source_Id)
        -- FROM CapsPay.File_Review_Log
        --WHERE Source_Id = @P_Batch_Id
        --      AND Process_Type like 'DD Completed%';

        SELECT @totalcount = COUNT(DISTINCT ssn)
        FROM #emp_list;

        SELECT @DDskipped = COUNT(DISTINCT ssn)
        FROM #emp_list
        WHERE isSkipped = 1;


        SELECT @DDreviewRequired = COUNT(DISTINCT ssn)
        FROM #emp_list
        WHERE isReviewRequired = 1;

        SELECT DISTINCT @totalcount AS Total_Employees,
               @DDsuccessfully_ingested AS successfully_ingested,
               @DDskipped AS skipped_Employees,
               @DDreviewRequired AS reviewRequired
			   FROM #emp_list
			   WHERE fileType ='DD';

    END;
	IF (@P_Output_Id = 1 AND @P_Employee_Type = 2)
    BEGIN
	SELECT DISTINCT
               ssn AS ssn,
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
                   WHEN eorEmployeeId IS NOT NULL AND isskipped = 0
							THEN
                       'Y'
                   ELSE
                       'N'
               END AS updatedEmployee,
               pdf.pdfPageNumber AS pdfPageNumber
        FROM #emp_list emp
            JOIN #pdfPageNumber pdf
                ON pdf.Id = emp.Id
        WHERE emp.fileType = 'W9';
	END;
	IF (@P_Output_Id = 2 AND @P_Employee_Type = 2)
    BEGIN
	DECLARE @totalw9Employees INT;
        DECLARE @w9newEmployee INT;
        DECLARE @w9updatedEmployee INT;

        SELECT @totalw9Employees = COUNT(DISTINCT ssn)
        FROM #emp_list
		WHERE fileType IN ('W9');

        SELECT @w9newEmployee = COUNT(DISTINCT ssn)
        FROM #emp_list
        WHERE eorEmployeeId IS NULL
		AND fileType IN ('W9');

        SELECT @w9updatedEmployee = COUNT(*)
        FROM
        (
             SELECT DISTINCT
                   emp.lastName,
                   emp.firstName,
                   emp.ssn
            FROM #emp_list emp
            WHERE emp.eorEmployeeId IS NOT NULL AND isskipped = 0
        ) a;
        SELECT DISTINCT @totalw9Employees AS totalOnboardedEmployees,
               @w9newEmployee AS newEmployee,
               @w9updatedEmployee AS updatedEmployee
			   FROM #emp_list
			   WHERE fileType IN ('W9')
		END;



    DROP TABLE IF EXISTS #payroll_list;
    DROP TABLE IF EXISTS #emp_list;
    DROP TABLE IF EXISTS #pdfPageNumber;



END;
GO