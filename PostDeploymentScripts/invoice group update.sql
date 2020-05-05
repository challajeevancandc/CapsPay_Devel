UPDATE ig SET ig.Status='Processed',ig.Updated_By=10347,ig.Updated_On=GETDATE()
FROM CapsPay.Pr_Invoice_Group ig
WHERE ig.Is_Deleted=1 AND ig.Status ='Errored'
AND ig.Invoice_Group_Id IN (600,656)