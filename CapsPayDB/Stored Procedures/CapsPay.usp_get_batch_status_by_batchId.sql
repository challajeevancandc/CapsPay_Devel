SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE [CapsPay].[usp_get_batch_status_by_batchId]
    @P_Batch_Id BIGINT,
    @P_Project_Id BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    SELECT DISTINCT
           pb.Batch_Description AS batchDescription,
           pb.Project_Location_Id AS projectLocationId,
           pb.Work_Start_Date AS workStartDate,
           CASE
               WHEN pb.Batch_Status LIKE '%-ING' THEN
                   'Submitted'
               WHEN ig.Is_Finalized IS NULL THEN
                   pb.Batch_Status
               WHEN ig.Is_Finalized = 0 THEN
                   'Pre-Invoiced'
               WHEN ig.Is_Sent_To_Accounting = 1 THEN
                   'Sent to GL'
               WHEN ig.Is_Ready_To_Print = 1 THEN
                   'READY TO PRINT'
               WHEN ig.Is_Checks_Printed = 1 THEN
                   'Invoiced-cp'
               WHEN ig.Is_Finalized = 1 THEN
                   'Invoiced'
               ELSE
                   ig.Status
           END AS Batchstatus,
           pb.Is_Deleted AS isDeleted
    FROM CapsPay.Pa_Batch pb
        LEFT OUTER JOIN CapsPay.Pr_Invoice inv
            ON pb.Invoice_Id = inv.Invoice_Id
               AND inv.Is_Deleted = 0
        LEFT OUTER JOIN CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
               AND ig.Is_Deleted = 0
    WHERE pb.Batch_Id = @P_Batch_Id
          AND pb.Is_Deleted = 0
          AND pb.Project_Id = @P_Project_Id;
END;
GO
