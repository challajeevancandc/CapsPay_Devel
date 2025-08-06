SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE CapsPay.usp_get_pay_period_and_pay_period_date
(
    @P_Eor_Employee_Id INT,
    @P_Eor_Employee_Deduction_Id INT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    BEGIN TRY
        BEGIN
            ;WITH employeeDeductionDetail
             AS (SELECT 
						CASE
                            WHEN ISNULL(emp.Is_Restrict_To_Client_Parent, 0) = 0 THEN
                                emp.Client_Id
                            ELSE
                                ISNULL(cli.Client_Parent_Id, emp.Client_Id)
                        END AS Client_Id,
						ISNULL(emp.Is_Restrict_To_Client_Parent, 0) AS Is_Restrict_To_Client_Parent
                 FROM CapsPay.Eo_Eor_Employee_Deduction emp
                     LEFT JOIN CapsPay.Cl_Client cli
                         ON cli.Client_Id = emp.Client_Id
                            AND cli.Is_Deleted = 0
                 WHERE emp.Eor_Employee_Deduction_Id = @P_Eor_Employee_Deduction_Id
                       AND emp.Eor_Employee_Id = @P_Eor_Employee_Id
                       AND emp.Is_Active = 1
                       AND emp.Is_Deleted = 0
					   AND 
					   (
							ISNULL(emp.Client_Id,0) != 0
							or ISNULL(emp.Is_Restrict_To_Client_Parent, 0) != 0
						)
                )
            SELECT ISNULL(cl.Pay_Period_SOW, '') AS payPeriod,
                   ISNULL(cl.Pay_Period_Start_Date, '') AS payPeriodDate,
				   ISNULL(emp_ded.Is_Restrict_To_Client_Parent, 0) AS isRestrictToClientParent,
				   ISNULL(cl.Client_Id, 0) AS clientId
            FROM CapsPay.Cl_Client cl
                JOIN employeeDeductionDetail emp_ded
                    ON ISNULL(emp_ded.Client_Id, 0) = cl.Client_Id
            WHERE cl.Client_Id = emp_ded.Client_Id
                  AND cl.Is_Deleted = 0
                  AND cl.Has_Pay_Period = 1;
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