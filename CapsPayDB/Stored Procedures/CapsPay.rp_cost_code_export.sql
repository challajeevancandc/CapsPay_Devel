SET ANSI_NULLS ON

GO

SET QUOTED_IDENTIFIER OFF

GO

CREATE PROCEDURE [CapsPay].[rp_cost_code_export] @P_Invoice_Num_From BIGINT,
                                                 @P_Invoice_Num_To   BIGINT,
                                                 @P_Rpt_Format       VARCHAR(50),
                                                 @P_User_Id          INT,
                                                 @P_Eor_Id           TINYINT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @V_Disk_Format VARCHAR(100)
      DECLARE @V_Sql VARCHAR(500)
      DECLARE @V_Bin_Str VARCHAR(4000)

      SELECT     @V_Disk_Format = REPLACE(disk_format, '-', '_')
      FROM       CapsPay.Pr_Invoice_Group ig
      INNER JOIN CapsPay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
      INNER JOIN CapsPay.Cl_Project cp ON cp.project_id = ig.project_id
      INNER JOIN CapsPay.Cl_Client cl ON cl.client_id = cp.client_id
      INNER JOIN CapsPay.Ax_Disk_Format adf ON adf.disk_format_id = COALESCE(cp.disk_format_id, cl.disk_format_id)
      WHERE      ig.is_deleted = 0
                 AND inv.is_deleted = 0
                 AND cp.is_deleted = 0
                 AND cl.is_deleted = 0
                 AND @P_Eor_Id = ig.eor_id
                 AND @P_Invoice_Num_From >= inv.invoice_num
                 AND @P_Invoice_Num_To <= inv.invoice_num

      IF (ISNULL(@V_Disk_Format, '') = '')
        BEGIN
            SELECT 'ERROR - Missing [Disk Format] value on Client setup' AS 'Error'

            RETURN
        END

      SET @V_Sql = CONCAT('CapsPay.rp_cost_code_export_', @V_Disk_Format, ' ', @P_Invoice_Num_From, ', ', @P_Invoice_Num_To, ', ', @P_Rpt_Format, ', ', @P_User_Id, ', ', @P_Eor_Id, '')
      SET @V_Bin_Str = @V_Sql

      EXEC (@V_Bin_Str)
  END 
