SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE VIEW [CapsPay].[vw_Deleted_Records_Pr_Invoice_Sheet]
AS
  SELECT *
  FROM   CapsPay.Pr_Invoice_Sheet pis WITH (NOLOCK)
  WHERE  is_deleted >= 1
         AND NOT EXISTS(SELECT 1
                        FROM   CapsPay.Pr_Invoice_Messages msg WITH (NOLOCK)
                        WHERE  msg.invoice_sheet_id = pis.invoice_sheet_id)

GO 
