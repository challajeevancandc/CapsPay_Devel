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
        SET @P_Full_SSN = ISNULL(@P_Full_SSN, '');
        SET @P_Last_4_SSN = ISNULL(@P_Last_4_SSN, '');
        SET @P_Last_Name = ISNULL(@P_Last_Name, '');

        DROP TABLE IF EXISTS #tmp_employee_details;
        CREATE TABLE #tmp_employee_details
            (
                eorEmployeeId  INT,
                ssn            VARCHAR(10),
                employeeStatus VARCHAR(2),
                CorpId         INT,
                lastName       VARCHAR(50),
                firstName      VARCHAR(50),
                middleInitial  VARCHAR(2),
                employeeType   VARCHAR(5),
                corpType       VARCHAR(10),
                fedIdNumber    VARCHAR(11),
                corpName       VARCHAR(45)
            );

        IF (@P_Client_Alternative_Id IS NULL)
            BEGIN
                INSERT INTO #tmp_employee_details
                    (
                        eorEmployeeId,
                        ssn,
                        employeeStatus,
                        CorpId,
                        lastName,
                        firstName,
                        middleInitial,
                        employeeType,
                        corpType
                    )
                            SELECT  DISTINCT
                                    emp.Eor_Employee_Id                                                                      AS eorEmployeeId,
                                    emp_m.SSN                                                                                AS ssn,
                                    emp.[Status]                                                                             AS employeeStatus,
                                    emp.Eor_Loan_Out_Corp_Id                                                                 AS CorpId,
                                    emp_m.Last_Name                                                                          AS lastName,
                                    emp_m.First_Name                                                                         AS firstName,
                                    IIF(emp_m.Middle_Initial = '' OR emp_m.Middle_Initial = ' ', NULL, emp_m.Middle_Initial) AS middleInitial,
                                    emp_type.Employee_Type                                                                   AS employeeType,
                                    emp.Corporation_Type_Id                                                                  AS corpType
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
                                        );
            END;
        ELSE
            BEGIN
                INSERT INTO #tmp_employee_details
                    (
                        eorEmployeeId,
                        ssn,
                        employeeStatus,
                        CorpId,
                        lastName,
                        firstName,
                        middleInitial,
                        employeeType,
                        corpType
                    )
                            SELECT  DISTINCT
                                    emp.Eor_Employee_Id                                                                      AS eorEmployeeId,
                                    emp_m.SSN                                                                                AS ssn,
                                    emp.[Status]                                                                             AS employeeStatus,
                                    emp.Eor_Loan_Out_Corp_Id                                                                 AS CorpId,
                                    emp_m.Last_Name                                                                          AS lastName,
                                    emp_m.First_Name                                                                         AS firstName,
                                    IIF(emp_m.Middle_Initial = '' OR emp_m.Middle_Initial = ' ', NULL, emp_m.Middle_Initial) AS middleInitial,
                                    emp_type.Employee_Type                                                                   AS employeeType,
                                    emp.Corporation_Type_Id                                                                  AS corpType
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
                                INNER JOIN
                                    CapsPay.Eo_Eor_Employee_Client emp_cl
                                        ON emp_cl.Eor_Employee_Id = emp.Eor_Employee_Id
                                           AND emp_cl.Is_Deleted = 0
                                           AND emp_cl.Client_Id = @P_Client_Id
                                           AND emp_cl.Client_Employee_Alternate_Id = @P_Client_Alternative_Id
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
            END;

        UPDATE
                t
        SET
                t.fedIdNumber = loc.Fed_Id,
                t.corpName = loc.Corp_Name
        FROM
                #tmp_employee_details        t
            JOIN
                CapsPay.Eo_Eor_Loan_Out_Corp loc
                    ON t.CorpId = loc.Eor_Loan_Out_Corp_Id
                       AND loc.Is_Deleted = 0;


        SELECT
            *
        FROM
            #tmp_employee_details;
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