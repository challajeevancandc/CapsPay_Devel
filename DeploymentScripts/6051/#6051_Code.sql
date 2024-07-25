----code--------
PRINT N'Altering [CapsPay].[rp_onboarding_employee_modified_count]'
GO
ALTER PROCEDURE [CapsPay].[rp_onboarding_employee_modified_count] 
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
        fileType VARCHAR(5),
		isUpdate BIT,
		batchId BIGINT,
		PayrollInputId BIGINT,
		Eor_id  TINYINT,
		employeeTypeId SMALLINT,
		isnewemp BIT,
		fedid VARCHAR(11)
    );
    DROP TABLE IF EXISTS #pdfPageNumber;
    CREATE TABLE #pdfPageNumber
    (
        Id BIGINT IDENTITY(1, 1) NOT FOR REPLICATION NOT NULL,
		fileType VARCHAR(50),
        pdfPageNumber VARCHAR(15)
    );
	 DROP TABLE IF EXISTS #pdfPageNumberForDD;
    CREATE TABLE #pdfPageNumberForDD
    (
        Id BIGINT IDENTITY(1, 1) NOT FOR REPLICATION NOT NULL,
		DDSSN VARCHAR(20),
		ddpagetype VARCHAR(10),
        ddpdfPageNumber VARCHAR(15),
		PayrollInputId BIGINT,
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
        DECLARE @json VARCHAR(MAX) ;
		DECLARE @PayrollInputId BIGINT;
                
         SELECT @json=Payroll_Input, @PayrollInputId=Payroll_Input_Id 
		 FROM #payroll_list WHERE Id = @j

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
            fileType,
			isUpdate,
			batchId,
			PayrollInputId,
			Eor_id,
			employeeTypeId,
			isnewemp,
			fedid
        )
        SELECT ssn,
               employeeStatus,
               lastName,
               firstName,
               middleInitial,
               eorEmployeeId,
               isReviewRequired,
               isSkipped,
               'W4',
			   0 AS  isUpdate,
			   batchId,
			   @PayrollInputId,
			   eor_id,
			   employeeTypeId,
			   0 AS isnewemp,
			   0 AS fedid
        FROM
            OPENJSON(@json, '$.w4FormDto')
            WITH
            (
                eor_id TINYINT '$.eorId',
				ssn VARCHAR(20) '$.ssn',
                employeeStatus VARCHAR(10) '$.employeeStatus',
                lastName VARCHAR(50) '$.lastName',
                firstName VARCHAR(50) '$.firstName',
                middleInitial VARCHAR(50) '$.middleInitial',
                eorEmployeeId INT '$.eorEmployeeId',
                isReviewRequired INT '$.isReviewRequired',
                isSkipped INT '$.isSkipped',
				batchId BIGINT '$.batchId',
				employeeTypeId SMALLINT '$.employeeTypeId'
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
               'I9',
			   0 AS  isUpdate,
			   batchId,
			   @PayrollInputId,
			   Eor_id,
			   employeeTypeId,
			   0 AS isnewemp,
			   0 AS fedid
        FROM
            OPENJSON(@json, '$.i9FormDto')
            WITH
            (
				eor_id TINYINT '$.eorId',
                ssn VARCHAR(20) '$.ssn',
                employeeStatus VARCHAR(10) '$.employeeStatus',
                lastName VARCHAR(50) '$.lastName',
                firstName VARCHAR(50) '$.firstName',
                middleInitial VARCHAR(50) '$.middleInitial',
                eorEmployeeId INT '$.eorEmployeeId',
                isReviewRequired INT '$.isReviewRequired',
                isSkipped INT '$.isSkipped',
				batchId BIGINT '$.batchId',
				employeeTypeId SMALLINT '$.employeeTypeId'
            )
        UNION ALL
        SELECT ssn,
               NULL AS employeeStatus,
               lastName,
               firstName,
               middleInitial,
               eorEmployeeId,
               isReviewRequired,
               isSkipped,
               'DD',
			   0 AS  isUpdate,
				batchId,
			   @PayrollInputId,
			   Eor_id,
			   employeeTypeId,
			   0 AS isnewemp,
			   fedid
        FROM
            OPENJSON(@json, '$.ddFormDto')
            WITH
            (
				eor_id TINYINT '$.eorId',
                ssn VARCHAR(20) '$.ssn',
                --employeeStatus VARCHAR(10) '$.employeeStatus',
                lastName VARCHAR(50) '$.lastName',
                firstName VARCHAR(50) '$.firstName',
                middleInitial VARCHAR(50) '$.middleName',
                eorEmployeeId INT '$.eorEmployeeId',
                isReviewRequired INT '$.isDDReviewRequired',
                isSkipped INT '$.isDDSkipped',
				batchId BIGINT '$.batchId',
				employeeTypeId SMALLINT '$.employeeTypeId',
				fedid VARCHAR(11) '$.fedId'
            )
		UNION ALL
        SELECT ssn,
               NULL AS employeeStatus,
               lastName,
               firstName,
               middleInitial,
               eorEmployeeId,
               isReviewRequired,
               isSkipped,
               'W9',
			   0 AS  isUpdate,
				batchId,
			   @PayrollInputId,
			   Eor_id,
			   employeeTypeId,
			   0 AS isnewemp,
			   fedid
        FROM
            OPENJSON(@json, '$.w9FormDto')
            WITH
            (
				eor_id TINYINT '$.eorId',
                ssn VARCHAR(20) '$.ssn',
                --employeeStatus VARCHAR(10) '$.employeeStatus',
                lastName VARCHAR(50) '$.lastName',
                firstName VARCHAR(50) '$.firstName',
                middleInitial VARCHAR(50) '$.middleInitial',
                eorEmployeeId INT '$.eorEmployeeId',
                isReviewRequired INT '$.isReviewRequired',
                isSkipped INT '$.isSkipped',
				batchId BIGINT '$.batchId',
				employeeTypeId SMALLINT '$.employeeTypeId',
				fedid VARCHAR(11) '$.onboardingEorEmployeeCorporationDto.fedid'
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
			fileType,
            pdfPageNumber
        )
        SELECT  fileType,
		pdfPageNumber
        FROM
            OPENJSON(@json2, '$.packageTrackingDetailsDto')
            WITH
            (   fileType NVARCHAR(50) '$.fileName',
                pdfPageNumber NVARCHAR(10) '$.documentPageNumbers'
            );


        SET @k = @k + 1;

    END;

	DROP TABLE IF EXISTS #tmp_fileLog
	  CREATE TABLE #tmp_fileLog
        (
            Source_Id BIGINT,
            Process_Type VARCHAR(500),
            SSN VARCHAR(12),
            last_NAME VARCHAR(50),
            First_Name VARCHAR(50),
			fileType VARCHAR(10)
        )
		DROP TABLE IF EXISTS #tmp_emp_list
		SELECT Id,
               ssn,
               employeeStatus,
               lastName,
               firstName,
               middleInitial,
               eorEmployeeId,
               isReviewRequired,
               isSkipped,
               fileType,
               isUpdate,
               batchId,
               PayrollInputId,
               Eor_id 
			   INTO #tmp_emp_list
			   FROM #emp_list



    IF (@P_Output_Id = 1 AND @P_Employee_Type = 0)
    BEGIN
	 
	 UPDATE t 
			 SET t.eorEmployeeId=emp.Eor_Employee_Id
	FROM #emp_list t
			 JOIN #payroll_list ON t.PayrollInputId = #payroll_list.Payroll_Input_Id
			 JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.SSN = t.SSN AND empm.Is_Deleted=0 AND empm.Last_Payroll_Input_Id=t.PayrollInputId
			  JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Master_Id = empm.Eor_Employee_Master_Id 
			  AND emp.Is_Deleted=0 AND emp.Employee_Type_Id=t.employeeTypeId
	 WHERE Payroll_Input_Type LIKE '%CREATE%'

	UPDATE t 
			 SET t.eorEmployeeId=emp.Eor_Employee_Id FROM #emp_list t
			 JOIN #payroll_list ON t.PayrollInputId = #payroll_list.Payroll_Input_Id
			 JOIN HIST.Eo_Eor_Employee_Master empm ON empm.SSN = t.SSN AND empm.Is_Deleted=0 AND empm.Last_Payroll_Input_Id=t.PayrollInputId
			  JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Master_Id = empm.Eor_Employee_Master_Id 
			  AND emp.Is_Deleted=0 AND emp.Employee_Type_Id=t.employeeTypeId
	 WHERE Payroll_Input_Type LIKE '%CREATE%' 


			UPDATE emplist
			SET emplist.isUpdate=1 
			 FROM #emp_list emplist
			JOIN CapsPay.Eo_Eor_Employee emp ON emplist.eorEmployeeId=emp.Eor_Employee_Id AND emp.Is_Deleted=0
			AND emp.Last_Payroll_Input_Id=emplist.PayrollInputId
			WHERE EXISTS (
			  SELECT 1 FROM   HIST.Eo_Eor_Employee hemp 
			   WHERE hemp.Eor_Employee_Id=emp.Eor_Employee_Id AND hemp.Is_Deleted=0 and hemp.Is_Direct_Deposit!=emp.Is_Direct_Deposit)

			UPDATE emplist
			SET emplist.isUpdate=1    FROM #emp_list emplist
			JOIN CapsPay.Eo_Eor_Employee emp ON emplist.eorEmployeeId=emp.Eor_Employee_Id AND emp.Is_Deleted=0
			WHERE EXISTS (
			  SELECT  1 FROM  HIST.Eo_Eor_Employee hemp 
			   WHERE hemp.Eor_Employee_Id= emp.Eor_Employee_Id 
			   AND hemp.Is_Deleted=0 
			    AND hemp.Last_Payroll_Input_Id IN (SELECT PayrollInputId FROM #emp_list WHERE fileType='I9' ) AND hemp.Is_Direct_Deposit!=emp.Is_Direct_Deposit)

			    UPDATE emplist
			SET emplist.isUpdate=1 
		 FROM #emp_list emplist
			JOIN CapsPay.Eo_Eor_Employee emp ON emplist.eorEmployeeId=emp.Eor_Employee_Id AND emp.Is_Deleted=0 
			JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id AND empm.Is_Deleted=0 
			AND empm.Last_Payroll_Input_Id=emplist.PayrollInputId
			WHERE  EXISTS (
			  SELECT 1 FROM  HIST.Eo_Eor_Employee_Master hempm 
			   WHERE hempm.Eor_Employee_Master_Id=empm.Eor_Employee_Master_Id AND hempm.Is_Deleted=0
			   AND Last_Payroll_Input_Id IN (SELECT PayrollInputId FROM #emp_list))

			    UPDATE emplist
			SET emplist.isUpdate=1 
		 FROM #emp_list emplist
			JOIN CapsPay.Eo_Eor_Employee emp ON emplist.eorEmployeeId=emp.Eor_Employee_Id AND emp.Is_Deleted=0 
			JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id AND empm.Is_Deleted=0 
			AND empm.Last_Payroll_Input_Id= emplist.PayrollInputId
			WHERE  EXISTS (
			  SELECT 1 FROM   CapsPay.Eo_Eor_Employee_Master hempm 
			   WHERE hempm.Eor_Employee_Master_Id=empm.Eor_Employee_Master_Id AND hempm.Is_Deleted=0
			   AND hempm.Last_Payroll_Input_Id IN (SELECT PayrollInputId FROM #emp_list))

			   UPDATE emplist
			SET emplist.isUpdate=1
			 FROM #emp_list emplist
			JOIN CapsPay.Eo_Eor_Employee_Address addr ON addr.Eor_Employee_Id = emplist.eorEmployeeId AND addr.Is_Deleted=0   AND addr.Is_Latest=1
			WHERE  EXISTS (
			  SELECT 1 FROM  HIST.Eo_Eor_Employee_Address haddr 
			   WHERE haddr.Eor_Employee_Id=emplist.eorEmployeeId AND haddr.Is_Deleted=0
			   AND Last_Payroll_Input_Id IN (SELECT PayrollInputId FROM #emp_list)) 

			    UPDATE emplist
			SET emplist.isUpdate=1
			 FROM #emp_list emplist
			JOIN CapsPay.Eo_Eor_Employee_Address addr ON addr.Eor_Employee_Id = emplist.eorEmployeeId AND addr.Is_Deleted=0  
			WHERE  EXISTS (
			  SELECT 1 FROM  CapsPay.Eo_Eor_Employee_Address haddr 
			   WHERE haddr.Eor_Employee_Id=emplist.eorEmployeeId AND haddr.Is_Deleted=0 AND haddr.Is_Latest=0
			   AND Last_Payroll_Input_Id IN (SELECT PayrollInputId FROM #emp_list))  

			   UPDATE emplist
			SET emplist.isUpdate=1 
			   FROM #emp_list emplist
			JOIN CapsPay.Eo_Eor_Employee emp ON emplist.eorEmployeeId=emp.Eor_Employee_Id AND emp.Is_Deleted=0 
			AND emp.Last_Payroll_Input_Id=emplist.PayrollInputId
			JOIN CapsPay.Eo_Eor_Employee_W4_Fed wfed ON wfed.Eor_Employee_Id = emp.Eor_Employee_Id
			 AND wfed.Is_Deleted=0 AND wfed.Last_Payroll_Input_Id IN (SELECT PayrollInputId FROM #emp_list)
			    
        SELECT DISTINCT
			   emp.ssn AS ssn,
               UPPER(emp.lastName) AS lastName,
               UPPER(emp.firstName) AS firstName,
               UPPER(emp.middleInitial) AS middleInitial,
               UPPER(CONCAT(
                               ISNULL(CONCAT(emp.lastName, ', '), ''),
                               ISNULL(emp.firstName, ''),
                               ISNULL(CONCAT(' ', emp.middleInitial), '')
                           )
                    ) AS Employee_Name,
					
               CASE WHEN emp.isUpdate=0 THEN 'N'
                   WHEN
                   (
                       (emp.isReviewRequired IS NULL
                       OR emp.isReviewRequired = 0) 
                   ) THEN
                       'N'
                   ELSE
                       'Y'
               END  AS needReview,
               emp.fileType,
			   CASE
			   WHEN emp.isUpdate=0 AND emp.eorEmployeeId IS NOT null THEN
			   'Y' 
			   ELSE 
               CASE
                   WHEN
                   (
                       emp.isSkipped IS NULL
                       OR emp.isSkipped = 0
                   ) THEN
                       'N'
                   ELSE
                       'Y'
               END  END AS isSkipped,
               CASE  WHEN emp.isSkipped=1 then
			  'N'
			   WHEN((Payroll_Input_Type='CREATE_I9_EMPLOYEE' OR Payroll_Input_Type='CREATE_W4_EMPLOYEE')AND emp.isUpdate=1) then
			   'Y' 
                   ELSE
                       'N'
               END   AS newEmployee,
			   CASE   WHEN emp.isSkipped=1 then
			  'N'
			   WHEN((Payroll_Input_Type='UPDATE_I9_EMPLOYEE' OR Payroll_Input_Type='UPDATE_W4_EMPLOYEE')AND emp.isUpdate=1) then
			   'Y' 
                   ELSE
                       'N'
               END  
			   AS updatedEmployee,
               pdf.pdfPageNumber AS pdfPageNumber
        FROM #emp_list emp
             JOIN #pdfPageNumber pdf
                ON pdf.Id = emp.Id 
			JOIN #tmp_emp_list t1 ON t1.PayrollInputId = emp.PayrollInputId
			JOIN #payroll_list t2 ON emp.PayrollInputId=t2.Payroll_Input_Id
        WHERE emp.fileType IN ('I9','W4')
		ORDER BY  
               UPPER(emp.lastName),
               UPPER(emp.firstName),
               UPPER(emp.middleInitial),
			   emp.ssn,
               UPPER(CONCAT(
                               ISNULL(CONCAT(emp.lastName, ', '), ''),
                               ISNULL(emp.firstName, ''),
                               ISNULL(CONCAT(' ', emp.middleInitial), '')
                           )
                    ) ,
					CASE WHEN emp.isUpdate=0 THEN 'N'
                   WHEN
                   (
                       emp.isReviewRequired IS NULL
                       OR emp.isReviewRequired = 0
                   ) THEN
                       'N'
                   ELSE
                       'Y'
               END ,emp.fileType,
			   CASE
			   WHEN emp.isUpdate=0 AND emp.eorEmployeeId IS NOT null THEN
			   'Y'  else
               CASE
                   WHEN
                   (
                       emp.isSkipped IS NULL
                       OR emp.isSkipped = 0
                   ) THEN
                       'N'
                   ELSE
                       'Y'
               END END ,
			  CASE WHEN emp.isSkipped=1 then
			  'N'
			  WHEN((Payroll_Input_Type='UPDATE_I9_EMPLOYEE' OR Payroll_Input_Type='UPDATE_W4_EMPLOYEE')AND emp.isUpdate=1) then
			   'Y' 
                   ELSE
                       'N'
               END ,pdf.pdfPageNumber;


    END;

    ELSE IF (@P_Output_Id = 2 AND @P_Employee_Type = 0)
    BEGIN
	UPDATE t 
			 SET t.eorEmployeeId=emp.Eor_Employee_Id
	FROM #emp_list t
			 JOIN #payroll_list ON t.PayrollInputId = #payroll_list.Payroll_Input_Id
			 JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.SSN = t.SSN AND empm.Is_Deleted=0 AND empm.Last_Payroll_Input_Id=t.PayrollInputId
			  JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Master_Id = empm.Eor_Employee_Master_Id 
			  AND emp.Is_Deleted=0 AND emp.Employee_Type_Id=t.employeeTypeId
	 WHERE Payroll_Input_Type LIKE '%CREATE%'

	UPDATE t 
			 SET t.eorEmployeeId=emp.Eor_Employee_Id FROM #emp_list t
			 JOIN #payroll_list ON t.PayrollInputId = #payroll_list.Payroll_Input_Id
			 JOIN HIST.Eo_Eor_Employee_Master empm ON empm.SSN = t.SSN AND empm.Is_Deleted=0 AND empm.Last_Payroll_Input_Id=t.PayrollInputId
			  JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Master_Id = empm.Eor_Employee_Master_Id 
			  AND emp.Is_Deleted=0 AND emp.Employee_Type_Id=t.employeeTypeId
	 WHERE Payroll_Input_Type LIKE '%CREATE%' 


			UPDATE emplist
			SET emplist.isUpdate=1 
			 FROM #emp_list emplist
			JOIN CapsPay.Eo_Eor_Employee emp ON emplist.eorEmployeeId=emp.Eor_Employee_Id AND emp.Is_Deleted=0
			AND emp.Last_Payroll_Input_Id=emplist.PayrollInputId
			WHERE EXISTS (
			  SELECT 1 FROM   HIST.Eo_Eor_Employee hemp 
			   WHERE hemp.Eor_Employee_Id=emp.Eor_Employee_Id AND hemp.Is_Deleted=0 and hemp.Is_Direct_Deposit!=emp.Is_Direct_Deposit)

			UPDATE emplist
			SET emplist.isUpdate=1  FROM #emp_list emplist
			JOIN CapsPay.Eo_Eor_Employee emp ON emplist.eorEmployeeId=emp.Eor_Employee_Id AND emp.Is_Deleted=0
			WHERE EXISTS (
			  SELECT  1 FROM  HIST.Eo_Eor_Employee hemp 
			   WHERE hemp.Eor_Employee_Id= emp.Eor_Employee_Id 
			   AND hemp.Is_Deleted=0 
			    AND hemp.Last_Payroll_Input_Id IN (SELECT PayrollInputId FROM #emp_list WHERE fileType='I9' ) AND hemp.Is_Direct_Deposit!=emp.Is_Direct_Deposit)

			    UPDATE emplist
			SET emplist.isUpdate=1 
		 FROM #emp_list emplist
			JOIN CapsPay.Eo_Eor_Employee emp ON emplist.eorEmployeeId=emp.Eor_Employee_Id AND emp.Is_Deleted=0 
			JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id AND empm.Is_Deleted=0 
			AND empm.Last_Payroll_Input_Id=emplist.PayrollInputId
			WHERE  EXISTS (
			  SELECT 1 FROM   HIST.Eo_Eor_Employee_Master hempm 
			   WHERE hempm.Eor_Employee_Master_Id=empm.Eor_Employee_Master_Id AND hempm.Is_Deleted=0
			   AND Last_Payroll_Input_Id IN (SELECT PayrollInputId FROM #emp_list))

			    UPDATE emplist
			SET emplist.isUpdate=1 
		 FROM #emp_list emplist
			JOIN CapsPay.Eo_Eor_Employee emp ON emplist.eorEmployeeId=emp.Eor_Employee_Id AND emp.Is_Deleted=0 
			JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id AND empm.Is_Deleted=0 
			AND empm.Last_Payroll_Input_Id= emplist.PayrollInputId
			WHERE  EXISTS (
			  SELECT 1 FROM   CapsPay.Eo_Eor_Employee_Master hempm 
			   WHERE hempm.Eor_Employee_Master_Id=empm.Eor_Employee_Master_Id AND hempm.Is_Deleted=0
			   AND hempm.Last_Payroll_Input_Id IN (SELECT PayrollInputId FROM #emp_list))
			  
			   UPDATE emplist
			SET emplist.isUpdate=1
			 FROM #emp_list emplist
			JOIN CapsPay.Eo_Eor_Employee_Address addr ON addr.Eor_Employee_Id = emplist.eorEmployeeId AND addr.Is_Deleted=0   AND addr.Is_Latest=1
			WHERE  EXISTS (
			  SELECT 1 FROM  HIST.Eo_Eor_Employee_Address haddr 
			   WHERE haddr.Eor_Employee_Id=emplist.eorEmployeeId AND haddr.Is_Deleted=0
			   AND Last_Payroll_Input_Id IN (SELECT PayrollInputId FROM #emp_list)) 

			    UPDATE emplist
			SET emplist.isUpdate=1
			 FROM #emp_list emplist
			JOIN CapsPay.Eo_Eor_Employee_Address addr ON addr.Eor_Employee_Id = emplist.eorEmployeeId AND addr.Is_Deleted=0  
			WHERE  EXISTS (
			  SELECT 1 FROM  CapsPay.Eo_Eor_Employee_Address haddr 
			   WHERE haddr.Eor_Employee_Id=emplist.eorEmployeeId AND haddr.Is_Deleted=0 AND haddr.Is_Latest=0
			   AND Last_Payroll_Input_Id IN (SELECT PayrollInputId FROM #emp_list))  

			   UPDATE emplist
			SET emplist.isUpdate=1 
			   FROM #emp_list emplist
			JOIN CapsPay.Eo_Eor_Employee emp ON emplist.eorEmployeeId=emp.Eor_Employee_Id AND emp.Is_Deleted=0 
			AND emp.Last_Payroll_Input_Id=emplist.PayrollInputId
			JOIN CapsPay.Eo_Eor_Employee_W4_Fed wfed ON wfed.Eor_Employee_Id = emp.Eor_Employee_Id
			 AND wfed.Is_Deleted=0 AND wfed.Last_Payroll_Input_Id IN (SELECT PayrollInputId FROM #emp_list)

		 DROP TABLE IF EXISTS #emp_full_list
        SELECT DISTINCT
			   emp.ssn AS ssn,
               UPPER(emp.lastName) AS lastName,
               UPPER(emp.firstName) AS firstName,
               UPPER(emp.middleInitial) AS middleInitial,
               UPPER(CONCAT(
                               ISNULL(CONCAT(emp.lastName, ', '), ''),
                               ISNULL(emp.firstName, ''),
                               ISNULL(CONCAT(' ', emp.middleInitial), '')
                           )
                    ) AS Employee_Name,
					
               CASE WHEN emp.isUpdate=0 THEN 'N'
                   WHEN
                   (
                       (emp.isReviewRequired IS NULL
                       OR emp.isReviewRequired = 0) 
                   ) THEN
                       'N'
                   ELSE
                       'Y'
               END  AS needReview,
               emp.fileType,
			   CASE
			   WHEN emp.isUpdate=0 AND emp.eorEmployeeId IS NOT null THEN
			   'Y' 
			   ELSE 
               CASE
                   WHEN
                   (
                       emp.isSkipped IS NULL
                       OR emp.isSkipped = 0
                   ) THEN
                       'N'
                   ELSE
                       'Y'
               END  END AS isSkipped,
               CASE  WHEN emp.isSkipped=1 then
			  'N'
			   WHEN((Payroll_Input_Type='CREATE_I9_EMPLOYEE' OR Payroll_Input_Type='CREATE_W4_EMPLOYEE')AND emp.isUpdate=1) then
			   'Y' 
                   ELSE
                       'N'
               END   AS newEmployee,
			   CASE   WHEN emp.isSkipped=1 then
			  'N'
			   WHEN((Payroll_Input_Type='UPDATE_I9_EMPLOYEE' OR Payroll_Input_Type='UPDATE_W4_EMPLOYEE')AND emp.isUpdate=1) then
			   'Y' 
                   ELSE
                       'N'
               END  
			   AS updatedEmployee,
               pdf.pdfPageNumber AS pdfPageNumber
			   INTO #emp_full_list
        FROM #emp_list emp
             JOIN #pdfPageNumber pdf
                ON pdf.Id = emp.Id 
			JOIN #tmp_emp_list t1 ON t1.PayrollInputId = emp.PayrollInputId
			JOIN #payroll_list t2 ON emp.PayrollInputId=t2.Payroll_Input_Id
        WHERE emp.fileType IN ('I9','W4')
		ORDER BY  
               UPPER(emp.lastName),
               UPPER(emp.firstName),
               UPPER(emp.middleInitial),
			   emp.ssn,
               UPPER(CONCAT(
                               ISNULL(CONCAT(emp.lastName, ', '), ''),
                               ISNULL(emp.firstName, ''),
                               ISNULL(CONCAT(' ', emp.middleInitial), '')
                           )
                    ) ,
					CASE WHEN emp.isUpdate=0 THEN 'N'
                   WHEN
                   (
                       emp.isReviewRequired IS NULL
                       OR emp.isReviewRequired = 0
                   ) THEN
                       'N'
                   ELSE
                       'Y'
               END ,emp.fileType,
			   CASE
			   WHEN emp.isUpdate=0 AND emp.eorEmployeeId IS NOT null THEN
			   'Y'  else
               CASE
                   WHEN
                   (
                       emp.isSkipped IS NULL
                       OR emp.isSkipped = 0
                   ) THEN
                       'N'
                   ELSE
                       'Y'
               END END ,
			  CASE WHEN emp.isSkipped=1 then
			  'N'
			  WHEN((Payroll_Input_Type='UPDATE_I9_EMPLOYEE' OR Payroll_Input_Type='UPDATE_W4_EMPLOYEE')AND emp.isUpdate=1) then
			   'Y' 
                   ELSE
                       'N'
               END ,pdf.pdfPageNumber;

        DECLARE @totalOnboardedEmployees INT;
        DECLARE @newEmployee INT;
        DECLARE @updatedEmployee INT;

        SELECT @newEmployee = COUNT(DISTINCT ssn)
       FROM #emp_full_list
        WHERE  newEmployee = 'Y'
		AND fileType IN ('I9','W4');
		
        SELECT @updatedEmployee = COUNT(*)
        FROM
        (
             SELECT DISTINCT
                   emp.lastName,
                   emp.firstName,
                   emp.ssn
            FROM #emp_full_list emp
            WHERE  emp.updatedEmployee = 'Y'
			AND emp.fileType IN ('I9','W4')
        ) a;
		DROP TABLE IF EXISTS #totalOnboardedEmployees
		SELECT DISTINCT ssn, lastName,firstName
		INTO #totalOnboardedEmployees
        FROM #emp_full_list
		WHERE fileType IN ('I9','W4');

		SELECT @totalOnboardedEmployees = COUNT(*)
        FROM #totalOnboardedEmployees

        SELECT DISTINCT @totalOnboardedEmployees AS totalOnboardedEmployees,
               ISNULL(@newEmployee,0) AS newEmployee,
               ISNULL(@updatedEmployee,0) AS updatedEmployee
			   FROM #emp_list
			   WHERE fileType IN ('I9','W4')
    END;
    ELSE IF (@P_Output_Id = 1 AND @P_Employee_Type = 1)
    BEGIN
	DROP TABLE IF EXISTS #tmp_DD
	
			  DECLARE @count3 INT =
            (
                SELECT COUNT(1)FROM #payroll_list
            );

			  DECLARE @m INT = 1;
    WHILE (@m <= @count3)
    BEGIN

	 DECLARE @json3 VARCHAR(MAX) ;
		DECLARE @PayrollInputIdDD BIGINT;
                
         SELECT @json3=Payroll_Input, @PayrollInputIdDD=Payroll_Input_Id 
		 FROM #payroll_list WHERE Id = @m

        INSERT INTO #pdfPageNumberForDD
        (	
			DDSSN,
			ddpagetype,
            ddpdfPageNumber,
			PayrollInputId
        )
        SELECT  DDSSN,
		'DD' AS ddpagetype,
		ddpdfPageNumber,
		@PayrollInputIddd
        FROM

            OPENJSON(@json3, '$.ddFormDto')
			with
			(
			DDSSN VARCHAR(20) '$.ssn',
			dddirectDeposits  NVARCHAR(max) '$.directDeposits' as JSON
			)
			CROSS APPLY
			OPENJSON(dddirectDeposits)
			WITH
			(
			ddpdfPageNumber NVARCHAR(10) '$.documentPageNumbers'
			);


        SET @m = @m + 1;

    END; 
	
	UPDATE t 
			 SET t.eorEmployeeId=emp.Eor_Employee_Id
			 FROM #emp_list t
			 INNER JOIN CapsPay.Eo_Eor_Employee_Master empm ON RIGHT(empm.SSN,4) = RIGHT(t.SSN,4) 
			 AND empm.Last_Name=t.lastName AND empm.First_Name=t.firstName AND empm.Is_Deleted=0  
			  JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Master_Id = empm.Eor_Employee_Master_Id 
			 AND ((t.employeeTypeId=2 AND ISNULL(emp.Employee_Type_Id, 0)=2)  OR (ISNULL(emp.Employee_Type_Id, 0) != 2 AND t.employeeTypeId!=2))
			  AND emp.Is_Deleted=0 ;

			  UPDATE t 
			 SET t.eorEmployeeId=emp.Eor_Employee_Id
			 FROM #emp_list t
			 INNER JOIN CapsPay.Eo_Eor_Employee_Master empm  
			 ON empm.Last_Name=t.lastName AND empm.First_Name=t.firstName AND empm.Is_Deleted=0  
			 INNER JOIN CapsPay.Eo_Eor_Loan_Out_Corp corp ON corp.Fed_Id=t.fedid
			  JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Loan_Out_Corp_Id = corp.Eor_Loan_Out_Corp_Id
			 AND (t.employeeTypeId=2 AND ISNULL(emp.Employee_Type_Id, 0)=2)  
			  AND emp.Is_Deleted=0 AND t.ssn='';
			 
			UPDATE emplist
			SET emplist.isUpdate=1 
			FROM #emp_list emplist
			JOIN CapsPay.Eo_Eor_Employee emp ON emplist.eorEmployeeId=emp.Eor_Employee_Id AND emp.Is_Deleted=0 
			--AND emp.Last_Payroll_Input_Id=emplist.PayrollInputId
			AND emp.Last_Payroll_Input_Id IN (SELECT PayrollInputId FROM #emp_list )
			WHERE EXISTS (
			  SELECT 1 FROM   HIST.Eo_Eor_Employee hemp 
			   WHERE hemp.Eor_Employee_Id=emp.Eor_Employee_Id AND hemp.Is_Deleted=0 and hemp.Is_Direct_Deposit!=emp.Is_Direct_Deposit);

			    UPDATE emplist
			SET emplist.isUpdate=1
			  FROM #emp_list emplist
			JOIN CapsPay.Eo_Eor_Employee emp ON emplist.eorEmployeeId=emp.Eor_Employee_Id AND emp.Is_Deleted=0
			JOIN CapsPay.Eo_Eor_Employee_Payment paym ON paym.Eor_Employee_Id = emp.Eor_Employee_Id AND paym.Is_Deleted=0 AND emplist.fileType='DD'
			WHERE    EXISTS (
			  SELECT 1 FROM   CapsPay.Eo_Eor_Employee_Payment hemp 
			   WHERE hemp.Eor_Employee_Id=emplist.eorEmployeeId AND hemp.Is_Deleted=0 AND 
			   hemp.Last_Payroll_Input_Id=(SELECT PayrollInputId FROM #emp_list WHERE fileType='DD' AND eorEmployeeId=hemp.Eor_Employee_Id ) )

			   UPDATE emplist
			SET emplist.isUpdate=1 
			 FROM #emp_list emplist
			JOIN CapsPay.Eo_Eor_Employee emp ON emplist.eorEmployeeId=emp.Eor_Employee_Id AND emp.Is_Deleted=0 
			JOIN CapsPay.Eo_Eor_Employee_Payment paym ON paym.Eor_Employee_Id = emp.Eor_Employee_Id AND paym.Is_Deleted=0 
			WHERE  EXISTS (
			  SELECT 1 FROM   HIST.Eo_Eor_Employee_Payment hemp 
			   WHERE hemp.Eor_Employee_Id=emp.Eor_Employee_Id AND hemp.Is_Deleted=0 )
			  
			   
        SELECT DISTINCT emp.PayrollInputId,emp.eorEmployeeId,emp.isUpdate,
			   emp.ssn  AS ssn,
               emp.lastName,
               emp.firstName,
               emp.middleInitial,
               CONCAT(ISNULL(CONCAT(emp.lastName, ' '), ''), ISNULL(emp.firstName, ''), ISNULL(CONCAT(' ', emp.middleInitial), '')) AS Employee_Name,
               CASE
			   WHEN emp.isUpdate=0 THEN
			   'N'
                   WHEN
                   (
                       (isReviewRequired IS NULL
                       OR isReviewRequired = 0) 
                   ) THEN
                       'N'
                   ELSE
                       'Y'
               END AS needReview,
               'DD Form' AS fileType,
               CASE
			   WHEN emp.isUpdate=0 THEN
               'Y'
			   WHEN (LEN(emp.ssn)=4 OR emp.fedid IS NOT NULL) AND emp.isUpdate=1 THEN
            'N'
			   ELSE 
                  case WHEN
                   (
                       (emp.isSkipped IS NULL
                       OR  emp.isSkipped = 0) 
                   ) THEN
                       'N'
                   ELSE
                       'Y'
               END END AS isSkipped,
                
				CASE 
				WHEN emp.isUpdate=0 THEN
                'N'
				WHEN (LEN(emp.ssn)=4 OR emp.fedid IS NOT NULL) AND emp.isUpdate=1 THEN
                'Y' 
				else
                  CASE   WHEN (eorEmployeeId IS NOT NULL AND emp.isskipped = 0)  
							THEN
                       'Y'
                   ELSE
                       'N'
					   END END  AS updatedEmployee, 
               pdf.ddpdfPageNumber AS pdfPageNumber
    FROM #emp_list emp
            JOIN #pdfPageNumberForDD pdf
				ON emp.ssn=pdf.ddssn
					AND  emp.fileType=pdf.ddpagetype
					AND pdf.PayrollInputId = emp.PayrollInputId
        WHERE emp.fileType = 'DD'  
		ORDER BY ddpdfPageNumber,
		emp.lastName,
               emp.firstName,
               emp.middleInitial,
			   emp.ssn,
               CONCAT(ISNULL(CONCAT(emp.lastName, ' '), ''), ISNULL(emp.firstName, ''), ISNULL(CONCAT(' ', emp.middleInitial), '')),
               CASE
			   WHEN emp.isUpdate=0 THEN
			   'N'
                   WHEN
                   (
                       (isReviewRequired IS NULL
                       OR isReviewRequired = 0)
                   ) THEN
                       'N'
                   ELSE
                       'Y'
               END,
               CASE
			   WHEN emp.isUpdate=0 THEN
               'Y'
			   WHEN (LEN(emp.ssn)=4 OR emp.fedid IS NOT NULL) AND emp.isUpdate=1 THEN
              'N'
			   ELSE 
                  CASE
                   WHEN
                   (
                       (emp.isSkipped IS NULL
                       OR  emp.isSkipped = 0) 
                   ) THEN
                       'N'
                   ELSE
                       'Y'
               END
			   END,
                CASE WHEN emp.isUpdate=0 THEN
                'N'
				WHEN (LEN(emp.ssn)=4 OR emp.fedid IS NOT NULL) AND emp.isUpdate=1 THEN
                'Y'
				else
                   CASE WHEN (eorEmployeeId IS NOT NULL AND emp.isskipped = 0)  
							THEN
                       'Y'
                   ELSE
                       'N'
					   END END;


    END;
    IF (@P_Output_Id = 2 AND @P_Employee_Type = 1)
    BEGIN

        DECLARE @DDsuccessfully_ingested INT;
        DECLARE @totalcount INT;
        DECLARE @DDskipped INT;
        DECLARE @DDreviewRequired INT;
		UPDATE t 
			 SET t.eorEmployeeId=emp.Eor_Employee_Id
			 FROM #emp_list t
			 INNER JOIN CapsPay.Eo_Eor_Employee_Master empm ON RIGHT(empm.SSN,4) = RIGHT(t.SSN,4) 
			 AND empm.Last_Name=t.lastName AND empm.First_Name=t.firstName AND empm.Is_Deleted=0  
			  JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Master_Id = empm.Eor_Employee_Master_Id 
			 AND ((t.employeeTypeId=2 AND ISNULL(emp.Employee_Type_Id, 0)=2)  OR (ISNULL(emp.Employee_Type_Id, 0) != 2 AND t.employeeTypeId!=2))
			  AND emp.Is_Deleted=0 ;

			  UPDATE t 
			 SET t.eorEmployeeId=emp.Eor_Employee_Id
			 FROM #emp_list t
			 INNER JOIN CapsPay.Eo_Eor_Employee_Master empm  
			 ON empm.Last_Name=t.lastName AND empm.First_Name=t.firstName AND empm.Is_Deleted=0  
			 INNER JOIN CapsPay.Eo_Eor_Loan_Out_Corp corp ON corp.Fed_Id=t.fedid
			  JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Loan_Out_Corp_Id = corp.Eor_Loan_Out_Corp_Id
			 AND (t.employeeTypeId=2 AND ISNULL(emp.Employee_Type_Id, 0)=2)  
			  AND emp.Is_Deleted=0 AND t.ssn='';

			UPDATE emplist
			SET emplist.isUpdate=1 
			FROM #emp_list emplist
			JOIN CapsPay.Eo_Eor_Employee emp ON emplist.eorEmployeeId=emp.Eor_Employee_Id AND emp.Is_Deleted=0 
			--AND emp.Last_Payroll_Input_Id=emplist.PayrollInputId
			AND emp.Last_Payroll_Input_Id IN (SELECT PayrollInputId FROM #emp_list )
			WHERE EXISTS (
			  SELECT 1 FROM   HIST.Eo_Eor_Employee hemp 
			   WHERE hemp.Eor_Employee_Id=emp.Eor_Employee_Id AND hemp.Is_Deleted=0 and hemp.Is_Direct_Deposit!=emp.Is_Direct_Deposit);

			    UPDATE emplist
			SET emplist.isUpdate=1
			  FROM #emp_list emplist
			JOIN CapsPay.Eo_Eor_Employee emp ON emplist.eorEmployeeId=emp.Eor_Employee_Id AND emp.Is_Deleted=0
			JOIN CapsPay.Eo_Eor_Employee_Payment paym ON paym.Eor_Employee_Id = emp.Eor_Employee_Id AND paym.Is_Deleted=0 AND emplist.fileType='DD'
			WHERE    EXISTS (
			  SELECT 1 FROM   CapsPay.Eo_Eor_Employee_Payment hemp 
			   WHERE hemp.Eor_Employee_Id=emplist.eorEmployeeId AND hemp.Is_Deleted=0 AND 
			   hemp.Last_Payroll_Input_Id=(SELECT PayrollInputId FROM #emp_list WHERE fileType='DD' AND eorEmployeeId=hemp.Eor_Employee_Id ) )

			   UPDATE emplist
			SET emplist.isUpdate=1 
			 FROM #emp_list emplist
			JOIN CapsPay.Eo_Eor_Employee emp ON emplist.eorEmployeeId=emp.Eor_Employee_Id AND emp.Is_Deleted=0 
			JOIN CapsPay.Eo_Eor_Employee_Payment paym ON paym.Eor_Employee_Id = emp.Eor_Employee_Id AND paym.Is_Deleted=0 
			WHERE  EXISTS (
			  SELECT 1 FROM   HIST.Eo_Eor_Employee_Payment hemp 
			   WHERE hemp.Eor_Employee_Id=emp.Eor_Employee_Id AND hemp.Is_Deleted=0 )
			   
	   DROP TABLE IF EXISTS #tmp_total;
	   SELECT DISTINCT
	          IIF(ssn='',fedid,ssn) AS ssn
	   INTO #tmp_total
	   FROM #emp_list
	   WHERE fileType='DD'
			 
	  
	   SELECT @DDsuccessfully_ingested = COUNT(emp.isReviewRequired)
	   FROM #emp_list emp
	       --JOIN #tmp_isreview treview
	       --    ON SUBSTRING(emp.ssn, 6, 4) = treview.ssN
	   WHERE emp.isReviewRequired = 0
	   AND fileType IN ('DD') AND emp.isUpdate=1;
		 
		 
        SELECT @totalcount =COUNT(DISTINCT ssn)
        FROM #tmp_total

        SELECT @DDskipped = COUNT(DISTINCT ssn)
         FROM #emp_list
        WHERE isUpdate=0
		AND fileType='DD';


        SELECT @DDreviewRequired = COUNT(DISTINCT ssn)
        FROM #emp_list
        WHERE isReviewRequired = 1 AND isUpdate=1
		AND fileType='DD';

        SELECT DISTINCT @totalcount AS Total_Employees,
               @DDsuccessfully_ingested AS successfully_ingested,
               @DDskipped AS skipped_Employees,
               @DDreviewRequired AS reviewRequired
			   FROM #emp_list
			   WHERE fileType ='DD';

    END;
	IF (@P_Output_Id = 1 AND @P_Employee_Type = 2)
    BEGIN

	 UPDATE t 
			 SET t.eorEmployeeId=emp.Eor_Employee_Id ,t.isnewemp=1
	 FROM #emp_list t
	JOIN #payroll_list plist ON plist.Payroll_Input_Id = t.PayrollInputId
	JOIN CapsPay.Eo_Eor_Employee_Master  empm ON RIGHT(empm.SSN,4) = RIGHT(t.ssn,4) AND empm.Is_Deleted=0  AND empm.Last_Name=t.lastName AND empm.First_Name=t.firstName
	JOIN  CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Master_Id = empm.Eor_Employee_Master_Id AND emp.Is_Deleted=0 AND emp.Eor_Id = t.Eor_id
	JOIN CapsPay.Eo_Eor_Loan_Out_Corp corp ON corp.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id AND corp.Is_Deleted=0
	AND corp.Eor_Id = emp.Eor_Id
	 WHERE Payroll_Input_Type LIKE '%CREATE_W9%'
	 
	 
			 	UPDATE emplist
			  SET emplist.isUpdate=1
		 FROM #emp_list emplist
		JOIN CapsPay.Eo_Eor_Employee emp ON emplist.eorEmployeeId=emp.Eor_Employee_Id AND emp.Is_Deleted=0 
			   JOIN CapsPay.Eo_Eor_Loan_Out_Corp corp 
			   ON  corp.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id AND  corp.Last_Payroll_Input_Id = emplist.PayrollInputId AND corp.Is_Deleted=0 
			   WHERE EXISTS
			   (SELECT 1 FROM  HIST.Eo_Eor_Loan_Out_Corp ccorp 
			   WHERE ccorp.Eor_Loan_Out_Corp_Id = corp.Eor_Loan_Out_Corp_Id AND ccorp.Is_Deleted=0
			   );

			   UPDATE emplist
			  SET emplist.isUpdate=1
			  FROM #emp_list emplist
			  JOIN CapsPay.Eo_Eor_Employee emp ON emplist.eorEmployeeId=emp.Eor_Employee_Id AND emp.Is_Deleted=0 
			  JOIN  HIST.Eo_Eor_Loan_Out_Corp corp ON corp.Last_Payroll_Input_Id = emplist.PayrollInputId AND corp.Is_Deleted=0
			   WHERE EXISTS
			   (
			   SELECT 1 FROM CapsPay.Eo_Eor_Loan_Out_Corp ccorp 
			   WHERE ccorp.Eor_Loan_Out_Corp_Id = corp.Eor_Loan_Out_Corp_Id AND ccorp.Is_Deleted=0
			   );

			   UPDATE emplist
			  SET emplist.isUpdate=1
		 FROM #emp_list emplist
		JOIN CapsPay.Eo_Eor_Employee emp ON emplist.eorEmployeeId=emp.Eor_Employee_Id AND emp.Is_Deleted=0 
			   JOIN CapsPay.Eo_Eor_Loan_Out_Corp corp 
			   ON  corp.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id AND  corp.Last_Payroll_Input_Id = emplist.PayrollInputId AND corp.Is_Deleted=0 
			
	SELECT DISTINCT
			   emp.ssn AS ssn,
               UPPER(emp.lastName) AS lastName,
               UPPER(emp.firstName) AS firstName,
               UPPER(emp.middleInitial) AS middleInitial,
               UPPER(CONCAT(
                               ISNULL(CONCAT(emp.lastName, ', '), ''),
                               ISNULL(emp.firstName, ''),
                               ISNULL(CONCAT(' ', emp.middleInitial), '')
                           )
                    ) AS Employee_Name,
               CASE
			   WHEN emp.isUpdate=0 THEN
			   'N' 
               ELSE CASE
                   WHEN
                   (
                       emp.isReviewRequired IS NULL
                       OR emp.isReviewRequired = 0
                   ) THEN
                       'N'
                   ELSE
                       'Y'
               END END AS needReview,
               emp.fileType,
               CASE
			   WHEN emp.isUpdate=0 THEN
			   'Y' 
               ELSE CASE
                   WHEN
                   (
                       emp.isSkipped IS NULL
                       OR emp.isSkipped = 0
                   ) THEN
                       'N'
                   ELSE
                       'Y'
               END END AS isSkipped,
               CASE
			   WHEN isnewemp=1 THEN 'Y'
                   ELSE
                       'N'
               END  AS newEmployee,
               CASE WHEN emp.isnewemp=0 AND emp.isUpdate=1
							THEN
                       'Y'
                   ELSE
                       'N'
               END  AS updatedEmployee,
               pdf.pdfPageNumber AS pdfPageNumber
        FROM #emp_list emp
            JOIN #pdfPageNumber pdf
                ON pdf.Id = emp.Id
			JOIN #tmp_emp_list t1 ON t1.PayrollInputId = emp.PayrollInputId
        WHERE emp.fileType = 'W9'
		ORDER BY 
               UPPER(emp.lastName) ,
               UPPER(emp.firstName),
               UPPER(emp.middleInitial),
			   emp.ssn ,
               UPPER(CONCAT(
                               ISNULL(CONCAT(emp.lastName, ', '), ''),
                               ISNULL(emp.firstName, ''),
                               ISNULL(CONCAT(' ', emp.middleInitial), '')
                           )
                    ) ,
               CASE
			   WHEN emp.isUpdate=0 THEN
			   'N'
			   ELSE CASE
                   WHEN
                   (
                       emp.isReviewRequired IS NULL
                       OR emp.isReviewRequired = 0
                   ) THEN
                       'N'
                   ELSE
                       'Y'
               END END ,
               emp.fileType,
               CASE
			   WHEN emp.isUpdate=0 THEN
			   'Y' 
               ELSE CASE
                   WHEN
                   (
                       emp.isSkipped IS NULL
                       OR emp.isSkipped = 0
                   ) THEN
                       'N'
                   ELSE
                       'Y'
               END END ,
               CASE
			   WHEN isnewemp=1 THEN 'Y'
                   ELSE
                       'N'
               END  ,
               CASE WHEN emp.isnewemp=0 AND emp.isUpdate=1
							THEN
                       'Y'
                   ELSE
                       'N'
               END  ,
               pdf.pdfPageNumber ;
	END;
	IF (@P_Output_Id = 2 AND @P_Employee_Type = 2)
    BEGIN
	DECLARE @totalw9Employees INT;
        DECLARE @w9newEmployee INT;
        DECLARE @w9updatedEmployee INT;
		DECLARE @w9isskipped INT;

	
		 UPDATE t 
			 SET t.eorEmployeeId=emp.Eor_Employee_Id, t.isnewemp=1
	  FROM #emp_list t
	JOIN #payroll_list plist ON plist.Payroll_Input_Id = t.PayrollInputId
	JOIN CapsPay.Eo_Eor_Employee_Master  empm ON RIGHT(empm.ssn, 4)=RIGHT(t.Ssn, 4) AND empm.Is_Deleted=0  AND empm.Last_Name=t.lastName AND empm.First_Name=t.firstName
	JOIN  CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Master_Id = empm.Eor_Employee_Master_Id AND emp.Is_Deleted=0 AND emp.Eor_Id = t.Eor_id
	JOIN CapsPay.Eo_Eor_Loan_Out_Corp corp ON corp.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id AND corp.Is_Deleted=0
	AND corp.Eor_Id = emp.Eor_Id
	 WHERE Payroll_Input_Type LIKE '%CREATE_W9%'
	 
			 	UPDATE emplist
			  SET emplist.isUpdate=1
		 FROM #emp_list emplist
		JOIN CapsPay.Eo_Eor_Employee emp ON emplist.eorEmployeeId=emp.Eor_Employee_Id AND emp.Is_Deleted=0 
			   JOIN CapsPay.Eo_Eor_Loan_Out_Corp corp 
			   ON  corp.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id AND  corp.Last_Payroll_Input_Id = emplist.PayrollInputId AND corp.Is_Deleted=0 
			   WHERE EXISTS
			   (SELECT 1 FROM  HIST.Eo_Eor_Loan_Out_Corp ccorp 
			   WHERE ccorp.Eor_Loan_Out_Corp_Id = corp.Eor_Loan_Out_Corp_Id AND ccorp.Is_Deleted=0
			   );

			   UPDATE emplist
			  SET emplist.isUpdate=1
			  FROM #emp_list emplist
			  JOIN CapsPay.Eo_Eor_Employee emp ON emplist.eorEmployeeId=emp.Eor_Employee_Id AND emp.Is_Deleted=0 
			   JOIN  HIST.Eo_Eor_Loan_Out_Corp corp ON corp.Last_Payroll_Input_Id = emplist.PayrollInputId AND corp.Is_Deleted=0
			   WHERE EXISTS
			   (
			   SELECT 1 FROM CapsPay.Eo_Eor_Loan_Out_Corp ccorp 
			   WHERE ccorp.Eor_Loan_Out_Corp_Id = corp.Eor_Loan_Out_Corp_Id AND ccorp.Is_Deleted=0
			   );

			   UPDATE emplist
			  SET emplist.isUpdate=1
		 FROM #emp_list emplist
		JOIN CapsPay.Eo_Eor_Employee emp ON emplist.eorEmployeeId=emp.Eor_Employee_Id AND emp.Is_Deleted=0 
			   JOIN CapsPay.Eo_Eor_Loan_Out_Corp corp 
			   ON  corp.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id AND  corp.Last_Payroll_Input_Id = emplist.PayrollInputId AND corp.Is_Deleted=0 

			   DROP TABLE IF EXISTS #emp_create_list
			   SELECT DISTINCT
			   emp.ssn AS ssn,
               UPPER(emp.lastName) AS lastName,
               UPPER(emp.firstName) AS firstName,
               UPPER(emp.middleInitial) AS middleInitial,
               UPPER(CONCAT(
                               ISNULL(CONCAT(emp.lastName, ', '), ''),
                               ISNULL(emp.firstName, ''),
                               ISNULL(CONCAT(' ', emp.middleInitial), '')
                           )
                    ) AS Employee_Name,
               CASE
			   WHEN emp.isUpdate=0 THEN
			   'N' 
               ELSE CASE
                   WHEN
                   (
                       emp.isReviewRequired IS NULL
                       OR emp.isReviewRequired = 0
                   ) THEN
                       'N'
                   ELSE
                       'Y'
               END END AS needReview,
               emp.fileType,
               CASE
			   WHEN emp.isUpdate=0 THEN
			   'Y' 
               ELSE CASE
                   WHEN
                   (
                       emp.isSkipped IS NULL
                       OR emp.isSkipped = 0
                   ) THEN
                       'N'
                   ELSE
                       'Y'
               END END AS isSkipped,
               CASE
			   WHEN isnewemp=1 THEN 'Y'
                   ELSE
                       'N'
               END  AS newEmployee,
               CASE WHEN emp.isnewemp=0 AND emp.isUpdate=1
							THEN
                       'Y'
                   ELSE
                       'N'
               END  AS updatedEmployee,
               pdf.pdfPageNumber AS pdfPageNumber
			   INTO #emp_create_list
        FROM #emp_list emp
            JOIN #pdfPageNumber pdf
                ON pdf.Id = emp.Id
			JOIN #tmp_emp_list t1 ON t1.PayrollInputId = emp.PayrollInputId
        WHERE emp.fileType = 'W9'
		ORDER BY 
               UPPER(emp.lastName) ,
               UPPER(emp.firstName),
               UPPER(emp.middleInitial),
			   emp.ssn ,
               UPPER(CONCAT(
                               ISNULL(CONCAT(emp.lastName, ', '), ''),
                               ISNULL(emp.firstName, ''),
                               ISNULL(CONCAT(' ', emp.middleInitial), '')
                           )
                    ) ,
               CASE
			   WHEN emp.isUpdate=0 THEN
			   'N'
			   ELSE CASE
                   WHEN
                   (
                       emp.isReviewRequired IS NULL
                       OR emp.isReviewRequired = 0
                   ) THEN
                       'N'
                   ELSE
                       'Y'
               END END ,
               emp.fileType,
               CASE
			   WHEN emp.isUpdate=0 THEN
			   'Y' 
               ELSE CASE
                   WHEN
                   (
                       emp.isSkipped IS NULL
                       OR emp.isSkipped = 0
                   ) THEN
                       'N'
                   ELSE
                       'Y'
               END END ,
               CASE
			   WHEN isnewemp=1 THEN 'Y'
                   ELSE
                       'N'
               END  ,
               CASE WHEN emp.isnewemp=0 AND emp.isUpdate=1
							THEN
                       'Y'
                   ELSE
                       'N'
               END  ,
               pdf.pdfPageNumber ;

			
		DROP TABLE IF EXISTS #totalw9Employees;
	    SELECT DISTINCT ssn,lastName,firstName
		INTO #totalw9Employees
        FROM #emp_create_list
		WHERE fileType IN ('W9');

        SELECT @totalw9Employees = COUNT(*)
        FROM #totalw9Employees;

        SELECT  @w9newEmployee = COUNT(DISTINCT ssn)
		FROM #emp_create_list
        WHERE newEmployee = 'Y'
		AND fileType IN ('W9');

		SELECT @w9isskipped = COUNT(DISTINCT ssn)
        FROM #emp_create_list
        WHERE isSkipped = 'Y'
		AND fileType IN ('W9');

        SELECT @w9updatedEmployee = COUNT(*)
        FROM
        (
             SELECT DISTINCT
                   emp.lastName,
                   emp.firstName,
                   emp.ssn
      FROM #emp_create_list emp
        WHERE emp.updatedEmployee = 'Y'
			AND emp.fileType IN ('W9')
        ) a;
        SELECT DISTINCT @totalw9Employees AS totalOnboardedEmployees,
               @w9newEmployee AS newEmployee,
               @w9updatedEmployee AS updatedEmployee,
			   @w9isskipped AS Skipped
			   FROM #emp_list
			   WHERE fileType IN ('W9')
		END;

 --   DROP TABLE IF EXISTS #payroll_list;
 --   DROP TABLE IF EXISTS #emp_list;
 --   DROP TABLE IF EXISTS #pdfPageNumber;
	--DROP TABLE IF EXISTS #pdfPageNumberForDD;
	--DROP TABLE IF EXISTS #totalw9Employees;
	--DROP TABLE IF EXISTS #totalOnboardedEmployees
	
END;
PRINT N'Altering [CapsPay].[rp_onboarding_employee_modified_master_data]'
GO
ALTER  PROCEDURE [CapsPay].[rp_onboarding_employee_modified_master_data] 
   @P_Batch_Id INT ,
   @P_OutPut INT --1-Direct Depostit Employees,2 -Onboarding Employess,3 -W9 Employee
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	IF (@P_OutPut=1)
	Begin
	DROP TABLE IF EXISTS #tmp_DD
	SELECT DISTINCT
			   pb.Batch_Id,
               NULL AS Eor_Employee_id,
               cpinp.Payroll_Input_Id,
			   jsonarray.ddSSN AS ssn,
			   jsonarray.ddemployeeTypeId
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
                ddSSN VARCHAR(10) '$.ddFormDto.ssn',
				ddemployeeTypeId SMALLINT '$.ddFormDto.employeeTypeId'
            ) AS jsonarray
        WHERE pb.Is_Deleted = 0
			  AND cpinp.Payroll_Input_Type ='DD_BY_FORM'
              AND pb.Batch_Id = @P_Batch_Id
					
			 
             UPDATE t 
			 SET t.Eor_employee_id=emp.Eor_Employee_Id
		 FROM #tmp_DD t
			 JOIN CapsPay.Eo_Eor_Employee_Master empm 
					ON empm.SSN = t.SSN 
						AND empm.Is_Deleted=0
			 JOIN CapsPay.Eo_Eor_Employee emp 
					ON emp.Eor_Employee_Master_Id = empm.Eor_Employee_Master_Id 
			  AND emp.Is_Deleted=0
			  AND emp.Employee_Type_Id=t.ddemployeeTypeId

			  DROP TABLE IF EXISTS #effectivedate_DDfrom

			  CREATE TABLE #effectivedate_DDfrom
			  (Eor_Employee_Id INT,
			   SSN VARCHAR(20),
			   Last_Name VARCHAR(55),
			   First_Name VARCHAR(55),
               Updated_On DATETIME)
	  
	  INSERT INTO #effectivedate_DDfrom
       SELECT DISTINCT
               emppay.Eor_Employee_Id,
			   mas.SSN,
			   mas.Last_Name,
			   mas.First_Name,
               emppay.Updated_On AS Updated_On
       FROM #tmp_DD t
              JOIN CapsPay.Eo_Eor_Employee emp
			        ON emp.Eor_Employee_Id = t.eor_employee_id
			  JOIN CapsPay.Eo_Eor_Employee_Master mas 
					ON mas.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
		      JOIN CapsPay.Eo_Eor_Employee_Payment emppay
					ON emppay.Eor_Employee_Id = t.Eor_Employee_id
						AND t.Payroll_Input_Id=emppay.Last_Payroll_Input_Id;
			
	  
	  INSERT INTO #effectivedate_DDfrom
        SELECT DISTINCT
               emp.Eor_Employee_Id,
			   mas.SSN,
			   mas.Last_Name,
			   mas.First_Name,
               hemppay.Updated_On AS Updated_On
        FROM #tmp_DD t
            JOIN CapsPay.Eo_Eor_Employee emp
                ON emp.Eor_Employee_Id = t.eor_employee_id
			JOIN CapsPay.Eo_Eor_Employee_Master mas 
			   ON mas.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
			JOIN CapsPay.Eo_Eor_Employee_Payment empm 
			   ON empm.Eor_Employee_Id = emp.Eor_Employee_Id
			JOIN  HIST.Eo_Eor_Employee_Payment hemppay
			   ON hemppay.Eor_Employee_Id = emp.Eor_Employee_Id
		WHERE NOT EXISTS(SELECT 1
			   FROM #effectivedate_DDfrom e
			   WHERE e.eor_employee_id=t.Eor_Employee_id);
		
        DROP TABLE IF EXISTS #previousEffectiveDate_DDform;
        SELECT DISTINCT t.Eor_Employee_Id,
			   t.SSN,
			   t.Last_Name,
			   t.First_Name,
               ISNULL(hemp.Updated_On, emp.Updated_On) AS Updated_On
        INTO #previousEffectiveDate_DDform
       FROM #effectivedate_DDfrom t
            JOIN CapsPay.Eo_Eor_Employee_Payment emp
                ON emp.Eor_Employee_Id = t.Eor_Employee_Id
            LEFT JOIN  HIST.Eo_Eor_Employee_Payment hemp
                ON hemp.Eor_Employee_Id = t.Eor_Employee_Id
       WHERE t.Updated_On > ISNULL(hemp.Updated_On, emp.Updated_On);
        

		DROP TABLE IF EXISTS #modifications_DDform;
        CREATE TABLE #modifications_DDform
        ( 
			ssn VARCHAR(10),
			lastName VARCHAR(50),
			firstName VARCHAR(50),
            eorEmployeeId INT,
            currentRecordTimeStamp VARCHAR(50),
            PreviousRecordTimeStamp VARCHAR(50),
            TableName VARCHAR(200),
            modifiedFieldName VARCHAR(200),
            CurrentfieldValue VARCHAR(500),
            PreviousfieldValue VARCHAR(500)
        );

        INSERT INTO #modifications_DDform
        (
			ssn,
			lastName,
			firstName,
            eorEmployeeId,
            currentRecordTimeStamp,
            PreviousRecordTimeStamp,
            TableName,
            modifiedFieldName,
            CurrentfieldValue,
            PreviousfieldValue
        )
		SELECT DISTINCT
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
		       p.Eor_Employee_Id AS eorEmployeeId,
               FORMAT(ISNULL(cemppay.Updated_On, hemppay.Updated_On),'MM/dd/yyyy hh:mm tt') AS currentRecordTimeStamp,
               '' AS PreviousRecordTimeStamp,
               'Employee Master' AS TableName,
               'Bank Name' AS modifiedFieldName,
                ISNULL(CONCAT(UPPER(LEFT(cemppay.Bank_Name,1)),
LOWER(RIGHT(cemppay.Bank_Name,LEN(cemppay.Bank_Name)-1))), CONCAT(UPPER(LEFT(hemppay.Bank_Name,1)),
LOWER(RIGHT(hemppay.Bank_Name,LEN(hemppay.Bank_Name)-1)))) AS CurrentfieldValue,
                '' AS PreviousfieldValue
        FROM #previousEffectiveDate_DDform p
            JOIN #effectivedate_DDfrom e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Payment cemppay
                ON cemppay.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemppay.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee_Payment hemppay
                ON hemppay.Eor_Employee_Id = e.Eor_Employee_Id
                   AND p.Updated_On = hemppay.Updated_On
        WHERE (ISNULL(hemppay.Bank_Name, '') != COALESCE(cemppay.Bank_Name, hemppay.Bank_Name, ''))
		UNION ALL 
		SELECT DISTINCT
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
		       p.Eor_Employee_Id AS eorEmployeeId,
               '' AS currentRecordTimeStamp,
               FORMAT(p.Updated_On,'MM/dd/yyyy hh:mm tt') AS PreviousRecordTimeStamp,
               'Employee Master' AS TableName,
               'Bank Name' AS modifiedFieldName,
                '' AS CurrentfieldValue,
                ISNULL(CONCAT(UPPER(LEFT(hemppay.Bank_Name,1)),
LOWER(RIGHT(hemppay.Bank_Name,LEN(hemppay.Bank_Name)-1))),'') AS PreviousfieldValue
        FROM #previousEffectiveDate_DDform p
            JOIN #effectivedate_DDfrom e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Payment cemppay
                ON cemppay.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemppay.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee_Payment hemppay
                ON hemppay.Eor_Employee_Id = e.Eor_Employee_Id
                   AND p.Updated_On = hemppay.Updated_On
        WHERE (ISNULL(hemppay.Bank_Name, '') != COALESCE(cemppay.Bank_Name, hemppay.Bank_Name, ''))
	UNION ALL
        SELECT DISTINCT
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
		       p.Eor_Employee_Id AS eorEmployeeId,
               FORMAT(ISNULL(cemppay.Updated_On, hemppay.Updated_On),'MM/dd/yyyy hh:mm tt') AS currentRecordTimeStamp,
               '' AS PreviousRecordTimeStamp,
               'Employee Master' AS TableName,
               'Bank Route' AS modifiedFieldName,
                ISNULL(cemppay.Bank_Route,hemppay.Bank_Route) AS CurrentfieldValue,
                '' AS PreviousfieldValue
        FROM #previousEffectiveDate_DDform p
            JOIN #effectivedate_DDfrom e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Payment cemppay
                ON cemppay.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemppay.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee_Payment hemppay
                ON hemppay.Eor_Employee_Id = e.Eor_Employee_Id
                   AND p.Updated_On = hemppay.Updated_On
        WHERE (ISNULL(hemppay.Bank_Route, '') != COALESCE(cemppay.Bank_Route, hemppay.Bank_Route, ''))
		UNION all
		SELECT DISTINCT
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
		       p.Eor_Employee_Id AS eorEmployeeId,
               '' AS currentRecordTimeStamp,
               FORMAT(p.Updated_On,'MM/dd/yyyy hh:mm tt') AS PreviousRecordTimeStamp,
               'Employee Master' AS TableName,
               'Bank Route' AS modifiedFieldName,
                '' AS CurrentfieldValue,
                ISNULL(hemppay.Bank_Route,'') AS PreviousfieldValue
        FROM #previousEffectiveDate_DDform p
            JOIN #effectivedate_DDfrom e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Payment cemppay
                ON cemppay.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemppay.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee_Payment hemppay
                ON hemppay.Eor_Employee_Id = e.Eor_Employee_Id
                   AND p.Updated_On = hemppay.Updated_On
        WHERE (ISNULL(hemppay.Bank_Route, '') != COALESCE(cemppay.Bank_Route, hemppay.Bank_Route, ''))
		UNION all
		SELECT DISTINCT
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
		       p.Eor_Employee_Id AS eorEmployeeId,
               FORMAT(ISNULL(cemppay.Updated_On, hemppay.Updated_On),'MM/dd/yyyy hh:mm tt') AS currentRecordTimeStamp,
               '' AS PreviousRecordTimeStamp,
               'Employee Master' AS TableName,
               'Bank Account' AS modifiedFieldName,
                ISNULL(cemppay.Bank_Acct, hemppay.Bank_Acct) AS CurrentfieldValue,
                '' AS PreviousfieldValue
        FROM #previousEffectiveDate_DDform p
            JOIN #effectivedate_DDfrom e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Payment cemppay
                ON cemppay.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemppay.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee_Payment hemppay
                ON hemppay.Eor_Employee_Id = e.Eor_Employee_Id
                   AND p.Updated_On = hemppay.Updated_On
        WHERE (ISNULL(hemppay.Bank_Acct, '') != COALESCE(cemppay.Bank_Acct, hemppay.Bank_Acct, ''))
		UNION all
		SELECT DISTINCT
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
		       p.Eor_Employee_Id AS eorEmployeeId,
               '' AS currentRecordTimeStamp,
               FORMAT(p.Updated_On,'MM/dd/yyyy hh:mm tt') AS PreviousRecordTimeStamp,
               'Employee Master' AS TableName,
               'Bank Account' AS modifiedFieldName,
                '' AS CurrentfieldValue,
                ISNULL(hemppay.Bank_Acct,'') AS PreviousfieldValue
        FROM #previousEffectiveDate_DDform p
            JOIN #effectivedate_DDfrom e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Payment cemppay
                ON cemppay.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemppay.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee_Payment hemppay
                ON hemppay.Eor_Employee_Id = e.Eor_Employee_Id
                   AND p.Updated_On = hemppay.Updated_On
        WHERE (ISNULL(hemppay.Bank_Acct, '') != COALESCE(cemppay.Bank_Acct, hemppay.Bank_Acct, ''))
		UNION ALL
        SELECT DISTINCT
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
		       p.Eor_Employee_Id AS eorEmployeeId,
               FORMAT(ISNULL(cemppay.Updated_On, hemppay.Updated_On),'MM/dd/yyyy hh:mm tt') AS currentRecordTimeStamp,
               '' AS PreviousRecordTimeStamp,
               'Employee Master' AS TableName,
               'Account Type' AS modifiedFieldName,
                IIF(ISNULL(cemppay.Acct_Type, hemppay.Acct_Type)='S' ,'Savings','Checking') AS CurrentfieldValue,
               '' AS PreviousfieldValue
        FROM #previousEffectiveDate_DDform p
            JOIN #effectivedate_DDfrom e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Payment cemppay
                ON cemppay.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemppay.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee_Payment hemppay
                ON hemppay.Eor_Employee_Id = e.Eor_Employee_Id
                   AND p.Updated_On = hemppay.Updated_On
        WHERE (ISNULL(hemppay.Acct_Type, '') != COALESCE(cemppay.Acct_Type, hemppay.Acct_Type, ''))
		UNION ALL
        SELECT DISTINCT
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
		       p.Eor_Employee_Id AS eorEmployeeId,
              '' AS currentRecordTimeStamp,
               FORMAT(p.Updated_On,'MM/dd/yyyy hh:mm tt') AS PreviousRecordTimeStamp,
               'Employee Master' AS TableName,
               'Account Type' AS modifiedFieldName,
                '' AS CurrentfieldValue,
               IIF( hemppay.Acct_Type='S','Savings',IIF( hemppay.Acct_Type='C','Checking','')) AS PreviousfieldValue
        FROM #previousEffectiveDate_DDform p
            JOIN #effectivedate_DDfrom e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Payment cemppay
                ON cemppay.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemppay.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee_Payment hemppay
                ON hemppay.Eor_Employee_Id = e.Eor_Employee_Id
                   AND p.Updated_On = hemppay.Updated_On
        WHERE (ISNULL(hemppay.Acct_Type, '') != COALESCE(cemppay.Acct_Type, hemppay.Acct_Type, ''))
		UNION ALL
		SELECT DISTINCT
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
		       p.Eor_Employee_Id AS eorEmployeeId,
               FORMAT(ISNULL(cemppay.Updated_On, hemppay.Updated_On),'MM/dd/yyyy hh:mm tt') AS currentRecordTimeStamp,
               '' AS PreviousRecordTimeStamp,
               'Employee Master' AS TableName,
               'Flat Amount' AS modifiedFieldName,
                CONVERT(VARCHAR(500),ISNULL(cemppay.Limit_Amount, hemppay.Limit_Amount)) AS CurrentfieldValue,
                '' AS PreviousfieldValue
        FROM #previousEffectiveDate_DDform p
            JOIN #effectivedate_DDfrom e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Payment cemppay
                ON cemppay.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemppay.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee_Payment hemppay
                ON hemppay.Eor_Employee_Id = e.Eor_Employee_Id
                   AND p.Updated_On = hemppay.Updated_On
        WHERE (ISNULL(hemppay.Limit_Amount, 0) != COALESCE(cemppay.Limit_Amount, hemppay.Limit_Amount, 0))
		UNION ALL
		SELECT DISTINCT
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
		       p.Eor_Employee_Id AS eorEmployeeId,
               '' AS currentRecordTimeStamp,
               FORMAT(p.Updated_On,'MM/dd/yyyy hh:mm tt') AS PreviousRecordTimeStamp,
               'Employee Master' AS TableName,
               'Flat Amount' AS modifiedFieldName,
                '' AS CurrentfieldValue,
                ISNULL(CONVERT(VARCHAR(500),hemppay.Limit_Amount),'') AS PreviousfieldValue
        FROM #previousEffectiveDate_DDform p
            JOIN #effectivedate_DDfrom e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Payment cemppay
                ON cemppay.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemppay.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee_Payment hemppay
                ON hemppay.Eor_Employee_Id = e.Eor_Employee_Id
                   AND p.Updated_On = hemppay.Updated_On
        WHERE (ISNULL(hemppay.Limit_Amount, 0) != COALESCE(cemppay.Limit_Amount, hemppay.Limit_Amount, 0))
		UNION ALL
        SELECT DISTINCT
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
		       p.Eor_Employee_Id AS eorEmployeeId,
               FORMAT(ISNULL(cemppay.Updated_On, hemppay.Updated_On),'MM/dd/yyyy hh:mm tt') AS currentRecordTimeStamp,
               '' AS PreviousRecordTimeStamp,
               'Employee Master' AS TableName,
               'Percent Amount' AS modifiedFieldName,
                CONVERT(VARCHAR,ISNULL(cemppay.Percent_Amount, hemppay.Percent_Amount)) AS CurrentfieldValue,
                '' AS PreviousfieldValue
        FROM #previousEffectiveDate_DDform p
            JOIN #effectivedate_DDfrom e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Payment cemppay
                ON cemppay.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemppay.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee_Payment hemppay
                ON hemppay.Eor_Employee_Id = e.Eor_Employee_Id
                   AND p.Updated_On = hemppay.Updated_On
        WHERE (ISNULL(hemppay.Percent_Amount, 0) != COALESCE(cemppay.Percent_Amount, hemppay.Percent_Amount, 0))
		UNION ALL
        SELECT DISTINCT
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
		       p.Eor_Employee_Id AS eorEmployeeId,
               '' AS currentRecordTimeStamp,
               FORMAT(p.Updated_On,'MM/dd/yyyy hh:mm tt') AS PreviousRecordTimeStamp,
               'Employee Master' AS TableName,
               'Percent Amount' AS modifiedFieldName,
               '' AS CurrentfieldValue,
                ISNULL(CONVERT(VARCHAR,hemppay.Percent_Amount),'') AS PreviousfieldValue
        FROM #previousEffectiveDate_DDform p
            JOIN #effectivedate_DDfrom e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Payment cemppay
                ON cemppay.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemppay.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee_Payment hemppay
                ON hemppay.Eor_Employee_Id = e.Eor_Employee_Id
                   AND p.Updated_On = hemppay.Updated_On
        WHERE (ISNULL(hemppay.Percent_Amount, 0) != COALESCE(cemppay.Percent_Amount, hemppay.Percent_Amount, 0))
		UNION ALL
		SELECT DISTINCT
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
		       p.Eor_Employee_Id AS eorEmployeeId,
               FORMAT(ISNULL(cemppay.Updated_On, hemppay.Updated_On),'MM/dd/yyyy hh:mm tt') AS currentRecordTimeStamp,
               '' AS PreviousRecordTimeStamp,
               'Employee Master' AS TableName,
               'Split By' AS modifiedFieldName,
                ISNULL(cemppay.Split_By, hemppay.Split_By) AS CurrentfieldValue,
                '' AS PreviousfieldValue
        FROM #previousEffectiveDate_DDform p
            JOIN #effectivedate_DDfrom e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Payment cemppay
                ON cemppay.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemppay.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee_Payment hemppay
                ON hemppay.Eor_Employee_Id = e.Eor_Employee_Id
                   AND p.Updated_On = hemppay.Updated_On
        WHERE (ISNULL(hemppay.Split_By, '') != COALESCE(cemppay.Split_By, hemppay.Split_By, ''))
		UNION ALL
		SELECT DISTINCT
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
		       p.Eor_Employee_Id AS eorEmployeeId,
               '' AS currentRecordTimeStamp,
               FORMAT(p.Updated_On,'MM/dd/yyyy hh:mm tt') AS PreviousRecordTimeStamp,
               'Employee Master' AS TableName,
               'Split By' AS modifiedFieldName,
                '' AS CurrentfieldValue,
                ISNULL(hemppay.Split_By,'') AS PreviousfieldValue
        FROM #previousEffectiveDate_DDform p
            JOIN #effectivedate_DDfrom e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Payment cemppay
                ON cemppay.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemppay.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee_Payment hemppay
                ON hemppay.Eor_Employee_Id = e.Eor_Employee_Id
                   AND p.Updated_On = hemppay.Updated_On
        WHERE (ISNULL(hemppay.Split_By, '') != COALESCE(cemppay.Split_By, hemppay.Split_By, ''));
		
		SELECT 
		ssn AS ssn,
		lastName,
		firstName,
		CONCAT(isnull((firstName), ''), ' ', isnull((lastName), '')) AS employeeName,
		eorEmployeeId,
		currentRecordTimeStamp,
		PreviousRecordTimeStamp AS previousRecordTimeStamp,
		TableName AS tableName,
		modifiedFieldName,
		CurrentfieldValue  AS currentfieldValue,
		PreviousfieldValue AS previousfieldValue
		FROM #modifications_DDform
		ORDER BY lastName,
		firstName,modifiedFieldName,
		previousfieldValue
		END;
		ELSE IF (@P_OutPut=2)
        BEGIN
	
	---'Employee' Table Logic-----

        DROP TABLE IF EXISTS #tmp;
        SELECT pb.Batch_Id,
               ISNULL(jsonarray.i9eorEmployeeId, jsonarray.w4eorEmployeeId) AS eor_employee_id,
               cpinp.Payroll_Input_Id
        INTO #tmp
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
                w4eorEmployeeId INT '$.w4FormDto.eorEmployeeId',
                i9eorEmployeeId INT '$.i9FormDto.eorEmployeeId'
            ) AS jsonarray
        WHERE pb.Is_Deleted = 0
              AND cpinp.Payroll_Input_Type LIKE 'update_%'
              AND pb.Batch_Id = @P_Batch_Id;
			
			DROP TABLE IF EXISTS #effectivedate

			  CREATE TABLE #effectivedate
			  (Eor_Employee_Id INT,
			   SSN VARCHAR(20),
			   Last_Name VARCHAR(55),
			   First_Name VARCHAR(55),
               Updated_On DATETIME)

	  INSERT INTO #effectivedate
        SELECT DISTINCT
               emp.Eor_Employee_Id,
			   mas.SSN,
			   mas.Last_Name,
			   mas.First_Name,
               emp.Updated_On AS Updated_On
        FROM #tmp t
            JOIN CapsPay.Eo_Eor_Employee emp
                ON emp.Eor_Employee_Id = t.eor_employee_id
				AND t.Payroll_Input_Id=emp.Last_Payroll_Input_Id
			   JOIN CapsPay.Eo_Eor_Employee_Master mas 
			   ON mas.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id;
			
	  INSERT INTO #effectivedate
        SELECT DISTINCT
               emp.Eor_Employee_Id,
			   mas.SSN,
			   mas.Last_Name,
			   mas.First_Name,
               hemp.Updated_On AS Updated_On
        FROM #tmp t
            JOIN CapsPay.Eo_Eor_Employee emp
                ON emp.Eor_Employee_Id = t.eor_employee_id
				AND t.Payroll_Input_Id=emp.Last_Payroll_Input_Id
            JOIN   HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = t.eor_employee_id
					AND t.Payroll_Input_Id = hemp.Last_Payroll_Input_Id
			   JOIN CapsPay.Eo_Eor_Employee_Master mas 
			   ON mas.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
		WHERE NOT EXISTS(SELECT 1
			   FROM #effectivedate e
			   WHERE t.eor_employee_id=e.eor_employee_id);
		

        DROP TABLE IF EXISTS #previousEffectiveDate;
        SELECT t.Eor_Employee_Id,
			   t.SSN,
			   t.Last_Name,
			   t.First_Name,
               MAX(ISNULL(hemp.Updated_On, emp.Updated_On)) AS Updated_On
        INTO #previousEffectiveDate
        FROM #effectivedate t
            JOIN CapsPay.Eo_Eor_Employee emp
                ON emp.Eor_Employee_Id = t.Eor_Employee_Id
            LEFT JOIN   HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = t.Eor_Employee_Id
        WHERE t.Updated_On > ISNULL(hemp.Updated_On, emp.Updated_On)
        GROUP BY t.Eor_Employee_Id,
				 t.SSN,
				 t.Last_Name,
			     t.First_Name;
				
        DROP TABLE IF EXISTS #modifications;
        CREATE TABLE #modifications
        ( 
			ssn VARCHAR(10),
			lastName VARCHAR(50),
			firstName VARCHAR(50),
            eorEmployeeId INT,
            currentRecordTimeStamp DATETIME,
            PreviousRecordTimeStamp DATETIME,
            TableName VARCHAR(200),
            modifiedFieldName VARCHAR(200),
            CurrentfieldValue VARCHAR(500),
            PreviousfieldValue VARCHAR(500)
        );

        INSERT INTO #modifications
        (
			ssn,
			lastName,
			firstName,
            eorEmployeeId,
            currentRecordTimeStamp,
            PreviousRecordTimeStamp,
            TableName,
            modifiedFieldName,
            CurrentfieldValue,
            PreviousfieldValue
        )
        SELECT 
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
		       p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee' AS TableName,
               'Eor Id' AS modifiedFieldName,
               CONVERT(VARCHAR, ISNULL(cemp.Eor_Id, hcemp.Eor_Id)) AS CurrentfieldValue,
               CONVERT(VARCHAR, hemp.Eor_Id) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN   HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee hcemp
                ON hcemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE (ISNULL(hemp.Eor_Id, 0) != COALESCE(cemp.Eor_Id, hcemp.Eor_Id, 0))
        UNION ALL
        SELECT 
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee' AS TableName,
               'Employee Type Id' AS modifiedFieldName,
               CONVERT(VARCHAR, ISNULL(cemp.Employee_Type_Id, hcemp.Employee_Type_Id)) AS CurrentfieldValue,
               CONVERT(VARCHAR, hemp.Employee_Type_Id) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN   HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee hcemp
                ON hcemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE (ISNULL(hemp.Employee_Type_Id, 0) != COALESCE(cemp.Employee_Type_Id, hcemp.Employee_Type_Id, 0))
        UNION ALL
        SELECT 
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee' AS TableName,
               'Eor Loan Out Corp Id' AS modifiedFieldName,
               CONVERT(VARCHAR, ISNULL(cemp.Eor_Loan_Out_Corp_Id, hcemp.Eor_Loan_Out_Corp_Id)) AS CurrentfieldValue,
               CONVERT(VARCHAR, hemp.Eor_Loan_Out_Corp_Id) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN   HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee hcemp
                ON hcemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE ISNULL(hemp.Eor_Loan_Out_Corp_Id, 0) != COALESCE(cemp.Eor_Loan_Out_Corp_Id, hcemp.Eor_Loan_Out_Corp_Id, 0)
        UNION ALL
        SELECT 
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee' AS TableName,
               'STATUS' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Status, hcemp.Status, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Status, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN   HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee hcemp
                ON hcemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE ISNULL(hemp.Status, '') != COALESCE(cemp.Status, hcemp.Status, '')
        UNION ALL
        SELECT 
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee' AS TableName,
               'Pay Frequency' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Pay_Frequency, hcemp.Pay_Frequency, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Pay_Frequency, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN   HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee hcemp
                ON hcemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE ISNULL(hemp.Pay_Frequency, '') != COALESCE(cemp.Pay_Frequency, hcemp.Pay_Frequency, '')
        UNION ALL
        SELECT 
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee' AS TableName,
               'Eor Hire Date' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Eor_Hire_Date, hcemp.Eor_Hire_Date, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Eor_Hire_Date, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN   HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee hcemp
                ON hcemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE ISNULL(hemp.Eor_Hire_Date, '') != COALESCE(cemp.Eor_Hire_Date, hcemp.Eor_Hire_Date, '')
        UNION ALL
        SELECT 
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee' AS TableName,
               'Is Pay To Agent' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Is_Pay_To_Agent, hcemp.Is_Pay_To_Agent, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Is_Pay_To_Agent, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN   HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee hcemp
                ON hcemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE ISNULL(hemp.Is_Pay_To_Agent, '') != COALESCE(cemp.Is_Pay_To_Agent, hcemp.Is_Pay_To_Agent, '')
        UNION ALL
        SELECT 
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee' AS TableName,
               'Is Direct Deposit' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Is_Direct_Deposit, hcemp.Is_Direct_Deposit, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Is_Direct_Deposit, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN   HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee hcemp
                ON hcemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE ISNULL(hemp.Is_Direct_Deposit, '') != COALESCE(cemp.Is_Direct_Deposit, hcemp.Is_Direct_Deposit, '')
        UNION ALL
        SELECT 
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee' AS TableName,
               'Is Expense On Sep Check' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Is_Expense_On_Sep_Check, hcemp.Is_Expense_On_Sep_Check, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Is_Expense_On_Sep_Check, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN   HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee hcemp
                ON hcemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE ISNULL(hemp.Is_Expense_On_Sep_Check, '') != COALESCE(
                                                                      cemp.Is_Expense_On_Sep_Check,
                                                                      hcemp.Is_Expense_On_Sep_Check,
                                                                      ''
                                                                  )
        UNION ALL
        SELECT 
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee' AS TableName,
               'Agent Id' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Agent_Id, hcemp.Agent_Id, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Agent_Id, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN   HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee hcemp
                ON hcemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE ISNULL(hemp.Agent_Id, '') != COALESCE(cemp.Agent_Id, hcemp.Agent_Id, '')
        UNION ALL
        SELECT 
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee' AS TableName,
               'Agent Commission' AS modifiedFieldName,
               ISNULL(CONVERT(VARCHAR, ISNULL(cemp.Agent_Commission, hcemp.Agent_Commission)), '') AS CurrentfieldValue,
               ISNULL(CONVERT(VARCHAR, hemp.Agent_Commission), '') AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN   HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee hcemp
                ON hcemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE ISNULL(CONVERT(VARCHAR, hemp.Agent_Commission), '') != ISNULL(
                                                                               CONVERT(
                                                                                          VARCHAR,
                                                                                          ISNULL(
                                                                                                    cemp.Agent_Commission,
                                                                                                    hcemp.Agent_Commission
                                                                                                )
                                                                                      ),
                                                                               ''
                                                                           )
        UNION ALL
        SELECT 
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee' AS TableName,
               'Term Date' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Term_Date, hcemp.Term_Date, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Term_Date, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN   HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee hcemp
                ON hcemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE ISNULL(hemp.Term_Date, '') != COALESCE(cemp.Term_Date, hcemp.Term_Date, '')
        UNION ALL
        SELECT 
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee' AS TableName,
               'Warning Message' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Warning_Message, hcemp.Warning_Message, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Warning_Message, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN   HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee hcemp
                ON hcemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE ISNULL(hemp.Warning_Message, '') != COALESCE(cemp.Warning_Message, hcemp.Warning_Message, '')
        UNION ALL
        SELECT 
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee' AS TableName,
               'Check Memo' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Check_Memo, hcemp.Check_Memo, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Check_Memo, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN   HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee hcemp
                ON hcemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE ISNULL(hemp.Check_Memo, '') != COALESCE(cemp.Check_Memo, hcemp.Check_Memo, '')
        UNION ALL
        SELECT 
		       p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee' AS TableName,
               'Is Deleted' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Is_Deleted, hcemp.Is_Deleted, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Is_Deleted, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN   HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee hcemp
                ON hcemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE ISNULL(hemp.Is_Deleted, '') != COALESCE(cemp.Is_Deleted, hcemp.Is_Deleted, '')
        UNION ALL
        SELECT 
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee' AS TableName,
               'Nra Expiry Date' AS modifiedFieldName,
               ISNULL(CONVERT(VARCHAR, ISNULL(cemp.Nra_Expiry_Date, hcemp.Nra_Expiry_Date)), '') AS CurrentfieldValue,
               CONVERT(VARCHAR, ISNULL(hemp.Nra_Expiry_Date, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN   HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee hcemp
                ON hcemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE ISNULL(CONVERT(VARCHAR, hemp.Nra_Expiry_Date), '') != ISNULL(
                                                                              CONVERT(
                                                                                         VARCHAR,
                                                                                         ISNULL(
                                                                                                   cemp.Nra_Expiry_Date,
                                                                                                   hcemp.Nra_Expiry_Date
                                                                                               )
                                                                                     ),
                                                                              ''
                                                                          )
        UNION ALL
        SELECT 
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee' AS TableName,
               'Eor Employee Master Id' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Eor_Employee_Master_Id, hcemp.Eor_Employee_Master_Id, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Eor_Employee_Master_Id, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN   HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee hcemp
                ON hcemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE ISNULL(hemp.Eor_Employee_Master_Id, '') != COALESCE(
                                                                     cemp.Eor_Employee_Master_Id,
                                                                     hcemp.Eor_Employee_Master_Id,
                                                                     ''
                                                                 )
        UNION ALL
        SELECT 
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee' AS TableName,
               'SOURCE' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Source, hcemp.Source, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Source, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN   HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee hcemp
                ON hcemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE ISNULL(hemp.Source, '') != COALESCE(cemp.Source, hcemp.Source, '')
        UNION ALL
        SELECT 
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee' AS TableName,
               'Is W9 Received' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Is_W9_Received, hcemp.Is_W9_Received, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Is_W9_Received, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN   HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee hcemp
                ON hcemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE ISNULL(hemp.Is_W9_Received, '') != COALESCE(cemp.Is_W9_Received, hcemp.Is_W9_Received, '')
        UNION ALL
        SELECT 
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee' AS TableName,
               'Last W9 Verified Date' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Last_W9_Verified_Date, hcemp.Last_W9_Verified_Date, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Last_W9_Verified_Date, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN   HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee hcemp
                ON hcemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE ISNULL(hemp.Last_W9_Verified_Date, '') != COALESCE(
                                                                    cemp.Last_W9_Verified_Date,
                                                                    hcemp.Last_W9_Verified_Date,
                                                                    ''
                                                                )
        UNION ALL
        SELECT 
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee' AS TableName,
               'Is LOI Received' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Is_LOI_Received, hcemp.Is_LOI_Received, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Is_LOI_Received, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN   HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee hcemp
                ON hcemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE ISNULL(hemp.Is_LOI_Received, '') != COALESCE(cemp.Is_LOI_Received, hcemp.Is_LOI_Received, '')
        UNION ALL
        SELECT 
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee' AS TableName,
               'LOI Received Date' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.LOI_Received_Date, hcemp.LOI_Received_Date, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.LOI_Received_Date, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN   HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee hcemp
                ON hcemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE ISNULL(hemp.LOI_Received_Date, '') != COALESCE(cemp.LOI_Received_Date, hcemp.LOI_Received_Date, '')
        UNION ALL
        SELECT 
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee' AS TableName,
               'LOI Expiry Date' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.LOI_Expiry_Date, hcemp.LOI_Expiry_Date, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.LOI_Expiry_Date, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN   HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee hcemp
                ON hcemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE ISNULL(hemp.LOI_Expiry_Date, '') != COALESCE(cemp.LOI_Expiry_Date, hcemp.LOI_Expiry_Date, '')
        UNION ALL
        SELECT 
		       p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee' AS TableName,
               'LOI Updated By' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.LOI_Updated_By, hcemp.LOI_Updated_By, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.LOI_Updated_By, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN   HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee hcemp
                ON hcemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE ISNULL(hemp.LOI_Updated_By, '') != COALESCE(cemp.LOI_Updated_By, hcemp.LOI_Updated_By, '')
        UNION ALL
        SELECT 
		       p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee' AS TableName,
               'LOI Updated On' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.LOI_Updated_On, hcemp.LOI_Updated_On, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.LOI_Updated_On, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN   HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee hcemp
                ON hcemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE ISNULL(hemp.LOI_Updated_On, '') != COALESCE(cemp.LOI_Updated_On, hcemp.LOI_Updated_On, '')
        UNION ALL
        SELECT 
		       p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee' AS TableName,
               'Corporation Type Id' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Corporation_Type_Id, hcemp.Corporation_Type_Id, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Corporation_Type_Id, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN   HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee hcemp
                ON hcemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE ISNULL(hemp.Corporation_Type_Id, '') != COALESCE(cemp.Corporation_Type_Id, hcemp.Corporation_Type_Id, '');

        --'Employee Master' Table Logic---

        DROP TABLE IF EXISTS #tmp_master;
        SELECT pb.Batch_Id,
               ISNULL(jsonarray.i9eorEmployeeMasterId, jsonarray.w4eorEmployeeMasterId) AS Eor_Employee_Master_Id,
               cpinp.Payroll_Input_Id
        INTO #tmp_master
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
                w4eorEmployeeMasterId INT '$.w4FormDto.eorEmployeeMasterId',
                i9eorEmployeeMasterId INT '$.i9FormDto.eorEmployeeMasterId'
            ) AS jsonarray
        WHERE pb.Is_Deleted = 0
              AND cpinp.Payroll_Input_Type LIKE 'update_%'
              AND pb.Batch_Id = @P_Batch_Id;


        DROP TABLE IF EXISTS #effectivedate_master;
		
			  CREATE TABLE #effectivedate_master
			  (Eor_Employee_Master_Id INT,
			   SSN VARCHAR(20),
			   Last_Name VARCHAR(55),
			   First_Name VARCHAR(55),
               Updated_On DATETIME)

			   INSERT INTO #effectivedate_master
        SELECT DISTINCT
               emp.Eor_Employee_Master_Id,
			   emp.SSN,
			   emp.Last_Name,
			   emp.First_Name,
               emp.Updated_On AS Updated_On
        FROM #tmp_master t
            INNER JOIN CapsPay.Eo_Eor_Employee em
                ON em.Eor_Employee_Master_Id = t.Eor_Employee_Master_Id
            JOIN CapsPay.Eo_Eor_Employee_Master emp
                ON emp.Eor_Employee_Master_Id = em.Eor_Employee_Master_Id
                   AND t.Payroll_Input_Id =  emp.Last_Payroll_Input_Id;

				      INSERT INTO #effectivedate_master
        SELECT DISTINCT
               emp.Eor_Employee_Master_Id,
			   emp.SSN,
			   emp.Last_Name,
			   emp.First_Name,
               emp.Updated_On AS Updated_On
        FROM #tmp_master t
            INNER JOIN CapsPay.Eo_Eor_Employee em
                ON em.Eor_Employee_Master_Id = t.Eor_Employee_Master_Id
            JOIN CapsPay.Eo_Eor_Employee_Master emp
                ON emp.Eor_Employee_Master_Id = em.Eor_Employee_Master_Id
                   AND t.Payroll_Input_Id =  emp.Last_Payroll_Input_Id;

				      INSERT INTO #effectivedate_master
				      SELECT DISTINCT
               emp.Eor_Employee_Master_Id,
			   emp.SSN,
			   emp.Last_Name,
			   emp.First_Name,
               hemp.Updated_On AS Updated_On
        FROM #tmp_master t
            INNER JOIN CapsPay.Eo_Eor_Employee em
                ON em.Eor_Employee_Master_Id = t.Eor_Employee_Master_Id
            JOIN CapsPay.Eo_Eor_Employee_Master emp
                ON emp.Eor_Employee_Master_Id = em.Eor_Employee_Master_Id
             JOIN   HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                   AND t.Payroll_Input_Id = hemp.Last_Payroll_Input_Id
				      WHERE NOT EXISTS(SELECT 1
			   FROM #effectivedate_master e
			   WHERE t.Eor_Employee_Master_Id = E.Eor_Employee_Master_Id);

        DROP TABLE IF EXISTS #previousEffectiveDate_master;
        SELECT t.Eor_Employee_Master_Id,
			   t.SSN,
			   t.Last_Name,
			   t.First_Name,
               MAX(ISNULL(hemp.Updated_On, emp.Updated_On)) AS Updated_On
        INTO #previousEffectiveDate_master
        FROM #effectivedate_master t
            INNER JOIN CapsPay.Eo_Eor_Employee em
                ON em.Eor_Employee_Master_Id = t.Eor_Employee_Master_Id
            JOIN CapsPay.Eo_Eor_Employee_Master emp
                ON emp.Eor_Employee_Master_Id = em.Eor_Employee_Master_Id
            LEFT JOIN   HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = em.Eor_Employee_Master_Id
        WHERE t.Updated_On > ISNULL(hemp.Updated_On, emp.Updated_On)
        GROUP BY t.Eor_Employee_Master_Id,
				 t.SSN,
			     t.Last_Name,
			     t.First_Name;

        DROP TABLE IF EXISTS #modifications_master;
        CREATE TABLE #modifications_master
        (
			ssn VARCHAR(10),
			lastName VARCHAR(50),
			firstName VARCHAR(50),
            eorEmployeeMasterId INT,
            currentRecordTimeStamp DATETIME,
            PreviousRecordTimeStamp DATETIME,
            TableName VARCHAR(200),
            modifiedFieldName VARCHAR(200),
            CurrentfieldValue VARCHAR(500),
            PreviousfieldValue VARCHAR(500)
        );

        INSERT INTO #modifications_master
        (
			ssn,
			lastName,
			firstName,
            eorEmployeeMasterId,
            currentRecordTimeStamp,
            PreviousRecordTimeStamp,
            TableName,
            modifiedFieldName,
            CurrentfieldValue,
            PreviousfieldValue
        )
        SELECT 
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee Master' AS TableName,
               'Last Name' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Last_Name, hcemp.Last_Name, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Last_Name, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate_master p
            JOIN   HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee_Master hcemp
                ON hcemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE e.Updated_On > p.Updated_On
              AND CONVERT(VARCHAR, ISNULL(hemp.Last_Name, '')) != CONVERT(
                                                                             VARCHAR,
                                                                             COALESCE(
                                                                                         cemp.Last_Name,
                                                                                         hcemp.Last_Name,
                                                                                         ''
                                                                                     )
                                                                         )
        UNION ALL
        SELECT 
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee Master' AS TableName,
               'First Name' AS modifiedFieldName,
               CONVERT(VARCHAR, ISNULL(cemp.First_Name, hcemp.First_Name)) AS CurrentfieldValue,
               CONVERT(VARCHAR, hemp.First_Name) AS PreviousfieldValue
        FROM #previousEffectiveDate_master p
            JOIN   HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee_Master hcemp
                ON hcemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE e.Updated_On > p.Updated_On
              AND CONVERT(VARCHAR, ISNULL(hemp.First_Name, '')) != CONVERT(
                                                                              VARCHAR,
                                                                              COALESCE(
                                                                                          cemp.First_Name,
                                                                                          hcemp.First_Name,
                                                                                          ''
                                                                                      )
                                                                          )
        UNION ALL
        SELECT 
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee Master' AS TableName,
               'Middle Initial' AS modifiedFieldName,
               CONVERT(VARCHAR, ISNULL(cemp.Middle_Initial, hcemp.Middle_Initial)) AS CurrentfieldValue,
               CONVERT(VARCHAR, hemp.Middle_Initial) AS PreviousfieldValue
        FROM #previousEffectiveDate_master p
            JOIN   HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee_Master hcemp
                ON hcemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE e.Updated_On > p.Updated_On
              AND CONVERT(VARCHAR, ISNULL(hemp.Middle_Initial, '')) != CONVERT(
                                                                                  VARCHAR,
                                                                                  COALESCE(
                                                                                              cemp.Middle_Initial,
                                                                                              hcemp.Middle_Initial,
                                                                                              ''
                                                                                          )
                                                                              )
        UNION ALL
        SELECT 
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee Master' AS TableName,
               'SSN' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.SSN, hcemp.SSN, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.SSN, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate_master p
            JOIN   HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee_Master hcemp
                ON hcemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE e.Updated_On > p.Updated_On
              AND ISNULL(hemp.SSN, '') != COALESCE(cemp.SSN, hcemp.SSN, '')
        UNION ALL
        SELECT 
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee Master' AS TableName,
               'Gender' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Gender, hcemp.Gender, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Gender, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate_master p
            JOIN   HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee_Master hcemp
                ON hcemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE e.Updated_On > p.Updated_On
              AND ISNULL(hemp.Gender, '') != COALESCE(cemp.Gender, hcemp.Gender, '')
        UNION ALL
        SELECT 
		       p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee Master' AS TableName,
               'Ethnicity' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Ethnicity, hcemp.Ethnicity, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Ethnicity, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate_master p
            JOIN   HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee_Master hcemp
                ON hcemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE e.Updated_On > p.Updated_On
              AND ISNULL(hemp.Ethnicity, '') != COALESCE(cemp.Ethnicity, hcemp.Ethnicity, '')
        UNION ALL
        SELECT 
		       p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee Master' AS TableName,
               'Citizen Status' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Citizen_Status, hcemp.Citizen_Status, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hcemp.Citizen_Status, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate_master p
            JOIN   HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee_Master hcemp
                ON hcemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE e.Updated_On > p.Updated_On
              AND ISNULL(hemp.Citizen_Status, '') != COALESCE(cemp.Citizen_Status, hcemp.Citizen_Status, '')
        UNION ALL
        SELECT 
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee Master' AS TableName,
               'Birth Date' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Birth_Date, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Birth_Date, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate_master p
            JOIN   HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee_Master hcemp
                ON hcemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE e.Updated_On > p.Updated_On
              AND ISNULL(hemp.Birth_Date, '') != COALESCE(cemp.Birth_Date, hcemp.Birth_Date, '')
        UNION ALL
        SELECT 
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee Master' AS TableName,
               'Email' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Email, hcemp.Email, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Email, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate_master p
            JOIN   HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee_Master hcemp
                ON hcemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE e.Updated_On > p.Updated_On
              AND ISNULL(hemp.Email, '') != COALESCE(cemp.Email, hcemp.Email, '')
        UNION ALL
        SELECT 
		       p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee Master' AS TableName,
               'Phone1' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Phone1, hcemp.Phone1, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Phone1, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate_master p
            JOIN   HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee_Master hcemp
                ON hcemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE e.Updated_On > p.Updated_On
              AND ISNULL(hemp.Phone1, '') != COALESCE(cemp.Phone1, hcemp.Phone1, '')
        UNION ALL
        SELECT 
		       p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee Master' AS TableName,
               'Phone2' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Phone2, hcemp.Phone2, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Phone2, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate_master p
            JOIN   HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee_Master hcemp
                ON hcemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE e.Updated_On > p.Updated_On
              AND ISNULL(hemp.Phone2, '') != COALESCE(cemp.Phone2, hcemp.Phone2, '')
        UNION ALL
        SELECT 
		       p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee Master' AS TableName,
               'Home Venue' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Home_Venue, hcemp.Home_Venue, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Home_Venue, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate_master p
            JOIN   HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee_Master hcemp
                ON hcemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE e.Updated_On > p.Updated_On
              AND ISNULL(hemp.Home_Venue, '') != COALESCE(cemp.Home_Venue, hcemp.Home_Venue, '')
        UNION ALL
        SELECT 
		       p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee Master' AS TableName,
               'Home Division' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Home_Division, hcemp.Home_Division, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Home_Division, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate_master p
            JOIN   HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee_Master hcemp
                ON hcemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE e.Updated_On > p.Updated_On
              AND ISNULL(hemp.Home_Division, '') != COALESCE(cemp.Home_Division, hcemp.Home_Division, '')
        UNION ALL
        SELECT 
		       p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee Master' AS TableName,
               'Home Department' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Home_Department, hcemp.Home_Department, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Home_Department, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate_master p
            JOIN   HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee_Master hcemp
                ON hcemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE e.Updated_On > p.Updated_On
              AND ISNULL(hemp.Home_Department, '') != COALESCE(cemp.Home_Department, hcemp.Home_Department, '')
        UNION ALL
        SELECT 
		       p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee Master' AS TableName,
               'Is Ssn Verified' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Is_Ssn_Verified, hcemp.Is_Ssn_Verified, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Is_Ssn_Verified, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate_master p
            JOIN   HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee_Master hcemp
                ON hcemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE e.Updated_On > p.Updated_On
              AND ISNULL(hemp.Is_Ssn_Verified, '') != COALESCE(cemp.Is_Ssn_Verified, hcemp.Is_Ssn_Verified, '')
        UNION ALL
        SELECT 
		       p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee Master' AS TableName,
               'Is Deleted' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Is_Deleted, hcemp.Is_Deleted, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Is_Deleted, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate_master p
            JOIN   HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee_Master hcemp
                ON hcemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE e.Updated_On > p.Updated_On
              AND ISNULL(hemp.Is_Deleted, '') != COALESCE(cemp.Is_Deleted, hcemp.Is_Deleted, '')
        UNION ALL
        SELECT 
		       p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee Master' AS TableName,
               'Created On' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Created_On, hcemp.Created_On, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Created_On, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate_master p
            JOIN   HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee_Master hcemp
                ON hcemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE e.Updated_On > p.Updated_On
              AND ISNULL(hemp.Created_On, '') != COALESCE(cemp.Created_On, hcemp.Created_On, '')
        UNION ALL
        SELECT 
		       p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee Master' AS TableName,
               'Updated By' AS modifiedFieldName,
			    CONVERT(VARCHAR, ISNULL(usr.User_Id,'')) AS CurrentfieldValue,
				CONVERT(VARCHAR, ISNULL(husr.User_Id,'')) AS PreviousfieldValue
        FROM #previousEffectiveDate_master p
            JOIN   HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee_Master hcemp
                ON hcemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = hcemp.Updated_On
				   LEFT JOIN CapsPay.Sys_Security_User usr
			   ON usr.Security_User_Id =  COALESCE(cemp.Updated_By, hcemp.Updated_By, '') AND usr.Is_Deleted = 0 
	    LEFT JOIN CapsPay.Sys_Security_User husr
			   ON husr.Security_User_Id = hemp.Updated_By AND husr.Is_Deleted = 0
        WHERE e.Updated_On > p.Updated_On
              AND ISNULL(hemp.Updated_By, '') != COALESCE(cemp.Updated_By, hcemp.Updated_By, '')
        UNION ALL
        SELECT 
		       p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee Master' AS TableName,
               'Alternate Employee Id' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.alternate_employee_id, hcemp.alternate_employee_id, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.alternate_employee_id, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate_master p
            JOIN   HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee_Master hcemp
                ON hcemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE e.Updated_On > p.Updated_On
              AND ISNULL(hemp.alternate_employee_id, '') != COALESCE(
                                                                        cemp.alternate_employee_id,
                                                                        hcemp.alternate_employee_id,
                                                                        ''
                                                                    )
        UNION ALL
        SELECT 
		       p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee Master' AS TableName,
               'Paystub Notification Opt In' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Paystub_Notification_Opt_In, hcemp.Paystub_Notification_Opt_In, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Paystub_Notification_Opt_In, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate_master p
            JOIN   HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee_Master hcemp
                ON hcemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE e.Updated_On > p.Updated_On
              AND ISNULL(hemp.Paystub_Notification_Opt_In, '') != COALESCE(
                                                                              cemp.Paystub_Notification_Opt_In,
                                                                              hcemp.Paystub_Notification_Opt_In,
                                                                              ''
                                                                          )
        UNION ALL
        SELECT 
		       p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'Employee Master' AS TableName,
               'Is Paperless W2 Opt In' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Is_Paperless_W2_Opt_In, hcemp.Is_Paperless_W2_Opt_In, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Is_Paperless_W2_Opt_In, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate_master p
            JOIN   HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Employee_Master hcemp
                ON hcemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE e.Updated_On > p.Updated_On
              AND ISNULL(hemp.Is_Paperless_W2_Opt_In, '') != COALESCE(
                                                                         cemp.Is_Paperless_W2_Opt_In,
                                                                         hcemp.Is_Paperless_W2_Opt_In,
                                                                         ''
                                                                     );

           --'Employee Permanant Address' Table Logic---

    DROP TABLE IF EXISTS #tmp_address;
    SELECT pb.Batch_Id,
           ISNULL(jsonarray.i9eorEmployeeId, jsonarray.w4eorEmployeeId) AS eor_employee_id,
           cpinp.Payroll_Input_Id
    INTO #tmp_address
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
            w4eorEmployeeId INT '$.w4FormDto.eorEmployeeId',
            i9eorEmployeeId INT '$.i9FormDto.eorEmployeeId'
        ) AS jsonarray
    WHERE pb.Is_Deleted = 0
          AND cpinp.Payroll_Input_Type LIKE 'update_%'
          AND pb.Batch_Id = @P_Batch_Id;

	

    DROP TABLE IF EXISTS #effectivedate_address;
    SELECT DISTINCT
			   emp.Eor_Employee_Id,
			   mas.SSN,
			   mas.Last_Name,
			   mas.First_Name,
			   emp.Updated_On AS Updated_On
	INTO #effectivedate_address
    FROM #tmp_address t
        JOIN CapsPay.Eo_Eor_Employee_Address emp
            ON emp.Eor_Employee_Id = t.eor_employee_id
			AND t.Payroll_Input_Id = emp.Last_Payroll_Input_Id
		LEFT JOIN CapsPay.Eo_Eor_Employee eor 
			   ON emp.Eor_Employee_Id = eor.eor_employee_id  
		LEFT JOIN CapsPay.Eo_Eor_Employee_Master mas
			   ON mas.Eor_Employee_Master_Id = eor.Eor_Employee_Master_Id
	 WHERE emp.Addr_Type = 'P'

			   DROP TABLE IF EXISTS #previousEffectiveDate_address
    SELECT t.Eor_Employee_Id,
			   t.SSN,
			   t.Last_Name,
			   t.First_Name,
			   MAX(hemp.Updated_On) AS Updated_On
	INTO	 #previousEffectiveDate_address
    FROM #effectivedate_address t
			 JOIN CapsPay.Eo_Eor_Employee_Address hemp 
				ON hemp.Eor_Employee_Id = t.Eor_Employee_Id AND hemp.Is_Deleted = 0
					AND hemp.Addr_Type = 'P' AND hemp.Is_Latest = 0
					AND hemp.Updated_On  < t.Updated_On 
    GROUP BY t.Eor_Employee_Id,
			 t.SSN,
			 t.Last_Name,
			 t.First_Name;

	    DROP TABLE IF EXISTS #effectivedate_address_mailing;
    SELECT DISTINCT
			   emp.Eor_Employee_Id,
			   mas.SSN,
			   mas.Last_Name,
			   mas.First_Name,
			   emp.Updated_On AS Updated_On
	INTO #effectivedate_address_mailing
    FROM #tmp_address t
        JOIN CapsPay.Eo_Eor_Employee_Address emp
            ON emp.Eor_Employee_Id = t.eor_employee_id
			AND t.Payroll_Input_Id = emp.Last_Payroll_Input_Id
		LEFT JOIN CapsPay.Eo_Eor_Employee eor 
			   ON emp.Eor_Employee_Id = eor.eor_employee_id  
		LEFT JOIN CapsPay.Eo_Eor_Employee_Master mas
			   ON mas.Eor_Employee_Master_Id = eor.Eor_Employee_Master_Id
	WHERE emp.Addr_Type = 'M'

			   DROP TABLE IF EXISTS #previousEffectiveDate_address_mailing
    SELECT t.Eor_Employee_Id,
			   t.SSN,
			   t.Last_Name,
			   t.First_Name,
               MAX(hemp.Updated_On) AS Updated_On
	INTO	 #previousEffectiveDate_address_mailing
    FROM #effectivedate_address_mailing t
			 JOIN CapsPay.Eo_Eor_Employee_Address hemp 
				ON hemp.Eor_Employee_Id = t.Eor_Employee_Id AND hemp.Is_Deleted = 0
					AND hemp.Addr_Type = 'M' AND hemp.Is_Latest = 0
					AND hemp.Updated_On  < t.Updated_On 
    GROUP BY t.Eor_Employee_Id,
			 t.SSN,
			 t.Last_Name,
			 t.First_Name;

    DROP TABLE IF EXISTS #modifications_address;
    CREATE TABLE #modifications_address
    (
		ssn VARCHAR(10),
		lastName VARCHAR(50),
		firstName VARCHAR(50),
        eorEmployeeId INT,
        currentRecordTimeStamp DATETIME,
        PreviousRecordTimeStamp DATETIME,
        TableName VARCHAR(200),
        modifiedFieldName VARCHAR(200),
        CurrentfieldValue VARCHAR(500),
        PreviousfieldValue VARCHAR(500)
    );

    INSERT INTO #modifications_address
    (
		ssn,
		lastName,
		firstName,
        eorEmployeeId,
        currentRecordTimeStamp,
        PreviousRecordTimeStamp,
        TableName,
        modifiedFieldName,
        CurrentfieldValue,
        PreviousfieldValue
    )

    SELECT 
	       p.SSN,
		   p.Last_Name,
		   p.First_Name,
		   p.Eor_Employee_Id AS eorEmployeeId,
           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
           p.Updated_On AS PreviousRecordTimeStamp,
           'Employee Permanant Address' AS TableName,
           'Address Type' AS modifiedFieldName,
           CONVERT(VARCHAR, ISNULL(cemp.Addr_Type, hemp.Addr_Type)) AS CurrentfieldValue,
           CONVERT(VARCHAR, hemp.Addr_Type) AS PreviousfieldValue
    FROM #previousEffectiveDate_address p
        JOIN CapsPay.Eo_Eor_Employee_Address hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_address e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_Address cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.Addr_Type, '') != COALESCE(cemp.Addr_Type, hemp.Addr_Type, ''))
    UNION ALL
    SELECT 
	       p.SSN,
		   p.Last_Name,
		   p.First_Name,
		   p.Eor_Employee_Id AS eorEmployeeId,
           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
           p.Updated_On AS PreviousRecordTimeStamp,
           'Employee Permanant Address' AS TableName,
           'Addr Line1' AS modifiedFieldName,
           CONVERT(VARCHAR, ISNULL(cemp.Addr_Line_1, hemp.Addr_Line_1)) AS CurrentfieldValue,
           CONVERT(VARCHAR, hemp.Addr_Line_1) AS PreviousfieldValue
    FROM #previousEffectiveDate_address p
        JOIN CapsPay.Eo_Eor_Employee_Address hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_address e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_Address cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.Addr_Line_1, '') != COALESCE(cemp.Addr_Line_1, hemp.Addr_Line_1, ''))
    UNION ALL
    SELECT 
	       p.SSN,
		   p.Last_Name,
		   p.First_Name,
		   p.Eor_Employee_Id AS eorEmployeeId,
           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
           p.Updated_On AS PreviousRecordTimeStamp,
           'Employee Permanant Address' AS TableName,
		   'AddrLine2' AS modifiedFieldName,
           CONVERT(VARCHAR, ISNULL(cemp.Addr_Line_2, hemp.Addr_Line_2)) AS CurrentfieldValue,
           CONVERT(VARCHAR, hemp.Addr_Line_2) AS PreviousfieldValue
    FROM #previousEffectiveDate_address p
        JOIN CapsPay.Eo_Eor_Employee_Address hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_address e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_Address cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.Addr_Line_2, '') != COALESCE(cemp.Addr_Line_2, hemp.Addr_Line_2, ''))
    UNION ALL
    SELECT 
	       p.SSN,
		   p.Last_Name,
		   p.First_Name,
		   p.Eor_Employee_Id AS eorEmployeeId,
           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
           p.Updated_On AS PreviousRecordTimeStamp,
           'Employee Permanant Address' AS TableName,
           'City' AS modifiedFieldName,
           CONVERT(VARCHAR, ISNULL(cemp.City, hemp.City)) AS CurrentfieldValue,
           CONVERT(VARCHAR, hemp.City) AS PreviousfieldValue
    FROM #previousEffectiveDate_address p
        JOIN CapsPay.Eo_Eor_Employee_Address hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_address e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_Address cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.City, '') != COALESCE(cemp.City, hemp.City, ''))
    UNION ALL
    SELECT 
	       p.SSN,
		   p.Last_Name,
		   p.First_Name,
		   p.Eor_Employee_Id AS eorEmployeeId,
           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
           p.Updated_On AS PreviousRecordTimeStamp,
           'Employee Permanant Address' AS TableName,
           'STATE' AS modifiedFieldName,
           CONVERT(VARCHAR, ISNULL(cemp.State, hemp.State)) AS CurrentfieldValue,
           CONVERT(VARCHAR, hemp.State) AS PreviousfieldValue
    FROM #previousEffectiveDate_address p
        JOIN CapsPay.Eo_Eor_Employee_Address hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_address e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_Address cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.State, '') != COALESCE(cemp.State, hemp.State, ''))
    UNION ALL
    SELECT 
	       p.SSN,
		   p.Last_Name,
		   p.First_Name,
		   p.Eor_Employee_Id AS eorEmployeeId,
           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
           p.Updated_On AS PreviousRecordTimeStamp,
           'Employee Permanant Address' AS TableName,
           'Zip' AS modifiedFieldName,
           CONVERT(VARCHAR, ISNULL(cemp.Zip, hemp.Zip)) AS CurrentfieldValue,
           CONVERT(VARCHAR, hemp.Zip) AS PreviousfieldValue
    FROM #previousEffectiveDate_address p
        JOIN CapsPay.Eo_Eor_Employee_Address hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_address e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_Address cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.Zip, '') != COALESCE(cemp.Zip, hemp.Zip, ''))
    UNION ALL
    SELECT 
	       p.SSN,
		   p.Last_Name,
		   p.First_Name,
		   p.Eor_Employee_Id AS eorEmployeeId,
           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
           p.Updated_On AS PreviousRecordTimeStamp,
           'Employee Permanant Address' AS TableName,
           'Country' AS modifiedFieldName,
           CONVERT(VARCHAR, ISNULL(cemp.Country, hemp.Country)) AS CurrentfieldValue,
           CONVERT(VARCHAR, hemp.Country) AS PreviousfieldValue
    FROM #previousEffectiveDate_address p
        JOIN CapsPay.Eo_Eor_Employee_Address hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_address e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_Address cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.Country, '') != COALESCE(cemp.Country, hemp.Country, ''))
    UNION ALL
    SELECT 
	       p.SSN,
		   p.Last_Name,
		   p.First_Name,
		   p.Eor_Employee_Id AS eorEmployeeId,
           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
           p.Updated_On AS PreviousRecordTimeStamp,
           'Employee Permanant Address' AS TableName,
           'Phone' AS modifiedFieldName,
           CONVERT(VARCHAR, ISNULL(cemp.Phone, hemp.Phone)) AS CurrentfieldValue,
           CONVERT(VARCHAR, hemp.Phone) AS PreviousfieldValue
    FROM #previousEffectiveDate_address p
        JOIN CapsPay.Eo_Eor_Employee_Address hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_address e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_Address cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.Phone, '') != COALESCE(cemp.Phone, hemp.Phone, ''))
    UNION ALL
   SELECT 
	       p.SSN,
		   p.Last_Name,
		   p.First_Name,
		   p.Eor_Employee_Id AS eorEmployeeId,
           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
           p.Updated_On AS PreviousRecordTimeStamp,
           'Employee Permanant Address' AS TableName,
           'Municipality Code' AS modifiedFieldName,
           CONVERT(VARCHAR, ISNULL(cemp.Municipality_Code, hemp.Municipality_Code)) AS CurrentfieldValue,
           CONVERT(VARCHAR, hemp.Municipality_Code) AS PreviousfieldValue
    FROM #previousEffectiveDate_address p
        JOIN CapsPay.Eo_Eor_Employee_Address hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_address e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_Address cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.Municipality_Code, '') != COALESCE(cemp.Municipality_Code, hemp.Municipality_Code, ''))
    UNION ALL
    SELECT 
	       p.SSN,
		   p.Last_Name,
		   p.First_Name,
		   p.Eor_Employee_Id AS eorEmployeeId,
           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
           p.Updated_On AS PreviousRecordTimeStamp,
           'Employee Permanant Address' AS TableName,
           'School District Code' AS modifiedFieldName,
           CONVERT(VARCHAR, ISNULL(cemp.School_District_Code, hemp.School_District_Code)) AS CurrentfieldValue,
           CONVERT(VARCHAR, hemp.School_District_Code) AS PreviousfieldValue
    FROM #previousEffectiveDate_address p
        JOIN CapsPay.Eo_Eor_Employee_Address hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_address e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_Address cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.School_District_Code, '') != COALESCE(cemp.School_District_Code, hemp.School_District_Code, ''))
    UNION ALL
    SELECT 
	       p.SSN,
		   p.Last_Name,
		   p.First_Name,
		   p.Eor_Employee_Id AS eorEmployeeId,
           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
           p.Updated_On AS PreviousRecordTimeStamp,
           'Employee Permanant Address' AS TableName,
           'Transit District Code' AS modifiedFieldName,
           CONVERT(VARCHAR, ISNULL(cemp.Transit_District_Code, hemp.Transit_District_Code)) AS CurrentfieldValue,
           CONVERT(VARCHAR, hemp.Transit_District_Code) AS PreviousfieldValue
    FROM #previousEffectiveDate_address p
        JOIN CapsPay.Eo_Eor_Employee_Address hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_address e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_Address cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.Transit_District_Code, '') != COALESCE(
                                                                 cemp.Transit_District_Code,
                                                                 hemp.Transit_District_Code,
                                                                 ''
                                                             )
          )
    UNION ALL
    SELECT 
	       p.SSN,
		   p.Last_Name,
		   p.First_Name,
		   p.Eor_Employee_Id AS eorEmployeeId,
           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
           p.Updated_On AS PreviousRecordTimeStamp,
           'Employee Permanant Address' AS TableName,
           'Is Mailing Active' AS modifiedFieldName,
           CONVERT(VARCHAR, ISNULL(cemp.Is_Mailing_Active, hemp.Is_Mailing_Active)) AS CurrentfieldValue,
           CONVERT(VARCHAR, hemp.Is_Mailing_Active) AS PreviousfieldValue
    FROM #previousEffectiveDate_address p
        JOIN CapsPay.Eo_Eor_Employee_Address hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_address e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_Address cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.Is_Mailing_Active, '') != COALESCE(cemp.Is_Mailing_Active, hemp.Is_Mailing_Active, ''))
    UNION ALL
    SELECT 
	       p.SSN,
		   p.Last_Name,
		   p.First_Name,
		   p.Eor_Employee_Id AS eorEmployeeId,
           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
           p.Updated_On AS PreviousRecordTimeStamp,
           'Employee Permanant Address' AS TableName,
           'Is Deleted' AS modifiedFieldName,
           CONVERT(VARCHAR, ISNULL(cemp.Is_Deleted, hemp.Is_Deleted)) AS CurrentfieldValue,
           CONVERT(VARCHAR, hemp.Is_Deleted) AS PreviousfieldValue
    FROM #previousEffectiveDate_address p
        JOIN CapsPay.Eo_Eor_Employee_Address hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_address e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_Address cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.Is_Deleted, '') != COALESCE(cemp.Is_Deleted, hemp.Is_Deleted, ''))

	--'Employee mailing Address' Table Logic---
	
    INSERT INTO #modifications_address
    (
		ssn,
		lastName,
		firstName,
        eorEmployeeId,
        currentRecordTimeStamp,
        PreviousRecordTimeStamp,
        TableName,
        modifiedFieldName,
        CurrentfieldValue,
        PreviousfieldValue
    )

    SELECT 
	        p.SSN,
		    p.Last_Name,
			p.First_Name,
			p.Eor_Employee_Id AS eorEmployeeId,
            ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
            p.Updated_On AS PreviousRecordTimeStamp,
            'Employee Mailing Address' AS TableName,
            'Address Type' AS modifiedFieldName,
            CONVERT(VARCHAR, ISNULL(cemp.Addr_Type, hemp.Addr_Type)) AS CurrentfieldValue,
            CONVERT(VARCHAR, hemp.Addr_Type) AS PreviousfieldValue
    FROM #previousEffectiveDate_address_mailing p
        JOIN CapsPay.Eo_Eor_Employee_Address hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_address_mailing e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_Address cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.Addr_Type, '') != COALESCE(cemp.Addr_Type, hemp.Addr_Type, ''))
    UNION ALL
    SELECT 
			p.SSN,
		    p.Last_Name,
			p.First_Name,
			p.Eor_Employee_Id AS eorEmployeeId,
            ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
            p.Updated_On AS PreviousRecordTimeStamp,
            'Employee Mailing Address' AS TableName,
            'Addr Line1' AS modifiedFieldName,
            CONVERT(VARCHAR, ISNULL(cemp.Addr_Line_1, hemp.Addr_Line_1)) AS CurrentfieldValue,
            CONVERT(VARCHAR, hemp.Addr_Line_1) AS PreviousfieldValue
    FROM #previousEffectiveDate_address_mailing p
        JOIN CapsPay.Eo_Eor_Employee_Address hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_address_mailing e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_Address cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.Addr_Line_1, '') != COALESCE(cemp.Addr_Line_1, hemp.Addr_Line_1, ''))
    UNION ALL
    SELECT 
		   p.SSN,
		   p.Last_Name,
		   p.First_Name,
		   p.Eor_Employee_Id AS eorEmployeeId,
           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
           p.Updated_On AS PreviousRecordTimeStamp,
           'Employee Mailing Address' AS TableName,
		   'AddrLine2' AS modifiedFieldName,
           CONVERT(VARCHAR, ISNULL(cemp.Addr_Line_2, hemp.Addr_Line_2)) AS CurrentfieldValue,
           CONVERT(VARCHAR, hemp.Addr_Line_2) AS PreviousfieldValue
    FROM #previousEffectiveDate_address_mailing p
        JOIN CapsPay.Eo_Eor_Employee_Address hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_address_mailing e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_Address cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.Addr_Line_2, '') != COALESCE(cemp.Addr_Line_2, hemp.Addr_Line_2, ''))
    UNION ALL
    SELECT 
		   p.SSN,
		   p.Last_Name,
		   p.First_Name,
		   p.Eor_Employee_Id AS eorEmployeeId,
           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
           p.Updated_On AS PreviousRecordTimeStamp,
           'Employee Mailing Address' AS TableName,
           'City' AS modifiedFieldName,
           CONVERT(VARCHAR, ISNULL(cemp.City, hemp.City)) AS CurrentfieldValue,
           CONVERT(VARCHAR, hemp.City) AS PreviousfieldValue
    FROM #previousEffectiveDate_address_mailing p
        JOIN CapsPay.Eo_Eor_Employee_Address hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_address_mailing e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_Address cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.City, '') != COALESCE(cemp.City, hemp.City, ''))
    UNION ALL
    SELECT 
		   p.SSN,
		   p.Last_Name,
		   p.First_Name,
		   p.Eor_Employee_Id AS eorEmployeeId,
           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
           p.Updated_On AS PreviousRecordTimeStamp,
           'Employee Mailing Address' AS TableName,
           'STATE' AS modifiedFieldName,
           CONVERT(VARCHAR, ISNULL(cemp.State, hemp.State)) AS CurrentfieldValue,
           CONVERT(VARCHAR, hemp.State) AS PreviousfieldValue
    FROM #previousEffectiveDate_address_mailing p
        JOIN CapsPay.Eo_Eor_Employee_Address hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_address_mailing e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_Address cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.State, '') != COALESCE(cemp.State, hemp.State, ''))
    UNION ALL
    SELECT 
		   p.SSN,
		   p.Last_Name,
		   p.First_Name,
		   p.Eor_Employee_Id AS eorEmployeeId,
           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
           p.Updated_On AS PreviousRecordTimeStamp,
           'Employee Mailing Address' AS TableName,
           'Zip' AS modifiedFieldName,
           CONVERT(VARCHAR, ISNULL(cemp.Zip, hemp.Zip)) AS CurrentfieldValue,
           CONVERT(VARCHAR, hemp.Zip) AS PreviousfieldValue
    FROM #previousEffectiveDate_address_mailing p
        JOIN CapsPay.Eo_Eor_Employee_Address hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_address_mailing e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_Address cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.Zip, '') != COALESCE(cemp.Zip, hemp.Zip, ''))
    UNION ALL
    SELECT 
		   p.SSN,
		   p.Last_Name,
		   p.First_Name,
		   p.Eor_Employee_Id AS eorEmployeeId,
           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
           p.Updated_On AS PreviousRecordTimeStamp,
           'Employee Mailing Address' AS TableName,
           'Country' AS modifiedFieldName,
           CONVERT(VARCHAR, ISNULL(cemp.Country, hemp.Country)) AS CurrentfieldValue,
           CONVERT(VARCHAR, hemp.Country) AS PreviousfieldValue
    FROM #previousEffectiveDate_address_mailing p
        JOIN CapsPay.Eo_Eor_Employee_Address hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_address_mailing e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_Address cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.Country, '') != COALESCE(cemp.Country, hemp.Country, ''))
    UNION ALL
    SELECT 
		   p.SSN,
		   p.Last_Name,
		   p.First_Name,
		   p.Eor_Employee_Id AS eorEmployeeId,
           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
           p.Updated_On AS PreviousRecordTimeStamp,
           'Employee Mailing Address' AS TableName,
           'Phone' AS modifiedFieldName,
           CONVERT(VARCHAR, ISNULL(cemp.Phone, hemp.Phone)) AS CurrentfieldValue,
           CONVERT(VARCHAR, hemp.Phone) AS PreviousfieldValue
    FROM #previousEffectiveDate_address_mailing p
        JOIN CapsPay.Eo_Eor_Employee_Address hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_address_mailing e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_Address cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.Phone, '') != COALESCE(cemp.Phone, hemp.Phone, ''))
    UNION ALL
    SELECT 
		   p.SSN,
		   p.Last_Name,
		   p.First_Name,
		   p.Eor_Employee_Id AS eorEmployeeId,
           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
           p.Updated_On AS PreviousRecordTimeStamp,
           'Employee Mailing Address' AS TableName,
           'Municipality Code' AS modifiedFieldName,
           CONVERT(VARCHAR, ISNULL(cemp.Municipality_Code, hemp.Municipality_Code)) AS CurrentfieldValue,
           CONVERT(VARCHAR, hemp.Municipality_Code) AS PreviousfieldValue
    FROM #previousEffectiveDate_address_mailing p
        JOIN CapsPay.Eo_Eor_Employee_Address hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_address_mailing e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_Address cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.Municipality_Code, '') != COALESCE(cemp.Municipality_Code, hemp.Municipality_Code, ''))
    UNION ALL
    SELECT 
		   p.SSN,
		   p.Last_Name,
		   p.First_Name,
		   p.Eor_Employee_Id AS eorEmployeeId,
           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
           p.Updated_On AS PreviousRecordTimeStamp,
           'Employee Mailing Address' AS TableName,
           'School District Code' AS modifiedFieldName,
           CONVERT(VARCHAR, ISNULL(cemp.School_District_Code, hemp.School_District_Code)) AS CurrentfieldValue,
           CONVERT(VARCHAR, hemp.School_District_Code) AS PreviousfieldValue
    FROM #previousEffectiveDate_address_mailing p
        JOIN CapsPay.Eo_Eor_Employee_Address hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_address_mailing e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_Address cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.School_District_Code, '') != COALESCE(cemp.School_District_Code, hemp.School_District_Code, ''))
    UNION ALL
   SELECT 
		   p.SSN,
		   p.Last_Name,
		   p.First_Name,
		   p.Eor_Employee_Id AS eorEmployeeId,
           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
           p.Updated_On AS PreviousRecordTimeStamp,
           'Employee Mailing Address' AS TableName,
           'Transit District Code' AS modifiedFieldName,
           CONVERT(VARCHAR, ISNULL(cemp.Transit_District_Code, hemp.Transit_District_Code)) AS CurrentfieldValue,
           CONVERT(VARCHAR, hemp.Transit_District_Code) AS PreviousfieldValue
    FROM #previousEffectiveDate_address_mailing p
        JOIN CapsPay.Eo_Eor_Employee_Address hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_address_mailing e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_Address cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.Transit_District_Code, '') != COALESCE(
                                                                 cemp.Transit_District_Code,
                                                                 hemp.Transit_District_Code,
                                                                 ''
                                                             )
          )
    UNION ALL
    SELECT 
		   p.SSN,
		   p.Last_Name,
		   p.First_Name,
		   p.Eor_Employee_Id AS eorEmployeeId,
           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
           p.Updated_On AS PreviousRecordTimeStamp,
           'Employee Mailing Address' AS TableName,
           'Is Mailing Active' AS modifiedFieldName,
           CONVERT(VARCHAR, ISNULL(cemp.Is_Mailing_Active, hemp.Is_Mailing_Active)) AS CurrentfieldValue,
           CONVERT(VARCHAR, hemp.Is_Mailing_Active) AS PreviousfieldValue
    FROM #previousEffectiveDate_address_mailing p
        JOIN CapsPay.Eo_Eor_Employee_Address hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_address_mailing e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_Address cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.Is_Mailing_Active, '') != COALESCE(cemp.Is_Mailing_Active, hemp.Is_Mailing_Active, ''))
    UNION ALL
    SELECT 
		   p.SSN,
		   p.Last_Name,
		   p.First_Name,
		   p.Eor_Employee_Id AS eorEmployeeId,
           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
           p.Updated_On AS PreviousRecordTimeStamp,
           'Employee Mailing Address' AS TableName,
           'Is Deleted' AS modifiedFieldName,
           CONVERT(VARCHAR, ISNULL(cemp.Is_Deleted, hemp.Is_Deleted)) AS CurrentfieldValue,
           CONVERT(VARCHAR, hemp.Is_Deleted) AS PreviousfieldValue
    FROM #previousEffectiveDate_address_mailing p
        JOIN CapsPay.Eo_Eor_Employee_Address hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_address_mailing e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_Address cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.Is_Deleted, '') != COALESCE(cemp.Is_Deleted, hemp.Is_Deleted, ''))

	--'Employee w4' Table Logic---

	DROP TABLE IF EXISTS #tmp_w4fed;
    SELECT pb.Batch_Id,
            jsonarray.w4eorEmployeeId AS eor_employee_id,
           cpinp.Payroll_Input_Id
    INTO #tmp_w4fed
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
            w4eorEmployeeId INT '$.w4FormDto.eorEmployeeId'
        ) AS jsonarray
    WHERE pb.Is_Deleted = 0
          AND cpinp.Payroll_Input_Type LIKE 'update_%'
          AND pb.Batch_Id = @P_Batch_Id;
	
	 DROP TABLE IF EXISTS #effectivedate_w4fed;
    SELECT DISTINCT
			   emp.Eor_Employee_Id,
			   mas.SSN,
			   mas.Last_Name,
			   mas.First_Name,
			   emp.Updated_On AS Updated_On
    INTO #effectivedate_w4fed
    FROM #tmp_w4fed t
        JOIN CapsPay.Eo_Eor_Employee_W4_Fed emp
            ON emp.Eor_Employee_Id = t.eor_employee_id
			AND t.Payroll_Input_Id = emp.Last_Payroll_Input_Id
		LEFT JOIN CapsPay.Eo_Eor_Employee_W4_Fed hemp 
			ON hemp.Eor_Employee_Id = emp.Eor_Employee_Id AND hemp.Is_Deleted = 0
			AND hemp.Effective_Date < emp.Effective_Date
		LEFT JOIN CapsPay.Eo_Eor_Employee eor 
			   ON emp.Eor_Employee_Id = eor.eor_employee_id  
		LEFT JOIN CapsPay.Eo_Eor_Employee_Master mas
			   ON mas.Eor_Employee_Master_Id = eor.Eor_Employee_Master_Id

			   DROP TABLE IF EXISTS #previousEffectiveDate_w4fed;
    SELECT t.Eor_Employee_Id,
			   t.SSN,
			   t.Last_Name,
			   t.First_Name,
           MAX(ISNULL(hemp.Updated_On, emp.Updated_On)) AS Updated_On
    INTO #previousEffectiveDate_w4fed
    FROM #effectivedate_w4fed t
        JOIN CapsPay.Eo_Eor_Employee_W4_Fed emp
            ON emp.Eor_Employee_Id = t.Eor_Employee_Id
		LEFT JOIN CapsPay.Eo_Eor_Employee_W4_Fed hemp 
			ON hemp.Eor_Employee_Id = emp.Eor_Employee_Id AND hemp.Is_Deleted = 0
				AND hemp.Effective_Date < emp.Effective_Date
    WHERE t.Updated_On > ISNULL(hemp.Updated_On,emp.Updated_On)
    GROUP BY t.Eor_Employee_Id,
			 t.SSN,
			 t.Last_Name,
			 t.First_Name;

				  DROP TABLE IF EXISTS #modifications_w4fed;
    CREATE TABLE #modifications_w4fed
    (
		ssn VARCHAR(10),
		lastName VARCHAR(50),
		firstName VARCHAR(50),
        eorEmployeeId INT,
        currentRecordTimeStamp DATETIME,
        PreviousRecordTimeStamp DATETIME,
        TableName VARCHAR(200),
        modifiedFieldName VARCHAR(200),
        CurrentfieldValue VARCHAR(500),
        PreviousfieldValue VARCHAR(500)
    );

    INSERT INTO #modifications_w4fed
    (
		ssn,
		lastName,
		firstName,
        eorEmployeeId,
        currentRecordTimeStamp,
        PreviousRecordTimeStamp,
        TableName,
        modifiedFieldName,
        CurrentfieldValue,
        PreviousfieldValue
    )

  SELECT p.SSN,
           p.Last_Name,
           p.First_Name,
           p.Eor_Employee_Id AS eorEmployeeId,
           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
           p.Updated_On AS PreviousRecordTimeStamp,
           'Employee W4Fed' AS TableName,
           'Filing Status' AS modifiedFieldName,
           CONVERT(   VARCHAR(500),
                      CASE
                          WHEN ISNULL(cemp.Filing_Status, hemp.Filing_Status) = 1 THEN
                              'Single'
                          WHEN ISNULL(cemp.Filing_Status, hemp.Filing_Status) = 2 THEN
                              'Married'
                          WHEN ISNULL(cemp.Filing_Status, hemp.Filing_Status) = 3 THEN
                              'Married Use Single Rate'
                          WHEN ISNULL(cemp.Filing_Status, hemp.Filing_Status) = 4 THEN
                              'Non-resident Alien'
                          WHEN ISNULL(cemp.Filing_Status, hemp.Filing_Status) = 5 THEN
                              'Single or Married filing separately'
                          WHEN ISNULL(cemp.Filing_Status, hemp.Filing_Status) = 6 THEN
                              'Married filing jointly or Qualifying widow(er)'
                          WHEN ISNULL(cemp.Filing_Status, hemp.Filing_Status) = 7 THEN
                              'Head of household'
                          ELSE
                              ' '
                      END
                  ) AS CurrentfieldValue,
           CONVERT(   VARCHAR(500),
                      CASE
                          WHEN hemp.Filing_Status = 1 THEN
                              'Single'
                          WHEN hemp.Filing_Status = 2 THEN
                              'Married'
                          WHEN hemp.Filing_Status = 3 THEN
                              'Married Use Single Rate'
                          WHEN hemp.Filing_Status = 4 THEN
                              'Non-resident Alien'
                          WHEN hemp.Filing_Status = 5 THEN
                              'Single or Married filing separately'
                          WHEN hemp.Filing_Status = 6 THEN
                              'Married filing jointly or Qualifying widow(er)'
                          WHEN hemp.Filing_Status = 7 THEN
                              'Head of household'
                          ELSE
                              ' '
                      END
                  ) AS PreviousfieldValue
    FROM #previousEffectiveDate_w4fed p
        JOIN CapsPay.Eo_Eor_Employee_W4_Fed hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_w4fed e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_W4_Fed cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.Filing_Status, '') != COALESCE(cemp.Filing_Status, hemp.Filing_Status, ''))
	UNION ALL
	SELECT 
	       p.SSN,
		   p.Last_Name,
		   p.First_Name,
		   p.Eor_Employee_Id AS eorEmployeeId,
           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
           p.Updated_On AS PreviousRecordTimeStamp,
           'Employee W4Fed' AS TableName,
           'Num Allowances' AS modifiedFieldName,
           CONVERT(VARCHAR, ISNULL(cemp.Num_Allowances, hemp.Num_Allowances)) AS CurrentfieldValue,
           CONVERT(VARCHAR, hemp.Num_Allowances) AS PreviousfieldValue
    FROM #previousEffectiveDate_w4fed p
        JOIN CapsPay.Eo_Eor_Employee_W4_Fed hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_w4fed e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_W4_Fed cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.Num_Allowances, '') != COALESCE(cemp.Num_Allowances, hemp.Num_Allowances, ''))
	UNION ALL
	SELECT 
	       p.SSN,
		   p.Last_Name,
		   p.First_Name,
		   p.Eor_Employee_Id AS eorEmployeeId,
	           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
	           p.Updated_On AS PreviousRecordTimeStamp,
	           'Employee W4Fed' AS TableName,
	           'Additional Wh' AS modifiedFieldName,
	           CONVERT(VARCHAR, ISNULL(cemp.Additional_Wh, hemp.Additional_Wh)) AS CurrentfieldValue,
	           CONVERT(VARCHAR, hemp.Additional_Wh) AS PreviousfieldValue
	    FROM #previousEffectiveDate_w4fed p
	        JOIN CapsPay.Eo_Eor_Employee_W4_Fed hemp
	            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
	               AND hemp.Updated_On = p.Updated_On
	        JOIN #effectivedate_w4fed e
	            ON e.Eor_Employee_Id = p.Eor_Employee_Id
	        JOIN CapsPay.Eo_Eor_Employee_W4_Fed cemp
	            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
	               AND e.Updated_On = cemp.Updated_On
	    WHERE (ISNULL(hemp.Additional_Wh, 0) != COALESCE(cemp.Additional_Wh, hemp.Additional_Wh,0))
	UNION ALL
    SELECT 
	       p.SSN,
		   p.Last_Name,
		   p.First_Name,
		   p.Eor_Employee_Id AS eorEmployeeId,
           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
           p.Updated_On AS PreviousRecordTimeStamp,
           'Employee W4Fed' AS TableName,
           'Is Fwt Exempt' AS modifiedFieldName,
           CONVERT(VARCHAR, ISNULL(cemp.Is_Fwt_Exempt, hemp.Is_Fwt_Exempt)) AS CurrentfieldValue,
           CONVERT(VARCHAR, hemp.Is_Fwt_Exempt) AS PreviousfieldValue
    FROM #previousEffectiveDate_w4fed p
        JOIN CapsPay.Eo_Eor_Employee_W4_Fed hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_w4fed e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_W4_Fed cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.Is_Fwt_Exempt,0) != COALESCE(cemp.Is_Fwt_Exempt, hemp.Is_Fwt_Exempt,0))
	UNION ALL
    SELECT 
	       p.SSN,
		   p.Last_Name,
		   p.First_Name,
		   p.Eor_Employee_Id AS eorEmployeeId,
           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
           p.Updated_On AS PreviousRecordTimeStamp,
           'Employee W4Fed' AS TableName,
           'Exempt Expiry' AS modifiedFieldName,
           CONVERT(VARCHAR, ISNULL(cemp.Exempt_Expiry, hemp.Exempt_Expiry)) AS CurrentfieldValue,
           CONVERT(VARCHAR, hemp.Exempt_Expiry) AS PreviousfieldValue
    FROM #previousEffectiveDate_w4fed p
        JOIN CapsPay.Eo_Eor_Employee_W4_Fed hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_w4fed e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_W4_Fed cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.Exempt_Expiry, '') != COALESCE(cemp.Exempt_Expiry, hemp.Exempt_Expiry, ''))
	UNION ALL
    SELECT 
	       p.SSN,
		   p.Last_Name,
		   p.First_Name,
		   p.Eor_Employee_Id AS eorEmployeeId,
           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
           p.Updated_On AS PreviousRecordTimeStamp,
           'Employee W4Fed' AS TableName,
           'Is Sui Res State' AS modifiedFieldName,
           CONVERT(VARCHAR, ISNULL(cemp.Is_Sui_Res_State, hemp.Is_Sui_Res_State)) AS CurrentfieldValue,
           CONVERT(VARCHAR, hemp.Is_Sui_Res_State) AS PreviousfieldValue
    FROM #previousEffectiveDate_w4fed p
        JOIN CapsPay.Eo_Eor_Employee_W4_Fed hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_w4fed e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_W4_Fed cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.Is_Sui_Res_State,0) != COALESCE(cemp.Is_Sui_Res_State, hemp.Is_Sui_Res_State,0))
	UNION ALL
    SELECT 
	       p.SSN,
		   p.Last_Name,
		   p.First_Name,
		   p.Eor_Employee_Id AS eorEmployeeId,
           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
           p.Updated_On AS PreviousRecordTimeStamp,
           'Employee W4Fed' AS TableName,
           'Is Specify Sui State' AS modifiedFieldName,
           CONVERT(VARCHAR, ISNULL(cemp.Is_Specify_Sui_State, hemp.Is_Specify_Sui_State)) AS CurrentfieldValue,
           CONVERT(VARCHAR, hemp.Is_Specify_Sui_State) AS PreviousfieldValue
    FROM #previousEffectiveDate_w4fed p
        JOIN CapsPay.Eo_Eor_Employee_W4_Fed hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_w4fed e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_W4_Fed cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.Is_Specify_Sui_State,0) != COALESCE(cemp.Is_Specify_Sui_State, hemp.Is_Specify_Sui_State,0))
	UNION ALL
	SELECT 
	       p.SSN,
		   p.Last_Name,
		   p.First_Name,
		   p.Eor_Employee_Id AS eorEmployeeId,
           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
           p.Updated_On AS PreviousRecordTimeStamp,
           'Employee W4Fed' AS TableName,
           'Res State' AS modifiedFieldName,
           CONVERT(VARCHAR, ISNULL(cemp.Res_State, hemp.Res_State)) AS CurrentfieldValue,
           CONVERT(VARCHAR, hemp.Res_State) AS PreviousfieldValue
    FROM #previousEffectiveDate_w4fed p
        JOIN CapsPay.Eo_Eor_Employee_W4_Fed hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_w4fed e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_W4_Fed cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.Res_State, '') != COALESCE(cemp.Res_State, hemp.Res_State, ''))
	UNION ALL
	SELECT 
	       p.SSN,
		   p.Last_Name,
		   p.First_Name,
		   p.Eor_Employee_Id AS eorEmployeeId,
           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
           p.Updated_On AS PreviousRecordTimeStamp,
           'Employee W4Fed' AS TableName,
           'Sui State' AS modifiedFieldName,
           CONVERT(VARCHAR, ISNULL(cemp.Sui_State, hemp.Sui_State)) AS CurrentfieldValue,
           CONVERT(VARCHAR, hemp.Sui_State) AS PreviousfieldValue
    FROM #previousEffectiveDate_w4fed p
        JOIN CapsPay.Eo_Eor_Employee_W4_Fed hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_w4fed e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_W4_Fed cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.Sui_State, '') != COALESCE(cemp.Sui_State, hemp.Sui_State, ''))
	UNION ALL
	SELECT 
	       p.SSN,
		   p.Last_Name,
		   p.First_Name,
		   p.Eor_Employee_Id AS eorEmployeeId,
           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
           p.Updated_On AS PreviousRecordTimeStamp,
           'Employee W4Fed' AS TableName,
           'Is Irs Status Lock' AS modifiedFieldName,
           CONVERT(VARCHAR, ISNULL(cemp.Is_Irs_Status_Lock, hemp.Is_Irs_Status_Lock)) AS CurrentfieldValue,
           CONVERT(VARCHAR, hemp.Is_Irs_Status_Lock) AS PreviousfieldValue
    FROM #previousEffectiveDate_w4fed p
        JOIN CapsPay.Eo_Eor_Employee_W4_Fed hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_w4fed e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_W4_Fed cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.Is_Irs_Status_Lock,0) != COALESCE(cemp.Is_Irs_Status_Lock, hemp.Is_Irs_Status_Lock,0))

	UNION ALL
	SELECT 
	       p.SSN,
		   p.Last_Name,
		   p.First_Name,
		   p.Eor_Employee_Id AS eorEmployeeId,
           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
           p.Updated_On AS PreviousRecordTimeStamp,
           'Employee W4Fed' AS TableName,
           'Updated By' AS modifiedFieldName,
           CONVERT(VARCHAR, ISNULL(usr.User_Id,'')) AS CurrentfieldValue,
           CONVERT(VARCHAR, husr.User_Id) AS PreviousfieldValue
    FROM #previousEffectiveDate_w4fed p
        JOIN CapsPay.Eo_Eor_Employee_W4_Fed hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_w4fed e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_W4_Fed cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
	  LEFT JOIN CapsPay.Sys_Security_User usr
	  ON usr.Security_User_Id = cemp.Updated_By AND usr.Is_Deleted = 0 
	    LEFT JOIN CapsPay.Sys_Security_User husr
	  ON husr.Security_User_Id = hemp.Updated_By AND husr.Is_Deleted = 0 
    WHERE (ISNULL(hemp.Updated_By, '') != COALESCE(cemp.Updated_By, hemp.Updated_By, ''))

	UNION ALL
	SELECT 
	       p.SSN,
		   p.Last_Name,
		   p.First_Name,
		   p.Eor_Employee_Id AS eorEmployeeId,
           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
           p.Updated_On AS PreviousRecordTimeStamp,
           'Employee W4Fed' AS TableName,
           'Is Multiple Jobs' AS modifiedFieldName,
           CONVERT(VARCHAR, ISNULL(cemp.Is_Multiple_Jobs, hemp.Is_Multiple_Jobs)) AS CurrentfieldValue,
           CONVERT(VARCHAR, hemp.Is_Multiple_Jobs) AS PreviousfieldValue
    FROM #previousEffectiveDate_w4fed p
        JOIN CapsPay.Eo_Eor_Employee_W4_Fed hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_w4fed e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_W4_Fed cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.Is_Multiple_Jobs, 0) != COALESCE(cemp.Is_Multiple_Jobs, hemp.Is_Multiple_Jobs, 0))
	UNION ALL
	SELECT 
	       p.SSN,
		   p.Last_Name,
		   p.First_Name,
		   p.Eor_Employee_Id AS eorEmployeeId,
           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
           p.Updated_On AS PreviousRecordTimeStamp,
           'Employee W4Fed' AS TableName,
           'Dependent Amounts' AS modifiedFieldName,
           CONVERT(VARCHAR, ISNULL(cemp.Dependent_Amounts, hemp.Dependent_Amounts)) AS CurrentfieldValue,
           CONVERT(VARCHAR, hemp.Dependent_Amounts) AS PreviousfieldValue
    FROM #previousEffectiveDate_w4fed p
        JOIN CapsPay.Eo_Eor_Employee_W4_Fed hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_w4fed e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_W4_Fed cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.Dependent_Amounts,0) != COALESCE(cemp.Dependent_Amounts, hemp.Dependent_Amounts,0))
	UNION ALL
	SELECT 
	       p.SSN,
		   p.Last_Name,
		   p.First_Name,
		   p.Eor_Employee_Id AS eorEmployeeId,
           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
           p.Updated_On AS PreviousRecordTimeStamp,
           'Employee W4Fed' AS TableName,
           'Other Income' AS modifiedFieldName,
           CONVERT(VARCHAR, ISNULL(cemp.Other_Income, hemp.Other_Income)) AS CurrentfieldValue,
           CONVERT(VARCHAR, hemp.Other_Income) AS PreviousfieldValue
    FROM #previousEffectiveDate_w4fed p
        JOIN CapsPay.Eo_Eor_Employee_W4_Fed hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_w4fed e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_W4_Fed cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.Other_Income,0) != COALESCE(cemp.Other_Income, hemp.Other_Income,0))
	UNION ALL
	SELECT 
	       p.SSN,
		   p.Last_Name,
		   p.First_Name,
		   p.Eor_Employee_Id AS eorEmployeeId,
           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
           p.Updated_On AS PreviousRecordTimeStamp,
           'Employee W4Fed' AS TableName,
           'Deductions' AS modifiedFieldName,
           CONVERT(VARCHAR, ISNULL(cemp.Deductions, hemp.Deductions)) AS CurrentfieldValue,
           CONVERT(VARCHAR, hemp.Deductions) AS PreviousfieldValue
    FROM #previousEffectiveDate_w4fed p
        JOIN CapsPay.Eo_Eor_Employee_W4_Fed hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_w4fed e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_W4_Fed cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.Deductions,0) != COALESCE(cemp.Deductions, hemp.Deductions,0))
	UNION ALL
	SELECT 
	       p.SSN,
		   p.Last_Name,
		   p.First_Name,
		   p.Eor_Employee_Id AS eorEmployeeId,
           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
           p.Updated_On AS PreviousRecordTimeStamp,
           'Employee W4Fed' AS TableName,
           'Is Current W4 Federal' AS modifiedFieldName,
           CONVERT(VARCHAR, ISNULL(cemp.Is_Current_W4_Federal, hemp.Is_Current_W4_Federal)) AS CurrentfieldValue,
           CONVERT(VARCHAR, hemp.Is_Current_W4_Federal) AS PreviousfieldValue
    FROM #previousEffectiveDate_w4fed p
        JOIN CapsPay.Eo_Eor_Employee_W4_Fed hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_w4fed e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_W4_Fed cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.Is_Current_W4_Federal,0) != COALESCE(cemp.Is_Current_W4_Federal, hemp.Is_Current_W4_Federal,0))
	UNION ALL
	SELECT 
	       p.SSN,
		   p.Last_Name,
		   p.First_Name,
		   p.Eor_Employee_Id AS eorEmployeeId,
           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
           p.Updated_On AS PreviousRecordTimeStamp,
           'Employee W4Fed' AS TableName,
           'Include GTL Income In FIT' AS modifiedFieldName,
           CONVERT(VARCHAR, ISNULL(cemp.Include_GTL_Income_In_FIT, hemp.Include_GTL_Income_In_FIT)) AS CurrentfieldValue,
           CONVERT(VARCHAR, hemp.Include_GTL_Income_In_FIT) AS PreviousfieldValue
    FROM #previousEffectiveDate_w4fed p
        JOIN CapsPay.Eo_Eor_Employee_W4_Fed hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_w4fed e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_W4_Fed cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.Include_GTL_Income_In_FIT,0) != COALESCE(cemp.Include_GTL_Income_In_FIT, hemp.Include_GTL_Income_In_FIT,0))
	UNION ALL
	SELECT 
	       p.SSN,
		   p.Last_Name,
		   p.First_Name,
		   p.Eor_Employee_Id AS eorEmployeeId,
           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
           p.Updated_On AS PreviousRecordTimeStamp,
           'Employee W4Fed' AS TableName,
           'Job Pension Total' AS modifiedFieldName,
           CONVERT(VARCHAR, ISNULL(cemp.Job_Pension_Total, hemp.Job_Pension_Total)) AS CurrentfieldValue,
           CONVERT(VARCHAR, hemp.Job_Pension_Total) AS PreviousfieldValue
    FROM #previousEffectiveDate_w4fed p
        JOIN CapsPay.Eo_Eor_Employee_W4_Fed hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_w4fed e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_W4_Fed cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.Job_Pension_Total,0) != COALESCE(cemp.Job_Pension_Total, hemp.Job_Pension_Total,0))
	
	SELECT * FROM (SELECT DISTINCT
               ssn AS ssn,
		       lastName,
			   firstName,
			   CONCAT(isnull((firstName), ''), ' ', isnull((lastName), '')) AS employeeName,
			   eorEmployeeId,
               currentRecordTimeStamp,
               PreviousRecordTimeStamp AS previousRecordTimeStamp,
               TableName AS tableName,
               modifiedFieldName,
               CurrentfieldValue AS currentfieldValue,
               PreviousfieldValue AS previousfieldValue
        FROM #modifications
		UNION ALL
        SELECT DISTINCT
			   ssn AS ssn,
		       lastName,
			   firstName,
			   CONCAT(isnull((firstName), ''), ' ', isnull((lastName), '')) AS employeeName,
               eorEmployeeMasterId,
               currentRecordTimeStamp,
               PreviousRecordTimeStamp AS previousRecordTimeStamp,
               TableName AS tableName,
               modifiedFieldName,
               CurrentfieldValue AS currentfieldValue,
               PreviousfieldValue AS previousfieldValue
        FROM #modifications_master
		UNION all
		SELECT DISTINCT
			   ssn AS ssn,
			   lastName,
			   firstName,
			   CONCAT(isnull((firstName), ''), ' ', isnull((lastName), '')) AS employeeName,
		       eorEmployeeId,
		       currentRecordTimeStamp,
		       PreviousRecordTimeStamp AS previousRecordTimeStamp,
		       TableName AS tableName,
		       modifiedFieldName,
		       CurrentfieldValue AS currentFieldValue,
		       PreviousfieldValue AS previousFieldValue
		FROM #modifications_address
			UNION all
		SELECT DISTINCT
			   ssn AS ssn,
			   lastName,
			   firstName,
			   CONCAT(isnull((firstName), ''), ' ', isnull((lastName), '')) AS employeeName,
		       eorEmployeeId,
		       currentRecordTimeStamp,
		       PreviousRecordTimeStamp AS previousRecordTimeStamp,
		       TableName AS tableName,
		       modifiedFieldName,
		       CurrentfieldValue AS currentFieldValue,
		       PreviousfieldValue AS previousFieldValue
		FROM #modifications_w4fed
		) AS a
		ORDER BY lastName,
		firstName

	END;
	IF (@P_OutPut=3)
	Begin
	DROP TABLE IF EXISTS #tmp_W9
	SELECT DISTINCT
			pb.Batch_Id,
               jsonarray.w9eorEmployeeId AS Eor_Employee_id,
               cpinp.Payroll_Input_Id,
			   jsonarray.w9SSN AS ssn,
			   jsonarray.w9eorEmployeeMasterId AS eorEmployeeMasterId
			   INTO  #tmp_W9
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
                w9SSN VARCHAR(10) '$.w9FormDto.ssn',
				w9eorEmployeeId INT '$.w9FormDto.eorEmployeeId',
				w9eorEmployeeMasterId INT '$.w9FormDto.eorEmployeeMasterId'
            ) AS jsonarray
        WHERE pb.Is_Deleted = 0
			  AND cpinp.Payroll_Input_Type ='UPDATE_W9_EMPLOYEE'
              AND pb.Batch_Id = @P_Batch_Id


		DROP TABLE IF EXISTS #effectivedate_w9from

		CREATE TABLE #effectivedate_w9from
			  (Eor_Employee_Id INT,
			   SSN VARCHAR(20),
			   Last_Name VARCHAR(55),
			   First_Name VARCHAR(55),
               Updated_On DATETIME,
			   Eor_Loan_Out_Corp_Id int )
	  
	  INSERT INTO #effectivedate_w9from
        SELECT DISTINCT
               emp.Eor_Employee_Id,
			   mas.SSN,
			   mas.Last_Name,
			   mas.First_Name,
			   empcorp.Updated_On AS Updated_On,
			   empcorp.Eor_Loan_Out_Corp_Id
      FROM #tmp_W9 t
              JOIN CapsPay.Eo_Eor_Employee emp
               ON emp.Eor_Employee_Id = t.eor_employee_id
			   AND emp.Employee_Type_Id=2
			   JOIN CapsPay.Eo_Eor_Employee_Master mas 
			   ON mas.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
			   JOIN CapsPay.Eo_Eor_Loan_Out_Corp empcorp
			   ON empcorp.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id
			   AND t.Payroll_Input_Id=empcorp.Last_Payroll_Input_Id;
			   
		
	  INSERT INTO #effectivedate_w9from
        SELECT DISTINCT
               emp.Eor_Employee_Id,
			   mas.SSN,
			   mas.Last_Name,
			   mas.First_Name,
               hempcorp.Updated_On AS Updated_On,
			   hempcorp.Eor_Loan_Out_Corp_Id
        FROM #tmp_w9 t
            JOIN CapsPay.Eo_Eor_Employee emp
                ON emp.Eor_Employee_Id = t.eor_employee_id
			JOIN CapsPay.Eo_Eor_Employee_Master mas 
			   ON mas.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
			JOIN CapsPay.Eo_Eor_Employee_Payment empm 
			   ON empm.Eor_Employee_Id = emp.Eor_Employee_Id
			JOIN   HIST.Eo_Eor_Loan_Out_Corp hempcorp
			   ON hempcorp.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id
			   AND hempcorp.Last_Payroll_Input_Id = emp.Last_Payroll_Input_Id
		 WHERE NOT EXISTS(SELECT 1
			   FROM #effectivedate_w9from e
			   WHERE e.eor_employee_id=t.Eor_Employee_id);


        DROP TABLE IF EXISTS #previousEffectiveDate_w9form;
        SELECT t.Eor_Employee_Id,
			   t.SSN,
			   t.Last_Name,
			   t.First_Name,
               MAX(ISNULL(hempcorp.Updated_On, empcorp.Updated_On)) AS Updated_On
       INTO #previousEffectiveDate_w9form
       FROM #effectivedate_w9from t
            JOIN CapsPay.Eo_Eor_Loan_Out_Corp empcorp
			    ON empcorp.Eor_Loan_Out_Corp_Id = t.Eor_Loan_Out_Corp_Id
            LEFT JOIN   HIST.Eo_Eor_Loan_Out_Corp hempcorp
				ON hempcorp.Eor_Loan_Out_Corp_Id = empcorp.Eor_Loan_Out_Corp_Id
       WHERE t.Updated_On > ISNULL(hempcorp.Updated_On, empcorp.Updated_On)
        GROUP BY t.Eor_Employee_Id,
				 t.SSN,
				 t.Last_Name,
			     t.First_Name;

		DROP TABLE IF EXISTS #modifications_w9form;
        CREATE TABLE #modifications_w9form
        ( 
			ssn VARCHAR(10),
			lastName VARCHAR(50),
			firstName VARCHAR(50),
            eorEmployeeId INT,
            currentRecordTimeStamp DATETIME,
            PreviousRecordTimeStamp DATETIME,
            TableName VARCHAR(200),
            modifiedFieldName VARCHAR(200),
            CurrentfieldValue VARCHAR(500),
            PreviousfieldValue VARCHAR(500)
        );

        INSERT INTO #modifications_w9form
        (
			ssn,
			lastName,
			firstName,
            eorEmployeeId,
            currentRecordTimeStamp,
            PreviousRecordTimeStamp,
            TableName,
            modifiedFieldName,
            CurrentfieldValue,
            PreviousfieldValue
        )
		SELECT DISTINCT
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
		       p.Eor_Employee_Id AS eorEmployeeId,
               FORMAT(ISNULL(cempcorp.Updated_On, hempcorp.Updated_On), 'MM/dd/yyyy hh:mm tt') AS currentRecordTimeStamp,
               FORMAT(p.Updated_On, 'MM/dd/yyyy hh:mm tt') AS PreviousRecordTimeStamp,
               'Employee Master' AS TableName,
               'Federal TIN/EIN' AS modifiedFieldName,
                ISNULL(cempcorp.Fed_Id, hempcorp.Fed_Id) AS CurrentfieldValue,
                hempcorp.Fed_Id AS PreviousfieldValue
        FROM #previousEffectiveDate_w9form p
            JOIN #effectivedate_w9from e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp cempcorp
				ON cempcorp.Eor_Loan_Out_Corp_Id = e.Eor_Loan_Out_Corp_Id
					AND cempcorp.Updated_On = e.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Loan_Out_Corp hempcorp
				ON hempcorp.Eor_Loan_Out_Corp_Id = e.Eor_Loan_Out_Corp_Id
				AND hempcorp.Updated_On=p.Updated_On
        WHERE (ISNULL(hempcorp.Fed_Id, '') != COALESCE(cempcorp.Fed_Id, hempcorp.Fed_Id, ''))
		UNION ALL
        SELECT DISTINCT
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
		       p.Eor_Employee_Id AS eorEmployeeId,
               FORMAT(ISNULL(cempcorp.Updated_On, hempcorp.Updated_On), 'MM/dd/yyyy hh:mm tt') AS currentRecordTimeStamp,
               FORMAT(p.Updated_On, 'MM/dd/yyyy hh:mm tt') AS PreviousRecordTimeStamp,
               'Employee Master' AS TableName,
               'Corporate Name' AS modifiedFieldName,
                ISNULL(cempcorp.Corp_Name, hempcorp.Corp_Name) AS CurrentfieldValue,
                hempcorp.Corp_Name AS PreviousfieldValue
        FROM #previousEffectiveDate_w9form p
            JOIN #effectivedate_w9from e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp cempcorp
				ON cempcorp.Eor_Loan_Out_Corp_Id = e.Eor_Loan_Out_Corp_Id
					AND cempcorp.Updated_On = e.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Loan_Out_Corp hempcorp
				ON hempcorp.Eor_Loan_Out_Corp_Id = e.Eor_Loan_Out_Corp_Id
				AND hempcorp.Updated_On=p.Updated_On
        WHERE (ISNULL(hempcorp.Corp_Name, '') != COALESCE(cempcorp.Corp_Name, hempcorp.Corp_Name, ''))
		UNION ALL
        SELECT DISTINCT
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
		       p.Eor_Employee_Id AS eorEmployeeId,
               FORMAT(ISNULL(cempcorp.Updated_On, hempcorp.Updated_On), 'MM/dd/yyyy hh:mm tt') AS currentRecordTimeStamp,
               FORMAT(p.Updated_On, 'MM/dd/yyyy hh:mm tt') AS PreviousRecordTimeStamp,
               'Employee Master' AS TableName,
               'Is Active' AS modifiedFieldName,
                ISNULL(IIF(cempcorp.Is_Active=1,'Active','Inactive'), IIF(hempcorp.Is_Active=1,'Active','Inactive')) AS CurrentfieldValue,
                IIF(hempcorp.Is_Active=1,'Active','Inactive') AS PreviousfieldValue
        FROM #previousEffectiveDate_w9form p
            JOIN #effectivedate_w9from e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp cempcorp
				ON cempcorp.Eor_Loan_Out_Corp_Id = e.Eor_Loan_Out_Corp_Id
					AND cempcorp.Updated_On = e.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Loan_Out_Corp hempcorp
				ON hempcorp.Eor_Loan_Out_Corp_Id = e.Eor_Loan_Out_Corp_Id
				AND hempcorp.Updated_On=p.Updated_On
        WHERE (ISNULL(hempcorp.Is_Active, 0) != COALESCE(cempcorp.Is_Active, hempcorp.Is_Active, 0))
		UNION ALL
        SELECT DISTINCT
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
		       p.Eor_Employee_Id AS eorEmployeeId,
               FORMAT(ISNULL(cempcorp.Updated_On, hempcorp.Updated_On), 'MM/dd/yyyy hh:mm tt') AS currentRecordTimeStamp,
               FORMAT(p.Updated_On, 'MM/dd/yyyy hh:mm tt') AS PreviousRecordTimeStamp,
               'Employee Master' AS TableName,
               'Address 1' AS modifiedFieldName,
                ISNULL(cempcorp.Addr_Line_1, hempcorp.Addr_Line_1) AS CurrentfieldValue,
                hempcorp.Addr_Line_1 AS PreviousfieldValue
        FROM #previousEffectiveDate_w9form p
            JOIN #effectivedate_w9from e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp cempcorp
				ON cempcorp.Eor_Loan_Out_Corp_Id = e.Eor_Loan_Out_Corp_Id
					AND cempcorp.Updated_On = e.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Loan_Out_Corp hempcorp
				ON hempcorp.Eor_Loan_Out_Corp_Id = e.Eor_Loan_Out_Corp_Id
				AND hempcorp.Updated_On=p.Updated_On
        WHERE (ISNULL(hempcorp.Addr_Line_1, '') != COALESCE(cempcorp.Addr_Line_1, hempcorp.Addr_Line_1, ''))
		UNION ALL
        SELECT DISTINCT
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
		       p.Eor_Employee_Id AS eorEmployeeId,
               FORMAT(ISNULL(cempcorp.Updated_On, hempcorp.Updated_On), 'MM/dd/yyyy hh:mm tt') AS currentRecordTimeStamp,
               FORMAT(p.Updated_On, 'MM/dd/yyyy hh:mm tt') AS PreviousRecordTimeStamp,
               'Employee Master' AS TableName,
               'City' AS modifiedFieldName,
                ISNULL(cempcorp.City, hempcorp.City) AS CurrentfieldValue,
                hempcorp.City AS PreviousfieldValue
        FROM #previousEffectiveDate_w9form p
            JOIN #effectivedate_w9from e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp cempcorp
				ON cempcorp.Eor_Loan_Out_Corp_Id = e.Eor_Loan_Out_Corp_Id
					AND cempcorp.Updated_On = e.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Loan_Out_Corp hempcorp
				ON hempcorp.Eor_Loan_Out_Corp_Id = e.Eor_Loan_Out_Corp_Id
				AND hempcorp.Updated_On=p.Updated_On
        WHERE (ISNULL(hempcorp.City, '') != COALESCE(cempcorp.City, hempcorp.City, ''))
		UNION ALL
        SELECT DISTINCT
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
		       p.Eor_Employee_Id AS eorEmployeeId,
               FORMAT(ISNULL(cempcorp.Updated_On, hempcorp.Updated_On), 'MM/dd/yyyy hh:mm tt') AS currentRecordTimeStamp,
               FORMAT(p.Updated_On, 'MM/dd/yyyy hh:mm tt') AS PreviousRecordTimeStamp,
               'Employee Master' AS TableName,
               'State' AS modifiedFieldName,
                ISNULL(cempcorp.State, hempcorp.State) AS CurrentfieldValue,
                hempcorp.State AS PreviousfieldValue
        FROM #previousEffectiveDate_w9form p
            JOIN #effectivedate_w9from e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp cempcorp
				ON cempcorp.Eor_Loan_Out_Corp_Id = e.Eor_Loan_Out_Corp_Id
					AND cempcorp.Updated_On = e.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Loan_Out_Corp hempcorp
				ON hempcorp.Eor_Loan_Out_Corp_Id = e.Eor_Loan_Out_Corp_Id
				AND hempcorp.Updated_On=p.Updated_On
        WHERE (ISNULL(hempcorp.State, '') != COALESCE(cempcorp.State, hempcorp.State, ''))
		UNION ALL
        SELECT DISTINCT
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
		       p.Eor_Employee_Id AS eorEmployeeId,
               FORMAT(ISNULL(cempcorp.Updated_On, hempcorp.Updated_On), 'MM/dd/yyyy hh:mm tt') AS currentRecordTimeStamp,
               FORMAT(p.Updated_On, 'MM/dd/yyyy hh:mm tt') AS PreviousRecordTimeStamp,
               'Employee Master' AS TableName,
               'Country' AS modifiedFieldName,
                ISNULL(cempcorp.Country, hempcorp.Country) AS CurrentfieldValue,
                hempcorp.Country AS PreviousfieldValue
        FROM #previousEffectiveDate_w9form p
            JOIN #effectivedate_w9from e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp cempcorp
				ON cempcorp.Eor_Loan_Out_Corp_Id = e.Eor_Loan_Out_Corp_Id
					AND cempcorp.Updated_On = e.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Loan_Out_Corp hempcorp
				ON hempcorp.Eor_Loan_Out_Corp_Id = e.Eor_Loan_Out_Corp_Id
				AND hempcorp.Updated_On=p.Updated_On
        WHERE (ISNULL(hempcorp.Country, '') != COALESCE(cempcorp.Country, hempcorp.Country, ''))
		UNION ALL
        SELECT DISTINCT
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
		       p.Eor_Employee_Id AS eorEmployeeId,
               FORMAT(ISNULL(cempcorp.Updated_On, hempcorp.Updated_On), 'MM/dd/yyyy hh:mm tt') AS currentRecordTimeStamp,
               FORMAT(p.Updated_On, 'MM/dd/yyyy hh:mm tt') AS PreviousRecordTimeStamp,
               'Employee Master' AS TableName,
               'ZIP' AS modifiedFieldName,
                ISNULL(cempcorp.Zip, hempcorp.Zip) AS CurrentfieldValue,
                hempcorp.Zip AS PreviousfieldValue
        FROM #previousEffectiveDate_w9form p
            JOIN #effectivedate_w9from e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp cempcorp
				ON cempcorp.Eor_Loan_Out_Corp_Id = e.Eor_Loan_Out_Corp_Id
					AND cempcorp.Updated_On = e.Updated_On
            LEFT JOIN   HIST.Eo_Eor_Loan_Out_Corp hempcorp
				ON hempcorp.Eor_Loan_Out_Corp_Id = e.Eor_Loan_Out_Corp_Id
				AND hempcorp.Updated_On=p.Updated_On
        WHERE (ISNULL(hempcorp.Zip, '') != COALESCE(cempcorp.Zip, hempcorp.Zip, ''))

		SELECT 
		ssn AS ssn,
		lastName,
		firstName,
		CONCAT(isnull((firstName), ''), ' ', isnull((lastName), '')) AS employeeName,
		eorEmployeeId,
		currentRecordTimeStamp,
		PreviousRecordTimeStamp AS previousRecordTimeStamp,
		TableName AS tableName,
		modifiedFieldName,
		CurrentfieldValue  AS currentfieldValue,
		PreviousfieldValue AS previousfieldValue
		FROM #modifications_w9form
		ORDER BY lastName,
		firstName

	END;

    DROP TABLE IF EXISTS #tmp;
    DROP TABLE IF EXISTS #effectivedate;
    DROP TABLE IF EXISTS #previousEffectiveDate;
    DROP TABLE IF EXISTS #modifications;
    DROP TABLE IF EXISTS #tmp_master;
    DROP TABLE IF EXISTS #effectivedate_master;
    DROP TABLE IF EXISTS #previousEffectiveDate_master;
    DROP TABLE IF EXISTS #modifications_master;
	DROP TABLE IF EXISTS #tmp_address;
    DROP TABLE IF EXISTS #effectivedate_address;
    DROP TABLE IF EXISTS #previousEffectiveDate_address;
    DROP TABLE IF EXISTS #modifications_address;
	DROP TABLE IF EXISTS #previousEffectiveDate_address_mailing;
	DROP TABLE IF EXISTS #effectivedate_address_mailing;
    DROP TABLE IF EXISTS #tmp_DD;
    DROP TABLE IF EXISTS #effectivedate_DDfrom;
    DROP TABLE IF EXISTS #previousEffectiveDate_DDform;
	DROP TABLE IF EXISTS #modifications_DDform;
	DROP TABLE IF EXISTS #tmp_W9;
	DROP TABLE IF EXISTS #effectivedate_w9from;
	DROP TABLE IF EXISTS #previousEffectiveDate_w4fed;
	DROP TABLE IF EXISTS #modifications_w9form;
	
	
END;
GO
PRINT N'Altering [CapsPay].[rp_timecard_review_log]'
GO

ALTER PROCEDURE [CapsPay].[rp_timecard_review_log]
    @P_Batch_Id BIGINT,
    @P_Report_Id INT -- 0 -Review Log, 1 - DD Log, 2 - Log
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN
    IF (@P_Report_Id = 0)
    BEGIN
        WITH fileUploadLog
        AS (SELECT frl.Source_Id AS batchId,
                   SUBSTRING(
                                fi.Upload_File_Name,
                                1,
                                LEN(fi.Upload_File_Name) - 9 - LEN(CONVERT(VARCHAR(100), @P_Batch_Id)) - 1
                            ) AS Upload_File_Name,
                   frl.Process_Type AS step,
                   frl.Process_Start_Time AS process_End_time,
                   LAG(frl.Process_Start_Time) OVER (PARTITION BY fi.Batch_Id,
                                                                  SUBSTRING(
                                                                               fi.Upload_File_Name,
                                                                               1,
                                                                               LEN(fi.Upload_File_Name) - 9
                                                                               - LEN(CONVERT(VARCHAR(100), @P_Batch_Id))
                                                                               - 1
                                                                           ),
                                                                  fi.File_Input_Id
                                                     ORDER BY frl.File_Review_Log_Id
                                                    ) AS Process_Start_Time,
                   frl.Updated_By AS Created_by,
                   frl.File_Review_Log_Id,
                   fi.File_Input_Id,
                   fi.File_Type
            FROM CapsPay.File_Review_Log frl WITH (NOLOCK)
                JOIN CapsPay.File_Input fi WITH (NOLOCK)
                    ON fi.File_Input_Id = frl.File_Input_Id
            WHERE frl.Source_Type = 'batch'
                  AND fi.File_Type = 'TIMECARD_REVIEW'
                  AND frl.Source_Id = @P_Batch_Id
                  AND
                  (frl.Process_Type NOT LIKE ('%DD Comments%')
                  AND frl.Process_Type NOT LIKE ('%DD Review Required%')
                  AND frl.Process_Type NOT LIKE ('%DD Skipped%')
                  AND frl.Process_Type NOT LIKE ('%DD Validation%')
                  AND frl.Process_Type NOT LIKE ('%Terminating DD%')
                  AND frl.Process_Type NOT LIKE ('%DD Skipped%')
                  AND frl.Process_Type NOT LIKE ('%DD Completed%')
                  AND frl.Process_Type NOT LIKE ('%W9 Create Comments%')
                  AND frl.Process_Type NOT LIKE ('%W9 Create Skipped:%')
                  AND frl.Process_Type NOT LIKE ('%W9 Create Validation%')
                  AND frl.Process_Type NOT LIKE ('%W9 Update Comments%')
                  AND frl.Process_Type NOT LIKE ('%W9 Update Skipped:%')
				  AND frl.Process_Type NOT LIKE ('%W9 Update Validation%')
                  ))
        SELECT fl.Upload_File_Name AS Upload_File_Name,
               fl.step,
               fl.Process_Start_Time,
               fl.process_End_time,
               ISNULL(DATEDIFF(SECOND, fl.Process_Start_Time, fl.process_End_time), 0) AS elapsedTimeInSec,
               fl.Created_by,
               sysusr.User_Id
        FROM fileUploadLog fl
            LEFT JOIN CapsPay.Sys_Security_User sysusr WITH (NOLOCK)
                ON sysusr.Security_User_Id = fl.Created_by
        ORDER BY fl.Upload_File_Name,
                 fl.File_Input_Id,
                 fl.File_Review_Log_Id;
    END;


    ELSE IF (@P_Report_Id = 1)
    BEGIN
        DROP TABLE IF EXISTS #tmp_fileUploadDDLog;
        CREATE TABLE #tmp_fileUploadDDLog
        (
            Source_Id BIGINT,
            Process_Type VARCHAR(500),
            SSN VARCHAR(12),
			fedid VARCHAR(12),
            last_NAME VARCHAR(50),
            First_Name VARCHAR(50)
        );
        INSERT INTO #tmp_fileUploadDDLog
        (
            Source_Id,
            Process_Type,
            SSN,
			fedid,
            last_NAME,
            First_Name
        )
        SELECT fl.Source_Id,
               IIF(fl.Process_Type LIKE '%SSN%',SUBSTRING(fl.Process_Type, 1, PATINDEX('%| SSN : %', fl.Process_Type)),SUBSTRING(fl.Process_Type, 1, PATINDEX('%| FedId : %', fl.Process_Type))) AS Process_Type,
               IIF(fl.Process_Type LIKE '%SSN%',CONCAT('XXX-XX-', SUBSTRING(fl.Process_Type, PATINDEX('%SSN : %', fl.Process_Type) + 6, 4)),'') AS SSN,
			   IIF(fl.Process_Type LIKE '%FedId%',CONCAT('XXX-XX-', SUBSTRING(fl.Process_Type, PATINDEX('%FedId : %', fl.Process_Type) + 8, 4)),'') AS fedid,
               SUBSTRING(
                            fl.Process_Type,
                            (PATINDEX('%LastName : %', fl.Process_Type) + 11),
                            (PATINDEX('%| FirstName%', fl.Process_Type)
                             - (PATINDEX('%LastName : %', fl.Process_Type) + 11)
                            )
                        ) AS last_NAME,
               SUBSTRING(
                            fl.Process_Type,
                            PATINDEX('%FirstName%', fl.Process_Type) + 11,
                            (LEN(fl.Process_Type) - PATINDEX('% FirstName%', fl.Process_Type))
                        ) AS First_Name
        FROM CapsPay.File_Review_Log fl
        WHERE fl.Source_Id = @P_Batch_Id
              AND
              (
                  fl.Process_Type LIKE ('%DD Comments%')
                  OR fl.Process_Type LIKE ('%DD Review Required%')
                  OR fl.Process_Type LIKE ('%DD Skipped%')
                  OR fl.Process_Type LIKE ('%DD Validation%')
                  OR fl.Process_Type LIKE ('%Terminating DD%')
                  OR fl.Process_Type LIKE ('%DD Skipped%')
                  OR fl.Process_Type LIKE ('%DD Completed%')
              )
        ORDER BY Process_Start_Time;

        SELECT Source_Id AS Batch_id,
               Process_Type AS step,
			   CASE WHEN SSN =''
			   THEN
               fedid
			   WHEN fedid =''
			   THEN SSN
			   ELSE
               CONCAT(ssn ,' / ',fedid)
			   END
			   AS SSN,
               last_NAME,
               First_Name
        FROM #tmp_fileUploadDDLog
        ORDER BY SSN;
    END;

    ELSE IF (@P_Report_Id = 2)
    BEGIN
        DROP TABLE IF EXISTS #tmp_fileUploadw9Log;
        CREATE TABLE #tmp_fileUploadw9Log
        (
            Source_Id BIGINT,
            Process_Type VARCHAR(500),
            SSN VARCHAR(12),
            last_NAME VARCHAR(50),
            First_Name VARCHAR(50)
        );
        INSERT INTO #tmp_fileUploadw9Log
        (
            Source_Id,
            Process_Type,
            SSN,
            last_NAME,
            First_Name
        )
        SELECT DISTINCT
               fl.Source_Id,
               SUBSTRING(fl.Process_Type, 1, PATINDEX('%| SSN : %', fl.Process_Type)) AS Process_Type,
               CONCAT('XXX-XX-', SUBSTRING(fl.Process_Type, PATINDEX('%SSN : %', fl.Process_Type) + 6, 4)) AS SSN,
               SUBSTRING(
                            fl.Process_Type,
                            (PATINDEX('%LastName : %', fl.Process_Type) + 11),
                            (PATINDEX('%| FirstName%', fl.Process_Type)
                             - (PATINDEX('%LastName : %', fl.Process_Type) + 11)
                            )
                        ) AS last_NAME,
               SUBSTRING(
                            fl.Process_Type,
                            PATINDEX('%FirstName%', fl.Process_Type) + 11,
                            (LEN(fl.Process_Type) - PATINDEX('% FirstName%', fl.Process_Type))
                        ) AS First_Name
        FROM CapsPay.File_Review_Log fl
        WHERE fl.Source_Id = @P_Batch_Id
              AND
              (
                  fl.Process_Type LIKE ('%W9 Create Comments%')
                  OR fl.Process_Type LIKE ('%W9 Create Skipped:%')
                  OR fl.Process_Type LIKE ('%W9 Create Validation%')
                  OR fl.Process_Type LIKE ('%W9 Update Comments%')
                  OR fl.Process_Type LIKE ('%W9 Update Skipped:%')
				  OR fl.Process_Type LIKE ('%W9 Update Validation%')
              );

        SELECT Source_Id AS Batch_id,
               Process_Type AS step,
               SSN,
               last_NAME,
               First_Name
        FROM #tmp_fileUploadw9Log
        ORDER BY SSN;
    END;

END;
GO
PRINT N'Altering [CapsPay].[usp_htg_get_timecard_details_list]'
GO

ALTER PROCEDURE [CapsPay].[usp_htg_get_timecard_details_list] @P_Tch_Id   BIGINT,
                                                               @P_Batch_Id BIGINT
AS 
   BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      BEGIN TRY
          IF @P_Tch_Id = 0
             AND @P_Batch_Id = 0
            RETURN;

			DROP TABLE IF EXISTS #tmp_tch
			CREATE TABLE #tmp_tch
			(rate_units VARCHAR(3),
       pay_rate DECIMAL(16,6),
       hourly_pay_rate DECIMAL(16,6),
			 Occupation_Id INT,
			 Timecard_Header_Id BIGINT,
			 Batch_Id BIGINT,
			 Project_Employee_Id INT,
			 Last_Name VARCHAR(200),
			 First_Name VARCHAR(200),
			 Eor_Employee_Id INT,
			 ssn VARCHAR(20))

			IF(ISNULL(@P_Tch_Id,0)!=0)
			BEGIN
			INSERT INTO #tmp_tch
			(
			    rate_units,
			    pay_rate,
			    hourly_pay_rate,
			    Occupation_Id,
			    Timecard_Header_Id,
			    Batch_Id,
				Project_Employee_Id,
				Last_Name,
				First_Name,
				Eor_Employee_Id,
				ssn
			)
			SELECT rate_units,
			    pay_rate,
			    hourly_pay_rate,
			    Occupation_Id,
			    Timecard_Header_Id,
			    Batch_Id,
				Project_Employee_Id,
				Last_Name,
				First_Name,
				Eor_Employee_Id,
				ssn
			FROM CapsPay.Tc_Timecard_Header tch
			WHERE tch.Timecard_Header_Id=@P_Tch_Id
			END
			ELSE
      BEGIN
			INSERT INTO #tmp_tch
			(
			    rate_units,
			    pay_rate,
			    hourly_pay_rate,
			    Occupation_Id,
			    Timecard_Header_Id,
			    Batch_Id,
				Project_Employee_Id,
				Last_Name,
				First_Name,
				Eor_Employee_Id,
				ssn
			)
			SELECT rate_units,
			    pay_rate,
			    hourly_pay_rate,
			    Occupation_Id,
			    Timecard_Header_Id,
			    Batch_Id,
				Project_Employee_Id,
				Last_Name,
				First_Name,
				Eor_Employee_Id,
				ssn
			FROM CapsPay.Tc_Timecard_Header tch
			WHERE tch.Batch_Id=@P_Batch_Id
            AND tch.Is_Deleted=0
			END;

			DROP TABLE IF EXISTS #employeeinfo;
			SELECT projemp.Project_Employee_Id,
			       NULL AS eor_loan_out_corp_id,
			       NULL AS employee_type_id,
			       NULL AS Agent_Id,
				   projemp.Agent_Id AS projAgentId,
			       NULL AS Is_Pay_To_Agent,
				   projemp.Is_Pay_To_Agent AS projIsPayToAgent,
			       COALESCE(clemp.last_name,tch.last_name) AS lastName,
             COALESCE(clemp.first_name,tch.first_name) AS firstName,
					   COALESCE(tch.Eor_Employee_Id,clemp.Eor_Employee_Id) AS eorEmployeeId,
					   ISNULL(clemp.ssn,tch.ssn) AS ssn,
             projemp.is_overtime_exempt,
             projemp.is_restrict_to_8_per_day,
             projemp.is_allow_pay_below_scale,
             projemp.is_on_producer_week,
             projemp.employee_id,
             Projemp.schedule_id,
             projemp.update_count,
             projemp.contract_id,
             projemp.hire_location_id,
             projemp.wcomp_type_code,
             ISNULL(projemp.Is_Draft,0) AS isPEDraft,
             ISNULL(clemp.Is_Draft,0) AS isCEDraft
				   INTO #employeeinfo
			FROM #tmp_tch tch
			JOIN CapsPay.Em_Project_Employee projemp ON projemp.Project_Employee_Id = tch.Project_Employee_Id AND projemp.Is_Deleted=0
			JOIN CapsPay.Em_Employee clemp ON clemp.Employee_Id = projemp.Employee_Id AND clemp.Is_Deleted=0

			UPDATE clemp SET lastname=COALESCE(empm.last_name,clemp.lastname),
						     clemp.firstName=COALESCE(empm.First_name,clemp.firstName) ,
					         clemp.eorEmployeeId=COALESCE(clemp.eorEmployeeId,emp.eor_employee_id),
								clemp.eor_loan_out_corp_id = emp.eor_loan_out_corp_id,
								clemp.employee_type_id = emp.employee_type_id,
								clemp.Agent_Id = emp.Agent_Id,
								clemp.Is_Pay_To_Agent = emp.Is_Pay_To_Agent
			FROM #employeeinfo clemp
			JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = clemp.eorEmployeeId AND emp.Is_Deleted=0
			JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id AND empm.Is_Deleted=0

			DROP TABLE IF EXISTS #tmp_occ
			SELECT occ.schedule_occupation_id AS contractUnionScheduleOccupationId,
                          occ.distant_pay_rate AS distantPayRate,
                          occ.distant_hourly_pay_rate AS distantHourlyPayRate,
                          occ.distant_guarantee_days AS distantGuaranteeDays,
                          occ.distant_guarantee_hours AS distantGuaranteeHours,
                          occ.distant_hourly_ot_rate AS distantHourlyOtRate,
						              occ.update_count AS occUpdateCount,
                          occ.tk1_default ,
                          occ.tk2_default ,
                          occ.tk3_default ,
                          occ.tk4_default ,
                          occ.tk5_default ,
                          occ.tk6_default ,
                          occ.tk7_default ,
                          occ.tk8_default ,
                          occ.tk9_default ,
                          occ.tk10_default,
						              COALESCE(Tch.rate_units, occ.rate_units) AS rateUnit,
                          COALESCE(Tch.pay_rate, occ.pay_rate) AS payRate,
                          COALESCE(Tch.hourly_pay_rate, occ.hourly_pay_rate) AS hourlyPayRate,
						              occ.ot_premium_based_on,
						              occ.guarantee_hours,
						              occ.hourly_ot_rate,
						              occ.min_call_hrs,
						              occ.guarantee_days,
						              COALESCE(occ.prod_fee, 0.00) AS prodFee,
                          COALESCE(occ.prod_fee_cap, 0.00) AS prodFeeCap,
                          COALESCE(occ.distant_prod_fee, 0.00) AS distantProdFee,
                          COALESCE(occ.distant_prod_fee_cap, 0.00) AS distantProdFeeCap,
                          COALESCE(occ.prod_fee_units, '') AS prodFeeUnits,
						              occ.Occupation_Id
						              INTO #tmp_occ
			                   FROM #tmp_tch tch
			            JOIN CapsPay.Em_Occupation occ ON occ.Occupation_Id = tch.Occupation_Id AND occ.Is_Deleted=0
			IF NOT EXISTS (SELECT 1 FROM CapsPay.Tc_Timecard_Header
			WHERE  Timecard_Header_Id =@P_Tch_Id AND Is_Deleted =0 AND Tc_Automation_Tracking_Id IS NOT NULL)

			BEGIN
          -----Results
          SELECT          DISTINCT
                          COALESCE(Tch.timecard_header_id, -1) AS timecardHeaderId,
                          tch.timecard_header_adjusted_from_id AS timecardHeaderAdjustedFromId,
                          ISNULL(tch.is_flagged, 0) AS isFlagged,
                          ISNULL(tcha.is_negative_adjustment, 0) AS isNegativeAdjustment,
                          ISNULL(pb.is_allow_walking_meals, 0) AS isAllowWalkingMeals,
                          ISNULL(pb.is_suppress_reg_pay, 0) AS isSuppressRegPay,
                          COALESCE(pb.default_work_zone, '') AS defaultWorkZone,
                          COALESCE(pb.is_default_on_prod, 0) AS isDefaultOnProd,
                          ISNULL(pb.is_travel_at_ot_prem_rate, 0) AS isTravelAtOTPremRate,
                          ISNULL(pb.is_ignore_premium_ot, 0) AS isIgnorePremiumOT,
                          ISNULL(un.is_allow_ot_premium, 0) AS isAllowPremiumOT,
                          pb.work_start_date AS workStartDate,
                          pb.batch_status AS batchStatus,
                          pb.batch_type AS batchType,
                          COALESCE(pb.due_date, CAST(CONVERT(VARCHAR, GETDATE(), 10) AS DATE)) AS dueDate,
                          emp.lastname, 
                          emp.firstname,
                          emp.ssn,
                          emp_type.employee_type AS employeeTypeName,
                          CONCAT(COALESCE(emp_addr.addr_line_1, ''), ' ', COALESCE(emp_addr.addr_line_2, ''), ' ', COALESCE(emp_addr.city, ''), ' ', COALESCE(emp_addr.state, ''), ' ',
                          COALESCE(emp_addr.zip, '')
                          ) fullAddress,
                          IIF(tch_cont.is_apply_producers_week = 1,ISNULL(proj_emp.is_on_producer_week, 0),0) AS isOnProducerWeek,
                          proj.start_of_producers_week AS startOfProducersWeek,
                          ISNULL(proj_emp.is_overtime_exempt, 0) AS isOvertimeExempt,
                          ISNULL(proj_emp.is_restrict_to_8_per_day, 0) AS restrictTo8PerDay,
                          ISNULL(proj_emp.is_allow_pay_below_scale, 0) AS isAllowPayBelowScale,
                          COALESCE(hire_loc.hire_location_name, '') AS hireLocationName,
                          tch.batch_id AS batchId,
                          proj_emp.project_id AS projectId,
                          tch.project_employee_id AS projectEmployeeId,
                          proj_emp.employee_id AS employeeId,
                          tch.occupation_id AS occupationId,
                          COALESCE(scale_rate.scale_rate, 0.000000) AS scaleRate,
                          scale_rate.rate_units AS scaleRateUnit,
                          ISNULL(CONVERT(VARCHAR, scale_rate.hourly_scale_rate), 0) AS hourlyScaleRate,
                          COALESCE(un_cont.union_contract_id, 0) AS contractUnionId,
                          proj_emp.schedule_id AS scheduleId,
                          occ.contractUnionScheduleOccupationId,
                          occ.distantPayRate,
                          occ.distantHourlyPayRate,
                          occ.distantGuaranteeDays,
                          occ.distantGuaranteeHours,
                          occ.distantHourlyOtRate,
                          proj_emp.update_count AS projectEmployeeUpdateCount,
                          occ.occUpdateCount,
                          proj.proj_name AS projectName,
                          cont_type.contract_type AS contractType,
                          COALESCE(proj_cat.project_category, '') AS projectCategory,
                          COALESCE(proj_sr.project_special_rule, '') AS projectSpecialRule,
                          budget_type.budget_type AS budgetType,
                          proj.client_id AS clientId,
                          ISNULL(proj.is_option_to_waive_mp, 0) AS isOptionToWaiveMp,
                          ISNULL(cont.is_gold_time_supported, 0) AS isGoldTimeSuppoted,
                          ISNULL(cont.is_prev_wk_consec_days, 0) AS isPrevWkConsecDays,
                          ISNULL(cont.is_sunday_is_day_7, 0) AS isSundayIsDay7,
                          ISNULL(cont.is_calc_fringes, 0) AS isCalcFringes,
                          ISNULL(cont.is_hire_locations_not_required, 0) AS isRequiredHireLocation,
                          ISNULL(cont.is_same_bump_on_premium_day, 0) AS isSameBumpOnPremiumDay,
                          COALESCE(cont.is_force_prem_ot_based_10, 0) AS isForcePremOtBased10,
                          cont.ot_rounding_mins AS otRoundingMinutes,
                          COALESCE(cont.is_ndb_allowed, 0) AS isNdbAllowed,
                          ISNULL(cont.is_half_day_allowed, 0) AS isHalfDayAllowed,
                          ISNULL(proj.is_force_zero_scale, 0) AS isForceToZeroScale,
                          dept.department_name AS amDepartment,
                          ISNULL(Cl.is_calc_taxes, 0) AS isClientCalcTax,
                          COALESCE(Cl.is_unlock_comm_occ_pay_rates, 0) AS isUnlockCommOccPayRates,
                          Cl.time_card_sow AS timecardSOW,
                          ISNULL(Cl.is_use_costcode_mapping, 0) AS isUseCostcodeMapping,
                          Cl.ignore_premium_ot AS isIgnorePremiumOT,
                          Cl_type.client_type AS clientType,
                          COALESCE(sched.schedule_code, '') AS scheduleCode,
                          COALESCE(sched.weekly_cap, 0.00) AS weeklyCap,
                          COALESCE(sched.sum_to_total, '') AS sumToTotal,
                          COALESCE(sched.is_pay_prod_fee, 0) AS isPayProdFee,
                          COALESCE(sched.is_scale_ot_ind, 0) AS isScaleOT,
                          COALESCE(sched.is_hide_guarantee_hrs, 0) AS isHideGuaranteedHours,
                          COALESCE(sched.is_pay_at_scale_rate, 0) AS isPayAtScaleRate,
                          COALESCE(sched.is_venue_high_time, 0) AS isVenueHighTime,
                          COALESCE(sched.is_venue_rigging_time, 0) AS isVenueRiggingTime,
                          COALESCE(sched.is_venue_const_time, 0) AS isVenueConstructTime,
                          COALESCE(sched.is_venue_loading_time, 0) AS isVenueLoadingTime,
                          COALESCE(sched.is_venue_maint_costcode_time, 0) AS isVenueMaintCostcodeTime,
                          COALESCE(sched.venue_maint_costcode_value, 0) AS venueMaintCostcodeValue,
                          COALESCE(sched.is_venue_job_title_day_split, 0) AS isVenueJobTitleDaySplit,
                          COALESCE(sched.is_pay_2nd_meal, 0) AS isPay2ndMeal,
                          COALESCE(sched.is_pay_wkly_unworked_hrs_at_1x, 0) AS isPayWklyUnWorkedHrsAt1x,
                          COALESCE(sched.is_auto_apply_wrap_grace, 0) AS isAutoApplyWrapGrace,
                          COALESCE(sched.is_suppress_daily_guar_for_wkly, 0) AS isSuppressDailyGuarForWkly,
                          COALESCE(sched.is_display_mp_msg, 0) AS isDisplayMpMsg,
                          COALESCE(sched.is_suppress_mp_waived_msg, 0) AS isSuppressMpWaivedMsg,
                          COALESCE(sched.is_stay_on_day7_until_break, 0) AS isStayOnDay7UntilBreak,
                          COALESCE(sched.is_one_idle_breaks_wk, 0) AS isOneIdleBreaksWeek,
                          COALESCE(sched.is_hide_drive_time, 0) AS isHideDriveTime,
                          IIF(cont.is_hide_unpaid_travel = 1
                               OR sched.is_hide_unpaid_travel = 1, 1, 0) AS isHideUnpaidTravel,
                          COALESCE(sched_occ.is_calc_prod_fee, 0) AS isCalcProdFee,
                          CASE
                            WHEN (COALESCE(tch_tc_type.timecard_type, '') != 'HRC') THEN
                              COALESCE(sched_tc_type.timecard_type, '')
                            ELSE
                              COALESCE(tch_tc_type.timecard_type, sched_tc_type.timecard_type, '')
                          END AS timecardType,
                          Tch.timecard_type_id AS timecardTypeId,
                          COALESCE(tch_prev_tc_type.timecard_type, '') AS prevTimecardType,
                          Tch.prev_timecard_type_id AS prevTimecardTypeId,
                          CASE
                            WHEN COALESCE(sched_tc_type.timecard_type, tch_tc_type.timecard_type, '') = '1DSAG' THEN
                              COALESCE(pb_loc.loc_name, '')
                            ELSE
                              COALESCE(tch_loc.loc_name, pb_loc.loc_name, '')
                          END AS workLocation,
                          CASE
                            WHEN COALESCE(sched_tc_type.timecard_type, tch_tc_type.timecard_type, '') = '1DSAG' THEN
                              COALESCE(pb_loc.loc_state, '')
                            ELSE
                              COALESCE(tch_loc.loc_state, pb_loc.loc_state, '')
                          END AS workstate,
                          CASE
                            WHEN COALESCE(sched_tc_type.timecard_type, tch_tc_type.timecard_type, '') = '1DSAG' THEN
                              COALESCE(pb_loc.country, '')
                            ELSE
                              COALESCE(tch_loc.country, pb_loc.country, '')
                          END AS workCountry,
                          COALESCE(Tch_tk.tk1_val, occ.tk1_default) AS tk1Value,
                          COALESCE(Tch_tk.tk2_val, occ.tk2_default) AS tk2Value,
                          COALESCE(Tch_tk.tk3_val, occ.tk3_default) AS tk3Value,
                          COALESCE(Tch_tk.tk4_val, occ.tk4_default) AS tk4Value,
                          COALESCE(Tch_tk.tk5_val, occ.tk5_default) AS tk5Value,
                          COALESCE(Tch_tk.tk6_val, occ.tk6_default) AS tk6Value,
                          COALESCE(Tch_tk.tk7_val, occ.tk7_default) AS tk7Value,
                          COALESCE(Tch_tk.tk8_val, occ.tk8_default) AS tk8Value,
                          COALESCE(Tch_tk.tk9_val, occ.tk9_default) AS tk9Value,
                          COALESCE(Tch_tk.tk10_val, occ.tk10_default) AS tk10Value,
                          COALESCE(Tch.client_prod_job_num_id, COALESCE(pb.client_prod_job_num_id, '')) AS clientProductionJobNumberId,
                          COALESCE(Tch.start_of_week, pb.work_start_date) AS startOfWeek,
                          COALESCE(Tch.contract_id, proj_emp.contract_id) AS contractId,
                          COALESCE(tch_cont.[contract_name], cont.[contract_name]) AS contractName,
                          sched_occ.occ_code AS occupationCode,
                          sched_occ.[description] AS Jobtitle,
						  CASE
                            WHEN COALESCE(sched_tc_type.timecard_type, tch_tc_type.timecard_type, '') = '1DSAG' THEN
                              COALESCE(pb_loc.location_id, Tch.location_id, -1)
                            ELSE
                              COALESCE(Tch.location_id, COALESCE(pb_loc.location_id, -1))
                          END AS locationId,
                          --COALESCE(Tch.location_id, COALESCE(pb_loc.location_id, -1)) AS locationId,
						   CASE
                            WHEN COALESCE(sched_tc_type.timecard_type, tch_tc_type.timecard_type, '') = '1DSAG' THEN
                              COALESCE(pb_loc.Loc_Code, tch_loc.Loc_Code, '')
                            ELSE
                              COALESCE(tch_loc.Loc_Code, pb_loc.Loc_Code, '')
                          END AS locationCode,
                          CASE
                            WHEN COALESCE(sched_tc_type.timecard_type, tch_tc_type.timecard_type, '') = '1DSAG' THEN
                              COALESCE(pb.project_location_id, Tch.project_location_id, -1)
                            ELSE
                              COALESCE(Tch.project_location_id, pb.project_location_id, -1)
                          END AS projectLocationId,
						  --COALESCE(Tch.project_location_id, pb.project_location_id, -1) AS projectLocationId,
                          occ.rateUnit,
                          occ.payRate,
                          occ.hourlyPayRate,
                          CASE
                            WHEN pb.is_ignore_premium_ot = 1 THEN
                              0
                            WHEN Cl.ignore_premium_ot = 1 THEN
                              0
                            WHEN Tch.is_pay_premium_ot IS NOT NULL THEN
                              Tch.is_pay_premium_ot
                            WHEN cl_type.client_type = 'COMMERCIAL' THEN
                              1
                            ELSE
                              0
                          END AS isPayPremiumOt,
                          CASE
                            WHEN Cl_type.client_type = 'COMMERCIAL'
                                 AND occ.ot_premium_based_on > 0 THEN
                              occ.ot_premium_based_on
                            WHEN Cl_type.client_type = 'COMMERCIAL'
                                 AND occ.guarantee_hours > 0
                                 AND occ.rateUnit != 'W' THEN
                              occ.guarantee_hours
                            ELSE
                              COALESCE(Tch.ot_premium_based_on, occ.ot_premium_based_on)
                          END AS payPremiumOTBasedOn,
                          COALESCE(Tch.hourly_ot_rate, COALESCE(occ.hourly_ot_rate, 0.00)) AS hourlyOTRate,
                          COALESCE(Tch.min_call_hrs, CASE
                                                       WHEN occ.min_call_hrs > 0 THEN
                                                         occ.min_call_hrs
                                                       ELSE
                                                         COALESCE(sched.min_call_hrs, 0)
                                                     END) AS minCallHours,
                          COALESCE(Tch.guarantee_hours, occ.guarantee_hours) AS guaranteeHours,
                          COALESCE(Tch.guarantee_days, occ.guarantee_days) AS guaranteeDays,
                          COALESCE(Tch.is_allow_partial_work_week, 0) AS isAllowPartialWorkWeek,
                          CASE
                            WHEN pb.batch_type != 'Extras'
                                 AND Cl_type.client_type = 'COMMERCIAL' THEN
                              Tch.hire_location_id
                            ELSE
                              COALESCE(Tch.hire_location_id, proj_emp.hire_location_id)
                          END AS hireLocationId,
                          proj_emp.wcomp_type_code AS wCompcode,
                          COALESCE(un.is_non_union, 0) AS isNonUnion,
                          COALESCE(un.union_id, '') AS unionid,
                          COALESCE(Tch.is_new_commercial, 0) AS isNewCommercial,
                          ISNULL(Tch.is_calc_error, 0) AS isCalcError,
                          COALESCE(Tch.prior_period_work_days, 0) AS dayOverride,
                          COALESCE(Tch.is_override_consec_days, 0) AS isOverrideConsecutiveDay,
                          COALESCE(Tch.is_payout_holiday, 0) AS isPayoutHoliday,
                          COALESCE(Tch.is_payout_vacation, 0) AS isPayoutVacation,
                          COALESCE(Tch.is_payout_ot_only, 0) AS isPayoutOtOnly,
                          COALESCE(Tch.is_payout_st_only, 0) AS isPayoutStOnly,
                          COALESCE(Tch.total_gross, 0.00) AS totalGross,
                          COALESCE(Tch.estimated_gross, 0.00) AS estimatedGross,
                          COALESCE(Tch.total_expenses, 0.00) AS totalExpenses,
                          COALESCE(Tch.total_otherpay, 0.00) AS totalOtherPay,
                          COALESCE(Tch.pay_freq, '') AS taxFrequency,
                          COALESCE(Tch.voucher_number, '') AS voucherNumber,
                          COALESCE(Tch.is_deductions_calced, 0) AS isDeductionCalculated,
                          occ.prodFee,
                          occ.prodFeeCap,
                          occ.distantProdFee,
                          occ.distantProdFeeCap,
                          occ.prodFeeUnits,
                          COALESCE(Tch.is_deleted, 0) AS deleted,
                          COALESCE(Tch.update_count, 0) AS updateCount,
                          COALESCE(Tch.updated_on, 0) AS updateDatetime,
                          COALESCE(Tch.updated_by, 0) AS updateUser,
                          COALESCE(Tch.created_by, 0) AS createdBy,
                          COALESCE(Tch.created_on, '') AS createdOn,
                          COALESCE(tch_txt.comment, '') AS notes,
                          COALESCE(tch_txt.update_count, -1) AS textUpdateCount,
                          CASE
                            WHEN Cpjn.client_prod_job_num_id IS NULL THEN
                              0
                            ELSE
                              1
                          END AS isCpjnAvailable,
                          eor_lo_corp.corp_name AS corporationName,
                          tch.is_cfwt_exempt AS isCfwtExempt,
                          pb.is_cfwt_exempt AS isCfwtExemptForBatch,
                          tch.is_sick_time_accrual AS isSickTimeAccrual,
                          proj.is_sick_time_accrual AS isSickTimeAccrualForProject,
                          sysUsr.[user_id] AS userId,
                          cUsr.[user_id] AS createdId,
                          ISNULL(proj_emp.is_allow_pay_below_scale, proj.is_allow_pay_below_scale) AS Is_Allow_Pay_Below_Scale,
                          un.union_local_id AS unionLocalId,
                          un.description AS unionLocal,
                          tch_txt.text_id AS textId,
                          emp.eorEmployeeId,
                          COALESCE(Tch.is_auto, 0) AS isAuto,
                          COALESCE(tcha.is_pension_adjustment, 0) AS isPensionAdjustment,
                          IIF(COALESCE(tch_loc.loc_name, '') = 'HOME STATE', 1, 0) AS isHomeState,
						  ISNULL(pb.Payroll_Soruce_Id,0) as payrollSourceId,
						  0 AS isPEDraft,
						  0 AS isCEDraft, 
					   COALESCE(ag.Agent_Name,empag.Agent_Name,'') AS agentName,
					 IIF(ag.Agent_Id IS NOT NULL, CONCAT(
								COALESCE(ag.Addr_Line_1, ''),
								' ',
								COALESCE(ag.Addr_Line_2, ''),
								' ',
								COALESCE(ag.City, ''),
								' ',
								COALESCE(ag.[State], ''),
								' ',
								COALESCE(ag.Zip, '')
							),CONCAT(
								COALESCE(empag.Addr_Line_1, ''),
								' ',
								COALESCE(empag.Addr_Line_2, ''),
								' ',
								COALESCE(empag.City, ''),
								' ',
								COALESCE(empag.[State], ''),
								' ',
								COALESCE(empag.Zip, '')
							)) AS agentAddress,
							tch.Rounded_Gross AS roundedGross
          FROM            Capspay.Tc_Timecard_Header tch
          INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                 AND pb.is_deleted = 0
					INNER JOIN #tmp_tch ON #tmp_tch.Batch_Id = pb.Batch_Id
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                                  AND proj_emp.is_deleted = 0
          LEFT OUTER JOIN #tmp_occ occ ON tch.occupation_id = occ.occupation_id
          LEFT OUTER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON occ.contractUnionScheduleOccupationId = sched_occ.schedule_occupation_id
                                                                      AND sched_occ.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Scale_Rate scale_rate ON sched_occ.schedule_occupation_id = scale_rate.schedule_occupation_id
                                                              AND scale_rate.is_deleted = 0
          INNER JOIN      Capspay.Hg_Contract cont ON cont.contract_id = proj_emp.contract_id AND cont.Is_Deleted = 0
          LEFT OUTER JOIN Capspay.Su_Hire_Location hire_loc ON proj_emp.hire_location_id = hire_loc.hire_location_id AND hire_loc.Is_Deleted =0
          LEFT OUTER JOIN Capspay.Su_Location pb_loc ON pb.location_id = pb_loc.location_id
                                                        AND pb_loc.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client Cl ON proj.client_id = Cl.client_id
                                                  AND Cl.is_deleted = 0
          LEFT OUTER JOIN Capspay.Su_Tracking_Key_Set Tks ON proj.tracking_key_set_id = Tks.tracking_key_set_id
                                                             AND Tks.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Schedule sched ON sched_occ.schedule_id = sched.schedule_id
                                                       AND COALESCE(sched.is_deleted, 0) = 0
          LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON un_cont.union_contract_id = sched.union_contract_id
                                                               AND COALESCE(un_cont.is_deleted, 0) = 0
          LEFT OUTER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = un_cont.union_local_id
                                                       AND COALESCE(un.is_deleted, 0) = 0
          LEFT OUTER JOIN Capspay.Su_Location tch_loc ON tch_loc.location_id = Tch.location_id
                                                         AND COALESCE(tch_loc.is_deleted, 0) = 0
          LEFT OUTER JOIN
            (
                SELECT stxt.Parent_Key,
                       stxt.Text_Id,
                       stxt.Comment,
					   stxt.Updated_On,
					   stxt.Update_Count
                FROM CapsPay.Su_Text stxt
                    JOIN
                    (
                        SELECT txt.Parent_Key,
                               MAX(txt.Text_Id) AS Text_Id
                        FROM CapsPay.Tc_Timecard_Header tch
                            JOIN CapsPay.Su_Text txt
                                ON txt.Parent_Key = tch.Timecard_Header_Id
                                   AND COALESCE(txt.Is_Deleted, 0) = 0
                        WHERE tch.Is_Deleted = 0
                              AND txt.parent_table = 'TCH'
                                  AND (@P_Tch_Id = 0
                                        OR tch.timecard_header_id = @P_Tch_Id)
                                  AND (@P_Batch_Id = 0
                                        OR tch.batch_id = @P_Batch_Id)
                        GROUP BY
                            --txt.Updated_On,
                            txt.Parent_Key
                    ) AS a
                        ON a.Text_Id = stxt.Text_Id
						WHERE stxt.Is_Deleted = 0
            ) tch_txt
                ON tch_txt.Parent_Key = tch.Timecard_Header_Id
          LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num Cpjn ON proj.client_id = Cpjn.client_id
                                                                 AND Cpjn.is_deleted = 0
          LEFT OUTER JOIN #employeeinfo emp ON emp.Project_Employee_Id = tch.Project_Employee_Id
          LEFT OUTER JOIN Capspay.Eo_Eor_Loan_Out_Corp eor_lo_corp ON emp.eor_loan_out_corp_id = eor_lo_corp.eor_loan_out_corp_id
                                                                      AND eor_lo_corp.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tch.timecard_header_id = tcha.timecard_header_id
                                                                        AND tcha.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Contract_Type cont_type ON proj.contract_type_id = cont_type.contract_type_id
                                                                AND cont_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Project_Category proj_cat ON proj_cat.project_category_id= ISNULL(proj.project_category_id,cl.Project_Category_Id)
                                                                  AND proj_cat.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Project_Special_Rule proj_sr ON pb.project_special_rule_id = proj_sr.project_special_rule_id
                                                                     AND proj_sr.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Budget_Type budget_type ON proj.budget_type_id = budget_type.budget_type_id
                                                                AND budget_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Department dept ON proj.department_id = dept.department_id
                                                        AND dept.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Client_Type cl_type ON Cl.client_type_id = cl_type.client_type_id
                                                            AND cl_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Type tch_tc_type ON tch.timecard_type_id = tch_tc_type.timecard_type_id
                                                                  AND tch_tc_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Type sched_tc_type ON sched.timecard_type_id = sched_tc_type.timecard_type_id
                                                                    AND sched_tc_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Type tch_prev_tc_type ON tch.prev_timecard_type_id = tch_prev_tc_type.timecard_type_id
                                                                       AND tch_prev_tc_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch.timecard_header_id = tch_tk.timecard_header_id
                                                                  AND tch_tk.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Contract tch_cont ON tch.contract_id = tch_cont.contract_id
                                                          AND tch_cont.is_deleted = 0
          LEFT OUTER JOIN Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                               AND emp_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Address emp_addr WITH ( NOLOCK ) ON emp_addr.eor_employee_id = emp.eorEmployeeId
                                                                                      AND emp_addr.addr_type = 'P'
                                                                                      AND emp_addr.is_latest = 1
                                                                                      AND emp_addr.is_deleted = 0
          LEFT OUTER JOIN Capspay.Sys_Security_User sysUsr ON tch.updated_by = sysUsr.security_user_id
          LEFT OUTER JOIN CapsPay.Sys_Security_User cUsr ON cUsr.security_user_id = tch.created_by
    LEFT JOIN CapsPay.Ax_Agent ag ON ag.Agent_Id = proj_emp.Agent_Id
		   AND ag.Is_Deleted=0 AND ag.Is_Active=1 
		   AND ISNULL(proj_emp.Is_Pay_To_Agent,0)=1 
		   LEFT JOIN CapsPay.Ax_Agent empag ON empag.Agent_Id = emp.Agent_Id
		   AND empag.Is_Deleted=0 AND empag.Is_Active=1 
		    AND ISNULL(emp.Is_Pay_To_Agent,0)=1 
          WHERE           tch.is_deleted = 0
                          AND (@P_Batch_Id = 0
                                OR tch.batch_id = @P_Batch_Id)
                          AND (@P_Tch_Id = 0
                                OR tch.timecard_header_id = @P_Tch_Id)
								and tch.Tc_Automation_Tracking_Id is null
                          AND ((sched_occ.schedule_occupation_id IS NULL)
                                OR (scale_rate.scale_rate_id = (SELECT          TOP(1) iscale_Rate.scale_rate_id
                                                                FROM            Capspay.Hg_Scale_Rate iscale_Rate
                                                                LEFT OUTER JOIN Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = iscale_Rate.contract_type_id AND cont_type.Is_Deleted = 0
                                                                WHERE           iscale_rate.schedule_occupation_id = scale_rate.schedule_occupation_id
                                                                                AND iscale_rate.is_deleted = 0
                                                                                AND (iscale_rate.contract_type_id = proj.contract_type_id
                                                                                      OR COALESCE(iscale_rate.contract_type_id, '') = '')
                                                                                AND COALESCE(Tch.start_of_week, pb.work_start_date) >= iscale_rate.effective_date
                                                                ORDER           BY
                                                                 COALESCE(cont_type.contract_type, '') DESC,
                                                                 iscale_rate.effective_date DESC)))		
																 END
  ELSE
  BEGIN
 SELECT          DISTINCT
                          COALESCE(Tch.timecard_header_id, -1) AS timecardHeaderId,
                          tch.timecard_header_adjusted_from_id AS timecardHeaderAdjustedFromId,
                          ISNULL(tch.is_flagged, 0) AS isFlagged,
                          ISNULL(tcha.is_negative_adjustment, 0) AS isNegativeAdjustment,
                          ISNULL(pb.is_allow_walking_meals, 0) AS isAllowWalkingMeals,
                          ISNULL(pb.is_suppress_reg_pay, 0) AS isSuppressRegPay,
                          COALESCE(pb.default_work_zone, '') AS defaultWorkZone,
                          COALESCE(pb.is_default_on_prod, 0) AS isDefaultOnProd,
                          ISNULL(pb.is_travel_at_ot_prem_rate, 0) AS isTravelAtOTPremRate,
                          ISNULL(pb.is_ignore_premium_ot, 0) AS isIgnorePremiumOT,
                          ISNULL(un.is_allow_ot_premium, 0) AS isAllowPremiumOT,
                          pb.work_start_date AS workStartDate,
                          pb.batch_status AS batchStatus,
                          pb.batch_type AS batchType,
                          COALESCE(pb.due_date, CAST(CONVERT(VARCHAR, GETDATE(), 10) AS DATE)) AS dueDate,
                          proj_emp.lastName,
                          proj_emp.firstName,
                          proj_emp.ssn,
                          emp_type.employee_type AS employeeTypeName,
                          CONCAT(COALESCE(emp_addr.addr_line_1, ''), ' ', COALESCE(emp_addr.addr_line_2, ''), ' ', COALESCE(emp_addr.city, ''), ' ', COALESCE(emp_addr.state, ''), ' ',
                          COALESCE(emp_addr.zip, '')
                          ) fullAddress,
                          IIF(tch_cont.is_apply_producers_week = 1,ISNULL(proj_emp.is_on_producer_week, 0),0) AS isOnProducerWeek,
                          proj.start_of_producers_week AS startOfProducersWeek,
                          ISNULL(proj_emp.is_overtime_exempt, 0) AS isOvertimeExempt,
                          ISNULL(proj_emp.is_restrict_to_8_per_day, 0) AS restrictTo8PerDay,
                          ISNULL(proj_emp.is_allow_pay_below_scale, 0) AS isAllowPayBelowScale,
                          COALESCE(hire_loc.hire_location_name, '') AS hireLocationName,
                          tch.batch_id AS batchId,
                          proj.project_id AS projectId,
                          tch.project_employee_id AS projectEmployeeId,
                          proj_emp.employee_id AS employeeId,
                          tch.occupation_id AS occupationId,
                          COALESCE(scale_rate.scale_rate, 0.000000) AS scaleRate,
                          scale_rate.rate_units AS scaleRateUnit,
                          ISNULL(CONVERT(VARCHAR, scale_rate.hourly_scale_rate), 0) AS hourlyScaleRate,
                          COALESCE(un_cont.union_contract_id, 0) AS contractUnionId,
                          proj_emp.schedule_id AS scheduleId,
                          occ.schedule_occupation_id AS contractUnionScheduleOccupationId,
                          occ.distant_pay_rate AS distantPayRate,
                          occ.distant_hourly_pay_rate AS distantHourlyPayRate,
                          occ.distant_guarantee_days AS distantGuaranteeDays,
                          occ.distant_guarantee_hours AS distantGuaranteeHours,
                          occ.distant_hourly_ot_rate AS distantHourlyOtRate,
                          proj_emp.update_count AS projectEmployeeUpdateCount,
                          occ.update_count AS occUpdateCount,
                          proj.proj_name AS projectName,
                          cont_type.contract_type AS contractType,
                          COALESCE(proj_cat.project_category, '') AS projectCategory,
                          COALESCE(proj_sr.project_special_rule, '') AS projectSpecialRule,
                          budget_type.budget_type AS budgetType,
                          proj.client_id AS clientId,
                          ISNULL(proj.is_option_to_waive_mp, 0) AS isOptionToWaiveMp,
                          ISNULL(cont.is_gold_time_supported, 0) AS isGoldTimeSuppoted,
                          ISNULL(cont.is_prev_wk_consec_days, 0) AS isPrevWkConsecDays,
                          ISNULL(cont.is_sunday_is_day_7, 0) AS isSundayIsDay7,
                          ISNULL(cont.is_calc_fringes, 0) AS isCalcFringes,
                          ISNULL(cont.is_hire_locations_not_required, 0) AS isRequiredHireLocation,
                          ISNULL(cont.is_same_bump_on_premium_day, 0) AS isSameBumpOnPremiumDay,
                          COALESCE(cont.is_force_prem_ot_based_10, 0) AS isForcePremOtBased10,
                          cont.ot_rounding_mins AS otRoundingMinutes,
                          COALESCE(cont.is_ndb_allowed, 0) AS isNdbAllowed,
                          ISNULL(cont.is_half_day_allowed, 0) AS isHalfDayAllowed,
                          ISNULL(proj.is_force_zero_scale, 0) AS isForceToZeroScale,
                          dept.department_name AS amDepartment,
                          ISNULL(Cl.is_calc_taxes, 0) AS isClientCalcTax,
                          COALESCE(Cl.is_unlock_comm_occ_pay_rates, 0) AS isUnlockCommOccPayRates,
                          Cl.time_card_sow AS timecardSOW,
                          ISNULL(Cl.is_use_costcode_mapping, 0) AS isUseCostcodeMapping,
                          Cl.ignore_premium_ot AS isIgnorePremiumOT,
                          Cl_type.client_type AS clientType,
                          COALESCE(sched.schedule_code, '') AS scheduleCode,
                          COALESCE(sched.weekly_cap, 0.00) AS weeklyCap,
                          COALESCE(sched.sum_to_total, '') AS sumToTotal,
                          COALESCE(sched.is_pay_prod_fee, 0) AS isPayProdFee,
                          COALESCE(sched.is_scale_ot_ind, 0) AS isScaleOT,
                          COALESCE(sched.is_hide_guarantee_hrs, 0) AS isHideGuaranteedHours,
                          COALESCE(sched.is_pay_at_scale_rate, 0) AS isPayAtScaleRate,
                          COALESCE(sched.is_venue_high_time, 0) AS isVenueHighTime,
                          COALESCE(sched.is_venue_rigging_time, 0) AS isVenueRiggingTime,
                          COALESCE(sched.is_venue_const_time, 0) AS isVenueConstructTime,
                          COALESCE(sched.is_venue_loading_time, 0) AS isVenueLoadingTime,
                          COALESCE(sched.is_venue_maint_costcode_time, 0) AS isVenueMaintCostcodeTime,
                          COALESCE(sched.venue_maint_costcode_value, 0) AS venueMaintCostcodeValue,
                          COALESCE(sched.is_venue_job_title_day_split, 0) AS isVenueJobTitleDaySplit,
                          COALESCE(sched.is_pay_2nd_meal, 0) AS isPay2ndMeal,
                          COALESCE(sched.is_pay_wkly_unworked_hrs_at_1x, 0) AS isPayWklyUnWorkedHrsAt1x,
                          COALESCE(sched.is_auto_apply_wrap_grace, 0) AS isAutoApplyWrapGrace,
                          COALESCE(sched.is_suppress_daily_guar_for_wkly, 0) AS isSuppressDailyGuarForWkly,
                          COALESCE(sched.is_display_mp_msg, 0) AS isDisplayMpMsg,
                          COALESCE(sched.is_suppress_mp_waived_msg, 0) AS isSuppressMpWaivedMsg,
                          COALESCE(sched.is_stay_on_day7_until_break, 0) AS isStayOnDay7UntilBreak,
                          COALESCE(sched.is_one_idle_breaks_wk, 0) AS isOneIdleBreaksWeek,
                          COALESCE(sched.is_hide_drive_time, 0) AS isHideDriveTime,
                          IIF(cont.is_hide_unpaid_travel = 1
                               OR sched.is_hide_unpaid_travel = 1, 1, 0) AS isHideUnpaidTravel,
                          COALESCE(sched_occ.is_calc_prod_fee, 0) AS isCalcProdFee,
                          CASE
                            WHEN (COALESCE(tch_tc_type.timecard_type, '') != 'HRC') THEN
                              COALESCE(sched_tc_type.timecard_type, '')
                            ELSE
                              COALESCE(tch_tc_type.timecard_type, sched_tc_type.timecard_type, '')
                          END AS timecardType,
                          Tch.timecard_type_id AS timecardTypeId,
                          COALESCE(tch_prev_tc_type.timecard_type, '') AS prevTimecardType,
                          Tch.prev_timecard_type_id AS prevTimecardTypeId,
                          CASE
                            WHEN COALESCE(sched_tc_type.timecard_type, tch_tc_type.timecard_type, '') = '1DSAG' THEN
                              COALESCE(pb_loc.loc_name, '')
                            ELSE
                              COALESCE(tch_loc.loc_name, pb_loc.loc_name, '')
                          END AS workLocation,
                          CASE
                            WHEN COALESCE(sched_tc_type.timecard_type, tch_tc_type.timecard_type, '') = '1DSAG' THEN
                              COALESCE(pb_loc.loc_state, '')
                            ELSE
                              COALESCE(tch_loc.loc_state, pb_loc.loc_state, '')
                          END AS workstate,
                          CASE
                            WHEN COALESCE(sched_tc_type.timecard_type, tch_tc_type.timecard_type, '') = '1DSAG' THEN
                              COALESCE(pb_loc.country, '')
                            ELSE
                              COALESCE(tch_loc.country, pb_loc.country, '')
                          END AS workCountry,
                          COALESCE(Tch_tk.tk1_val, occ.tk1_default) AS tk1Value,
                          COALESCE(Tch_tk.tk2_val, occ.tk2_default) AS tk2Value,
                          COALESCE(Tch_tk.tk3_val, occ.tk3_default) AS tk3Value,
                          COALESCE(Tch_tk.tk4_val, occ.tk4_default) AS tk4Value,
                          COALESCE(Tch_tk.tk5_val, occ.tk5_default) AS tk5Value,
                          COALESCE(Tch_tk.tk6_val, occ.tk6_default) AS tk6Value,
                          COALESCE(Tch_tk.tk7_val, occ.tk7_default) AS tk7Value,
                          COALESCE(Tch_tk.tk8_val, occ.tk8_default) AS tk8Value,
                          COALESCE(Tch_tk.tk9_val, occ.tk9_default) AS tk9Value,
                          COALESCE(Tch_tk.tk10_val, occ.tk10_default) AS tk10Value,
                          COALESCE(Tch.client_prod_job_num_id, COALESCE(pb.client_prod_job_num_id, '')) AS clientProductionJobNumberId,
                          COALESCE(Tch.start_of_week, pb.work_start_date) AS startOfWeek,
                          COALESCE(Tch.contract_id, proj_emp.contract_id) AS contractId,
                          COALESCE(tch_cont.[contract_name], cont.[contract_name]) AS contractName,
                          sched_occ.occ_code AS occupationCode,
                          sched_occ.[description] AS Jobtitle,
						  CASE
                            WHEN COALESCE(sched_tc_type.timecard_type, tch_tc_type.timecard_type, '') = '1DSAG' THEN
                              COALESCE(pb_loc.location_id, Tch.location_id, -1)
                            ELSE
                              COALESCE(Tch.location_id, COALESCE(pb_loc.location_id, -1))
                          END AS locationId,
                          --COALESCE(Tch.location_id, COALESCE(pb_loc.location_id, -1)) AS locationId,
						   CASE
                            WHEN COALESCE(sched_tc_type.timecard_type, tch_tc_type.timecard_type, '') = '1DSAG' THEN
                              COALESCE(pb_loc.Loc_Code, tch_loc.Loc_Code, '')
                            ELSE
                              COALESCE(tch_loc.Loc_Code, pb_loc.Loc_Code, '')
                          END AS locationCode,
                          CASE
                            WHEN COALESCE(sched_tc_type.timecard_type, tch_tc_type.timecard_type, '') = '1DSAG' THEN
                              COALESCE(pb.project_location_id, Tch.project_location_id, -1)
                            ELSE
                              COALESCE(Tch.project_location_id, pb.project_location_id, -1)
                          END AS projectLocationId,
						  --COALESCE(Tch.project_location_id, pb.project_location_id, -1) AS projectLocationId,
                          COALESCE(Tch.rate_units, occ.rate_units) AS rateUnit,
                          COALESCE(Tch.pay_rate, occ.pay_rate) AS payRate,
                          COALESCE(Tch.hourly_pay_rate, occ.hourly_pay_rate) AS hourlyPayRate,
                          CASE
                            WHEN pb.is_ignore_premium_ot = 1 THEN
                              0
                            WHEN Cl.ignore_premium_ot = 1 THEN
                              0
                            WHEN Tch.is_pay_premium_ot IS NOT NULL THEN
                              Tch.is_pay_premium_ot
                            WHEN cl_type.client_type = 'COMMERCIAL' THEN
                              1
                            ELSE
                              0
                          END AS isPayPremiumOt,
                          CASE
                            WHEN Cl_type.client_type = 'COMMERCIAL'
                                 AND occ.ot_premium_based_on > 0 THEN
                              occ.ot_premium_based_on
                            WHEN Cl_type.client_type = 'COMMERCIAL'
                                 AND occ.guarantee_hours > 0
                                 AND COALESCE(Tch.rate_units, occ.rate_units) != 'W' THEN
                              occ.guarantee_hours
                            ELSE
                              COALESCE(Tch.ot_premium_based_on, occ.ot_premium_based_on)
                          END AS payPremiumOTBasedOn,
                          COALESCE(Tch.hourly_ot_rate, COALESCE(occ.hourly_ot_rate, 0.00)) AS hourlyOTRate,
                          COALESCE(Tch.min_call_hrs, CASE
                                                       WHEN occ.min_call_hrs > 0 THEN
                                                         occ.min_call_hrs
                                                       ELSE
                                                         COALESCE(sched.min_call_hrs, 0)
                                                     END) AS minCallHours,
                          COALESCE(Tch.guarantee_hours, occ.guarantee_hours) AS guaranteeHours,
                          COALESCE(Tch.guarantee_days, occ.guarantee_days) AS guaranteeDays,
                          COALESCE(Tch.is_allow_partial_work_week, 0) AS isAllowPartialWorkWeek,
                          CASE
                            WHEN pb.batch_type != 'Extras'
                                 AND Cl_type.client_type = 'COMMERCIAL' THEN
                              Tch.hire_location_id
                            ELSE
                              COALESCE(Tch.hire_location_id, proj_emp.hire_location_id)
                          END AS hireLocationId,
                          proj_emp.wcomp_type_code AS wCompcode,
                          COALESCE(un.is_non_union, 0) AS isNonUnion,
                          COALESCE(un.union_id, '') AS unionid,
                          COALESCE(Tch.is_new_commercial, 0) AS isNewCommercial,
                          ISNULL(Tch.is_calc_error, 0) AS isCalcError,
                          COALESCE(Tch.prior_period_work_days, 0) AS dayOverride,
                          COALESCE(Tch.is_override_consec_days, 0) AS isOverrideConsecutiveDay,
                          COALESCE(Tch.is_payout_holiday, 0) AS isPayoutHoliday,
                          COALESCE(Tch.is_payout_vacation, 0) AS isPayoutVacation,
                          COALESCE(Tch.is_payout_ot_only, 0) AS isPayoutOtOnly,
                          COALESCE(Tch.is_payout_st_only, 0) AS isPayoutStOnly,
                          COALESCE(Tch.total_gross, 0.00) AS totalGross,
                          COALESCE(Tch.estimated_gross, 0.00) AS estimatedGross,
                          COALESCE(Tch.total_expenses, 0.00) AS totalExpenses,
                          COALESCE(Tch.total_otherpay, 0.00) AS totalOtherPay,
                          COALESCE(Tch.pay_freq, '') AS taxFrequency,
                          COALESCE(Tch.voucher_number, '') AS voucherNumber,
                          COALESCE(Tch.is_deductions_calced, 0) AS isDeductionCalculated,
                          COALESCE(occ.prod_fee, 0.00) AS prodFee,
                          COALESCE(occ.prod_fee_cap, 0.00) AS prodFeeCap,
                          COALESCE(occ.distant_prod_fee, 0.00) AS distantProdFee,
                          COALESCE(occ.distant_prod_fee_cap, 0.00) AS distantProdFeeCap,
                          COALESCE(occ.prod_fee_units, '') AS prodFeeUnits,
                          COALESCE(Tch.is_deleted, 0) AS deleted,
                          COALESCE(Tch.update_count, 0) AS updateCount,
                          COALESCE(Tch.updated_on, 0) AS updateDatetime,
                          COALESCE(Tch.updated_by, 0) AS updateUser,
                          COALESCE(Tch.created_by, 0) AS createdBy,
                          COALESCE(Tch.created_on, '') AS createdOn,
                          COALESCE(tch_txt.comment, '') AS notes,
                          COALESCE(tch_txt.update_count, -1) AS textUpdateCount,
                          CASE
                            WHEN Cpjn.client_prod_job_num_id IS NULL THEN
                              0
                            ELSE
                              1
                          END AS isCpjnAvailable,
                          eor_lo_corp.corp_name AS corporationName,
                          tch.is_cfwt_exempt AS isCfwtExempt,
                          pb.is_cfwt_exempt AS isCfwtExemptForBatch,
                          tch.is_sick_time_accrual AS isSickTimeAccrual,
                          proj.is_sick_time_accrual AS isSickTimeAccrualForProject,
                          sysUsr.[user_id] AS userId,
                          cUsr.[user_id] AS createdId,
                          ISNULL(proj_emp.is_allow_pay_below_scale, proj.is_allow_pay_below_scale) AS Is_Allow_Pay_Below_Scale,
                          un.union_local_id AS unionLocalId,
                          un.description AS unionLocal,
                          tch_txt.text_id AS textId,
                          proj_emp.eorEmployeeId,
                          COALESCE(Tch.is_auto, 0) AS isAuto,
                          COALESCE(tcha.is_pension_adjustment, 0) AS isPensionAdjustment,
                          IIF(COALESCE(tch_loc.loc_name, '') = 'HOME STATE', 1, 0) AS isHomeState,
						  ISNULL(pb.Payroll_Soruce_Id,0) as payrollSourceId,
						 proj_emp.isPEDraft,
						  proj_emp.isCEDraft,
						   COALESCE(ag.Agent_Name,empag.Agent_Name,'') AS agentName,
					 IIF(ag.Agent_Id IS NOT NULL, CONCAT(
								COALESCE(ag.Addr_Line_1, ''),
								' ',
								COALESCE(ag.Addr_Line_2, ''),
								' ',
								COALESCE(ag.City, ''),
								' ',
								COALESCE(ag.[State], ''),
								' ',
								COALESCE(ag.Zip, '')
							),CONCAT(
								COALESCE(empag.Addr_Line_1, ''),
								' ',
								COALESCE(empag.Addr_Line_2, ''),
								' ',
								COALESCE(empag.City, ''),
								' ',
								COALESCE(empag.[State], ''),
								' ',
								COALESCE(empag.Zip, '')
							)) AS agentAddress,
							tch.Rounded_Gross AS roundedGross
          FROM            Capspay.Tc_Timecard_Header tch
          INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                 AND pb.is_deleted = 0
			INNER JOIN #tmp_tch ON #tmp_tch.Batch_Id = pb.Batch_Id
          LEFT JOIN     #employeeinfo proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
          LEFT OUTER JOIN Capspay.Em_Occupation occ ON tch.occupation_id = occ.occupation_id
                                                       AND occ.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON occ.schedule_occupation_id = sched_occ.schedule_occupation_id
                                                                      AND sched_occ.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Scale_Rate scale_rate ON sched_occ.schedule_occupation_id = scale_rate.schedule_occupation_id
                                                              AND scale_rate.is_deleted = 0
          LEFT JOIN      Capspay.Hg_Contract cont ON cont.contract_id = proj_emp.contract_id AND cont.Is_Deleted = 0
          LEFT OUTER JOIN Capspay.Su_Hire_Location hire_loc ON proj_emp.hire_location_id = hire_loc.hire_location_id AND hire_loc.Is_Deleted = 0
          LEFT OUTER JOIN Capspay.Su_Location pb_loc ON pb.location_id = pb_loc.location_id
                                                        AND pb_loc.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client Cl ON proj.client_id = Cl.client_id
                                                  AND Cl.is_deleted = 0
          LEFT OUTER JOIN Capspay.Su_Tracking_Key_Set Tks ON proj.tracking_key_set_id = Tks.tracking_key_set_id
                                                             AND Tks.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Schedule sched ON sched_occ.schedule_id = sched.schedule_id
                                                       AND COALESCE(sched.is_deleted, 0) = 0
          LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON un_cont.union_contract_id = sched.union_contract_id
                                                               AND COALESCE(un_cont.is_deleted, 0) = 0
          LEFT OUTER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = ISNULL(un_cont.union_local_id,tch.union_local_id)
                                                       AND COALESCE(un.is_deleted, 0) = 0
          LEFT OUTER JOIN Capspay.Su_Location tch_loc ON tch_loc.location_id = Tch.location_id
                                                         AND COALESCE(tch_loc.is_deleted, 0) = 0
          LEFT OUTER JOIN (SELECT txt.parent_key,
                                  MAX(txt.comment) AS comment,
                                  MAX(txt.update_count) AS update_count,
                                  MAX(txt.text_id) AS Text_Id
                           FROM   Capspay.Tc_Timecard_Header tch
                           JOIN   Capspay.Su_Text txt ON txt.parent_key = tch.timecard_header_id
                                                         AND COALESCE(txt.is_deleted, 0) = 0
                           WHERE  tch.is_deleted = 0
                                  AND txt.parent_table = 'TCH'
                                  AND (@P_Tch_Id = 0
                                        OR tch.timecard_header_id = @P_Tch_Id)
                                  AND (@P_Batch_Id = 0
                                        OR tch.batch_id = @P_Batch_Id)
                           GROUP  BY
                            txt.parent_key) tch_txt ON tch_txt.parent_key = Tch.timecard_header_id
          LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num Cpjn ON proj.client_id = Cpjn.client_id
                                                                 AND Cpjn.is_deleted = 0
          LEFT OUTER JOIN Capspay.Eo_Eor_Loan_Out_Corp eor_lo_corp ON proj_emp.eor_loan_out_corp_id = eor_lo_corp.eor_loan_out_corp_id
                                                                      AND eor_lo_corp.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tch.timecard_header_id = tcha.timecard_header_id
                                                                        AND tcha.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Contract_Type cont_type ON proj.contract_type_id = cont_type.contract_type_id
                                                                AND cont_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Project_Category proj_cat ON  proj_cat.project_category_id = ISNULL(proj.project_category_id, cl.Project_Category_Id)
                                                                  AND proj_cat.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Project_Special_Rule proj_sr ON pb.project_special_rule_id = proj_sr.project_special_rule_id
                                                                     AND proj_sr.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Budget_Type budget_type ON proj.budget_type_id = budget_type.budget_type_id
                                                                AND budget_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Department dept ON proj.department_id = dept.department_id
                                                        AND dept.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Client_Type cl_type ON Cl.client_type_id = cl_type.client_type_id
                                                            AND cl_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Type tch_tc_type ON tch.timecard_type_id = tch_tc_type.timecard_type_id
                                                                  AND tch_tc_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Type sched_tc_type ON sched.timecard_type_id = sched_tc_type.timecard_type_id
                                                                    AND sched_tc_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Type tch_prev_tc_type ON tch.prev_timecard_type_id = tch_prev_tc_type.timecard_type_id
                                                                       AND tch_prev_tc_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch.timecard_header_id = tch_tk.timecard_header_id
                                                                  AND tch_tk.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Contract tch_cont ON tch.contract_id = tch_cont.contract_id
                                                          AND tch_cont.is_deleted = 0
          LEFT OUTER JOIN Capspay.Aa_Employee_Type emp_type ON proj_emp.employee_type_id = emp_type.employee_type_id
                                                               AND emp_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Address emp_addr WITH ( NOLOCK ) ON emp_addr.eor_employee_id = proj_emp.eoremployeeid
                                                                                      AND emp_addr.addr_type = 'P'
                                                                                      AND emp_addr.is_latest = 1
                                                                                      AND emp_addr.is_deleted = 0
          LEFT OUTER JOIN Capspay.Sys_Security_User sysUsr ON tch.updated_by = sysUsr.security_user_id
          LEFT OUTER JOIN CapsPay.Sys_Security_User cUsr ON cUsr.security_user_id = tch.created_by
          LEFT JOIN CapsPay.Ax_Agent ag ON ag.Agent_Id = proj_emp.projAgentId
		   AND ag.Is_Deleted=0 AND ag.Is_Active=1 
		   AND ISNULL(proj_emp.projIsPayToAgent,0)=1 
		   LEFT JOIN CapsPay.Ax_Agent empag ON empag.Agent_Id = proj_emp.Agent_Id
		   AND empag.Is_Deleted=0 AND empag.Is_Active=1 
		    AND ISNULL(proj_emp.Is_Pay_To_Agent,0)=1 
          WHERE           tch.is_deleted = 0
                          AND (@P_Batch_Id = 0
                                OR tch.batch_id = @P_Batch_Id)
                          AND (@P_Tch_Id = 0
                                OR tch.timecard_header_id = @P_Tch_Id)
						  AND tch.Tc_Automation_Tracking_Id is not null
                          AND ((sched_occ.schedule_occupation_id IS NULL)
                                OR (scale_rate.scale_rate_id = (SELECT          TOP(1) iscale_Rate.scale_rate_id
                                                                FROM            Capspay.Hg_Scale_Rate iscale_Rate
                                                                LEFT OUTER JOIN Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = iscale_Rate.contract_type_id AND cont_type.Is_Deleted = 0
                                                                WHERE           iscale_rate.schedule_occupation_id = scale_rate.schedule_occupation_id
                                                                                AND iscale_rate.is_deleted = 0
                                                                                AND (iscale_rate.contract_type_id = proj.contract_type_id
                                                                                      OR COALESCE(iscale_rate.contract_type_id, '') = '')
                                                                                AND COALESCE(Tch.start_of_week, pb.work_start_date) >= iscale_rate.effective_date
                                                                ORDER           BY
                                                                 COALESCE(cont_type.contract_type, '') DESC,
                                                                 iscale_rate.effective_date DESC)))
																 END
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END 
GO
PRINT N'Altering [CapsPay].[usp_process_payroll_timecards_new]'
GO

ALTER PROCEDURE [CapsPay].[usp_process_payroll_timecards_new]
(
    @P_Payroll_Input_Id BIGINT,
    @P_Batch_Id BIGINT,
    @P_User_Id INT
)
AS
BEGIN
/*
EXEC CapsPay.usp_process_payroll_timecards_new @P_Payroll_Input_Id = 458136, -- bigint
                                               @P_Batch_Id = 1668283,         -- bigint
                                               @P_User_Id = 0           -- int
											   */

--DECLARE @P_Payroll_Input_Id BIGINT = 458136,
--        @P_Batch_Id BIGINT = 1668283,
--        @P_User_Id INT;
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	BEGIN TRY
        DECLARE @json VARCHAR(MAX) =
                (
                    SELECT Payroll_Input
                    FROM CapsPay.Payroll_Input
                    WHERE Payroll_Input_Id = @P_Payroll_Input_Id
                );

        DECLARE @batchId INT;
        DECLARE @source VARCHAR(200);
        DECLARE @updateUser INT;

        SELECT @batchId = batchId,
               @source = source,
               @updateUser = updateUser
        FROM
            OPENJSON(@json)
            WITH
            (
                batchId INT '$.batchId',
                emptyFileKey VARCHAR(200) '$.emptyFileKey',
                PackageTrackingId VARCHAR(200) '$.PackageTrackingId',
                payrollInputId VARCHAR(200) '$.PackageTrackingId',
                payrollInputType VARCHAR(200) '$.PackageTrackingId',
                source VARCHAR(200) '$.source',
                updateUser VARCHAR(200) '$.updateUser'
            );

        IF OBJECT_ID('tempdb..#timecard_details') IS NOT NULL
            DROP TABLE #timecard_details;

        CREATE TABLE #timecard_details
        (
            id INT IDENTITY(1, 1),
            eorId TINYINT,
            timecardHeaderId BIGINT,
            timecardDayId BIGINT,
            timecardTypeId TINYINT,
            timecardType VARCHAR(5),
            startOfWeek DATE,
            ssn VARCHAR(20),
            eorEmployeeId INT,
            employeeId INT,
            employeeTypeId INT,
            empType VARCHAR(20),
            firstName VARCHAR(50),
            lastName VARCHAR(50),
            loanOutId INT,
            loanOutName VARCHAR(200),
            middleName VARCHAR(50),
            batchId BIGINT,
            batchStatus VARCHAR(20),
            batchType VARCHAR(20),
            clientId INT,
            clientType VARCHAR(30),
            projectId INT,
            projectLocationID INT,
            locationId INT,
            workStatus VARCHAR(15),
            workZone VARCHAR(20),
            geocode VARCHAR(50),
            locationCode VARCHAR(20),
            unionLocalId INT,
            unionId VARCHAR(20),
            contractType VARCHAR(40),
            occupationCode VARCHAR(20),
			dayOccupationCode VARCHAR(20),
            updateUser INT,
            isClientUser BIT NOT NULL
                DEFAULT ((0)),
            hireLocationId smallint NULL,
            negotiationRate DECIMAL(16, 6),
            dmnegotiationRate DECIMAL(16, 6),
            rateUnit VARCHAR(3),
            guaranteeHours DECIMAL(5, 2),
            dmguaranteeHours DECIMAL(5, 2),
            guaranteeDays INT,
            hourlyPayRate DECIMAL(1, 1),
            hourlyOTRate DECIMAL(1, 1),
            isPayPremiumOt BIT NOT NULL
                DEFAULT ((0)),
            isAllowPartialWorkWeek BIT NOT NULL
                DEFAULT ((0)),
            isCfwtExempt BIT NOT NULL
                DEFAULT ((0)),
            isDeductionCalculated BIT NOT NULL
                DEFAULT ((0)),
            estimatedGross DECIMAL(32, 2) NOT NULL
                DEFAULT ((0)),
            contractId INT,
            gridDate DATE,
            gridIndex TINYINT,
            timeIn DECIMAL(9, 2) NULL,
            timeOut DECIMAL(9, 2) NULL,
            tk1value VARCHAR(20),
            tk2value VARCHAR(20),
            tk3value VARCHAR(20),
            tk4value VARCHAR(20),
            tk5value VARCHAR(20),
            tk6value VARCHAR(20),
            tk7value VARCHAR(20),
            tk8value VARCHAR(20),
            tk9value VARCHAR(20),
            tk10value VARCHAR(20),
            unPaidTravelHoursFrom DECIMAL(9, 2),
            unPaidTravelHoursTo DECIMAL(9, 2),
            travelHours DECIMAL(9, 2),
            isNdb BIT NOT NULL
                DEFAULT ((0)),
            isHalfDay BIT NOT NULL
                DEFAULT ((0)),
            NDBTimeOut DECIMAL(9, 2) NULL,
            NDBTimeIn DECIMAL(9, 2) NULL,
            meal1TimeOut DECIMAL(9, 2) NULL,
            meal1TimeIn DECIMAL(9, 2) NULL,
            meal2TimeOut DECIMAL(9, 2) NULL,
            meal2TimeIn DECIMAL(9, 2) NULL,
            isApplyGracePeriod1 BIT NOT NULL
                DEFAULT ((0)),
            isApplyGracePeriod2 BIT NOT NULL
                DEFAULT ((0)),
            isApplyWrapPeriod BIT NOT NULL
                DEFAULT ((0)),
            isWalkingMeal1 BIT NOT NULL
                DEFAULT ((0)),
            minimumCallHours DECIMAL(1, 1) NOT NULL
                DEFAULT ((0)),
            totalGross DECIMAL(1, 1) NOT NULL
                DEFAULT ((0)),
            isdeleted BIT NOT NULL
                DEFAULT ((0)),
            updateCount smallint NOT NULL
                DEFAULT ((0)),
            updatedOn DATETIME NOT NULL
                DEFAULT ((GETDATE())),
            updatedBy INT,
            timecardTrackingId VARCHAR(100) NULL,
			timecardDayTrackingId VARCHAR(300) NULL,
            zipCode VARCHAR(20) NULL,
            tcDocumentPageNumbers VARCHAR(20),
            defaultMsgs VARCHAR(8000) NULL,
            isErrored BIT NOT NULL
                DEFAULT ((0)),
            projectEmployeeId INT NULL,
            occupationId INT NULL,
			dayOccupationId INT NULL,
            contractUnionScheduleOccupationId INT NULL,
			dayContractUnionScheduleOccupationId INT NULL,
            jobTitle VARCHAR(255) NULL,
			dayJobTitle VARCHAR(255) NULL,
            employeeName VARCHAR(500) NULL,
            isexpense BIT NOT NULL
                DEFAULT ((0)),
            Dayrate DECIMAL(32, 6),
            mTimeIn DECIMAL(9, 2),
            mTimeOut DECIMAL(9, 2),
            mNDBTimeOut DECIMAL(9, 2),
            mNDBTimeIn DECIMAL(9, 2),
            mMeal1TimeOut DECIMAL(9, 2),
            mMeal1TimeIn DECIMAL(9, 2),
            mMeal2TimeOut DECIMAL(9, 2),
            mMeal2TimeIn DECIMAL(9, 2),
            taxId VARCHAR(50),
            isMaskSSN BIT NOT NULL
                DEFAULT ((0)),
            isfirstlastname BIT NOT NULL
                DEFAULT ((0)),
            isMilitaryTime INT NOT NULL
                DEFAULT ((0)),
            source VARCHAR(200),
			unionContractId INT,
			scheduleId INT,
			dayScheduleId INT,
			timecardDetailsprojectLocationId INT,
			comment VARCHAR(max)
        );

        INSERT INTO #timecard_details
        (
            eorId,
            timecardHeaderId,
            timecardDayId,
            timecardTypeId,
            timecardType,
            startOfWeek,
            ssn,
            eorEmployeeId,
            employeeId,
            employeeTypeId,
            empType,
            firstName,
            lastName,
            loanOutId,
            loanOutName,
            middleName,
            batchId,
            batchStatus,
            batchType,
            clientId,
            clientType,
            projectId,
            projectLocationID,
            locationId,
            workStatus,
            workZone,
            geocode,
            locationCode,
            unionLocalId,
            unionId,
            contractType,
            occupationCode,
			dayOccupationCode,
            updateUser,
            isClientUser,
            hireLocationId,
            negotiationRate,
            dmnegotiationRate,
            rateUnit,
            guaranteeHours,
            dmguaranteeHours,
            guaranteeDays,
            hourlyPayRate,
            hourlyOTRate,
            isPayPremiumOt,
            isAllowPartialWorkWeek,
            isCfwtExempt,
            isDeductionCalculated,
            estimatedGross,
            contractId,
            gridDate,
            gridIndex,
            timeIn,
            timeOut,
            tk1value,
            tk2value,
            tk3value,
            tk4value,
            tk5value,
            tk6value,
            tk7value,
            tk8value,
            tk9value,
            tk10value,
            unPaidTravelHoursFrom,
            unPaidTravelHoursTo,
            travelHours,
            isNdb,
            isHalfDay,
            NDBTimeOut,
            NDBTimeIn,
            meal1TimeOut,
            meal1TimeIn,
            meal2TimeOut,
            meal2TimeIn,
            isApplyGracePeriod1,
            isApplyGracePeriod2,
            isApplyWrapPeriod,
            isWalkingMeal1,
            minimumCallHours,
            totalGross,
            isdeleted,
            updateCount,
            updatedOn,
            updatedBy,
            timecardTrackingId,
			timecardDayTrackingId,
            zipCode,
            tcDocumentPageNumbers,
            jobTitle,
			dayJobTitle,
            employeeName,
            isMaskSSN,
            isfirstlastname,
            isMilitaryTime,
            source,
			timecardDetailsprojectLocationId,
			comment
        )
        SELECT DISTINCT
               eorId,
               timecardHeaderId AS timecardheaderId,
               timecardDetailsTimecardDayId AS timeCardDayId,
               3 AS timecardTypeId,
               'CREW' AS timecardType,
               startOfWeek,
               REPLACE(REPLACE(ssn, '-', ''), ' ', '') AS ssn,
               eorEmployeeId AS eorEmployeeId,
               NULL AS employeeId,
               employeeTypeId AS employeeTypeId,
               empType,
               firstName AS firstName,
               lastName AS lastName,
               loanOutId AS taxId,
               loanOutName AS loanOutName,
               middleName AS middleName,
               ISNULL(@batchId ,@P_Batch_Id) AS batchId,
               NULL AS batchStatus,
               NULL AS batchType,
               clientId AS clientId,
               NULL AS clientType,
               projectId AS projectId,
               projectLocationId AS projectLocationId,
               NULL AS locationId,
               timecardDetailsWorkStatus AS workStatus,
               timecardDetailsWorkZone AS workZone,
               NULL AS geocode,
               NULL AS locationCode,
               unionLocalId AS unionlocalId,
               unionId AS unionId,
               NULL AS contractType,
               occCode AS occupationCode,
			   dayOccCode AS dayOccupationCode,
               ISNULL(@updateUser, @P_User_Id) AS updateUser,
               0 AS isClientUser,
               hireLocationId AS hireLocationId,
               negotiationRate AS negotiationRate,
               dmnegotiationRate AS negotiationRate,
               IIF(rateUnit IN ( 'HR', 'H' ),
                   'H',
                   IIF(rateUnit IN ( 'DAY', 'D' ),
                       'D',
                       IIF(rateUnit IN ( 'WEEK', 'W' ),
                           'W',
                           IIF(rateUnit = 'BW',
                               'BW',
                               IIF(rateUnit = 'SM',
                                   'SM',
                                   IIF(rateUnit = 'M',
                                    'M',
                                    IIF(rateUnit = 'Q', 'Q', IIF(rateUnit = 'SA', 'SA', IIF(rateUnit = 'A', 'A', NULL))))))))) AS rateUnit,
               guaranteeHours AS guaranteeHours,
               dmGuaranteedHours AS guaranteeHours,
               dmGuaranteedDays AS guaranteeDays,
               0 AS hourlyPayRate,
               0 AS hourlyOTRate,
               isPayPremiumOt AS isPayPremiumOt,
               0 AS isAllowPartialWorkWeek,
               0 AS isCfwtExempt,
               0 AS isDeductionCalculated,
               0 AS estimatedGross,
               NULL AS contractId,
			   IIF(TRY_CONVERT(DATE, REPLACE(REPLACE(REPLACE(REPLACE(timecardDetailsGridDate, ' ', ''), '-O', '-'), '-U', '-'), 'M20', '')) IS NOT NULL, 
														REPLACE(REPLACE(REPLACE(REPLACE(timecardDetailsGridDate, ' ', ''), '-O', '-'), '-U', '-'), 'M20', ''), NULL) AS gridDate,
               0 AS gridIndex,
               timecardDetailsTimeIn AS timeIn,
               timecardDetailsTimeOut AS [timeOut],
               tk1value,
               tk2value,
               tk3value,
               tk4value,
               tk5value,
               tk6value,
               tk7value,
               tk8value,
               tk9value,
               tk10value,
               timecardDetailsUnPaidTravelHoursFrom AS unPaidTravelHoursFrom,
               timecardDetailsUnPaidTravelHoursTo AS unPaidTravelHoursTo,
               travelHours AS travelHours,
               timecardDetailsIsNdb AS isNdb,
               timecardDetailsIsHalfDay AS isHalfDay,
               NULL AS NDBTimeOut,
               NULL AS NDBTimeIn,
               timecardDetailsMeal1TimeOut AS meal1TimeOut,
               timecardDetailsMeal1TimeIn AS meal1TimeIn,
               timecardDetailsMeal2TimeOut AS meal2TimeOut,
               timecardDetailsMeal2TimeIn AS meal2TimeIn,
               timecardDetailsIsApplyGracePeriod1 AS isApplyGracePeriod1,
               timecardDetailsIsApplyGracePeriod2 AS isApplyGracePeriod2,
               timecardDetailsIsApplyWrapPeriod AS isApplyWrapPeriod,
               timecardDetailsIsWalkingMeal1 AS isWalkingMeal1,
               0 AS minimumCallHours,
               0 AS totalGross,
               0 AS isdeleted,
               0 AS updateCount,
               GETDATE() AS updatedOn,
               ISNULL(@updateUser, @P_User_Id) AS updatedBy,
               timecardTrackingId,
			   timecardDayTrackingId,
               NULL AS zipCode,
               tcDocumentPageNumbers,
               jobtitle AS jobTitle,
			   dayJobTitle,
               employeeName,
               CASE
                   WHEN
                   (
                       TRY_PARSE(LEFT(ssn, 3)AS INT) IS NULL
                       OR LEN(ssn) < 9
                   ) THEN
                       1
                   ELSE
                       0
               END AS isMaskSSN,
               0 AS isfirstlastname,
               IIF(ISNULL(timecardDetailsStandardTime, 0) = 1, 0, 1) AS isMilitaryTime,
               @source AS source,
			   timecardDetailsprojectLocationId,
			   comment
        FROM
            OPENJSON(@json, '$.tcPayrollInput')
            WITH
            (
                packageHeader NVARCHAR(MAX) '$.packageHeader' AS JSON,
                timecards NVARCHAR(MAX) '$.timecards' AS JSON
            )
            CROSS APPLY
            OPENJSON(timecards)
            WITH
            (
                timecardHeaderId BIGINT '$.timecardHeaderId',
                timecardTrackingId VARCHAR(100) '$.headerItemId',
                tcDocumentPageNumbers NVARCHAR(10) '$.tcDocumentPageNumbers',
                startOfWeek DATE '$.startOfWeek',
                clientId INT '$.clientId',
                projectId INT '$.projectId',
                comment VARCHAR(max) '$.notes',
                isCfwtExempt VARCHAR(3) '$.isCfwtExempt',
                isPayPremiumOt VARCHAR(30) '$.isPayPremiumOt',
                projectLocationId INT '$.projectLocationId',
                hireLocationId smallint '$.hireLocationId',
                rateUnit VARCHAR(3) '$.rateUnit',
                dmGuaranteedDays INT '$.guaranteeDays',
                employee NVARCHAR(MAX) '$.employee' AS JSON,
                occupation NVARCHAR(MAX) '$.occupation' AS JSON,
                [union] NVARCHAR(MAX) '$.union' AS JSON,
                dealmemo NVARCHAR(MAX) '$.dealMemo' AS JSON,
                timecardDetails NVARCHAR(MAX) '$.timecardDetails' AS JSON
            )
            CROSS APPLY
            OPENJSON(employee)
            WITH
            (
                eorId VARCHAR(5) '$.eorId',
                employeeTypeId VARCHAR(20) '$.employeeTypeId',
                empType VARCHAR(20) '$.empType',
                eorEmployeeId VARCHAR(20) '$.eorEmployeeId',
                ssn VARCHAR(20) '$.Code',
                firstName VARCHAR(50) '$.firstName',
                lastName VARCHAR(50) '$.lastName',
                middleName VARCHAR(50) '$.middleName',
                loanOutName VARCHAR(200) '$.loanOutName',
                loanOutId INT '$.loanOutId',
                employeeName VARCHAR(200) '$.employeeName'
            )
            CROSS APPLY
            OPENJSON(dealmemo)
            WITH
            (
                guaranteeHours DECIMAL(5, 2) '$.guaranteeHours',
                negotiationRate DECIMAL(16, 6) '$.negotiationRate'
            )
            CROSS APPLY
            OPENJSON(occupation)
            WITH
            (
                occCode VARCHAR(200) '$.occCode',
                jobtitle VARCHAR(255) '$.occDesc'
            )
            CROSS APPLY
            OPENJSON([union])
            WITH
            (
                unionId VARCHAR(20) '$.unionId',
                unionLocalId INT '$.unionLocalId'
            )
            CROSS APPLY
            OPENJSON(timecardDetails)
            WITH
            (
                timecardDetailsTimecardDayId BIGINT '$.timecardDayId',
				timecardDayTrackingId VARCHAR(100) '$.lineItemId',
                timecardDetailsTimecardHeaderId BIGINT '$.timecardHeaderId',
                timecardDetailsGridDate VARCHAR(50) '$.gridDate',
                timecardDetailsIsHalfDay VARCHAR(3) '$.isHalfDay',
                timecardDetailsTimeIn DECIMAL(9, 2) '$.timeIn',
                timecardDetailsIsNdb BIT '$.isNdb',
                timecardDetailsMeal1TimeOut DECIMAL(9, 2) '$.meal1TimeOut',
                timecardDetailsMeal1TimeIn DECIMAL(9, 2) '$.meal1TimeIn',
                timecardDetailsMeal2TimeOut DECIMAL(9, 2) '$.meal2TimeOut',
                timecardDetailsMeal2TimeIn DECIMAL(9, 2) '$.meal2TimeIn',
                timecardDetailsTimeOut DECIMAL(9, 2) '$.timeOut',
                tk1value VARCHAR(20) '$.tk1Value',
                tk2value VARCHAR(20) '$.tk2Value',
                tk3value VARCHAR(20) '$.tk3Value',
                tk4value VARCHAR(20) '$.tk4Value',
                tk5value VARCHAR(20) '$.tk5Value',
                tk6value VARCHAR(20) '$.tk6Value',
                tk7value VARCHAR(20) '$.tk7Value',
                tk8value VARCHAR(20) '$.tk8Value',
                tk9value VARCHAR(20) '$.tk9Value',
                tk10value VARCHAR(20) '$.tk10Value',
                timecardDetailsprojectLocationId INT '$.projectLocationId',
                timecardDetailsWorkStatus VARCHAR(15) '$.workStatus',
                timecardDetailsWorkZone VARCHAR(20) '$.workZone',
                timecardDetailsUnPaidTravelHoursFrom DECIMAL(9, 2) '$.unPaidTravelHoursFrom',
                timecardDetailsUnPaidTravelHoursTo DECIMAL(9, 2) '$.unPaidTravelHoursTo',
                travelHours DECIMAL(9, 2) '$.travelHours',
                timecardDetailsOccupation NVARCHAR(MAX) '$.occupation' AS JSON,
                timecardDetailsDealMemo NVARCHAR(MAX) '$.dealMemo' AS JSON,
                timecardDetailsStandardTime INT '$.standardTime',
                timecardDetailsIsApplyGracePeriod1 VARCHAR(3) '$.isApplyGracePeriod1',
                timecardDetailsIsApplyGracePeriod2 VARCHAR(3) '$.isApplyGracePeriod2',
                timecardDetailsIsApplyWrapPeriod VARCHAR(3) '$.isApplyWrapPeriod',
                timecardDetailsIsWalkingMeal1 VARCHAR(3) '$.isWalkingMeal1'
            )
            CROSS APPLY
            OPENJSON(timecardDetailsOccupation)
            WITH
            (
                dayOccCode VARCHAR(500) '$.occCode',
                dayJobTitle VARCHAR(255) '$.occDesc'
            )
            CROSS APPLY
            OPENJSON(timecardDetailsDealMemo)
            WITH
            (
                dmGuaranteedHours DECIMAL(18, 6) '$.guaranteeHours',
                dmnegotiationRate DECIMAL(16, 6) '$.negotiationRate'
            );
        --ORDER BY startOfWeek;





        DROP TABLE IF EXISTS #timecard_expenses_details;

        CREATE TABLE #timecard_expenses_details
        (
            id INT IDENTITY(1, 1),
			timecardExpenseId BIGINT,
            timecardHeaderId BIGINT,
            expenseAcct VARCHAR(20) NULL,
            expenseDate DATE NULL,
            expenseId INT NULL,
            expenseName VARCHAR(50) NULL,
            expenseRate DECIMAL(16, 6) NULL,
			expenseTrackingId VARCHAR(200) NULL,
			eorEmployeeId INT,
			expenseQuantity DECIMAL(13, 4) NULL,
			isdeleted BIT  NULL
                DEFAULT ((0)),
				expenseProjectLocationId INT,
				expenselocationId INT
        );

        INSERT INTO #timecard_expenses_details
        (
			timecardExpenseId,
            timecardHeaderId,
            expenseAcct,
            expenseDate,
            expenseId,
            expenseName,
            expenseRate,
			expenseTrackingId,
			eorEmployeeId,
			expenseQuantity,
			isdeleted,
			expenseProjectLocationId,
			expenselocationId
        )
        SELECT timecardExpenseId,
			   timecardHeaderId,
               expenseAcct,
               expenseDate,
               expenseId,
               expenseName,
               expenseRate,
			   expenseTrackingId,
			   eorEmployeeId,
			   expenseQuantity,
			   isdeleted,
			   expenseProjectLocationId,
			   NULL AS expenselocationId
        FROM
            OPENJSON(@json, '$.tcPayrollInput')
            WITH
            (
                timecards NVARCHAR(MAX) '$.timecards' AS JSON
            )
            CROSS APPLY
            OPENJSON(timecards)
            WITH
            (				
                timecardHeaderId BIGINT '$.timecardHeaderId',
                expenses NVARCHAR(MAX) '$.reimbursements' AS JSON,
                employee NVARCHAR(MAX) '$.employee' AS JSON
            )
            CROSS APPLY
            OPENJSON(expenses)
            WITH
            (   timecardExpenseId BIGINT '$.timecardExpenseId',
				expenseTrackingId VARCHAR(100) '$.expenseItemId',
                expenseName VARCHAR(50) '$.expenseName',
                expenseId SMALLINT '$.expenseDefId',
                expenseRate DECIMAL(16, 6) '$.expenseRate',
                expenseDate DATE '$.expenseDate',
                expenseAcct VARCHAR(20) '$.expenseTK1',
				expenseQuantity DECIMAL(13, 4) '$.expenseQuantity',
				isdeleted VARCHAR(3) '$.isDeleted',
				expenseProjectLocationId INT '$.projectLocationId'
            )
            CROSS APPLY
            OPENJSON(employee)
            WITH
            (
                eorEmployeeId VARCHAR(20) '$.eorEmployeeId',
                ssn VARCHAR(20) '$.Code'
            );	

			
			UPDATE tch SET
			tch.Batch_Id=ISNULL(@batchId,@P_Batch_Id)
			FROM #timecard_details t 
			JOIN CapsPay.Tc_Timecard_Header tch 
			ON tch.Timecard_Header_Id=t.timecardHeaderId
			--AND tch.Is_Deleted=
			where tch.Batch_Id!=ISNULL(@batchId,@P_Batch_Id)


        /*****eor id mapping******************************************************/

        UPDATE tc
        SET tc.eorId = cl.Eor_Id
        FROM #timecard_details tc
            JOIN CapsPay.Cl_Client cl
                ON tc.clientId = cl.Client_Id
                   AND cl.Is_Deleted = 0;

        UPDATE tc
        SET tc.clientId = cli.Client_Id,
            tc.eorId = cli.Eor_Id
        FROM #timecard_details tc
            JOIN CapsPay.Cl_Project proj
                ON tc.projectId = proj.Project_Id
            INNER JOIN CapsPay.Cl_Client cli
                ON cli.Client_Id = proj.Client_Id
                   AND cli.Is_Deleted = 0
        WHERE proj.Is_Deleted = 0
              AND tc.clientId IS NULL
              AND eorId IS NULL;
			 			
        UPDATE tc
        SET tc.ssn = empm.SSN,
            tc.isMaskSSN = 0,
            tc.employeeId = cl_emp.Employee_Id,
            tc.firstName = ISNULL(tc.firstName, cl_emp.First_Name),
            tc.lastName = ISNULL(tc.firstName, cl_emp.Last_Name)
        FROM #timecard_details tc
            JOIN CapsPay.Eo_Eor_Employee emp
                ON tc.eorEmployeeId = emp.Eor_Employee_Id
                   AND emp.Is_Deleted = 0
            JOIN CapsPay.Eo_Eor_Employee_Master empm
                ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                   AND empm.Is_Deleted = 0
          LEFT	  JOIN CapsPay.Em_Employee cl_emp
                ON cl_emp.Eor_Employee_Id = emp.Eor_Employee_Id
                   AND empm.Is_Deleted = 0
                   AND cl_emp.Client_Id = tc.clientId
                   AND
                   (
                       tc.ssn IS NULL
                       OR tc.isMaskSSN = 1
                   );

	UPDATE tc
	SET tc.ssn=cl_emp.Ssn, tc.isMaskSSN=0, tc.employeeId=cl_emp.Employee_Id
	FROM #timecard_details tc
	JOIN CapsPay.Em_Employee cl_emp ON RIGHT(tc.ssn, 4)=RIGHT(cl_emp.Ssn, 4)AND ISNULL(tc.ssn, '')!='' AND cl_emp.Client_Id=tc.clientId
	WHERE tc.isMaskSSN=1 AND tc.taxId IS NOT NULL AND ISNULL(tc.taxId, '')!='N/A' 
	AND((cl_emp.Is_Corp_Ind=1 AND cl_emp.Eor_Employee_Id IS NULL)
	OR(cl_emp.Eor_Employee_Id IS NOT NULL AND EXISTS (SELECT 1 
															FROM CapsPay.Eo_Eor_Employee emp
	WHERE emp.Employee_Type_Id=2 AND cl_emp.Eor_Employee_Id=emp.Eor_Employee_Id AND tc.eorId=emp.Eor_Id)))AND cl_emp.Is_Deleted=0 
	AND(REPLACE(REPLACE(REPLACE(tc.employeeName, ',', ''), ' ', ''), '''', '')=REPLACE(REPLACE(REPLACE(CONCAT(cl_emp.Last_Name, cl_emp.First_Name), ',', ''), ' ', ''), '''', '')
	OR REPLACE(REPLACE(REPLACE(tc.employeeName, ',', ''), ' ', ''), '''', '')=REPLACE(REPLACE(REPLACE(CONCAT(cl_emp.First_Name, cl_emp.Last_Name), ',', ''), ' ', ''), '''', ''));
	
	UPDATE tc
	SET tc.ssn=cl_emp.Ssn, tc.isMaskSSN=0, tc.employeeId=cl_emp.Employee_Id
	FROM #timecard_details tc
	     JOIN CapsPay.Em_Employee cl_emp ON RIGHT(tc.ssn, 4)=RIGHT(cl_emp.Ssn, 4)
		 AND cl_emp.Client_Id=tc.clientId AND ISNULL(tc.ssn, '')!=''
	WHERE tc.isMaskSSN=1 AND(tc.taxId IS NULL OR ISNULL(tc.taxId, '')='N/A')
	AND((cl_emp.Is_Corp_Ind=0 AND cl_emp.Eor_Employee_Id IS NULL)
	OR(cl_emp.Eor_Employee_Id IS NOT NULL AND EXISTS (SELECT 1
	         FROM CapsPay.Eo_Eor_Employee emp
    WHERE emp.Employee_Type_Id !=2 AND cl_emp.Eor_Employee_Id=emp.Eor_Employee_Id AND tc.eorId=emp.Eor_Id)))AND cl_emp.Is_Deleted=0 
	AND(REPLACE(REPLACE(REPLACE(tc.employeeName, ',', ''), ' ', ''), '''', '')=REPLACE(REPLACE(REPLACE(CONCAT(cl_emp.Last_Name, cl_emp.First_Name), ',', ''), ' ', ''), '''', '')
	OR REPLACE(REPLACE(REPLACE(tc.employeeName, ',', ''), ' ', ''), '''', '')=REPLACE(REPLACE(REPLACE(CONCAT(cl_emp.First_Name, cl_emp.Last_Name), ',', ''), ' ', ''), '''', ''));

	UPDATE tc
	SET tc.ssn=cl_emp.SSN, tc.isMaskSSN=0
	FROM #timecard_details tc
	JOIN CapsPay.Eo_Eor_Employee_Master cl_emp ON RIGHT(tc.ssn, 4)=RIGHT(cl_emp.SSN, 4)
	WHERE tc.isMaskSSN=1 AND ISNULL(tc.ssn, '')!=''
	AND REPLACE(REPLACE(REPLACE(tc.employeeName, ',', ''), ' ', ''), '''', '')=REPLACE(REPLACE(REPLACE(CONCAT(cl_emp.Last_Name, cl_emp.First_Name), ',', ''), ' ', ''), '''', '');
	
	UPDATE tc
	SET tc.ssn=cl_emp.SSN, tc.isMaskSSN=0
	FROM #timecard_details tc
	     JOIN CapsPay.Eo_Eor_Employee_Master cl_emp ON RIGHT(tc.ssn, 4)=RIGHT(cl_emp.SSN, 4)AND ISNULL(tc.ssn, '')!=''
	WHERE tc.isMaskSSN=1 AND REPLACE(REPLACE(REPLACE(tc.employeeName, ',', ''), ' ', ''), '''', '')=REPLACE(REPLACE(REPLACE(CONCAT(cl_emp.First_Name, cl_emp.Last_Name), ',', ''), ' ', ''), '''', '');
	
	
	UPDATE tc
	SET tc.ssn=cl_emp.Ssn, tc.isMaskSSN=0, tc.employeeId=cl_emp.Employee_Id
	FROM #timecard_details tc
	     JOIN CapsPay.Em_Employee cl_emp ON ISNULL(tc.ssn, '')='' AND cl_emp.Client_Id=tc.clientId
	WHERE tc.isMaskSSN=1 AND tc.taxId IS NOT NULL AND ISNULL(tc.taxId, '')!='N/A' AND((cl_emp.Is_Corp_Ind=1 AND cl_emp.Eor_Employee_Id IS NULL)OR(cl_emp.Eor_Employee_Id IS NOT NULL 
	AND EXISTS (SELECT 1
					FROM CapsPay.Eo_Eor_Employee emp
	 WHERE emp.Employee_Type_Id=2 AND cl_emp.Eor_Employee_Id=emp.Eor_Employee_Id AND tc.eorId=emp.Eor_Id)))AND cl_emp.Is_Deleted=0 
	 AND(REPLACE(REPLACE(REPLACE(tc.employeeName, ',', ''), ' ', ''), '''', '')=REPLACE(REPLACE(REPLACE(CONCAT(cl_emp.Last_Name, cl_emp.First_Name), ',', ''), ' ', ''), '''', '')
	 OR REPLACE(REPLACE(REPLACE(tc.employeeName, ',', ''), ' ', ''), '''', '')=REPLACE(REPLACE(REPLACE(CONCAT(cl_emp.First_Name, cl_emp.Last_Name), ',', ''), ' ', ''), '''', ''));

	UPDATE tc
	SET tc.ssn=cl_emp.Ssn, tc.isMaskSSN=0, tc.employeeId=cl_emp.Employee_Id
	FROM #timecard_details tc
	     JOIN CapsPay.Em_Employee cl_emp ON cl_emp.Client_Id=tc.clientId AND ISNULL(tc.ssn, '')=''
	WHERE tc.isMaskSSN=1 AND(tc.taxId IS NULL OR ISNULL(tc.taxId, '')='N/A')
	AND((cl_emp.Is_Corp_Ind=0 AND cl_emp.Eor_Employee_Id IS NULL)OR(cl_emp.Eor_Employee_Id IS NOT NULL 
	AND EXISTS (SELECT 1 FROM CapsPay.Eo_Eor_Employee emp
	 WHERE emp.Employee_Type_Id !=2 AND cl_emp.Eor_Employee_Id=emp.Eor_Employee_Id AND tc.eorId=emp.Eor_Id)))
	 AND cl_emp.Is_Deleted=0 
	 AND(REPLACE(REPLACE(REPLACE(tc.employeeName, ',', ''), ' ', ''), '''', '')=REPLACE(REPLACE(REPLACE(CONCAT(cl_emp.Last_Name, cl_emp.First_Name), ',', ''), ' ', ''), '''', '')
	 OR REPLACE(REPLACE(REPLACE(tc.employeeName, ',', ''), ' ', ''), '''', '')=REPLACE(REPLACE(REPLACE(CONCAT(cl_emp.First_Name, cl_emp.Last_Name), ',', ''), ' ', ''), '''', ''));

        -------MILITARY TIME LOGIC START---------  
        UPDATE tc
        SET tc.mTimeIn = CONVERT(INT, tc.timeIn) + (CONVERT(DECIMAL(4, 2), tc.timeIn - CONVERT(INT, tc.timeIn)) / 0.6)
        FROM #timecard_details tc
        WHERE tc.timeIn IS NOT NULL
              AND NOT EXISTS
        (
            SELECT 1
            FROM #timecard_details itc
            WHERE tc.timecardTrackingId = itc.timecardTrackingId
                  AND itc.isMilitaryTime = 1
        );

        --already in miltry time
        UPDATE tc
        SET tc.mTimeIn = tc.timeIn
        FROM #timecard_details tc
        WHERE tc.timeIn IS NOT NULL
              AND EXISTS
        (
            SELECT 1
            FROM #timecard_details itc
            WHERE tc.timecardTrackingId = itc.timecardTrackingId
                  AND itc.isMilitaryTime = 1
        );

        UPDATE tc
        SET tc.mNDBTimeOut = IIF(tc.NDBTimeOut < tc.timeIn, 24, 0)
                             + (CONVERT(INT, tc.NDBTimeOut)
                                + (CONVERT(DECIMAL(4, 2), tc.NDBTimeOut - CONVERT(INT, tc.NDBTimeOut)) / 0.6)
                               )
        FROM #timecard_details tc
        WHERE tc.NDBTimeOut IS NOT NULL
              AND NOT EXISTS
        (
            SELECT 1
            FROM #timecard_details itc
            WHERE tc.timecardTrackingId = itc.timecardTrackingId
                  AND itc.isMilitaryTime = 1
        );

        --already in miltry time
        UPDATE tc
        SET tc.mNDBTimeOut = tc.NDBTimeOut
        FROM #timecard_details tc
        WHERE tc.NDBTimeOut IS NOT NULL
              AND EXISTS
        (
            SELECT 1
            FROM #timecard_details itc
            WHERE tc.timecardTrackingId = itc.timecardTrackingId
                  AND itc.isMilitaryTime = 1
        );

        UPDATE tc
        SET tc.mNDBTimeIn = IIF((tc.NDBTimeIn < COALESCE(tc.NDBTimeOut, tc.timeIn) OR tc.NDBTimeIn < tc.timeIn), 24, 0)
                            + (CONVERT(INT, tc.NDBTimeIn)
                               + (CONVERT(DECIMAL(4, 2), tc.NDBTimeIn - CONVERT(INT, tc.NDBTimeIn)) / 0.6)
                              )
        FROM #timecard_details tc
        WHERE tc.NDBTimeIn IS NOT NULL
              AND NOT EXISTS
        (
            SELECT 1
            FROM #timecard_details itc
            WHERE tc.timecardTrackingId = itc.timecardTrackingId
                  AND itc.isMilitaryTime = 1
        );

        --already in miltry time
        UPDATE tc
        SET tc.mNDBTimeIn = tc.NDBTimeIn
        FROM #timecard_details tc
        WHERE tc.NDBTimeIn IS NOT NULL
              AND EXISTS
        (
            SELECT 1
            FROM #timecard_details itc
            WHERE tc.timecardTrackingId = itc.timecardTrackingId
                  AND itc.isMilitaryTime = 1
        );

        UPDATE tc
        SET tc.mMeal1TimeOut = IIF(
                                   (
                                       tc.meal1TimeOut < COALESCE(tc.NDBTimeIn, tc.NDBTimeOut, tc.timeIn)
                                       OR tc.meal1TimeOut < tc.NDBTimeOut
                                       OR tc.meal1TimeOut < tc.timeIn
                                   ),
                                   24,
                                   0)
                               + (CONVERT(INT, tc.meal1TimeOut)
                                  + (CONVERT(DECIMAL(4, 2), tc.meal1TimeOut - CONVERT(INT, tc.meal1TimeOut)) / 0.6)
                                 )
        FROM #timecard_details tc
        WHERE meal1TimeOut IS NOT NULL
              AND NOT EXISTS
        (
            SELECT 1
            FROM #timecard_details itc
            WHERE tc.timecardTrackingId = itc.timecardTrackingId
                  AND itc.isMilitaryTime = 1
        );

        --already in miltry time
        UPDATE tc
        SET tc.mMeal1TimeOut = tc.meal1TimeOut
        FROM #timecard_details tc
        WHERE meal1TimeOut IS NOT NULL
              AND EXISTS
        (
            SELECT 1
            FROM #timecard_details itc
            WHERE tc.timecardTrackingId = itc.timecardTrackingId
                  AND itc.isMilitaryTime = 1
        );



        UPDATE tc
        SET tc.mMeal1TimeIn = IIF(
                                  (
                                      tc.meal1TimeIn < COALESCE(tc.meal1TimeOut, tc.NDBTimeIn, tc.NDBTimeOut, tc.timeIn)
                                      OR tc.meal1TimeIn < tc.NDBTimeIn
                                      OR tc.meal1TimeIn < tc.NDBTimeOut
                                      OR tc.meal1TimeIn < tc.timeIn
                                  ),
                                  24,
                                  0)
                              + (CONVERT(INT, tc.meal1TimeIn)
                                 + (CONVERT(DECIMAL(4, 2), tc.meal1TimeIn - CONVERT(INT, tc.meal1TimeIn)) / 0.6)
                                )
        FROM #timecard_details tc
        WHERE tc.meal1TimeIn IS NOT NULL
              AND NOT EXISTS
        (
            SELECT 1
            FROM #timecard_details itc
            WHERE tc.timecardTrackingId = itc.timecardTrackingId
                  AND itc.isMilitaryTime = 1
        );

        --already in miltry time
        UPDATE tc
        SET tc.mMeal1TimeIn = tc.meal1TimeIn
        FROM #timecard_details tc
        WHERE tc.meal1TimeIn IS NOT NULL
              AND EXISTS
        (
            SELECT 1
            FROM #timecard_details itc
            WHERE tc.timecardTrackingId = itc.timecardTrackingId
                  AND itc.isMilitaryTime = 1
        );


        UPDATE tc
        SET tc.mMeal2TimeOut = IIF(
                                   (
                                       tc.meal2TimeOut < COALESCE(
                                                                     tc.meal1TimeIn,
                                                                     tc.meal1TimeOut,
                                                                     tc.NDBTimeIn,
                                                                     tc.NDBTimeOut,
                                                                     tc.timeIn
                                                                 )
                                       OR tc.meal2TimeOut < tc.meal1TimeOut
                                       OR tc.meal2TimeOut < tc.NDBTimeIn
                                       OR tc.meal2TimeOut < tc.NDBTimeOut
                                       OR tc.meal2TimeOut < tc.timeIn
                                   ),
                                   24,
                                   0)
                               + (CONVERT(INT, tc.meal2TimeOut)
                                  + (CONVERT(DECIMAL(4, 2), tc.meal2TimeOut - CONVERT(INT, tc.meal2TimeOut)) / 0.6)
                                 )
        FROM #timecard_details tc
        WHERE tc.meal2TimeOut IS NOT NULL
              AND NOT EXISTS
        (
            SELECT 1
            FROM #timecard_details itc
            WHERE tc.timecardTrackingId = itc.timecardTrackingId
                  AND itc.isMilitaryTime = 1
        );

        --already in miltry time
        UPDATE tc
        SET tc.mMeal2TimeOut = tc.meal2TimeOut
        FROM #timecard_details tc
        WHERE tc.meal2TimeOut IS NOT NULL
              AND EXISTS
        (
            SELECT 1
            FROM #timecard_details itc
            WHERE tc.timecardTrackingId = itc.timecardTrackingId
                  AND itc.isMilitaryTime = 1
        );


        UPDATE tc
        SET tc.mMeal2TimeIn = IIF(
                                  (
                                      tc.meal2TimeIn < COALESCE(
                                                                   tc.meal2TimeOut,
                                                                   tc.meal1TimeIn,
                                                                   tc.meal1TimeOut,
                                                                   tc.NDBTimeIn,
                                                                   tc.NDBTimeOut,
                                                                   tc.timeIn
                                                               )
                                      OR tc.meal2TimeIn < tc.meal1TimeIn
                                      OR tc.meal2TimeIn < tc.meal1TimeOut
                                      OR tc.meal2TimeIn < tc.NDBTimeIn
                                      OR tc.meal2TimeIn < tc.NDBTimeOut
                                      OR tc.meal2TimeIn < tc.timeIn
                                  ),
                                  24,
                                  0)
                              + (CONVERT(INT, tc.meal2TimeIn)
                                 + (CONVERT(DECIMAL(4, 2), tc.meal2TimeIn - CONVERT(INT, tc.meal2TimeIn)) / 0.6)
                                )
        FROM #timecard_details tc
        WHERE tc.meal2TimeIn IS NOT NULL
              AND NOT EXISTS
        (
            SELECT 1
            FROM #timecard_details itc
            WHERE tc.timecardTrackingId = itc.timecardTrackingId
                  AND itc.isMilitaryTime = 1
        );

        --already in miltry time
        UPDATE tc
        SET tc.mMeal2TimeIn = tc.meal2TimeIn
        FROM #timecard_details tc
        WHERE tc.meal2TimeIn IS NOT NULL
              AND EXISTS
        (
            SELECT 1
            FROM #timecard_details itc
            WHERE tc.timecardTrackingId = itc.timecardTrackingId
                  AND itc.isMilitaryTime = 1
        );

        UPDATE tc
        SET tc.mTimeOut = IIF(
                              (
                                  tc.timeOut < COALESCE(
                                                           tc.meal2TimeIn,
                                                           tc.meal2TimeOut,
                                                           tc.meal1TimeIn,
                                                           tc.meal1TimeOut,
                                                           tc.NDBTimeIn,
                                                           tc.NDBTimeOut,
                                                           tc.timeIn
                                                       )
                                  OR tc.timeOut < tc.meal2TimeOut
                                  OR tc.timeOut < tc.meal1TimeIn
                                  OR tc.timeOut < tc.meal1TimeOut
                                  OR tc.timeOut < tc.NDBTimeIn
                                  OR tc.timeOut < tc.NDBTimeOut
                                  OR tc.timeOut < tc.timeIn
                              ),
                              24,
                              0)
                          + (CONVERT(INT, tc.timeOut)
                             + (CONVERT(DECIMAL(4, 2), tc.timeOut - CONVERT(INT, tc.timeOut)) / 0.6)
                            )
        FROM #timecard_details tc
        WHERE tc.timeOut IS NOT NULL
              AND NOT EXISTS
        (
            SELECT 1
            FROM #timecard_details itc
            WHERE tc.timecardTrackingId = itc.timecardTrackingId
                  AND itc.isMilitaryTime = 1
        );

        --already in miltry time
        UPDATE tc
        SET tc.mTimeOut = tc.timeOut
        FROM #timecard_details tc
        WHERE tc.timeOut IS NOT NULL
              AND EXISTS
        (
            SELECT 1
            FROM #timecard_details itc
            WHERE tc.timecardTrackingId = itc.timecardTrackingId
                  AND itc.isMilitaryTime = 1
        );

        -------MILITARY TIME LOGIC END---------  

        DROP TABLE IF EXISTS #startOfWeeks;

        CREATE TABLE #startOfWeeks
        (
            id INT IDENTITY(0, 1),
            startOfWeek DATE
        );

        INSERT INTO #startOfWeeks
        (
            startOfWeek
        )
        SELECT DISTINCT
               startOfWeek
        FROM #timecard_details
        WHERE startOfWeek IS NOT NULL;

        DROP TABLE IF EXISTS #griddates;

        CREATE TABLE #griddates
        (
            startOfWeek DATE,
            gridDate DATE,
            gridIndex TINYINT
        );

        DECLARE @startWeekCount INT =
                (
                    SELECT COUNT(DISTINCT startOfWeek)FROM #timecard_details
                );
        DECLARE @i TINYINT = 0;
        DECLARE @j INT = 0;
        WHILE (@j < @startWeekCount)
        BEGIN

            WHILE (@i < 7)
            BEGIN
                INSERT INTO #griddates
                (
                    startOfWeek,
                    gridDate,
                    gridIndex
                )
                SELECT st.startOfWeek,
                       DATEADD(DAY, @i, st.startOfWeek),
                       @i
                FROM #startOfWeeks st
                WHERE st.id = @j;
                SET @i = @i + 1;
            END;
            SET @i = 0;
            SET @j = @j + 1;
        END;
        UPDATE tc
        SET defaultMsgs = ''
        FROM #timecard_details tc;
        UPDATE tc
        SET tc.isErrored = 1,
            tc.defaultMsgs = defaultMsgs + 'input earned date is null or not in date format; '
        FROM #timecard_details tc
        WHERE tc.gridDate IS NULL;

        UPDATE tc
        SET tc.isErrored = 1,
            tc.defaultMsgs = defaultMsgs + 'start of week is null or not in date format; '
        FROM #timecard_details tc
        WHERE tc.startOfWeek IS NULL;

        UPDATE tc
        SET tc.gridIndex = gi.gridIndex
        FROM #timecard_details tc
            JOIN #griddates gi
                ON gi.startOfWeek = tc.startOfWeek
                   AND gi.gridDate = tc.gridDate;




        UPDATE tc
        SET tc.contractType = conttype.Contract_Type
        FROM CapsPay.Cl_Project proj
            JOIN #timecard_details tc
                ON proj.Project_Id = tc.projectId
            JOIN CapsPay.Hg_Contract_Type conttype
                ON conttype.Contract_Type_Id = proj.Contract_Type_Id
        WHERE tc.contractType IS NULL;

        UPDATE tc
        SET tc.clientType = cltype.Client_Type
        FROM CapsPay.Cl_Client cl
            JOIN #timecard_details tc
                ON cl.Client_Id = tc.clientId
            JOIN CapsPay.Cl_Client_Type cltype
                ON cltype.Client_Type_Id = cl.Client_Type_Id;

        UPDATE tc
        SET tc.batchStatus = pb.Batch_Status,
            tc.batchType = pb.Batch_Type
        FROM #timecard_details tc
            JOIN CapsPay.Pa_Batch pb
                ON tc.batchId = pb.Batch_Id;

        UPDATE tc
        SET tc.projectLocationID =  ISNULL(tc.projectLocationID,projloc.Project_Location_Id)
        FROM #timecard_details tc
            JOIN CapsPay.Cl_Project_Location projloc
                ON tc.projectId = projloc.Project_Id
                   AND projloc.Is_Deleted = 0
            JOIN CapsPay.Su_Location loc
                ON loc.Location_Id = projloc.Location_Id
                   AND loc.Is_Deleted = 0

		
        UPDATE tc
        SET 
            tc.locationId = ISNULL(projloc.Location_Id,loc.Location_Id),
            tc.geocode = ISNULL(projloc.Geocode,loc.Geocode),
            tc.locationCode = loc.Loc_Code,
            tc.zipCode = ISNULL(projloc.Zip,loc.Zip)
        FROM #timecard_details tc
            JOIN CapsPay.Cl_Project_Location projloc
                ON tc.projectId = projloc.Project_Id
				AND tc.projectLocationID = projloc.Project_Location_Id
                   AND projloc.Is_Deleted = 0
            JOIN CapsPay.Su_Location loc
                ON loc.Location_Id = projloc.Location_Id
                   AND loc.Is_Deleted = 0

        UPDATE tc
        SET tc.batchStatus = pb.Batch_Status,
            tc.batchType = pb.Batch_Type
        FROM #timecard_details tc
            JOIN CapsPay.Pa_Batch pb
                ON tc.batchId = pb.Batch_Id;

        WITH minProjectLocation
        AS (SELECT tc.timecardTrackingId,
                   MIN(projloc.Project_Location_Id) AS project_location_id
            FROM #timecard_details tc
                JOIN CapsPay.Cl_Project_Location projloc
                    ON tc.projectId = projloc.Project_Id
                       AND projloc.Is_Deleted = 0
            GROUP BY tc.timecardTrackingId),
             defaultLocationDetails
        AS (SELECT mprojloc.timecardTrackingId,
                   mprojloc.project_location_id,
                   projloc.Location_Id,
                   loc.Loc_State,
                   loc.Loc_Code,
                   projloc.Geocode
            FROM minProjectLocation mprojloc
                JOIN CapsPay.Cl_Project_Location projloc
                    ON mprojloc.project_location_id = projloc.Project_Location_Id
                       AND projloc.Is_Deleted = 0
                JOIN CapsPay.Su_Location loc
                    ON projloc.Location_Id = loc.Location_Id
                       AND loc.Is_Deleted = 0)
        UPDATE tc
        SET isErrored = 1,
            tc.projectLocationID = defloc.project_location_id,
            tc.locationId = defloc.Location_Id,
            tc.geocode = defloc.Geocode,
            tc.locationCode = defloc.Loc_Code,
            tc.defaultMsgs = defaultMsgs + 'Location details defaulted for the date '
                             + CONVERT(VARCHAR(50), tc.gridDate) + '; '
        FROM #timecard_details tc
            JOIN defaultLocationDetails defloc
                ON ISNULL(tc.timecardTrackingId, tc.projectLocationID) = ISNULL(
                                                                                   defloc.timecardTrackingId,
                                                                                   defloc.project_location_id
                                                                               )
        WHERE tc.projectLocationID IS NULL
              AND tc.gridDate IS NOT NULL;

        UPDATE tc
        SET tc.firstName = cl_emp.First_Name,
            tc.lastName = cl_emp.Last_Name,
            tc.employeeId = cl_emp.Employee_Id
        FROM #timecard_details tc
            JOIN CapsPay.Em_Employee cl_emp
                ON tc.ssn = cl_emp.Ssn
                   AND ISNULL(tc.ssn, '') != ''
                   AND tc.taxId IS NOT NULL
                   AND ISNULL(tc.taxId, '') != 'N/A'
                   AND
                   (
                       (
                           cl_emp.Is_Corp_Ind = 1
                           AND cl_emp.Eor_Employee_Id IS NULL
                       )
                       OR
                       (
                           cl_emp.Eor_Employee_Id IS NOT NULL
                           AND EXISTS
                               (
                                   SELECT 1
                                   FROM CapsPay.Eo_Eor_Employee emp
                                   WHERE emp.Employee_Type_Id = 2
                                         AND cl_emp.Eor_Employee_Id = emp.Eor_Employee_Id
                                         AND tc.eorId = emp.Eor_Id
                               )
                       )
                   )
                   AND cl_emp.Is_Deleted = 0
        WHERE tc.clientId = cl_emp.Client_Id
              AND tc.employeeId IS NULL;


        UPDATE tc
        SET tc.firstName = cl_emp.First_Name,
            tc.lastName = cl_emp.Last_Name,
            tc.employeeId = cl_emp.Employee_Id
        FROM #timecard_details tc
            JOIN CapsPay.Em_Employee cl_emp
                ON tc.ssn = cl_emp.Ssn
                   AND ISNULL(tc.ssn, '') != ''
                   AND
                   (
                       tc.taxId IS NULL
                       OR ISNULL(tc.taxId, '') = 'N/A'
                   )
                   AND
                   (
                       (
                           cl_emp.Is_Corp_Ind = 0
                           AND cl_emp.Eor_Employee_Id IS NULL
                       )
                       OR
                       (
                           cl_emp.Eor_Employee_Id IS NOT NULL
                           AND EXISTS
                               (
                                   SELECT 1
                                   FROM CapsPay.Eo_Eor_Employee emp
                                   WHERE emp.Employee_Type_Id != 2
                                         AND cl_emp.Eor_Employee_Id = emp.Eor_Employee_Id
                                         AND tc.eorId = emp.Eor_Id
                               )
                       )
                   )
                   AND cl_emp.Is_Deleted = 0
        WHERE tc.clientId = cl_emp.Client_Id
              AND tc.employeeId IS NULL;

			        DROP TABLE  IF EXISTS #defaultUnions
					SELECT DISTINCT
			       ISNULL(tc.unionId, un.Union_Id) AS unionId,
			       cont.Contract_Id,
			       ISNULL(tc.unionLocalId, un.Union_Local_Id) AS unionLocalId,
			       un.Description AS description,
			       un.Is_Non_Union AS isNonUnion,
			       un.Is_Allow_Ot_Premium AS isAllowOtPremium,
			       cont.Is_Hide_Drive_Time AS isHideDriveTime,
			       cont.Is_Hide_Unpaid_Travel AS isHideUnpaidTravel,
			       projloc.Project_Location_Id AS projectLocationID,
			       un.Union_Local_Id,
			       projemp.Project_Employee_Id,
			       occ.Occupation_Id,
			       schedocc.Schedule_Occupation_Id,
			       sched.Schedule_Id,
			       tc.timecardTrackingId,
			       un.Union_Id AS Union_Id,
			       contworkloc.Contract_Work_Location_Id,
				   sched.Union_Contract_Id
				   INTO #defaultUnions
			FROM CapsPay.Em_Project_Employee projemp
			    JOIN CapsPay.Cl_Project proj
			        ON proj.Project_Id = projemp.Project_Id
			           AND proj.Is_Deleted = 0
			    JOIN CapsPay.Em_Employee clemp
			        ON clemp.Employee_Id = projemp.Employee_Id
			           AND clemp.Is_Deleted = 0
			           AND clemp.Client_Id = proj.Client_Id
			    JOIN CapsPay.Hg_Union_Contract uncont
			        ON uncont.Union_Contract_Id = projemp.Union_Contract_Id
			           AND uncont.Is_Deleted = 0
			    JOIN CapsPay.Hg_Contract cont
			        ON cont.Contract_Id = uncont.Contract_Id
			           AND cont.Is_Deleted = 0
			           AND cont.Contract_Type_Id = proj.Contract_Type_Id
			    JOIN CapsPay.Ax_Union_Local un
			        ON un.Union_Local_Id = uncont.Union_Local_Id
			           AND un.Is_Deleted = 0
			    JOIN CapsPay.Cl_Client cl
			        ON cl.Client_Id = proj.Client_Id
			           AND cl.Is_Deleted = 0
			    LEFT JOIN CapsPay.Cl_Project_Contract projcont
			        ON projcont.Project_Id = proj.Project_Id
			           AND projcont.Contract_Id = cont.Contract_Id
			           AND projcont.Is_Deleted = 0
			    JOIN CapsPay.Cl_Client_Contract clcont
			        ON clcont.Contract_Id = cont.Contract_Id
			           AND clcont.Client_Id = cl.Client_Id
			           AND clcont.Is_Deleted = 0
			           AND ISNULL(projcont.Contract_Id, clcont.Contract_Id) = cont.Contract_Id
			    JOIN CapsPay.Hg_Contract_Work_Location contworkloc
			        ON contworkloc.Contract_Id = cont.Contract_Id
			           AND contworkloc.Is_Deleted = 0
			    JOIN CapsPay.Cl_Project_Location projloc
			        ON projloc.Project_Id = proj.Project_Id
			           AND projloc.Is_Deleted = 0
			           AND projloc.Location_Id = contworkloc.Location_Id
			    JOIN CapsPay.Hg_Schedule sched
			        ON sched.Union_Contract_Id = uncont.Union_Contract_Id
			           AND sched.Is_Deleted = 0
			    JOIN CapsPay.Hg_Schedule_Occupation schedocc
			        ON schedocc.Schedule_Id = sched.Schedule_Id
			           AND schedocc.Is_Deleted = 0
			    JOIN CapsPay.Em_Occupation occ
			        ON occ.Schedule_Occupation_Id = schedocc.Schedule_Occupation_Id
			           AND occ.Project_Employee_Id = projemp.Project_Employee_Id
			           AND occ.Is_Deleted = 0
			    JOIN #timecard_details tc
			        ON projemp.Project_Id = tc.ProjectId
			           AND
			           (
			               tc.occupationCode = schedocc.Occ_Code
			               OR tc.jobTitle = schedocc.Description
			           )
			           AND
			           (
			               un.Union_Local_Id = tc.unionlocalid
			               OR un.Union_Id = tc.unionid
			           )
			           AND clemp.Eor_Employee_Id = tc.EorEmployeeId
			WHERE projemp.Is_Deleted = 0;			

		--IF NOT EXISTS(SELECT 1 FROM #defaultUnions)
		--BEGIN
		DROP TABLE IF EXISTS #defaultUnions2;
        SELECT DISTINCT
               ISNULL(tc.unionId, t2.Union_Id) AS unionId,
               t2.Description AS description,
               ISNULL(tc.unionLocalId, t2.Union_Local_Id) AS unionLocalId,
               t2.Is_Non_Union AS isNonUnion,
               t2.Is_Allow_Ot_Premium AS isAllowOtPremium,
               co.Is_Hide_Drive_Time AS isHideDriveTime,
               co.Is_Hide_Unpaid_Travel AS isHideUnpaidTravel,
               tc.projectLocationID,
               s.Schedule_Id,
               s.Union_Contract_Id,
               tc.timecardTrackingId,
			   schedocc.Schedule_Occupation_Id,
			   t2.Union_Id AS Union_Id,
			   t1.Contract_Id,
			   contworkloc.Contract_Work_Location_Id
            INTO #defaultUnions2
        FROM #timecard_details tc
            INNER JOIN CapsPay.Cl_Project_Location projloc
				ON (
                       projloc.Zip = tc.zipCode
                       OR LEFT(projloc.Zip, 5) = tc.zipCode
                   )
                   AND tc.projectId = projloc.Project_Id
                   AND projloc.Is_Deleted = 0
				   AND projloc.Project_Location_Id = tc.projectLocationID
            INNER JOIN CapsPay.Hg_Contract_Work_Location contworkloc WITH (NOLOCK)
                ON projloc.Location_Id = contworkloc.Location_Id
                   AND contworkloc.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Union_Contract t1 WITH (NOLOCK)
                ON contworkloc.Contract_Id = t1.Contract_Id
                   AND t1.Is_Deleted = 0
            INNER JOIN CapsPay.Ax_Union_Local t2 WITH (NOLOCK)
                ON t1.Union_Local_Id = t2.Union_Local_Id
                   AND t2.Is_Deleted = 0 AND (t2.Union_Local_Id=tc.unionlocalid OR t2.Union_Id=tc.unionid)
            --INNER JOIN CapsPay.Hg_Contract_Work_Location t4  WITH (NOLOCK) ON t4.Contract_Id = t1.Contract_Id AND t4.Is_Deleted = 0  
            INNER JOIN CapsPay.Hg_Contract co WITH (NOLOCK)
                ON co.Contract_Id = t1.Contract_Id
                   AND co.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Schedule s WITH (NOLOCK)
                ON s.Union_Contract_Id = t1.Union_Contract_Id  
                   AND s.Is_Deleted = 0
				   JOIN CapsPay.Hg_Schedule_Occupation schedocc ON schedocc.Schedule_Id = s.Schedule_Id AND schedocc.Is_Deleted = 0  
				   AND schedocc.Is_Active= 1 
				   AND ( tc.occupationCode = schedocc.Occ_Code OR tc.jobTitle = schedocc.Description)
            LEFT OUTER JOIN CapsPay.Cl_Client_Contract cc WITH (NOLOCK)
                ON cc.Contract_Id = t1.Contract_Id
                   AND cc.Is_Deleted = 0
                   AND cc.Client_Id = tc.clientId
            LEFT OUTER JOIN CapsPay.Cl_Project_Contract prc WITH (NOLOCK)
                ON prc.Contract_Id = t1.Contract_Id
                   AND prc.Is_Deleted = 0
                   AND prc.Project_Id = tc.projectId
            INNER JOIN CapsPay.Hg_Contract_Type cont_type WITH (NOLOCK)
                ON cont_type.Contract_Type_Id = co.Contract_Type_Id
			LEFT JOIN CapsPay.Hg_Contract_Hire_Location conthireloc ON conthireloc.Contract_Id = co.Contract_Id
			AND cc.Is_Deleted=0
			
        WHERE t1.Is_Deleted = 0
              AND cont_type.Contract_Type = tc.contractType
              AND
              (
                  cc.Contract_Id IS NOT NULL
                  OR prc.Contract_Id IS NOT NULL
              )
              AND (s.Timecard_Type_Id != 5)
			  AND (tc.hireLocationId IS NULL OR conthireloc.Hire_Location_Id=tc.hireLocationId)
			  --END


        UPDATE tc
        SET tc.projectEmployeeId = projemp.Project_Employee_Id,
            tc.eorEmployeeId = ISNULL(tc.eorEmployeeId,cl_emp.Eor_Employee_Id)
        FROM #timecard_details tc
            JOIN CapsPay.Em_Employee cl_emp
                ON tc.clientId = cl_emp.Client_Id
                   AND cl_emp.Is_Deleted = 0
                   AND tc.ssn = cl_emp.Ssn
                   AND tc.employeeId = cl_emp.Employee_Id
                   AND cl_emp.Is_Deleted = 0
                   AND ISNULL(tc.ssn, '') != ''
            JOIN CapsPay.Em_Project_Employee projemp
                ON cl_emp.Employee_Id = projemp.Employee_Id
                   AND projemp.Project_Id = tc.projectId
                   AND projemp.Is_Deleted = 0
				JOIN  #defaultUnions un
				ON un.Project_Employee_Id = projemp.Project_Employee_Id
				   --AND	projemp.Is_Draft = 1;

        UPDATE tc
        SET tc.projectEmployeeId = projemp.Project_Employee_Id,
            tc.eorEmployeeId = ISNULL(tc.eorEmployeeId,cl_emp.Eor_Employee_Id)
        FROM #timecard_details tc
            JOIN CapsPay.Em_Employee cl_emp
                ON tc.clientId = cl_emp.Client_Id
                   AND cl_emp.Is_Deleted = 0
                   AND tc.employeeId = cl_emp.Employee_Id
                   AND cl_emp.Is_Deleted = 0
            JOIN CapsPay.Em_Project_Employee projemp
                ON cl_emp.Employee_Id = projemp.Employee_Id
                   AND projemp.Project_Id = tc.projectId
                   AND projemp.Is_Deleted = 0
				   --AND	projemp.Is_Draft = 1
        WHERE tc.projectEmployeeId IS NULL;

        UPDATE tc
        SET tc.firstName = empm.First_Name,
            tc.lastName = empm.Last_Name
        FROM #timecard_details tc
            JOIN CapsPay.Eo_Eor_Employee_Master empm
                ON tc.ssn = empm.SSN
                   AND empm.Is_Deleted = 0
                   AND ISNULL(tc.ssn, '') != '';

        UPDATE tc
        SET tc.isErrored = 1,
            tc.defaultMsgs = CONCAT(defaultMsgs, 'Employee SSN is masked;'),
            tc.eorEmployeeId = ISNULL(tc.eorEmployeeId,cl_emp.Eor_Employee_Id),
            tc.employeeId = cl_emp.Employee_Id,
            tc.firstName = cl_emp.First_Name,
            tc.lastName = cl_emp.Last_Name,
            tc.projectEmployeeId = projemp.Project_Employee_Id,
            tc.ssn = cl_emp.Ssn
        FROM #timecard_details tc
            JOIN CapsPay.Em_Employee cl_emp
                ON tc.clientId = cl_emp.Client_Id
                   AND cl_emp.Is_Deleted = 0
                   AND RIGHT(tc.ssn, 4) = RIGHT(cl_emp.Ssn, 4)
                   AND tc.clientId = cl_emp.Client_Id
                   AND ISNULL(tc.ssn, '') != ''
                   AND
                   (
                       (tc.employeeName = CONCAT(cl_emp.First_Name, ' ', cl_emp.Last_Name))
                       OR (tc.employeeName = CONCAT(cl_emp.Last_Name, ' ', cl_emp.First_Name))
                       OR (tc.employeeName = CONCAT(cl_emp.First_Name, ',', cl_emp.Last_Name))
                       OR (tc.employeeName = CONCAT(cl_emp.Last_Name, ',', cl_emp.First_Name))
                       OR (tc.employeeName = CONCAT(cl_emp.First_Name, ', ', cl_emp.Last_Name))
                       OR (tc.employeeName = CONCAT(cl_emp.Last_Name, ', ', cl_emp.First_Name))
					   OR(tc.employeeName=REPLACE(REPLACE(CONCAT(TRIM(cl_emp.First_Name), TRIM(cl_emp.Last_Name)), ' ', ''), ',', ''))
					   OR(tc.employeeName=REPLACE(REPLACE(CONCAT(TRIM(cl_emp.Last_Name), TRIM(cl_emp.First_Name)), ' ', ''), ',', '')))
                   AND tc.taxId IS NOT NULL
                   AND ISNULL(tc.taxId, '') != 'N/A'
                   AND
                   (
                       (
                           cl_emp.Is_Corp_Ind = 1
                           AND cl_emp.Eor_Employee_Id IS NULL
                       )
                       OR
                       (
                           cl_emp.Eor_Employee_Id IS NOT NULL
                           AND EXISTS
                               (
                                   SELECT 1
                                   FROM CapsPay.Eo_Eor_Employee emp
                                   WHERE emp.Employee_Type_Id = 2
                                         AND cl_emp.Eor_Employee_Id = emp.Eor_Employee_Id
                                         AND tc.eorId = emp.Eor_Id
                               )
                       )
                   )
                   AND cl_emp.Is_Deleted = 0
            JOIN CapsPay.Em_Project_Employee projemp
                ON cl_emp.Employee_Id = projemp.Employee_Id
                   AND projemp.Project_Id = tc.projectId
                   AND projemp.Is_Deleted = 0
        WHERE (
                  tc.projectEmployeeId IS NULL
                  OR tc.employeeId IS NULL
              );


        UPDATE tc
        SET tc.isErrored = 1,
            tc.defaultMsgs = CONCAT(defaultMsgs, 'Employee SSN is masked;'),
            tc.eorEmployeeId = ISNULL(tc.eorEmployeeId,cl_emp.Eor_Employee_Id),
            tc.employeeId = cl_emp.Employee_Id,
            tc.firstName = cl_emp.First_Name,
            tc.lastName = cl_emp.Last_Name,
            tc.projectEmployeeId = projemp.Project_Employee_Id,
            tc.ssn = cl_emp.Ssn
        FROM #timecard_details tc
            JOIN CapsPay.Em_Employee cl_emp
                ON tc.clientId = cl_emp.Client_Id
                   AND cl_emp.Is_Deleted = 0
                   AND RIGHT(tc.ssn, 4) = RIGHT(cl_emp.Ssn, 4)
                   AND tc.clientId = cl_emp.Client_Id
                   AND ISNULL(tc.ssn, '') != ''
				    AND((tc.employeeName=CONCAT(cl_emp.First_Name, ' ', cl_emp.Last_Name))
					 OR(tc.employeeName=CONCAT(cl_emp.Last_Name, ' ', cl_emp.First_Name))
					 OR(tc.employeeName=CONCAT(cl_emp.First_Name, ',', cl_emp.Last_Name))
					 OR(tc.employeeName=CONCAT(cl_emp.Last_Name, ',', cl_emp.First_Name))
					 OR(tc.employeeName=CONCAT(cl_emp.First_Name, ', ', cl_emp.Last_Name))
					 OR(tc.employeeName=CONCAT(cl_emp.Last_Name, ', ', cl_emp.First_Name))
					 OR(tc.employeeName=REPLACE(REPLACE(CONCAT(TRIM(cl_emp.First_Name), TRIM(cl_emp.Last_Name)), ' ', ''), ',', ''))
					 OR(tc.employeeName=REPLACE(REPLACE(CONCAT(TRIM(cl_emp.Last_Name), TRIM(cl_emp.First_Name)), ' ', ''), ',', '')))
                   AND
                   (
                       tc.taxId IS NULL
                       OR ISNULL(tc.taxId, '') = 'N/A'
                   )
                   AND
                   (
                       (
                           cl_emp.Is_Corp_Ind = 0
                           AND cl_emp.Eor_Employee_Id IS NULL
                       )
                       OR
                       (
                           cl_emp.Eor_Employee_Id IS NOT NULL
                           AND EXISTS
                               (
                                   SELECT 1
                                   FROM CapsPay.Eo_Eor_Employee emp
                                   WHERE emp.Employee_Type_Id != 2
                                         AND cl_emp.Eor_Employee_Id = emp.Eor_Employee_Id
                                         AND tc.eorId = emp.Eor_Id
                               )
                       )
                   )
                   AND cl_emp.Is_Deleted = 0
            JOIN CapsPay.Em_Project_Employee projemp
                ON cl_emp.Employee_Id = projemp.Employee_Id
                   AND projemp.Project_Id = tc.projectId
                   AND projemp.Is_Deleted = 0
        WHERE (
                  tc.projectEmployeeId IS NULL
                  OR tc.employeeId IS NULL
              );

        UPDATE tc
        SET tc.isErrored = 1,
            tc.defaultMsgs = CONCAT(defaultMsgs, 'Client Employee SSN is masked;'),
            tc.eorEmployeeId = ISNULL(tc.eorEmployeeId,cl_emp.Eor_Employee_Id),
            tc.employeeId = cl_emp.Employee_Id,
            tc.firstName = cl_emp.First_Name,
            tc.lastName = cl_emp.Last_Name,
            tc.ssn = cl_emp.Ssn
        FROM #timecard_details tc
            JOIN CapsPay.Em_Employee cl_emp
                ON tc.clientId = cl_emp.Client_Id
                   AND cl_emp.Is_Deleted = 0
                   AND RIGHT(tc.ssn, 4) = RIGHT(cl_emp.Ssn, 4)
                   AND tc.clientId = cl_emp.Client_Id
                   AND ISNULL(tc.ssn, '') != ''
				    AND((tc.employeeName=CONCAT(cl_emp.First_Name, ' ', cl_emp.Last_Name))
					 OR(tc.employeeName=CONCAT(cl_emp.Last_Name, ' ', cl_emp.First_Name))
					 OR(tc.employeeName=CONCAT(cl_emp.First_Name, ',', cl_emp.Last_Name))
					 OR(tc.employeeName=CONCAT(cl_emp.Last_Name, ',', cl_emp.First_Name))
					 OR(tc.employeeName=CONCAT(cl_emp.First_Name, ', ', cl_emp.Last_Name))
					 OR(tc.employeeName=CONCAT(cl_emp.Last_Name, ', ', cl_emp.First_Name))
					 OR(tc.employeeName=REPLACE(REPLACE(CONCAT(TRIM(cl_emp.First_Name), TRIM(cl_emp.Last_Name)), ' ', ''), ',', ''))
					 OR(tc.employeeName=REPLACE(REPLACE(CONCAT(TRIM(cl_emp.Last_Name), TRIM(cl_emp.First_Name)), ' ', ''), ',', '')))
                   AND tc.taxId IS NOT NULL
                   AND ISNULL(tc.taxId, '') != 'N/A'
                   AND
                   (
                       (
                           cl_emp.Is_Corp_Ind = 1
                           AND cl_emp.Eor_Employee_Id IS NULL
                       )
                       OR
                       (
                           cl_emp.Eor_Employee_Id IS NOT NULL
                           AND EXISTS
                               (
                                   SELECT 1
                                   FROM CapsPay.Eo_Eor_Employee emp
                                   WHERE emp.Employee_Type_Id = 2
                                         AND cl_emp.Eor_Employee_Id = emp.Eor_Employee_Id
                                         AND tc.eorId = emp.Eor_Id
                               )
                       )
                   )
                   AND cl_emp.Is_Deleted = 0
        WHERE tc.employeeId IS NULL;

        UPDATE tc
        SET tc.isErrored = 1,
            tc.defaultMsgs = CONCAT(defaultMsgs, 'Client Employee SSN is masked;'),
            tc.eorEmployeeId = ISNULL(tc.eorEmployeeId,cl_emp.Eor_Employee_Id),
            tc.employeeId = cl_emp.Employee_Id,
            tc.firstName = cl_emp.First_Name,
            tc.lastName = cl_emp.Last_Name,
            tc.ssn = cl_emp.Ssn
        FROM #timecard_details tc
            JOIN CapsPay.Em_Employee cl_emp
                ON tc.clientId = cl_emp.Client_Id
                   AND cl_emp.Is_Deleted = 0
                   AND RIGHT(tc.ssn, 4) = RIGHT(cl_emp.Ssn, 4)
                   AND tc.clientId = cl_emp.Client_Id
                   AND ISNULL(tc.ssn, '') != ''
				    AND((tc.employeeName=CONCAT(cl_emp.First_Name, ' ', cl_emp.Last_Name))
					 OR(tc.employeeName=CONCAT(cl_emp.Last_Name, ' ', cl_emp.First_Name))
					 OR(tc.employeeName=CONCAT(cl_emp.First_Name, ',', cl_emp.Last_Name))
					 OR(tc.employeeName=CONCAT(cl_emp.Last_Name, ',', cl_emp.First_Name))
					 OR(tc.employeeName=CONCAT(cl_emp.First_Name, ', ', cl_emp.Last_Name))
					 OR(tc.employeeName=CONCAT(cl_emp.Last_Name, ', ', cl_emp.First_Name))
					 OR(tc.employeeName=REPLACE(REPLACE(CONCAT(TRIM(cl_emp.First_Name), TRIM(cl_emp.Last_Name)), ' ', ''), ',', ''))
					 OR(tc.employeeName=REPLACE(REPLACE(CONCAT(TRIM(cl_emp.Last_Name), TRIM(cl_emp.First_Name)), ' ', ''), ',', '')))
                   AND
                   (
                       tc.taxId IS NULL
                       OR ISNULL(tc.taxId, '') = 'N/A'
                   )
                   AND
                   (
                       (
                           cl_emp.Is_Corp_Ind = 0
                           AND cl_emp.Eor_Employee_Id IS NULL
                       )
                       OR
                       (
                           cl_emp.Eor_Employee_Id IS NOT NULL
                           AND EXISTS
                               (
                                   SELECT 1
                                   FROM CapsPay.Eo_Eor_Employee emp
                                   WHERE emp.Employee_Type_Id != 2
                                         AND cl_emp.Eor_Employee_Id = emp.Eor_Employee_Id
                                         AND tc.eorId = emp.Eor_Id
                               )
                       )
                   )
                   AND cl_emp.Is_Deleted = 0
        WHERE tc.employeeId IS NULL;

    --    DROP TABLE IF EXISTS #defaultUnions;
    --    SELECT DISTINCT
    --           ISNULL(tc.unionId, t2.Union_Id) AS unionId,
    --           t2.Description AS description,
    --           ISNULL(tc.unionLocalId, t2.Union_Local_Id) AS unionLocalId,
    --           t2.Is_Non_Union AS isNonUnion,
    --           t2.Is_Allow_Ot_Premium AS isAllowOtPremium,
    --           co.Is_Hide_Drive_Time AS isHideDriveTime,
    --           co.Is_Hide_Unpaid_Travel AS isHideUnpaidTravel,
    --           tc.projectLocationID,
    --           s.Schedule_Id,
    --           s.Union_Contract_Id,
    --           tc.timecardTrackingId,
			 --  schedocc.Schedule_Occupation_Id,
			 --  t2.Union_Id AS Union_Id,
			 --  t1.Contract_Id,
			 --  contworkloc.Contract_Work_Location_Id
    --        INTO #defaultUnions
    --    FROM #timecard_details tc
    --        INNER JOIN CapsPay.Cl_Project_Location projloc
				--ON (
    --                   projloc.Zip = tc.zipCode
    --                   OR LEFT(projloc.Zip, 5) = tc.zipCode
    --               )
    --               AND tc.projectId = projloc.Project_Id
    --               AND projloc.Is_Deleted = 0
				--   AND projloc.Project_Location_Id = tc.projectLocationID
    --        INNER JOIN CapsPay.Hg_Contract_Work_Location contworkloc WITH (NOLOCK)
    --            ON projloc.Location_Id = contworkloc.Location_Id
    --               AND contworkloc.Is_Deleted = 0
    --        INNER JOIN CapsPay.Hg_Union_Contract t1 WITH (NOLOCK)
    --            ON contworkloc.Contract_Id = t1.Contract_Id
    --               AND t1.Is_Deleted = 0
    --        INNER JOIN CapsPay.Ax_Union_Local t2 WITH (NOLOCK)
    --            ON t1.Union_Local_Id = t2.Union_Local_Id
    --               AND t2.Is_Deleted = 0 AND (t2.Union_Local_Id=tc.unionlocalid OR t2.Union_Id=tc.unionid)
    --        --INNER JOIN CapsPay.Hg_Contract_Work_Location t4  WITH (NOLOCK) ON t4.Contract_Id = t1.Contract_Id AND t4.Is_Deleted = 0  
    --        INNER JOIN CapsPay.Hg_Contract co WITH (NOLOCK)
    --            ON co.Contract_Id = t1.Contract_Id
    --               AND co.Is_Deleted = 0
    --        INNER JOIN CapsPay.Hg_Schedule s WITH (NOLOCK)
    --            ON s.Union_Contract_Id = t1.Union_Contract_Id  
    --               AND s.Is_Deleted = 0
				--   JOIN CapsPay.Hg_Schedule_Occupation schedocc ON schedocc.Schedule_Id = s.Schedule_Id AND schedocc.Is_Deleted = 0  
				--   AND schedocc.Is_Active= 1 
				--   AND ( tc.occupationCode = schedocc.Occ_Code OR tc.jobTitle = schedocc.Description)
    --        LEFT OUTER JOIN CapsPay.Cl_Client_Contract cc WITH (NOLOCK)
    --            ON cc.Contract_Id = t1.Contract_Id
    --               AND cc.Is_Deleted = 0
    --               AND cc.Client_Id = tc.clientId
    --        LEFT OUTER JOIN CapsPay.Cl_Project_Contract prc WITH (NOLOCK)
    --            ON prc.Contract_Id = t1.Contract_Id
    --               AND prc.Is_Deleted = 0
    --               AND prc.Project_Id = tc.projectId
    --        INNER JOIN CapsPay.Hg_Contract_Type cont_type WITH (NOLOCK)
    --            ON cont_type.Contract_Type_Id = co.Contract_Type_Id
    --    WHERE t1.Is_Deleted = 0
    --          AND cont_type.Contract_Type = tc.contractType
    --          AND
    --          (
    --              cc.Contract_Id IS NOT NULL
    --              OR prc.Contract_Id IS NOT NULL
    --          )
    --          AND (s.Timecard_Type_Id != 5);

		UPDATE tc --222
	SET dayOccupationCode=OccupationCode,
	dayJobTitle = JobTitle
	FROM #timecard_details tc
	WHERE ISNULL(dayOccupationCode,'')= '' AND ISNULL(dayJobTitle,'')= ''

			  ----Updation for daylevel occupdation----
			 IF EXISTS (
			 SELECT 
			         dayOccupationCode
			  FROM #timecard_details
			  WHERE ISNULL(dayOccupationCode,'')!= ''
			  UNION ALL
			    SELECT 
			         dayJobTitle
			  FROM #timecard_details
			  WHERE ISNULL(dayJobTitle,'')!= '')
			  BEGIN
		--DROP TABLE IF EXISTS #defaultUnionsfordaylevel;
  --      SELECT DISTINCT
  --             ISNULL(tc.unionId, t2.Union_Id) AS unionId,
  --             t2.Description AS description,
  --             ISNULL(tc.unionLocalId, t2.Union_Local_Id) AS unionLocalId,
  --             t2.Is_Non_Union AS isNonUnion,
  --             t2.Is_Allow_Ot_Premium AS isAllowOtPremium,
  --             co.Is_Hide_Drive_Time AS isHideDriveTime,
  --             co.Is_Hide_Unpaid_Travel AS isHideUnpaidTravel,
  --             tc.timecardDetailsprojectLocationId,
  --             s.Schedule_Id,
  --             s.Union_Contract_Id,
  --             tc.timecardTrackingId,
		--	   schedocc.Schedule_Occupation_Id,
		--	   t2.Union_Id AS Union_Id,
		--	   t1.Contract_Id
  --          INTO #defaultUnionsfordaylevel
  --      FROM #timecard_details tc
  --          INNER JOIN CapsPay.Cl_Project_Location projloc
  --                 ON tc.projectId = projloc.Project_Id
  --                 AND projloc.Is_Deleted = 0
		--		   AND projloc.Project_Location_Id = tc.timecardDetailsprojectLocationId
  --          INNER JOIN CapsPay.Hg_Contract_Work_Location contworkloc WITH (NOLOCK)
  --              ON projloc.Location_Id = contworkloc.Location_Id
  --                 AND contworkloc.Is_Deleted = 0
  --          INNER JOIN CapsPay.Hg_Union_Contract t1 WITH (NOLOCK)
  --              ON contworkloc.Contract_Id = t1.Contract_Id
  --                 AND t1.Is_Deleted = 0
  --          INNER JOIN CapsPay.Ax_Union_Local t2 WITH (NOLOCK)
  --              ON t1.Union_Local_Id = t2.Union_Local_Id
  --                 AND t2.Is_Deleted = 0
  --          --INNER JOIN CapsPay.Hg_Contract_Work_Location t4  WITH (NOLOCK) ON t4.Contract_Id = t1.Contract_Id AND t4.Is_Deleted = 0  
  --          INNER JOIN CapsPay.Hg_Contract co WITH (NOLOCK)
  --              ON co.Contract_Id = t1.Contract_Id
  --                 AND co.Is_Deleted = 0
  --          INNER JOIN CapsPay.Hg_Schedule s WITH (NOLOCK)
  --              ON s.Union_Contract_Id = t1.Union_Contract_Id  
  --                 AND s.Is_Deleted = 0
		--		   JOIN CapsPay.Hg_Schedule_Occupation schedocc ON schedocc.Schedule_Id = s.Schedule_Id AND schedocc.Is_Deleted = 0  
		--		   AND schedocc.Is_Active= 1 
		--		   AND ( tc.dayOccupationCode = schedocc.Occ_Code OR tc.dayJobTitle = schedocc.Description)
  --          LEFT OUTER JOIN CapsPay.Cl_Client_Contract cc WITH (NOLOCK)
  --              ON cc.Contract_Id = t1.Contract_Id
  --                 AND cc.Is_Deleted = 0
  --                 AND cc.Client_Id = tc.clientId
  --          LEFT OUTER JOIN CapsPay.Cl_Project_Contract prc WITH (NOLOCK)
  --              ON prc.Contract_Id = t1.Contract_Id
  --                 AND prc.Is_Deleted = 0
  --                 AND prc.Project_Id = tc.projectId
  --          INNER JOIN CapsPay.Hg_Contract_Type cont_type WITH (NOLOCK)
  --              ON cont_type.Contract_Type_Id = co.Contract_Type_Id
  --      WHERE t1.Is_Deleted = 0
  --            AND cont_type.Contract_Type = tc.contractType
  --            AND
  --            (
  --                cc.Contract_Id IS NOT NULL
  --                OR prc.Contract_Id IS NOT NULL
  --            )
  --            AND (s.Timecard_Type_Id != 5);

			  DROP TABLE IF EXISTS #defaultUnionsfordaylevel;
				SELECT DISTINCT
				       ISNULL(tc.unionId, un.Union_Id) AS unionId,
				       cont.Contract_Id,
				       ISNULL(tc.unionLocalId, un.Union_Local_Id) AS unionLocalId,
				       un.Description AS description,
				       un.Is_Non_Union AS isNonUnion,
				       un.Is_Allow_Ot_Premium AS isAllowOtPremium,
				       cont.Is_Hide_Drive_Time AS isHideDriveTime,
				       cont.Is_Hide_Unpaid_Travel AS isHideUnpaidTravel,
				       projloc.Project_Location_Id AS projectLocationID,
				       tc.timecardDetailsprojectLocationId,
				       un.Union_Local_Id,
				       projemp.Project_Employee_Id,
				       occ.Occupation_Id,
				       schedocc.Schedule_Occupation_Id,
				       sched.Schedule_Id,
				       tc.timecardTrackingId,
				       un.Union_Id AS Union_Id,
				       contworkloc.Contract_Work_Location_Id,
				       sched.Union_Contract_Id
				INTO #defaultUnionsfordaylevel
				FROM CapsPay.Em_Project_Employee projemp
				    JOIN CapsPay.Cl_Project proj
				        ON proj.Project_Id = projemp.Project_Id
				           AND proj.Is_Deleted = 0
				    JOIN CapsPay.Em_Employee clemp
				        ON clemp.Employee_Id = projemp.Employee_Id
				           AND clemp.Is_Deleted = 0
				           AND clemp.Client_Id = proj.Client_Id
				    JOIN CapsPay.Hg_Union_Contract uncont
				        ON uncont.Union_Contract_Id = projemp.Union_Contract_Id
				           AND uncont.Is_Deleted = 0
				    JOIN CapsPay.Hg_Contract cont
				        ON cont.Contract_Id = uncont.Contract_Id
				           AND cont.Is_Deleted = 0
				           AND cont.Contract_Type_Id = proj.Contract_Type_Id
				    JOIN CapsPay.Ax_Union_Local un
				        ON un.Union_Local_Id = uncont.Union_Local_Id
				           AND un.Is_Deleted = 0
				    JOIN CapsPay.Cl_Client cl
				        ON cl.Client_Id = proj.Client_Id
				           AND cl.Is_Deleted = 0
				    LEFT JOIN CapsPay.Cl_Project_Contract projcont
				        ON projcont.Project_Id = proj.Project_Id
				           AND projcont.Contract_Id = cont.Contract_Id
				           AND projcont.Is_Deleted = 0
				    JOIN CapsPay.Cl_Client_Contract clcont
				        ON clcont.Contract_Id = cont.Contract_Id
				           AND clcont.Client_Id = cl.Client_Id
				           AND clcont.Is_Deleted = 0
				           AND ISNULL(projcont.Contract_Id, clcont.Contract_Id) = cont.Contract_Id
				    JOIN CapsPay.Hg_Contract_Work_Location contworkloc
				        ON contworkloc.Contract_Id = cont.Contract_Id
				           AND contworkloc.Is_Deleted = 0
				    JOIN CapsPay.Cl_Project_Location projloc
				        ON projloc.Project_Id = proj.Project_Id
				           AND projloc.Is_Deleted = 0
				           AND projloc.Location_Id = contworkloc.Location_Id
				    JOIN CapsPay.Hg_Schedule sched
				        ON sched.Union_Contract_Id = uncont.Union_Contract_Id
				           AND sched.Is_Deleted = 0
				    JOIN CapsPay.Hg_Schedule_Occupation schedocc
				        ON schedocc.Schedule_Id = sched.Schedule_Id
				           AND schedocc.Is_Deleted = 0
				    JOIN CapsPay.Em_Occupation occ
				        ON occ.Schedule_Occupation_Id = schedocc.Schedule_Occupation_Id
				           AND occ.Project_Employee_Id = projemp.Project_Employee_Id
				           AND occ.Is_Deleted = 0
				    JOIN #timecard_details tc
				        ON projemp.Project_Id = tc.ProjectId
				           AND
				           (
				               tc.dayOccupationCode = schedocc.Occ_Code
				               and tc.dayJobTitle = schedocc.Description
				           )
				           AND
				           (
				               un.Union_Local_Id = tc.unionlocalid
				               or un.Union_Id = tc.unionid
				           )
				           AND clemp.Eor_Employee_Id = tc.EorEmployeeId
				WHERE projemp.Is_Deleted = 0;
				
			--IF NOT EXISTS(SELECT 1 FROM #defaultUnions)
		--BEGIN
		DROP TABLE IF EXISTS #defaultUnionsfordaylevel2;
        SELECT DISTINCT
               ISNULL(tc.unionId, t2.Union_Id) AS unionId,
               t2.Description AS description,
               ISNULL(tc.unionLocalId, t2.Union_Local_Id) AS unionLocalId,
               t2.Is_Non_Union AS isNonUnion,
               t2.Is_Allow_Ot_Premium AS isAllowOtPremium,
               co.Is_Hide_Drive_Time AS isHideDriveTime,
               co.Is_Hide_Unpaid_Travel AS isHideUnpaidTravel,
               tc.timecardDetailsprojectLocationId,
               s.Schedule_Id,
               s.Union_Contract_Id,
               tc.timecardTrackingId,
			   schedocc.Schedule_Occupation_Id,
			   t2.Union_Id AS Union_Id,
			   t1.Contract_Id,
			   contworkloc.Contract_Work_Location_Id
            INTO #defaultUnionsfordaylevel2
        FROM #timecard_details tc
            INNER JOIN CapsPay.Cl_Project_Location projloc
				ON (
                       projloc.Zip = tc.zipCode
                       OR LEFT(projloc.Zip, 5) = tc.zipCode
                   )
                   AND tc.projectId = projloc.Project_Id
                   AND projloc.Is_Deleted = 0
				   AND projloc.Project_Location_Id = tc.timecardDetailsprojectLocationId
            INNER JOIN CapsPay.Hg_Contract_Work_Location contworkloc WITH (NOLOCK)
                ON projloc.Location_Id = contworkloc.Location_Id
                   AND contworkloc.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Union_Contract t1 WITH (NOLOCK)
                ON contworkloc.Contract_Id = t1.Contract_Id
                   AND t1.Is_Deleted = 0
            INNER JOIN CapsPay.Ax_Union_Local t2 WITH (NOLOCK)
                ON t1.Union_Local_Id = t2.Union_Local_Id
                   AND t2.Is_Deleted = 0 AND (t2.Union_Local_Id=tc.unionlocalid OR t2.Union_Id=tc.unionid)
            --INNER JOIN CapsPay.Hg_Contract_Work_Location t4  WITH (NOLOCK) ON t4.Contract_Id = t1.Contract_Id AND t4.Is_Deleted = 0  
            INNER JOIN CapsPay.Hg_Contract co WITH (NOLOCK)
                ON co.Contract_Id = t1.Contract_Id
                   AND co.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Schedule s WITH (NOLOCK)
                ON s.Union_Contract_Id = t1.Union_Contract_Id  
                   AND s.Is_Deleted = 0
				   JOIN CapsPay.Hg_Schedule_Occupation schedocc ON schedocc.Schedule_Id = s.Schedule_Id AND schedocc.Is_Deleted = 0  
				   AND schedocc.Is_Active= 1 
				   AND ( tc.dayOccupationCode = schedocc.Occ_Code and tc.dayJobTitle = schedocc.Description)
            LEFT OUTER JOIN CapsPay.Cl_Client_Contract cc WITH (NOLOCK)
                ON cc.Contract_Id = t1.Contract_Id
                   AND cc.Is_Deleted = 0
                   AND cc.Client_Id = tc.clientId
            LEFT OUTER JOIN CapsPay.Cl_Project_Contract prc WITH (NOLOCK)
                ON prc.Contract_Id = t1.Contract_Id
                   AND prc.Is_Deleted = 0
                   AND prc.Project_Id = tc.projectId
            INNER JOIN CapsPay.Hg_Contract_Type cont_type WITH (NOLOCK)
                ON cont_type.Contract_Type_Id = co.Contract_Type_Id
			LEFT JOIN CapsPay.Hg_Contract_Hire_Location conthireloc ON conthireloc.Contract_Id = co.Contract_Id
			AND cc.Is_Deleted=0
        WHERE t1.Is_Deleted = 0
              AND cont_type.Contract_Type = tc.contractType
              AND
              (
                  cc.Contract_Id IS NOT NULL
                  OR prc.Contract_Id IS NOT NULL
              )
              AND (s.Timecard_Type_Id != 5)
			 -- AND (tc.hireLocationId IS NULL OR conthireloc.Hire_Location_Id=tc.hireLocationId)


			        UPDATE tc
        SET tc.dayContractUnionScheduleOccupationId = em.Schedule_Occupation_Id,
            tc.dayJobTitle = schedocc.Description
        FROM #timecard_details tc
            JOIN #defaultUnionsfordaylevel def
                ON def.timecardTrackingId = tc.timecardTrackingId
            JOIN CapsPay.Hg_Schedule_Occupation schedocc
                ON schedocc.Schedule_Id = def.Schedule_Id
                   AND schedocc.Is_Deleted = 0
            JOIN CapsPay.Em_Occupation em
                ON em.Project_Employee_Id = tc.projectEmployeeId
                   AND em.Schedule_Occupation_Id = schedocc.Schedule_Occupation_Id
                   AND em.Is_Deleted = 0
        WHERE (
                  tc.dayOccupationCode = schedocc.Occ_Code
                  OR tc.dayOccupationCode = schedocc.Description
              )
              AND tc.unionLocalId = def.unionLocalId
              AND tc.dayContractUnionScheduleOccupationId IS NULL;

			  
			        UPDATE tc
        SET tc.dayContractUnionScheduleOccupationId = em.Schedule_Occupation_Id,
            tc.dayJobTitle = schedocc.Description
        FROM #timecard_details tc
            JOIN #defaultUnionsfordaylevel2 def
                ON def.timecardTrackingId = tc.timecardTrackingId
            JOIN CapsPay.Hg_Schedule_Occupation schedocc
                ON schedocc.Schedule_Id = def.Schedule_Id
                   AND schedocc.Is_Deleted = 0
            JOIN CapsPay.Em_Occupation em
                ON em.Project_Employee_Id = tc.projectEmployeeId
                   AND em.Schedule_Occupation_Id = schedocc.Schedule_Occupation_Id
                   AND em.Is_Deleted = 0
        WHERE (
                  tc.dayOccupationCode = schedocc.Occ_Code
                  OR tc.dayOccupationCode = schedocc.Description
              )
              AND tc.unionLocalId = def.unionLocalId
              AND tc.dayContractUnionScheduleOccupationId IS NULL;

		
		UPDATE tc
        SET tc.dayContractUnionScheduleOccupationId = schedocc.Schedule_Occupation_Id,
            tc.dayJobTitle = schedocc.Description
        FROM #timecard_details tc
            JOIN #defaultUnionsfordaylevel def
                ON def.timecardTrackingId = tc.timecardTrackingId
            JOIN CapsPay.Hg_Schedule_Occupation schedocc
                ON schedocc.Schedule_Id = def.Schedule_Id
                   AND schedocc.Is_Deleted = 0
        WHERE (
                  tc.dayOccupationCode = schedocc.Occ_Code
                  OR tc.dayOccupationCode = schedocc.Description
              )
              AND tc.unionLocalId = def.unionLocalId
              AND tc.dayContractUnionScheduleOccupationId IS NULL;

			  
		UPDATE tc
        SET tc.dayContractUnionScheduleOccupationId = schedocc.Schedule_Occupation_Id,
            tc.dayJobTitle = schedocc.Description
        FROM #timecard_details tc
            JOIN #defaultUnionsfordaylevel2 def
                ON def.timecardTrackingId = tc.timecardTrackingId
            JOIN CapsPay.Hg_Schedule_Occupation schedocc
                ON schedocc.Schedule_Id = def.Schedule_Id
                   AND schedocc.Is_Deleted = 0
        WHERE (
                  tc.dayOccupationCode = schedocc.Occ_Code
                  OR tc.dayOccupationCode = schedocc.Description
              )
              AND tc.unionLocalId = def.unionLocalId
              AND tc.dayContractUnionScheduleOccupationId IS NULL;

				UPDATE tc
        SET tc.dayScheduleId=def.Schedule_Id
        FROM #timecard_details tc
            JOIN #defaultUnionsfordaylevel def
                ON tc.unionId = def.unionId
                   AND def.timecardDetailsprojectLocationId = tc.timecardDetailsprojectLocationId
                   AND def.timecardTrackingId = tc.timecardTrackingId
        WHERE tc.dayScheduleId IS  NULL;

			UPDATE tc
        SET tc.dayScheduleId=def.Schedule_Id
        FROM #timecard_details tc
            JOIN #defaultUnionsfordaylevel2 def
                ON tc.unionId = def.unionId
                   AND def.timecardDetailsprojectLocationId = tc.timecardDetailsprojectLocationId
                   AND def.timecardTrackingId = tc.timecardTrackingId
        WHERE tc.dayScheduleId IS  NULL;


		UPDATE tc
        SET tc.dayContractUnionScheduleOccupationId = schedocc.Schedule_Occupation_Id,
            tc.dayJobTitle = schedocc.Description
        FROM #timecard_details tc
            JOIN #defaultUnionsfordaylevel def
                ON def.timecardTrackingId = tc.timecardTrackingId
            JOIN CapsPay.Hg_Schedule_Occupation schedocc
                ON schedocc.Schedule_Id = def.Schedule_Id
                   AND schedocc.Is_Deleted = 0
        WHERE (
                  REPLACE(tc.dayOccupationCode, ' ', '') = REPLACE(schedocc.Occ_Code, ' ', '')
                  OR REPLACE(tc.dayOccupationCode, ' ', '') = REPLACE(schedocc.Description, ' ', '')
              )
              AND tc.unionLocalId = def.unionLocalId
              AND tc.dayContractUnionScheduleOccupationId IS NULL;

			  UPDATE tc
        SET tc.dayContractUnionScheduleOccupationId = schedocc.Schedule_Occupation_Id,
            tc.dayJobTitle = schedocc.Description
        FROM #timecard_details tc
            JOIN #defaultUnionsfordaylevel2 def
                ON def.timecardTrackingId = tc.timecardTrackingId
            JOIN CapsPay.Hg_Schedule_Occupation schedocc
                ON schedocc.Schedule_Id = def.Schedule_Id
                   AND schedocc.Is_Deleted = 0
        WHERE (
                  REPLACE(tc.dayOccupationCode, ' ', '') = REPLACE(schedocc.Occ_Code, ' ', '')
                  OR REPLACE(tc.dayOccupationCode, ' ', '') = REPLACE(schedocc.Description, ' ', '')
              )
              AND tc.unionLocalId = def.unionLocalId
              AND tc.dayContractUnionScheduleOccupationId IS NULL;

			  		UPDATE tc
        SET tc.dayContractUnionScheduleOccupationId = em.Schedule_Occupation_Id
        FROM #timecard_details tc
            JOIN CapsPay.Em_Occupation em
                ON em.Project_Employee_Id = tc.projectEmployeeId
                   AND em.Is_Deleted = 0
        WHERE tc.dayContractUnionScheduleOccupationId IS NULL;

		     UPDATE tc
        SET tc.dayOccupationId = occ.Occupation_Id
        FROM #timecard_details tc
             JOIN CapsPay.Em_Occupation occ
                ON tc.projectEmployeeId = occ.Project_Employee_Id
                   AND tc.dayContractUnionScheduleOccupationId = occ.Schedule_Occupation_Id
                   AND occ.Is_Deleted = 0;
				   END

        UPDATE tc
        SET tc.unionLocalId = def.unionLocalId,
		tc.contractId=def.Contract_Id,
		tc.unionContractId=def.Union_Contract_Id,
		tc.scheduleId=def.Schedule_Id
        FROM #timecard_details tc
            JOIN #defaultUnions def
                ON tc.unionId = def.unionId
                   AND def.projectLocationID = tc.projectLocationID
                   AND def.timecardTrackingId = tc.timecardTrackingId
        WHERE tc.unionId IS NOT NULL;
			  
				
		UPDATE tc
        SET tc.unionLocalId = def.unionLocalId,
		tc.contractId=def.Contract_Id,
		tc.unionContractId=def.Union_Contract_Id,
		tc.scheduleId=def.Schedule_Id
		--SELECT def.unionLocalId,def.Contract_Id,def.Union_Contract_Id,def.Schedule_Id
        FROM #timecard_details tc
            JOIN #defaultUnions2 def
                ON tc.unionId = def.unionId
                   AND def.projectLocationID = tc.projectLocationID
                   AND def.timecardTrackingId = tc.timecardTrackingId
        WHERE tc.unionId IS NOT NULL
		AND (tc.unionLocalId IS NULL OR tc.contractId IS NULL OR tc.unionContractId IS NULL
		OR tc.scheduleId IS NULL);

        UPDATE tc
        SET tc.contractUnionScheduleOccupationId = def.Schedule_Occupation_Id
        FROM #timecard_details tc
            JOIN #defaultUnions def
                ON tc.unionId = def.unionId
                   AND def.projectLocationID = tc.projectLocationID
                   AND def.timecardTrackingId = tc.timecardTrackingId
        WHERE tc.contractUnionScheduleOccupationId IS NULL;

        UPDATE tc
        SET tc.contractUnionScheduleOccupationId = def.Schedule_Occupation_Id
        FROM #timecard_details tc
            JOIN #defaultUnions2 def
                ON tc.unionId = def.unionId
                   AND def.projectLocationID = tc.projectLocationID
                   AND def.timecardTrackingId = tc.timecardTrackingId
        WHERE tc.contractUnionScheduleOccupationId IS NULL;

	

        UPDATE tc
        SET tc.contractUnionScheduleOccupationId = em.Schedule_Occupation_Id,
            tc.jobTitle = schedocc.Description
        FROM #timecard_details tc
            JOIN #defaultUnions def
                ON def.timecardTrackingId = tc.timecardTrackingId
            JOIN CapsPay.Hg_Schedule_Occupation schedocc
                ON schedocc.Schedule_Id = def.Schedule_Id
                   AND schedocc.Is_Deleted = 0
            JOIN CapsPay.Em_Occupation em
                ON em.Project_Employee_Id = tc.projectEmployeeId
                   AND em.Schedule_Occupation_Id = schedocc.Schedule_Occupation_Id
                   AND em.Is_Deleted = 0
        WHERE (
                  tc.occupationCode = schedocc.Occ_Code
                  OR tc.occupationCode = schedocc.Description
              )
              AND tc.unionLocalId = def.unionLocalId
              AND tc.contractUnionScheduleOccupationId IS NULL;

        UPDATE tc
        SET tc.contractUnionScheduleOccupationId = em.Schedule_Occupation_Id,
            tc.jobTitle = schedocc.Description
        FROM #timecard_details tc
            JOIN #defaultUnions2 def
                ON def.timecardTrackingId = tc.timecardTrackingId
            JOIN CapsPay.Hg_Schedule_Occupation schedocc
                ON schedocc.Schedule_Id = def.Schedule_Id
                   AND schedocc.Is_Deleted = 0
            JOIN CapsPay.Em_Occupation em
                ON em.Project_Employee_Id = tc.projectEmployeeId
                   AND em.Schedule_Occupation_Id = schedocc.Schedule_Occupation_Id
                   AND em.Is_Deleted = 0
        WHERE (
                  tc.occupationCode = schedocc.Occ_Code
                  OR tc.occupationCode = schedocc.Description
              )
              AND tc.unionLocalId = def.unionLocalId
              AND tc.contractUnionScheduleOccupationId IS NULL;
			  
  

        UPDATE tc
        SET tc.contractUnionScheduleOccupationId = schedocc.Schedule_Occupation_Id,
            tc.jobTitle = schedocc.Description
        FROM #timecard_details tc
            JOIN #defaultUnions def
                ON def.timecardTrackingId = tc.timecardTrackingId
            JOIN CapsPay.Hg_Schedule_Occupation schedocc
                ON schedocc.Schedule_Id = def.Schedule_Id
                   AND schedocc.Is_Deleted = 0
        WHERE (
                  tc.occupationCode = schedocc.Occ_Code
                  OR tc.occupationCode = schedocc.Description
              )
              AND tc.unionLocalId = def.unionLocalId
              AND tc.contractUnionScheduleOccupationId IS NULL;

        UPDATE tc
        SET tc.contractUnionScheduleOccupationId = schedocc.Schedule_Occupation_Id,
            tc.jobTitle = schedocc.Description
        FROM #timecard_details tc
            JOIN #defaultUnions2 def
                ON def.timecardTrackingId = tc.timecardTrackingId
            JOIN CapsPay.Hg_Schedule_Occupation schedocc
                ON schedocc.Schedule_Id = def.Schedule_Id
                   AND schedocc.Is_Deleted = 0
        WHERE (
                  tc.occupationCode = schedocc.Occ_Code
                  OR tc.occupationCode = schedocc.Description
              )
              AND tc.unionLocalId = def.unionLocalId
              AND tc.contractUnionScheduleOccupationId IS NULL;

        UPDATE tc
        SET tc.contractUnionScheduleOccupationId = schedocc.Schedule_Occupation_Id,
            tc.jobTitle = schedocc.Description
        FROM #timecard_details tc
            JOIN #defaultUnions def
                ON def.timecardTrackingId = tc.timecardTrackingId
            JOIN CapsPay.Hg_Schedule_Occupation schedocc
                ON schedocc.Schedule_Id = def.Schedule_Id
                   AND schedocc.Is_Deleted = 0
        WHERE (
                  REPLACE(tc.occupationCode, ' ', '') = REPLACE(schedocc.Occ_Code, ' ', '')
                  OR REPLACE(tc.occupationCode, ' ', '') = REPLACE(schedocc.Description, ' ', '')
              )
              AND tc.unionLocalId = def.unionLocalId
              AND tc.contractUnionScheduleOccupationId IS NULL;

        UPDATE tc
        SET tc.contractUnionScheduleOccupationId = schedocc.Schedule_Occupation_Id,
            tc.jobTitle = schedocc.Description
        FROM #timecard_details tc
            JOIN #defaultUnions2 def
                ON def.timecardTrackingId = tc.timecardTrackingId
            JOIN CapsPay.Hg_Schedule_Occupation schedocc
                ON schedocc.Schedule_Id = def.Schedule_Id
                   AND schedocc.Is_Deleted = 0
        WHERE (
                  REPLACE(tc.occupationCode, ' ', '') = REPLACE(schedocc.Occ_Code, ' ', '')
                  OR REPLACE(tc.occupationCode, ' ', '') = REPLACE(schedocc.Description, ' ', '')
              )
              AND tc.unionLocalId = def.unionLocalId
              AND tc.contractUnionScheduleOccupationId IS NULL;

			   

        UPDATE tc
        SET tc.contractUnionScheduleOccupationId = em.Schedule_Occupation_Id
        FROM #timecard_details tc
            JOIN CapsPay.Em_Occupation em
                ON em.Project_Employee_Id = tc.projectEmployeeId
                   AND em.Is_Deleted = 0
        WHERE tc.contractUnionScheduleOccupationId IS NULL;

        --UPDATE tc
        --SET tc.isErrored = 1,
        --    tc.defaultMsgs = CONCAT(defaultMsgs, 'Union details defaulted; '),
        --    tc.unionLocalId = def.unionLocalId,
        --    tc.unionId = def.unionId
        --FROM #timecard_details tc
        --    JOIN #defaultUnions def
        --        ON def.timecardTrackingId = tc.timecardTrackingId
        --WHERE tc.unionLocalId IS NULL;

        --UPDATE tc
        --SET tc.isErrored = 1,
        --    tc.defaultMsgs = CONCAT(defaultMsgs, 'Union details defaulted; '),
        --    tc.unionLocalId = def.unionLocalId,
        --    tc.unionId = def.unionId
        --FROM #timecard_details tc
        --    JOIN #defaultUnions def
        --        ON def.timecardTrackingId = tc.timecardTrackingId
        --WHERE tc.unionId != def.unionId
        --      AND tc.unionId IS NULL;

        --UPDATE tc
        --SET tc.isErrored = 1,
        --    tc.defaultMsgs = CONCAT(defaultMsgs, 'Union is not mapped with the available setup; ')
        --FROM #timecard_details tc
        --    JOIN CapsPay.Ax_Union_Local AS aul
        --        ON tc.unionId = aul.Union_Id
        --WHERE tc.unionLocalId IS NULL;
	
        UPDATE tc
        SET tc.occupationId = occ.Occupation_Id
        FROM #timecard_details tc
             JOIN CapsPay.Em_Occupation occ
                ON tc.projectEmployeeId = occ.Project_Employee_Id
                   AND tc.contractUnionScheduleOccupationId = occ.Schedule_Occupation_Id
                   AND occ.Is_Deleted = 0;

			

				   
        UPDATE tc
        SET tc.contractUnionScheduleOccupationId = Hso.Schedule_Occupation_Id,
            tc.occupationId = Eo.Occupation_Id
        FROM #timecard_details tc
            JOIN CapsPay.Em_Employee cl_emp
                ON tc.clientId = cl_emp.Client_Id
                   AND tc.ssn = cl_emp.Ssn
                   AND cl_emp.Is_Deleted = 0
            JOIN CapsPay.Em_Project_Employee projemp
                ON cl_emp.Employee_Id = projemp.Employee_Id
                   AND projemp.Project_Id = tc.projectId
                   AND projemp.Is_Deleted = 0
            JOIN CapsPay.Em_Occupation Eo
                ON Eo.Project_Employee_Id = projemp.Project_Employee_Id
                   AND Eo.Is_Deleted = 0
            JOIN CapsPay.Hg_Schedule_Occupation Hso
                ON Hso.Schedule_Occupation_Id = Eo.Schedule_Occupation_Id
            JOIN CapsPay.Hg_Schedule AS hs
                ON hs.Schedule_Id = Hso.Schedule_Id
                   AND hs.Is_Deleted = 0
            JOIN CapsPay.Hg_Union_Contract AS huc
                ON huc.Union_Contract_Id = projemp.Union_Contract_Id
                   AND hs.Union_Contract_Id = huc.Union_Contract_Id
                   AND hs.Is_Deleted = 0
            JOIN CapsPay.Ax_Union_Local AS aul
                ON aul.Union_Local_Id = huc.Union_Local_Id
                   AND aul.Is_Deleted = 0
        WHERE tc.unionId = aul.Union_Id
              AND
              (
                  tc.occupationCode = Hso.Occ_Code
                  OR tc.occupationCode = Hso.Description
              )
              AND tc.contractUnionScheduleOccupationId IS NULL;

			  
        UPDATE tc
        SET tc.dayContractUnionScheduleOccupationId = Hso.Schedule_Occupation_Id,
            tc.dayOccupationId = Eo.Occupation_Id
        FROM #timecard_details tc
            JOIN CapsPay.Em_Employee cl_emp
                ON tc.clientId = cl_emp.Client_Id
                   AND tc.ssn = cl_emp.Ssn
                   AND cl_emp.Is_Deleted = 0
            JOIN CapsPay.Em_Project_Employee projemp
                ON cl_emp.Employee_Id = projemp.Employee_Id
                   AND projemp.Project_Id = tc.projectId
                   AND projemp.Is_Deleted = 0
            JOIN CapsPay.Em_Occupation Eo
                ON Eo.Project_Employee_Id = projemp.Project_Employee_Id
                   AND Eo.Is_Deleted = 0
            JOIN CapsPay.Hg_Schedule_Occupation Hso
                ON Hso.Schedule_Occupation_Id = Eo.Schedule_Occupation_Id
            JOIN CapsPay.Hg_Schedule AS hs
                ON hs.Schedule_Id = Hso.Schedule_Id
                   AND hs.Is_Deleted = 0
            JOIN CapsPay.Hg_Union_Contract AS huc
                ON huc.Union_Contract_Id = projemp.Union_Contract_Id
                   AND hs.Union_Contract_Id = huc.Union_Contract_Id
                   AND hs.Is_Deleted = 0
            JOIN CapsPay.Ax_Union_Local AS aul
                ON aul.Union_Local_Id = huc.Union_Local_Id
                   AND aul.Is_Deleted = 0
        WHERE tc.unionId = aul.Union_Id
              AND
              (
                  tc.dayOccupationCode = Hso.Occ_Code
                  OR tc.dayOccupationCode = Hso.Description
              )
              AND tc.dayContractUnionScheduleOccupationId IS NULL;

              
        UPDATE tc
        SET tc.contractUnionScheduleOccupationId = Hso.Schedule_Occupation_Id,
            tc.occupationId = Eo.Occupation_Id
        FROM #timecard_details tc
            JOIN CapsPay.Em_Employee cl_emp
                ON tc.clientId = cl_emp.Client_Id
                   AND tc.ssn = cl_emp.Ssn
                   AND cl_emp.Is_Deleted = 0
            JOIN CapsPay.Em_Project_Employee projemp
                ON cl_emp.Employee_Id = projemp.Employee_Id
                   AND projemp.Project_Id = tc.projectId
                   AND projemp.Is_Deleted = 0
            JOIN CapsPay.Em_Occupation Eo
                ON Eo.Project_Employee_Id = projemp.Project_Employee_Id
                   AND Eo.Is_Deleted = 0
            JOIN CapsPay.Hg_Schedule_Occupation Hso
                ON Hso.Schedule_Occupation_Id = Eo.Schedule_Occupation_Id
            JOIN CapsPay.Hg_Schedule AS hs
                ON hs.Schedule_Id = Hso.Schedule_Id
                   AND hs.Is_Deleted = 0
            JOIN CapsPay.Hg_Union_Contract AS huc
                ON huc.Union_Contract_Id = projemp.Union_Contract_Id
                   AND hs.Union_Contract_Id = huc.Union_Contract_Id
                   AND hs.Is_Deleted = 0
            JOIN CapsPay.Ax_Union_Local AS aul
                ON aul.Union_Local_Id = huc.Union_Local_Id
                   AND aul.Is_Deleted = 0
        WHERE tc.unionId = aul.Union_Id
              AND
              (
                  REPLACE(tc.occupationCode, ' ', '') = REPLACE(Hso.Occ_Code, ' ', '')
                  OR REPLACE(tc.occupationCode, ' ', '') = REPLACE(Hso.Description, ' ', '')
              )
              AND tc.contractUnionScheduleOccupationId IS NULL;
        --WITH distinctOccupationCodes
        --AS (SELECT DISTINCT
        --           Occ_Code,
        --           Description AS occDescription
        --    FROM CapsPay.Hg_Schedule_Occupation schedocc)
        --UPDATE tc
        --SET tc.isErrored = IIF(defschedocc.Occ_Code IS NULL, 1, isErrored),
        --    tc.defaultMsgs = CONCAT(defaultMsgs, 'Occupation details not matching; ')
        --FROM #timecard_details tc
        --    LEFT JOIN distinctOccupationCodes defschedocc
        --        ON tc.occupationCode = defschedocc.Occ_Code
        --WHERE contractUnionScheduleOccupationId IS NULL;
		
        --UPDATE tc
        --SET tc.isErrored = 1,
        --    tc.defaultMsgs = CONCAT(
        --                               defaultMsgs,
        --                               'There is no occupation mapping for given project employee and occupation code; '
        --                           )
        --FROM #timecard_details tc
        --WHERE tc.occupationId IS NULL;

        UPDATE tc
        SET tc.isErrored = 1,
            tc.rateUnit = 'H',
            tc.defaultMsgs = CONCAT(defaultMsgs, 'There is no rate unit, defaulted to hourly; ')
        FROM #timecard_details tc
        WHERE tc.rateUnit IS NULL;

        UPDATE tc
        SET tc.isErrored = 1,
            tc.defaultMsgs = CONCAT(defaultMsgs, 'There is no negotiation rate; ')
        FROM #timecard_details tc
        WHERE tc.negotiationRate IS NULL;

        UPDATE tc
        SET tc.startOfWeek = pb.Work_Start_Date
        FROM #timecard_details tc
            JOIN CapsPay.Pa_Batch pb
                ON tc.batchId = pb.Batch_Id
        WHERE tc.startOfWeek IS NULL;



        UPDATE tc
        SET tc.isfirstlastname = 1
        FROM #timecard_details tc
        WHERE tc.employeeName LIKE '%,%'
              AND tc.lastName IS NULL
              AND tc.firstName IS NULL;


          UPDATE tc SET 
tc.firstName=(CONCAT(PARSENAME(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(tc.employeeName, '.', ''), ',', ' '), ' ', '<>'), '><', ''), '<>', ' '), ' ', '.'), LEN(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(tc.employeeName, '.', ''), ',', ' '), ' ', '<>'), '><', ''), '<>', ' '), ' ', '.'))-LEN(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(tc.employeeName, '.', ''), ',', ' '), ' ', '<>'), '><', ''), '<>', ' '), ' ', '.'), '.', ''))), ' ', PARSENAME(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(tc.employeeName, '.', ''), ',', ' '), ' ', '<>'), '><', ''), '<>', ' '), ' ', '.'), LEN(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(tc.employeeName, '.', ''), ',', ' '), ' ', '<>'), '><', ''), '<>', ' '), ' ', '.'))-LEN(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(tc.employeeName, '.', ''), ',', ' '), ' ', '<>'), '><', ''), '<>', ' '), ' ', '.'), '.', ''))-1), ' ', PARSENAME(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(tc.employeeName, '.', ''), ',', ' '), ' ', '<>'), '><', ''), '<>', ' '), ' ', '.'), LEN(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(tc.employeeName, '.', ''), ',', ' '), ' ', '<>'), '><', ''), '<>', ' '), ' ', '.'))-LEN(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(tc.employeeName, '.', ''), ',', ' '), ' ', '<>'), '><', ''), '<>', ' '), ' ', '.'), '.', ''))-2)))
FROM #timecard_details tc
WHERE tc.firstName IS NULL AND tc.isfirstlastname=1

    UPDATE tc
SET tc.lastName=PARSENAME(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(tc.employeeName, '.', ''), ',', ' '), ' ', '<>'), '><', ''), '<>', ' '), ' ', '.'), LEN(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(tc.employeeName, '.', ''), ',', ' '), ' ', '<>'), '><', ''), '<>', ' '), ' ', '.'))-LEN(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(tc.employeeName, '.', ''), ',', ' '), ' ', '<>'), '><', ''), '<>', ' '), ' ', '.'), '.', ''))+1)
FROM #timecard_details tc
WHERE tc.lastName IS NULL AND tc.isfirstlastname=1

    UPDATE tc SET 
tc.lastName=(CONCAT(PARSENAME(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(tc.employeeName, '.', ''), ',', ' '), ' ', '<>'), '><', ''), '<>', ' '), ' ', '.'), LEN(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(tc.employeeName, '.', ''), ',', ' '), ' ', '<>'), '><', ''), '<>', ' '), ' ', '.'))-LEN(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(tc.employeeName, '.', ''), ',', ' '), ' ', '<>'), '><', ''), '<>', ' '), ' ', '.'), '.', ''))), ' ', PARSENAME(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(tc.employeeName, '.', ''), ',', ' '), ' ', '<>'), '><', ''), '<>', ' '), ' ', '.'), LEN(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(tc.employeeName, '.', ''), ',', ' '), ' ', '<>'), '><', ''), '<>', ' '), ' ', '.'))-LEN(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(tc.employeeName, '.', ''), ',', ' '), ' ', '<>'), '><', ''), '<>', ' '), ' ', '.'), '.', ''))-1), ' ', PARSENAME(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(tc.employeeName, '.', ''), ',', ' '), ' ', '<>'), '><', ''), '<>', ' '), ' ', '.'), LEN(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(tc.employeeName, '.', ''), ',', ' '), ' ', '<>'), '><', ''), '<>', ' '), ' ', '.'))-LEN(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(tc.employeeName, '.', ''), ',', ' '), ' ', '<>'), '><', ''), '<>', ' '), ' ', '.'), '.', ''))-2)))
FROM #timecard_details tc
WHERE tc.lastName IS NULL AND tc.isfirstlastname=0

    UPDATE tc
SET tc.firstName=PARSENAME(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(tc.employeeName, '.', ''), ',', ' '), ' ', '<>'), '><', ''), '<>', ' '), ' ', '.'), LEN(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(tc.employeeName, '.', ''), ',', ' '), ' ', '<>'), '><', ''), '<>', ' '), ' ', '.'))-LEN(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(tc.employeeName, '.', ''), ',', ' '), ' ', '<>'), '><', ''), '<>', ' '), ' ', '.'), '.', ''))+1)
FROM #timecard_details tc 
WHERE tc.firstName IS NULL AND tc.isfirstlastname=0

			UPDATE tc SET tc.projectEmployeeId=NULL
			FROM #timecard_details tc
			JOIN CapsPay.Em_Project_Employee projemp ON tc.projectEmployeeId=projemp.Project_Employee_Id
			WHERE tc.contractId!=projemp.Contract_Id

        INSERT INTO CapsPay.Em_Employee
        (
            Client_Id,
            Last_Name,
            First_Name,
            Ssn,
            Wcomp_Type_Code,
            Am_Employee_Num,
            Email,
            Suta_State,
            Is_Corp_Ind,
            Is_Deleted,
            Update_Count,
            Updated_On,
            Updated_By,
            Eor_Employee_Id,
            Source,
            Is_Draft
        )
        SELECT DISTINCT
               tc.clientId AS Client_Id,
               tc.lastName AS Last_Name,
               tc.firstName AS First_Name,
               tc.ssn AS Ssn,
               'Crew' AS Wcomp_Type_Code,
               tc.ssn AS Am_Employee_Num,
               NULL AS Email,
               NULL AS Suta_State,
               IIF(tc.loanOutName IS NOT NULL, 1, 0) AS Is_Corp_Ind,
               0 AS Is_Deleted,
               0 AS Update_Count,
               GETDATE() AS Updated_On,
               ISNULL(tc.updateUser, @P_User_Id) AS Updated_By,
               tc.eorEmployeeId AS Eor_Employee_Id,
               tc.source AS Source,
               1 AS Is_Draft
        FROM #timecard_details tc
        WHERE tc.employeeId IS NULL;

        UPDATE tc
       SET tc.employeeId = cl_emp.Employee_Id
       FROM #timecard_details tc
            JOIN CapsPay.Em_Employee cl_emp
                ON cl_emp.Ssn = tc.ssn
                   AND cl_emp.Is_Draft = 1
                   AND cl_emp.Is_Deleted = 0
                   AND ISNULL(tc.ssn, '') != '';

        UPDATE tc
        SET tc.employeeId = cl_emp.Employee_Id
        FROM #timecard_details tc
            JOIN CapsPay.Em_Employee cl_emp
                ON cl_emp.Last_Name = tc.lastName
                   AND cl_emp.First_Name = tc.firstName
                   AND cl_emp.Client_Id = tc.clientId
                   AND cl_emp.Is_Draft = 1
                   AND cl_emp.Is_Deleted = 0
        WHERE ISNULL(tc.ssn, '') = ''
              AND tc.employeeId IS NULL;


			  

        UPDATE proj_emp
        SET proj_emp.Project_Id=tc.projectId,
			proj_emp.Employee_Id=tc.employeeId,
			proj_emp.Contract_Id=tc.contractId,
			proj_emp.Union_Contract_Id=tc.unionContractId,
			proj_emp.Schedule_Id=tc.scheduleId,
			proj_emp.Updated_On=GETDATE(),
			proj_emp.Updated_By=tc.updateUser,
			proj_emp.Source=tc.source
        FROM #timecard_details tc
            JOIN CapsPay.Em_Project_Employee proj_emp
                ON proj_emp.Employee_Id = tc.employeeId
                   AND proj_emp.Project_Id = tc.projectId
                   AND proj_emp.Is_Deleted = 0
        WHERE proj_emp.Is_Draft = 1
              AND tc.projectEmployeeId IS NOT NULL;


		--	 UPDATE tc
		--SET tc.hireLocationId = ISNULL(hire_loc.Hire_Location_Id, proj_emp.Hire_Location_Id)
		--FROM #timecard_details tc
		--    JOIN CapsPay.Em_Project_Employee proj_emp
		--        ON proj_emp.Employee_Id = tc.employeeId
		--           AND proj_emp.Project_Id = tc.projectId
		--           AND proj_emp.Is_Deleted = 0
		--    INNER JOIN CapsPay.Em_Employee ee
		--        ON tc.employeeId = ee.Employee_Id
		--           AND ee.Is_Deleted = 0
		--    LEFT JOIN CapsPay.Su_Hire_Location hire_loc
		--        ON hire_loc.Hire_Location_Id = proj_emp.Hire_Location_Id
		--           AND hire_loc.Is_Deleted = 0
		--WHERE tc.hireLocationId IS NULL;
		
		
		--UPDATE tc
		--SET tc.hireLocationId = hire_loc.Hire_Location_Id
		-- FROM #timecard_details tc
		--    JOIN CapsPay.Su_Hire_Location hire_loc
		--        ON tc.locationCode = hire_loc.Hire_Location_Code
		--WHERE hire_loc.Is_Deleted = 0
		--      AND tc.hireLocationId IS NULL;
              
        INSERT INTO CapsPay.Em_Project_Employee	
        (
            Project_Id,
            Employee_Id,
            Contract_Id,
            Union_Contract_Id,
            Schedule_Id,
            Hire_Location_Id,
            Wcomp_Type_Code,
            Is_On_Producer_Week,
            Is_Overtime_Exempt,
            Is_Restrict_To_8_Per_Day,
            Is_Allow_Pay_Below_Scale,
            Accrual_Paid_Unworked_Hol,
            Card_Number,
            Is_Active,
            Is_Pay_Expense_Sep_Check,
            Is_Deleted,
            Update_Count,
            Updated_On,
            Updated_By,
            Department_Id,
            Source,
            Notes,
            Agent_Id,
            Is_Pay_To_Agent,
            Agent_Num,
            Is_Draft
        )
        SELECT DISTINCT
               tc.projectId AS Project_Id,
               tc.employeeId AS Employee_Id,
               tc.contractId AS Contract_Id,
               tc.unionContractId AS Union_Contract_Id,
               tc.scheduleId AS Schedule_Id,
               tc.hireLocationId AS Hire_Location_Id,
               'Crew' AS Wcomp_Type_Code,
               0 AS Is_On_Producer_Week,
               0 AS Is_Overtime_Exempt,
               0 AS Is_Restrict_To_8_Per_Day,
               0 AS Is_Allow_Pay_Below_Scale,
               NULL AS Accrual_Paid_Unworked_Hol,
               NULL AS Card_Number,
               1 AS Is_Active,
               0 AS Is_Pay_Expense_Sep_Check,
               0 AS Is_Deleted,
               0 AS Update_Count,
               GETDATE() AS Updated_On,
               ISNULL(tc.updateUser, @P_User_Id) AS Updated_By,
               NULL AS Department_Id,
               tc.source AS Source,
               NULL AS Notes,
               NULL AS Agent_Id,
               0 AS Is_Pay_To_Agent,
               NULL AS Agent_Num,
               1 AS Is_Draft
        FROM #timecard_details tc
        WHERE tc.projectEmployeeId IS NULL;

        UPDATE tc
        SET tc.projectEmployeeId = proj_emp.Project_Employee_Id
      FROM #timecard_details tc
            JOIN CapsPay.Em_Project_Employee proj_emp
                ON proj_emp.Employee_Id = tc.employeeId
                   AND proj_emp.Project_Id = tc.projectId
                   AND proj_emp.Is_Deleted = 0
        WHERE proj_emp.Is_Draft = 1
              AND tc.projectEmployeeId IS NULL;
		

        INSERT INTO CapsPay.Em_Occupation
        (
            Project_Employee_Id,
            Schedule_Occupation_Id,
            Effective_Date,
            Pay_Rate,
            Distant_Pay_Rate,
            Rate_Units,
            Hourly_Pay_Rate,
            Distant_Hourly_Pay_Rate,
            Is_Pay_Premium_Ot,
            Ot_Premium_Based_On,
            Distant_Ot_Premium_Based_On,
            Hourly_Ot_Rate,
            Distant_Hourly_Ot_Rate,
            Min_Call_Hrs,
            Guarantee_Hours,
            Distant_Guarantee_Hours,
            Guarantee_Days,
            Distant_Guarantee_Days,
            Prod_Fee,
            Distant_Prod_Fee,
            Prod_Fee_Cap,
            Distant_Prod_Fee_Cap,
            Prod_Fee_Units,
            Tk1_Default,
            Tk2_Default,
            Tk3_Default,
            Tk4_Default,
            Tk5_Default,
            Tk6_Default,
            Tk7_Default,
            Tk8_Default,
            Tk9_Default,
            Tk10_Default,
            Distant_Tk1_Default,
            Distant_Tk2_Default,
            Distant_Tk3_Default,
            Distant_Tk4_Default,
            Distant_Tk5_Default,
            Distant_Tk6_Default,
            Distant_Tk7_Default,
            Distant_Tk8_Default,
            Distant_Tk9_Default,
            Distant_Tk10_Default,
            Is_Deleted,
            Update_Count,
            Updated_On,
            Updated_By
        )
        SELECT DISTINCT
               tc.projectEmployeeId AS Project_Employee_Id,
               tc.contractUnionScheduleOccupationId AS Schedule_Occupation_Id,
               GETDATE() AS Effective_Date,
               tc.negotiationRate AS Pay_Rate,
               0 AS Distant_Pay_Rate,
               tc.rateUnit AS Rate_Units,
               tc.hourlyPayRate AS Hourly_Pay_Rate,
               0 AS Distant_Hourly_Pay_Rate,
               tc.isPayPremiumOt AS Is_Pay_Premium_Ot,
               0 AS Ot_Premium_Based_On,
               0 AS Distant_Ot_Premium_Based_On,
               tc.hourlyOTRate AS Hourly_Ot_Rate,
               0 AS Distant_Hourly_Ot_Rate,
               0 AS Min_Call_Hrs,
               tc.guaranteeHours AS Guarantee_Hours,
               0 AS Distant_Guarantee_Hours,
               ISNULL(tc.guaranteeDays,0) AS Guarantee_Days,
               0 AS Distant_Guarantee_Days,
               0 AS Prod_Fee,
               0 AS Distant_Prod_Fee,
               0 AS Prod_Fee_Cap,
               0 AS Distant_Prod_Fee_Cap,
               0 AS Prod_Fee_Units,
               NULL AS Tk1_Default,
               NULL AS Tk2_Default,
               NULL AS Tk3_Default,
               NULL AS Tk4_Default,
               NULL AS Tk5_Default,
               NULL AS Tk6_Default,
               NULL AS Tk7_Default,
               NULL AS Tk8_Default,
               NULL AS Tk9_Default,
               NULL AS Tk10_Default,
               NULL AS Distant_Tk1_Default,
               NULL AS Distant_Tk2_Default,
               NULL AS Distant_Tk3_Default,
               NULL AS Distant_Tk4_Default,
               NULL AS Distant_Tk5_Default,
               NULL AS Distant_Tk6_Default,
               NULL AS Distant_Tk7_Default,
               NULL AS Distant_Tk8_Default,
               NULL AS Distant_Tk9_Default,
               NULL AS Distant_Tk10_Default,
               0 AS Is_Deleted,
               0 AS Update_Count,
               GETDATE() AS Updated_On,
               ISNULL(tc.updateUser, @P_User_Id) AS Updated_By
        FROM #timecard_details tc
            JOIN CapsPay.Em_Project_Employee proj_emp
                ON proj_emp.Employee_Id = tc.employeeId
                   AND proj_emp.Project_Id = tc.projectId
                   AND proj_emp.Is_Deleted = 0
        WHERE  tc.projectEmployeeId IS NOT NULL
              AND tc.contractUnionScheduleOccupationId IS NOT NULL
			 --AND proj_emp.Is_Draft = 1

			   INSERT INTO CapsPay.Em_Occupation
        (
            Project_Employee_Id,
            Schedule_Occupation_Id,
            Effective_Date,
            Pay_Rate,
            Distant_Pay_Rate,
            Rate_Units,
            Hourly_Pay_Rate,
            Distant_Hourly_Pay_Rate,
            Is_Pay_Premium_Ot,
            Ot_Premium_Based_On,
            Distant_Ot_Premium_Based_On,
            Hourly_Ot_Rate,
            Distant_Hourly_Ot_Rate,
            Min_Call_Hrs,
            Guarantee_Hours,
            Distant_Guarantee_Hours,
            Guarantee_Days,
            Distant_Guarantee_Days,
            Prod_Fee,
            Distant_Prod_Fee,
            Prod_Fee_Cap,
            Distant_Prod_Fee_Cap,
            Prod_Fee_Units,
            Tk1_Default,
            Tk2_Default,
            Tk3_Default,
            Tk4_Default,
            Tk5_Default,
            Tk6_Default,
            Tk7_Default,
            Tk8_Default,
            Tk9_Default,
            Tk10_Default,
            Distant_Tk1_Default,
            Distant_Tk2_Default,
            Distant_Tk3_Default,
            Distant_Tk4_Default,
            Distant_Tk5_Default,
            Distant_Tk6_Default,
            Distant_Tk7_Default,
            Distant_Tk8_Default,
            Distant_Tk9_Default,
            Distant_Tk10_Default,
            Is_Deleted,
            Update_Count,
            Updated_On,
            Updated_By
        )
        SELECT DISTINCT
               tc.projectEmployeeId AS Project_Employee_Id,
               tc.dayContractUnionScheduleOccupationId AS Schedule_Occupation_Id,
               GETDATE() AS Effective_Date,
               tc.negotiationRate AS Pay_Rate,
               0 AS Distant_Pay_Rate,
               tc.rateUnit AS Rate_Units,
               tc.hourlyPayRate AS Hourly_Pay_Rate,
               0 AS Distant_Hourly_Pay_Rate,
               tc.isPayPremiumOt AS Is_Pay_Premium_Ot,
               0 AS Ot_Premium_Based_On,
               0 AS Distant_Ot_Premium_Based_On,
               tc.hourlyOTRate AS Hourly_Ot_Rate,
               0 AS Distant_Hourly_Ot_Rate,
               0 AS Min_Call_Hrs,
               tc.guaranteeHours AS Guarantee_Hours,
               0 AS Distant_Guarantee_Hours,
               ISNULL(tc.guaranteeDays,0) AS Guarantee_Days,
               0 AS Distant_Guarantee_Days,
               0 AS Prod_Fee,
               0 AS Distant_Prod_Fee,
               0 AS Prod_Fee_Cap,
               0 AS Distant_Prod_Fee_Cap,
               0 AS Prod_Fee_Units,
               NULL AS Tk1_Default,
               NULL AS Tk2_Default,
               NULL AS Tk3_Default,
               NULL AS Tk4_Default,
               NULL AS Tk5_Default,
               NULL AS Tk6_Default,
               NULL AS Tk7_Default,
               NULL AS Tk8_Default,
               NULL AS Tk9_Default,
               NULL AS Tk10_Default,
               NULL AS Distant_Tk1_Default,
               NULL AS Distant_Tk2_Default,
               NULL AS Distant_Tk3_Default,
               NULL AS Distant_Tk4_Default,
               NULL AS Distant_Tk5_Default,
               NULL AS Distant_Tk6_Default,
               NULL AS Distant_Tk7_Default,
               NULL AS Distant_Tk8_Default,
               NULL AS Distant_Tk9_Default,
               NULL AS Distant_Tk10_Default,
               0 AS Is_Deleted,
               0 AS Update_Count,
               GETDATE() AS Updated_On,
               ISNULL(tc.updateUser, @P_User_Id) AS Updated_By
        FROM #timecard_details tc
            JOIN CapsPay.Em_Project_Employee proj_emp
                ON proj_emp.Employee_Id = tc.employeeId
                   AND proj_emp.Project_Id = tc.projectId
                   AND proj_emp.Is_Deleted = 0
        WHERE  tc.projectEmployeeId IS NOT NULL
              AND tc.dayContractUnionScheduleOccupationId IS NOT NULL
			  --AND proj_emp.Is_Draft = 1

		

        UPDATE tc
        SET tc.occupationId = OCC.Occupation_Id
       FROM #timecard_details tc
            JOIN CapsPay.Em_Occupation OCC
                ON OCC.Project_Employee_Id = tc.projectEmployeeId
                   AND OCC.Schedule_Occupation_Id = tc.contractUnionScheduleOccupationId
                   AND OCC.Is_Deleted = 0;

		UPDATE tc
        SET tc.dayOccupationId = occ.Occupation_Id
        FROM #timecard_details tc
             JOIN CapsPay.Em_Occupation occ
                ON tc.projectEmployeeId = occ.Project_Employee_Id
                   AND tc.dayContractUnionScheduleOccupationId = occ.Schedule_Occupation_Id
                   AND occ.Is_Deleted = 0;



        BEGIN TRY
        BEGIN TRANSACTION timecard;

            INSERT INTO CapsPay.Tc_Timecard_Header
            (
                Location_Id,
                Project_Location_Id,
                Client_Prod_Job_Num_Id,
                Created_By,
                Start_Of_Week,
                Contract_Id,
                Is_No_Pension,
                Occupation_Id,
                Pay_Rate,
                Rate_Units,
                Hourly_Pay_Rate,
                Is_Pay_Premium_Ot,
                Ot_Premium_Based_On,
                Hourly_Ot_Rate,
                Prior_Period_Work_Days,
                Is_Override_Consec_Days,
                Guarantee_Hours,
                Guarantee_Days,
                Min_Call_Hrs,
                Is_Payout_Holiday,
                Is_Payout_Vacation,
                Is_Payout_Ot_Only,
                Is_Payout_St_Only,
                Total_Gross,
                Total_Expenses,
                Total_Otherpay,
                Estimated_Gross,
                Pay_Freq,
                Voucher_Number,
                Is_New_Commercial,
                Hire_Location_Id,
                Is_Allow_Partial_Work_Week,
                Pay_Sheet_Id,
                Is_Deductions_Calced,
                Is_Fringes_Calced,
                Is_Deleted,
                Update_Count,
                Updated_On,
                Updated_By,
                Batch_Id,
                Project_Employee_Id,
                Eor_Employee_Id,
                Timecard_Header_Adjusted_From_Id,
                Is_Reduce_Fwt_To_Avoid_Recoup,
                Is_Reduce_Swt_To_Avoid_Recoup,
                Resident_Geocode,
                Work_Period_D,
                Work_Period_W,
                Work_Period_Bw,
                Work_Period_Sm,
                Work_Period_M,
                Work_Period_Q,
                Work_Period_Sa,
                Work_Period_A,
                Check_Memo,
                Is_Flagged,
                Is_Cfwt_Exempt,
                Is_Sick_Time_Accrual,
                Union_Local_Id,
                Timecard_Type_Id,
                Prev_Timecard_Type_Id,
                Is_Calc_Error,
                Timecard_Header_Overriden_From_Id,
                Is_Sick_Time_Processed,
                Created_On,
                Is_Auto,
                Tc_Automation_Tracking_Id,
                Tc_Doc_Page_Num,
                SSN,
                First_Name,
                Last_Name,
				source
            )
            SELECT MAX(locationId) AS Location_Id,
                   MAX(projectLocationID) AS Project_Location_Id,
                   NULL AS Client_Prod_Job_Num_Id,
                   MAX(updatedBy) AS Created_By,
                   startOfWeek AS Start_Of_Week,
                   tc.contractId AS Contract_Id,
                   0 AS Is_No_Pension,
                   MAX(occupationId) AS Occupation_Id,
                   MAX(negotiationRate) AS Pay_Rate,
                   MAX(tc.rateUnit) AS Rate_Units,
                   MAX(hourlyPayRate) AS Hourly_Pay_Rate,
                   MAX(CONVERT(INT, tc.isPayPremiumOt)) AS Is_Pay_Premium_Ot,
                   0 AS Ot_Premium_Based_On,
                   0 AS Hourly_Ot_Rate,
                   NULL AS Prior_Period_Work_Days,
                   0 AS Is_Override_Consec_Days,
                   MAX(guaranteeHours) AS Guarantee_Hours,
                   MAX(guaranteeDays) AS Guarantee_Days,
                   MAX(minimumCallHours) AS Min_Call_Hrs,
                   0 AS Is_Payout_Holiday,
                   0 AS Is_Payout_Vacation,
                   0 AS Is_Payout_Ot_Only,
                   0 AS Is_Payout_St_Only,
                   MAX(totalGross) AS Total_Gross,
                   0 AS Total_Expenses,
                   0 AS Total_Otherpay,
                   MAX(estimatedGross) AS Estimated_Gross,
                   NULL AS Pay_Freq,
                   NULL AS Voucher_Number,
                   0 AS Is_New_Commercial,
                   MAX(hireLocationId) AS Hire_Location_Id,
                   MAX(CONVERT(INT, isAllowPartialWorkWeek)) AS Is_Allow_Partial_Work_Week,
                   NULL AS Pay_Sheet_Id,
                   MAX(CONVERT(INT, isDeductionCalculated)) AS Is_Deductions_Calced,
                   0 AS Is_Fringes_Calced,
                   MAX(CONVERT(INT, isdeleted)) AS Is_Deleted,
                   MAX(updateCount) AS Update_Count,
                   MAX(updatedOn) AS Updated_On,
                   MAX(updatedBy) AS Updated_By,
                   batchId AS Batch_Id,
                   MAX(projectEmployeeId) AS Project_Employee_Id,
                   MAX(eorEmployeeId) AS Eor_Employee_Id,
                   NULL AS Timecard_Header_Adjusted_From_Id,
                   0 AS Is_Reduce_Fwt_To_Avoid_Recoup,
                   0 AS Is_Reduce_Swt_To_Avoid_Recoup,
                   NULL AS Resident_Geocode,
                   NULL AS Work_Period_D,
                   NULL AS Work_Period_W,
                   NULL AS Work_Period_Bw,
                   NULL AS Work_Period_Sm,
                   NULL AS Work_Period_M,
                   NULL AS Work_Period_Q,
                   NULL AS Work_Period_Sa,
                   NULL AS Work_Period_A,
                   NULL AS Check_Memo,
                   0 AS Is_Flagged,
                   ISNULL(tc.isCfwtExempt,0) AS Is_Cfwt_Exempt,
                   0 AS Is_Sick_Time_Accrual,
                   MAX(unionLocalId) AS Union_Local_Id,
                   timecardTypeId AS Timecard_Type_Id,
                   NULL AS Prev_Timecard_Type_Id,
                   MAX(CONVERT(INT, isErrored)) AS Is_Calc_Error,
                   NULL AS Timecard_Header_Overriden_From_Id,
                   0 AS Is_Sick_Time_Processed,
                   MAX(updatedOn) AS Created_On,
                   0 AS Is_Auto,
                   timecardTrackingId AS Tc_Automation_Tracking_Id,
                   MAX(tcDocumentPageNumbers) AS Tc_Doc_Page_Num,
                   tc.ssn AS ssn,
                   tc.firstName AS First_Name,
                   tc.lastName AS Last_Name,
				   LEFT(tc.source,10)
            FROM #timecard_details tc
                LEFT JOIN CapsPay.Em_Occupation OCC
                    ON OCC.Project_Employee_Id = tc.projectEmployeeId
                       AND OCC.Schedule_Occupation_Id = tc.contractUnionScheduleOccupationId
                       AND OCC.Is_Deleted = 0
            WHERE tc.timecardHeaderId IS NULL
            GROUP BY LEFT(tc.source, 10),
                     tc.startOfWeek,
                     tc.contractId,
                     tc.batchId,
                     tc.timecardTypeId,
                     tc.timecardTrackingId,
                     tc.ssn,
                     tc.firstName,
                     tc.lastName,
					 tc.isCfwtExempt
            ORDER BY Eor_Employee_Id,
                     Project_Employee_Id,
                     Start_Of_Week,
                     Tc_Automation_Tracking_Id;

					
            UPDATE tch
            SET tch.Location_Id = tk.locationId,
                tch.Project_Location_Id = tk.projectLocationID,
                tch.Created_By = tk.updatedBy,
                tch.Start_Of_Week = tk.startOfWeek,
                tch.Contract_Id = tk.contractId,
                tch.Occupation_Id = tk.occupationId,
                tch.Pay_Rate = tk.negotiationRate,
                tch.Rate_Units = tk.rateUnit,
               -- tch.Hourly_Pay_Rate = tk.hourlyPayRate,
                tch.Is_Pay_Premium_Ot = tk.isPayPremiumOt,
               -- tch.Hourly_Ot_Rate = tk.hourlyOTRate,
                tch.Guarantee_Hours = tk.guaranteeHours,
                tch.Guarantee_Days = tk.guaranteeDays,
                tch.Min_Call_Hrs = tk.minimumCallHours,
               -- tch.Total_Gross = tch.Total_Gross,
               -- tch.Estimated_Gross = tch.Estimated_Gross
                tch.Hire_Location_Id = tk.hireLocationId,
                tch.Is_Allow_Partial_Work_Week = tk.isAllowPartialWorkWeek,
                tch.Is_Deductions_Calced = tk.isDeductionCalculated,
                tch.Is_Deleted = tk.isdeleted,
               -- tch.Update_Count = tk.updateCount,
                tch.Updated_On = tk.updatedOn,
                tch.Updated_By = tk.updatedBy,
                tch.Batch_Id = tk.batchId,
                tch.Project_Employee_Id = tk.projectEmployeeId,
                tch.Eor_Employee_Id = tk.eorEmployeeId,
                tch.Union_Local_Id = tk.unionLocalId,
                tch.Timecard_Type_Id = tk.timecardTypeId,
                tch.Is_Calc_Error = tk.isErrored,
                tch.Created_On = tk.updatedOn,
                tch.Tc_Automation_Tracking_Id = tk.timecardTrackingId,
                tch.Tc_Doc_Page_Num = tk.tcDocumentPageNumbers,
                tch.SSN = tk.ssn,
                tch.First_Name = tk.firstName,
                tch.Last_Name = tk.lastName
            FROM CapsPay.Tc_Timecard_Header tch
                JOIN #timecard_details tk
                    ON tk.timecardHeaderId = tch.Timecard_Header_Id
					AND tch.Tc_Automation_Tracking_Id = tk.timecardTrackingId
					AND tch.Batch_Id = tk.batchId
                       AND tch.Is_Deleted = 0
            WHERE tk.timecardHeaderId IS NOT NULL;

			--UPDATE tk
			--SET tk.totalGross = tch.Total_Gross,tk.estimatedGross =tch.Estimated_Gross
			--FROM CapsPay.Tc_Timecard_Header tch
   --             JOIN #timecard_details tk
   --                 ON tk.timecardHeaderId = tch.Timecard_Header_Id
			--		AND tch.Tc_Automation_Tracking_Id = tk.timecardTrackingId
			--		AND tch.Batch_Id = tk.batchId
   --                    AND tch.Is_Deleted = 0
   --         WHERE tk.timecardHeaderId IS NOT NULL;

				UPDATE tc
			SET tc.timecardHeaderId = tch.Timecard_Header_Id
		FROM #timecard_details tc
			    JOIN CapsPay.Tc_Timecard_Header tch
				ON tch.Eor_Employee_Id = tc.EorEmployeeId
				and COALESCE(tc.ssn,tc.projectEmployeeId) = COALESCE(tch.SSN,tch.Project_Employee_Id)
			        AND	 tc.timecardTrackingId = tch.Tc_Automation_Tracking_Id
			           AND tch.Is_Deleted = 0
			WHERE tch.Batch_Id = tc.batchId
			      AND tc.timecardHeaderId IS NULL;			

			    UPDATE pb
			  SET pb.Location_Id = ISNULL(tc.locationId,pb.Location_Id)
			  FROM CapsPay.Pa_Batch pb
			  JOIN #timecard_details tc ON pb.Batch_Id = tc.batchId
			  JOIN CapsPay.Tc_Timecard_Header tch
				ON tch.Eor_Employee_Id = tc.EorEmployeeId 
					and COALESCE(tc.ssn,tc.projectEmployeeId) = COALESCE(tch.SSN,tch.Project_Employee_Id)
			        AND	 tc.timecardTrackingId = tch.Tc_Automation_Tracking_Id
					   AND tch.Batch_Id = pb.Batch_Id
			    WHERE pb.Is_Deleted = 0 AND tch.Is_Deleted = 0;
			       
	
			--		UPDATE tc
			--SET tc.timecardDayId = tcd.Timecard_Day_Id
			--FROM #timecard_details tc
			--    JOIN CapsPay.Tc_Timecard_Day tcd
			--        ON tc.timecardHeaderId = tcd.Timecard_Header_Id
			--           AND tcd.G_Date = tc.gridDate
			--           AND tcd.Is_Deleted = 0
			--WHERE tc.timecardHeaderId IS NOT NULL;

            INSERT INTO CapsPay.Tc_Timecard_Day
            (
                Timecard_Header_Id,
                G_Grid_Index,
                Tk1_Val,
                Tk2_Val,
                Tk3_Val,
                Tk4_Val,
                Tk5_Val,
                Tk6_Val,
                Tk7_Val,
                Tk8_Val,
                Tk9_Val,
                Tk10_Val,
                Location_Id,
                Project_Location_Id,
                Client_Prod_Job_Num_Id,
                Occupation_Id,
                Schedule_Occupation_Id,
                G_Date,
                G_Day_Of_Week,
                G_Work_Day_Num,
                Work_Status,
                Pay_Rate,
                Hourly_Pay_Rate,
                Ot_Premium_Based_On,
                Hourly_Ot_Rate,
                G_Guarantee_Hours,
                G_Is_Waive_Mp1,
                G_Is_Waive_Mp2,
                G_Is_Apply_Grace_Period_1,
                G_Is_Apply_Grace_Period_2,
                G_Is_Apply_Wrap_Period,
                G_Is_Work,
                G_Is_On_Prod,
                G_Is_Idle,
                G_Is_Holiday,
                G_Is_Travel,
                G_Work_Zone,
                Travel_To_Leave,
                Travel_To_Arrive,
                G_Unpaid_Travel_Hours_To,
                Sag_Makeup_Ward_To_In,
                Sag_Makeup_Ward_To_Out,
                G_Time_In,
                G_Is_Ndb,
                G_Is_Half_Day,
                G_Time_Ndb_In,
                G_Time_Ndb_Out,
                G_Time_M1_Out,
                G_Time_M1_In,
                G_Is_Walking_M1,
                G_Time_M2_Out,
                G_Time_M2_In,
                G_Is_Walking_M2,
                G_Time_Set_Dismissal,
                G_Time_Out,
                G_Travel_Hours,
                G_Unpaid_Travel_Hours_From,
                Sag_Makeup_Ward_From_In,
                Sag_Makeup_Ward_From_Out,
                Travel_From_Leave,
                Travel_From_Arrive,
                Sag_Wardrobe,
                Sag_Stunt_Adj,
                Sag_Smoke_Pay,
                Sag_Wet_Pay,
                Sag_Nude_Pay,
                OT_rule_name,
                MP_rule_name,
                CD_rule_name,
                RV_rule_name,
                COD_rule_name,
                Rv_Hours,
                Rv_Hours_Override,
                NP_rule_name,
                G_Is_Wet,
                G_Is_Smoke,
                G_Is_Dust,
                G_Is_Snow,
                G_Is_Wig,
                G_Is_Makeup,
                G_Is_Additional_Spot,
                G_Is_Photodouble,
                G_Is_Integration,
                G_Is_Foreign_Use,
                G_Bump,
                G_Allowance,
                G_Other_Adjustment,
                G_Stunt_Adjustment,
                Is_Day_Ended_In_Gold,
                G_Pension_Hours,
                Actual_Unpaid_Travel_Hours,
                G_Is_Calc_Prod_Fee,
                Unworked_Paid_Hrs,
                Is_Wk_Tot_Include_Travel,
                Venue_High_Hours,
                Venue_High_Maint,
                Venue_Construct_Hours,
                Venue_Construct_Maint,
                Venue_Rigging_Hours,
                Venue_Rigging_Maint,
                Venue_Loading_100,
                Venue_Loading_150,
                Venue_Loading_200,
                Is_Truck_Loading_Bump,
                Job_100,
                Job_150,
                Job_200,
                G_Punch_Time_In,
                G_Punch_Time_M1_Out,
                G_Punch_Time_M1_In,
                G_Punch_Time_Out,
                Is_Venue_Meal_Paid,
                Venue_Base_Maint_100,
                Venue_Base_Maint_150,
                Venue_Base_Maint_200,
                Worked_1X_Hours,
                Worked_All_Hours,
                Paid_1X_Hours,
                Paid_All_Hours,
                Is_Hourcard_Day,
                Is_Deleted,
                Update_Count,
                Updated_On,
                Updated_By,
                Sick_Or_Vacation,
                Sick_Or_Vacation_Hrs,
                Ot_Rule_Id,
                Meal_Penalty_Id,
                Hg_Consec_Day_Rule_Id,
                Hg_Change_Of_Day_Rule_Id,
                Hg_Rest_Violation_Rule_Id,
                Night_Premium_Id,
                G_Pension_Gross,
                G_Pension_Units,
                Is_Disallow_InOut_Times,
                Spread_Of_Hours_Rule_Id,
                SOH_Rule_Name
            )
            SELECT DISTINCT
                   tch.Timecard_Header_Id AS Timecard_Header_Id,
                   gridIndex AS G_Grid_Index,
                   UPPER(tk1value) AS Tk1_Val,
                   UPPER(tk2value) AS Tk2_Val,
                   UPPER(tk3value) AS Tk3_Val,
                   UPPER(tk4value) AS Tk4_Val,
                   UPPER(tk5value) AS Tk5_Val,
                   UPPER(tk6value) AS Tk6_Val,
                   UPPER(tk7value) AS Tk7_Val,
                   UPPER(tk8value) AS Tk8_Val,
                   UPPER(tk9value) AS Tk9_Val,
                   UPPER(tk10value) AS Tk10_Val,
                   tc.locationId AS Location_Id,
                   ISNULL(tc.timecardDetailsprojectLocationId,tc.projectLocationID) AS Project_Location_Id,
                   NULL AS Client_Prod_Job_Num_Id,
                   ISNULL(tc.dayOccupationId,tc.occupationId) AS Occupation_Id,
                   ISNULL(tc.dayContractUnionScheduleOccupationId,tc.contractUnionScheduleOccupationId) AS Schedule_Occupation_Id,
                   gridDate AS G_Date,
                   tc.gridIndex AS G_Day_Of_Week,
                   NULL AS G_Work_Day_Num,
                   tc.workStatus AS Work_Status,
                   tc.dmnegotiationRate AS Pay_Rate,
                   hourlyPayRate AS Hourly_Pay_Rate,
                   NULL AS Ot_Premium_Based_On,
                   hourlyOTRate AS Hourly_Ot_Rate,
                   ISNULL(tc.dmguaranteeHours,tc.guaranteeHours) AS G_Guarantee_Hours,
                   0 AS G_Is_Waive_Mp1,
                   0 AS G_Is_Waive_Mp2,
                   ISNULL(tc.isApplyGracePeriod1,0) AS G_Is_Apply_Grace_Period_1,
                   ISNULL(tc.isApplyGracePeriod2,0) AS G_Is_Apply_Grace_Period_2,
                   ISNULL(tc.isApplyWrapPeriod,0) AS G_Is_Apply_Wrap_Period,
                   1 AS G_Is_Work,
                   0 AS G_Is_On_Prod,
                   0 AS G_Is_Idle,
                   0 AS G_Is_Holiday,
                   0 AS G_Is_Travel,
                   tc.workZone AS G_Work_Zone,
                   NULL AS Travel_To_Leave,
                   NULL AS Travel_To_Arrive,
                   tc.unPaidTravelHoursTo AS G_Unpaid_Travel_Hours_To,
                   NULL AS Sag_Makeup_Ward_To_In,
                   NULL AS Sag_Makeup_Ward_To_Out,
                   tc.mTimeIn AS G_Time_In,
                   isNdb AS G_Is_Ndb,
                   tc.isHalfDay AS G_Is_Half_Day,
                   tc.mNDBTimeIn AS G_Time_Ndb_In,
                   tc.mNDBTimeOut AS G_Time_Ndb_Out,
                   tc.mMeal1TimeOut AS G_Time_M1_Out,
                   tc.mMeal1TimeIn AS G_Time_M1_In,
                   tc.isWalkingMeal1 AS G_Is_Walking_M1,
                   tc.mMeal2TimeOut AS G_Time_M2_Out,
                   tc.mMeal2TimeIn AS G_Time_M2_In,
                   ISNULL(tc.isWalkingMeal1,0) AS G_Is_Walking_M2,
                   NULL AS G_Time_Set_Dismissal,
                   tc.mTimeOut AS G_Time_Out,
                   tc.travelHours AS G_Travel_Hours,
                   tc.unPaidTravelHoursFrom AS G_Unpaid_Travel_Hours_From,
                   NULL AS Sag_Makeup_Ward_From_In,
                   NULL AS Sag_Makeup_Ward_From_Out,
                   NULL AS Travel_From_Leave,
                   NULL AS Travel_From_Arrive,
                   NULL AS Sag_Wardrobe,
                   NULL AS Sag_Stunt_Adj,
                   NULL AS Sag_Smoke_Pay,
                   NULL AS Sag_Wet_Pay,
                   NULL AS Sag_Nude_Pay,
                   NULL AS OT_rule_name,
                   NULL AS MP_rule_name,
                   NULL AS CD_rule_name,
                   NULL AS RV_rule_name,
                   NULL AS COD_rule_name,
                   NULL AS Rv_Hours,
                   NULL AS Rv_Hours_Override,
                   NULL AS NP_rule_name,
                   0 AS G_Is_Wet,
                   0 AS G_Is_Smoke,
                   0 AS G_Is_Dust,
                   0 AS G_Is_Snow,
                   0 AS G_Is_Wig,
                   0 AS G_Is_Makeup,
                   0 AS G_Is_Additional_Spot,
                   0 AS G_Is_Photodouble,
                   0 AS G_Is_Integration,
                   0 AS G_Is_Foreign_Use,
                   0 AS G_Bump,
                   0 AS G_Allowance,
                   0 AS G_Other_Adjustment,
                   0 AS G_Stunt_Adjustment,
                   0 AS Is_Day_Ended_In_Gold,
                   0 AS G_Pension_Hours,
                   0 AS Actual_Unpaid_Travel_Hours,
                   0 AS G_Is_Calc_Prod_Fee,
                   0 AS Unworked_Paid_Hrs,
                   0 AS Is_Wk_Tot_Include_Travel,
                   0 AS Venue_High_Hours,
                   0 AS Venue_High_Maint,
                   0 AS Venue_Construct_Hours,
                   0 AS Venue_Construct_Maint,
                   0 AS Venue_Rigging_Hours,
                   0 AS Venue_Rigging_Maint,
                   0 AS Venue_Loading_100,
                   0 AS Venue_Loading_150,
                   0 AS Venue_Loading_200,
                   0 AS Is_Truck_Loading_Bump,
                   0 AS Job_100,
                   0 AS Job_150,
                   0 AS Job_200,
                   0 AS G_Punch_Time_In,
                   0 AS G_Punch_Time_M1_Out,
                   0 AS G_Punch_Time_M1_In,
                   0 AS G_Punch_Time_Out,
                   0 AS Is_Venue_Meal_Paid,
                   0 AS Venue_Base_Maint_100,
                   0 AS Venue_Base_Maint_150,
                   0 AS Venue_Base_Maint_200,
                   0 AS Worked_1X_Hours,
                   0 AS Worked_All_Hours,
                   0 AS Paid_1X_Hours,
                   0 AS Paid_All_Hours,
                   0 AS Is_Hourcard_Day,
                   ISNULL(tc.isdeleted,0) AS Is_Deleted,
                   0 AS Update_Count,
                   GETDATE() AS Updated_On,
                   updatedBy AS Updated_By,
                   NULL AS Sick_Or_Vacation,
                   0 AS Sick_Or_Vacation_Hrs,
                   NULL AS Ot_Rule_Id,
                   NULL AS Meal_Penalty_Id,
                   NULL AS Hg_Consec_Day_Rule_Id,
                   NULL AS Hg_Change_Of_Day_Rule_Id,
                   NULL AS Hg_Rest_Violation_Rule_Id,
                   NULL AS Night_Premium_Id,
                   0 AS G_Pension_Gross,
                   0 AS G_Pension_Units,
                   0 AS Is_Disallow_InOut_Times,
                   NULL AS Spread_Of_Hours_Rule_Id,
                   NULL AS SOH_Rule_Name
            FROM #timecard_details tc
                JOIN CapsPay.Tc_Timecard_Header tch
                    ON tc.timecardTrackingId = tch.Tc_Automation_Tracking_Id
                    --ON tch.Timecard_Header_Id = tc.timecardHeaderId
                       AND tch.Is_Deleted = 0
                       AND tch.Batch_Id = tc.batchId
                       AND tc.gridDate IS NOT NULL
            WHERE tc.timecardDayId IS NULL;

            UPDATE tcd
            SET tcd.Timecard_Header_Id = tk.timecardHeaderId,
                tcd.G_Grid_Index = tk.gridIndex,
                tcd.Tk1_Val = UPPER(tk.tk1value),
                tcd.Tk2_Val = UPPER(tk.tk2value),
                tcd.Tk3_Val = UPPER(tk.tk3value),
                tcd.Tk4_Val = UPPER(tk.tk4value),
                tcd.Tk5_Val = UPPER(tk.tk5value),
                tcd.Tk6_Val = UPPER(tk.tk6value),
                tcd.Tk7_Val = UPPER(tk.tk7value),
                tcd.Tk8_Val = UPPER(tk.tk8value),
                tcd.Tk9_Val = UPPER(tk.tk9value),
                tcd.Tk10_Val = UPPER(tk.tk10value),
                tcd.Location_Id = tk.locationId,
                tcd.Project_Location_Id = ISNULL(tk.timecardDetailsprojectLocationId,tk.projectLocationID),
                tcd.Occupation_Id = ISNULL(tk.dayOccupationId,tk.occupationId),
				tcd.Schedule_Occupation_Id = ISNULL(tk.dayContractUnionScheduleOccupationId,tk.contractUnionScheduleOccupationId),
                tcd.G_Date = tk.gridDate,
                tcd.G_Day_Of_Week = tk.gridIndex,
				tcd.Work_Status = tk.workStatus,
				tcd.G_Work_Zone = tk.workZone,
                tcd.Pay_Rate = dmnegotiationRate,
             --   tcd.Hourly_Pay_Rate = hourlyPayRate,
            --    tcd.Hourly_Ot_Rate = hourlyOTRate,
                tcd.G_Guarantee_Hours = ISNULL(tk.dmguaranteeHours,tk.guaranteeHours),
				tcd.G_Is_Apply_Grace_Period_1 = tk.isApplyGracePeriod1,
				tcd.G_Is_Apply_Grace_Period_2 = tk.isApplyGracePeriod2,
				tcd.G_Is_Apply_Wrap_Period = tk.isApplyWrapPeriod,
				tcd.G_Is_Walking_M1 = tk.isWalkingMeal1,
                tcd.G_Is_Walking_M2 = tk.isWalkingMeal1,
                tcd.G_Time_In = mTimeIn,
                tcd.G_Is_Ndb = isNdb,
                tcd.G_Time_Ndb_In = tk.mNDBTimeIn,
                tcd.G_Time_Ndb_Out = tk.mNDBTimeOut,
                tcd.G_Time_M1_Out = tk.mMeal1TimeOut,
                tcd.G_Time_M1_In = tk.mMeal1TimeIn,
                tcd.G_Time_M2_Out = tk.mMeal2TimeOut,
                tcd.G_Time_M2_In = tk.mMeal2TimeIn,
                tcd.G_Time_Out = tk.mTimeOut,
                tcd.Is_Deleted = tk.isdeleted,
                tcd.Update_Count = tk.updateCount,
                tcd.Updated_On = GETDATE(),
                tcd.Updated_By = tk.updatedBy,
				tcd.G_Is_Half_Day = tk.isHalfDay,
				tcd.G_Unpaid_Travel_Hours_To = tk.unPaidTravelHoursTo,
				tcd.G_Unpaid_Travel_Hours_From = tk.unPaidTravelHoursFrom,
				tcd.G_Travel_Hours = tk.travelHours
            FROM #timecard_details tk
                JOIN CapsPay.Tc_Timecard_Day tcd
					ON tcd.Timecard_Day_Id = tk.timecardDayId
                       AND tcd.Is_Deleted = 0
            WHERE tk.timecardDayId IS NOT NULL;

           COMMIT TRANSACTION timecard;

        END TRY
        BEGIN CATCH
          ROLLBACK TRANSACTION timecard;
         THROW;
        END CATCH;
      

        UPDATE tc
        SET tc.timecardDayId = tcd.Timecard_Day_Id
        FROM #timecard_details tc
            JOIN CapsPay.Tc_Timecard_Day tcd
                ON tc.timecardHeaderId = tcd.Timecard_Header_Id
                   AND tc.gridDate = tcd.G_Date
                   AND tcd.Is_Deleted = 0
				   where tc.timecardDayId is null;

					UPDATE tc
					SET tc.expenselocationId = loc.Location_Id 
					FROM #timecard_expenses_details tc
				 JOIN #timecard_details tch
				 ON tch.eorEmployeeId = tc.eorEmployeeId
            JOIN CapsPay.Cl_Project_Location projloc
                ON tch.projectId = projloc.Project_Id
				AND tc.expenseProjectLocationId = projloc.Project_Location_Id
                   AND projloc.Is_Deleted = 0
            JOIN CapsPay.Su_Location loc
                ON loc.Location_Id = projloc.Location_Id
                   AND loc.Is_Deleted = 0
				 

  --     			UPDATE tc
		--	SET tc.timecardExpenseId = tce.Timecard_Expense_Id
		--FROM #timecard_expenses_details tc
		--	    JOIN CapsPay.Tc_Expense tce
		--		ON tc.timecardHeaderId = tce.Timecard_Header_Id
		--		and COALESCE(tc.ssn,tc.projectEmployeeId) = COALESCE(tch.SSN,tch.Project_Employee_Id)
		--	        AND	 tc.timecardTrackingId = tch.Tc_Automation_Tracking_Id
		--	           AND tch.Is_Deleted = 0
		--	WHERE tch.Batch_Id = @P_Batch_Id
		--	      AND tc.timecardHeaderId IS NULL;


        DROP TABLE IF EXISTS #maxdatebytc;

        SELECT timecardHeaderId,
               MAX(projectLocationID) AS projectLocationID,
               MAX(locationId) AS locationId,
			   eorEmployeeId
        INTO #maxdatebytc
        FROM #timecard_details
        GROUP BY timecardHeaderId,eorEmployeeId;		

        DROP TABLE IF EXISTS #earnings;
		CREATE TABLE #earnings
		  (
            id INT IDENTITY(1, 1),
			timecardExpenseId BIGINT,
			expenseDate DATE NULL,
            expenseAcct VARCHAR(20) NULL,
            expenseId INT NULL,
            expenseName VARCHAR(50) NULL,
            expenseRate DECIMAL(16, 6) NULL,
			projectLocationID INT,
			locationId INT,
			eorEmployeeId INT,
            timecardHeaderId BIGINT,
			expenseTrackingId VARCHAR(200) NULL,
			expenseQuantity DECIMAL(13, 4) NULL,
			isdeleted BIT  NULL
                DEFAULT ((0))
        )
		INSERT INTO #earnings
		(
		    timecardExpenseId,
		    expenseDate,
		    expenseAcct,
		    expenseId,
		    expenseName,
		    expenseRate,
		    projectLocationID,
		    locationId,
		    eorEmployeeId,
		    timecardHeaderId,
		    expenseTrackingId,
		    expenseQuantity,
		    isdeleted
		)
        SELECT DISTINCT
               tce.timecardExpenseId,
               tce.expenseDate AS expenseDate,
               tce.expenseAcct,
               tce.expenseId,
               tce.expenseName,
               tce.expenseRate,
               ISNULL(tce.expenseProjectLocationId,mtc.projectLocationID) AS projectLocationID,
              ISNULL(tce.expenselocationId, mtc.locationId) AS locationId,
			   tce.eorEmployeeId,
			   mtc.timecardHeaderId,
			   tce.expenseTrackingId,
			   tce.expenseQuantity,
			   tce.isdeleted
        FROM #maxdatebytc mtc
            JOIN #timecard_expenses_details tce
                ON  mtc.eorEmployeeId =tce.eorEmployeeId

        BEGIN TRY

            BEGIN TRANSACTION expenses;

            INSERT INTO CapsPay.Tc_Expense
            (
                Expense_Definition_Id,
                Timecard_Header_Id,
                Client_Prod_Job_Num_Id,
                Tk1_Val,
                Tk2_Val,
                Tk3_Val,
                Tk4_Val,
                Tk5_Val,
                Tk6_Val,
                Tk7_Val,
                Tk8_Val,
                Tk9_Val,
                Tk10_Val,
                Expense_Date,
                Expense_Rate,
                Location_Id,
                Expense_Quantity,
                Expense_Amount,
                Is_Deleted,
                Update_Count,
                Updated_On,
                Updated_By,
                Expense_Location,
                Project_Location_Id,
                Is_Split,
                Schedule_Occupation_Id,
                Work_State,
                Sort_Order,
                Is_Multiple,
                Is_Usage,
                Is_Session,
                Scale,
                Is_Vacation,
                Is_Holiday,
                Is_Misc,
                Is_Expense,
                Is_Taxable,
                Is_Compable,
                Is_Fringeable,
                Is_Commissionable,
                Is_Feesable,
                Rev_Mask,
                Exp_Mask,
                Rev_Mask_Corp,
                Exp_Mask_Corp,
                Is_Supplemental_Pay,
                Pay_Type_Id,
                is_worked_hours,
                project_employee_expense_id
            )
            SELECT a.expenseDefinitionId Expense_Definition_Id,
                   a.timecardHeaderId AS Timecard_Header_Id,
                   NULL AS Client_Prod_Job_Num_Id,
                   UPPER(a.tk1Val) AS Tk1_Val,
                   NULL AS Tk2_Val,
                   NULL AS Tk3_Val,
                   NULL AS Tk4_Val,
                   NULL AS Tk5_Val,
                   NULL AS Tk6_Val,
                   NULL AS Tk7_Val,
                   NULL AS Tk8_Val,
                   NULL AS Tk9_Val,
                   NULL AS Tk10_Val,
                   a.expenseDate AS Expense_Date,
                   a.expenseRate Expense_Rate,
                   a.locationId AS Location_Id,
                   ISNULL(a.expenseQuantity,1) AS Expense_Quantity,
                   (ISNULL(a.expenseRate,0)*ISNULL(a.expenseQuantity,0))  AS Expense_Amount,
                   ISNULL(a.isdeleted,0) AS Is_Deleted,
                   1 AS Update_Count,
                   GETDATE() AS Updated_On,
                   @P_User_Id AS Updated_By,
                   NULL AS Expense_Location,
                   a.projectLocationID AS Project_Location_Id,
                   NULL AS Is_Split,
                   a.occupationId AS Schedule_Occupation_Id,
                   NULL AS Work_State,
                   NULL AS Sort_Order,
                   NULL AS Is_Multiple,
                   NULL AS Is_Usage,
                   NULL AS Is_Session,
                   NULL AS Scale,
                   NULL AS Is_Vacation,
                   NULL AS Is_Holiday,
                   NULL AS Is_Misc,
                   a.isexpense AS Is_Expense,
                   NULL AS Is_Taxable,
                   NULL AS Is_Compable,
                   NULL AS Is_Fringeable,
                   NULL AS Is_Commissionable,
                   NULL AS Is_Feesable,
                   NULL AS Rev_Mask,
                   NULL AS Exp_Mask,
                   NULL AS Rev_Mask_Corp,
                   NULL AS Exp_Mask_Corp,
                   NULL AS Is_Supplemental_Pay,
                   NULL AS Pay_Type_Id,
                   0 AS is_worked_hours,
                   NULL AS project_employee_expense_id
            FROM
            (
                SELECT DISTINCT
				e.timecardExpenseId,
                       e.expenseDate,
                       e.expenseAcct tk1Val,
                       e.expenseRate expenseRate,
                       expdef.Expense_Definition_Id AS expenseDefinitionId,
                       e.projectLocationID,
                       e.locationId,
					   e.expenseQuantity,
					   e.isdeleted,
					   tc.timecardHeaderId,
					   tc.occupationId,
					   tc.isexpense,
					   e.expenseTrackingId
                FROM #earnings e
                    JOIN CapsPay.As_Expense_Definition expdef
                        ON e.expenseId = expdef.Expense_Definition_Id
						JOIN #timecard_details tc
					  on tc.eorEmployeeId = e.eorEmployeeId
                WHERE expdef.Is_Active = 1
                      AND e.timecardExpenseId IS NULL
                      AND ISNULL(e.expenseRate, 0) != 0
            ) AS a;
		
			UPDATE tce
            SET tce.Expense_Definition_Id = a.expenseId,
                tce.Timecard_Header_Id = a.timecardHeaderId,
                tce.Tk1_Val = UPPER(a.expenseAcct),
                tce.Expense_Date = a.expenseDate,
                tce.Expense_Rate = a.expenseRate,
                tce.Location_Id = a.locationId,
                tce.Expense_Quantity = a.expenseQuantity,
                tce.Is_Deleted = ISNULL(a.isdeleted,0),
                tce.Update_Count = 1,
                tce.Updated_On = GETDATE(),
                tce.Updated_By = @P_User_Id,
                tce.Project_Location_Id = a.projectLocationID,
				tce.Expense_Amount = (ISNULL(a.expenseRate,0)*ISNULL(a.expenseQuantity,0))
            FROM #earnings a
                JOIN CapsPay.Tc_Expense tce
                      ON  tce.Timecard_Expense_Id = a.timecardExpenseId
            WHERE a.timecardExpenseId IS NOT NULL
                  AND tce.Is_Deleted = 0;

            DROP TABLE IF EXISTS #multiple_expenses;
			CREATE TABLE #multiple_expenses
			(
			    id INT IDENTITY(1, 1),
			    timecardExpendeId BIGINT,
			    timecardHeaderId BIGINT
			);
			INSERT INTO #multiple_expenses
			(
			    timecardExpendeId,
			    timecardHeaderId
			)
			SELECT DISTINCT
			       tce.Timecard_Expense_Id AS timecardExpendeId,
			       tce.Timecard_Header_Id
			FROM #earnings e
			JOIN CapsPay.Tc_Expense tce
			ON e.timecardHeaderId = tce.Timecard_Header_Id
			WHERE tce.Is_Deleted = 0;

			UPDATE e
			SET timecardExpenseId = me.timecardExpendeId
			FROM #multiple_expenses me
			JOIN #earnings e
			ON e.timecardHeaderId = me.timecardHeaderId AND e.id = me.id

            COMMIT TRANSACTION expenses;
        END TRY
        BEGIN CATCH
            ROLLBACK TRANSACTION expenses;
            THROW;
        END CATCH;

        BEGIN TRY
            BEGIN TRANSACTION defaultmessages;

            INSERT INTO CapsPay.Tc_Timecard_Msgs
            (
                Batch_Id,
                Timecard_Header_Id,
                SSN,
                Created_On,
                Process_Type,
                Severity,
                Compute_Msg,
                Is_Deleted,
                Updated_By
            )
            SELECT DISTINCT
                   tc.batchId,
                   tc.timecardHeaderId Timecard_Header_Id,
                   tc.ssn SSN,
                   GETDATE() AS Created_On,
                   'AutoImportDefaults' AS Process_Type,
                   'E' AS Severity,
                   CONCAT(tc.defaultMsgs, ' please fix and re-compute the timecard.') AS Compute_Msg,
                   0 AS Is_Deleted,
                   ISNULL(tc.updateUser, @P_User_Id) AS Updated_By
            FROM #timecard_details tc
            WHERE isErrored = 1
                  OR isexpense = 1;


            INSERT INTO CapsPay.Su_Text
            (
                Parent_Table,
                Parent_Key,
                Updated_On,
                Comment,
                Is_Show_On_Invoice,
                Is_Deleted,
                Update_Count,
                Updated_By
            )
            SELECT DISTINCT
                   'TCH',
                   tc.timecardHeaderId,
                   GETDATE(),
                   'Timecard page number ' + tc.tcDocumentPageNumbers + ' in payroll file',
                   0,
                   0,
                   0,
                   ISNULL(tc.updateUser, @P_User_Id)
            FROM #timecard_details tc
            WHERE isErrored = 1;

            COMMIT TRANSACTION defaultmessages;
        END TRY
        BEGIN CATCH
            ROLLBACK TRANSACTION defaultmessages;
            THROW;
        END CATCH;
		
		IF EXISTS (SELECT 1 FROM 
		 CapsPay.Su_Text txt
		 JOIN #timecard_details tc
		 ON tc.timecardHeaderId = txt.Parent_Key AND txt.Is_Deleted =0)
		 BEGIN
				UPDATE txt
			SET txt.Comment = tc.Comment
			FROM CapsPay.su_text txt
			 JOIN #timecard_details tc
			ON tc.timecardHeaderId = txt.Parent_Key AND txt.Is_Deleted =0
		 END
		 ELSE
		 BEGIN
			INSERT INTO CapsPay.Su_Text
            (
                Parent_Table,
                Parent_Key,
                Updated_On,
                Comment,
                Is_Show_On_Invoice,
                Is_Deleted,
                Update_Count,
                Updated_By
            )
            SELECT DISTINCT
                   'TCH',
                   tc.timecardHeaderId,
                   GETDATE(),
                   tc.comment,
                   0,
                   0,
                   0,
                   ISNULL(tc.updateUser, @P_User_Id)
            FROM #timecard_details tc;
			END
        BEGIN TRY
            BEGIN TRANSACTION worklistcheckbox;
            UPDATE CapsPay.Pa_Batch
            SET Is_Checked_Keyed = 1,
                Checked_Keyed_Updated_By = 40299,
                Checked_Keyed_Updated_On = GETDATE()
            WHERE Payroll_Input_Id = @P_Payroll_Input_Id;
            COMMIT TRANSACTION worklistcheckbox;
        END TRY
        BEGIN CATCH
            ROLLBACK TRANSACTION worklistcheckbox;
            THROW;
        END CATCH;
        DROP TABLE IF EXISTS #tmp_final_result;
        CREATE TABLE #tmp_final_result
        (
            sourceTable VARCHAR(200),
            eorId TINYINT,
            clientId INT,
            projectId INT,
            timecardTrackingId VARCHAR(100) NULL,
            batchId BIGINT,
            timecardHeaderId BIGINT,
            timecardDayId BIGINT,
            timecardType VARCHAR(5),
            startOfWeek DATE,
            ssn VARCHAR(20),
            eorEmployeeId INT,
            employeeId INT,
            firstName VARCHAR(50),
            lastName VARCHAR(50),
            middleName VARCHAR(50),
            loanOutId INT,
            loanOutName VARCHAR(200),
            batchStatus VARCHAR(20),
            batchType VARCHAR(20),
            clientType VARCHAR(30),
            projectLocationID INT,
            locationId INT,
            workStatus VARCHAR(15),
            workZone VARCHAR(20),
            geocode VARCHAR(50),
            locationCode VARCHAR(20),
            unionLocalId INT,
            unionId VARCHAR(20),
            contractType VARCHAR(40),
            occupationCode VARCHAR(20),
            updateUser INT,
            negotiationRate DECIMAL(16, 6),
            dmnegotiationRate DECIMAL(16, 6),
			guaranteeHours DECIMAL(5, 2),
            rateUnit VARCHAR(3),
            estimatedGross DECIMAL(32, 2) NOT NULL
                DEFAULT ((0)),
            gridDate DATE,
            gridIndex TINYINT,
            timeIn DECIMAL(9, 2) NULL,
            timeOut DECIMAL(9, 2) NULL,
            tk1value VARCHAR(20),
            travelHours VARCHAR(50),
            meal1TimeOut DECIMAL(9, 2) NULL,
            meal1TimeIn DECIMAL(9, 2) NULL,
            meal2TimeOut DECIMAL(9, 2) NULL,
            meal2TimeIn DECIMAL(9, 2) NULL,
            totalGross DECIMAL(20, 2) NOT NULL
                DEFAULT ((0)),
            isdeleted BIT NOT NULL
                DEFAULT ((0)),
            updatedOn DATETIME NOT NULL
                DEFAULT ((GETDATE())),
            updatedBy INT,
            zipCode VARCHAR(20) NULL,
            isErrored BIT NOT NULL
                DEFAULT ((0)),
            projectEmployeeId INT NULL,
            occupationId INT NULL,
            contractUnionScheduleOccupationId INT NULL,
            jobTitle VARCHAR(255) NULL,
            employeeName VARCHAR(500) NULL,
            isexpense BIT NOT NULL
                DEFAULT ((0)),
            mTimeIn DECIMAL(9,2),
            mTimeOut DECIMAL(9,2),
            mNDBTimeOut DECIMAL(9,2),
            mNDBTimeIn DECIMAL(9,2),
            mMeal1TimeOut DECIMAL(9,2),
            mMeal1TimeIn DECIMAL(9,2),
            mMeal2TimeOut DECIMAL(9,2),
            mMeal2TimeIn DECIMAL(9,2),
            source VARCHAR(200),
            id INT IDENTITY(1, 1),
            expenseAcct VARCHAR(20) NULL,
            expenseDate DATE NULL,
            expenseId SMALLINT NULL,
            expenseName VARCHAR(50) NULL,
            expenseRate DECIMAL(16, 6) NULL,
			defaultMsgs VARCHAR(8000) NULL,
			timecardExpenseId BIGINT,
			timecardDayTrackingId VARCHAR(300) NULL,
			expenseTrackingId VARCHAR(300) NULL,
			expenseQuantity DECIMAL(13, 4) NULL,
			hireLocationId smallint NULL,
			expenseProjectLocationId INT


        );

        INSERT INTO #tmp_final_result
        (
            sourceTable,
            eorId,
            clientId,
            projectId,
            timecardTrackingId,
            batchId,
            timecardHeaderId,
            timecardDayId,
            timecardType,
            startOfWeek,
            ssn,
            eorEmployeeId,
            employeeId,
            firstName,
            lastName,
            middleName,
            loanOutId,
            loanOutName,
            batchStatus,
            batchType,
            clientType,
            projectLocationID,
            locationId,
            workStatus,
            workZone,
            geocode,
            locationCode,
            unionLocalId,
            unionId,
            contractType,
            occupationCode,
            updateUser,
            negotiationRate,
            dmnegotiationRate,
			guaranteeHours,
            rateUnit,
            estimatedGross,
            gridDate,
            gridIndex,
            timeIn,
            timeOut,
            tk1value,
            travelHours,
            meal1TimeOut,
            meal1TimeIn,
            meal2TimeOut,
            meal2TimeIn,
            totalGross,
            isdeleted,
            updatedOn,
            updatedBy,
            zipCode,
            isErrored,
            projectEmployeeId,
            occupationId,
            contractUnionScheduleOccupationId,
            jobTitle,
            employeeName,
            isexpense,
            mTimeIn,
            mTimeOut,
            mNDBTimeOut,
            mNDBTimeIn,
            mMeal1TimeOut,
            mMeal1TimeIn,
            mMeal2TimeOut,
            mMeal2TimeIn,
            source,
			defaultMsgs,
			timecardDayTrackingId,
			hireLocationId
        )
        SELECT DISTINCT
               'Timecard Day' AS sourceTable,
               eorId,
               clientId,
               projectId,
               timecardTrackingId,
               batchId,
               tc.timecardHeaderId,
               timecardDayId,
               timecardType,
               startOfWeek,
               ssn,
               eorEmployeeId,
               employeeId,
               firstName,
               lastName,
               middleName,
               loanOutId,
               loanOutName,
               batchStatus,
               batchType,
               clientType,
               projectLocationID,
               locationId,
               workStatus,
               workZone,
               geocode,
               locationCode,
               unionLocalId,
               unionId,
               contractType,
               occupationCode,
               updateUser,
               negotiationRate,
               dmnegotiationRate,
			   guaranteeHours,
               rateUnit,
               estimatedGross,
               gridDate,
               gridIndex,
               timeIn,
               timeOut,
               tk1value,
               travelHours,
               meal1TimeOut,
               meal1TimeIn,
               meal2TimeOut,
               meal2TimeIn,
               totalGross,
               isdeleted,
               updatedOn,
               updatedBy,
               zipCode,
               isErrored,
               projectEmployeeId,
               occupationId,
               contractUnionScheduleOccupationId,
               jobTitle,
               employeeName,
               isexpense,
               mTimeIn,
               mTimeOut,
               mNDBTimeOut,
               mNDBTimeIn,
               mMeal1TimeOut,
               mMeal1TimeIn,
               mMeal2TimeOut,
               mMeal2TimeIn,
               source,
			   defaultMsgs,
			   timecardDayTrackingId,
			   hireLocationId
        FROM #timecard_details tc;
				
        INSERT INTO #tmp_final_result
        (
               sourceTable,			
			   eorId,
               clientId,
               projectId,
               timecardTrackingId,
               batchId,
               timecardHeaderId,
               timecardType,
               startOfWeek,
               ssn,
               eorEmployeeId,
               employeeId,
               firstName,
               lastName,
               middleName,
               loanOutId,
               loanOutName,
               batchStatus,
               batchType,
               clientType,
               projectLocationID,
               locationId,
               workStatus,
               workZone,
               geocode,
               locationCode,
               unionLocalId,
               unionId,
               contractType,
               occupationCode,
               updateUser,
               tk1value,
               updatedOn,
               updatedBy,
               zipCode,
               isErrored,
               projectEmployeeId,
               occupationId,
               contractUnionScheduleOccupationId,
               jobTitle,
               employeeName,
               isexpense,
               source,
			   defaultMsgs,
			   expenseAcct,
			   expenseDate,
			   expenseId,
			   expenseName,
			   expenseRate,
			   timecardExpenseId,
			   expenseTrackingId,
			   expenseQuantity,
			   expenseProjectLocationId
			   
        )
        SELECT DISTINCT
               'Timecard Expenses' AS sourceTable,
			   final.eorId,
               final.clientId,
               final.projectId,
               NULL AS timecardTrackingId,
               final.batchId,
               tce.timecardHeaderId,
               final.timecardType,
               final.startOfWeek,
               final.ssn,
               final.eorEmployeeId,
               final.employeeId,
               final.firstName,
               final.lastName,
               final.middleName,
               final.loanOutId,
               final.loanOutName,
               final.batchStatus,
               final.batchType,
               final.clientType,
               final.projectLocationID,
               final.locationId,
               final.workStatus,
               final.workZone,
               final.geocode,
               final.locationCode,
               final.unionLocalId,
               final.unionId,
               final.contractType,
               final.occupationCode,
               final.updateUser,
               final.tk1value,
               final.updatedOn,
               final.updatedBy,
               final.zipCode,
               final.isErrored,
               final.projectEmployeeId,
               final.occupationId,
               final.contractUnionScheduleOccupationId,
               final.jobTitle,
               final.employeeName,
               final.isexpense,
               final.source,
			   final.defaultMsgs,
               tce.expenseAcct,
               tce.expenseDate,
               tce.expenseId,
               tce.expenseName,
               tce.expenseRate,
			   tce.timecardExpenseId,
			   tce.expenseTrackingId,
			   tce.expenseQuantity,
			   final.expenseProjectLocationId
         FROM #earnings tce
            JOIN #tmp_final_result final
              ON final.timecardHeaderId= tce.timecardHeaderId
			  AND final.eorEmployeeId = tce.eorEmployeeId;


							SELECT DISTINCT
			       id,
			       sourceTable,
			       eorId,
			       clientId,
			       projectId,
			       batchId,
			       eorEmployeeId,
			       ssn,
			       employeeId,
			       firstName,
			       lastName,
			       middleName,
			       timecardHeaderId,
			       timecardTrackingId,
			       timecardDayId,
			       timecardDayTrackingId,
			       timecardExpenseId,
			       expenseTrackingId,
			       timecardType,
			       startOfWeek,
			       loanOutId,
			       loanOutName,
			       batchStatus,
			       batchType,
			       clientType,
			       projectLocationID,
			       locationId,
			       workStatus,
			       workZone,
			       geocode,
			       locationCode,
			       unionLocalId,
			       unionId,
			       contractType,
			       occupationCode,
			       updateUser,
			       negotiationRate,
			       dmnegotiationRate,
				   guaranteeHours,
			       rateUnit,
			       estimatedGross,
			       gridDate,
			       gridIndex,
			       timeIn,
			       timeOut,
			       tk1value,
			       travelHours,
			       meal1TimeOut,
			       meal1TimeIn,
			       meal2TimeOut,
			       meal2TimeIn,
			       totalGross,
			       isdeleted,
			       updatedOn,
			       updatedBy,
			       zipCode,
			       isErrored,
			       projectEmployeeId,
			       occupationId,
			       contractUnionScheduleOccupationId,
			       jobTitle,
			       employeeName,
			       isexpense,
			       mTimeIn,
			       mTimeOut,
			       mNDBTimeOut,
			       mNDBTimeIn,
			       mMeal1TimeOut,
			       mMeal1TimeIn,
			       mMeal2TimeOut,
			       mMeal2TimeIn,
			       expenseAcct,
			       expenseDate,
			       expenseId,
			       expenseName,
			       expenseRate,
				   expenseProjectLocationId,
			       defaultMsgs,
			       expenseQuantity,
			       hireLocationId,
			       source
			FROM #tmp_final_result
			ORDER BY sourceTable ASC;
		END TRY
		BEGIN CATCH
		THROW;
		END CATCH
        
END;
		
GO
PRINT N'Altering [CapsPay].[usp_process_payroll_Validation_timecards]'
GO
ALTER PROCEDURE [CapsPay].[usp_process_payroll_Validation_timecards] 
(
    @P_Payroll_Input_Id BIGINT,
    @P_Batch_Id BIGINT,
    @P_User_Id INT
)
AS
---CapsPay.usp_process_payroll_validation_timecards 458085,1668263,null  


--DECLARE @P_Payroll_Input_Id BIGINT = 458251,
--        @P_Batch_Id BIGINT = 1668313,
--        @P_User_Id INT;
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    DECLARE @json VARCHAR(MAX) =
            (
                SELECT Payroll_Input
                FROM CapsPay.Payroll_Input WITH (NOLOCK)
                WHERE Payroll_Input_Id = @P_Payroll_Input_Id
                      AND Is_Deleted = 0
            );

    DECLARE @batchId INT;
    DECLARE @source VARCHAR(200);
    DECLARE @updateUser INT;

    SELECT @batchId = batchId,
           @source = source,
           @updateUser = updateUser
    FROM
        OPENJSON(@json)
        WITH
        (
            batchId INT '$.batchId',
            PackageTrackingId VARCHAR(200) '$.PackageTrackingId',
            source VARCHAR(200) '$.source',
            updateUser VARCHAR(200) '$.updateUser'
        );

    IF NOT EXISTS
    (
        SELECT 1
        FROM CapsPay.Pa_Batch
        WHERE Batch_Status IN ( 'Open', 'Unclaimed' )
              AND Batch_Id = ISNULL(@batchId, @P_Batch_Id)
              AND Is_Deleted = 0
    )
        RETURN;

    ------------------inserting header and day level JSON data ------------------------  

    DROP TABLE IF EXISTS #timecard_details;
    CREATE TABLE #timecard_details
    (
        id INT IDENTITY(1, 1),
        headersourceTable VARCHAR(50),
        daysourceTable VARCHAR(50),
        timecardHeaderId BIGINT,
        startOfWeek DATE,
        eorEmployeeId INT,
        batchId BIGINT,
        projectId INT,
        CreatedUser INT,
        CreatedOn DATETIME NOT NULL
            DEFAULT ((GETDATE())),
        timecardTrackingId VARCHAR(300) NULL,
        timecardDayTrackingId VARCHAR(300) NULL,
        source VARCHAR(200),
        projectLocationID INT,
        rateUnit VARCHAR(10),
        occupationCode VARCHAR(250),
        jobtitle VARCHAR(500),
        negotiationRate DECIMAL(32, 6),
        unionId VARCHAR(25),
        unionLocalId INT,
        timecardDetailsGridDate VARCHAR(50),
        isValidationFailed BIT NOT NULL
            DEFAULT ((0)),
        timecardMsgs VARCHAR(8000) NOT NULL
            DEFAULT (('')),
        timecardDayMsgs VARCHAR(8000) NOT NULL
            DEFAULT (('')),
        guaranteeHours DECIMAL(9, 2),
        guaranteeDays INT,
        timecardDetailsprojectLocationId INT,
        clientId INT,
        dayOccupationCode VARCHAR(250),
        dayJobTitle VARCHAR(500),
        timeIn DECIMAL(4, 2),
        timeOut DECIMAL(4, 2),
        meal1TimeOut DECIMAL(4, 2),
        meal1TimeIn DECIMAL(4, 2),
        meal2TimeOut DECIMAL(4, 2),
        meal2TimeIn DECIMAL(4, 2),
        tk1value VARCHAR(15),
        tk2value VARCHAR(15),
        tk3value VARCHAR(15),
        tk4value VARCHAR(15),
        tk5value VARCHAR(15),
        tk6value VARCHAR(15),
        tk7value VARCHAR(15),
        tk8value VARCHAR(15),
        tk9value VARCHAR(15),
        tk10value VARCHAR(15),
        workStatus VARCHAR(30),
        unPaidTravelHoursFrom DECIMAL(9, 2),
        unPaidTravelHoursTo DECIMAL(9, 2),
        workZone VARCHAR(20),
        travelHours DECIMAL(9, 2),
        isHalfDay BIT NOT NULL
            DEFAULT ((0)),
        hireLocationId INT,
        isWalkingMeal1 BIT NOT NULL
            DEFAULT ((0)),
        isPayPremiumOt BIT NOT NULL
            DEFAULT ((0)),
        employeeTypeId SMALLINT,
        eorId TINYINT
    );

    INSERT INTO #timecard_details
    (
        timecardHeaderId,
        startOfWeek,
        eorEmployeeId,
        batchId,
        projectId,
        CreatedUser,
        CreatedOn,
        timecardTrackingId,
        timecardDayTrackingId,
        source,
        projectLocationID,
        rateUnit,
        occupationCode,
        jobtitle,
        negotiationRate,
        unionId,
        unionLocalId,
        timecardDetailsGridDate,
        guaranteeHours,
        guaranteeDays,
        timecardDetailsprojectLocationId,
        clientId,
        dayOccupationCode,
        dayJobTitle,
        timeIn,
        timeOut,
        meal1TimeOut,
        meal1TimeIn,
        meal2TimeOut,
        meal2TimeIn,
        tk1value,
        tk2value,
        tk3value,
        tk4value,
        tk5value,
        tk6value,
        tk7value,
        tk8value,
        tk9value,
        tk10value,
        workStatus,
        unPaidTravelHoursFrom,
        unPaidTravelHoursTo,
        workZone,
        travelHours,
        isHalfDay,
        hireLocationId,
        isWalkingMeal1,
        isPayPremiumOt,
        employeeTypeId,
        eorId
    )
    SELECT DISTINCT
           timecardHeaderId AS timecardheaderId,
           startOfWeek,
           eorEmployeeId,
           ISNULL(@batchId, @P_Batch_Id) AS batchId,
           projectId,
           ISNULL(@updateUser, @P_User_Id) AS CreatedUser,
           GETDATE() AS CreatedOn,
           timecardTrackingId,
           timecardDayTrackingId,
           @source AS source,
           projectLocationId,
           IIF(rateUnit IN ( 'HR', 'H' ),
               'H',
               IIF(rateUnit IN ( 'DAY', 'D' ),
                   'D',
                   IIF(rateUnit IN ( 'WEEK', 'W' ),
                       'W',
                       IIF(rateUnit = 'BW',
                           'BW',
                           IIF(rateUnit = 'SM',
                               'SM',
                               IIF(rateUnit = 'M',
                                'M',
                                IIF(rateUnit = 'Q', 'Q', IIF(rateUnit = 'SA', 'SA', IIF(rateUnit = 'A', 'A', NULL))))))))) AS rateUnit,
           occCode AS occupationCode,
           jobtitle,
           negotiationRate,
           unionId,
           unionLocalId,
           timecardDetailsGridDate,
           guaranteeHours,
           guaranteeDays,
           timecardDetailsprojectLocationId,
           clientId,
           dayOccupationCode,
           dayJobTitle,
           timecardDetailsTimeIn AS timeIn,
           timecardDetailsTimeOut AS [timeOut],
           timecardDetailsMeal1TimeOut AS meal1TimeOut,
           timecardDetailsMeal1TimeIn AS meal1TimeIn,
           timecardDetailsMeal2TimeOut AS meal2TimeOut,
           timecardDetailsMeal2TimeIn AS meal2TimeIn,
           tk1value,
           tk2value,
           tk3value,
           tk4value,
           tk5value,
           tk6value,
           tk7value,
           tk8value,
           tk9value,
           tk10value,
           workStatus,
           unPaidTravelHoursFrom,
           unPaidTravelHoursTo,
           workZone,
           travelHours,
           isHalfDay,
           hireLocationId,
           isWalkingMeal1,
           isPayPremiumOt,
           employeeTypeId,
           eorId
    FROM
        OPENJSON(@json, '$.tcPayrollInput')
        WITH
        (
            packageHeader NVARCHAR(MAX) '$.packageHeader' AS JSON,
            timecards NVARCHAR(MAX) '$.timecards' AS JSON
        )
        CROSS APPLY
        OPENJSON(timecards)
        WITH
        (
            timecardHeaderId BIGINT '$.timecardHeaderId',
            timecardTrackingId VARCHAR(100) '$.headerItemId',
            startOfWeek DATE '$.startOfWeek',
            clientId BIGINT '$.clientId',
            projectId BIGINT '$.projectId',
            employee NVARCHAR(MAX) '$.employee' AS JSON,
            timecardDetails NVARCHAR(MAX) '$.timecardDetails' AS JSON,
            projectLocationId VARCHAR(30) '$.projectLocationId',
            rateUnit VARCHAR(5) '$.rateUnit',
            occupation NVARCHAR(MAX) '$.occupation' AS JSON,
            [union] NVARCHAR(MAX) '$.union' AS JSON,
            dealmemo NVARCHAR(MAX) '$.dealMemo' AS JSON,
            guaranteeDays INT '$.guaranteeDays',
            hireLocationId INT '$.hireLocationId',
            isPayPremiumOt VARCHAR(30) '$.isPayPremiumOt'
        )
        CROSS APPLY
        OPENJSON(employee)
        WITH
        (
            eorEmployeeId BIGINT '$.eorEmployeeId',
            ssn VARCHAR(20) '$.Code',
            firstName VARCHAR(200) '$.firstName',
            lastName VARCHAR(200) '$.lastName',
            employeeTypeId VARCHAR(50) '$.employeeTypeId',
            eorId VARCHAR(10) '$.eorId'
        )
        CROSS APPLY
        OPENJSON(dealmemo)
        WITH
        (
            negotiationRate DECIMAL(32, 6) '$.negotiationRate',
            guaranteeHours DECIMAL(9, 2) '$.guaranteeHours'
        )
        CROSS APPLY
        OPENJSON([union])
        WITH
        (
            unionId VARCHAR(50) '$.unionId',
            unionLocalId INT '$.unionLocalId'
        )
        CROSS APPLY
        OPENJSON(occupation)
        WITH
        (
            occCode VARCHAR(200) '$.occCode',
            jobtitle VARCHAR(500) '$.occDesc'
        )
        CROSS APPLY
        OPENJSON(timecardDetails)
        WITH
        (
            timecardDayTrackingId VARCHAR(100) '$.lineItemId',
            timecardDetailsTimecardHeaderId BIGINT '$.timecardHeaderId',
            timecardDetailsGridDate DATE '$.gridDate',
            timecardDetailsprojectLocationId INT '$.projectLocationId',
            timecardDetailsOccupation NVARCHAR(MAX) '$.occupation' AS JSON,
            timecardDetailsTimeIn DECIMAL(18, 2) '$.timeIn',
            timecardDetailsMeal1TimeOut DECIMAL(18, 2) '$.meal1TimeOut',
            timecardDetailsMeal1TimeIn DECIMAL(18, 2) '$.meal1TimeIn',
            timecardDetailsMeal2TimeOut DECIMAL(18, 2) '$.meal2TimeOut',
            timecardDetailsMeal2TimeIn DECIMAL(18, 2) '$.meal2TimeIn',
            timecardDetailsTimeOut DECIMAL(18, 2) '$.timeOut',
            tk1value VARCHAR(20) '$.tk1Value',
            tk2value VARCHAR(20) '$.tk2Value',
            tk3value VARCHAR(20) '$.tk3Value',
            tk4value VARCHAR(20) '$.tk4Value',
            tk5value VARCHAR(20) '$.tk5Value',
            tk6value VARCHAR(20) '$.tk6Value',
            tk7value VARCHAR(20) '$.tk7Value',
            tk8value VARCHAR(20) '$.tk8Value',
            tk9value VARCHAR(20) '$.tk9Value',
            tk10value VARCHAR(20) '$.tk10Value',
            workStatus VARCHAR(30) '$.workStatus',
            unPaidTravelHoursFrom DECIMAL(18, 2) '$.unPaidTravelHoursFrom',
            unPaidTravelHoursTo DECIMAL(18, 2) '$.unPaidTravelHoursTo',
            workZone VARCHAR(20) '$.workZone',
            travelHours DECIMAL(9, 2) '$.travelHours',
            isHalfDay VARCHAR(3) '$.isHalfDay',
            isWalkingMeal1 VARCHAR(3) '$.isWalkingMeal1'
        )
        CROSS APPLY
        OPENJSON(timecardDetailsOccupation)
        WITH
        (
            dayOccupationCode VARCHAR(500) '$.occCode',
            dayJobTitle VARCHAR(1000) '$.occDesc'
        );

    ------------------------- Expenses json data -------------------  
    DROP TABLE IF EXISTS #timecard_expenses;
    CREATE TABLE #timecard_expenses
    (
        id INT IDENTITY(1, 1),
        sourceTable VARCHAR(50),
        eorEmployeeId INT,
        timecardHeaderId BIGINT,
        timecardExpenseDefId INT NULL,
        timecardExpenseTrackingId VARCHAR(200),
        expenseDate VARCHAR(20),
        isValidationFailed BIT NOT NULL
            DEFAULT ((0)),
        expenseMsgs VARCHAR(8000) NOT NULL
            DEFAULT (('')),
        expenseQuantity DECIMAL(32, 6) NULL,
        expenseRate DECIMAL(32, 6) NULL,
        tk1value VARCHAR(15),
        expenseProjectLocationId INT
    );

    INSERT INTO #timecard_expenses
    (
        sourceTable,
        eorEmployeeId,
        timecardHeaderId,
        timecardExpenseDefId,
        timecardExpenseTrackingId,
        expenseDate,
        expenseQuantity,
        expenseRate,
        tk1value,
        expenseProjectLocationId
    )
    SELECT 'Timecard Expenses' AS sourceTable,
           eorEmployeeId,
           timecardHeaderId,
           timecardExpenseDefId,
           timecardExpenseTrackingId,
           expenseDate,
           expenseQuantity,
           expenseRate,
           tk1value,
           expenseProjectLocationId
    FROM
        OPENJSON(@json, '$.tcPayrollInput')
        WITH
        (
            timecards NVARCHAR(MAX) '$.timecards' AS JSON
        )
        CROSS APPLY
        OPENJSON(timecards)
        WITH
        (
            timecardHeaderId VARCHAR(100) '$.timecardHeaderId',
            expenses NVARCHAR(MAX) '$.reimbursements' AS JSON,
            employee NVARCHAR(MAX) '$.employee' AS JSON
        )
        CROSS APPLY
        OPENJSON(employee)
        WITH
        (
            eorEmployeeId VARCHAR(20) '$.eorEmployeeId'
        )
        CROSS APPLY
        OPENJSON(expenses)
        WITH
        (
            timecardExpenseTrackingId VARCHAR(200) '$.expenseItemId',
            timecardExpenseDefId VARCHAR(20) '$.expenseDefId',
            expenseDate VARCHAR(20) '$.expenseDate',
            expenseQuantity DECIMAL(32, 6) '$.expenseQuantity',
            expenseRate DECIMAL(32, 6) '$.expenseRate',
            tk1value VARCHAR(20) '$.expenseTK1',
            expenseProjectLocationId INT '$.projectLocationId'
        );

    ---------Seprating timecard data into header and day wise------------------  
    DROP TABLE IF EXISTS #timecardheader;
    SELECT DISTINCT
           id,
           headersourceTable,
           timecardHeaderId,
           startOfWeek,
           eorEmployeeId,
           batchId,
           projectId,
           CreatedUser,
           CreatedOn,
           timecardTrackingId,
           source,
           projectLocationID,
           rateUnit,
           occupationCode,
           jobtitle,
           negotiationRate,
           unionId,
           unionLocalId,
           isValidationFailed,
           timecardMsgs,
           guaranteeHours,
           guaranteeDays,
           clientId,
           hireLocationId,
           isPayPremiumOt,
           employeeTypeId,
           eorId
    INTO #timecardheader
    FROM #timecard_details;

    DROP TABLE IF EXISTS #timecardday;
    SELECT DISTINCT
           id,
           daysourceTable,
           timecardHeaderId,
           eorEmployeeId,
           projectId,
           CreatedUser,
           CreatedOn,
           timecardDayTrackingId,
           timecardDetailsGridDate,
           isValidationFailed,
           timecardDayMsgs,
           projectLocationID,
           timecardDetailsprojectLocationId,
           dayOccupationCode,
           dayJobTitle,
           unionId,
           timeIn,
           timeOut,
           meal1TimeOut,
           meal1TimeIn,
           meal2TimeOut,
           meal2TimeIn,
           tk1value,
           tk2value,
           tk3value,
           tk4value,
           tk5value,
           tk6value,
           tk7value,
           tk8value,
           tk9value,
           tk10value,
           workStatus,
           unionLocalId,
           unPaidTravelHoursFrom,
           unPaidTravelHoursTo,
           workZone,
           travelHours,
           isHalfDay,
           isWalkingMeal1
    INTO #timecardday
    FROM #timecard_details;

    --------------------------------------------VALIDATIONS BEGINS----------------------------------------------------------------------  
    ------------Project validation----------  

    UPDATE tc
    SET isValidationFailed = 1,
        timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid project details')
    FROM #timecardheader tc
    WHERE ISNULL(tc.projectId, 0) = 0;

    UPDATE tc
    SET isValidationFailed = 1,
        tc.headersourceTable = 'Timecard Header',
        timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid project details')
    FROM #timecardheader tc
    WHERE isValidationFailed = 0
          AND NOT EXISTS
    (
        SELECT 1
        FROM CapsPay.Cl_Project proj WITH (NOLOCK)
        WHERE proj.Project_Id = tc.projectId
              AND ISNULL(tc.projectId, 0) != 0
              AND proj.Is_Deleted = 0
    );

    DECLARE @contract_type_id INT =
            (
                SELECT TOP 1
                       proj.Contract_Type_Id
                FROM CapsPay.Cl_Project proj
                    JOIN #timecardheader tcg
                        ON proj.Project_Id = tcg.projectId
                WHERE proj.Is_Deleted = 0
                      AND isValidationFailed != 1
            );

    ------------Project location validation----------  
    IF EXISTS
    (
        SELECT 1
        FROM #timecardheader
        WHERE ISNULL(projectLocationID, 0) != 0
              AND isValidationFailed != 1
    )
    BEGIN
        DROP TABLE IF EXISTS #projectLocationvalidation;
        CREATE TABLE #projectLocationvalidation
        (
            id INT IDENTITY(1, 1),
            projectLocationID BIGINT
        );
        INSERT INTO #projectLocationvalidation
        (
            projectLocationID
        )
        SELECT DISTINCT
               timecardDetailsprojectLocationId
        FROM #timecardday
        WHERE ISNULL(timecardDetailsprojectLocationId, 0) != 0
        UNION
        SELECT DISTINCT
               projectLocationID
        FROM #timecardheader
        WHERE ISNULL(projectLocationID, 0) != 0;
        UPDATE tc
        SET isValidationFailed = 1,
            tc.headersourceTable = 'Timecard Header',
            timecardMsgs = CONCAT(timecardMsgs, ' | ', COALESCE(msg, 'Invalid project Location details'))
        FROM #timecardheader tc
            LEFT JOIN
            (
                SELECT cl.projectLocationID,
                       CASE
                           WHEN val.Project_Location_Id IS NULL THEN
                               'Invalid project Location details'
                           WHEN su.Is_Hide_On_External = 1 THEN
                               'project Location Hided on external portal'
                           WHEN val.Country != 'US' THEN
                               'NRA Employees with Foreign Location is not allowed'
                       END AS msg
                FROM #projectLocationvalidation cl
                    LEFT JOIN CapsPay.Cl_Project_Location val WITH (NOLOCK)
                        ON val.Project_Location_Id = cl.projectLocationID
                    LEFT JOIN CapsPay.Su_Location su
                        ON su.Location_Id = val.Location_Id
                WHERE val.Is_Deleted = 0
            ) AS messages
                ON tc.projectLocationID = messages.projectLocationID
        WHERE isValidationFailed != 1
              AND messages.msg IS NOT NULL;
        UPDATE tc
        SET isValidationFailed = 1,
            tc.headersourceTable = 'Timecard Header',
            timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid project Location details')
        FROM #timecardheader tc
        WHERE timecardMsgs NOT LIKE '%Invalid project Location details%'
              AND NOT EXISTS
        (
            SELECT 1
            FROM #timecardheader tc
                JOIN CapsPay.Cl_Project_Location projloc WITH (NOLOCK)
                    ON tc.projectId = projloc.Project_Id
                       AND projloc.Project_Location_Id = tc.projectLocationID
            WHERE projloc.Is_Deleted = 0
        );
    END;
    ELSE
    BEGIN
        UPDATE tc
        SET isValidationFailed = 1,
            tc.headersourceTable = 'Timecard Header',
            timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid project Location details')
        FROM #timecardheader tc
        WHERE timecardMsgs NOT LIKE '%Invalid project Location details%'
              AND ISNULL(tc.projectLocationID, 0) = 0;
    END;


    -------------occupation and job title validation-------------------------------  
    IF EXISTS
    (
        SELECT 1
        FROM #timecardheader
        WHERE isValidationFailed != 1
              AND
              (
                  ISNULL(jobtitle, '') != ''
                  OR ISNULL(occupationCode, '') != ''
                  OR ISNULL(projectLocationID, 0) != 0
              )
    )
    BEGIN
        UPDATE tc
        SET tc.clientId = cli.Client_Id
        FROM #timecardheader tc
            JOIN CapsPay.Cl_Project proj WITH (NOLOCK)
                ON tc.projectId = proj.Project_Id
            INNER JOIN CapsPay.Cl_Client cli WITH (NOLOCK)
                ON cli.Client_Id = proj.Client_Id
                   AND cli.Is_Deleted = 0
        WHERE proj.Is_Deleted = 0
              AND tc.clientId IS NULL;

        IF OBJECT_ID('tempdb..#unionvalidation') IS NOT NULL
            DROP TABLE #unionvalidation;

        SELECT DISTINCT
               schedocc.Description AS jobtitle,
               t2.Union_Id AS unionId,
               schedocc.Schedule_Occupation_Id AS scheduleOccupationId,
               tc.startOfWeek
        INTO #unionvalidation
        FROM #timecardheader tc
            INNER JOIN CapsPay.Cl_Project_Location projloc WITH (NOLOCK)
                ON tc.projectId = projloc.Project_Id
                   AND projloc.Project_Location_Id = tc.projectLocationID
            INNER JOIN CapsPay.Hg_Contract_Work_Location contworkloc WITH (NOLOCK)
                ON projloc.Location_Id = contworkloc.Location_Id
                   AND contworkloc.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Union_Contract t1 WITH (NOLOCK)
                ON contworkloc.Contract_Id = t1.Contract_Id
                   AND t1.Is_Deleted = 0
            INNER JOIN CapsPay.Ax_Union_Local t2 WITH (NOLOCK)
                ON t1.Union_Local_Id = t2.Union_Local_Id
                   AND t2.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Contract co WITH (NOLOCK)
                ON co.Contract_Id = t1.Contract_Id
                   AND co.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Schedule s WITH (NOLOCK)
                ON s.Union_Contract_Id = t1.Union_Contract_Id
                   AND s.Is_Deleted = 0
            JOIN CapsPay.Hg_Schedule_Occupation schedocc WITH (NOLOCK)
                ON schedocc.Schedule_Id = s.Schedule_Id
                   AND schedocc.Is_Deleted = 0
                   AND schedocc.Is_Active = 1
                   AND
                   (
                       tc.occupationCode = schedocc.Occ_Code
                       OR tc.jobtitle = schedocc.Description
                   )
            LEFT OUTER JOIN CapsPay.Cl_Client_Contract cc WITH (NOLOCK)
                ON cc.Contract_Id = t1.Contract_Id
                   AND cc.Is_Deleted = 0
                   AND cc.Client_Id = tc.clientId
            LEFT OUTER JOIN CapsPay.Cl_Project_Contract prc WITH (NOLOCK)
                ON prc.Contract_Id = t1.Contract_Id
                   AND prc.Is_Deleted = 0
                   AND prc.Project_Id = tc.projectId
            INNER JOIN CapsPay.Hg_Contract_Type cont_type WITH (NOLOCK)
                ON cont_type.Contract_Type_Id = co.Contract_Type_Id
        WHERE t1.Is_Deleted = 0
              AND projloc.Is_Deleted = 0
              AND
              (
                  cc.Contract_Id IS NOT NULL
                  OR prc.Contract_Id IS NOT NULL
              )
              AND (s.Timecard_Type_Id != 5);

        IF OBJECT_ID('tempdb..#timecardunion') IS NOT NULL
            DROP TABLE #timecardunion;

        SELECT tc.jobtitle,
               tc.unionId
        INTO #timecardunion
        FROM #timecardheader tc
        WHERE ISNULL(tc.jobtitle, '') != ''
              AND ISNULL(tc.unionId, '') != '';

        UPDATE tc
        SET isValidationFailed = 1,
            tc.headersourceTable = 'Timecard Header',
            timecardMsgs = CONCAT(
                                     timecardMsgs,
                                     ' | ',
                                     'No Active Contract Found, check the Work / Hire Location / Union Id / Job combination'
                                 )
        FROM #timecardheader tc
        WHERE timecardMsgs NOT LIKE '%Invalid project Location details%'
              AND NOT EXISTS
        (
            SELECT 1
            FROM #timecardunion tc
                JOIN #unionvalidation union_val
                    ON union_val.jobtitle = tc.jobtitle
                       AND union_val.unionId = tc.unionId
        );

        IF OBJECT_ID('tempdb..#Hourly_Scale_Rate') IS NOT NULL
            DROP TABLE #Hourly_Scale_Rate;

        SELECT TOP 1
               tcu.unionId,
               scale_Rate.Hourly_Scale_Rate,
               tc.startOfWeek
        INTO #Hourly_Scale_Rate
        FROM #unionvalidation tcu
            JOIN CapsPay.Hg_Scale_Rate scale_Rate WITH (NOLOCK)
                ON scale_Rate.Schedule_Occupation_Id = tcu.scheduleOccupationId
            JOIN #timecardheader tc
                ON tc.unionId = tcu.unionId
        WHERE tcu.startOfWeek >= scale_Rate.Effective_Date
              AND scale_Rate.Is_Deleted = 0
        ORDER BY scale_Rate.Effective_Date DESC;

        UPDATE tc
        SET isValidationFailed = 1,
            tc.headersourceTable = 'Timecard Header',
            timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid start Week for Scale Rate')
        FROM #timecardheader tc
        WHERE ISNULL(startOfWeek, '') != ''
              AND NOT EXISTS
        (
            SELECT 1
            FROM #unionvalidation tcu
                JOIN CapsPay.Hg_Scale_Rate scale_Rate WITH (NOLOCK)
                    ON scale_Rate.Schedule_Occupation_Id = tcu.scheduleOccupationId
            WHERE scale_Rate.Is_Deleted = 0
                  AND tcu.startOfWeek >= scale_Rate.Effective_Date
        );
    END;


    -------------occupation and job title validation for day-------------  

    DROP TABLE IF EXISTS #unionvalidationday;
    SELECT DISTINCT
           schedocc.Description AS jobtitle,
           t2.Union_Id AS unionId,
           schedocc.Schedule_Occupation_Id AS scheduleOccupationId,
           s.Schedule_Id AS scheduleId
    INTO #unionvalidationday
    FROM #timecardday tc
        JOIN CapsPay.Cl_Project_Location projloc
            ON tc.projectId = projloc.Project_Id
               AND projloc.Project_Location_Id = tc.timecardDetailsprojectLocationId
        JOIN CapsPay.Hg_Contract_Work_Location contworkloc
            ON projloc.Location_Id = contworkloc.Location_Id
               AND contworkloc.Is_Deleted = 0
        JOIN CapsPay.Hg_Union_Contract t1
            ON contworkloc.Contract_Id = t1.Contract_Id
               AND t1.Is_Deleted = 0
        JOIN CapsPay.Ax_Union_Local t2
            ON t1.Union_Local_Id = t2.Union_Local_Id
               AND t2.Is_Deleted = 0
        JOIN CapsPay.Hg_Contract co
            ON co.Contract_Id = t1.Contract_Id
               AND co.Is_Deleted = 0
        JOIN CapsPay.Hg_Schedule s
            ON s.Union_Contract_Id = t1.Union_Contract_Id
               AND s.Is_Deleted = 0
        JOIN CapsPay.Hg_Schedule_Occupation schedocc
            ON schedocc.Schedule_Id = s.Schedule_Id
               AND schedocc.Is_Deleted = 0
               AND schedocc.Is_Active = 1
               AND
               (
                   tc.dayOccupationCode = schedocc.Occ_Code
                   OR tc.dayJobTitle = schedocc.Description
               )
        LEFT JOIN CapsPay.Cl_Client_Contract cc
            ON cc.Contract_Id = t1.Contract_Id
               AND cc.Is_Deleted = 0
        LEFT JOIN CapsPay.Cl_Project_Contract prc
            ON prc.Contract_Id = t1.Contract_Id
               AND prc.Is_Deleted = 0
               AND prc.Project_Id = tc.projectId
        JOIN CapsPay.Hg_Contract_Type cont_type
            ON cont_type.Contract_Type_Id = co.Contract_Type_Id
    WHERE t1.Is_Deleted = 0
          AND projloc.Is_Deleted = 0
          AND
          (
              cc.Contract_Id IS NOT NULL
              OR prc.Contract_Id IS NOT NULL
          )
          AND (s.Timecard_Type_Id != 5);

    -- Check for invalid job titles or union IDs and update accordingly
    IF EXISTS
    (
        SELECT dayOccupationCode
        FROM #timecardday
        WHERE ISNULL(dayOccupationCode, '') != ''
        UNION ALL
        SELECT dayJobTitle
        FROM #timecardday
        WHERE ISNULL(dayJobTitle, '') != ''
    )
    BEGIN
        -- Create #timecardunionday table for invalid job titles and union IDs
        DROP TABLE IF EXISTS #timecardunionday;
        SELECT tc.dayJobTitle,
               tc.unionId
        INTO #timecardunionday
        FROM #timecardday tc
        WHERE ISNULL(tc.dayJobTitle, '') != ''
              AND ISNULL(tc.unionId, '') != '';

        -- Update #timecardday records with validation failure message
        UPDATE tc
        SET isValidationFailed = 1,
            daysourceTable = 'Timecard day',
            timecardDayMsgs = CONCAT(
                                        timecardDayMsgs,
                                        ' | ',
                                        'No Active Contract Found, check the Work / Hire Location / Union Id / Job combination'
                                    )
        FROM #timecardday tc
        WHERE timecardDayMsgs NOT LIKE '%Invalid project Location details%'
              AND NOT EXISTS
        (
            SELECT 1
            FROM #timecardunionday tcu
                JOIN #unionvalidationday union_val
                    ON union_val.jobtitle = tcu.dayJobTitle
                       AND union_val.unionId = tcu.unionId
        );
    END;




    -----------updating timecard header--------------------------------------------------------------------------------------------------------  

    UPDATE tc
    SET isValidationFailed = 1,
        timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Provided batch is not in same project')
    FROM #timecardheader tc
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM #timecard_details tc
            JOIN CapsPay.Pa_Batch pb
                ON pb.Batch_Id = tc.batchId
                   AND pb.Project_Id = tc.projectId
        WHERE pb.Is_Deleted = 0
    );

    UPDATE tc
    SET isValidationFailed = 1,
        tc.headersourceTable = 'Timecard Header',
        timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid Hire Location')
    FROM #timecardheader tc
    WHERE tc.hireLocationId <= 0;

    UPDATE tc
    SET isValidationFailed = 1,
        tc.headersourceTable = 'Timecard Header',
        timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid Batch id')
    FROM #timecardheader tc
    WHERE ISNULL(tc.batchId, 0) <= 0;


    UPDATE tc
    SET isValidationFailed = 1,
        tc.headersourceTable = 'Timecard Header',
        timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid start Week')
    FROM #timecardheader tc
    WHERE ISNULL(tc.startOfWeek, '') = '';

    DROP TABLE IF EXISTS #TimeCardSow;
    CREATE TABLE #TimeCardSow
    (
        Time_Card_Sow VARCHAR(10) NULL,
        clientId INT
    );
    INSERT INTO #TimeCardSow
    (
        Time_Card_Sow,
        clientId
    )
    SELECT DISTINCT
           CASE
               WHEN cl.Time_Card_Sow = 'SUNONLY' THEN
                   'Sunday'
               WHEN cl.Time_Card_Sow = 'MONONLY' THEN
                   'Monday'
           END AS Time_Card_Sow,
           cl.Client_Id
    FROM CapsPay.Cl_Client cl
        JOIN #timecardheader tc
            ON cl.Client_Id = tc.clientId
    WHERE cl.Is_Deleted = 0
          AND cl.Time_Card_Sow IN ( 'SUNONLY', 'MONONLY' );

    IF EXISTS (SELECT 1 FROM #TimeCardSow)
    BEGIN
        UPDATE tc
        SET isValidationFailed = 1,
            tc.headersourceTable = 'Timecard Header',
            timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Start of week entered does not fall in client SOW')
        FROM #timecardheader tc
        WHERE ISNULL(tc.startOfWeek, '') != ''
              AND NOT EXISTS
        (
            SELECT 1
            FROM #timecardheader tc
                JOIN #TimeCardSow sow
                    ON sow.clientId = tc.clientId
                       AND sow.Time_Card_Sow = DATENAME(dw, tc.startOfWeek)
        );
    END;


    UPDATE tc
    SET isValidationFailed = 1,
        tc.headersourceTable = 'Timecard Header',
        timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Start of week is greater then grid date')
    FROM #timecardheader tc
    WHERE startOfWeek >
    (
        SELECT MIN(timecardDetailsGridDate)FROM #timecardday
    );

    UPDATE tc
    SET isValidationFailed = 1,
        tc.headersourceTable = 'Timecard Header',
        timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid timecard Tracking key details')
    FROM #timecardheader tc
    WHERE ISNULL(tc.timecardTrackingId, '') = '';
    UPDATE tc
    SET isValidationFailed = 1,
        tc.headersourceTable = 'Timecard Header',
        timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid Rate Unit details')
    FROM #timecardheader tc
    WHERE (
              ISNULL(tc.rateUnit, '') = ''
              OR tc.rateUnit NOT IN ( 'H', 'D', 'W', 'BW', 'SM', 'M', 'Q', 'SA', 'A' )
          );


    UPDATE tc
    SET isValidationFailed = 1,
        tc.headersourceTable = 'Timecard Header',
        timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid employee Id')
    FROM #timecardheader tc
    WHERE ISNULL(tc.eorEmployeeId, 0) = 0;

    UPDATE tc
    SET isValidationFailed = 1,
        tc.headersourceTable = 'Timecard Header',
        timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid occupation details')
    FROM #timecardheader tc
    WHERE ISNULL(tc.occupationCode, '') = ''
          AND ISNULL(tc.jobtitle, '') = '';


    UPDATE tc
    SET isValidationFailed = 1,
        tc.headersourceTable = 'Timecard Header',
        tc.timecardMsgs = CONCAT(tc.timecardMsgs, ' | ', 'Invalid negotiation Rate')
    FROM #timecardheader tc
    WHERE (
              ISNULL(tc.negotiationRate, 0) <= 0
              OR LEN(tc.negotiationRate) > 14
              OR tc.negotiationRate > 999999999
          );

    UPDATE tc
    SET isValidationFailed = 1,
        tc.headersourceTable = 'Timecard Header',
        tc.timecardMsgs = CONCAT(tc.timecardMsgs, ' | ', 'Invalid guarantee Hours')
    FROM #timecardheader tc
    WHERE (
              LEN(tc.guaranteeHours) > 7
              OR ISNULL(tc.guaranteeHours, 0) >= 100
          );

    UPDATE tc
    SET isValidationFailed = 1,
        tc.headersourceTable = 'Timecard Header',
        tc.timecardMsgs = CONCAT(
                                    tc.timecardMsgs,
                                    ' | ',
                                    'Guaranteed Hours less than 24 are invalid for a week rate unit'
                                )
    FROM #timecardheader tc
    WHERE (
              tc.rateUnit = 'W'
              AND ISNULL(tc.guaranteeHours, 0) < 24
          );

    UPDATE tc
    SET isValidationFailed = 1,
        tc.headersourceTable = 'Timecard Header',
        tc.timecardMsgs = CONCAT(
                                    tc.timecardMsgs,
                                    ' | ',
                                    'Guaranteed Hours of 24 or less must be specified for a Day Rate Unit'
                                )
    FROM #timecardheader tc
    WHERE (
              tc.rateUnit = 'D'
              AND
              (
                  ISNULL(tc.guaranteeHours, 0) <= 0
                  OR ISNULL(tc.guaranteeHours, 0) > 24
              )
          );



    UPDATE tc
    SET isValidationFailed = 1,
        tc.headersourceTable = 'Timecard Header',
        tc.timecardMsgs = CONCAT(tc.timecardMsgs, ' | ', 'Guaranteed Days must be entered for a Week Rate Unit')
    FROM #timecardheader tc
    WHERE (
              tc.rateUnit = 'W'
              AND ISNULL(tc.guaranteeDays, 0) < 1
          );

    UPDATE tc
    SET isValidationFailed = 1,
        tc.headersourceTable = 'Timecard Header',
        tc.timecardMsgs = CONCAT(tc.timecardMsgs, ' | ', 'Guaranteed Days cannot be more than 7 for a Week Rate Unit')
    FROM #timecardheader tc
    WHERE (
              tc.rateUnit = 'W'
              AND ISNULL(tc.guaranteeDays, 0) > 7
          );



    UPDATE tc
    SET isValidationFailed = 1,
        tc.headersourceTable = 'Timecard Header',
        tc.timecardMsgs = CONCAT(timecardMsgs, ' | ', 'Invalid Union details')
    FROM #timecardheader tc
    WHERE ISNULL(tc.unionLocalId, 0) = 0
          AND ISNULL(unionId, '') = '';

    UPDATE tc
    SET isValidationFailed = 1,
        tc.headersourceTable = 'Timecard Header',
        tc.timecardMsgs = CONCAT(
                                    timecardMsgs,
                                    ' | ',
                                    'You can only specify ''Pay Premium OT'' when Guaranteed Hours are 10 or 12. Either uncheck ''Pay Premium OT'' or change the ''Guar Hours'''
                                )
    FROM #timecardheader tc
    WHERE tc.isPayPremiumOt = 1
          AND tc.rateUnit != 'W'
          AND ISNULL(@contract_type_id, 0) = 2
          AND
          (
              tc.guaranteeHours != 10
              AND tc.guaranteeHours != 12
          );

    ------------------------ updating timecard day  -------------------------------------------------------------------------------------------------------  

    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Invalid DayTracking details')
    FROM #timecardday tc
    WHERE ISNULL(tc.timecardDayTrackingId, '') = '';


    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Invalid Grid Date')
    FROM #timecardday tc
    WHERE ISNULL(tc.timecardDetailsGridDate, '') = '';

    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Invalid IN/OUT TIMES')
    FROM #timecardday tc
    WHERE ISNULL(tc.timeIn, 0) != 0
          AND (tc.timeOut < tc.timeIn);

    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Invalid TIMEIN')
    FROM #timecardday tc
    WHERE ISNULL(tc.timeIn, 0) != 0
          AND tc.timeIn > 24;


    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Invalid TIMEOUT')
    FROM #timecardday tc
    WHERE ISNULL(tc.timeOut, 0) != 0
          AND tc.timeOut > 99;

    --------------------------------MEAL VALIDATION-----------------------------------------  



    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Invalid Meal 1 Out/In times')
    FROM #timecardday tc
    WHERE timecardDayMsgs NOT LIKE '%MEAL1OUT/MEAL1IN%'
          AND
          (
              meal1TimeOut > 0
              AND ISNULL(meal1TimeIn, 0) = 0
          )
          OR
          (
              ISNULL(meal1TimeOut, 0) = 0
              AND meal1TimeIn > 0
          )
          OR (meal1TimeOut > meal1TimeIn);


    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Invalid MEAL1OUT/MEAL1IN TIMES ')
    FROM #timecardday tc
    WHERE timecardDayMsgs NOT LIKE '%MEAL1OUT/MEAL1IN%'
          AND ISNULL(tc.meal1TimeIn, 0) != 0
          AND ISNULL(tc.meal1TimeOut, 0) != 0
          AND
          (
              tc.meal1TimeIn > 99
              OR tc.meal1TimeOut > 99
          );


    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Invalid OUT TIME ')
    FROM #timecardday tc
    WHERE (
              meal2TimeOut > 0
              AND ISNULL(timeOut, 0) = 0
          )
          OR meal1TimeOut > timeOut
          OR meal2TimeIn > timeOut
          OR meal1TimeIn > timeOut;



    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Meal 1 must be entered for Walking Meals')
    FROM #timecardday tc
    WHERE isWalkingMeal1 = 1
          AND (ISNULL(meal1TimeIn, 0) = 0);

    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Meal 2 must not be entered for Walking Meals')
    FROM #timecardday tc
    WHERE isWalkingMeal1 = 1
          AND ISNULL(meal2TimeIn, 0) > 0;

    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Meal timings are greater then out Times')
    FROM #timecardday tc
    WHERE (
              (meal1TimeIn > timeOut)
              OR (meal2TimeIn > timeOut)
          )
          AND ISNULL(meal1TimeIn, 0) != 0
          AND ISNULL(meal2TimeIn, 0) != 0
          AND ISNULL(timeOut, 0) != 0;



    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Invalid Meal 2 Out/In times')
    FROM #timecardday tc
    WHERE (
              ISNULL(meal2TimeOut, 0) > 0
              AND ISNULL(meal2TimeIn, 0) = 0
          )
          OR
          (
              ISNULL(meal2TimeOut, 0) = 0
              AND ISNULL(meal2TimeIn, 0) > 0
          )
          OR (meal2TimeOut > meal2TimeIn)
          OR
          (
              meal2TimeOut < timeIn
              AND ISNULL(meal2TimeOut, 0) != 0
          );


    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Meals are out of order on day')
    FROM #timecardday tc
    WHERE (
              timeIn > meal1TimeOut
              AND meal1TimeOut > 0
          )
          OR
          (
              meal1TimeOut > meal2TimeOut
              AND meal2TimeOut > 0
          );

    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'You must not enter times when a Half Day is specified')
    FROM #timecardday tc
    WHERE isHalfDay = 1
          AND
          (
              ISNULL(timeIn, 0) != 0
              OR ISNULL(timeOut, 0) != 0
              OR ISNULL(tc.travelHours, 0) != 0
              OR ISNULL(meal1TimeIn, 0) != 0
              OR ISNULL(meal1TimeOut, 0) != 0
              OR ISNULL(meal2TimeIn, 0) != 0
              OR ISNULL(meal2TimeOut, 0) != 0
              OR ISNULL(unPaidTravelHoursTo, 0) != 0
              OR ISNULL(unPaidTravelHoursFrom, 0) != 0
          );

    ----------------------------------------------------work status validation--------------------------------------------------------------------  

    IF EXISTS (SELECT 1 FROM #timecardday WHERE ISNULL(workStatus, '') != '')
    BEGIN
        DROP TABLE IF EXISTS #checkworkStatus;
        CREATE TABLE #checkworkStatus
        (
            WorkStatus VARCHAR(20) NULL,
            Statuscode VARCHAR(20) NULL
        );

        INSERT INTO #checkworkStatus
        SELECT DISTINCT
               su.Work_Status_Desc,
               su.Work_Status AS WorkStatus
        FROM CapsPay.Su_Work_Status su WITH (NOLOCK)
            JOIN #timecardday d
                ON d.unionLocalId = su.Union_Local_Id
        WHERE su.Is_Deleted = 0
        UNION ALL
        SELECT DISTINCT
               su.Work_Status_Desc,
               su.Work_Status AS WorkStatus
        FROM CapsPay.Su_Work_Status su WITH (NOLOCK)
        WHERE su.Is_Deleted = 0
              AND su.Contract_Type_Id = @contract_type_id;


        UPDATE tc
        SET isValidationFailed = 1,
            tc.daysourceTable = 'Timecard Day',
            timecardDayMsgs = CONCAT(
                                        timecardDayMsgs,
                                        ' | ',
                                        'Half day permitted on travel, Idle and Cancelled days only'
                                    )
        FROM #timecardday tc
        WHERE isHalfDay = 1
              AND NOT EXISTS
        (
            SELECT 1
            FROM #checkworkStatus ws
            WHERE ws.WorkStatus = tc.workStatus
                  AND ws.Statuscode IN ( 'IDLE', 'TRVD', 'CANC' )
        );

        UPDATE tc
        SET isValidationFailed = 1,
            tc.daysourceTable = 'Timecard Day',
            timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'You can only enter Set to Hotel Time on worked days')
        FROM #timecardday tc
            JOIN #checkworkStatus ws
                ON ws.WorkStatus = tc.workStatus
        WHERE (
                  ISNULL(unPaidTravelHoursFrom, 0) != 0
                  OR ISNULL(unPaidTravelHoursTo, 0) != 0
              )
              AND ISNULL(tc.timeIn, 0) = 0
              AND ISNULL(tc.timeOut, 0) = 0
              AND ISNULL(tc.meal1TimeIn, 0) = 0
              AND ISNULL(tc.meal1TimeOut, 0) = 0
              AND ISNULL(tc.meal2TimeIn, 0) = 0
              AND ISNULL(tc.meal2TimeOut, 0) = 0
              AND ISNULL(tc.travelHours, 0) = 0
              AND ws.Statuscode != 'work';

        UPDATE tc
        SET isValidationFailed = 1,
            tc.daysourceTable = 'Timecard Day',
            timecardDayMsgs = CONCAT(
                                        timecardDayMsgs,
                                        ' | ',
                                        'Guaranteed Hours of 24 or less must be specified for a Half Day Work'
                                    )
        FROM #timecardday tc
            JOIN #timecardheader th
                ON th.eorEmployeeId = tc.eorEmployeeId
            JOIN #checkworkStatus ws
                ON ws.WorkStatus = tc.workStatus
        WHERE isHalfDay = 1
              AND
              (
                  guaranteeHours = 0
                  OR guaranteeHours > 24
              )
              AND ws.Statuscode != 'work';

        UPDATE tc
        SET isValidationFailed = 1,
            tc.daysourceTable = 'Timecard Day',
            timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Please Enter valid times')
        FROM #timecardday tc
            JOIN #checkworkStatus ws
                ON ws.WorkStatus = tc.workStatus
            JOIN #unionvalidationday union_val
                ON union_val.unionId = tc.unionId
            JOIN CapsPay.Hg_Schedule sch_occ
                ON union_val.scheduleId = sch_occ.Schedule_Id
                   AND sch_occ.Is_Deleted = 0
        WHERE ws.Statuscode = 'work'
              AND ISNULL(sch_occ.Is_On_Call_Ind, 0) != 1
              AND ISNULL(sch_occ.Is_Exempt_Ind, 0) != 1
              AND
              (
                  ISNULL(tc.timeIn, 0) = 0
                  OR ISNULL(tc.timeOut, 0) = 0
              )
              AND ws.Statuscode != 'CANC'
              AND ws.Statuscode != 'HOL'
              AND ws.Statuscode != 'HOLNOPAY'
              AND ws.Statuscode != 'TRVD';



        UPDATE tc
        SET isValidationFailed = 1,
            tc.daysourceTable = 'Timecard Day',
            timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Invalid workstatus')
        FROM #timecardday tc
        WHERE NOT EXISTS
        (
            SELECT 1 FROM #checkworkStatus ws WHERE ws.WorkStatus = tc.workStatus
        );

        UPDATE tc
        SET isValidationFailed = 1,
            tc.daysourceTable = 'Timecard Day',
            timecardDayMsgs = CONCAT(
                                        timecardDayMsgs,
                                        ' | ',
                                        'You can only use work status',
                                        ' ',
                                        tc.workStatus,
                                        ' ',
                                        'on Holidays'
                                    )
        FROM #timecardday tc
        WHERE timecardDayMsgs NOT LIKE '%Invalid workstatus%'
              AND
              (
                  tc.workStatus LIKE '%HOL%'
                  OR workStatus = 'HNW'
              )
              AND NOT EXISTS
        (
            SELECT DISTINCT
                   hd.Holiday_Date
            FROM CapsPay.Ax_Union_Holiday uh
                INNER JOIN CapsPay.Ax_Union_Local ul
                    ON uh.Union_Local_Id = ul.Union_Local_Id
                       AND ul.Is_Deleted = 0
                INNER JOIN #timecardday td
                    ON (
                           td.unionId = ul.Union_Id
                           OR td.unionLocalId = ul.Union_Local_Id
                       )
                INNER JOIN CapsPay.Su_Holiday_Date hd
                    ON hd.Holiday_Def_Id = uh.Holiday_Def_Id
                       AND hd.Is_Deleted = 0
                       AND hd.Holiday_Date = td.timecardDetailsGridDate
            WHERE uh.Is_Deleted = 0
        );

        UPDATE tc
        SET isValidationFailed = 1,
            tc.daysourceTable = 'Timecard Day',
            timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'YOU MUST NOT ENTER ANY TIMES ON TRAVEL DAYS')
        FROM #timecardday tc
        WHERE (
                  tc.workStatus = 'TRVD'
                  OR tc.workStatus LIKE '%travel%'
              )
              AND
              (
                  ISNULL(tc.timeIn, 0) != 0
                  OR ISNULL(tc.timeOut, 0) != 0
                  OR ISNULL(tc.meal1TimeIn, 0) != 0
                  OR ISNULL(tc.meal1TimeOut, 0) != 0
              );
    END;
    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(
                                    timecardDayMsgs,
                                    ' | ',
                                    'You must not enter any times on ',
                                    ' ',
                                    tc.workStatus,
                                    ' ',
                                    'days '
                                )
    FROM #timecardday tc
    WHERE tc.workStatus LIKE '%canc%'
          AND
          (
              ISNULL(tc.timeIn, 0) != 0
              OR ISNULL(tc.timeOut, 0) != 0
              OR ISNULL(tc.meal1TimeIn, 0) != 0
              OR ISNULL(tc.meal1TimeOut, 0) != 0
              OR ISNULL(tc.meal2TimeIn, 0) != 0
              OR ISNULL(tc.meal2TimeOut, 0) != 0
              OR ISNULL(tc.travelHours, 0) != 0
          );

    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(
                                    timecardDayMsgs,
                                    ' | ',
                                    'You must not enter Meals, etc.',
                                    ' ',
                                    tc.workStatus,
                                    ' ',
                                    'days '
                                )
    FROM #timecardday tc
    WHERE tc.workStatus != '7TH AFTER IDLE'
          AND
          (
              tc.workStatus LIKE '%IDLE%'
              OR tc.workStatus LIKE '%Hol%'
              OR workStatus = 'HNW'
          )
          AND
          (
              ISNULL(tc.meal1TimeIn, 0) != 0
              OR ISNULL(tc.meal1TimeOut, 0) != 0
              OR ISNULL(tc.meal2TimeIn, 0) != 0
              OR ISNULL(tc.meal2TimeOut, 0) != 0
              OR ISNULL(tc.travelHours, 0) != 0
          );

    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'WORK ZONE MUST EQUAL DISTANT TO USE UNPAID TRAVEL FIELDS')
    FROM #timecardday tc
    WHERE (
              ISNULL(unPaidTravelHoursFrom, 0) != 0
              OR ISNULL(unPaidTravelHoursTo, 0) != 0
          )
          AND workZone != 'DISTANT';

    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Distant Rate required, update Project Employee and refresh')
    FROM #timecardday tc
        JOIN #timecardheader th
            ON th.eorEmployeeId = tc.eorEmployeeId
    WHERE ISNULL(tc.workStatus, '') != ''
          AND th.rateUnit != 'W'
          AND tc.workZone = 'DISTANT'
          AND th.negotiationRate = 0
          AND ISNULL(@contract_type_id, 0) != 2;

    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Distant Hours required, update Project Employee and refresh')
    FROM #timecardday tc
        JOIN #timecardheader th
            ON th.eorEmployeeId = tc.eorEmployeeId
    WHERE ISNULL(th.guaranteeHours, 0) = 0
          AND ISNULL(tc.workStatus, '') != ''
          AND th.rateUnit != 'W'
          AND th.rateUnit = 'D'
          AND tc.workZone = 'DISTANT'
          AND ISNULL(@contract_type_id, 0) != 2;

    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Distant days required, update Project Employee and refresh')
    FROM #timecardday tc
        JOIN #timecardheader th
            ON th.eorEmployeeId = tc.eorEmployeeId
        JOIN #unionvalidationday u
            ON u.unionId = th.unionId
        JOIN CapsPay.Em_Occupation o
            ON o.Schedule_Occupation_Id = u.scheduleOccupationId
    WHERE ISNULL(th.guaranteeDays, 0) = 0
          AND ISNULL(tc.workStatus, '') != ''
          AND th.rateUnit = 'W'
          AND tc.workZone = 'DISTANT'
          AND ISNULL(@contract_type_id, 0) != 2;



    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(
                                    timecardDayMsgs,
                                    ' | ',
                                    'You cannot enter Drive Time on the same work date as Unpaid Travel. Please remove one '
                                )
    FROM #timecardday tc
    WHERE (
              ISNULL(unPaidTravelHoursFrom, 0) != 0
              OR ISNULL(unPaidTravelHoursTo, 0) != 0
          )
          AND ISNULL(travelHours, 0) != 0;


    ------------------------------------------ Tracking key validation----------------------  

    DROP TABLE IF EXISTS #tracking_keys;
    CREATE TABLE #tracking_keys
    (
        tk1value BIT NOT NULL
            DEFAULT ((0)),
        tk2value BIT NOT NULL
            DEFAULT ((0)),
        tk3value BIT NOT NULL
            DEFAULT ((0)),
        tk4value BIT NOT NULL
            DEFAULT ((0)),
        tk5value BIT NOT NULL
            DEFAULT ((0)),
        tk6value BIT NOT NULL
            DEFAULT ((0)),
        tk7value BIT NOT NULL
            DEFAULT ((0)),
        tk8value BIT NOT NULL
            DEFAULT ((0)),
        tk9value BIT NOT NULL
            DEFAULT ((0)),
        tk10value BIT NOT NULL
            DEFAULT ((0)),
        tk1Name VARCHAR(15),
        tk2Name VARCHAR(15),
        tk3Name VARCHAR(15),
        tk4Name VARCHAR(15),
        tk5Name VARCHAR(15),
        tk6Name VARCHAR(15),
        tk7Name VARCHAR(15),
        tk8Name VARCHAR(15),
        tk9Name VARCHAR(15),
        tk10Name VARCHAR(15),
        projectId INT,
        tk1allow BIT NOT NULL
            DEFAULT ((0)),
        tk2allow BIT NOT NULL
            DEFAULT ((0)),
        tk3allow BIT NOT NULL
            DEFAULT ((0)),
        tk4allow BIT NOT NULL
            DEFAULT ((0)),
        tk5allow BIT NOT NULL
            DEFAULT ((0)),
        tk6allow BIT NOT NULL
            DEFAULT ((0)),
        tk7allow BIT NOT NULL
            DEFAULT ((0)),
        tk8allow BIT NOT NULL
            DEFAULT ((0)),
        tk9allow BIT NOT NULL
            DEFAULT ((0)),
        tk10allow BIT NOT NULL
            DEFAULT ((0))
    );

    INSERT INTO #tracking_keys
    (
        tk1value,
        tk2value,
        tk3value,
        tk4value,
        tk5value,
        tk6value,
        tk7value,
        tk8value,
        tk9value,
        tk10value,
        tk1Name,
        tk2Name,
        tk3Name,
        tk4Name,
        tk5Name,
        tk6Name,
        tk7Name,
        tk8Name,
        tk9Name,
        tk10Name,
        projectId,
        tk1allow,
        tk2allow,
        tk3allow,
        tk4allow,
        tk5allow,
        tk6allow,
        tk7allow,
        tk8allow,
        tk9allow,
        tk10allow
    )
    SELECT DISTINCT
           tks.Is_Tk1_Req AS tk1value,
           tks.Is_Tk2_Req AS tk2value,
           tks.Is_Tk3_Req AS tk3value,
           tks.Is_Tk4_Req AS tk4value,
           tks.Is_Tk5_Req AS tk5value,
           tks.Is_Tk6_Req AS tk6value,
           tks.Is_Tk7_Req AS tk7value,
           tks.Is_Tk8_Req AS tk8value,
           tks.Is_Tk9_Req AS tk9value,
           tks.Is_Tk10_Req AS tk10value,
           tks.Tk1_Name,
           tks.Tk2_Name,
           tks.Tk3_Name,
           tks.Tk4_Name,
           tks.Tk5_Name,
           tks.Tk6_Name,
           tks.Tk7_Name,
           tks.Tk8_Name,
           tks.Tk9_Name,
           tks.Tk10_Name,
           proj.Project_Id,
           tks.Is_Tk1_Allow,
           tks.Is_Tk2_Allow,
           tks.Is_Tk3_Allow,
           tks.Is_Tk4_Allow,
           tks.Is_Tk5_Allow,
           tks.Is_Tk6_Allow,
           tks.Is_Tk7_Allow,
           tks.Is_Tk8_Allow,
           tks.Is_Tk9_Allow,
           tks.Is_Tk10_Allow
    FROM #timecardday tcd
        JOIN #timecardheader tch
            ON tch.projectId = tcd.projectId
        INNER JOIN CapsPay.Cl_Project proj WITH (NOLOCK)
            ON proj.Project_Id = tch.projectId
               AND proj.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Client cl WITH (NOLOCK)
            ON cl.Client_Id = proj.Client_Id
               AND cl.Is_Deleted = 0
        LEFT JOIN CapsPay.Su_Tracking_Key_Set tks WITH (NOLOCK)
            ON tks.Tracking_Key_Set_Id = COALESCE(proj.Tracking_Key_Set_Id, cl.Tracking_Key_Set_Id)
               AND tks.Is_Deleted = 0;

    ------------------------------------------ Tracking key is required----------------------  

    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', 'Tracking key maximum length exceeds')
    FROM #timecardday tc
    WHERE (
              LEN(tk1value) > 20
              OR LEN(tk2value) > 20
              OR LEN(tk3value) > 20
              OR LEN(tk4value) > 20
              OR LEN(tk5value) > 20
              OR LEN(tk6value) > 20
              OR LEN(tk7value) > 20
              OR LEN(tk8value) > 20
              OR LEN(tk9value) > 20
              OR LEN(tk10value) > 20
          );

    IF OBJECT_ID('tempdb..#checkworkStatus') IS NOT NULL
    BEGIN
        UPDATE tc
        SET isValidationFailed = 1,
            tc.daysourceTable = 'Timecard Day',
            timecardDayMsgs = CONCAT(
                                        timecardDayMsgs,
                                        ' | ',
                                        'Enter',
                                        ' ',
                                        tk.tk1Name,
                                        ' ',
                                        'value or remove work status'
                                    )
        FROM #timecardday tc
            INNER JOIN #tracking_keys tk
                ON tc.projectId = tk.projectId
            JOIN #checkworkStatus ws
                ON ws.WorkStatus = tc.workStatus
        WHERE ISNULL(tc.timeOut, 0) = 0
              AND ws.Statuscode NOT IN ( 'HOL', 'HOLNOPAY', 'HOLPAY' )
              AND tk.tk1allow = 1
              AND tk.tk1value = 1
              AND (ISNULL(tc.tk1value, '') = '')
              AND ws.Statuscode = 'WORK'
              AND tc.workZone != 'SHOOT';
    END;


    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', tk.tk2Name, ' ', 'must be numeric')
    FROM #timecardday tc
        INNER JOIN #tracking_keys tk
            ON tc.projectId = tk.projectId
    WHERE ISNULL(tc.tk2value, '') != ''
          AND ISNUMERIC(tc.tk2value) = 0;

    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', tk.tk3Name, ' ', 'must be numeric')
    FROM #timecardday tc
        INNER JOIN #tracking_keys tk
            ON tc.projectId = tk.projectId
    WHERE ISNULL(tc.tk3value, '') != ''
          AND ISNUMERIC(tc.tk3value) = 0;


    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', tk.tk4Name, ' ', 'must be numeric')
    FROM #timecardday tc
        INNER JOIN #tracking_keys tk
            ON tc.projectId = tk.projectId
    WHERE ISNULL(tc.tk4value, '') != ''
          AND ISNUMERIC(tc.tk4value) = 0;


    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', tk.tk5Name, ' ', 'must be numeric')
    FROM #timecardday tc
        INNER JOIN #tracking_keys tk
            ON tc.projectId = tk.projectId
    WHERE ISNULL(tc.tk5value, '') != ''
          AND ISNUMERIC(tc.tk5value) = 0;


    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', tk.tk6Name, ' ', 'must be numeric')
    FROM #timecardday tc
        INNER JOIN #tracking_keys tk
            ON tc.projectId = tk.projectId
    WHERE ISNULL(tc.tk6value, '') != ''
          AND ISNUMERIC(tc.tk6value) = 0;

    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', tk.tk7Name, ' ', 'must be numeric')
    FROM #timecardday tc
        INNER JOIN #tracking_keys tk
            ON tc.projectId = tk.projectId
    WHERE ISNULL(tc.tk7value, '') != ''
          AND ISNUMERIC(tc.tk7value) = 0;

    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', tk.tk8Name, ' ', 'must be numeric')
    FROM #timecardday tc
        INNER JOIN #tracking_keys tk
            ON tc.projectId = tk.projectId
    WHERE ISNULL(tc.tk8value, '') != ''
          AND ISNUMERIC(tc.tk8value) = 0;

    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', tk.tk9Name, ' ', 'must be numeric')
    FROM #timecardday tc
        INNER JOIN #tracking_keys tk
            ON tc.projectId = tk.projectId
    WHERE ISNULL(tc.tk9value, '') != ''
          AND ISNUMERIC(tc.tk9value) = 0;

    UPDATE tc
    SET isValidationFailed = 1,
        tc.daysourceTable = 'Timecard Day',
        timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', tk.tk10Name, ' ', 'must be numeric')
    FROM #timecardday tc
        INNER JOIN #tracking_keys tk
            ON tc.projectId = tk.projectId
    WHERE ISNULL(tc.tk10value, '') != ''
          AND ISNUMERIC(tc.tk10value) = 0;

    IF NOT EXISTS
    (
        SELECT 1
        FROM #timecardday
        WHERE timecardDayMsgs LIKE '%must be numeric%'
    )
    BEGIN
        UPDATE tc
        SET isValidationFailed = 1,
            tc.daysourceTable = 'Timecard Day',
            timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', tk.tk1Name, ' ', 'is required')
        FROM #timecardday tc
            INNER JOIN #tracking_keys tk
                ON tc.projectId = tk.projectId
        WHERE ISNULL(tc.tk1value, '') = ''
              AND tk.tk1value = 1;

        UPDATE tc
        SET isValidationFailed = 1,
            tc.daysourceTable = 'Timecard Day',
            timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', tk.tk2Name, ' ', 'is required')
        FROM #timecardday tc
            INNER JOIN #tracking_keys tk
                ON tc.projectId = tk.projectId
        WHERE ISNULL(tc.tk2value, 0) = 0
              AND tk.tk2value = 1;

        UPDATE tc
        SET isValidationFailed = 1,
            tc.daysourceTable = 'Timecard Day',
            timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', tk.tk3Name, ' ', 'is required')
        FROM #timecardday tc
            INNER JOIN #tracking_keys tk
                ON tc.projectId = tk.projectId
        WHERE ISNULL(tc.tk3value, 0) = 0
              AND tk.tk3value = 1;

        UPDATE tc
        SET isValidationFailed = 1,
            tc.daysourceTable = 'Timecard Day',
            timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', tk.tk4Name, ' ', 'is required')
        FROM #timecardday tc
            INNER JOIN #tracking_keys tk
                ON tc.projectId = tk.projectId
        WHERE ISNULL(tc.tk4value, 0) = 0
              AND tk.tk4value = 1;

        UPDATE tc
        SET isValidationFailed = 1,
            tc.daysourceTable = 'Timecard Day',
            timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', tk.tk5Name, ' ', 'is required')
        FROM #timecardday tc
            INNER JOIN #tracking_keys tk
                ON tc.projectId = tk.projectId
        WHERE ISNULL(tc.tk5value, 0) = 0
              AND tk.tk5value = 1;


        UPDATE tc
        SET isValidationFailed = 1,
            tc.daysourceTable = 'Timecard Day',
            timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', tk.tk6Name, ' ', 'is required')
        FROM #timecardday tc
            INNER JOIN #tracking_keys tk
                ON tc.projectId = tk.projectId
        WHERE ISNULL(tc.tk6value, 0) = 0
              AND tk.tk6value = 1;


        UPDATE tc
        SET isValidationFailed = 1,
            tc.daysourceTable = 'Timecard Day',
            timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', tk.tk7Name, ' ', 'is required')
        FROM #timecardday tc
            INNER JOIN #tracking_keys tk
                ON tc.projectId = tk.projectId
        WHERE ISNULL(tc.tk7value, 0) = 0
              AND tk.tk7value = 1;


        UPDATE tc
        SET isValidationFailed = 1,
            tc.daysourceTable = 'Timecard Day',
            timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', tk.tk8Name, ' ', 'is required')
        FROM #timecardday tc
            INNER JOIN #tracking_keys tk
                ON tc.projectId = tk.projectId
        WHERE ISNULL(tc.tk8value, 0) = 0
              AND tk.tk8value = 1;

        UPDATE tc
        SET isValidationFailed = 1,
            tc.daysourceTable = 'Timecard Day',
            timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', tk.tk9Name, ' ', 'is required')
        FROM #timecardday tc
            INNER JOIN #tracking_keys tk
                ON tc.projectId = tk.projectId
        WHERE ISNULL(tc.tk9value, 0) = 0
              AND tk.tk9value = 1;


        UPDATE tc
        SET isValidationFailed = 1,
            tc.daysourceTable = 'Timecard Day',
            timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', tk.tk10Name, ' ', 'is required')
        FROM #timecardday tc
            INNER JOIN #tracking_keys tk
                ON tc.projectId = tk.projectId
        WHERE ISNULL(tc.tk10value, 0) = 0
              AND tk.tk10value = 1;

        ------------------------------------------ Tracking key not allowed-----------  
        UPDATE tc
        SET isValidationFailed = 1,
            tc.daysourceTable = 'Timecard Day',
            timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', tk.tk1Name, ' ', 'is not allowed')
        FROM #timecardday tc
            INNER JOIN #tracking_keys tk
                ON tc.projectId = tk.projectId
        WHERE ISNULL(tc.tk1value, '') != ''
              AND tk.tk1allow = 0;

        UPDATE tc
        SET isValidationFailed = 1,
            tc.daysourceTable = 'Timecard Day',
            timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', tk.tk2Name, ' ', 'is not allowed')
        FROM #timecardday tc
            INNER JOIN #tracking_keys tk
                ON tc.projectId = tk.projectId
        WHERE ISNULL(tc.tk2value, 0) != 0
              AND tk.tk2allow = 0;

        UPDATE tc
        SET isValidationFailed = 1,
            tc.daysourceTable = 'Timecard Day',
            timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', tk.tk3Name, ' ', 'is not allowed')
        FROM #timecardday tc
            INNER JOIN #tracking_keys tk
                ON tc.projectId = tk.projectId
        WHERE ISNULL(tc.tk3value, 0) != 0
              AND tk.tk3allow = 0;

        UPDATE tc
        SET isValidationFailed = 1,
            tc.daysourceTable = 'Timecard Day',
            timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', tk.tk4Name, ' ', 'is not allowed')
        FROM #timecardday tc
            INNER JOIN #tracking_keys tk
                ON tc.projectId = tk.projectId
        WHERE ISNULL(tc.tk4value, 0) != 0
              AND tk.tk4allow = 0;

        UPDATE tc
        SET isValidationFailed = 1,
            tc.daysourceTable = 'Timecard Day',
            timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', tk.tk5Name, ' ', 'is not allowed')
        FROM #timecardday tc
            INNER JOIN #tracking_keys tk
                ON tc.projectId = tk.projectId
        WHERE ISNULL(tc.tk5value, 0) != 0
              AND tk.tk5allow = 0;

        UPDATE tc
        SET isValidationFailed = 1,
            tc.daysourceTable = 'Timecard Day',
            timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', tk.tk6Name, ' ', 'is not allowed')
        FROM #timecardday tc
            INNER JOIN #tracking_keys tk
                ON tc.projectId = tk.projectId
        WHERE ISNULL(tc.tk6value, 0) != 0
              AND tk.tk6allow = 0;

        UPDATE tc
        SET isValidationFailed = 1,
            tc.daysourceTable = 'Timecard Day',
            timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', tk.tk7Name, ' ', 'is not allowed')
        FROM #timecardday tc
            INNER JOIN #tracking_keys tk
                ON tc.projectId = tk.projectId
        WHERE ISNULL(tc.tk7value, 0) != 0
              AND tk.tk7allow = 0;

        UPDATE tc
        SET isValidationFailed = 1,
            tc.daysourceTable = 'Timecard Day',
            timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', tk.tk8Name, ' ', 'is not allowed')
        FROM #timecardday tc
            INNER JOIN #tracking_keys tk
                ON tc.projectId = tk.projectId
        WHERE ISNULL(tc.tk8value, 0) != 0
              AND tk.tk8allow = 0;

        UPDATE tc
        SET isValidationFailed = 1,
            tc.daysourceTable = 'Timecard Day',
            timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', tk.tk9Name, ' ', 'is not allowed')
        FROM #timecardday tc
            INNER JOIN #tracking_keys tk
                ON tc.projectId = tk.projectId
        WHERE ISNULL(tc.tk9value, 0) != 0
              AND tk.tk9allow = 0;

        UPDATE tc
        SET isValidationFailed = 1,
            tc.daysourceTable = 'Timecard Day',
            timecardDayMsgs = CONCAT(timecardDayMsgs, ' | ', tk.tk10Name, ' ', 'is not allowed')
        FROM #timecardday tc
            INNER JOIN #tracking_keys tk
                ON tc.projectId = tk.projectId
        WHERE ISNULL(tc.tk10value, 0) != 0
              AND tk.tk10allow = 0;
    END;

    --------------------------------------------updating timecard expenses-----------------------------------------------------------------------------------  

    UPDATE tc
    SET isValidationFailed = 1,
        tc.expenseMsgs = CONCAT(expenseMsgs, ' | ', 'Invalid Tk1value')
    FROM #timecard_expenses tc
    WHERE ISNULL(tk1value, '') != ''
          AND LEN(tk1value) > 20;

    UPDATE texp
    SET texp.isValidationFailed = 1,
        texp.expenseMsgs = CONCAT(expenseMsgs, ' | ', 'tk1value', ' ', 'is not allowed')
    FROM #timecardday tc
        INNER JOIN #tracking_keys tk
            ON tc.projectId = tk.projectId
        INNER JOIN #timecard_expenses texp
            ON texp.eorEmployeeId = tc.eorEmployeeId
    WHERE ISNULL(texp.tk1value, '') != ''
          AND tk.tk1allow = 0;

    UPDATE texp
    SET texp.isValidationFailed = 1,
        texp.expenseMsgs = CONCAT(expenseMsgs, ' | ', tk.tk1Name, ' ', 'is required')
    FROM #timecardday tc
        INNER JOIN #tracking_keys tk
            ON tc.projectId = tk.projectId
        INNER JOIN #timecard_expenses texp
            ON texp.eorEmployeeId = tc.eorEmployeeId
    WHERE ISNULL(texp.tk1value, '') = ''
          AND tk.tk1value = 1;

    UPDATE tcd
    SET tcd.isValidationFailed = 1,
        tcd.expenseMsgs = CONCAT(tcd.expenseMsgs, ' | ', 'Invalid Expense defination')
    FROM #timecard_expenses tcd
    WHERE ISNULL(tcd.timecardExpenseDefId, 0) = 0;

    UPDATE tcd
    SET tcd.isValidationFailed = 1,
        tcd.expenseMsgs = CONCAT(tcd.expenseMsgs, ' | ', 'Invalid Expense Tracking key details')
    FROM #timecard_expenses tcd
    WHERE ISNULL(tcd.timecardExpenseTrackingId, '') = '';

    UPDATE tcd
    SET tcd.isValidationFailed = 1,
        tcd.expenseMsgs = CONCAT(tcd.expenseMsgs, ' | ', 'Invalid Expense date')
    FROM #timecard_expenses tcd
    WHERE ISNULL(tcd.expenseDate, '') = '';

    UPDATE tcd
    SET tcd.isValidationFailed = 1,
        tcd.expenseMsgs = CONCAT(tcd.expenseMsgs, ' | ', 'Invalid expenseDate')
    FROM #timecard_expenses tcd
    WHERE expenseMsgs NOT LIKE '%Invalid Expense date%'
          AND ISNULL(tcd.expenseDate, '') != ''
          AND TRY_CONVERT(DATE, expenseDate) IS NULL;

    UPDATE tcd
    SET tcd.isValidationFailed = 1,
        tcd.expenseMsgs = CONCAT(tcd.expenseMsgs, ' | ', 'Invalid Expense rate')
    FROM #timecard_expenses tcd
    WHERE (
              LEN(tcd.expenseRate) > 14
              OR tcd.expenseRate > 999999999
              OR ISNULL(tcd.expenseRate, 0) = 0
          );

    UPDATE tcd
    SET tcd.isValidationFailed = 1,
        tcd.expenseMsgs = CONCAT(tcd.expenseMsgs, ' | ', 'Invalid Expense Quantity')
    FROM #timecard_expenses tcd
    WHERE (
              LEN(tcd.expenseQuantity) > 13
              OR tcd.expenseQuantity > 9999999
              OR ISNULL(tcd.expenseQuantity, 0) = 0
          );

    IF EXISTS
    (
        SELECT 1
        FROM #timecard_expenses AS te
        WHERE ISNULL(te.expenseProjectLocationId, 0) != 0
    )
    BEGIN
        UPDATE te
        SET te.isValidationFailed = 1,
            te.expenseMsgs = CONCAT(te.expenseMsgs, ' | ', 'Invalid project Location details')
        FROM #timecard_expenses AS te
        WHERE NOT EXISTS
        (
            SELECT 1
            FROM #timecardheader AS th
                INNER JOIN CapsPay.Cl_Project_Location AS proj_loc
                    ON th.projectId = proj_loc.Project_Id
            WHERE proj_loc.Is_Deleted = 0
                  AND te.expenseProjectLocationId = proj_loc.Project_Location_Id
        );
    END;


    -------------------------------------Final Result---------------------------------------------------------------------------------------------------  

    DROP TABLE IF EXISTS #result;
    SELECT *
    INTO #result
    FROM
    (
        SELECT DISTINCT
               'Validation Passed' AS message,
               tcd.timecardHeaderId,
               tcd.isValidationFailed
        FROM #timecard_expenses AS tcd
        UNION
        SELECT DISTINCT
               'Validation Passed' AS message,
               tc.timecardHeaderId,
               tc.isValidationFailed
        FROM #timecardday AS tc
        UNION
        SELECT DISTINCT
               'Validation Passed' AS message,
               tc.timecardHeaderId,
               tc.isValidationFailed
        FROM #timecardheader AS tc
    ) AS result;

    IF EXISTS (SELECT 1 FROM #result WHERE isValidationFailed = 1)
    BEGIN
        SELECT DISTINCT
               a.sourceTable,
               a.trackingKeyId AS trackingId,
               a.gridDate,
               a.defaultMsgs,
               a.isValidationFailed,
               a.timecardHeaderId
        FROM
        (
            SELECT DISTINCT
                   id,
                   isValidationFailed,
                   expenseMsgs AS defaultMsgs,
                   'Timecard Expense' AS sourceTable,
                   eorEmployeeId,
                   timecardExpenseTrackingId AS trackingKeyId,
                   expenseDate AS gridDate,
                   timecardHeaderId,
                   expenseRate,
                   expenseQuantity
            FROM #timecard_expenses
            UNION ALL
            SELECT DISTINCT
                   id,
                   isValidationFailed,
                   timecardMsgs AS defaultMsgs,
                   'Timecard Header' AS sourceTable,
                   eorEmployeeId,
                   timecardTrackingId AS trackingKeyId,
                   startOfWeek AS gridDate,
                   timecardHeaderId,
                   NULL,
                   NULL
            FROM #timecardheader
            UNION ALL
            SELECT DISTINCT
                   id,
                   isValidationFailed,
                   timecardDayMsgs AS defaultMsgs,
                   'Timecard Day' AS sourceTable,
                   eorEmployeeId,
                   timecardDayTrackingId AS trackingKeyId,
                   timecardDetailsGridDate AS gridDate,
                   timecardHeaderId,
                   NULL,
                   NULL
            FROM #timecardday
        ) AS a
        WHERE a.isValidationFailed = 1
        ORDER BY a.sourceTable,
                 a.gridDate;
    END;
    ELSE
        SELECT DISTINCT
               message,
               timecardHeaderId,
               isValidationFailed
        FROM #result;

END;
GO
PRINT N'Altering [CapsPay].[usp_update_onboarding_review_flags]'
GO

ALTER PROCEDURE [CapsPay].[usp_update_onboarding_review_flags]
(
    @P_SSN VARCHAR(10),
    @P_Batch_Id BIGINT,
    @P_User_Id INT,
	@P_File_Ref_Id VARCHAR(200)
)
AS
BEGIN
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    SET NOCOUNT ON;
    UPDATE tch
    SET tch.Is_Calc_Error = 1
    FROM CapsPay.Tc_Timecard_Header tch
        JOIN CapsPay.Em_Project_Employee projemp
            ON projemp.Project_Employee_Id = tch.Project_Employee_Id
               AND projemp.Is_Deleted = 0
        JOIN CapsPay.Em_Employee clemp
            ON clemp.Employee_Id = projemp.Employee_Id
               AND clemp.Is_Deleted = 0
    WHERE clemp.Ssn = @P_SSN
          AND tch.Is_Deleted = 0
          AND tch.Batch_Id = @P_Batch_Id;

	INSERT INTO CapsPay.File_Review_Log
	(
	    Source_Id,
	    Source_Type,
	    File_Input_Id,
	    Process_Type,
	    Process_Start_Time,
	    Updated_By
	)
	SELECT DISTINCT
	       @P_Batch_Id,
	       'Batch',
	       finp.File_Input_Id,
	       'Timecard Review Notes: Onboarding employee has skipped/review required.' AS Process_Type,
	       GETDATE(),
	       @P_User_Id
	FROM CapsPay.File_Input finp
	WHERE finp.File_Reference_Id = @P_File_Ref_Id
	      AND finp.Batch_Id = @P_Batch_Id;
END;
GO