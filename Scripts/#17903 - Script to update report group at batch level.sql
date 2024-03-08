ALTER TABLE CapsPay.Pa_Batch ADD [Report_Group_Id] [smallint] NULL
GO
UPDATE pb 
SET pb.Report_Group_Id=ISNULL(proj.Report_Group_Id,cl.Report_Group_Id),
    pb.Updated_By=10347,
    pb.Updated_On=GETDATE()
FROM CapsPay.Pa_Batch pb
    JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id AND proj.Is_Deleted=0
    JOIN CapsPay.Cl_Client cl ON cl.Client_Id = proj.Client_Id AND cl.Is_Deleted=0
WHERE pb.Invoice_Id IS NULL AND pb.Is_Deleted=0
    AND ISNULL(pb.Report_Group_Id,0)=0


UPDATE pb 
SET pb.Report_Group_Id=ISNULL(proj.Report_Group_Id,cl.Report_Group_Id),
    pb.Updated_By=10347,
    pb.Updated_On=GETDATE()
FROM CapsPay.Pa_Batch pb
    JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Id = pb.Invoice_Id AND inv.Is_Deleted=0
    JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = inv.Invoice_Group_Id AND ig.Is_Deleted=0
    JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id AND proj.Is_Deleted=0
    JOIN CapsPay.Cl_Client cl ON cl.Client_Id = proj.Client_Id AND cl.Is_Deleted=0
WHERE  pb.Is_Deleted=0 AND ig.Is_Sent_To_Accounting=0
    AND ISNULL(pb.Report_Group_Id,0)=0

ALTER TABLE CapsPay.Pa_Batch ADD [Report_Group_Id] [smallint] NOT NULL