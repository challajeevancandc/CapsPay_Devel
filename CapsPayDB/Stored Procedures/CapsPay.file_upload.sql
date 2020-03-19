/****** Object:  StoredProcedure [CapsPay].[file_upload]    Script Date: 2/27/2019 4:08:56 PM ******/
SET ANSI_NULLS ON;

GO

SET QUOTED_IDENTIFIER OFF;

GO

CREATE PROCEDURE [CapsPay].[file_upload]
AS
    IF OBJECT_ID('tempdb..#ig_list') IS NOT NULL
      DROP TABLE #ig_list;

  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      SELECT TOP 100 invoice_group_id,
                     row_number()
                       OVER (
                         ORDER BY invoice_group_id ) AS rowNum
      INTO   #ig_list
      FROM   CapsPay.Pr_Invoice_Group ig
      WHERE  ig.is_sent_to_accounting = 1
             AND is_deleted = 0
             -- And Datediff(DAY,ig.Pay_Date,getdate())<=20
             -- And Datediff(DAY,ig.Pay_Date,getdate())>25 And Datediff(DAY,ig.Pay_Date,getdate())<=26
             AND EXISTS (SELECT     1
                         --rptaudit.file_name,pb.batch_id,inv.invoice_num,inv.invoice_group_id,proj.project_id, proj.Proj_Name, proj.client_id, cl.Client_Name,cl.Organization_Id ,proj.Organization_Id, cl.eor_id, igp.Pay_Date, rptaudit.File_Reference_Id 
                         FROM       CapsPay.Rp_Report_Audit rptaudit
                         INNER JOIN CapsPay.Pr_Invoice inv ON rptaudit.invoice_group_id = inv.invoice_group_id
                                                              AND inv.is_deleted = 0
                         INNER JOIN CapsPay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                                           AND pb.is_deleted = 0
                         INNER JOIN CapsPay.Cl_Project proj ON proj.project_id = pb.project_id
                                                               AND proj.is_deleted = 0
                         INNER JOIN CapsPay.Cl_Client cl ON cl.client_id = proj.client_id
                         INNER JOIN CapsPay.Pr_Invoice_Group igp ON igp.invoice_group_id = inv.invoice_group_id
                         WHERE      rptaudit.invoice_group_id = ig.invoice_group_id
                                    AND rptaudit.report_submit_type = 'AUTOMATIC');

      DECLARE @ig BIGINT;
      DECLARE @total_records INT= (SELECT COUNT(*)
         FROM   #ig_list);
      DECLARE @i INT= 1;

      WHILE (@total_records > 0)
        BEGIN
            SELECT @ig = invoice_group_id
            FROM   #ig_list
            WHERE  rownum = @i;

            SELECT     TOP 100 rptaudit.file_name,
                               pb.batch_id,
                               inv.invoice_num,
                               inv.invoice_group_id,
                               proj.project_id,
                               proj.proj_name,
                               proj.client_id,
                               cl.client_name,
                               cl.client_organization_id,
                               proj.project_organization_id,
                               cl.eor_id,
                               igp.pay_date,
                               rptaudit.file_reference_id,
                               rptaudit.report_audit_id
            FROM       CapsPay.Rp_Report_Audit rptaudit
            INNER JOIN CapsPay.Pr_Invoice inv ON rptaudit.invoice_group_id = inv.invoice_group_id
                                                 AND inv.is_deleted = 0
            INNER JOIN CapsPay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                              AND pb.is_deleted = 0
            INNER JOIN CapsPay.Cl_Project proj ON proj.project_id = pb.project_id
                                                  AND proj.is_deleted = 0
            INNER JOIN CapsPay.Cl_Client cl ON cl.client_id = proj.client_id
            INNER JOIN CapsPay.Pr_Invoice_Group igp ON igp.invoice_group_id = inv.invoice_group_id
            WHERE      rptaudit.invoice_group_id = @ig
                       AND rptaudit.report_submit_type = 'AUTOMATIC'
                       AND rptaudit.report_id IS NULL
                       AND rptaudit.file_reference_id IS NULL;

            SET @i = @i + 1;
            SET @total_records = @total_records - 1;
        END;
  END;
