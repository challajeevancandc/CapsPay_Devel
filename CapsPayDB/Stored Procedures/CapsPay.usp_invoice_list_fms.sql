CREATE PROCEDURE [CapsPay].[usp_invoice_list_fms]
(
    @P_Eor_Id TINYINT,
    @P_Invoice_Group_Id BIGINT,
    @P_Invoice_Num BIGINT,
    @P_Batch_Id BIGINT,
    @P_Office_Id TINYINT,
    @P_Client_Id INT,
    @P_Project_Id INT,
    @P_Batch_Type VARCHAR(15),
    @P_Ig_Status VARCHAR(15),
    @P_Show_Active BIT,
    @P_User_Id INT,
    @P_Pay_Date_From DATE,
    @P_Pay_Date_To DATE,
    @P_Pageoffset INT,
    @P_Pagelimit INT,
    @Is_Fms_Request BIT,
    @P_show_Auto_Mode BIT
)
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;


BEGIN

    DROP TABLE IF EXISTS #tmp_ig_list_all;
    --Total Ig count for Pagination
    CREATE TABLE #tmp_ig_list_all
    (
        Invoice_group_id BIGINT,
        --Invoice_Num BIGINT,
        --Batch_Id VARCHAR(1000),
        --Client_Name VARCHAR(100),
        --Am_Customer_Num VARCHAR(15),
        --Proj_Name VARCHAR(45),
        --Credit_Terms VARCHAR(10),
        --Report_Group_Id SMALLINT,
        --Batch_type VARCHAR(15),
        Invoice_Date DATE
    );

    IF (@P_Invoice_Group_Id IS NOT NULL)
    BEGIN
        INSERT INTO #tmp_ig_list_all
        SELECT Ig.Invoice_Group_Id,
               NULL AS Invoice_Num,
               NULL AS Batch_Id,
               NULL AS Client_Name,
               NULL AS Am_Customer_Num,
               NULL AS Proj_Name,
               NULL AS Credit_Terms,
               ISNULL(proj.Report_Group_Id, cl.Report_Group_Id) AS Report_Group_Id,
               NULL AS Batch_Type,
               Ig.Pay_Date AS Invoice_Date
        FROM CapsPay.Pr_Invoice_Group Ig
            JOIN CapsPay.Cl_Client cl
                ON cl.Client_Id = Ig.Client_Id
                   AND cl.Is_Deleted = 0
            JOIN CapsPay.Cl_Project proj
                ON proj.Project_Id = Ig.Project_Id
                   AND proj.Is_Deleted = 0
        WHERE Ig.Is_Sent_To_Accounting = IIF((@P_Show_Active IS NOT NULL AND @P_Show_Active = 0), 1, 0)
              AND Ig.Is_Deleted = 0
              AND Ig.Invoice_Group_Id = @P_Invoice_Group_Id
              AND ISNULL(Ig.Status, '') != 'Running'
              AND ISNULL(Ig.Status, '') != 'ERRORED';
    END;
    DROP TABLE IF EXISTS #tmp_ig_details;
    SELECT ig.Invoice_group_id,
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
                ) AS ClientId,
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
                ) AS AmCustomerNum,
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
                ) AS officeName
    INTO #tmp_ig_details
    FROM #tmp_ig_list_all ig
    WHERE @Is_Fms_Request = 1;



    SELECT t1.Invoice_group_id,
           t2.Invoice_Date,
           t1.batchList,
           t1.invoiceNum,
           t1.clientName,
           t1.ClientId,
           t1.AmCustomerNum,
           t1.projectName,
           t1.projectId,
           t1.OfficeId,
           t1.officeName
    FROM #tmp_ig_details t1
        JOIN #tmp_ig_list_all t2
            ON t2.Invoice_group_id = t1.Invoice_group_id;



END;



