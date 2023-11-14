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
        Invoice_group_id BIGINT,
        Invoice_Date DATE,
        eorId TINYINT,
        officeId TINYINT,
        officeName VARCHAR(45),
		Pay_Date DATE
    );


    SET @sql
        = N'INSERT INTO #tmp_ig_list_all
        SELECT Ig.Invoice_Group_Id,
               Ig.Pay_Date AS Invoice_Date,
			   ig.Eor_id as eorId,
			   ig.Office_Id as officeId,
			   Office.Process_Center_Name as officeName,
			   Ig.Pay_Date AS Pay_Date
        FROM CapsPay.Pr_Invoice_Group Ig 
		     JOIN  CapsPay.Ax_Office Office
             ON Ig.Office_Id = Office.Office_Id
               AND Office.Is_Deleted = 0
        WHERE Ig.Is_Sent_To_Accounting = 1
              AND Ig.Is_Deleted = 0
              AND ISNULL(Ig.Status, '''') = ''Processed''
			  AND ig.File_Reference_Id IS NULL
			  AND Ig.Fms_File_Uploaded_On IS NULL
			  and ig.is_ready_to_push_fms = 1
		ORDER BY Ig.Invoice_Group_Id ' + @orderBy + N' OFFSET 0 ROWS FETCH NEXT ' + CONVERT(VARCHAR, @P_Limit)
          + N' ROWS ONLY';

    EXEC sp_executesql @sql;

    SET @sql
        = N'INSERT INTO #tmp_ig_list_all
        SELECT Ig.Invoice_Group_Id,
               Ig.Pay_Date AS Invoice_Date,
			     ig.Eor_id as eorId,
			   ig.Office_Id as officeId,
			   Office.Process_Center_Name as officeName,
			   Ig.Pay_Date AS Pay_Date
        FROM CapsPay.Pr_Invoice_Group Ig
		  JOIN  CapsPay.Ax_Office Office
             ON Ig.Office_Id = Office.Office_Id
               AND Office.Is_Deleted = 0
        WHERE Ig.Is_Sent_To_Accounting = 1
              AND Ig.Is_Deleted = 0
              AND ISNULL(Ig.Status, '''') = ''Processed''
			  AND ig.File_Reference_Id IS NULL
			  AND Ig.Fms_File_Uploaded_On IS NOT NULL
			  and ig.is_ready_to_push_fms = 0
			  AND DATEDIFF(HOUR,Ig.Fms_File_Uploaded_On,GETDATE())>=2
		ORDER BY Ig.Invoice_Group_Id ' + @orderBy + N' OFFSET 0 ROWS FETCH NEXT ' + CONVERT(VARCHAR, @P_Limit)
          + N' ROWS ONLY';

    EXEC sp_executesql @sql;

    DROP TABLE IF EXISTS #tmp_ig_details;
    SELECT ig.Invoice_group_id AS invoiceGroupId,
           CONVERT(VARCHAR(4000),
                   STUFF(
                   (
                       SELECT DISTINCT
                              CONCAT(',', pb.Batch_Id)
                       FROM CapsPay.Pr_Invoice inv
                           JOIN CapsPay.Pa_Batch pb
                               ON pb.Invoice_Id = inv.Invoice_Id
                                  AND pb.Is_Deleted = 0
                       WHERE inv.Invoice_Group_Id = ig.Invoice_group_id
                       FOR XML PATH('')
                   ),
                   1,
                   1,
                   ''
                        )
                  ) AS batchList,
           CONVERT(VARCHAR(4000),
                   STUFF(
                   (
                       SELECT DISTINCT
                              CONCAT(',', inv.Invoice_Num)
                       FROM CapsPay.Pr_Invoice inv
                       WHERE inv.Invoice_Group_Id = ig.Invoice_group_id
                             AND inv.Is_Deleted = 0
                       FOR XML PATH('')
                   ),
                   1,
                   1,
                   ''
                        )
                  ) AS invoiceList,
           STUFF(
           (
               SELECT DISTINCT
                      CONCAT(',', cl.Client_Name)
               FROM CapsPay.Pr_Invoice inv
                   JOIN CapsPay.Pa_Batch pb
                       ON pb.Invoice_Id = inv.Invoice_Id
                          AND pb.Is_Deleted = 0
                   JOIN CapsPay.Cl_Project proj
                       ON proj.Project_Id = pb.Project_Id
                          AND proj.Is_Deleted = 0
                   JOIN CapsPay.Cl_Client cl
                       ON cl.Client_Id = proj.Client_Id
                          AND cl.Is_Deleted = 0
               WHERE inv.Invoice_Group_Id = ig.Invoice_group_id
               FOR XML PATH('')
           ),
           1,
           1,
           ''
                ) AS clientName,
           CONVERT(VARCHAR(4000),
                   STUFF(
                   (
                       SELECT DISTINCT
                              CONCAT(',', cl.Client_Id)
                       FROM CapsPay.Pr_Invoice inv
                           JOIN CapsPay.Pa_Batch pb
                               ON pb.Invoice_Id = inv.Invoice_Id
                                  AND pb.Is_Deleted = 0
                           JOIN CapsPay.Cl_Project proj
                               ON proj.Project_Id = pb.Project_Id
                                  AND proj.Is_Deleted = 0
                           JOIN CapsPay.Cl_Client cl
                               ON cl.Client_Id = proj.Client_Id
                                  AND cl.Is_Deleted = 0
                       WHERE inv.Invoice_Group_Id = ig.Invoice_group_id
                       FOR XML PATH('')
                   ),
                   1,
                   1,
                   ''
                        )
                  ) AS clientIds,
           STUFF(
           (
               SELECT DISTINCT
                      CONCAT(',', pcl.Client_Name)
               FROM CapsPay.Pr_Invoice inv
                   JOIN CapsPay.Pa_Batch pb
                       ON pb.Invoice_Id = inv.Invoice_Id
                          AND pb.Is_Deleted = 0
                   JOIN CapsPay.Cl_Project proj
                       ON proj.Project_Id = pb.Project_Id
                          AND proj.Is_Deleted = 0
                   JOIN CapsPay.Cl_Client cl
                       ON cl.Client_Id = proj.Client_Id
                          AND cl.Is_Deleted = 0
                   JOIN CapsPay.Cl_Client pcl
                       ON pcl.Client_Id = cl.Client_Parent_Id
                          AND pcl.Is_Deleted = 0
               WHERE inv.Invoice_Group_Id = ig.Invoice_group_id
               FOR XML PATH('')
           ),
           1,
           1,
           ''
                ) AS parentClientName,
           CONVERT(VARCHAR(4000),
                   STUFF(
                   (
                       SELECT DISTINCT
                              CONCAT(',', cl.Client_Parent_Id)
                       FROM CapsPay.Pr_Invoice inv
                           JOIN CapsPay.Pa_Batch pb
                               ON pb.Invoice_Id = inv.Invoice_Id
                                  AND pb.Is_Deleted = 0
                           JOIN CapsPay.Cl_Project proj
                               ON proj.Project_Id = pb.Project_Id
                                  AND proj.Is_Deleted = 0
                           JOIN CapsPay.Cl_Client cl
                               ON cl.Client_Id = proj.Client_Id
                                  AND cl.Is_Deleted = 0
                       WHERE inv.Invoice_Group_Id = ig.Invoice_group_id
                       FOR XML PATH('')
                   ),
                   1,
                   1,
                   ''
                        )
                  ) AS parentClientIds,
           CONVERT(VARCHAR(4000),
                   STUFF(
                   (
                       SELECT DISTINCT
                              CONCAT(',', cl.Am_Customer_Num)
                       FROM CapsPay.Pr_Invoice inv
                           JOIN CapsPay.Pa_Batch pb
                               ON pb.Invoice_Id = inv.Invoice_Id
                                  AND pb.Is_Deleted = 0
                           JOIN CapsPay.Cl_Project proj
                               ON proj.Project_Id = pb.Project_Id
                                  AND proj.Is_Deleted = 0
                           JOIN CapsPay.Cl_Client cl
                               ON cl.Client_Id = proj.Client_Id
                                  AND cl.Is_Deleted = 0
                       WHERE inv.Invoice_Group_Id = ig.Invoice_group_id
                       FOR XML PATH('')
                   ),
                   1,
                   1,
                   ''
                        )
                  ) AS amCustomerNumber,
           STUFF(
           (
               SELECT DISTINCT
                      CONCAT(',', proj.Proj_Name)
               FROM CapsPay.Pr_Invoice inv
                   JOIN CapsPay.Pa_Batch pb
                       ON pb.Invoice_Id = inv.Invoice_Id
                          AND pb.Is_Deleted = 0
                   JOIN CapsPay.Cl_Project proj
                       ON proj.Project_Id = pb.Project_Id
                          AND proj.Is_Deleted = 0
               WHERE inv.Invoice_Group_Id = ig.Invoice_group_id
               FOR XML PATH('')
           ),
           1,
           1,
           ''
                ) AS projectName,
           CONVERT(VARCHAR(4000),
                   STUFF(
                   (
                       SELECT DISTINCT
                              CONCAT(',', proj.Project_Id)
                       FROM CapsPay.Pr_Invoice inv
                           JOIN CapsPay.Pa_Batch pb
                               ON pb.Invoice_Id = inv.Invoice_Id
                                  AND pb.Is_Deleted = 0
                           JOIN CapsPay.Cl_Project proj
                               ON proj.Project_Id = pb.Project_Id
                                  AND proj.Is_Deleted = 0
                       WHERE inv.Invoice_Group_Id = ig.Invoice_group_id
                       FOR XML PATH('')
                   ),
                   1,
                   1,
                   ''
                        )
                  ) AS projectIds,
           (
               SELECT MAX(ISNULL(proj.Report_Group_Id, cl.Report_Group_Id))
               FROM CapsPay.Pr_Invoice_Group ing
                   JOIN CapsPay.Cl_Client cl
                       ON cl.Client_Id = ing.Client_Id
                          AND cl.Is_Deleted = 0
                   JOIN CapsPay.Cl_Project proj
                       ON proj.Project_Id = ing.Project_Id
                          AND proj.Is_Deleted = 0
               WHERE ing.Invoice_Group_Id = ig.Invoice_group_id
           ) AS Reportgroupid,
           ig.Invoice_Date AS invoiceDate,
		   ig.Pay_Date AS payDate,
           ig.eorId,
           ig.officeId,
           ig.officeName
    FROM #tmp_ig_list_all ig;
END;
GO