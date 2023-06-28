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
               cpinp.Created_On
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
               ISNULL(hemp.Updated_On, emp.Updated_On) AS Updated_On
        INTO #effectivedate
        FROM #tmp t
            JOIN CapsPay.Eo_Eor_Employee emp
                ON emp.Eor_Employee_Id = t.eor_employee_id
            LEFT JOIN HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = t.eor_employee_id
                   AND CONVERT(DATE, t.Created_On) = ISNULL(
                                                               CONVERT(DATE, hemp.Updated_On),
                                                               CONVERT(DATE, emp.Updated_On)
                                                           );

        --SELECT TOP 20
        --       *
        --FROM #effectivedate



        --doubt
        DROP TABLE IF EXISTS #previousEffectiveDate;
        SELECT t.Eor_Employee_Id,
               MAX(ISNULL(hemp.Updated_On, emp.Updated_On)) AS Updated_On
        INTO #previousEffectiveDate
        FROM #effectivedate t
            JOIN CapsPay.Eo_Eor_Employee emp
                ON emp.Eor_Employee_Id = t.Eor_Employee_Id
            LEFT JOIN HIST.Eo_Eor_Employee hemp
                ON hemp.Eor_Employee_Id = t.Eor_Employee_Id
        WHERE t.Updated_On > ISNULL(hemp.Updated_On, emp.Updated_On)
        GROUP BY t.Eor_Employee_Id;



        DROP TABLE IF EXISTS #modifications;
        CREATE TABLE #modifications
        (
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
            eorEmployeeId,
            currentRecordTimeStamp,
            PreviousRecordTimeStamp,
            TableName,
            modifiedFieldName,
            CurrentfieldValue,
            PreviousfieldValue
        )
        SELECT p.Eor_Employee_Id AS eorEmployeeId,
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
        SELECT p.Eor_Employee_Id AS eorEmployeeId,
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
        SELECT p.Eor_Employee_Id AS eorEmployeeId,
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
        SELECT p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'employee' AS TableName,
               'STATUS' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Status, hcemp.Status, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hcemp.Status, '')) AS PreviousfieldValue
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
        SELECT p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'employee' AS TableName,
               'Pay_Frequency' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Pay_Frequency, hcemp.Pay_Frequency, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hcemp.Pay_Frequency, '')) AS PreviousfieldValue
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
        SELECT p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'employee' AS TableName,
               'Eor_Hire_Date' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Eor_Hire_Date, hcemp.Eor_Hire_Date, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hcemp.Eor_Hire_Date, '')) AS PreviousfieldValue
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
        SELECT p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'employee' AS TableName,
               'Is_Pay_To_Agent' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Is_Pay_To_Agent, hcemp.Is_Pay_To_Agent, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hcemp.Is_Pay_To_Agent, '')) AS PreviousfieldValue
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
        SELECT p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'employee' AS TableName,
               'Is_Direct_Deposit' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Is_Direct_Deposit, hcemp.Is_Direct_Deposit, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hcemp.Is_Direct_Deposit, '')) AS PreviousfieldValue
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
        SELECT p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'employee' AS TableName,
               'Is_Expense_On_Sep_Check' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Is_Expense_On_Sep_Check, hcemp.Is_Expense_On_Sep_Check, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hcemp.Is_Expense_On_Sep_Check, '')) AS PreviousfieldValue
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
        SELECT p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'employee' AS TableName,
               'Agent_Id' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Agent_Id, hcemp.Agent_Id, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hcemp.Agent_Id, '')) AS PreviousfieldValue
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
        SELECT p.Eor_Employee_Id AS eorEmployeeId,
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
        SELECT p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'employee' AS TableName,
               'Term_Date' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Term_Date, hcemp.Term_Date, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hcemp.Term_Date, '')) AS PreviousfieldValue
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
        SELECT p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'employee' AS TableName,
               'Warning_Message' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Warning_Message, hcemp.Warning_Message, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hcemp.Warning_Message, '')) AS PreviousfieldValue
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
        SELECT p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'employee' AS TableName,
               'Check_Memo' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Check_Memo, hcemp.Check_Memo, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hcemp.Check_Memo, '')) AS PreviousfieldValue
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
        SELECT p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'employee' AS TableName,
               'Is_Deleted' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Is_Deleted, hcemp.Is_Deleted, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hcemp.Is_Deleted, '')) AS PreviousfieldValue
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
        SELECT p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'employee' AS TableName,
               'Nra_Expiry_Date' AS modifiedFieldName,
               ISNULL(CONVERT(VARCHAR, ISNULL(cemp.Nra_Expiry_Date, hcemp.Nra_Expiry_Date)), '') AS CurrentfieldValue,
               CONVERT(VARCHAR, ISNULL(hcemp.Nra_Expiry_Date, '')) AS PreviousfieldValue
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
        SELECT p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'employee' AS TableName,
               'Eor_Employee_Master_Id' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Eor_Employee_Master_Id, hcemp.Eor_Employee_Master_Id, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hcemp.Eor_Employee_Master_Id, '')) AS PreviousfieldValue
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
        SELECT p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'employee' AS TableName,
               'SOURCE' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Source, hcemp.Source, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hcemp.Source, '')) AS PreviousfieldValue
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
        SELECT p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'employee' AS TableName,
               'Is_Completed_I9_Received' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Is_Completed_I9_Received, hcemp.Is_Completed_I9_Received, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hcemp.Is_Completed_I9_Received, '')) AS PreviousfieldValue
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
        WHERE ISNULL(hemp.Is_Completed_I9_Received, '') != COALESCE(
                                                                       cemp.Is_Completed_I9_Received,
                                                                       hcemp.Is_Completed_I9_Received,
                                                                       ''
                                                                   )
        UNION ALL
        SELECT p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'employee' AS TableName,
               'Is_W9_Received' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Is_W9_Received, hcemp.Is_W9_Received, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hcemp.Is_W9_Received, '')) AS PreviousfieldValue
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
        SELECT p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'employee' AS TableName,
               'Last_W9_Verified_Date' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Last_W9_Verified_Date, hcemp.Last_W9_Verified_Date, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hcemp.Last_W9_Verified_Date, '')) AS PreviousfieldValue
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
        SELECT p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'employee' AS TableName,
               'Is_LOI_Received' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Is_LOI_Received, hcemp.Is_LOI_Received, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hcemp.Is_LOI_Received, '')) AS PreviousfieldValue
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
        SELECT p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'employee' AS TableName,
               'LOI_Received_Date' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.LOI_Received_Date, hcemp.LOI_Received_Date, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hcemp.LOI_Received_Date, '')) AS PreviousfieldValue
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
        SELECT p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'employee' AS TableName,
               'LOI_Expiry_Date' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.LOI_Expiry_Date, hcemp.LOI_Expiry_Date, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hcemp.LOI_Expiry_Date, '')) AS PreviousfieldValue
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
        SELECT p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'employee' AS TableName,
               'LOI_Updated_By' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.LOI_Updated_By, hcemp.LOI_Updated_By, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hcemp.LOI_Updated_By, '')) AS PreviousfieldValue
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
        SELECT p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'employee' AS TableName,
               'LOI_Updated_On' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.LOI_Updated_On, hcemp.LOI_Updated_On, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hcemp.LOI_Updated_On, '')) AS PreviousfieldValue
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
        SELECT p.Eor_Employee_Id AS eorEmployeeId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'employee' AS TableName,
               'Corporation_Type_Id' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Corporation_Type_Id, hcemp.Corporation_Type_Id, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hcemp.Corporation_Type_Id, '')) AS PreviousfieldValue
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

        SELECT TOP 20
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
               cpinp.Created_On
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
               ISNULL(hemp.Updated_On, emp.Updated_On) AS Updated_On
        INTO #effectivedate_master
        FROM #tmp_master t
            INNER JOIN CapsPay.Eo_Eor_Employee em
                ON em.Eor_Employee_Master_Id = t.Eor_Employee_Master_Id
            JOIN CapsPay.Eo_Eor_Employee_Master emp
                ON emp.Eor_Employee_Master_Id = em.Eor_Employee_Master_Id
            LEFT JOIN HIST.Eo_Eor_Employee_Master hemp
                ON hemp.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                   AND CONVERT(DATE, t.Created_On) = ISNULL(
                                                               CONVERT(DATE, hemp.Updated_On),
                                                               CONVERT(DATE, emp.Updated_On)
                                                           );

        --SELECT TOP 20
        --       *
        --FROM #effectivedate_master



        --doubt
        DROP TABLE IF EXISTS #previousEffectiveDate_master;
        SELECT t.Eor_Employee_Master_Id,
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
        GROUP BY t.Eor_Employee_Master_Id;

        DROP TABLE IF EXISTS #modifications_master;
        CREATE TABLE #modifications_master
        (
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
            eorEmployeeMasterId,
            currentRecordTimeStamp,
            PreviousRecordTimeStamp,
            TableName,
            modifiedFieldName,
            CurrentfieldValue,
            PreviousfieldValue
        )
        SELECT p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'employeeMaster' AS TableName,
               'Last_Name' AS modifiedFieldName,
               cemp.Last_Name,
               hcemp.Last_Name
        --CONVERT(VARCHAR, ISNULL(cemp.Last_Name, hcemp.Last_Name)) AS CurrentfieldValue,
        --CONVERT(VARCHAR, hemp.Last_Name) AS PreviousfieldValue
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
        WHERE CONVERT(VARCHAR, ISNULL(hemp.Last_Name, '')) != CONVERT(
                                                                         VARCHAR,
                                                                         COALESCE(cemp.Last_Name, hcemp.Last_Name, '')
                                                                     )
        UNION ALL
        SELECT p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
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
        WHERE CONVERT(VARCHAR, ISNULL(hemp.First_Name, '')) != CONVERT(
                                                                          VARCHAR,
                                                                          COALESCE(
                                                                                      cemp.First_Name,
                                                                                      hcemp.First_Name,
                                                                                      ''
                                                                                  )
                                                                      )
        UNION ALL
        SELECT p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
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
        WHERE CONVERT(VARCHAR, ISNULL(hemp.Middle_Initial, '')) != CONVERT(
                                                                              VARCHAR,
                                                                              COALESCE(
                                                                                          cemp.Middle_Initial,
                                                                                          hcemp.Middle_Initial,
                                                                                          ''
                                                                                      )
                                                                          )
        UNION ALL
        SELECT p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'employeeMaster' AS TableName,
               'SSN' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.SSN, hcemp.SSN, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hcemp.SSN, '')) AS PreviousfieldValue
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
        WHERE ISNULL(hemp.SSN, '') != COALESCE(cemp.SSN, hcemp.SSN, '')
        UNION ALL
        SELECT p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'employeeMaster' AS TableName,
               'Gender' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Gender, hcemp.Gender, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hcemp.Gender, '')) AS PreviousfieldValue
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
        WHERE ISNULL(hemp.Gender, '') != COALESCE(cemp.Gender, hcemp.Gender, '')
        UNION ALL
        SELECT p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'employeeMaster' AS TableName,
               'Ethnicity' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Ethnicity, hcemp.Ethnicity, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hcemp.Ethnicity, '')) AS PreviousfieldValue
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
        WHERE ISNULL(hemp.Ethnicity, '') != COALESCE(cemp.Ethnicity, hcemp.Ethnicity, '')
        UNION ALL
        SELECT p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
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
        WHERE ISNULL(hemp.Citizen_Status, '') != COALESCE(cemp.Citizen_Status, hcemp.Citizen_Status, '')
        UNION ALL
        SELECT p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'employeeMaster' AS TableName,
               'Birth_Date' AS modifiedFieldName,
               --cemp.Birth_Date, hcemp.Birth_Date
               CONVERT(VARCHAR, COALESCE(cemp.Birth_Date, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hcemp.Birth_Date, '')) AS PreviousfieldValue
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
        WHERE ISNULL(hemp.Birth_Date, '') != COALESCE(cemp.Birth_Date, hcemp.Birth_Date, '')
        UNION ALL
        SELECT p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'employeeMaster' AS TableName,
               'Email' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Email, hcemp.Email, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hcemp.Email, '')) AS PreviousfieldValue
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
        WHERE ISNULL(hemp.Email, '') != COALESCE(cemp.Email, hcemp.Email, '')
        UNION ALL
        SELECT p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'employeeMaster' AS TableName,
               'Phone1' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Phone1, hcemp.Phone1, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hcemp.Phone1, '')) AS PreviousfieldValue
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
        WHERE ISNULL(hemp.Phone1, '') != COALESCE(cemp.Phone1, hcemp.Phone1, '')
        UNION ALL
        SELECT p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'employeeMaster' AS TableName,
               'Phone2' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Phone2, hcemp.Phone2, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hcemp.Phone2, '')) AS PreviousfieldValue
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
        WHERE ISNULL(hemp.Phone2, '') != COALESCE(cemp.Phone2, hcemp.Phone2, '')
        UNION ALL
        SELECT p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'employeeMaster' AS TableName,
               'Home_Venue' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Home_Venue, hcemp.Home_Venue, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hcemp.Home_Venue, '')) AS PreviousfieldValue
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
        WHERE ISNULL(hemp.Home_Venue, '') != COALESCE(cemp.Home_Venue, hcemp.Home_Venue, '')
        UNION ALL
        SELECT p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'employeeMaster' AS TableName,
               'Home_Division' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Home_Division, hcemp.Home_Division, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hcemp.Home_Division, '')) AS PreviousfieldValue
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
        WHERE ISNULL(hemp.Home_Division, '') != COALESCE(cemp.Home_Division, hcemp.Home_Division, '')
        UNION ALL
        SELECT p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'employeeMaster' AS TableName,
               'Home_Department' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Home_Department, hcemp.Home_Department, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hcemp.Home_Department, '')) AS PreviousfieldValue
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
        WHERE ISNULL(hemp.Home_Department, '') != COALESCE(cemp.Home_Department, hcemp.Home_Department, '')
        UNION ALL
        SELECT p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'employeeMaster' AS TableName,
               'Is_Ssn_Verified' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Is_Ssn_Verified, hcemp.Is_Ssn_Verified, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hcemp.Is_Ssn_Verified, '')) AS PreviousfieldValue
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
        WHERE ISNULL(hemp.Is_Ssn_Verified, '') != COALESCE(cemp.Is_Ssn_Verified, hcemp.Is_Ssn_Verified, '')
        UNION ALL
        SELECT p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'employeeMaster' AS TableName,
               'Is_Deleted' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Is_Deleted, hcemp.Is_Deleted, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hcemp.Is_Deleted, '')) AS PreviousfieldValue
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
        WHERE ISNULL(hemp.Is_Deleted, '') != COALESCE(cemp.Is_Deleted, hcemp.Is_Deleted, '')
        --UNION ALL
        --SELECT p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
        --       ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
        --       p.Updated_On AS PreviousRecordTimeStamp,
        --       'employeeMaster' AS TableName,
        --       'Update_Count' AS modifiedFieldName,
        --       CONVERT(VARCHAR, COALESCE(cemp.Update_Count, hcemp.Update_Count, '')) AS CurrentfieldValue,
        --       CONVERT(VARCHAR, COALESCE(hcemp.Update_Count, '')) AS PreviousfieldValue
        --FROM #previousEffectiveDate_master p
        --    JOIN HIST.Eo_Eor_Employee_Master hemp
        --        ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
        --           AND hemp.Updated_On = p.Updated_On
        --    JOIN #effectivedate_master e
        --        ON e.Eor_Employee_Master_Id= p.Eor_Employee_Master_Id
        --    LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
        --        ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
        --           AND e.Updated_On = cemp.Updated_On
        --    LEFT JOIN HIST.Eo_Eor_Employee_Master hcemp
        --        ON hcemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
        --           AND e.Updated_On = hcemp.Updated_On
        --WHERE ISNULL(hemp.Update_Count, '') != COALESCE(cemp.Update_Count, hcemp.Update_Count, '')

        UNION ALL
        SELECT p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'employeeMaster' AS TableName,
               'Created_On' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Created_On, hcemp.Created_On, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hcemp.Created_On, '')) AS PreviousfieldValue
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
        WHERE ISNULL(hemp.Created_On, '') != COALESCE(cemp.Created_On, hcemp.Created_On, '')

        --UNION ALL
        --SELECT p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
        --       ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
        --       p.Updated_On AS PreviousRecordTimeStamp,
        --       'employeeMaster' AS TableName,
        --       'Updated_On' AS modifiedFieldName,
        --       CONVERT(VARCHAR, COALESCE(cemp.Updated_On, hcemp.Updated_On, '')) AS CurrentfieldValue,
        --       CONVERT(VARCHAR, COALESCE(hcemp.Updated_On, '')) AS PreviousfieldValue
        --FROM #previousEffectiveDate_master p
        --    JOIN HIST.Eo_Eor_Employee_Master hemp
        --        ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
        --           AND hemp.Updated_On = p.Updated_On
        --    JOIN #effectivedate_master e
        --        ON e.Eor_Employee_Master_Id= p.Eor_Employee_Master_Id
        --    LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
        --        ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
        --           AND e.Updated_On = cemp.Updated_On
        --    LEFT JOIN HIST.Eo_Eor_Employee_Master hcemp
        --        ON hcemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
        --           AND e.Updated_On = hcemp.Updated_On
        --WHERE ISNULL(hemp.Updated_On, '') != COALESCE(cemp.Updated_On, hcemp.Updated_On, '')

        UNION ALL
        SELECT p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'employeeMaster' AS TableName,
               'Updated_By' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Updated_By, hcemp.Updated_By, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hcemp.Updated_By, '')) AS PreviousfieldValue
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
        WHERE ISNULL(hemp.Updated_By, '') != COALESCE(cemp.Updated_By, hcemp.Updated_By, '')
        UNION ALL
        SELECT p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'employeeMaster' AS TableName,
               'alternate_employee_id' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.alternate_employee_id, hcemp.alternate_employee_id, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hcemp.alternate_employee_id, '')) AS PreviousfieldValue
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
        WHERE ISNULL(hemp.alternate_employee_id, '') != COALESCE(
                                                                    cemp.alternate_employee_id,
                                                                    hcemp.alternate_employee_id,
                                                                    ''
                                                                )
        UNION ALL
        SELECT p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'employeeMaster' AS TableName,
               'Paystub_Notification_Opt_In' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Paystub_Notification_Opt_In, hcemp.Paystub_Notification_Opt_In, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hcemp.Paystub_Notification_Opt_In, '')) AS PreviousfieldValue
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
        WHERE ISNULL(hemp.Paystub_Notification_Opt_In, '') != COALESCE(
                                                                          cemp.Paystub_Notification_Opt_In,
                                                                          hcemp.Paystub_Notification_Opt_In,
                                                                          ''
                                                                      )

        --   UNION ALL
        --    SELECT p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
        --          ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
        --          p.Updated_On AS PreviousRecordTimeStamp,
        --          'employeeMaster' AS TableName,
        --          'Valid_From' AS modifiedFieldName,
        --          CONVERT(VARCHAR, COALESCE(cemp.Valid_From, hcemp.Valid_From, '')) AS CurrentfieldValue,
        --          CONVERT(VARCHAR, COALESCE(hcemp.Valid_From, '')) AS PreviousfieldValue
        --   FROM #previousEffectiveDate_master p
        --       JOIN HIST.Eo_Eor_Employee_Master hemp
        --           ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
        --              AND hemp.Updated_On = p.Updated_On
        --       JOIN #effectivedate_master e
        --           ON e.Eor_Employee_Master_Id= p.Eor_Employee_Master_Id
        --       LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
        --           ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
        --              AND e.Updated_On = cemp.Updated_On
        --       LEFT JOIN HIST.Eo_Eor_Employee_Master hcemp
        --           ON hcemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
        --              AND e.Updated_On = hcemp.Updated_On
        --   WHERE ISNULL(hemp.Valid_From, '') != COALESCE(cemp.Valid_From, hcemp.Valid_From, '')

        --   UNION ALL
        --SELECT p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
        --          ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
        --          p.Updated_On AS PreviousRecordTimeStamp,
        --          'employeeMaster' AS TableName,
        --          'Valid_To' AS modifiedFieldName,
        --          CONVERT(VARCHAR, COALESCE(cemp.Valid_To, hcemp.Valid_To, '')) AS CurrentfieldValue,
        --          CONVERT(VARCHAR, COALESCE(hcemp.Valid_To, '')) AS PreviousfieldValue
        --   FROM #previousEffectiveDate_master p
        --       JOIN HIST.Eo_Eor_Employee_Master hemp
        --           ON hemp.Eor_Employee_Master_Id = p.Eor_Employee_Master_Id
        --              AND hemp.Updated_On = p.Updated_On
        --       JOIN #effectivedate_master e
        --           ON e.Eor_Employee_Master_Id= p.Eor_Employee_Master_Id
        --       LEFT JOIN CapsPay.Eo_Eor_Employee_Master cemp
        --           ON cemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
        --              AND e.Updated_On = cemp.Updated_On
        --       LEFT JOIN HIST.Eo_Eor_Employee_Master hcemp
        --           ON hcemp.Eor_Employee_Master_Id = e.Eor_Employee_Master_Id
        --              AND e.Updated_On = hcemp.Updated_On
        --   WHERE ISNULL(hemp.Valid_To, '') != COALESCE(cemp.Valid_To, hcemp.Valid_To, '')

        UNION ALL
        SELECT p.Eor_Employee_Master_Id AS eorEmployeeMasterId,
               ISNULL(cemp.Updated_On, hcemp.Updated_On) AS currentRecordTimeStamp,
               p.Updated_On AS PreviousRecordTimeStamp,
               'employeeMaster' AS TableName,
               'Is_Paperless_W2_Opt_In' AS modifiedFieldName,
               CONVERT(VARCHAR, COALESCE(cemp.Is_Paperless_W2_Opt_In, hcemp.Is_Paperless_W2_Opt_In, '')) AS CurrentfieldValue,
               CONVERT(VARCHAR, COALESCE(hcemp.Is_Paperless_W2_Opt_In, '')) AS PreviousfieldValue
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
        WHERE ISNULL(hemp.Is_Paperless_W2_Opt_In, '') != COALESCE(
                                                                     cemp.Is_Paperless_W2_Opt_In,
                                                                     hcemp.Is_Paperless_W2_Opt_In,
                                                                     ''
                                                                 );


        SELECT TOP 20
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

    DROP TABLE IF EXISTS #tmp;
    DROP TABLE IF EXISTS #effectivedate;
    DROP TABLE IF EXISTS #previousEffectiveDate;
    DROP TABLE IF EXISTS #modifications;
    DROP TABLE IF EXISTS #tmp_master;
    DROP TABLE IF EXISTS #effectivedate_master;
    DROP TABLE IF EXISTS #previousEffectiveDate_master;
    DROP TABLE IF EXISTS #modifications_master;

END;

