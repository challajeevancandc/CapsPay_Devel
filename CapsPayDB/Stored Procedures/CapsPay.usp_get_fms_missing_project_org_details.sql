SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE PROCEDURE CapsPay.usp_get_fms_missing_project_org_details
AS
BEGIN
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
      SET NOCOUNT ON;
SELECT DISTINCT proj.Project_Id projectId,

       proj.Proj_Name projectName,

       proj.Project_Org_Id projectOrganizationId,

       cl.Client_Org_Id clientOrganizationId,

	   proj.Updated_By AS createdBy

FROM CapsPay.Cl_Project proj WITH (NOLOCK)

    JOIN CapsPay.Cl_Client cl WITH (NOLOCK)

        ON cl.Client_Id = proj.Client_Id

           AND cl.Is_Deleted = 0

WHERE proj.Project_Org_Id IS NULL

      AND proj.Is_Deleted = 0 AND cl.Client_Org_Id IS NOT NULL

      AND EXISTS

(

    SELECT 1

    FROM CapsPay.Pa_Batch pb

        JOIN CapsPay.Pr_Invoice inv

            ON inv.Invoice_Id = pb.Invoice_Id

               AND inv.Is_Deleted = 0

        JOIN CapsPay.Pr_Invoice_Group ig

            ON ig.Invoice_Group_Id = inv.Invoice_Group_Id

               AND ig.Is_Deleted = 0

    WHERE pb.Project_Id = proj.Project_Id

          AND pb.Is_Deleted = 0

          AND ig.Is_Sent_To_Accounting = 1

          AND ig.Is_Ready_To_Push_Fms = 1

);
END;