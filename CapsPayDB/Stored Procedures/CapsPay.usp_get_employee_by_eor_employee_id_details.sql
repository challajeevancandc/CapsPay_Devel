SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE [CapsPay].[usp_get_employee_by_eor_employee_id_details]
(
    @P_Eor_Employee_Id INT,
    @P_Client_Id BIGINT,
    @P_Ssn VARCHAR(10)
)
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

BEGIN
    BEGIN TRY

        IF ISNULL(@P_Eor_Employee_Id, 0) = 0
           AND ISNULL(@P_Client_Id, 0) = 0
           AND ISNULL(@P_Ssn, '') = ''
        BEGIN
            RETURN;
        END;


        SELECT DISTINCT
               clemp.First_Name AS firstName,
               clemp.Last_Name AS lastName,
               RIGHT(clemp.Ssn, 4) AS last4Ssn,
               empType.Employee_Type AS employeeType,
               emp.Employee_Type_Id AS employeeTypeId,
               cl.Eor_Id AS eorId
        FROM CapsPay.Em_Employee clemp
            JOIN CapsPay.Cl_Client cl
                ON cl.Client_Id = clemp.Client_Id
                   AND cl.Is_Deleted = 0
            LEFT JOIN CapsPay.Eo_Eor_Employee emp
                ON emp.Eor_Employee_Id = clemp.Eor_Employee_Id
                   AND emp.Is_Deleted = 0
            JOIN CapsPay.Aa_Employee_Type empType
                ON empType.Employee_Type_Id = emp.Employee_Type_Id
                   AND empType.Is_Deleted = 0
        WHERE clemp.Is_Deleted = 0
              AND cl.Client_Id = @P_Client_Id
              AND clemp.Eor_Employee_Id = @P_Eor_Employee_Id
              AND RIGHT(clemp.Ssn, 4) = RIGHT(@P_Ssn, 4);
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH;
END;

GO


