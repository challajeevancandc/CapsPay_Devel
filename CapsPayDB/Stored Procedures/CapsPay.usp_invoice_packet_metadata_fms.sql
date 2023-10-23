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
        Invoice_Date DATE
    );


    SET @sql
        = N'INSERT INTO #tmp_ig_list_all
        SELECT Ig.Invoice_Group_Id,
               Ig.Pay_Date AS Invoice_Date
        FROM CapsPay.Pr_Invoice_Group Ig
        WHERE Ig.Is_Sent_To_Accounting = 1
              AND Ig.Is_Deleted = 0
              AND ISNULL(Ig.Status, '''') != ''Running''
              AND ISNULL(Ig.Status, '''') != ''ERRORED''
			  AND ISNULL(Ig.Status, '''') != ''QUEUE''
			  AND ig.File_Reference_Id IS NULL
			  AND Ig.Fms_File_Uploaded_On IS NULL
			  and ig.is_ready_to_push_fms = 1
		ORDER BY Ig.Invoice_Group_Id ' + @orderBy + N' OFFSET 0 ROWS FETCH NEXT ' + CONVERT(VARCHAR, @P_Limit)
          + N' ROWS ONLY';

    PRINT @sql;
    EXEC sp_executesql @sql;

    SET @sql
        = N'INSERT INTO #tmp_ig_list_all
        SELECT Ig.Invoice_Group_Id,
               Ig.Pay_Date AS Invoice_Date
        FROM CapsPay.Pr_Invoice_Group Ig
        WHERE Ig.Is_Sent_To_Accounting = 1
              AND Ig.Is_Deleted = 0
              AND ISNULL(Ig.Status, '''') != ''Running''
              AND ISNULL(Ig.Status, '''') != ''ERRORED''
			  AND ISNULL(Ig.Status, '''') != ''QUEUE''
			  AND ig.File_Reference_Id IS NULL
			  AND Ig.Fms_File_Uploaded_On IS NOT NULL
			  and ig.is_ready_to_push_fms = 0
			  AND DATEDIFF(HOUR,Ig.Fms_File_Uploaded_On,GETDATE())>=2
		ORDER BY Ig.Invoice_Group_Id ' + @orderBy + N' OFFSET 0 ROWS FETCH NEXT ' + CONVERT(VARCHAR, @P_Limit)
          + N' ROWS ONLY';

    PRINT @sql;
    EXEC sp_executesql @sql;

    DROP TABLE IF EXISTS #tmp_ig_details;
    SELECT ig.Invoice_group_id AS invoiceGroupId,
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
                ) AS batchList,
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
                ) AS invoiceNum,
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
                ) AS clientId,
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
                ) AS parentClientId,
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
                ) AS amCustomerNum,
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
                ) AS projectId,
           STUFF(
           (
               SELECT DISTINCT
                      CONCAT(',', Office.Office_Id)
               FROM CapsPay.Ax_Office Office
                   JOIN CapsPay.Pr_Invoice_Group ing
                       ON ing.Invoice_Office_Id = Office.Office_Id
               WHERE Office.Is_Deleted = 0
                     AND ing.Invoice_Group_Id = ig.Invoice_group_id
               FOR XML PATH('')
           ),
           1,
           1,
           ''
                ) AS OfficeId,
           STUFF(
           (
               SELECT DISTINCT
                      CONCAT(',', Office.Process_Center_Name)
               FROM CapsPay.Ax_Office Office
                   JOIN CapsPay.Pr_Invoice_Group ing
                       ON ing.Invoice_Office_Id = Office.Office_Id
               WHERE Office.Is_Deleted = 0
                     AND ing.Invoice_Group_Id = ig.Invoice_group_id
               FOR XML PATH('')
           ),
           1,
           1,
           ''
                ) AS officeName,
           ig.Invoice_Date AS invoiceDate
    FROM #tmp_ig_list_all ig;
END;
GO