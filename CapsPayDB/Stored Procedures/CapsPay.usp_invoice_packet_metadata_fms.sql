CREATE PROCEDURE [CapsPay].[usp_invoice_packet_metadata_fms]
(@P_Limit INT)
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

BEGIN
    DECLARE @Hour INT = DATEPART(HOUR, GETDATE());
    DECLARE @orderBy VARCHAR(4) = IIF(@Hour >= 30, 'DESC', 'ASC');
    DECLARE @sql NVARCHAR(MAX);
    DROP TABLE IF EXISTS #tmp_ig_list_all;
    --Total Ig count for Pagination  
    CREATE TABLE #tmp_ig_list_all
    (
        invoiceGroupId BIGINT,
        eorId TINYINT,
        officeId TINYINT,
        officeName VARCHAR(45),

        payDate DATE,
        clientId INT,
        projectId INT,
        clientName VARCHAR(100),
        projectName VARCHAR(45),
        amCustomerNumber VARCHAR(15),
        clientParentId INT,
        clientParentName VARCHAR(100),
        projectOrgId INT,
        clientOrgId INT,
        parentClientOrgId INT,
		isSentToAccounting BIT,
		updateUser INT
    );
    SET @sql
        = N'INSERT INTO #tmp_ig_list_all  
        SELECT Ig.Invoice_Group_Id,  
      ig.Eor_id as eorId,  
      ig.Office_Id as officeId,  
      Office.Office_Abrev as officeName,  
      Ig.Pay_Date AS Pay_Date,  
      ig.client_id as clientId,  
      ig.project_id as projectId,  
      cl.client_name as clientName,  
      proj.proj_name as projectName,  
      cl.am_customer_num,  
      IIF(cl.Client_Parent_Id=cl.Client_Id,NULL,pcl.client_id) as clientParentId,  
      IIF(cl.Client_Parent_Id=cl.Client_Id,NULL,pcl.client_name) as clientParentName,    
      proj.Project_Org_Id as projectOrgId,  
      cl.Client_Org_Id,  
      IIF(cl.Client_Parent_Id=cl.Client_Id,NULL,cl.Parent_Client_Org_Id) as Parent_Client_Org_Id,
	  ig.Is_Sent_To_Accounting as isSentToAccounting,
	  ig.updated_by updateUser
        FROM CapsPay.Pr_Invoice_Group Ig   
       JOIN  CapsPay.Ax_Office Office  
             ON Ig.Office_Id = Office.Office_Id  
               AND Office.Is_Deleted = 0  
    JOIN CapsPay.Cl_Client cl on ig.client_id=cl.client_id and cl.is_deleted=0  
    JOIN CapsPay.Cl_Project proj on proj.project_id = ig.project_id and proj.is_deleted=0  
    LEFT JOIN CapsPay.Cl_Client pcl on pcl.client_id = cl.client_parent_id and pcl.is_deleted=0  
        WHERE Ig.Is_Sent_To_Accounting = 1  
              AND Ig.Is_Deleted = 0  
              AND ISNULL(Ig.Status, '''') = ''Processed''  
     AND ig.File_Reference_Id IS NULL  
     AND Ig.Fms_File_Uploaded_On IS NULL  
     and ig.is_ready_to_push_fms = 1
	 AND proj.Project_Org_Id IS NOT NULL  
     AND cl.Client_Org_Id IS NOT NULL	 
	 AND ((cl.Client_Parent_Id IS NOT NULL AND cl.Parent_Client_Org_Id IS NOT NULL) or (cl.Parent_Client_Org_Id IS NULL AND cl.Client_Parent_Id IS NULL))
  ORDER BY Ig.Invoice_Group_Id ' + @orderBy + N' OFFSET 0 ROWS FETCH NEXT ' + CONVERT(VARCHAR, @P_Limit)
          + N' ROWS ONLY';
    EXEC sp_executesql @sql;
    SET @sql

        = N'INSERT INTO #tmp_ig_list_all  
        SELECT Ig.Invoice_Group_Id,  
      ig.Eor_id as eorId,  
      ig.Office_Id as officeId,  
      Office.Office_Abrev as officeName,  
      Ig.Pay_Date AS Pay_Date,  
      ig.client_id as clientId,  
      ig.project_id as projectId,  
      cl.client_name as clientName,  
      proj.proj_name as projectName,  
      cl.am_customer_num,  

      IIF(cl.Client_Parent_Id=cl.Client_Id,NULL,pcl.client_id) as clientParentId,  
      IIF(cl.Client_Parent_Id=cl.Client_Id,NULL,pcl.client_name) as clientParentName,  
      proj.Project_Org_Id as projectOrgId,  
      cl.Client_Org_Id,  
      IIF(cl.Client_Parent_Id=cl.Client_Id,NULL,cl.Parent_Client_Org_Id) as Parent_Client_Org_Id,
	  ig.Is_Sent_To_Accounting as isSentToAccounting,
	  ig.updated_by updateUser

        FROM CapsPay.Pr_Invoice_Group Ig  
    JOIN  CapsPay.Ax_Office Office  
             ON Ig.Office_Id = Office.Office_Id  
               AND Office.Is_Deleted = 0  
    JOIN CapsPay.Cl_Client cl on ig.client_id=cl.client_id and cl.is_deleted=0  
    JOIN CapsPay.Cl_Project proj on proj.project_id = ig.project_id and proj.is_deleted=0  
    LEFT JOIN CapsPay.Cl_Client pcl on pcl.client_id = cl.client_parent_id and pcl.is_deleted=0  
        WHERE Ig.Is_Sent_To_Accounting = 1  
              AND Ig.Is_Deleted = 0  
              AND ISNULL(Ig.Status, '''') = ''Processed''  
     AND ig.File_Reference_Id IS NULL  
     AND Ig.Fms_File_Uploaded_On IS NOT NULL  
     and ig.is_ready_to_push_fms = 0  

	 AND proj.Project_Org_Id IS NOT NULL  
     AND cl.Client_Org_Id IS NOT NULL
	 AND ((cl.Client_Parent_Id IS NOT NULL AND cl.Parent_Client_Org_Id IS NOT NULL) or (cl.Parent_Client_Org_Id IS NULL AND cl.Client_Parent_Id IS NULL))

     AND DATEDIFF(HOUR,Ig.Fms_File_Uploaded_On,GETDATE())>=2  
  ORDER BY Ig.Invoice_Group_Id ' + @orderBy + N' OFFSET 0 ROWS FETCH NEXT ' + CONVERT(VARCHAR, @P_Limit)
          + N' ROWS ONLY';
    EXEC sp_executesql @sql;
    DROP TABLE IF EXISTS #tmp_ig_details;
    SELECT ig.invoiceGroupId AS invoiceGroupId,
           CONVERT(VARCHAR(4000),
                   STUFF(
                   (
                       SELECT DISTINCT
                              CONCAT(',', pb.Batch_Id)
                       FROM CapsPay.Pr_Invoice inv
                           JOIN CapsPay.Pa_Batch pb
                               ON pb.Invoice_Id = inv.Invoice_Id
                                  AND pb.Is_Deleted = 0
                       WHERE inv.Invoice_Group_Id = ig.invoiceGroupId
                       FOR XML PATH('')
                   ),
                   1,
                   1,
                   ''
                        )
                  ) AS batchList,
		    (
               SELECT MAX(pb.Batch_Id)
               FROM CapsPay.Pr_Invoice inv
			   JOIN CapsPay.Pa_Batch pb 
			   ON pb.Invoice_Id = inv.Invoice_Id
			   AND pb.Is_Deleted=0
               WHERE inv.Invoice_Group_Id = ig.invoiceGroupId
                     AND inv.Is_Deleted = 0
            ) AS batchId,
           (
               SELECT MAX(inv.Invoice_Num)
               FROM CapsPay.Pr_Invoice inv
               WHERE inv.Invoice_Group_Id = ig.invoiceGroupId
                     AND inv.Is_Deleted = 0
           ) AS invoiceNumber,
           ig.clientName AS clientName,
           ig.clientId AS clientId,
           ig.clientParentName AS clientParentName,
           ig.clientParentId AS clientParentId,
           ig.amCustomerNumber AS amCustomerNumber,
           ig.projectName AS projectName,
           ig.projectId AS projectId,
           (

               SELECT MAX(COALESCE(pb.Report_Group_Id,proj.Report_Group_Id, cl.Report_Group_Id))
               FROM CapsPay.Pr_Invoice_Group ing
			   	JOIN CapsPay.Pr_Invoice inv
					ON inv.Invoice_Group_Id = ing.Invoice_Group_Id 
					AND inv.Is_Deleted = 0 
					JOIN CapsPay.Pa_Batch pb
					ON pb.Invoice_Id = inv.Invoice_Id
					AND pb.Is_Deleted = 0
                   JOIN CapsPay.Cl_Client cl
                       ON cl.Client_Id = ing.Client_Id
                          AND cl.Is_Deleted = 0
                   JOIN CapsPay.Cl_Project proj
                       ON proj.Project_Id = ing.Project_Id
                          AND proj.Is_Deleted = 0
               WHERE ing.Invoice_Group_Id = ig.invoiceGroupId AND ing.Is_Deleted =0
           ) AS Reportgroupid,
           ig.payDate AS payDate,
           ig.eorId,
           ig.officeId,
           ig.officeName,
           ig.projectOrgId,
           ig.clientOrgId,
           ig.parentClientOrgId,

		   ig.isSentToAccounting,
		   ig.updateUser

    FROM #tmp_ig_list_all ig;
END;