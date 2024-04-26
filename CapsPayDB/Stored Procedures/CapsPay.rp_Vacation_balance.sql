SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE [CapsPay].[rp_Vacation_balance] @P_Pay_Sheet_Id BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    SELECT ee.Eor_Employee_Id AS eorEmployeeId,
           CONVERT(DECIMAL(18, 2), ROUND(vacemp.Worked_Hours, 2)) AS workedHours,
           CONVERT(DECIMAL(18, 2), ROUND(vacemp.Vacation_Accrued, 2)) AS vacationAccrued,
           CONVERT(DECIMAL(18, 2), ROUND(vacemp.Vacation_Taken, 2)) AS vacationTaken,
           CONVERT(
               DECIMAL(18, 2), ROUND(ISNULL(vacemp.Vacation_Accrued, 0.00) - ISNULL(vacemp.Vacation_Taken, 0.00), 2)) AS TotalVacctionAvailable
      FROM CapsPay.Vacation_Accrual_Employee vacemp
      JOIN CapsPay.Eo_Eor_Employee ee
        ON ee.Eor_Employee_Id = vacemp.Eor_Employee_Id
       AND ee.Is_Deleted      = 0
     WHERE vacemp.Last_Paysheet_Id = @P_Pay_Sheet_Id;
END;

