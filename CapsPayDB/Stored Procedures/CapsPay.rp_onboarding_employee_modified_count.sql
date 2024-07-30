SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE PROCEDURE [CapsPay].[rp_onboarding_employee_modified_count] 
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
			 JOIN Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master empm ON empm.SSN = t.SSN AND empm.Is_Deleted=0 AND empm.Last_Payroll_Input_Id=t.PayrollInputId
			  JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Master_Id = empm.Eor_Employee_Master_Id 
			  AND emp.Is_Deleted=0 AND emp.Employee_Type_Id=t.employeeTypeId
	 WHERE Payroll_Input_Type LIKE '%CREATE%' 


			UPDATE emplist
			SET emplist.isUpdate=1 
			 FROM #emp_list emplist
			JOIN CapsPay.Eo_Eor_Employee emp ON emplist.eorEmployeeId=emp.Eor_Employee_Id AND emp.Is_Deleted=0
			AND emp.Last_Payroll_Input_Id=emplist.PayrollInputId
			WHERE EXISTS (
			  SELECT 1 FROM   Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hemp 
			   WHERE hemp.Eor_Employee_Id=emp.Eor_Employee_Id AND hemp.Is_Deleted=0 and hemp.Is_Direct_Deposit!=emp.Is_Direct_Deposit)

			UPDATE emplist
			SET emplist.isUpdate=1    FROM #emp_list emplist
			JOIN CapsPay.Eo_Eor_Employee emp ON emplist.eorEmployeeId=emp.Eor_Employee_Id AND emp.Is_Deleted=0
			WHERE EXISTS (
			  SELECT  1 FROM  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hemp 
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
			  SELECT 1 FROM  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hempm 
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
			  SELECT 1 FROM  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Address haddr 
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
			 JOIN Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master empm ON empm.SSN = t.SSN AND empm.Is_Deleted=0 AND empm.Last_Payroll_Input_Id=t.PayrollInputId
			  JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Master_Id = empm.Eor_Employee_Master_Id 
			  AND emp.Is_Deleted=0 AND emp.Employee_Type_Id=t.employeeTypeId
	 WHERE Payroll_Input_Type LIKE '%CREATE%' 


			UPDATE emplist
			SET emplist.isUpdate=1 
			 FROM #emp_list emplist
			JOIN CapsPay.Eo_Eor_Employee emp ON emplist.eorEmployeeId=emp.Eor_Employee_Id AND emp.Is_Deleted=0
			AND emp.Last_Payroll_Input_Id=emplist.PayrollInputId
			WHERE EXISTS (
			  SELECT 1 FROM   Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hemp 
			   WHERE hemp.Eor_Employee_Id=emp.Eor_Employee_Id AND hemp.Is_Deleted=0 and hemp.Is_Direct_Deposit!=emp.Is_Direct_Deposit)

			UPDATE emplist
			SET emplist.isUpdate=1  FROM #emp_list emplist
			JOIN CapsPay.Eo_Eor_Employee emp ON emplist.eorEmployeeId=emp.Eor_Employee_Id AND emp.Is_Deleted=0
			WHERE EXISTS (
			  SELECT  1 FROM  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hemp 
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
			  SELECT 1 FROM   Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hempm 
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
			  SELECT 1 FROM  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Address haddr 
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
			  SELECT 1 FROM   Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hemp 
			   WHERE hemp.Eor_Employee_Id=emp.Eor_Employee_Id AND hemp.Is_Deleted=0 and hemp.Is_Direct_Deposit!=emp.Is_Direct_Deposit);

			    UPDATE emplist
			SET emplist.isUpdate=1
			  FROM #emp_list emplist
			JOIN CapsPay.Eo_Eor_Employee emp ON emplist.eorEmployeeId=emp.Eor_Employee_Id AND emp.Is_Deleted=0
			JOIN CapsPay.Eo_Eor_Employee_Payment paym ON paym.Eor_Employee_Id = emp.Eor_Employee_Id AND paym.Is_Deleted=0 AND emplist.fileType='DD'
			WHERE    EXISTS (
			  SELECT 1 FROM   CapsPay.Eo_Eor_Employee_Payment hemp 
			   WHERE hemp.Eor_Employee_Id=emplist.eorEmployeeId AND hemp.Is_Deleted=0 AND 
			   hemp.Last_Payroll_Input_Id IN (SELECT PayrollInputId FROM #emp_list WHERE fileType='DD' AND eorEmployeeId=hemp.Eor_Employee_Id ) )

			   UPDATE emplist
			SET emplist.isUpdate=1 
			 FROM #emp_list emplist
			JOIN CapsPay.Eo_Eor_Employee emp ON emplist.eorEmployeeId=emp.Eor_Employee_Id AND emp.Is_Deleted=0 
			JOIN CapsPay.Eo_Eor_Employee_Payment paym ON paym.Eor_Employee_Id = emp.Eor_Employee_Id AND paym.Is_Deleted=0 
			WHERE  EXISTS (
			  SELECT 1 FROM   Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Payment hemp 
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
			  SELECT 1 FROM   Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hemp 
			   WHERE hemp.Eor_Employee_Id=emp.Eor_Employee_Id AND hemp.Is_Deleted=0 and hemp.Is_Direct_Deposit!=emp.Is_Direct_Deposit);

			    UPDATE emplist
			SET emplist.isUpdate=1
			  FROM #emp_list emplist
			JOIN CapsPay.Eo_Eor_Employee emp ON emplist.eorEmployeeId=emp.Eor_Employee_Id AND emp.Is_Deleted=0
			JOIN CapsPay.Eo_Eor_Employee_Payment paym ON paym.Eor_Employee_Id = emp.Eor_Employee_Id AND paym.Is_Deleted=0 AND emplist.fileType='DD'
			WHERE    EXISTS (
			  SELECT 1 FROM   CapsPay.Eo_Eor_Employee_Payment hemp 
			   WHERE hemp.Eor_Employee_Id=emplist.eorEmployeeId AND hemp.Is_Deleted=0 AND 
			   hemp.Last_Payroll_Input_Id IN (SELECT PayrollInputId FROM #emp_list WHERE fileType='DD' AND eorEmployeeId=hemp.Eor_Employee_Id ) )

			   UPDATE emplist
			SET emplist.isUpdate=1 
			 FROM #emp_list emplist
			JOIN CapsPay.Eo_Eor_Employee emp ON emplist.eorEmployeeId=emp.Eor_Employee_Id AND emp.Is_Deleted=0 
			JOIN CapsPay.Eo_Eor_Employee_Payment paym ON paym.Eor_Employee_Id = emp.Eor_Employee_Id AND paym.Is_Deleted=0 
			WHERE  EXISTS (
			  SELECT 1 FROM   Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Payment hemp 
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
			   (SELECT 1 FROM  Caps_Pay_Payroll_History.HIST.Eo_Eor_Loan_Out_Corp ccorp 
			   WHERE ccorp.Eor_Loan_Out_Corp_Id = corp.Eor_Loan_Out_Corp_Id AND ccorp.Is_Deleted=0
			   );

			   UPDATE emplist
			  SET emplist.isUpdate=1
			  FROM #emp_list emplist
			  JOIN CapsPay.Eo_Eor_Employee emp ON emplist.eorEmployeeId=emp.Eor_Employee_Id AND emp.Is_Deleted=0 
			  JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Loan_Out_Corp corp ON corp.Last_Payroll_Input_Id = emplist.PayrollInputId AND corp.Is_Deleted=0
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
			   (SELECT 1 FROM  Caps_Pay_Payroll_History.HIST.Eo_Eor_Loan_Out_Corp ccorp 
			   WHERE ccorp.Eor_Loan_Out_Corp_Id = corp.Eor_Loan_Out_Corp_Id AND ccorp.Is_Deleted=0
			   );

			   UPDATE emplist
			  SET emplist.isUpdate=1
			  FROM #emp_list emplist
			  JOIN CapsPay.Eo_Eor_Employee emp ON emplist.eorEmployeeId=emp.Eor_Employee_Id AND emp.Is_Deleted=0 
			   JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Loan_Out_Corp corp ON corp.Last_Payroll_Input_Id = emplist.PayrollInputId AND corp.Is_Deleted=0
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
GO