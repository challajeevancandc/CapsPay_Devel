SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE [CapsPay].[usp_get_work_list]
    (
        @P_Eor_Id INT,
        @P_Proj_Id INT,
        @P_Batch_Id INT,
        @P_Client_Type_Id INT,
        @P_Office_Id INT,
        @P_Coordinator_User_Id INT,
        @P_Batch_Status VARCHAR(15),
        @P_From_Due_Date DATE,
        @P_To_Due_Date DATE
    )
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

        WITH Batch_tc_count (batch_id, num_cards)
        AS (SELECT   Tch.batch_id,
                     COUNT(*) AS Num_cards
            FROM     Capspay.Tc_Timecard_Header tch
            WHERE    Tch.is_deleted = 0
            GROUP BY Tch.batch_id)
        SELECT   pb.Batch_Id AS batchId,
                 pb.Office_Id AS officeId,
                 ofc.office_abrev AS officeName,
                 coor.Coordinator_User_Id AS coordinatorUserId,
                 CONCAT(sysusr.Last_Name, ' ', sysusr.First_Name) AS coordinatorName,
                 cl.Client_Id AS clientId,
                 cl.Client_Name AS clientName,
                 proj.Project_Id AS projectId,
                 proj.Proj_Name AS projectName,
                 pb.Due_Date AS dueDate,
                 pb.Arrival_Date_Time AS batchArrivalDate,
                 pb.Work_Start_Date AS workStartDate,
                 ISNULL(Tc.num_cards, 0) AS numberOfTimecards,
                 CASE WHEN 0 = 1
                           AND Pb.is_rxd_from_client = 1
                           AND Pb.batch_status = 'Open' THEN 'Submitted'
                      WHEN Ig.is_finalized IS NULL THEN Pb.batch_status
                      WHEN Ig.is_finalized = 0 THEN 'Pre-Invoiced'
                      WHEN Ig.is_check_numbers_assigned = 1 THEN 'Invoiced-cp'
                      WHEN Ig.is_finalized = 1 THEN 'Invoiced'
                      ELSE Ig.status
                 END AS batchStatus,
				 ISNULL(pb.Is_Master_Filed, 0) AS isMasterfiled,
				 pb.Master_Filed_Updated_By AS masterfiledUpdatedBy,
				 COALESCE(sys_mt.User_Id, '') AS masterfiledUpdatedUser,
				 ISNULL(pb.Is_Checked_Keyed, 0) AS isKeyed,
				 pb.Checked_Keyed_Updated_By AS keyedUpdatedBy,
				 COALESCE(sys_ky.User_Id, '') AS keyedUpdatedUser,
				 ISNULL(pb.Is_Audit_Sent, 0) AS isAuditSent,
				 format(pb.Audit_Sent, 'yyyy-MM-dd') AS auditSent,
				 ISNULL(pb.Is_Followed_Up, 0) AS isFollowedUp,
				 FORMAT(pb.Followed_Up, 'yyyy-MM-dd') AS followedUp,
				 COALESCE(pb.Notes, '') AS notes
        FROM     CapsPay.Pa_Batch pb 
                 INNER JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id
                                                       AND proj.Is_Deleted = 0
                 INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = proj.Client_Id
                                                    AND cl.Is_Deleted = 0
                 INNER JOIN CapsPay.Cl_Client_Coordinators coor ON coor.Client_Id = cl.Client_Id
                                                                   AND coor.Is_Deleted = 0
                 INNER JOIN CapsPay.Ax_Office ofc ON ofc.Office_Id = pb.Office_Id
                                                     AND ofc.Is_Deleted = 0
                 LEFT OUTER JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Id = pb.Invoice_Id
                                                           AND inv.Is_Deleted = 0
                 LEFT OUTER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                                                                AND ig.Is_Deleted = 0
                 INNER JOIN CapsPay.Sys_Security_User sysusr ON sysusr.Security_User_Id = coor.Coordinator_User_Id
                                                                AND sysusr.Is_Deleted = 0
                 LEFT OUTER JOIN Batch_tc_count tc ON Tc.batch_id = Pb.batch_id
				 LEFT JOIN CapsPay.Sys_Security_User sys_mt ON sys_mt.Security_User_Id = pb.Master_Filed_Updated_By
				 LEFT JOIN CapsPay.Sys_Security_User sys_ky ON sys_ky.Security_User_Id = pb.Checked_Keyed_Updated_By
        WHERE    pb.Is_Deleted = 0
                 AND cl.Eor_Id = @P_Eor_Id
                 AND ISNULL(ig.Is_Sent_To_Accounting, 0) = 0
				 AND (@P_Proj_Id IS NULL
                         OR proj.Project_Id = @P_Proj_Id)
                 AND (@P_Batch_Id IS NULL
                         OR pb.Batch_Id = @P_Batch_Id)
                 AND (@P_Client_Type_Id IS NULL
                         OR cl.Client_Type_Id = @P_Client_Type_Id)
                 AND (@P_Office_Id IS NULL
                         OR pb.Office_Id = @P_Office_Id)
                 AND (@P_Coordinator_User_Id IS NULL
                         OR coor.Coordinator_User_Id = @P_Coordinator_User_Id)
                 AND coor.Coordinator_Type = 'M'
                 AND (@P_From_Due_Date IS NULL
                         OR pb.Due_Date >= @P_From_Due_Date)
                 AND (@P_To_Due_Date IS NULL
                         OR pb.Due_Date <= @P_To_Due_Date)
                 AND (@P_Batch_Status IS NULL
                         OR @P_Batch_Status = CASE WHEN Ig.is_finalized IS NULL THEN
                                                       Pb.batch_status
                                                   WHEN Ig.is_finalized = 0 THEN
                                                       'Pre-Invoiced'
                                                   WHEN Ig.is_check_numbers_assigned = 1 THEN
                                                       'Invoiced-cp'
                                                   WHEN Ig.is_finalized = 1 THEN
                                                       'Invoiced'
                                                   ELSE Ig.status
                                              END)
        ORDER BY pb.Batch_Id DESC;
    END;
GO