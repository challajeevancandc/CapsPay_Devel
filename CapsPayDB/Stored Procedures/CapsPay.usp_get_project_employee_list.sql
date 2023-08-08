SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE [CapsPay].[usp_get_project_employee_list]
(
    @P_Project_Id INT,
    @P_Ssn VARCHAR(9),
    @P_First_Name VARCHAR(50),
    @P_Last_Name VARCHAR(50),
    @P_Last4SSN VARCHAR(4)
)
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

BEGIN
    BEGIN TRY

        DECLARE @i BIT = (CASE
                              WHEN @P_Ssn IS NOT NULL THEN
                                  1
                              WHEN @P_Last_Name IS NOT NULL
                                   AND @P_First_Name IS NOT NULL THEN
                                  1
                              WHEN @P_Last_Name IS NOT NULL
                                   AND @P_Last4SSN IS NOT NULL THEN
                                  1
                              ELSE
                                  0
                          END
                         );



        SELECT DISTINCT
               clemp.Eor_Employee_Id AS eoremployeeId,
               cl.Eor_Id AS eorId,
               RIGHT(clemp.Ssn, 4) AS last4ssn,
               clemp.First_Name AS firstName,
               clemp.Last_Name AS lastName,
               emp.Employee_Type_Id AS employeeTypeId
        FROM CapsPay.Em_Project_Employee projemp
            JOIN CapsPay.Em_Employee clemp
                ON clemp.Employee_Id = projemp.Employee_Id
                   AND clemp.Is_Deleted = 0
            JOIN CapsPay.Cl_Client cl
                ON cl.Client_Id = clemp.Client_Id
                   AND cl.Is_Deleted = 0
            LEFT JOIN CapsPay.Eo_Eor_Employee emp
                ON emp.Eor_Employee_Id = clemp.Eor_Employee_Id
                   AND emp.Is_Deleted = 0
        WHERE projemp.Is_Deleted = 0
              AND projemp.Project_Id = @P_Project_Id
              AND
              (
                  @i = 0
                  OR (
                         @P_Ssn IS NULL
                         OR clemp.Ssn = @P_Ssn
                     ) --ssn
                     AND
                     (
                         @P_First_Name IS NULL
                         OR
                         (
                             clemp.First_Name = @P_First_Name
                             AND clemp.Last_Name = @P_Last_Name
                         )
                     )
                     AND
                     (
                         @P_Last_Name IS NULL
                         OR
                         (
                             clemp.First_Name = @P_First_Name
                             AND clemp.Last_Name = @P_Last_Name
                         )
                     )
                     AND
                     (
                         @P_Last4SSN IS NULL
                         OR
                         (
                             clemp.Last_Name = @P_Last_Name
                             AND RIGHT(Ssn, 4) = @P_Last4SSN
                         )
                     )
                     AND
                     (
                         @P_Last_Name IS NULL
                         OR
                         (
                             clemp.Last_Name = @P_Last_Name
                             AND RIGHT(Ssn, 4) = @P_Last4SSN
                         )
                     )
              );

    END TRY
    BEGIN CATCH
        THROW;
    END CATCH;
END;

GO


