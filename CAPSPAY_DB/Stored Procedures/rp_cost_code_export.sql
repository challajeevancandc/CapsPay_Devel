SET Quoted_identifier OFF

Go

SET Ansi_nulls ON

GO

CREATE PROCEDURE [CapsPay].[rp_cost_code_export] @P_Invoice_Num_From BIGINT,
                                                 @P_Invoice_Num_To   BIGINT,
                                                 @P_Rpt_Format   VARCHAR(50),
                                                 @P_User_Id      INT,
                                                 @P_Eor_Id       TINYINT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @V_Disk_Format VARCHAR(100)
      DECLARE @V_Sql VARCHAR(500)
      DECLARE @V_Bin_Str VARCHAR(4000)

      SELECT     TOP(1) @V_Disk_Format = REPLACE(disk_format, '-', '_')
      FROM       CapsPay.Ax_Disk_Format diskf
      INNER JOIN CapsPay.Cl_Project proj ON proj.disk_format_id = diskf.disk_format_id
      INNER JOIN CapsPay.Cl_Client cl ON cl.client_id = proj.client_id
      INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.client_id = cl.client_id
                                     AND ig.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                               AND inv.is_deleted = 0
      WHERE      @P_Eor_Id = ig.eor_id
                 AND @P_Invoice_Num_From >= inv.invoice_num
                 AND @P_Invoice_Num_To <= inv.invoice_num

      IF @V_Disk_Format IS NULL
        BEGIN
            SELECT     TOP(1) @V_Disk_Format = REPLACE(disk_format, '-', '_')
            FROM       CapsPay.Ax_Disk_Format diskf
            INNER JOIN CapsPay.Cl_Client cl ON cl.disk_format_id = diskf.disk_format_id
            INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.client_id = cl.client_id
                                           AND ig.is_deleted = 0
            INNER JOIN CapsPay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                     AND inv.is_deleted = 0
            WHERE      @P_Eor_Id = ig.eor_id
                       AND @P_Invoice_Num_From >= inv.invoice_num
                       AND @P_Invoice_Num_To <= inv.invoice_num
        END

      IF (isnull(@V_Disk_Format, '') = '')
        BEGIN
            SELECT 'ERROR - Missing [Disk Format] value on Client setup' AS 'Error'

            RETURN
        END

      SET @V_Sql = concat('CapsPay.rp_cost_code_export_', @V_Disk_Format, ' ', @P_Invoice_Num_From, ', ', @P_Invoice_Num_To, ', ', @P_Rpt_Format, ', ', @P_User_Id, ', ', @P_Eor_Id, '')
      SET @V_Bin_Str = @V_Sql

      EXEC (@V_Bin_Str)
  END

Go 
