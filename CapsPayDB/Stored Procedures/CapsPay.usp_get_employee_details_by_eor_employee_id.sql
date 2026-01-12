SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE CapsPay.usp_get_employee_details_by_eor_employee_id
(
    @P_Client_Id INT,
    @P_Eor_Employee_Id INT,
    @P_Client_Employee_Alternate_Id INT,
	@P_Eor_Id INT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    BEGIN TRY
        BEGIN
            DROP TABLE IF EXISTS #tmp_employee_details;
            CREATE TABLE #tmp_employee_details
            (
                eorEmployeeId INT,
				employeeTypeId INT,
                clientEmployeeId INT,
                ssn VARCHAR(10),
                lastName VARCHAR(50),
                firstName VARCHAR(50),
				clientEmployeeAlternateId INT,
				country VARCHAR(10)
            );
            IF (ISNULL(@P_Eor_Employee_Id, 0) != 0)
            BEGIN
                INSERT INTO #tmp_employee_details
                (
                    eorEmployeeId,
					employeeTypeId,
                    ssn,
                    lastName,
                    firstName,
					country
                )
                SELECT DISTINCT
                       emp.Eor_Employee_Id AS eorEmployeeId,
					   emp.Employee_Type_Id AS employeeTypeId,
                       emp_m.SSN AS ssn,
                       emp_m.Last_Name AS lastName,
                       emp_m.First_Name AS firstName,
					   emp_add.Country AS country
                FROM CapsPay.Eo_Eor_Employee_Master emp_m
                    INNER JOIN CapsPay.Eo_Eor_Employee emp
                        ON emp.Eor_Employee_Master_Id = emp_m.Eor_Employee_Master_Id
                           AND emp.Is_Deleted = 0
					LEFT JOIN CapsPay.Eo_Eor_Employee_Address emp_add
						ON emp_add.Eor_Employee_Id = emp.Eor_Employee_Id
						   AND emp_add.Is_Latest = 1
						   AND emp_add.addr_type = 'P'
						   AND emp_add.Is_Deleted = 0
                WHERE emp_m.Is_Deleted = 0
					  AND emp.Eor_Id = @P_Eor_Id
                      AND emp.Eor_Employee_Id = @P_Eor_Employee_Id;

				UPDATE t
				SET t.clientEmployeeAlternateId = emp_cl.Client_Employee_Alternate_Id
				FROM #tmp_employee_details t
                JOIN CapsPay.Eo_Eor_Employee_Client emp_cl
                    ON emp_cl.Eor_Employee_Id = t.eorEmployeeId
                       AND emp_cl.Is_Deleted = 0
                       AND emp_cl.Client_Id = @P_Client_Id;


            END;
            ELSE
            BEGIN
                IF (ISNULL(@P_Client_Employee_Alternate_Id, 0) != 0)
                BEGIN
					INSERT INTO #tmp_employee_details
					(
						eorEmployeeId,
						employeeTypeId,
						ssn,
						lastName,
						firstName,
						clientEmployeeAlternateId,
						country
					)
                    SELECT DISTINCT
                           emp.Eor_Employee_Id AS eorEmployeeId,
						   emp.Employee_Type_Id AS employeeTypeId,
                           emp_m.SSN AS ssn,
                           emp_m.Last_Name AS lastName,
                           emp_m.First_Name AS firstName,
						   emp_cl.Client_Employee_Alternate_Id,
						   emp_add.Country AS country
                    FROM CapsPay.Eo_Eor_Employee_Client emp_cl
                        INNER JOIN CapsPay.Eo_Eor_Employee emp
                            ON emp.Eor_Employee_Id = emp_cl.Eor_Employee_Id
                               AND emp.Is_Deleted = 0
                        JOIN CapsPay.Eo_Eor_Employee_Master emp_m
                            ON emp_m.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                               AND emp_m.Is_Deleted = 0
						LEFT JOIN CapsPay.Eo_Eor_Employee_Address emp_add
							ON emp_add.Eor_Employee_Id = emp.Eor_Employee_Id
							   AND emp_add.Is_Latest = 1
							   AND emp_add.addr_type = 'P'
							   AND emp_add.Is_Deleted = 0
                    WHERE emp_cl.Is_Deleted = 0
						  AND emp.Eor_Id = @P_Eor_Id
                          AND emp_cl.Client_Employee_Alternate_Id = @P_Client_Employee_Alternate_Id
                          AND emp_cl.Client_Id = @P_Client_Id;

                END;
            END;

            UPDATE t
            SET t.clientEmployeeId = cl_emp.Employee_Id
            FROM #tmp_employee_details t
                JOIN CapsPay.Em_Employee cl_emp
                    ON cl_emp.Eor_Employee_Id = t.eorEmployeeId
                       AND cl_emp.Is_Deleted = 0
                       AND cl_emp.Client_Id = @P_Client_Id;

            SELECT *
            FROM #tmp_employee_details;
        END;
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000);
        DECLARE @ErrorSeverity INT;
        DECLARE @ErrorState INT;
        SET @ErrorMessage
            = CONCAT(
                        'Error occured in procedure ',
                        ISNULL(ERROR_PROCEDURE(), 'no sproc'),
                        ' at line number ',
                        ISNULL(ERROR_NUMBER(), '0'),
                        ' and error message is ',
                        ERROR_MESSAGE()
                    );
        SET @ErrorSeverity = ERROR_SEVERITY();
        SET @ErrorState = ERROR_STATE();
        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH;
END;