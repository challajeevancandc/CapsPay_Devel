SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW [CapsPay].[vwtb_InvoiceListAggregateConcatenated]
AS 
/*
	select * from CapsPay.vwtb_InvoiceListAggregateConcatenated where idInvoice_group = 210309
	-- test against invoice_group = 210309, invoice = 1000566331, batch_id = 216918  
	
*/
SELECT
  inv_grp.Invoice_group_Id ,
  CapsPay.fn_group_concat_invoices(inv_grp.Invoice_group_Id) AS invoices,
  inv_grp.is_sent_to_accounting AS is_sent_to_accounting
FROM (CapsPay.pr_invoice inv (NOLOCK)
   JOIN CapsPay.pr_invoice_group inv_grp  (NOLOCK)
     ON (((inv.Invoice_Group_Id = inv_grp.Invoice_Group_Id)
          AND (inv_grp.is_finalized = 1)
          AND (inv_grp.is_checks_printed = 1)
          AND (inv_grp.Is_Deleted = 0)
          AND (inv.Is_Deleted = 0))))
GROUP BY inv_grp.Invoice_group_Id, inv_grp.is_sent_to_accounting;
GO
GRANT SELECT ON  [CapsPay].[vwtb_InvoiceListAggregateConcatenated] TO [db_executor]
GO
