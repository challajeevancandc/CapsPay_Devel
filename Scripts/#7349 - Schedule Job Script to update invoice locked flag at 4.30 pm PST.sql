UPDATE inv
SET    inv.Is_Invoice_Locked_For_ACH_Debit = 1 ,
       inv.Invoice_Locked_Date = GETDATE()
FROM   CapsPay.Pr_Invoice_Group ig
       JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                                      AND inv.Is_Deleted = 0
       JOIN CapsPay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id
                                   AND pb.Is_Deleted = 0
       JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id
                                       AND proj.Is_Deleted = 0
       JOIN CapsPay.Cl_Client cl ON cl.Client_Id = proj.Client_Id
                                    AND cl.Is_Deleted = 0
WHERE  ISNULL(proj.Credit_Terms, cl.Credit_Terms) = 'COD ACH'
       AND ig.Is_Deleted = 0
       AND ig.Is_Invoice_Locked_For_ACH_Debit = 0
       AND ig.Status = 'Processed'
       AND ig.Is_ACH_Debit = 1
       AND ig.Is_Sent_To_Accounting = 0
       AND ISNULL(proj.Credit_Terms, '') != '';