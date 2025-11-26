SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
;WITH batches
AS
(
	SELECT 
		pb.Batch_Id,
		urs.Office_Id
	FROM CapsPay.Pa_Batch pb
	JOIN CapsPay.Cl_Project proj
		ON pb.Project_Id = proj.Project_Id
			AND proj.Is_Deleted = 0
	JOIN CapsPay.Cl_Client cl
		ON cl.Client_Id = proj.Client_Id
			AND cl.Is_Deleted = 0
	JOIN  CapsPay.Cl_Client_Coordinators coord
		ON coord.Client_Id = cl.Client_Id
			AND coord.Is_Deleted = 0
				AND coord.Coordinator_Type = 'M'
	JOIN CapsPay.Sys_Security_User urs
		ON urs.Security_User_Id = coord.Coordinator_User_Id
			AND urs.Is_Deleted = 0
				AND urs.Is_Active = 1
	LEFT OUTER JOIN Capspay.Pr_Invoice inv 
		ON Pb.invoice_id = Inv.invoice_id
			AND Inv.is_deleted = 0
	LEFT OUTER JOIN Capspay.Pr_Invoice_Group ig 
		ON Ig.invoice_group_id = Inv.invoice_group_id 
			AND ig.Is_Deleted = 0
	WHERE pb.Is_Deleted = 0 
	AND ISNULL(Ig.is_checks_printed, 0) != 1
	AND ISNULL(Ig.is_sent_to_accounting, 0) != 1
	AND pb.Office_Id!=urs.Office_Id
	AND pb.Invoice_Office_Id!=urs.Office_Id
)

UPDATE pb
        SET
            pb.Office_Id = b.Office_Id,
            pb.Invoice_Office_Id = b.Office_Id
    FROM CapsPay.Pa_Batch pb
        JOIN batches b ON b.Batch_Id = pb.Batch_Id