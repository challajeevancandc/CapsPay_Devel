SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE CapsPay.rp_vacation_accrual_balance @P_Pay_Sheet_Id BIGINT
AS
   BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
		
	--SELECT

	DECLARE @recordexist TINYINT = 0;

SELECT
        @recordexist = 1
FROM
        CapsPay.Vacation_Accrual_Employee vacemp
    JOIN
        CapsPay.Ps_Pay_Sheet              ps
            ON ps.Pay_Sheet_Id    = vacemp.Last_Paysheet_Id
               AND  ps.Is_Deleted = 0
WHERE
        vacemp.Is_Deleted       = 0
		AND vacemp.Is_Exclude_From_Calculation=0
        AND ps.Pay_Sheet_Id = @P_Pay_Sheet_Id
		AND ps.Is_Deleted=0;

IF (@recordexist = 1)
    BEGIN

         SELECT
                CONVERT(DECIMAL(18, 2), vacemp.Worked_Hours)															AS workedHours,
                CONVERT(DECIMAL(18, 2), vacemp.Paysheet_Accrued)														AS vacationAccrued,
				CONVERT(DECIMAL(18, 2), vacemp.Paysheet_Taken)															AS vacationTaken,
                CONVERT(DECIMAL(18, 2), ISNULL(vacemp.Vacation_Accrued, 0.00) - ISNULL(vacemp.Paysheet_Taken, 0.00))	AS totalVacationAvailable
        FROM
                CapsPay.Vacation_Accrual_Employee vacemp
				JOIN CapsPay.Vacation_Accrual vac 
						ON vac.Client_Id = vacemp.Client_Id
						AND vac.Is_Deleted=0 AND vac.Is_Active=1            
        WHERE
                vacemp.Is_Deleted = 0 AND vacemp.Is_Eligible=1 
				AND vacemp.Last_Paysheet_Id=@P_Pay_Sheet_Id
				AND vacemp.Is_Exclude_From_Calculation=0
    END;

ELSE
    BEGIN
        DROP TABLE IF EXISTS #maxVacation_Accrual_Employee;
        SELECT
                vacemp.Vacation_Accrual_Employee_Id,
                ps.Pay_Sheet_Id,
                MAX(vacemp.Record_Inserted_Date) AS Record_Inserted_Date
        INTO    #maxVacation_Accrual_Employee
        FROM
                CapsPay.Ps_Pay_Sheet           ps
            JOIN
                HIST.Vacation_Accrual_Employee vacemp
                    ON vacemp.Last_Paysheet_Id = ps.Pay_Sheet_Id
                       AND  vacemp.Is_Deleted  = 0
        WHERE
                ps.Pay_Sheet_Id = @P_Pay_Sheet_Id
        GROUP BY
                vacemp.Vacation_Accrual_Employee_Id,
                ps.Pay_Sheet_Id;

         SELECT
                CONVERT(DECIMAL(18, 2), vacemp.Worked_Hours)															AS workedHours,
                CONVERT(DECIMAL(18, 2), vacemp.Paysheet_Accrued)														AS vacationAccrued,
				 CONVERT(DECIMAL(18, 2), vacemp.Paysheet_Taken)															AS vacationTaken,
                IIF( ISNULL(pig.Is_Finalized,0)= 0 , 0,
				CONVERT(DECIMAL(18, 2), ISNULL(vacemp.Vacation_Accrued, 0.00) - ISNULL(vacemp.Paysheet_Taken, 0.00)))	AS totalVacationAvailable
        FROM
                #maxVacation_Accrual_Employee  ps
            JOIN
                HIST.Vacation_Accrual_Employee vacemp
                    ON vacemp.Last_Paysheet_Id                  = ps.Pay_Sheet_Id
                       AND  vacemp.Record_Inserted_Date         = ps.Record_Inserted_Date
                       AND  vacemp.Vacation_Accrual_Employee_Id = ps.Vacation_Accrual_Employee_Id
                       AND  vacemp.Is_Deleted                   = 0
          	JOIN CapsPay.Vacation_Accrual vac 
			    	ON vac.Client_Id = vacemp.Client_Id
				       AND vac.Is_Deleted=0 AND vac.Is_Active=1 
			JOIN  CapsPay.Ps_Pay_Sheet           ps1
                    ON vacemp.Last_Paysheet_Id = ps1.Pay_Sheet_Id
                       AND  vacemp.Is_Deleted  = 0
			JOIN CapsPay.Pr_Invoice_Group AS pig 
					   ON pig.Invoice_Group_Id = ps1.Invoice_Group_Id
					   AND pig.Is_Deleted = 0
    END;  
    END;

GO
