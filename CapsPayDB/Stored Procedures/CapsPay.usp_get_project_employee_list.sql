SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE [CapsPay].[usp_get_project_employee_list]
(
    @P_Client_Id BIGINT,
    @P_Project_Id INT,
    @P_Ssn VARCHAR(9),
    @P_First_Name VARCHAR(50),
    @P_Last_Name VARCHAR(50)
)
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

BEGIN
    BEGIN TRY

        DECLARE @i BIT = (CASE
                              WHEN @P_Ssn IS NOT NULL THEN
                                  1
                              WHEN @P_Project_Id IS NOT NULL THEN
                                  1
                              WHEN @P_Last_Name IS NOT NULL THEN
                                  1
                              WHEN @P_First_Name IS NOT NULL THEN
                                  1
                              ELSE
                                  0
                          END
                         );

        DECLARE @j BIT = (CASE
                              WHEN @P_Ssn IS NOT NULL
                                   AND (@P_Last_Name IS NOT NULL OR @P_First_Name IS NOT NULL)
                                   AND LEN(@P_Ssn) > 3 THEN
                                  1
                              ELSE
                                  0
                          END
                         );


        DECLARE @k BIT = (CASE
                              WHEN @P_Ssn IS NOT NULL
                                   AND ( @P_Last_Name IS NULL OR @P_First_Name IS NULL)
                                   AND LEN(@P_Ssn) > 4 THEN
                                  1
                              ELSE
                                  0
                          END
                         );


        SELECT DISTINCT
               clemp.Eor_Employee_Id AS eorEmployeeId,
               cl.Eor_Id AS eorId,
               RIGHT(clemp.Ssn, 4) AS last4Ssn,
               clemp.First_Name AS firstName,
               clemp.Last_Name AS lastName,
               emp.Employee_Type_Id AS employeeTypeId,
               projemp.Project_Id AS projectId,
               MAX(ps.Pay_Date) AS lastPayDate,
			   emp_type.Employee_Type AS employeeType,
			   eor.Corp_Name AS corpName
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
				   JOIN CapsPay.Aa_Employee_Type emp_type
				   ON emp_type.Employee_Type_Id = emp.Employee_Type_Id AND emp_type.Is_Deleted = 0
				LEFT  JOIN CapsPay.vi_interface_employee eor
				   ON eor.Eor_Employee_Id = emp.Eor_Employee_Id and emp_type.is_deleted = 0
            JOIN CapsPay.Ps_Pay_Sheet ps
                ON ps.Eor_Employee_Id = clemp.Eor_Employee_Id
                   AND ps.Is_Deleted = 0
        WHERE projemp.Is_Deleted = 0
              AND cl.Client_Id = @P_Client_Id
              AND
              (
                  @i = 0
                  OR (
                         @P_Project_Id IS NULL
                         OR projemp.Project_Id = @P_Project_Id
                     )
                     AND
                     (
                         @P_First_Name IS NULL
                         OR (clemp.First_Name LIKE CONCAT('%', @P_First_Name, '%'))
                     )
                     AND
                     (
                         @P_Last_Name IS NULL
                         OR (clemp.Last_Name LIKE CONCAT('%', @P_Last_Name, '%'))
                     )
                     AND
                     (
                         @j = 0
                         OR
                         (
                             clemp.Last_Name LIKE CONCAT('%', @P_Last_Name, '%') 
                             AND RIGHT(clemp.Ssn, 4) = RIGHT(@P_Ssn, 4)
								 OR
                             clemp.First_Name LIKE CONCAT('%', @P_First_Name, '%') 
                             AND RIGHT(clemp.Ssn, 4) = RIGHT(@P_Ssn, 4)
                         )
                     )
                     AND
                     (
                         @k = 0
                         OR (clemp.Ssn = @P_Ssn)
                     )
              )
        GROUP BY RIGHT(clemp.Ssn, 4),
                 clemp.Eor_Employee_Id,
                 cl.Eor_Id,
                 clemp.First_Name,
                 clemp.Last_Name,
                 emp.Employee_Type_Id,
                 projemp.Project_Id,
				 emp_type.Employee_Type,
				 Corp_Name;

    END TRY
    BEGIN CATCH
        THROW;
    END CATCH;
END;

GO


