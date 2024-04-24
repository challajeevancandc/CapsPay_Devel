SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE [CapsPay].[usp_get_employee_by_eor_employee_id_details] 
(
    @P_Eor_Employee_Id INT,
    @P_Client_Id BIGINT,
    @P_last4SSN VARCHAR(10)
)
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

BEGIN
    BEGIN TRY
        SELECT DISTINCT
               clemp.First_Name AS firstName,
               clemp.Last_Name AS lastName,
               clemp.Ssn AS ssn,
               empType.Employee_Type AS employeeType,
               emp.Employee_Type_Id AS employeeTypeId,
               emp.Eor_Id AS eorId,
			   IIF(emp.Employee_Type_Id = 2, eorloc.Corp_Name, NULL) AS corpName
        FROM CapsPay.Em_Employee clemp
            JOIN CapsPay.Eo_Eor_Employee emp
                ON emp.Eor_Employee_Id = clemp.Eor_Employee_Id
                   AND emp.Is_Deleted = 0
            JOIN CapsPay.Aa_Employee_Type empType
                ON empType.Employee_Type_Id = emp.Employee_Type_Id
                   AND empType.Is_Deleted = 0
				  LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp eorloc
				  ON eorloc.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id AND eorloc.Is_Deleted = 0
        WHERE clemp.Is_Deleted = 0
              AND clemp.Client_Id = @P_Client_Id
              AND clemp.Eor_Employee_Id = @P_Eor_Employee_Id
              AND (RIGHT(clemp.Ssn, 4) = RIGHT(@P_last4SSN,4) OR @P_last4SSN IS NULL);
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH;
END;