SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE [CapsPay].[usp_get_timecard_details]
    @P_Batch_Id  BIGINT,
    @P_Is_Client_User TINYINT
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

SELECT
			  t1.batch_id AS batchId,
			  ISNULL(t1.Payroll_Soruce_Id, 0) AS payrollSourceId,
			  CASE
				  WHEN @P_Is_Client_User = 1 AND t1.is_rxd_from_client = 1 AND t1.batch_status = 'Open' THEN 'Submitted'
				  WHEN ig.is_finalized IS NULL THEN COALESCE(t1.batch_status, '')
				  WHEN ig.is_finalized = 0 THEN 'Pre-Invoiced'
				  WHEN ig.is_sent_to_accounting = 1 THEN 'Sent to GL'
				  WHEN ig.is_checks_printed = 1 THEN 'Invoiced-cp'
				  WHEN ig.is_ready_to_print = 1 THEN 'READY TO PRINT'
				  WHEN ig.is_finalized = 1 THEN 'Invoiced'
				  ELSE COALESCE(t1.batch_status, '')
				  END AS batchStatus,
			  CASE
				  WHEN @P_Is_Client_User = 0 AND t1.batch_status = 'Open' AND (t1.is_rxd_from_client = 1 OR t1.is_internal_use = 1) THEN 'Internal-Only'
				  WHEN t1.process_status = 'Running' THEN t1.process_status
				  WHEN ig.is_finalized IS NULL THEN ''
				  WHEN ig.status = 'Running' OR ig.status = 'QUEUE' THEN ig.status
				  ELSE 'Y'
				  END AS processStatus,
			  COALESCE(t1.due_date, '') AS dueDate,
			  COALESCE(t1.created_on, '') AS createdDate,
			  t1.batch_type AS batchType,
			  COALESCE(ig.is_check_numbers_assigned, '0') AS isChecksPrinted,
			  (
				  SELECT COALESCE(ra.report_audit_id, '')
				  FROM CapsPay.rp_report_audit ra WITH (NOLOCK)
		  WHERE ra.batch_id = t1.batch_id
			AND ra.file_name = ra.report_name_id
			AND ra.is_error = 0
		  ORDER BY ra.report_complete_datetime DESC
		  OFFSET 0 ROWS FETCH NEXT 1 ROWS ONLY
			  ) AS reportAuditId,
			  COALESCE(t1.office_id, 1) AS officeId,
			  COALESCE(t1.invoice_office_id, 1) AS officeInvoiceId,
			  t1.is_etc_batch AS isEtcBatch,
			  t1.is_reviewed AS isReviewed,
			  COALESCE(ig.invoice_group_id, '') AS invoiceGroupId,
			  tch_from.batch_id AS batchAdjustedFrom,
			  tch_to.batch_id AS batchAdjustedTo,
			  (
			  CASE
			  WHEN EXISTS (
			  SELECT 1
			  FROM CapsPay.Tc_Timecard_Header tch
			  JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
			  ON tcha.timecard_header_id = tch.timecard_header_id
			  AND tcha.is_deleted = 0
			  WHERE tch.batch_id = t1.batch_id
			  AND tch.is_deleted = 0
			  AND tcha.is_pension_adjustment = 1
			  ) THEN 1
			  ELSE 0
			  END
			  ) AS isPensionAdjustment,
			  ps.Payroll_Source AS payrollSource,
			  COUNT(*) AS timecardCount,
			  SUM(COALESCE(tch.total_gross, 0) + COALESCE(tch.total_expenses, 0) + COALESCE(tch.total_otherpay, 0)) AS batchTotalGross,
			  SUM(COALESCE(tch.estimated_gross, 0)) AS batchTotalEstimatedGross,
			  SUM(IIF(tch.is_flagged = 1, 1, 0)) AS batchFlaggedCount,
			  SUM(IIF(tch.is_calc_error = 1, 1, 0)) AS batchErrorCount
		  FROM
			  CapsPay.pa_batch t1 WITH (NOLOCK)
			  LEFT JOIN CapsPay.pr_invoice inv WITH (NOLOCK)
		  ON t1.invoice_id = inv.invoice_id AND inv.is_deleted = 0
			  LEFT JOIN CapsPay.pr_invoice_group ig WITH (NOLOCK)
		  ON ig.invoice_group_id = inv.invoice_group_id AND ig.is_deleted = 0
			  LEFT JOIN CapsPay.Tc_Timecard_Header tch WITH (NOLOCK)
		  ON tch.batch_id = t1.batch_id AND tch.is_deleted = 0
			  LEFT JOIN CapsPay.Tc_Timecard_Header tch_from WITH (NOLOCK)
		  ON tch.timecard_header_adjusted_from_id = tch_from.timecard_header_id
			  AND tch_from.is_deleted = 0
			  LEFT JOIN CapsPay.Tc_Timecard_Header tch_to WITH (NOLOCK)
		  ON tch.timecard_header_id = tch_to.Timecard_Header_Adjusted_From_Id
			  AND tch_to.is_deleted = 0
			  LEFT JOIN CapsPay.Payroll_Source ps
			  ON ps.Payroll_Source_Id = t1.Payroll_Soruce_Id
		  WHERE
			  t1.batch_id = @P_Batch_Id
			AND t1.is_deleted = 0
		  GROUP BY
			  t1.batch_id,
			  t1.Payroll_Soruce_Id,
			  t1.is_rxd_from_client,
			  ig.status,
			  t1.is_internal_use,
			  ig.is_finalized,
			  ig.is_sent_to_accounting,
			  ig.is_checks_printed,
			  ig.is_ready_to_print,
			  t1.batch_status,
			  t1.process_status,
			  t1.due_date,
			  t1.created_on,
			  t1.batch_type,
			  ig.is_check_numbers_assigned,
			  t1.office_id,
			  t1.invoice_office_id,
			  t1.is_etc_batch,
			  t1.is_reviewed,
			  ig.invoice_group_id,
			  tch_from.batch_id,
			  tch_to.batch_id,
			  ps.Payroll_Source
		  ORDER BY
			  batchAdjustedFrom DESC,
			  batchAdjustedTo DESC
		  OFFSET 0 ROWS FETCH NEXT 1 ROW ONLY;


      


    END;

GO


