CREATE PROCEDURE CapsPay.usp_get_direct_deposit_data_fms
(@P_SSN VARCHAR(20))
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN
    SELECT DISTINCT
           ROW_NUMBER() OVER (ORDER BY ePay.Sequence ASC) AS sequence,
           ePay.Bank_Name AS bankName,
           ePay.Bank_Route AS bankRoute,
           ePay.Acct_Type AS accountType,
           ePay.Bank_Acct AS bankAccount,
           ISNULL(ePay.Limit_Amount,0) AS limitAmount,
           ISNULL(ePay.Percent_Amount,0) AS percentAmount,
           ISNULL(ePay.Is_Paperless_Check_Stub,0) AS isPaperlessCheckStub,
           ISNULL(eo.Is_Direct_Deposit,0) AS isDirectDeposit,
           ePay.Split_By AS splitBy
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
          AND eo.Status = 'A'
          AND ISNULL(emptype.Employee_Type, '') != 'CORP'
          AND empm.SSN = @P_SSN;
END;