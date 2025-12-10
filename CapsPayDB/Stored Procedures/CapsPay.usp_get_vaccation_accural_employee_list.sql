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
						IIF(vacemp.Is_Exclude_From_Calculation=1,'Y', 'N')  AS isExcludeFromCalculation,
						IIF(vacemp.Is_Front_Loaded=1,'Y','N')              AS isFrontLoaded,
						ISNULL(vacemp.Front_Load_Hours,0)                  AS frontLoadHours,
						vacemp.Is_Per_Pay_Period                   		   AS isPerPayPeriod,
						vacemp.Flat_Units                                   AS flatUnits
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




   