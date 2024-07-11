SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
GO
CREATE  PROCEDURE [CapsPay].[rp_onboarding_employee_modified_master_data] 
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
			JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Payment hemppay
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
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Payment hemp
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
               FORMAT(ISNULL(cemppay.Updated_On, hemppay.Updated_On),'dd/MM/yyyy hh:mm tt') AS currentRecordTimeStamp,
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
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Payment hemppay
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
               FORMAT(p.Updated_On,'dd/MM/yyyy hh:mm tt') AS PreviousRecordTimeStamp,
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
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Payment hemppay
                ON hemppay.Eor_Employee_Id = e.Eor_Employee_Id
                   AND p.Updated_On = hemppay.Updated_On
        WHERE (ISNULL(hemppay.Bank_Name, '') != COALESCE(cemppay.Bank_Name, hemppay.Bank_Name, ''))
	UNION ALL
        SELECT DISTINCT
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
		       p.Eor_Employee_Id AS eorEmployeeId,
               FORMAT(ISNULL(cemppay.Updated_On, hemppay.Updated_On),'dd/MM/yyyy hh:mm tt') AS currentRecordTimeStamp,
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
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Payment hemppay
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
               FORMAT(p.Updated_On,'dd/MM/yyyy hh:mm tt') AS PreviousRecordTimeStamp,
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
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Payment hemppay
                ON hemppay.Eor_Employee_Id = e.Eor_Employee_Id
                   AND p.Updated_On = hemppay.Updated_On
        WHERE (ISNULL(hemppay.Bank_Route, '') != COALESCE(cemppay.Bank_Route, hemppay.Bank_Route, ''))
		UNION all
		SELECT DISTINCT
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
		       p.Eor_Employee_Id AS eorEmployeeId,
               FORMAT(ISNULL(cemppay.Updated_On, hemppay.Updated_On),'dd/MM/yyyy hh:mm tt') AS currentRecordTimeStamp,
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
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Payment hemppay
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
               FORMAT(p.Updated_On,'dd/MM/yyyy hh:mm tt') AS PreviousRecordTimeStamp,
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
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Payment hemppay
                ON hemppay.Eor_Employee_Id = e.Eor_Employee_Id
                   AND p.Updated_On = hemppay.Updated_On
        WHERE (ISNULL(hemppay.Bank_Acct, '') != COALESCE(cemppay.Bank_Acct, hemppay.Bank_Acct, ''))
		UNION ALL
        SELECT DISTINCT
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
		       p.Eor_Employee_Id AS eorEmployeeId,
               FORMAT(ISNULL(cemppay.Updated_On, hemppay.Updated_On),'dd/MM/yyyy hh:mm tt') AS currentRecordTimeStamp,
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
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Payment hemppay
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
               FORMAT(p.Updated_On,'dd/MM/yyyy hh:mm tt') AS PreviousRecordTimeStamp,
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
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Payment hemppay
                ON hemppay.Eor_Employee_Id = e.Eor_Employee_Id
                   AND p.Updated_On = hemppay.Updated_On
        WHERE (ISNULL(hemppay.Acct_Type, '') != COALESCE(cemppay.Acct_Type, hemppay.Acct_Type, ''))
		UNION ALL
		SELECT DISTINCT
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
		       p.Eor_Employee_Id AS eorEmployeeId,
               FORMAT(ISNULL(cemppay.Updated_On, hemppay.Updated_On),'dd/MM/yyyy hh:mm tt') AS currentRecordTimeStamp,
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
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Payment hemppay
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
               FORMAT(p.Updated_On,'dd/MM/yyyy hh:mm tt') AS PreviousRecordTimeStamp,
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
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Payment hemppay
                ON hemppay.Eor_Employee_Id = e.Eor_Employee_Id
                   AND p.Updated_On = hemppay.Updated_On
        WHERE (ISNULL(hemppay.Limit_Amount, 0) != COALESCE(cemppay.Limit_Amount, hemppay.Limit_Amount, 0))
		UNION ALL
        SELECT DISTINCT
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
		       p.Eor_Employee_Id AS eorEmployeeId,
               FORMAT(ISNULL(cemppay.Updated_On, hemppay.Updated_On),'dd/MM/yyyy hh:mm tt') AS currentRecordTimeStamp,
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
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Payment hemppay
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
               FORMAT(p.Updated_On,'dd/MM/yyyy hh:mm tt') AS PreviousRecordTimeStamp,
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
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Payment hemppay
                ON hemppay.Eor_Employee_Id = e.Eor_Employee_Id
                   AND p.Updated_On = hemppay.Updated_On
        WHERE (ISNULL(hemppay.Percent_Amount, 0) != COALESCE(cemppay.Percent_Amount, hemppay.Percent_Amount, 0))
		UNION ALL
		SELECT DISTINCT
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
		       p.Eor_Employee_Id AS eorEmployeeId,
               FORMAT(ISNULL(cemppay.Updated_On, hemppay.Updated_On),'dd/MM/yyyy hh:mm tt') AS currentRecordTimeStamp,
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
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Payment hemppay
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
               FORMAT(p.Updated_On,'dd/MM/yyyy hh:mm tt') AS PreviousRecordTimeStamp,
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
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Payment hemppay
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hemp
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
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee hcemp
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
             JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hemp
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
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hcemp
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
            JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Master hcemp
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
			   ON empcorp.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id;
			   
		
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
			JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Loan_Out_Corp hempcorp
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
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Loan_Out_Corp hempcorp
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
               ISNULL(cempcorp.Updated_On, hempcorp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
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
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Loan_Out_Corp hempcorp
				ON hempcorp.Eor_Loan_Out_Corp_Id = e.Eor_Loan_Out_Corp_Id
				AND hempcorp.Updated_On=p.Updated_On
        WHERE (ISNULL(hempcorp.Fed_Id, '') != COALESCE(cempcorp.Fed_Id, hempcorp.Fed_Id, ''))
		UNION ALL
        SELECT DISTINCT
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
		       p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cempcorp.Updated_On, hempcorp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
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
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Loan_Out_Corp hempcorp
				ON hempcorp.Eor_Loan_Out_Corp_Id = e.Eor_Loan_Out_Corp_Id
				AND hempcorp.Updated_On=p.Updated_On
        WHERE (ISNULL(hempcorp.Corp_Name, '') != COALESCE(cempcorp.Corp_Name, hempcorp.Corp_Name, ''))
		UNION ALL
        SELECT DISTINCT
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
		       p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cempcorp.Updated_On, hempcorp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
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
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Loan_Out_Corp hempcorp
				ON hempcorp.Eor_Loan_Out_Corp_Id = e.Eor_Loan_Out_Corp_Id
				AND hempcorp.Updated_On=p.Updated_On
        WHERE (ISNULL(hempcorp.Is_Active, 0) != COALESCE(cempcorp.Is_Active, hempcorp.Is_Active, 0))
		UNION ALL
        SELECT DISTINCT
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
		       p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cempcorp.Updated_On, hempcorp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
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
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Loan_Out_Corp hempcorp
				ON hempcorp.Eor_Loan_Out_Corp_Id = e.Eor_Loan_Out_Corp_Id
				AND hempcorp.Updated_On=p.Updated_On
        WHERE (ISNULL(hempcorp.Addr_Line_1, '') != COALESCE(cempcorp.Addr_Line_1, hempcorp.Addr_Line_1, ''))
		UNION ALL
        SELECT DISTINCT
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
		       p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cempcorp.Updated_On, hempcorp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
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
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Loan_Out_Corp hempcorp
				ON hempcorp.Eor_Loan_Out_Corp_Id = e.Eor_Loan_Out_Corp_Id
				AND hempcorp.Updated_On=p.Updated_On
        WHERE (ISNULL(hempcorp.City, '') != COALESCE(cempcorp.City, hempcorp.City, ''))
		UNION ALL
        SELECT DISTINCT
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
		       p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cempcorp.Updated_On, hempcorp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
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
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Loan_Out_Corp hempcorp
				ON hempcorp.Eor_Loan_Out_Corp_Id = e.Eor_Loan_Out_Corp_Id
				AND hempcorp.Updated_On=p.Updated_On
        WHERE (ISNULL(hempcorp.State, '') != COALESCE(cempcorp.State, hempcorp.State, ''))
		UNION ALL
        SELECT DISTINCT
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
		       p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cempcorp.Updated_On, hempcorp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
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
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Loan_Out_Corp hempcorp
				ON hempcorp.Eor_Loan_Out_Corp_Id = e.Eor_Loan_Out_Corp_Id
				AND hempcorp.Updated_On=p.Updated_On
        WHERE (ISNULL(hempcorp.Country, '') != COALESCE(cempcorp.Country, hempcorp.Country, ''))
		UNION ALL
        SELECT DISTINCT
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
		       p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cempcorp.Updated_On, hempcorp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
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
            LEFT JOIN  Caps_Pay_Payroll_History.HIST.Eo_Eor_Loan_Out_Corp hempcorp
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