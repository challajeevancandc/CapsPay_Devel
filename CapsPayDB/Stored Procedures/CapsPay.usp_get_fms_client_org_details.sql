SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE PROCEDURE CapsPay.usp_get_fms_missing_client_org_details
AS
BEGIN
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
      SET NOCOUNT ON;
SELECT DISTINCT cl.Client_Id clientId,

       CONCAT(cl.Client_Name, ' - ', cl.Am_Customer_Num) clientName,

       cl.Client_Parent_Id clientParentId,

       cl.Client_Org_Id clientOrganizationId,

       cl.Parent_Client_Org_Id clientParentOrgId,

       IIF(ISNULL(pcl.Client_Name, '') = '', NULL, CONCAT(pcl.Client_Name, ' - ', pcl.Am_Customer_Num)) clientParentName,

       cl.Updated_By createdBy

FROM CapsPay.Cl_Client cl WITH (NOLOCK)

    LEFT JOIN CapsPay.Cl_Client pcl WITH (NOLOCK)

        ON cl.Client_Parent_Id = pcl.Client_Id

           AND pcl.Is_Deleted = 0

WHERE cl.Is_Deleted = 0 AND cl.Is_Active=1

      AND

      (

          cl.Client_Org_Id IS NULL

          OR

          (

              cl.Client_Parent_Id IS NOT NULL

              AND

              (

                  pcl.Client_Org_Id IS NULL

                  OR cl.Parent_Client_Org_Id IS NULL

              )

          )

      )

      AND EXISTS

(

    SELECT 1

    FROM CapsPay.Cl_Project proj

        JOIN CapsPay.Pa_Batch pb

            ON pb.Project_Id = proj.Project_Id

               AND pb.Is_Deleted = 0

        JOIN CapsPay.Pr_Invoice inv

            ON inv.Invoice_Id = pb.Invoice_Id

               AND inv.Is_Deleted = 0

        JOIN CapsPay.Pr_Invoice_Group ig

            ON ig.Invoice_Group_Id = inv.Invoice_Group_Id

               AND ig.Is_Deleted = 0

    WHERE cl.Client_Id = proj.Client_Id

          AND proj.Is_Deleted = 0

          AND ig.Is_Sent_To_Accounting = 1

          AND ig.Is_Ready_To_Push_Fms = 1

);
END;