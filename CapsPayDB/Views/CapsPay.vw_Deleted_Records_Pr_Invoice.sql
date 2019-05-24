SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE VIEW [CapsPay].[vw_Deleted_Records_Pr_Invoice]
AS
  SELECT inv.Invoice_Id,Is_Deleted,Updated_On AS Last_Updated_On
  FROM   CapsPay.Pr_Invoice inv WITH (NOLOCK)
  WHERE  inv.is_deleted >= 1
         AND inv.invoice_id NOT IN (SELECT invoice_id
                                    FROM   CapsPay.Pa_Batch WITH (NOLOCK)
                                    WHERE  invoice_id IS NOT NULL
                                    UNION ALL
                                    SELECT invoice_id
                                    FROM   CapsPay.Pr_Invoice_Sheet WITH (NOLOCK)
                                    UNION ALL
                                    SELECT invoice_id
                                    FROM   CapsPay.Pr_Invoice_Messages WITH (NOLOCK)
                                    WHERE  invoice_id IS NOT NULL)

GO