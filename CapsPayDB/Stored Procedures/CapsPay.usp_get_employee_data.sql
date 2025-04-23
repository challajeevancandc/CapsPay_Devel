SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE CapsPay.usp_get_employee_data
    (
        @P_Eor_Id                TINYINT,
        @P_Full_SSN              VARCHAR(10),
        @P_Last_Name             VARCHAR(50),
        @P_Last_4_SSN            VARCHAR(5),
        @P_Client_Alternative_Id INT,
		@P_Client_Id			 INT
    )
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    BEGIN TRY
	SET @P_Full_SSN = ISNULL(@P_Full_SSN,'');
	SET @P_Last_4_SSN = ISNULL(@P_Last_4_SSN,'');
	SET @P_Last_Name = ISNULL(@P_Last_Name,'');

      SELECT  DISTINCT
                emp.Eor_Employee_Id                                                                      AS eorEmployeeId,
                emp_m.SSN                                                                                AS ssn,
                emp.[Status]                                                                             AS employeeStatus,
                emp.Eor_Loan_Out_Corp_Id                                                                 AS CorpId,
                emp_m.Last_Name                                                                          AS lastName,
                emp_m.First_Name                                                                         AS firstName,
                IIF(emp_m.Middle_Initial = '' OR emp_m.Middle_Initial = ' ', NULL, emp_m.Middle_Initial) AS middleInitial,
                emp_type.Employee_Type                                                                   AS employeeType,
                emp.Corporation_Type_Id                                                                  AS corpType,
                corp.Fed_Id                                                                              AS fedIdNumber,
				corp.Corp_Name																			 AS corpName
        FROM
                CapsPay.Eo_Eor_Employee_Master emp_m
            INNER JOIN
                CapsPay.Eo_Eor_Employee        emp
                    ON emp.Eor_Employee_Master_Id = emp_m.Eor_Employee_Master_Id
                       AND emp.Is_Deleted = 0
                       AND emp.Status IN (
                                             'A', 'D', 'P'
                                         )
            INNER JOIN
                CapsPay.Aa_Employee_Type       emp_type
                    ON emp_type.Employee_Type_Id = emp.Employee_Type_Id
                       AND emp_type.Is_Deleted = 0
                       AND emp_type.Employee_Type_Id IN (
                                                            1, 2
                                                        )
            LEFT JOIN
                CapsPay.Eo_Eor_Loan_Out_Corp   corp
                    ON corp.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id
                       AND corp.Is_Deleted = 0
			LEFT JOIN
                CapsPay.Eo_Eor_Employee_Client   emp_cl
                    ON emp_cl.Eor_Employee_Id = emp.Eor_Employee_Id
                       AND emp_cl.Is_Deleted = 0
        WHERE
                emp.Eor_Id = @P_Eor_Id
                AND emp_m.Is_Deleted = 0
                AND
                    (
                        @P_Full_SSN = ''
                        OR emp_m.SSN = @P_Full_SSN
                    )
                AND
                    (
                        (
                            @P_Last_4_SSN = ''
                            OR @P_Last_Name = ''
                        )
                        OR
                            (
                                RIGHT(emp_m.SSN, 4) = @P_Last_4_SSN
                                AND emp_m.Last_Name LIKE @P_Last_Name + '%'
                            )
                    )
                AND
					(
						(
                            @P_Client_Alternative_Id IS NULL
                            OR @P_Client_Id IS NULL
                        )
                        OR
                            (
                                emp_cl.Client_Employee_Alternate_Id = @P_Client_Alternative_Id
                                AND emp_cl.Client_Id = @P_Client_Id
                            )
					
					);
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000);
        DECLARE @ErrorSeverity INT;
        DECLARE @ErrorState INT;

        SET @ErrorMessage
            = CONCAT(
                        'Error occured in procedure ', ISNULL(ERROR_PROCEDURE(), 'no sproc'), ' at line number ',
                        ISNULL(ERROR_NUMBER(), '0'), ' and error message is ', ERROR_MESSAGE()
                    );
        SET @ErrorSeverity = ERROR_SEVERITY();
        SET @ErrorState = ERROR_STATE();

        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH;
END;