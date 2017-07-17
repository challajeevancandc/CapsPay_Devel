--Invoice

SELECT 
t1.invoice_number AS INVOICE_NUMBER,           
SUM(pbf.amount) AS CHARGE_AMOUNT
INTO #zz_invoice_charge
FROM       Capspay.Pr_Invoice inv
INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                  AND pb.is_deleted = 0
INNER JOIN Dbo.Invoice t1 ON t1.invoice_number = inv.invoice_num -- CONCAT('9', RIGHT(inv.invoice_num, 7))
INNER JOIN Capspay.Pr_Invoice_Group invg ON invg.invoice_group_id = inv.invoice_group_id
                                            AND invg.is_deleted = 0
INNER JOIN CapsPay.Pa_Batch_Fee pbf ON pbf.Batch_Id = pb.Batch_Id AND pbf.Is_Deleted = 0
LEFT JOIN  Capspay.Cf_Fee_Type feetype ON feetype.fee_type_id = pbf.fee_type_id
                                          AND feetype.is_deleted = 0
WHERE      inv.is_deleted = 0
           AND invg.eor_id = 3
		 AND pb.Batch_Type = 'FeeOnly'
GROUP      BY
  t1.invoice_number