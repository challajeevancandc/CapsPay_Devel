SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW [CapsPay].[vwtb_InvoiceListAggregateConcatenated]
AS
  SELECT inv_grp.invoice_group_id,
         Capspay.fn_group_concat_invoices(inv_grp.invoice_group_id) AS invoices,
         inv_grp.is_sent_to_accounting AS is_sent_to_accounting
  FROM   (Capspay.Pr_Invoice inv (Nolock)
          JOIN Capspay.Pr_Invoice_Group inv_grp (Nolock) ON ((inv.invoice_group_id = inv_grp.invoice_group_id)
                                                             AND (inv_grp.is_finalized = 1)
                                                             AND (inv_grp.is_checks_printed = 1)
                                                             AND (inv_grp.is_deleted = 0)
                                                             AND (inv.is_deleted = 0)))
  GROUP  BY
    inv_grp.invoice_group_id,
    inv_grp.is_sent_to_accounting;






GO
