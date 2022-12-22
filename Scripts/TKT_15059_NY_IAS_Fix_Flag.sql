BEGIN TRANSACTION
 
UPDATE ig
set ig.Is_Check_Numbers_Assigned = 1
FROM capspay.pa_batch ba (NOLOCK)
LEFT JOIN capspay.pr_invoice inv (NOLOCK)
ON ba.invoice_id = inv.invoice_id
AND ba.is_deleted = 0
AND inv.is_deleted = 0
LEFT JOIN capspay.pr_invoice_group ig (NOLOCK)
ON inv.invoice_group_id = ig.invoice_group_id
AND ig.is_deleted = 0
AND ig.is_sent_to_accounting IN ( 1)
JOIN capspay.cl_project proj (NOLOCK)
ON ba.project_id = proj.project_id
AND proj.is_deleted = 0
JOIN capspay.cl_client cli (NOLOCK)
ON proj.client_id = cli.client_id
WHERE [Batch_Description] = 'NY IAS RETRO BILLING'
AND ba.is_deleted = 0

 

COMMIT 
GO