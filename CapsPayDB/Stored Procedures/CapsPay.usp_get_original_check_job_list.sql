SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE PROCEDURE CapsPay.usp_get_original_check_job_list
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
      SELECT ig.Hold_Release_On,  
           ig.Updated_On AS updatedON,  
           ig.Invoice_Group_Id AS invoiceGroupId,  
           ig.Eor_Id AS eorId,  
           ig.Pay_Date AS payDate,  
           ig.Client_Id AS clientId,  
           ig.Project_Id AS projectId, 
		   proj.Project_Org_Id AS projectOrgId,
           proj.Proj_Name AS projectName,  
           Concat(COALESCE(cl.client_name, ''), ' - ', COALESCE(cl.am_customer_num, '')) AS clientName,  
           cl.Am_Customer_Num AS customerNum,  
           cl.Client_Org_Id AS clientOrgId,  
           IIF(cl.Client_Parent_Id=cl.Client_Id,NULL,pcl.Client_Org_Id) AS parentClientOrgId,  
           IIF(cl.Client_Parent_Id=cl.Client_Id,NULL,pcl.Client_Id) AS parentClientId,  
           IIF(cl.Client_Parent_Id=cl.Client_Id,NULL,Concat(COALESCE(pcl.Client_Name, ''), ' - ', COALESCE(pcl.am_customer_num, ''))) AS parentClientName,  
           proj.Project_Org_Id as projectOrgId  
    FROM CapsPay.Pr_Invoice_Group ig  WITH (NOLOCK)
        JOIN CapsPay.Cl_Project proj  WITH (NOLOCK)
            ON proj.Project_Id = ig.Project_Id  
               AND proj.Is_Deleted = 0  
        JOIN CapsPay.Cl_Client cl  WITH (NOLOCK)
            ON cl.Client_Id = ig.Client_Id  
               AND cl.Is_Deleted = 0  
  LEFT JOIN CapsPay.Cl_Client pcl WITH (NOLOCK) ON pcl.Client_Id = cl.Client_Parent_Id AND pcl.Is_Deleted=0  
    WHERE ig.Printed_Checks_File_Reference_Id IS NULL  
          AND ig.Is_Sent_To_Accounting = 1  
		  AND cl.Client_Org_Id IS NOT NULL
		  AND proj.Project_Org_Id IS NOT NULL
		  AND ((cl.Client_Parent_Id IS NOT NULL AND cl.Parent_Client_Org_Id IS NOT NULL) or (cl.Parent_Client_Org_Id IS NULL AND cl.Client_Parent_Id IS NULL))
          AND ig.Is_Deleted = 0  AND ig.File_Reference_Id IS NOT NULL
          AND ig.Hold_Release_On >= DATEADD(DAY, -1, DATEDIFF(DAY, 0, GETDATE()))  
    ORDER BY invoiceGroupId;  
  

END;