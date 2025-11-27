SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE [CapsPay].[usp_get_timecard_header_details_by_batch_id]
    @P_Batch_Id  BIGINT,
    @P_Is_Client_User TINYINT
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;



        ;WITH timecardDetails
        AS (   SELECT
                       @P_Batch_Id                                                                                           AS batch_id,
                       COUNT(tch.Timecard_Header_Id)                                                                         AS timecardCount,
                       SUM(COALESCE(tch.Total_Gross, 0) + COALESCE(tch.Total_Expenses, 0) + COALESCE(tch.Total_Otherpay, 0)) AS batchTotalGross,
                       SUM(COALESCE(tch.Estimated_Gross, 0))                                                                 AS batchTotalEstimatedGross,
                       SUM(IIF(tch.Is_Flagged = 1, 1, 0))                                                                    AS batchFlaggedCount,
                       SUM(IIF(tch.Is_Calc_Error = 1, 1, 0))                                                                 AS batchErrorCount
               FROM
                       CapsPay.Pa_Batch           t1 WITH (NOLOCK)
                   INNER JOIN
                       CapsPay.Tc_Timecard_Header tch WITH (NOLOCK)
                           ON tch.Batch_Id = t1.Batch_Id
                              AND tch.Is_Deleted = 0
               WHERE
                       t1.Batch_Id = @P_Batch_Id
                       AND t1.Is_Deleted = 0),
              isPensionAdjustment
        AS (   SELECT  DISTINCT
                       @P_Batch_Id AS batch_id,
                       1           AS isPensionAdjustment
               FROM
                       CapsPay.Tc_Timecard_Header            tch
                   JOIN
                       CapsPay.Tc_Timecard_Header_Adjustment tcha
                           ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                              AND tcha.Is_Deleted = 0
               WHERE
                       tch.Batch_Id = @P_Batch_Id
                       AND tch.Is_Deleted = 0
                       AND tcha.Is_Pension_Adjustment = 1),
              reportAuditId
        AS (   SELECT
                   @P_Batch_Id                      AS batchId,
                   COALESCE(ra.Report_Audit_Id, '') AS reportAuditId
               FROM
                   CapsPay.Rp_Report_Audit ra WITH (NOLOCK)
               WHERE
                   ra.Batch_Id = @P_Batch_Id
                   AND ra.File_Name = ra.Report_Name_Id
                   AND ra.Is_Error = 0
               ORDER BY
                   ra.Report_Complete_Datetime DESC OFFSET 0 ROWS FETCH NEXT 1 ROWS ONLY),
              batchDetails
        AS (   SELECT  DISTINCT
                       t1.Batch_Id                        AS batchId,
                       ISNULL(t1.Payroll_Soruce_Id, 0)    AS payrollSourceId,
                       t1.Batch_Status,
                       t1.Is_Rxd_From_Client,
                       t1.Is_Internal_Use,
                       t1.Process_Status,
                       COALESCE(t1.Due_Date, '')          AS dueDate,
                       COALESCE(t1.Created_On, '')        AS createdDate,
                       t1.Batch_Type                      AS batchType,
                       rpa.reportAuditId                  AS reportAuditId,
                       COALESCE(t1.Office_Id, 1)          AS officeId,
                       COALESCE(t1.Invoice_Office_Id, 1)  AS officeInvoiceId,
                       t1.Is_Etc_Batch                    AS isEtcBatch,
                       t1.Is_Reviewed                     AS isReviewed,
                       tch_from.Batch_Id                  AS batchAdjustedFrom,
                       tch_to.Batch_Id                    AS batchAdjustedTo,
                       ISNULL(ipa.isPensionAdjustment, 0) AS isPensionAdjustment,
                       ps.Payroll_Source                  AS payrollSource,
                       t1.Invoice_Id,
					   ISNULL(t1.Estimated_Gross, 0)  AS Estimated_Gross,
					   ISNULL(t1.Expected_Timecard_Count, 0) AS Expected_Timecard_Count
               FROM
                       CapsPay.Pa_Batch           t1 WITH (NOLOCK)
                   LEFT JOIN
                       CapsPay.Tc_Timecard_Header tch WITH (NOLOCK)
                           ON tch.Batch_Id = t1.Batch_Id
                              AND tch.Is_Deleted = 0
                   LEFT JOIN
                       CapsPay.Tc_Timecard_Header tch_from WITH (NOLOCK)
                           ON tch.Timecard_Header_Adjusted_From_Id = tch_from.Timecard_Header_Id
                              AND tch_from.Is_Deleted = 0
                   LEFT JOIN
                       CapsPay.Tc_Timecard_Header tch_to WITH (NOLOCK)
                           ON tch.Timecard_Header_Id = tch_to.Timecard_Header_Adjusted_From_Id
                              AND tch_to.Is_Deleted = 0
                   LEFT JOIN
                       CapsPay.Payroll_Source     ps
                           ON ps.Payroll_Source_Id = t1.Payroll_Soruce_Id AND ps.Is_Deleted = 0
                   LEFT JOIN
                       timecardDetails            tcd
                           ON tcd.batch_id = t1.Batch_Id
                   LEFT JOIN
                       isPensionAdjustment        ipa
                           ON ipa.batch_id = t1.Batch_Id
                   LEFT JOIN
                       reportAuditId              rpa
                           ON rpa.batchId = t1.Batch_Id
               WHERE
                       t1.Batch_Id = @P_Batch_Id
                       AND t1.Is_Deleted = 0),
              invoiceGroupDetails
        AS (   SELECT
                       t1.batchId,
                       ig.Invoice_Group_Id,
                       ig.Is_Sent_To_Accounting,
                       ig.Is_Checks_Printed,
                       ig.Is_Ready_To_Print,
                       ig.Is_Finalized,
                       ig.Status,
                       COALESCE(ig.Is_Check_Numbers_Assigned, '0') AS Is_Check_Numbers_Assigned
               FROM
                       batchDetails             t1 WITH (NOLOCK)
                   JOIN
                       CapsPay.Pr_Invoice       inv WITH (NOLOCK)
                           ON t1.Invoice_Id = inv.Invoice_Id
                              AND inv.Is_Deleted = 0
                   JOIN
                       CapsPay.Pr_Invoice_Group ig WITH (NOLOCK)
                           ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                              AND ig.Is_Deleted = 0),
				importFileReference
		AS(
		SELECT  fip.file_reference_id ,fip.batch_id
                        from Capspay.file_input fip 
						where fip.batch_id = @P_Batch_Id
                        AND fip.file_type='EXCEL_IMPORTS'
                        AND fip.file_reference_id IS NOT NULL
						AND fip.is_deleted=0
						ORDER BY fip.created_on DESC OFFSET 0 ROWS FETCH NEXT 1 ROW ONLY 
		)
		
        SELECT
                t1.batchId,
                t1.payrollSourceId,
                CASE
                    WHEN @P_Is_Client_User = 1
                         AND t1.Is_Rxd_From_Client = 1
                         AND t1.Batch_Status = 'Open'
                        THEN
                        'Submitted'
                    WHEN ig.Is_Finalized IS NULL
                        THEN
                        COALESCE(t1.Batch_Status, '')
                    WHEN ig.Is_Finalized = 0
                        THEN
                        'Pre-Invoiced'
                    WHEN ig.Is_Sent_To_Accounting = 1
                        THEN
                        'Sent to GL'
                    WHEN ig.Is_Checks_Printed = 1
                        THEN
                        'Invoiced-cp'
                    WHEN ig.Is_Ready_To_Print = 1
                        THEN
                        'READY TO PRINT'
                    WHEN ig.Is_Finalized = 1
                        THEN
                        'Invoiced'
                    ELSE
                        COALESCE(t1.Batch_Status, '')
                END                                         AS batchStatus,
                CASE
                    WHEN @P_Is_Client_User = 0
                         AND t1.Batch_Status = 'Open'
                         AND
                             (
                                 t1.Is_Rxd_From_Client = 1
                                 OR t1.Is_Internal_Use = 1
                             )
                        THEN
                        'Internal-Only'
                    WHEN t1.Process_Status = 'Running'
                        THEN
                        t1.Process_Status
                    WHEN ig.Is_Finalized IS NULL
                        THEN
                        ''
                    WHEN ig.Status = 'Running'
                         OR ig.Status = 'QUEUE'
                        THEN
                        ig.Status
                    ELSE
                        'Y'
                END                                         AS processStatus,
                t1.dueDate,
                t1.createdDate,
                t1.batchType,
                COALESCE(ig.Is_Check_Numbers_Assigned, '0') AS isChecksPrinted,
                null                                         AS reportAuditId,
                t1.officeId,
                t1.officeInvoiceId,
                t1.isEtcBatch,
                t1.isReviewed,
                ig.Invoice_Group_Id                         AS invoiceGroupId,
                t1.batchAdjustedFrom,
                t1.batchAdjustedTo,
                t1.isPensionAdjustment                      AS isPensionAdjustment,
                t1.payrollSource,
                tcd.timecardCount,
                tcd.batchTotalGross,
                tcd.batchTotalEstimatedGross,
                tcd.batchFlaggedCount,
                tcd.batchErrorCount,
                iff.file_reference_id AS importFileReference,
				ISNULL(t1.Estimated_Gross, 0) AS expectedTimecardGross,
				ISNULL(t1.Expected_Timecard_Count, 0) AS expectedTimecardCount
        FROM
                batchDetails        t1 WITH (NOLOCK)
            LEFT JOIN
                timecardDetails     tcd
                    ON tcd.batch_id = t1.batchId
            LEFT JOIN
                invoiceGroupDetails ig
                    ON ig.batchId = t1.batchId
            LEFT JOIN 
			importFileReference iff ON iff.batch_id = @P_Batch_Id
        ORDER BY
                t1.batchAdjustedFrom DESC,
                t1.batchAdjustedTo DESC OFFSET 0 ROWS FETCH NEXT 1 ROW ONLY;
    END;

GO




