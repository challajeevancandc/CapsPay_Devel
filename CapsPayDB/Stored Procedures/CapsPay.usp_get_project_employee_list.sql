SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE [CapsPay].[usp_get_project_employee_list]
(
    @P_Client_Id BIGINT,
    @P_Project_Id INT,
    @P_last4SSN VARCHAR(9),
    @P_First_Name VARCHAR(50),
    @P_Last_Name VARCHAR(50)
)
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

BEGIN
    BEGIN TRY

	DROP TABLE IF EXISTS #tmp
        CREATE TABLE #tmp
        (
            eorEmployeeId INT,
            eorId TINYINT NOT NULL,
            ssn VARCHAR(20) null,
            firstName VARCHAR(50) null,
            lastName VARCHAR(50) NULL,
            employeeTypeId SMALLINT NOT null,
            projectId INT null,
            employeeType VARCHAR(5) NULL,
            corpName VARCHAR(45) NULL,
			fedId VARCHAR(11) NULL,
            lastPaidDate DATE NULL
        );

        INSERT INTO #tmp
        (
            eorEmployeeId,
            eorId,
            ssn,
            firstName,
            lastName,
            employeeTypeId,
            projectId,
            employeeType,
            corpName,
			fedId
        )
        SELECT DISTINCT
               clemp.Eor_Employee_Id AS eorEmployeeId,
               cl.Eor_Id AS eorId,
               clemp.Ssn AS ssn,
               clemp.First_Name AS firstName,
               clemp.Last_Name AS lastName,
               emp.Employee_Type_Id AS employeeTypeId,
               projemp.Project_Id AS projectId,
               emp_type.Employee_Type AS employeeType,
               IIF(emp.Employee_Type_Id = 2, loccorp.Corp_Name, NULL) AS corpName,
			   IIF(emp.Employee_Type_Id = 2, loccorp.Fed_Id, NULL) AS fedId			   
        FROM CapsPay.Em_Project_Employee projemp
            JOIN CapsPay.Em_Employee clemp
                ON clemp.Employee_Id = projemp.Employee_Id
                   AND clemp.Is_Deleted = 0
            JOIN CapsPay.Cl_Client cl
                ON cl.Client_Id = clemp.Client_Id
                   AND cl.Is_Deleted = 0
            JOIN CapsPay.Eo_Eor_Employee emp
                ON emp.Eor_Employee_Id = clemp.Eor_Employee_Id
                   AND emp.Is_Deleted = 0
            JOIN CapsPay.Aa_Employee_Type emp_type
                ON emp_type.Employee_Type_Id = emp.Employee_Type_Id
                   AND emp_type.Is_Deleted = 0
            LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp loccorp
                ON loccorp.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id
                   AND loccorp.Is_Deleted = 0
        WHERE projemp.Is_Deleted = 0
              AND cl.Client_Id = @P_Client_Id
              AND
              (
                  @P_Project_Id IS NULL
                  OR projemp.Project_Id = @P_Project_Id
              )
              AND (clemp.Ssn LIKE CONCAT('%', @P_last4SSN))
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
			  AND EXISTS(
			  SELECT 1 
			  FROM CapsPay.Eo_Eor_Employee em
			  WHERE em.Eor_Employee_Id=emp.Eor_Employee_Id
			  AND em.Status IN ('A','D','P')
			  );

        DROP TABLE IF EXISTS #lastPaidDate;
        SELECT t.eorEmployeeId,
               MAX(ps.Pay_Date) AS lastPaidDate
        INTO #lastPaidDate
        FROM #tmp t
            JOIN CapsPay.Ps_Pay_Sheet ps
                ON t.eorEmployeeId = ps.Eor_Employee_Id
                   AND ps.Is_Deleted = 0
            JOIN CapsPay.Pr_Invoice_Group ig
                ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                   AND ig.Is_Deleted = 0
                   AND ig.Client_Id = @P_Client_Id
        GROUP BY t.eorEmployeeId;

        UPDATE t
        SET t.lastPaidDate = lp.lastPaidDate
        FROM #tmp t
            JOIN #lastPaidDate lp
                ON lp.eorEmployeeId = t.eorEmployeeId;

        SELECT t.eorEmployeeId,
               t.eorId,
               t.ssn,
               t.firstName,
               t.lastName,
               t.employeeTypeId,
               t.projectId,
               t.employeeType,
               t.corpName,
			   t.fedId,
               t.lastPaidDate
        FROM #tmp t;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH;
END;

GO
