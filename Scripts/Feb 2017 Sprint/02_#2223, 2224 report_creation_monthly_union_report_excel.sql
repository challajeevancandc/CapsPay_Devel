UPDATE pp
SET Is_Sent_To_Bank=1
FROM CapsPay.Ps_Payment pp
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = pp.Pay_Sheet_Id AND ps.Is_Deleted=0
JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted=0
WHERE ig.Is_Sent_To_Accounting=1
AND pp.Is_Sent_To_Bank=0
AND pp.Is_Deleted=0
AND ps.Pay_Date<CONVERT(DATE,GETDATE())