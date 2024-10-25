
SELECT DISTINCT ig.Pay_Date,ig.Invoice_Group_Id--,pb.Batch_Id,pb.Batch_Type,ps.Check_Number,ps.Net_Amount,ps.First_Name,ps.Last_Name,ig.Is_Checks_Printed
FROM CapsPay.Pr_Invoice_Group ig
JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = ig.Invoice_Group_Id AND inv.Is_Deleted=0
JOIN CapsPay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted=0
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0
WHERE ig.Is_Deleted=0 AND pb.Batch_Type NOT IN ('FeeOnly','PensionOnly') --AND ig.Invoice_Group_Id=1214231
AND ig.Is_Sent_To_Accounting=1 AND ig.Printed_Checks_File_Reference_Id IS NULL AND ps.Net_Amount>0
AND ig.Pay_Date>='2023-07-12' --AND Pay_Date>=DATEADD(DAY,-7,GETDATE())
GROUP BY
ig.Pay_Date,ig.Invoice_Group_Id
ORDER BY 1 DESC;