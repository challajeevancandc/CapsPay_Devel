UPDATE ig
SET ig.Is_Ready_To_Push_Fms = 1
FROM CapsPay.Pr_Invoice_Group ig
WHERE ig.Is_Deleted = 0
      AND ig.Invoice_Group_Id = 966786;
