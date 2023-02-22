SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE CapsPay.usp_get_scheduled_payroll_timecard_details
AS
BEGIN
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

		DROP TABLE IF EXISTS #tmp;

		SELECT  Payroll_Input_Id AS payrollInputId , Package_Tracking_Id AS packageTrackingId,
		ROW_NUMBER()OVER(PARTITION BY Package_Tracking_Id ORDER BY Payroll_Input_Id DESC) AS rownum
		INTO #tmp
		FROM CapsPay.Payroll_Input WITH (NOLOCK)
		WHERE is_processed=0 AND Is_Errored=0 AND Payroll_Input_Type='TIMECARD'

		BEGIN TRY
			BEGIN TRAN markProcessedDuplicates
				UPDATE pinp SET pinp.Is_Processed=1
				FROM CapsPay.Payroll_Input pinp
				JOIN #tmp t ON t.payrollInputId=pinp.Payroll_Input_Id
				WHERE t.rownum>1
			COMMIT TRAN markProcessedDuplicates;
		END TRY
		BEGIN CATCH
			ROLLBACK TRAN markProcessedDuplicates;
		END CATCH

		SELECT JSON_VALUE(Payroll_Input, '$.PackageHeader.Project') AS project,
		Payroll_Input_Id AS payrollInputId , Package_Tracking_Id AS packageTrackingId
		FROM CapsPay.Payroll_Input pinp WITH (NOLOCK)
		JOIN #tmp t ON pinp.Payroll_Input_Id=t.payrollInputId
		WHERE t.rownum=1

		DROP TABLE IF EXISTS #tmp;
END