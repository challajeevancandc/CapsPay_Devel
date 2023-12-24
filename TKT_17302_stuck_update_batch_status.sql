
UPDATE ba
set ba.Batch_Status = 'Open'
--select Batch_Status,* 
FROM capspay.pa_batch ba 
WHERE ba.batch_id = 1584350    