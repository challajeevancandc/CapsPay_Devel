SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE CapsPay.rp_vacation_accrual_balance @P_Pay_Sheet_Id BIGINT
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

        DROP TABLE IF EXISTS #recordreq;
        SELECT  DISTINCT
                proj.Client_Id,
                ps.Eor_Employee_Id
        INTO    #recordreq
        FROM
                CapsPay.Ps_Pay_Sheet       ps
            JOIN
                CapsPay.Tc_Timecard_Header tch
                    ON tch.Pay_Sheet_Id     = ps.Pay_Sheet_Id
                       AND  tch.Is_Deleted  = 0
            JOIN
                CapsPay.Pa_Batch           pb
                    ON pb.Batch_Id          = tch.Batch_Id
                       AND  pb.Is_Deleted   = 0
            JOIN
                CapsPay.Cl_Project         proj
                    ON proj.Project_Id      = pb.Project_Id
                       AND  proj.Is_Deleted = 0
        WHERE
                ps.Pay_Sheet_Id = @P_Pay_Sheet_Id;

        SELECT
                CONVERT(DECIMAL(18, 2), vacemp.Worked_Hours)                                                         AS workedHours,
                CONVERT(DECIMAL(18, 2), vacemp.Vacation_Accrued)                                                     AS vacationAccrued,
                CONVERT(DECIMAL(18, 2), vacemp.Vacation_Taken)                                                       AS vacationTaken,
                CONVERT(DECIMAL(18, 2), ISNULL(vacemp.Vacation_Accrued, 0.00) - ISNULL(vacemp.Vacation_Taken, 0.00)) AS totalVacationAvailable
        FROM
                CapsPay.Vacation_Accrual_Employee vacemp
				JOIN CapsPay.Vacation_Accrual vac 
						ON vac.Client_Id = vacemp.Client_Id
						AND vac.Is_Deleted=0 AND vac.Is_Active=1
            JOIN
                #recordreq                        ee
                    ON ee.Eor_Employee_Id = vacemp.Eor_Employee_Id
                       AND  ee.Client_Id  = vacemp.Client_Id
        WHERE
                vacemp.Is_Deleted = 0 AND vacemp.Is_Eligible=1;
    END;

GO
