CREATE PROCEDURE [CapsPay].[usp_gtn_get_client_coordinator_emails_by_invg] @P_Invoice_Group_Id BIGINT
AS
  BEGIN
  SET NOCOUNT ON;
  SET TRAN ISOLATION LEVEL READ UNCOMMITTED;
    		SELECT Stuff((SELECT DISTINCT Concat(',', su.Email)
			              FROM   CapsPay.Pr_Invoice_Group ig
			                     INNER JOIN CapsPay.Pr_Invoice inv
			                             ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
			                                AND inv.Is_Deleted = 0
			                     INNER JOIN CapsPay.Pa_Batch pb
			                             ON pb.Invoice_Id = inv.Invoice_Id
			                                AND pb.Is_Deleted = 0
			                     INNER JOIN CapsPay.Cl_Project proj
			                             ON proj.Project_Id = pb.Project_Id
			                                AND proj.Is_Deleted = 0
			                     INNER JOIN CapsPay.Cl_Client cl
			                             ON cl.Client_Id = proj.Client_Id
			                                AND cl.Is_Deleted = 0
			                     INNER JOIN CapsPay.Cl_Client_Coordinators co
			                             ON co.Client_Id = cl.Client_Id
			                                AND co.Is_Deleted = 0
			                     INNER JOIN CapsPay.Sys_Security_User su
			                             ON su.Security_User_Id = co.Coordinator_User_Id
			                                AND su.Is_Deleted = 0
			              WHERE  ig.Invoice_Group_Id = @P_Invoice_Group_Id
			                     AND Isnull(su.Email, '') != ''
			                     AND ig.Is_Deleted = 0
			              ORDER  BY Concat(',', su.Email)
			              FOR XML PATH('')), 1, 1, '') AS clientCoOrdinaterEmail,
			       Stuff((SELECT DISTINCT Concat(', ', proj.Proj_Name)
			              FROM   CapsPay.Pr_Invoice_Group ig
			                     INNER JOIN CapsPay.Pr_Invoice inv
			                             ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
			                                AND inv.Is_Deleted = 0
			                     INNER JOIN CapsPay.Pa_Batch pb
			                             ON pb.Invoice_Id = inv.Invoice_Id
			                                AND pb.Is_Deleted = 0
			                     INNER JOIN CapsPay.Cl_Project proj
			                             ON proj.Project_Id = pb.Project_Id
			                                AND proj.Is_Deleted = 0
			              WHERE  ig.Invoice_Group_Id = @P_Invoice_Group_Id
			                     AND ig.Is_Deleted = 0
			              ORDER  BY Concat(', ', proj.Proj_Name)
			              FOR XML PATH('')), 1, 1, '') AS projName,
			       Stuff((SELECT DISTINCT Concat(', ', cl.Client_Name)
			              FROM   CapsPay.Pr_Invoice_Group ig
			                     INNER JOIN CapsPay.Pr_Invoice inv
			                             ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
			                                AND inv.Is_Deleted = 0
			                     INNER JOIN CapsPay.Pa_Batch pb
			                             ON pb.Invoice_Id = inv.Invoice_Id
			                                AND pb.Is_Deleted = 0
			                     INNER JOIN CapsPay.Cl_Project proj
			                             ON proj.Project_Id = pb.Project_Id
			                                AND proj.Is_Deleted = 0
			                     INNER JOIN CapsPay.Cl_Client cl
			                             ON cl.Client_Id = proj.Client_Id
			                                AND cl.Is_Deleted = 0
			              WHERE  ig.Invoice_Group_Id = @P_Invoice_Group_Id
			                     AND ig.Is_Deleted = 0
			              ORDER  BY Concat(', ', cl.Client_Name)
			              FOR XML PATH('')), 1, 1, '') AS clientName,
			              COUNT(DISTINCT cl.Client_Name) clientCount,
						  COUNT(DISTINCT proj.Proj_Name) projCount,
			       Stuff((SELECT DISTINCT Concat(', ', pb.batch_id)
			              FROM   CapsPay.Pr_Invoice_Group ig
			                     INNER JOIN CapsPay.Pr_Invoice inv
			                             ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
			                                AND inv.Is_Deleted = 0
			                     INNER JOIN CapsPay.Pa_Batch pb
			                             ON pb.Invoice_Id = inv.Invoice_Id
			                                AND pb.Is_Deleted = 0
			              WHERE  ig.Invoice_Group_Id = @P_Invoice_Group_Id
			                     AND ig.Is_Deleted = 0
			              ORDER  BY Concat(', ', pb.Batch_Id)
			              FOR XML PATH('')), 1, 1, '') AS batchId,
						  sum(Distinct ig.Invoice_Amount) as invoiceTotalAmount
							FROM   CapsPay.Pr_Invoice_Group ig
			                     INNER JOIN CapsPay.Pr_Invoice inv
			                             ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
			                                AND inv.Is_Deleted = 0
			                     INNER JOIN CapsPay.Pa_Batch pb
			                             ON pb.Invoice_Id = inv.Invoice_Id
			                                AND pb.Is_Deleted = 0
			                     INNER JOIN CapsPay.Cl_Project proj
			                             ON proj.Project_Id = pb.Project_Id
			                                AND proj.Is_Deleted = 0
			                     INNER JOIN CapsPay.Cl_Client cl
			                             ON cl.Client_Id = proj.Client_Id
			                                AND cl.Is_Deleted = 0
			              WHERE  ig.Invoice_Group_Id = @P_Invoice_Group_Id
			                     AND ig.Is_Deleted = 0

  END; 