SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE PROCEDURE [CapsPay].[usp_get_work_list]
(
    @P_Eor_Id INT,
    @P_Client_Id INT,
    @P_Proj_Id INT,
    @P_Batch_Id INT,
    @P_Client_Type_Id INT,
    @P_Project_Type_Id INT,
    @P_Office_Id INT,
    @P_Coordinator_User_Id INT,
    @P_Batch_Status VARCHAR(100),
    @P_From_Due_Date DATE,
    @P_To_Due_Date DATE,
    @P_Updated_By INT,
    @P_Client_Parent_Id INT,
    @check_Print_Date DATE
)
WITH RECOMPILE
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    BEGIN TRY

        DECLARE @office VARCHAR(30);
        DECLARE @clientIds VARCHAR(500);

        ;WITH offices
        AS (SELECT DISTINCT
                   ofc.Office_Id AS office
            FROM CapsPay.Cl_Client_Coordinators ccl
                JOIN CapsPay.Sys_Security_User sys
                    ON sys.Security_User_Id = ccl.Coordinator_User_Id
                JOIN CapsPay.Ax_Office ofc
                    ON ofc.Office_Id = sys.Office_Id
                       AND ofc.Is_Deleted = 0
            WHERE ccl.Coordinator_User_Id = @P_Coordinator_User_Id
                  AND ccl.Is_Deleted = 0
                  AND ccl.Coordinator_Type = 'M')
        SELECT @office = STUFF(
                         (
                             SELECT DISTINCT
                                    CONCAT(',', a.office)
                             FROM offices a
                             ORDER BY CONCAT(',', a.office)
                             FOR XML PATH('')
                         ),
                         1,
                         1,
                         ''
                              );

        IF @P_Office_Id IS NOT NULL
        BEGIN
            SET @office = @office + ',' + CAST(@P_Office_Id AS VARCHAR(1));
        END;
        IF @office IS NULL
        BEGIN
            SET @office = @P_Office_Id;
        END;

        IF @P_Client_Parent_Id IS NOT NULL
        BEGIN
            SELECT @clientIds = STUFF(
                                (
                                    SELECT DISTINCT
                                           CONCAT(',', cl.Client_Id)
                                    FROM CapsPay.Cl_Client cl
                                    WHERE (
                                              cl.Client_Parent_Id = @P_Client_Parent_Id
                                              OR cl.Client_Id = @P_Client_Parent_Id
                                          )
                                          AND cl.Is_Active = 1
                                          AND cl.Is_Deleted = 0
                                    ORDER BY CONCAT(',', cl.Client_Id)
                                    FOR XML PATH('')
                                ),
                                1,
                                1,
                                ''
                                     );
        END;
        WITH officeIds
        AS (SELECT value
            FROM STRING_SPLIT(@office, ',')),
             batchStatus
        AS (SELECT value
            FROM STRING_SPLIT(@P_Batch_Status, ',')),
             clients
        AS (SELECT value
            FROM STRING_SPLIT(@clientIds, ',')),
             worklist
        AS (SELECT pb.Batch_Id AS batchId,
                   pb.Office_Id AS officeId,
                   ofc.Office_Abrev AS officeName,
                   coor.Coordinator_User_Id AS coordinatorUserId,
                   cl.Client_Id AS clientId,
                   cl.Client_Name AS clientName,
                   proj.Project_Id AS projectId,
                   proj.Proj_Name AS projectName,
                   pb.Due_Date AS dueDate,
                   CASE
                       WHEN ofc.Office_Abrev = 'NY' THEN
                           FORMAT(
                                     DATEADD(
                                                HOUR,
                                                +3,
                                                IIF(ISNULL(pb.Arrival_Time, '') = '',
                                                    pb.Arrival_Date_Time,
                                                    CONVERT(
                                                               DATETIME,
                                                               CONCAT(
                                                                         CONVERT(DATE, pb.Arrival_Date_Time),
                                                                         ' ',
                                                                         pb.Arrival_Time
                                                                     )
                                                           ))
                                            ),
                                     'yyyy-MM-dd HH:mm:ss'
                                 )
                       ELSE
                           FORMAT(
                                     IIF(ISNULL(pb.Arrival_Time, '') = '',
                                         pb.Arrival_Date_Time,
                                         CONVERT(
                                                    DATETIME,
                                                    CONCAT(CONVERT(DATE, pb.Arrival_Date_Time), ' ', pb.Arrival_Time)
                                                )),
                                     'yyyy-MM-dd HH:mm:ss'
                                 )
                   END AS batchArrivalDate,
                   pb.Work_Start_Date AS workStartDate,
                   CASE
                       WHEN 0 = 1
                            AND pb.Is_Rxd_From_Client = 1
                            AND pb.Batch_Status = 'Open' THEN
                           'Submitted'
                       WHEN pb.Is_Etc_Batch = 1
                            AND pb.Batch_Status = 'Submitted' THEN
                           'Submitted/ETC'
                       WHEN ig.Is_Finalized IS NULL THEN
                           pb.Batch_Status
                       WHEN ig.Is_Finalized = 0 THEN
                           'Pre-Invoiced'
                       WHEN ig.Is_Sent_To_Accounting = 1 THEN
                           'Sent to GL'
                       WHEN ig.Is_Check_Numbers_Assigned = 1 THEN
                           'Invoiced-cp'
                       WHEN ig.Is_Finalized = 1 THEN
                           'Invoiced'
                       ELSE
                           ig.Status
                   END AS batchStatus,
                   ISNULL(pb.Is_Master_Filed, 0) AS isMasterfiled,
                   pb.Master_Filed_Updated_By AS masterfiledUpdatedBy,
                   ISNULL(pb.Is_Checked_Keyed, 0) AS isKeyed,
                   pb.Checked_Keyed_Updated_By AS keyedUpdatedBy,
                   ISNULL(pb.Is_Audit_Sent, 0) AS isAuditSent,
                   FORMAT(pb.Audit_Sent, 'yyyy-MM-dd') AS auditSent,
                   ISNULL(pb.Is_Followed_Up, 0) AS isFollowedUp,
                   FORMAT(pb.Followed_Up, 'yyyy-MM-dd') AS followedUp,
                   ISNULL(pb.Notes, '') AS notes,
                   ISNULL(pb.Is_QC_QA, 0) AS isQCQA,
                   pb.QC_QA_Updated_By AS qcqaUpdatedBy,
                   FORMAT(pb.QC_QA_Updated_On, 'yyyy-MM-dd HH:mm:ss') AS qcqaUpdatedOn,
                   FORMAT(pb.Master_Filed_Updated_On, 'yyyy-MM-dd HH:mm:ss') AS masterfiledUpdatedOn,
                   FORMAT(pb.Checked_Keyed_Updated_On, 'yyyy-MM-dd HH:mm:ss') AS keyedUpdatedOn,
                   FORMAT(pb.Audit_Sent_Updated_On, 'yyyy-MM-dd HH:mm:ss') AS auditSentUpdatedOn,
                   FORMAT(pb.Followed_Up_Updated_On, 'yyyy-MM-dd HH:mm:ss') AS followedUpUpdatedOn,
                   FORMAT(pb.Notes_Updated_On, 'yyyy-MM-dd HH:mm:ss') AS notesUpdatedOn,
                   CASE
                       WHEN pb.Master_Filed_Updated_By IS NULL THEN
                           0
                       ELSE
                           1
                   END AS isMasterfiledModified,
                   CASE
                       WHEN pb.Checked_Keyed_Updated_By IS NULL THEN
                           0
                       ELSE
                           1
                   END AS isKeyedModified,
                   CASE
                       WHEN pb.QC_QA_Updated_By IS NULL THEN
                           0
                       ELSE
                           1
                   END AS isQCQAModified,
                   pb.Updated_By AS updateUser,
                   ISNULL(pb.Is_Client_Approved, 0) AS isClientApproved,
                   FORMAT(pb.Client_Approved_On, 'yyyy-MM-dd') AS clientApprovedOn,
                   FORMAT(pb.Client_Approved_Updated_On, 'yyyy-MM-dd HH:mm:ss') AS clientApprovedUpdatedOn,
                   CASE
                       WHEN ig.Approval_Status = 1 THEN
                           'Client Approved'
                       WHEN ig.Approval_Status = 2 THEN
                           'No Approval Required'
                       WHEN ig.Approval_Status = 3 THEN
                           'Invoice Only'
                       ELSE
                           ''
                   END AS approvalStatus,
                   FORMAT(pb.Check_Print_Date, 'yyyy-MM-dd') AS checkPrintDate,
                   ISNULL(pb.Audit_Sent_Time, '') AS auditSentTime,
                   cl.Am_Customer_Num AS amCustomerNum,
                   ISNULL(ps.Payroll_Source, '') AS batchSource,
                   pb.Batch_Description AS batchDescription,
                   FORMAT(pb.Client_Requested_CheckPrint_Date, 'yyyy-MM-dd') AS clientReqCheckDate
            FROM CapsPay.Pa_Batch pb
                INNER JOIN CapsPay.Cl_Project proj
                    ON proj.Project_Id = pb.Project_Id
                       AND proj.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Client cl
                    ON cl.Client_Id = proj.Client_Id
                       AND cl.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Client_Coordinators coor
                    ON coor.Client_Id = cl.Client_Id
                       AND coor.Is_Deleted = 0
                INNER JOIN CapsPay.Ax_Office ofc
                    ON ofc.Office_Id = pb.Office_Id
                       AND ofc.Is_Deleted = 0
                LEFT JOIN CapsPay.Payroll_Source ps
                    ON ps.Payroll_Source_Id = pb.Payroll_Soruce_Id
                       AND ps.Is_Deleted = 0
                LEFT OUTER JOIN CapsPay.Pr_Invoice inv
                    ON inv.Invoice_Id = pb.Invoice_Id
                       AND inv.Is_Deleted = 0
                LEFT OUTER JOIN CapsPay.Pr_Invoice_Group ig
                    ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                       AND ig.Is_Deleted = 0
                INNER JOIN CapsPay.Sys_Security_User usr
                    ON usr.Security_User_Id = coor.Coordinator_User_Id
                       AND usr.Office_Id = pb.Office_Id


            --LEFT JOIN CapsPay.Vi_Interface_Batch vb ON vb.Batch_Id = pb.Batch_Id AND vb.Is_Deleted=0  
            WHERE pb.Is_Deleted = 0
                  AND cl.Client_Name NOT LIKE 'TEST%'
                  AND cl.Am_Customer_Num != 'TEST02'
                  AND cl.Eor_Id = @P_Eor_Id
                  AND
                  (
                      @P_Updated_By IS NULL
                      OR pb.Updated_By = @P_Updated_By
                  )
                  AND
                  (
                      (@P_Client_Parent_Id IS NULL)
                      OR cl.Client_Id IN
                         (
                             SELECT * FROM clients
                         )
                  )
                  AND
                  (
                      @P_Client_Id IS NULL
                      OR cl.Client_Id = @P_Client_Id
                  )
                  AND
                  (
                      @P_Proj_Id IS NULL
                      OR proj.Project_Id = @P_Proj_Id
                  )
                  AND
                  (
                      @P_Batch_Id IS NULL
                      OR pb.Batch_Id = @P_Batch_Id
                  )
                  AND pb.Batch_Type NOT IN ( 'Adjustment', 'Reissue-Checks' )
                  AND
                  (
                      (CASE
                           WHEN (
                                    pb.Is_Etc_Batch = 1
                                    OR pb.Is_Internal_Use = 0
                                )
                                AND ISNULL(pb.Batch_Status, 0) NOT IN ( 'Open' ) THEN
                               1
                           ELSE
                               0
                       END = 1
                      )
                      OR
                      (
                          pb.Is_Etc_Batch = 0
                          AND pb.Is_Internal_Use = 1
                      )
                  )
                  AND
                  (
                      @P_Client_Type_Id IS NULL
                      OR cl.Client_Type_Id = @P_Client_Type_Id
                  )
                  AND
                  (
                      @P_Project_Type_Id IS NULL
                      OR proj.Contract_Type_Id = @P_Project_Type_Id
                  )
                  AND
                  (
                      (
                          @P_Office_Id IS NULL
                          AND @P_Coordinator_User_Id IS NULL
                      )
                      OR pb.Office_Id IN
                         (
                             SELECT * FROM officeIds
                         )
                  )
                  AND
                  (
                      @P_Coordinator_User_Id IS NULL
                      OR coor.Coordinator_User_Id = @P_Coordinator_User_Id
                  )
                  AND
                  (
                      @check_Print_Date IS NULL
                      OR pb.Check_Print_Date = @check_Print_Date
                  )
                  AND coor.Coordinator_Type = 'M'
                  AND
                  (
                      @P_From_Due_Date IS NULL
                      OR
                      (
                          pb.Is_Internal_Use = 0
                          AND pb.Due_Date IS NULL
                          AND pb.Created_On >= @P_From_Due_Date
                          AND pb.Created_On <= @P_To_Due_Date
                      )
                      OR
                      (
                          pb.Is_Etc_Batch = 1
                          AND pb.Due_Date IS NULL
                          AND pb.Created_On >= @P_From_Due_Date
                          AND pb.Created_On <= @P_To_Due_Date
                      )
                      OR (pb.Due_Date >= @P_From_Due_Date)
                      OR
                      ( --vb.Interface_Batch_Id IS NOT NULL  
                          pb.Source = 'VENUE'
                          AND pb.Batch_Status = 'Open'
                          AND pb.Due_Date IS NULL
                      )
                  )
                  AND IIF(pb.Is_Etc_Batch = 1 AND pb.Batch_Status = 'Rejected', 1, 0) = 0
                  AND
                  (
                      @P_To_Due_Date IS NULL
                      OR
                      (
                          pb.Is_Internal_Use = 0
                          AND pb.Due_Date IS NULL
                      )
                      OR
                      (
                          pb.Is_Etc_Batch = 1
                          AND pb.Due_Date IS NULL
                      )
                      OR (pb.Due_Date <= @P_To_Due_Date)
                      OR
                      ( --vb.Interface_Batch_Id IS NOT NULL  
                          pb.Source = 'VENUE'
                          AND pb.Batch_Status = 'Open'
                          AND pb.Due_Date IS NULL
                      )
                  )
                  AND
                  (
                      (
                          @P_Batch_Status IS NULL
                          AND ISNULL(pb.Batch_Status, '') != 'Unclaimed'
                          AND
                          (
                              ig.Is_Sent_To_Accounting = 0
                              OR ig.Invoice_Group_Id IS NULL
                          )
                      )
                      OR @P_Batch_Status = 'All'
                      OR
                      (
                          pb.Is_Etc_Batch = 1
                          AND EXISTS
            (
                SELECT 1 FROM batchStatus WHERE value = 'SubmittedETC'
            )
                          AND NOT EXISTS
            (
                SELECT 1 FROM batchStatus WHERE value = 'Submitted'
            )
                          AND pb.Batch_Status = 'Submitted'
                      )
                      OR
                      (
                          pb.Is_Etc_Batch = 0
                          AND EXISTS
            (
                SELECT 1 FROM batchStatus WHERE value = 'Submitted'
            )
                          AND NOT EXISTS
            (
                SELECT 1 FROM batchStatus WHERE value = 'SubmittedETC'
            )
                          AND pb.Batch_Status = 'Submitted'
                      )
                      OR
                      (
                          EXISTS
            (
                SELECT 1 FROM batchStatus WHERE value = 'Submitted'
            )
                          AND EXISTS
            (
                SELECT 1 FROM batchStatus WHERE value = 'SubmittedETC'
            )
                          AND pb.Batch_Status = 'Submitted'
                      )
                      OR (CASE
                              WHEN ig.Is_Finalized IS NULL THEN
                                  pb.Batch_Status
                              WHEN ig.Is_Finalized = 0 THEN
                                  'Pre-Invoiced'
                              WHEN ig.Is_Sent_To_Accounting = 1 THEN
                                  'Sent to GL'
                              WHEN ig.Is_Check_Numbers_Assigned = 1 THEN
                                  'Invoiced-cp'
                              WHEN ig.Is_Finalized = 1 THEN
                                  'Invoiced'
                              ELSE
                                  ig.Status
                          END
                         ) IN
                         (
                             SELECT value
                             FROM batchStatus
                             WHERE value NOT IN ( 'SubmittedETC', 'Submitted' )
                         )
                  )
            UNION ALL
            SELECT pb.Batch_Id AS batchId,
                   pb.Office_Id AS officeId,
                   ofc.Office_Abrev AS officeName,
                   coor.Coordinator_User_Id AS coordinatorUserId,
                   cl.Client_Id AS clientId,
                   cl.Client_Name AS clientName,
                   proj.Project_Id AS projectId,
                   proj.Proj_Name AS projectName,
                   pb.Due_Date AS dueDate,
                   CASE
                       WHEN ofc.Office_Abrev = 'NY' THEN
                           FORMAT(
                                     DATEADD(
                                                HOUR,
                                                +3,
                                                IIF(ISNULL(pb.Arrival_Time, '') = '',
                                                    pb.Arrival_Date_Time,
                                                    CONVERT(
                                                               DATETIME,
                                                               CONCAT(
                                                                         CONVERT(DATE, pb.Arrival_Date_Time),
                                                                         ' ',
                                                                         pb.Arrival_Time
                                                                     )
                                                           ))
                                            ),
                                     'yyyy-MM-dd HH:mm:ss'
                                 )
                       ELSE
                           FORMAT(
                                     IIF(ISNULL(pb.Arrival_Time, '') = '',
                                         pb.Arrival_Date_Time,
                                         CONVERT(
                                                    DATETIME,
                                                    CONCAT(CONVERT(DATE, pb.Arrival_Date_Time), ' ', pb.Arrival_Time)
                                                )),
                                     'yyyy-MM-dd HH:mm:ss'
                                 )
                   END AS batchArrivalDate,
                   pb.Work_Start_Date AS workStartDate,
                   CASE
                       WHEN 0 = 1
                            AND pb.Is_Rxd_From_Client = 1
                            AND pb.Batch_Status = 'Open' THEN
                           'Submitted'
                       WHEN pb.Is_Etc_Batch = 1
                            AND pb.Batch_Status = 'Submitted' THEN
                           'Submitted/ETC'
                       WHEN ig.Is_Finalized IS NULL THEN
                           pb.Batch_Status
                       WHEN ig.Is_Finalized = 0 THEN
                           'Pre-Invoiced'
                       WHEN ig.Is_Sent_To_Accounting = 1 THEN
                           'Sent to GL'
                       WHEN ig.Is_Check_Numbers_Assigned = 1 THEN
                           'Invoiced-cp'
                       WHEN ig.Is_Finalized = 1 THEN
                           'Invoiced'
                       ELSE
                           ig.Status
                   END AS batchStatus,
                   ISNULL(pb.Is_Master_Filed, 0) AS isMasterfiled,
                   pb.Master_Filed_Updated_By AS masterfiledUpdatedBy,
                   ISNULL(pb.Is_Checked_Keyed, 0) AS isKeyed,
                   pb.Checked_Keyed_Updated_By AS keyedUpdatedBy,
                   ISNULL(pb.Is_Audit_Sent, 0) AS isAuditSent,
                   FORMAT(pb.Audit_Sent, 'yyyy-MM-dd') AS auditSent,
                   ISNULL(pb.Is_Followed_Up, 0) AS isFollowedUp,
                   FORMAT(pb.Followed_Up, 'yyyy-MM-dd') AS followedUp,
                   ISNULL(pb.Notes, '') AS notes,
                   ISNULL(pb.Is_QC_QA, 0) AS isQCQA,
                   pb.QC_QA_Updated_By AS qcqaUpdatedBy,
                   FORMAT(pb.QC_QA_Updated_On, 'yyyy-MM-dd HH:mm:ss') AS qcqaUpdatedOn,
                   FORMAT(pb.Master_Filed_Updated_On, 'yyyy-MM-dd HH:mm:ss') AS masterfiledUpdatedOn,
                   FORMAT(pb.Checked_Keyed_Updated_On, 'yyyy-MM-dd HH:mm:ss') AS keyedUpdatedOn,
                   FORMAT(pb.Audit_Sent_Updated_On, 'yyyy-MM-dd HH:mm:ss') AS auditSentUpdatedOn,
                   FORMAT(pb.Followed_Up_Updated_On, 'yyyy-MM-dd HH:mm:ss') AS followedUpUpdatedOn,
                   FORMAT(pb.Notes_Updated_On, 'yyyy-MM-dd HH:mm:ss') AS notesUpdatedOn,
                   CASE
                       WHEN pb.Master_Filed_Updated_By IS NULL THEN
                           0
                       ELSE
                           1
                   END AS isMasterfiledModified,
                   CASE
                       WHEN pb.Checked_Keyed_Updated_By IS NULL THEN
                           0
                       ELSE
                           1
                   END AS isKeyedModified,
                   CASE
                       WHEN pb.QC_QA_Updated_By IS NULL THEN
                           0
                       ELSE
                           1
                   END AS isQCQAModified,
                   pb.Updated_By AS updateUser,
                   ISNULL(pb.Is_Client_Approved, 0) AS isClientApproved,
                   FORMAT(pb.Client_Approved_On, 'yyyy-MM-dd') AS clientApprovedOn,
                   FORMAT(pb.Client_Approved_Updated_On, 'yyyy-MM-dd HH:mm:ss') AS clientApprovedUpdatedOn,
                   CASE
                       WHEN ig.Approval_Status = 1 THEN
                           'Client Approved'
                       WHEN ig.Approval_Status = 2 THEN
                           'No Approval Required'
                       WHEN ig.Approval_Status = 3 THEN
                           'Invoice Only'
                       ELSE
                           ''
                   END AS approvalStatus,
                   FORMAT(pb.Check_Print_Date, 'yyyy-MM-dd') AS checkPrintDate,
                   ISNULL(pb.Audit_Sent_Time, '') AS auditSentTime,
                   cl.Am_Customer_Num AS amCustomerNum,
                   ISNULL(ps.Payroll_Source, '') AS batchSource,
                   pb.Batch_Description AS batchDescription,
                   FORMAT(pb.Client_Requested_CheckPrint_Date, 'yyyy-MM-dd') AS clientReqCheckDate
            FROM CapsPay.Pa_Batch pb
                INNER JOIN CapsPay.Cl_Project proj
                    ON proj.Project_Id = pb.Project_Id
                       AND proj.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Client cl
                    ON cl.Client_Id = proj.Client_Id
                       AND cl.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Client_Coordinators coor
                    ON coor.Client_Id = cl.Client_Id
                       AND coor.Is_Deleted = 0
                INNER JOIN CapsPay.Ax_Office ofc
                    ON ofc.Office_Id = pb.Office_Id
                       AND ofc.Is_Deleted = 0
                LEFT JOIN CapsPay.Payroll_Source ps
                    ON ps.Payroll_Source_Id = pb.Payroll_Soruce_Id
                       AND ps.Is_Deleted = 0
                LEFT OUTER JOIN CapsPay.Pr_Invoice inv
                    ON inv.Invoice_Id = pb.Invoice_Id
                       AND inv.Is_Deleted = 0
                LEFT OUTER JOIN CapsPay.Pr_Invoice_Group ig
                    ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                       AND ig.Is_Deleted = 0
                INNER JOIN CapsPay.Sys_Security_User usr
                    ON usr.Security_User_Id = coor.Coordinator_User_Id
                       AND usr.Office_Id = pb.Office_Id
            WHERE pb.Is_Deleted = 0
                  AND cl.Client_Name = 'TEST SCREENING THE MOVIE, LLC'
                  AND cl.Eor_Id = @P_Eor_Id
                  AND
                  (
                      @P_Updated_By IS NULL
                      OR pb.Updated_By = @P_Updated_By
                  )
                  AND
                  (
                      (@P_Client_Parent_Id IS NULL)
                      OR cl.Client_Id IN
                         (
                             SELECT * FROM clients
                         )
                  )
                  AND
                  (
                      @P_Client_Id IS NULL
                      OR cl.Client_Id = @P_Client_Id
                  )
                  AND
                  (
                      @P_Proj_Id IS NULL
                      OR proj.Project_Id = @P_Proj_Id
                  )
                  AND
                  (
                      @P_Batch_Id IS NULL
                      OR pb.Batch_Id = @P_Batch_Id
                  )
                  AND pb.Batch_Type NOT IN ( 'Adjustment', 'Reissue-Checks' )
                  AND
                  (
                      (CASE
                           WHEN (
                                    pb.Is_Etc_Batch = 1
                                    OR pb.Is_Internal_Use = 0
                                )
                                AND ISNULL(pb.Batch_Status, 0) NOT IN ( 'Open' ) THEN
                               1
                           ELSE
                               0
                       END = 1
                      )
                      OR
                      (
                          pb.Is_Etc_Batch = 0
                          AND pb.Is_Internal_Use = 1
                      )
                  )
                  AND
                  (
                      @P_Client_Type_Id IS NULL
                      OR cl.Client_Type_Id = @P_Client_Type_Id
                  )
                  AND
                  (
                      @P_Project_Type_Id IS NULL
                      OR proj.Contract_Type_Id = @P_Project_Type_Id
                  )
                  AND
                  (
                      (
                          @P_Office_Id IS NULL
                          AND @P_Coordinator_User_Id IS NULL
                      )
                      OR pb.Office_Id IN
                         (
                             SELECT * FROM officeIds
                         )
                  )
                  AND
                  (
                      @P_Coordinator_User_Id IS NULL
                      OR coor.Coordinator_User_Id = @P_Coordinator_User_Id
                  )
                  AND
                  (
                      @check_Print_Date IS NULL
                      OR pb.Check_Print_Date = @check_Print_Date
                  )
                  AND coor.Coordinator_Type = 'M'
                  AND
                  (
                      @P_From_Due_Date IS NULL
                      OR
                      (
                          pb.Is_Internal_Use = 0
                          AND pb.Due_Date IS NULL
                          AND pb.Created_On >= @P_From_Due_Date
                          AND pb.Created_On <= @P_To_Due_Date
                      )
                      OR
                      (
                          pb.Is_Etc_Batch = 1
                          AND pb.Due_Date IS NULL
                          AND pb.Created_On >= @P_From_Due_Date
                          AND pb.Created_On <= @P_To_Due_Date
                      )
                      OR pb.Due_Date >= @P_From_Due_Date
                  )
                  AND IIF(pb.Is_Etc_Batch = 1 AND pb.Batch_Status = 'Rejected', 1, 0) = 0
                  AND
                  (
                      @P_To_Due_Date IS NULL
                      OR
                      (
                          pb.Is_Internal_Use = 0
                          AND pb.Due_Date IS NULL
                      )
                      OR
                      (
                          pb.Is_Etc_Batch = 1
                          AND pb.Due_Date IS NULL
                      )
                      OR pb.Due_Date <= @P_To_Due_Date
                  )
                  AND
                  (
                      (
                          @P_Batch_Status IS NULL
                          AND ISNULL(pb.Batch_Status, '') != 'Unclaimed'
                          AND
                          (
                              ig.Is_Sent_To_Accounting = 0
                              OR ig.Invoice_Group_Id IS NULL
                          )
                      )
                      OR @P_Batch_Status = 'All'
                      OR
                      (
                          pb.Is_Etc_Batch = 1
                          AND EXISTS
            (
                SELECT 1 FROM batchStatus WHERE value = 'SubmittedETC'
            )
                          AND NOT EXISTS
            (
                SELECT 1 FROM batchStatus WHERE value = 'Submitted'
            )
                          AND pb.Batch_Status = 'Submitted'
                      )
                      OR
                      (
                          pb.Is_Etc_Batch = 0
                          AND EXISTS
            (
                SELECT 1 FROM batchStatus WHERE value = 'Submitted'
            )
                          AND NOT EXISTS
            (
                SELECT 1 FROM batchStatus WHERE value = 'SubmittedETC'
            )
                          AND pb.Batch_Status = 'Submitted'
                      )
                      OR
                      (
                          EXISTS
            (
                SELECT 1 FROM batchStatus WHERE value = 'Submitted'
            )
                          AND EXISTS
            (
                SELECT 1 FROM batchStatus WHERE value = 'SubmittedETC'
            )
                          AND pb.Batch_Status = 'Submitted'
                      )
                      OR (CASE
                              WHEN ig.Is_Finalized IS NULL THEN
                                  pb.Batch_Status
                              WHEN ig.Is_Finalized = 0 THEN
                                  'Pre-Invoiced'
                              WHEN ig.Is_Sent_To_Accounting = 1 THEN
                                  'Sent to GL'
                              WHEN ig.Is_Check_Numbers_Assigned = 1 THEN
                                  'Invoiced-cp'
                              WHEN ig.Is_Finalized = 1 THEN
                                  'Invoiced'
                              ELSE
                                  ig.Status
                          END
                         ) IN
                         (
                             SELECT value
                             FROM batchStatus
                             WHERE value NOT IN ( 'SubmittedETC', 'Submitted' )
                         )
                  )),
             worklisttimecards
        AS (SELECT wls.*,
                   ISNULL(tc.Num_cards, 0) AS numberOfTimecards,
                   ISNULL(tc.totalGross, 0.00) AS batchTotalGross
            FROM worklist wls
                LEFT JOIN
                (
                    SELECT tch.Batch_Id,
                           COUNT(*) AS Num_cards,
                           SUM(tch.Total_Gross) AS totalGross
                    FROM worklist wls
                        INNER JOIN CapsPay.Tc_Timecard_Header tch
                            ON tch.Batch_Id = wls.batchId
                    WHERE tch.Is_Deleted = 0
                    GROUP BY tch.Batch_Id
                ) tc
                    ON tc.Batch_Id = wls.batchId),
             worklistresults
        AS (SELECT wls.*,
                   ISNULL(sys_mt.User_Id, '') AS masterfiledUpdatedUser,
                   ISNULL(sys_ky.User_Id, '') AS keyedUpdatedUser,
                   CONCAT(sysusr.Last_Name, ' ', sysusr.First_Name) AS coordinatorName,
                   ISNULL(sys_qc.User_Id, '') AS qcqaUpdatedUser,
                   ISNULL(sys_user.User_Id, '') AS userId,
                   0 AS totalBatches,
                   0 AS workListHistoryId,
                   '01-details' AS detailType
            FROM worklisttimecards wls
                INNER JOIN CapsPay.Sys_Security_User sysusr
                    ON sysusr.Security_User_Id = wls.coordinatorUserId
                LEFT JOIN CapsPay.Sys_Security_User sys_mt
                    ON sys_mt.Security_User_Id = wls.masterfiledUpdatedBy
                LEFT JOIN CapsPay.Sys_Security_User sys_ky
                    ON sys_ky.Security_User_Id = wls.keyedUpdatedBy
                LEFT JOIN CapsPay.Sys_Security_User sys_qc
                    ON sys_qc.Security_User_Id = wls.qcqaUpdatedBy
                LEFT JOIN CapsPay.Sys_Security_User sys_user
                    ON sys_user.Security_User_Id = wls.updateUser),
             worklisthistory
        AS (SELECT wls.batchId,
                   0 AS officeId,
                   '' AS officeName,
                   0 AS coordinatorUserId,
                   0 AS clientId,
                   '' AS clientName,
                   0 AS projectId,
                   '' AS projectName,
                   '' AS dueDate,
                   '' AS batchArrivalDate,
                   '' AS workStartDate,
                   '' AS batchStatus,
                   ISNULL(wlh.Is_Master_Filed, 0) AS isMasterfiled,
                   ISNULL(wlh.Master_Filed_Updated_By, 0) AS masterfiledUpdatedBy,
                   ISNULL(wlh.Is_Checked_Keyed, 0) AS isKeyed,
                   ISNULL(wlh.Checked_Keyed_Updated_By, 0) AS keyedUpdatedBy,
                   ISNULL(wlh.Is_Audit_Sent, 0) AS isAuditSent,
                   FORMAT(wlh.Audit_Sent, 'yyyy-MM-dd') AS auditSent,
                   ISNULL(wlh.Is_Followed_Up, 0) AS isFollowedUp,
                   FORMAT(wlh.Followed_Up, 'yyyy-MM-dd') AS followedUp,
                   ISNULL(wlh.Notes, '') AS notes,
                   ISNULL(wlh.Is_QC_QA, 0) AS isQCQA,
                   ISNULL(wlh.QC_QA_Updated_By, 0) AS qcqaUpdatedBy,
                   FORMAT(wlh.QC_QA_Updated_On, 'yyyy-MM-dd HH:mm:ss') AS qcqaUpdatedOn,
                   FORMAT(wlh.Master_Filed_Updated_On, 'yyyy-MM-dd HH:mm:ss') AS masterfiledUpdatedOn,
                   FORMAT(wlh.Checked_Keyed_Updated_On, 'yyyy-MM-dd HH:mm:ss') AS keyedUpdatedOn,
                   FORMAT(wlh.Audit_Sent_Updated_On, 'yyyy-MM-dd HH:mm:ss') AS auditSentUpdatedOn,
                   FORMAT(wlh.Followed_Up_Updated_On, 'yyyy-MM-dd HH:mm:ss') AS followedUpUpdatedOn,
                   FORMAT(wlh.Notes_Updated_On, 'yyyy-MM-dd HH:mm:ss') AS notesUpdatedOn,
                   0 AS isMasterfiledModified,
                   0 AS isKeyedModified,
                   0 AS isQCQAModified,
                   0 AS updateUser,
                   ISNULL(wlh.Is_Client_Approved, 0) AS isClientApproved,
                   FORMAT(wlh.Client_Approved_On, 'yyyy-MM-dd') AS clientApprovedOn,
                   FORMAT(wlh.Client_Approved_Updated_On, 'yyyy-MM-dd HH:mm:ss') AS clientApprovedUpdatedOn,
                   0 AS numberOfTimecards,
                   0.00 AS batchTotalGross,
                   ISNULL(sys_mt.User_Id, '') AS masterfiledUpdatedUser,
                   ISNULL(sys_ky.User_Id, '') AS keyedUpdatedUser,
                   '' AS coordinatorName,
                   ISNULL(sys_qc.User_Id, '') AS qcqaUpdatedUser,
                   '' AS userId,
                   0 AS totalBatches,
                   wlh.Work_List_History_Id AS workListHistoryId,
                   '02-History' AS detailType,
                   approvalStatus,
                   checkPrintDate,
                   wlh.Audit_Sent_Time AS auditSentTime,
                   '' AS amCustomerNum,
                   ISNULL(wls.batchSource, '') AS batchSource,
                   ISNULL(wls.batchDescription, '') AS batchDescription,
                   wls.clientReqCheckDate AS clientReqCheckDate
            FROM CapsPay.Work_List_History wlh
                JOIN worklist wls
                    ON wlh.Batch_Id = wls.batchId
                LEFT JOIN CapsPay.Sys_Security_User sys_mt
                    ON sys_mt.Security_User_Id = wlh.Master_Filed_Updated_By
                LEFT JOIN CapsPay.Sys_Security_User sys_ky
                    ON sys_ky.Security_User_Id = wlh.Checked_Keyed_Updated_By
                LEFT JOIN CapsPay.Sys_Security_User sys_qc
                    ON sys_qc.Security_User_Id = wlh.QC_QA_Updated_By)
        SELECT *
        FROM
        (
            SELECT batchId,
                   officeId,
                   officeName,
                   coordinatorUserId,
                   clientId,
                   clientName,
                   projectId,
                   projectName,
                   dueDate,
                   batchArrivalDate,
                   workStartDate,
                   batchStatus,
                   isMasterfiled,
                   masterfiledUpdatedBy,
                   isKeyed,
                   keyedUpdatedBy,
                   isAuditSent,
                   auditSent,
                   isFollowedUp,
                   followedUp,
                   notes,
                   isQCQA,
                   qcqaUpdatedBy,
                   qcqaUpdatedOn,
                   masterfiledUpdatedOn,
                   keyedUpdatedOn,
                   auditSentUpdatedOn,
                   followedUpUpdatedOn,
                   notesUpdatedOn,
                   isMasterfiledModified,
                   isKeyedModified,
                   isQCQAModified,
                   updateUser,
                   isClientApproved,
                   clientApprovedOn,
                   clientApprovedUpdatedOn,
                   numberOfTimecards,
                   batchTotalGross,
                   masterfiledUpdatedUser,
                   keyedUpdatedUser,
                   coordinatorName,
                   qcqaUpdatedUser,
                   userId,
                   totalBatches,
                   workListHistoryId,
                   detailType,
                   approvalStatus,
                   checkPrintDate,
                   auditSentTime,
                   amCustomerNum,
                   batchSource,
                   batchDescription,
                   clientReqCheckDate
            FROM worklistresults
            UNION ALL
            SELECT batchId,
                   officeId,
                   officeName,
                   coordinatorUserId,
                   clientId,
                   clientName,
                   projectId,
                   projectName,
                   dueDate,
                   batchArrivalDate,
                   workStartDate,
                   batchStatus,
                   isMasterfiled,
                   masterfiledUpdatedBy,
                   isKeyed,
                   keyedUpdatedBy,
                   isAuditSent,
                   auditSent,
                   isFollowedUp,
                   followedUp,
                   notes,
                   isQCQA,
                   qcqaUpdatedBy,
                   qcqaUpdatedOn,
                   masterfiledUpdatedOn,
                   keyedUpdatedOn,
                   auditSentUpdatedOn,
                   followedUpUpdatedOn,
                   notesUpdatedOn,
                   isMasterfiledModified,
                   isKeyedModified,
                   isQCQAModified,
                   updateUser,
                   isClientApproved,
                   clientApprovedOn,
                   clientApprovedUpdatedOn,
                   numberOfTimecards,
                   batchTotalGross,
                   masterfiledUpdatedUser,
                   keyedUpdatedUser,
                   coordinatorName,
                   qcqaUpdatedUser,
                   userId,
                   totalBatches,
                   workListHistoryId,
                   detailType,
                   approvalStatus,
                   checkPrintDate,
                   auditSentTime,
                   amCustomerNum,
                   batchSource,
                   batchDescription,
                   clientReqCheckDate
            FROM worklisthistory
            UNION ALL
            SELECT 0 AS batchId,
                   0 AS officeId,
                   '' AS officeName,
                   0 AS coordinatorUserId,
                   0 AS clientId,
                   '' AS clientName,
                   0 AS projectId,
                   '' AS projectName,
                   '' AS dueDate,
                   '' AS batchArrivalDate,
                   '' AS workStartDate,
                   '' AS batchStatus,
                   0 AS isMasterfiled,
                   '' AS masterfiledUpdatedBy,
                   0 AS isKeyed,
                   '' AS keyedUpdatedBy,
                   0 AS isAuditSent,
                   '' AS auditSent,
                   0 AS isFollowedUp,
                   '' AS followedUp,
                   '' AS notes,
                   0 AS isQCQA,
                   '' AS qcqaUpdatedBy,
                   '' AS qcqaUpdatedOn,
                   '' AS masterfiledUpdatedOn,
                   '' AS keyedUpdatedOn,
                   '' AS auditSentUpdatedOn,
                   '' AS followedUpUpdatedOn,
                   '' AS notesUpdatedOn,
                   0 AS isMasterfiledModified,
                   0 AS isKeyedModified,
                   0 AS isQCQAModified,
                   0 AS updateUser,
                   0 AS isClientApproved,
                   '' AS clientApprovedOn,
                   '' AS clientApprovedUpdatedOn,
                   SUM(worklistresults.numberOfTimecards) AS numberOfTimecards,
                   SUM(worklistresults.batchTotalGross) AS batchTotalGross,
                   '' AS masterfiledUpdatedUser,
                   '' AS keyedUpdatedUser,
                   '' AS coordinatorName,
                   '' AS qcqaUpdatedUser,
                   '' AS userId,
                   COUNT(DISTINCT worklistresults.batchId) AS totalBatches,
                   0 AS workListHistoryId,
                   '03-Totals' AS detailType,
                   '' AS approvalStatus,
                   '' AS checkPrintDate,
                   '' AS auditSentTime,
                   '' AS amCustomerNum,
                   '' AS batchSource,
                   '' AS batchDescription,
                   '' AS clientReqCheckDate
            FROM worklistresults
        ) AS finalresults
        ORDER BY CASE
                     WHEN detailType = '03-Totals' THEN
                         99
                     WHEN detailType = '02-History' THEN
                         98
                     ELSE
                         0
                 END,
                 dueDate ASC,
                 batchArrivalDate ASC,
                 CASE
                     WHEN batchStatus = 'Open' THEN
                         1
                     ELSE
                         99
                 END,
                 batchStatus ASC;

    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS Errornumber,
               ERROR_SEVERITY() AS Errorseverity,
               ERROR_STATE() AS Errorstate,
               ERROR_PROCEDURE() AS Errorprocedure,
               ERROR_LINE() AS Errorline,
               ERROR_MESSAGE() AS Errormessage;
    END CATCH;
END;