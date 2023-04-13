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
           proj.Proj_Name AS projName,
           cl.Client_Name AS clientName,
           cl.Am_Customer_Num AS customerNum,
		   proj.Project_Org_Id as projectOrgId
    FROM CapsPay.Pr_Invoice_Group ig
        JOIN CapsPay.Cl_Project proj
            ON proj.Project_Id = ig.Project_Id
               AND proj.Is_Deleted = 0
        JOIN CapsPay.Cl_Client cl
            ON cl.Client_Id = ig.Client_Id
               AND cl.Is_Deleted = 0
    WHERE ig.Printed_Checks_File_Reference_Id IS NULL
          AND ig.Is_Sent_To_Accounting = 1
          AND ig.Is_Deleted = 0
          AND ig.Hold_Release_On >= DATEADD(DAY, -1, DATEDIFF(DAY, 0, GETDATE()))
    ORDER BY invoiceGroupId;

END;