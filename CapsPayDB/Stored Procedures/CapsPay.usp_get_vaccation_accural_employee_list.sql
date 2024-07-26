SET ANSI_NULLS ON 
GO 
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE CapsPay.usp_get_vaccation_accural_employee_list 
    @P_Client_Id       BIGINT,
    @P_Eor_Employee_Id BIGINT
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    BEGIN
        IF (@P_Eor_Employee_Id IS NULL)
            BEGIN
                SELECT
                        vacemp.Eor_Employee_Id                            AS eorEmployeeId,
                        CONCAT('XXX-XX-', RIGHT(empm.SSN, 4))             AS last4ssn,
                        empm.First_Name                                   AS firstName,
                        empm.Last_Name                                    AS lastName,
                        emptype.Employee_Type                             AS employeeType,
                        vacemp.Hire_Date                                  AS hireDate,
                        convert(decimal(18,2),vacemp.Worked_Hours  )                             AS workedHours,
                        convert(decimal(18,2),vacemp.Vacation_Accrued )                          AS vacationAccrued,
                        convert(decimal(18,2),vacemp.Vacation_Taken )                            AS vacationTaken,
                        convert(decimal(18,2),(vacemp.Vacation_Accrued - vacemp.Vacation_Taken)) AS vacationAvailable,
                        IIF(vacemp.Is_Eligible = 1, 'Y', 'N')             AS Eligible,
						IIF(vacemp.Is_Exclude_From_Calculation=1,'Y', 'N')  AS isExcludeFromCalculation
                FROM
                        CapsPay.Vacation_Accrual_Employee vacemp
                   LEFT JOIN
                        CapsPay.Ps_Pay_Sheet              ps
                            ON ps.Pay_Sheet_Id             = vacemp.Last_Paysheet_Id
                   LEFT JOIN
                        CapsPay.Vacation_Accrual          vac
                            ON vac.Client_Id               = vacemp.Client_Id
                               AND  vac.Is_Deleted         = 0
                    JOIN
                        CapsPay.Eo_Eor_Employee           emp
                            ON emp.Eor_Employee_Id         = vacemp.Eor_Employee_Id
                               AND  emp.Is_Deleted         = 0
                    JOIN
                        CapsPay.Eo_Eor_Employee_Master    empm
                            ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                               AND  empm.Is_Deleted        = 0
                    JOIN
                        CapsPay.Aa_Employee_Type          emptype
                            ON emptype.Employee_Type_Id    = emp.Employee_Type_Id
                               AND  emptype.Is_Deleted     = 0
                WHERE
                        vacemp.Client_Id = @P_Client_Id
						--AND vacemp.Is_Exclude_From_Calculation=0;
						AND vacemp.Is_Deleted=0;
            END;


        IF (@P_Eor_Employee_Id IS NOT NULL)
            BEGIN
                DROP TABLE IF EXISTS #result;
                CREATE TABLE #result
                    (
                        checkNumber            BIGINT,
                        vacationAccrued        DECIMAL(18, 2),
                        vacationTaken          DECIMAL(18, 2),
                        vacationAvailable DECIMAL(18, 2)
                    );
                INSERT INTO #result
                    (
                        
                        checkNumber,
                        vacationAccrued,
                        vacationTaken,
                        vacationAvailable
                    )
                            SELECT
                                    
                                    ps.Check_Number                                  AS checkNumber,
                                    CONVERT(DECIMAL(18, 2), vacemp.Paysheet_Accrued) AS vacationAccrued,
                                    CONVERT(DECIMAL(18, 2), vacemp.Vacation_Taken)   AS vacationTaken,
                                    CONVERT(
                                               DECIMAL(18, 2),
                                               ISNULL(vacemp.Vacation_Accrued, 0.00) - ISNULL(vacemp.Vacation_Taken, 0.00)
                                           )                                         AS vacationAvailable
                            FROM
                                    CapsPay.Vacation_Accrual_Employee vacemp
                                JOIN
                                    CapsPay.Vacation_Accrual          vac
                                        ON vac.Client_Id           = vacemp.Client_Id
                                           AND  vac.Is_Deleted     = 0
                                           AND  vac.Is_Active      = 1
                                LEFT JOIN
                                    CapsPay.Ps_Pay_Sheet              ps
                                        ON vacemp.Last_Paysheet_Id = ps.Pay_Sheet_Id
                                           AND  ps.Is_Deleted      = 0
                            WHERE
                                    vacemp.Is_Deleted          = 0
                                    AND vacemp.Is_Eligible     = 1
                                    AND vacemp.Client_Id       = @P_Client_Id
                                    AND vacemp.Eor_Employee_Id = @P_Eor_Employee_Id
									AND vacemp.Is_Exclude_From_Calculation=0;;




                DROP TABLE IF EXISTS #maxVacation_Accrual_Employee;
                SELECT
                        vacemp.Vacation_Accrual_Employee_Id,
                        MAX(vacemp.Record_Inserted_Date) AS Record_Inserted_Date
                INTO    #maxVacation_Accrual_Employee
                FROM
                        Caps_Pay_Payroll_History.HIST.Vacation_Accrual_Employee vacemp
                WHERE
                        vacemp.Eor_Employee_Id = @P_Eor_Employee_Id
                        AND vacemp.Client_Id   = @P_Client_Id
                GROUP BY
                        vacemp.Vacation_Accrual_Employee_Id;

                INSERT INTO #result
                    (
                        
                        checkNumber,
                        vacationAccrued,
                        vacationTaken,
                        vacationAvailable
                    )
                            SELECT
                                   
                                    ps.Check_Number                                   AS checkNumber,
                                    vacemp.Vacation_Accrued                           AS vacationAccrued,
                                    vacemp.Vacation_Taken                             AS vacationTaken,
                                    (vacemp.Vacation_Accrued - vacemp.Vacation_Taken) AS vacationAvailable
                            FROM
                                    #maxVacation_Accrual_Employee                           lastvacemp
                                JOIN
                                    Caps_Pay_Payroll_History.HIST.Vacation_Accrual_Employee vacemp
                                        ON vacemp.Record_Inserted_Date              = lastvacemp.Record_Inserted_Date
                                           AND  vacemp.Vacation_Accrual_Employee_Id = lastvacemp.Vacation_Accrual_Employee_Id
                                           AND  vacemp.Is_Deleted                   = 0
                             LEFT JOIN
                                    CapsPay.Ps_Pay_Sheet                                    ps
                                        ON ps.Pay_Sheet_Id                          = vacemp.Last_Paysheet_Id
                            WHERE
                                    vacemp.Client_Id           = @P_Client_Id
                                    AND vacemp.Eor_Employee_Id = @P_Eor_Employee_Id;


                SELECT
                    *
                FROM
                    #result
                ORDER BY
                    checkNumber DESC;
            END;
    END;

