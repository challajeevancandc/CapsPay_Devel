Create PROCEDURE CapsPay.usp_get_direct_deposit_data_fms
(@P_SSN VARCHAR(20))
WITH RECOMPILE
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN

    DECLARE @msg VARCHAR(100)
        =
            (
                SELECT TOP 1
                       msg
                FROM
                (
                    SELECT 'Your have a complex direct deposit setup, Please contact help desk for any modifications.' AS msg
                    FROM CapsPay.Eo_Eor_Employee_Master empm
                        JOIN CapsPay.Eo_Eor_Employee emp
                            ON emp.Eor_Employee_Master_Id = empm.Eor_Employee_Master_Id
                               AND emp.Is_Deleted = 0
                        JOIN CapsPay.Eo_Eor_Employee_Payment pay
                            ON pay.Eor_Employee_Id = emp.Eor_Employee_Id
                               AND pay.Is_Deleted = 0
                               AND emp.Status IN ('A','D')
                    WHERE empm.Is_Deleted = 0
                          AND ISNULL(emp.Employee_Type_Id, 0) in (1, 2)
                          AND pay.Split_By = 'F'
                          AND empm.SSN = @P_SSN
                          AND NOT EXISTS
                    (
                        SELECT 1
                        FROM CapsPay.Eo_Eor_Employee_Payment ipay
                        WHERE pay.Eor_Employee_Id = ipay.Eor_Employee_Id
						AND ipay.Is_Deleted=0
                              AND ISNULL(ipay.Limit_Amount, 0) = 0
                    )
                    UNION ALL
                    SELECT 'Your have a complex direct deposit setup, Please contact help desk for any modifications.' AS msg
                    FROM CapsPay.Eo_Eor_Employee_Master empm
                        JOIN CapsPay.Eo_Eor_Employee emp
                            ON emp.Eor_Employee_Master_Id = empm.Eor_Employee_Master_Id
                               AND emp.Is_Deleted = 0
                        JOIN CapsPay.Eo_Eor_Employee_Payment pay
                            ON pay.Eor_Employee_Id = emp.Eor_Employee_Id
                               AND pay.Is_Deleted = 0
                               AND emp.Status IN ('A','D')
                    WHERE empm.Is_Deleted = 0
                          AND ISNULL(emp.Employee_Type_Id, 0) in (1, 2)
                          AND empm.SSN = @P_SSN
                    GROUP BY empm.SSN,
                             empm.First_Name,
                             empm.Last_Name,
                             emp.Eor_Employee_Id
                    HAVING COUNT(pay.Eor_Employee_Payment_Id) > 3
                ) AS a
            );
    SELECT DISTINCT
           RANK() OVER (Partition by eo.employee_type_id ORDER BY ePay.Sequence ASC) AS sequence,
           ePay.Bank_Name AS bankName,
           ePay.Bank_Route AS bankRoute,
           ePay.Acct_Type AS accountType,
           ePay.Bank_Acct AS bankAccount,
           ISNULL(ePay.Limit_Amount, 0) AS limitAmount,
           ISNULL(ePay.Percent_Amount, 0) AS percentAmount,
           ISNULL(ePay.Is_Paperless_Check_Stub, 0) AS isPaperlessCheckStub,
		  -- CONVERT(BIT,1) AS isDirectDeposit,
		  CONVERT(BIT,ISNULL(eo.Is_Direct_Deposit,0)) AS isDirectDeposit,
           ePay.Split_By AS splitBy,
           IIF(@msg IS NOT NULL, 1, 0) AS isComplex,
		   IIF(eo.Employee_Type_Id=1,'I',IIF(eo.Employee_Type_Id=2,'C','O')) as forCorps
    FROM CapsPay.Eo_Eor_Employee_Master empm
        INNER JOIN CapsPay.Eo_Eor_Employee eo
            ON eo.Eor_Employee_Master_Id = empm.Eor_Employee_Master_Id
               AND eo.Is_Deleted = 0
        INNER JOIN CapsPay.Eo_Eor_Employee_Payment ePay
            ON eo.Eor_Employee_Id = ePay.Eor_Employee_Id
               AND ePay.Is_Deleted = 0
        INNER JOIN CapsPay.Aa_Employee_Type emptype
            ON emptype.Employee_Type_Id = eo.Employee_Type_Id
               AND emptype.Is_Deleted = 0
    WHERE ePay.Is_Deleted = 0
          AND eo.Status IN ('A','D')
		  AND eo.Employee_Type_Id in (1,2)
          AND empm.SSN = @P_SSN
		  AND ISNULL(eo.Is_Direct_Deposit,0)=1;
END;