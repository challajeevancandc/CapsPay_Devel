SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE PROCEDURE [CapsPay].[rp_employee_history_data_test]
    @P_Batch_Id INT,
    @P_Output_Id TINYINT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    IF (@P_Output_Id = 1)
    BEGIN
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
              AND cpinp.Payroll_Input_Type = 'UPDATE_EMPLOYEE'
              AND pb.Batch_Id = @P_Batch_Id;


        DROP TABLE IF EXISTS #effectivedate;
        SELECT DISTINCT
               emp.Eor_Employee_Id,
			   mas.SSN,
			   mas.Last_Name,
			   mas.First_Name,
               ISNULL(hemp.Updated_On, emp.Updated_On) AS Updated_On
        INTO #effectivedate
        FROM #tmp t
            JOIN CapsPay.Eo_Eor_Employee emp
                ON emp.Eor_Employee_Id = t.eor_employee_id
            LEFT JOIN HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = t.eor_employee_id
               AND t.Payroll_Input_Id = ISNULL(hemp.Last_Payroll_Input_Id, emp.Last_Payroll_Input_Id)
			   LEFT JOIN CapsPay.Eo_Eor_Employee_Master mas 
			   ON mas.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id;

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
            LEFT JOIN HIST.Eo_Eor_Employee hemp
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
               'employee' AS TableName,
               'Eor_Id' AS modifiedFieldName,
               CONVERT(VARCHAR, ISNULL(cemp.Eor_Id, hcemp.Eor_Id)) AS CurrentfieldValue,
               CONVERT(VARCHAR, hemp.Eor_Id) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee hcemp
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
               'employee' AS TableName,
               'Employee_Type_Id' AS modifiedFieldName,
               CONVERT(VARCHAR, ISNULL(cemp.Employee_Type_Id, hcemp.Employee_Type_Id)) AS CurrentfieldValue,
               CONVERT(VARCHAR, hemp.Employee_Type_Id) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee hcemp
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
               'employee' AS TableName,
               'Eor_Loan_Out_Corp_Id' AS modifiedFieldName,
               CONVERT(VARCHAR, ISNULL(cemp.Eor_Loan_Out_Corp_Id, hcemp.Eor_Loan_Out_Corp_Id)) AS CurrentfieldValue,
               CONVERT(VARCHAR, hemp.Eor_Loan_Out_Corp_Id) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee hcemp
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
               'employee' AS TableName,
               'STATUS' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Status, hcemp.Status, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Status, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee hcemp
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
               'employee' AS TableName,
               'Pay_Frequency' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Pay_Frequency, hcemp.Pay_Frequency, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Pay_Frequency, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee hcemp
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
               'employee' AS TableName,
               'Eor_Hire_Date' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Eor_Hire_Date, hcemp.Eor_Hire_Date, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Eor_Hire_Date, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee hcemp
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
               'employee' AS TableName,
               'Is_Pay_To_Agent' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Is_Pay_To_Agent, hcemp.Is_Pay_To_Agent, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Is_Pay_To_Agent, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee hcemp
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
               'employee' AS TableName,
               'Is_Direct_Deposit' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Is_Direct_Deposit, hcemp.Is_Direct_Deposit, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Is_Direct_Deposit, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee hcemp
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
               'employee' AS TableName,
               'Is_Expense_On_Sep_Check' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Is_Expense_On_Sep_Check, hcemp.Is_Expense_On_Sep_Check, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Is_Expense_On_Sep_Check, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee hcemp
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
               'employee' AS TableName,
               'Agent_Id' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Agent_Id, hcemp.Agent_Id, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Agent_Id, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee hcemp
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
               'employee' AS TableName,
               'Agent_Commission' AS modifiedFieldName,
               ISNULL(CONVERT(VARCHAR, ISNULL(cemp.Agent_Commission, hcemp.Agent_Commission)), '') AS CurrentfieldValue,
               ISNULL(CONVERT(VARCHAR, hemp.Agent_Commission), '') AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee hcemp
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
               'employee' AS TableName,
               'Term_Date' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Term_Date, hcemp.Term_Date, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Term_Date, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee hcemp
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
               'employee' AS TableName,
               'Warning_Message' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Warning_Message, hcemp.Warning_Message, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Warning_Message, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee hcemp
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
               'employee' AS TableName,
               'Check_Memo' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Check_Memo, hcemp.Check_Memo, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Check_Memo, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee hcemp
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
               'employee' AS TableName,
               'Is_Deleted' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Is_Deleted, hcemp.Is_Deleted, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Is_Deleted, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee hcemp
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
               'employee' AS TableName,
               'Nra_Expiry_Date' AS modifiedFieldName,
               ISNULL(CONVERT(VARCHAR, ISNULL(cemp.Nra_Expiry_Date, hcemp.Nra_Expiry_Date)), '') AS CurrentfieldValue,
               CONVERT(VARCHAR, ISNULL(hemp.Nra_Expiry_Date, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee hcemp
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
               'employee' AS TableName,
               'Eor_Employee_Master_Id' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Eor_Employee_Master_Id, hcemp.Eor_Employee_Master_Id, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Eor_Employee_Master_Id, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee hcemp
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
               'employee' AS TableName,
               'SOURCE' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Source, hcemp.Source, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Source, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee hcemp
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
               'employee' AS TableName,
               'Is_W9_Received' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Is_W9_Received, hcemp.Is_W9_Received, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Is_W9_Received, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee hcemp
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
               'employee' AS TableName,
               'Last_W9_Verified_Date' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Last_W9_Verified_Date, hcemp.Last_W9_Verified_Date, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Last_W9_Verified_Date, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee hcemp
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
               'employee' AS TableName,
               'Is_LOI_Received' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Is_LOI_Received, hcemp.Is_LOI_Received, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Is_LOI_Received, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee hcemp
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
               'employee' AS TableName,
               'LOI_Received_Date' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.LOI_Received_Date, hcemp.LOI_Received_Date, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.LOI_Received_Date, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee hcemp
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
               'employee' AS TableName,
               'LOI_Expiry_Date' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.LOI_Expiry_Date, hcemp.LOI_Expiry_Date, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.LOI_Expiry_Date, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee hcemp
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
               'employee' AS TableName,
               'LOI_Updated_By' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.LOI_Updated_By, hcemp.LOI_Updated_By, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.LOI_Updated_By, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee hcemp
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
               'employee' AS TableName,
               'LOI_Updated_On' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.LOI_Updated_On, hcemp.LOI_Updated_On, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.LOI_Updated_On, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee hcemp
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
               'employee' AS TableName,
               'Corporation_Type_Id' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Corporation_Type_Id, hcemp.Corporation_Type_Id, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Corporation_Type_Id, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate p
            JOIN HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate e
                ON e.Eor_Employee_Id = p.Eor_Employee_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee cemp
                ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee hcemp
                ON hcemp.Eor_Employee_Id = e.Eor_Employee_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE ISNULL(hemp.Corporation_Type_Id, '') != COALESCE(cemp.Corporation_Type_Id, hcemp.Corporation_Type_Id, '');

        SELECT DISTINCT
               CONCAT('x-', SUBSTRING(ssn, 6, 4)) AS ssn,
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
        ORDER BY modifiedFieldName;
    END;
	
    IF (@P_Output_Id = 2)
    BEGIN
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
              AND cpinp.Payroll_Input_Type = 'UPDATE_EMPLOYEE'
              AND pb.Batch_Id = @P_Batch_Id;


        DROP TABLE IF EXISTS #effectivedate_master;
        SELECT DISTINCT
               emp.Eor_Employee_Master_Id,
			   emp.SSN,
			   emp.Last_Name,
			   emp.First_Name,
               ISNULL(hemp.Updated_On, emp.Updated_On) AS Updated_On
        INTO #effectivedate_master
        FROM #tmp_master t
            INNER JOIN CapsPay.Eo_Eor_Employee em
                ON em.Eor_Employee_Master_Id = t.Eor_Employee_Master_Id
            JOIN CapsPay.Eo_Eor_Employee_Master emp
                ON emp.Eor_Employee_Master_Id = em.Eor_Employee_Master_Id
            LEFT JOIN HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                   AND t.Payroll_Input_Id = ISNULL(hemp.Last_Payroll_Input_Id, emp.Last_Payroll_Input_Id);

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
            LEFT JOIN HIST.Eo_Eor_Employee_Master hemp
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
               'employeeMaster' AS TableName,
               'Last_Name' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Last_Name, hcemp.Last_Name, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Last_Name, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate_master p
            JOIN HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee_Master hcemp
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
               'employeeMaster' AS TableName,
               'First_Name' AS modifiedFieldName,
               CONVERT(VARCHAR, ISNULL(cemp.First_Name, hcemp.First_Name)) AS CurrentfieldValue,
               CONVERT(VARCHAR, hemp.First_Name) AS PreviousfieldValue
        FROM #previousEffectiveDate_master p
            JOIN HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee_Master hcemp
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
               'employeeMaster' AS TableName,
               'Middle_Initial' AS modifiedFieldName,
               CONVERT(VARCHAR, ISNULL(cemp.Middle_Initial, hcemp.Middle_Initial)) AS CurrentfieldValue,
               CONVERT(VARCHAR, hemp.Middle_Initial) AS PreviousfieldValue
        FROM #previousEffectiveDate_master p
            JOIN HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee_Master hcemp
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
               'employeeMaster' AS TableName,
               'SSN' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.SSN, hcemp.SSN, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.SSN, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate_master p
            JOIN HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee_Master hcemp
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
               'employeeMaster' AS TableName,
               'Gender' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Gender, hcemp.Gender, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Gender, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate_master p
            JOIN HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee_Master hcemp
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
               'employeeMaster' AS TableName,
               'Ethnicity' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Ethnicity, hcemp.Ethnicity, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Ethnicity, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate_master p
            JOIN HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee_Master hcemp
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
               'employeeMaster' AS TableName,
               'Citizen_Status' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Citizen_Status, hcemp.Citizen_Status, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hcemp.Citizen_Status, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate_master p
            JOIN HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee_Master hcemp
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
               'employeeMaster' AS TableName,
               'Birth_Date' AS modifiedFieldName,
               --cemp.Birth_Date, hcemp.Birth_Date
               CONVERT(VARCHAR, COALESCE(cemp.Birth_Date, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Birth_Date, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate_master p
            JOIN HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee_Master hcemp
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
               'employeeMaster' AS TableName,
               'Email' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Email, hcemp.Email, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Email, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate_master p
            JOIN HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee_Master hcemp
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
               'employeeMaster' AS TableName,
               'Phone1' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Phone1, hcemp.Phone1, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Phone1, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate_master p
            JOIN HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee_Master hcemp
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
               'employeeMaster' AS TableName,
               'Phone2' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Phone2, hcemp.Phone2, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Phone2, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate_master p
            JOIN HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee_Master hcemp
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
               'employeeMaster' AS TableName,
               'Home_Venue' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Home_Venue, hcemp.Home_Venue, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Home_Venue, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate_master p
            JOIN HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee_Master hcemp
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
               'employeeMaster' AS TableName,
               'Home_Division' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Home_Division, hcemp.Home_Division, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Home_Division, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate_master p
            JOIN HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee_Master hcemp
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
               'employeeMaster' AS TableName,
               'Home_Department' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Home_Department, hcemp.Home_Department, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Home_Department, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate_master p
            JOIN HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee_Master hcemp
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
               'employeeMaster' AS TableName,
               'Is_Ssn_Verified' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Is_Ssn_Verified, hcemp.Is_Ssn_Verified, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Is_Ssn_Verified, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate_master p
            JOIN HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee_Master hcemp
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
               'employeeMaster' AS TableName,
               'Is_Deleted' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Is_Deleted, hcemp.Is_Deleted, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Is_Deleted, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate_master p
            JOIN HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee_Master hcemp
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
               'employeeMaster' AS TableName,
               'Created_On' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Created_On, hcemp.Created_On, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Created_On, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate_master p
            JOIN HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee_Master hcemp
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
               'employeeMaster' AS TableName,
               'Updated_By' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Updated_By, hcemp.Updated_By, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Updated_By, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate_master p
            JOIN HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee_Master hcemp
                ON hcemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = hcemp.Updated_On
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
               'employeeMaster' AS TableName,
               'alternate_employee_id' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.alternate_employee_id, hcemp.alternate_employee_id, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.alternate_employee_id, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate_master p
            JOIN HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee_Master hcemp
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
               'employeeMaster' AS TableName,
               'Paystub_Notification_Opt_In' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Paystub_Notification_Opt_In, hcemp.Paystub_Notification_Opt_In, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Paystub_Notification_Opt_In, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate_master p
            JOIN HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee_Master hcemp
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
               'employeeMaster' AS TableName,
               'Is_Paperless_W2_Opt_In' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Is_Paperless_W2_Opt_In, hcemp.Is_Paperless_W2_Opt_In, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hemp.Is_Paperless_W2_Opt_In, '')) AS PreviousfieldValue
        FROM #previousEffectiveDate_master p
            JOIN HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
                   AND hemp.Updated_On = p.Updated_On
            JOIN #effectivedate_master e
                ON e.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
                ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = cemp.Updated_On
            LEFT JOIN HIST.Eo_Eor_Employee_Master hcemp
                ON hcemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
                   AND e.Updated_On = hcemp.Updated_On
        WHERE e.Updated_On > p.Updated_On
              AND ISNULL(hemp.Is_Paperless_W2_Opt_In, '') != COALESCE(
                                                                         cemp.Is_Paperless_W2_Opt_In,
                                                                         hcemp.Is_Paperless_W2_Opt_In,
                                                                         ''
                                                                     );


        SELECT DISTINCT
			   CONCAT('x-', SUBSTRING(ssn, 6, 4)) AS ssn,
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
        ORDER BY modifiedFieldName;

    END;
	
IF (@P_Output_Id = 3)
BEGIN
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
          AND cpinp.Payroll_Input_Type = 'UPDATE_EMPLOYEE'
          AND pb.Batch_Id = @P_Batch_Id;

    DROP TABLE IF EXISTS #effectivedate_address;
    SELECT DISTINCT
			   emp.Eor_Employee_Id,
			   mas.SSN,
			   mas.Last_Name,
			   mas.First_Name,
           ISNULL(emp.Updated_On, '') AS Updated_On
    INTO #effectivedate_address
    FROM #tmp_address t
        JOIN CapsPay.Eo_Eor_Employee_Address emp
            ON emp.Eor_Employee_Id = t.eor_employee_id
               AND t.Payroll_Input_Id = ISNULL(emp.Last_Payroll_Input_Id, '')
			    LEFT JOIN CapsPay.Eo_Eor_Employee eor 
			   ON emp.Eor_Employee_Id = eor.eor_employee_id  
			    LEFT JOIN CapsPay.Eo_Eor_Employee_Master mas
			   ON mas.Eor_Employee_Master_Id = eor.Eor_Employee_Master_Id

    DROP TABLE IF EXISTS #previousEffectiveDate_address;
    SELECT t.Eor_Employee_Id,
			   t.SSN,
			   t.Last_Name,
			   t.First_Name,
           MAX(ISNULL(emp.Updated_On, '')) AS Updated_On
    INTO #previousEffectiveDate_address
    FROM #effectivedate_address t
        JOIN CapsPay.Eo_Eor_Employee_Address emp
            ON emp.Eor_Employee_Id = t.Eor_Employee_Id
    WHERE t.Updated_On > ISNULL(emp.Updated_On, '')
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
           'employeeaddress' AS TableName,
           'Addr_Type' AS modifiedFieldName,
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
           'employeeaddress' AS TableName,
           'Addr_Line_1' AS modifiedFieldName,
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
           'employeeaddress' AS TableName,
           'Addr_Line_2' AS modifiedFieldName,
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
           'employeeaddress' AS TableName,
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
           'employeeaddress' AS TableName,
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
           'employeeaddress' AS TableName,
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
           'employeeaddress' AS TableName,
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
           'employeeaddress' AS TableName,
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
           'employeeaddress' AS TableName,
           'Addr_Geocode' AS modifiedFieldName,
           CONVERT(VARCHAR, ISNULL(cemp.Addr_Geocode, hemp.Addr_Geocode)) AS CurrentfieldValue,
           CONVERT(VARCHAR, hemp.Addr_Geocode) AS PreviousfieldValue
    FROM #previousEffectiveDate_address p
        JOIN CapsPay.Eo_Eor_Employee_Address hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_address e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_Address cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.Addr_Geocode, '') != COALESCE(cemp.Addr_Geocode, hemp.Addr_Geocode, ''))
    UNION ALL
    SELECT 
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Id AS eorEmployeeId,
           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
           p.Updated_On AS PreviousRecordTimeStamp,
           'employeeaddress' AS TableName,
           'Municipality_Code' AS modifiedFieldName,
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
           'employeeaddress' AS TableName,
           'School_District_Code' AS modifiedFieldName,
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
           'employeeaddress' AS TableName,
           'Transit_District_Code' AS modifiedFieldName,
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
           'employeeaddress' AS TableName,
           'Is_Mailing_Active' AS modifiedFieldName,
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
           'employeeaddress' AS TableName,
           'Is_Deleted' AS modifiedFieldName,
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
    UNION ALL
    SELECT 
			   p.SSN,
		       p.Last_Name,
			   p.First_Name,
			   p.Eor_Employee_Id AS eorEmployeeId,
           ISNULL(cemp.Updated_On, hemp.Updated_On) AS currentRecordTimeStamp,
           p.Updated_On AS PreviousRecordTimeStamp,
           'employeeaddress' AS TableName,
           'Is_Latest' AS modifiedFieldName,
           CONVERT(VARCHAR, ISNULL(cemp.Is_Latest, hemp.Is_Latest)) AS CurrentfieldValue,
           CONVERT(VARCHAR, hemp.Is_Latest) AS PreviousfieldValue
    FROM #previousEffectiveDate_address p
        JOIN CapsPay.Eo_Eor_Employee_Address hemp
            ON hemp.Eor_Employee_Id = p.Eor_Employee_Id
               AND hemp.Updated_On = p.Updated_On
        JOIN #effectivedate_address e
            ON e.Eor_Employee_Id = p.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee_Address cemp
            ON cemp.Eor_Employee_Id = e.Eor_Employee_Id
               AND e.Updated_On = cemp.Updated_On
    WHERE (ISNULL(hemp.Is_Latest, '') != COALESCE(cemp.Is_Latest, hemp.Is_Latest, ''));

    SELECT DISTINCT
		   CONCAT('x-', SUBSTRING(ssn, 6, 4)) AS ssn,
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
    ORDER BY modifiedFieldName;
	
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

END;
