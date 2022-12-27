BEGIN TRANSACTION

UPDATE ig
set ig.Is_Check_Numbers_Assigned = 1
FROM capspay.pa_batch ba (NOLOCK)
JOIN capspay.pr_invoice inv (NOLOCK)
ON ba.invoice_id = inv.invoice_id
AND ba.is_deleted = 0
AND inv.is_deleted = 0
JOIN capspay.pr_invoice_group ig (NOLOCK)
ON inv.invoice_group_id = ig.invoice_group_id
AND ig.is_deleted = 0
AND ig.is_sent_to_accounting =1
WHERE ba.[Batch_Description] = 'NY IAS RETRO BILLING'
AND ba.is_deleted = 0
AND ig.Is_Check_Numbers_Assigned=0
COMMIT 
GO