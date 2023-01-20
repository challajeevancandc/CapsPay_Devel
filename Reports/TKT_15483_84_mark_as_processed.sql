


--begin transaction
UPDATE capspay.pr_invoice_group
SET status = 'Processed' --,Is_Ready_To_Print = 1
--SELECT batch_id,*
FROM capspay.pr_invoice_group ig
JOIN capspay.pr_invoice inv
ON ig.invoice_group_id = inv.invoice_group_id
AND ig.is_deleted = 0
AND inv.is_deleted = 0
AND ig.status IN ( 'Queue','Running')
---and ig.is_sent_to_accounting = 1
JOIN capspay.pa_batch ba
ON inv.invoice_id = ba.invoice_id
AND ba.is_deleted = 0
--AND Is_Client_Approved = 1
WHERE ba.batch_id in 
( 
1445719 ,1445212,1444002    
)    
GO