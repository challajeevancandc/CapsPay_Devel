

-- updated by ganesh rongala on 04/22/2026
/*

SELECT invg.*
FROM CapsPay.Pa_Batch AS pb
JOIN CapsPay.Pr_Invoice AS inv WITH(NOLOCK) ON inv.Invoice_Id = pb.Invoice_Id AND inv.Is_Deleted = 0
JOIN CapsPay.Pr_Invoice_Group AS invg WITH(NOLOCK) ON invg.Invoice_Group_Id = inv.Invoice_Group_Id AND invg.Is_Deleted = 0
WHERE pb.Batch_Id = 1950975 


SELECT pig.Net_Amount,*
FROM CapsPay.Pr_Invoice_Group AS pig
WHERE pig.Invoice_Group_Id	= 1464756 AND pig.Is_Deleted = 0


SELECT TOP 10 pps.Net_Amount,*
FROM CapsPay.Ps_Pay_Sheet AS pps 
WHERE pps.Invoice_Group_Id = 1464756 AND pps.Is_Deleted = 0

SELECT TOP 10 pp.Amount,*
FROM CapsPay.Ps_Payment AS pp
WHERE pp.Pay_Sheet_Id = 15363131 AND pp.Is_Deleted = 0

*/

UPDATE pig
SET pig.net_amount =  161.25,  -- 161.24
	pig.Updated_On = GETDATE(),
	pig.Updated_By = 30819
-- SELECT pig.Net_Amount,*
FROM CapsPay.Pr_Invoice_Group AS pig
WHERE pig.Invoice_Group_Id	= 1464756 AND pig.Is_Deleted = 0



UPDATE pps
SET pps.Net_Amount =  161.25,  -- 161.24
	pps.Updated_On = GETDATE(),
	pps.Updated_By = 30819
-- SELECT TOP 10 pps.Net_Amount,*
FROM CapsPay.Ps_Pay_Sheet AS pps 
WHERE pps.Invoice_Group_Id = 1464756 AND pps.Is_Deleted = 0


UPDATE pp
SET pp.Amount =  161.25,  -- 161.24
	pp.Updated_On = GETDATE(),
	pp.Updated_By = 30819
-- SELECT TOP 10 pp.Amount,*
FROM CapsPay.Ps_Payment AS pp
WHERE pp.Pay_Sheet_Id = 15363131 AND pp.Is_Deleted = 0