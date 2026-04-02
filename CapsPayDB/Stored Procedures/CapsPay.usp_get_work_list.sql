SET ANSI_NULLS ON;
GO

SET QUOTED_IDENTIFIER ON;
GO

CREATE PROCEDURE [CapsPay].[usp_get_work_list]
(
    @P_Eor_Id                INT,
    @P_Client_Id             INT,
    @P_Proj_Id               INT,
    @P_Batch_Id              INT,
    @P_Client_Type_Id        INT,
    @P_Project_Type_Id       INT,
    @P_Office_Id             INT,
    @P_Coordinator_User_Id   INT,
    @P_Batch_Status          VARCHAR(100),
    @P_From_Due_Date         DATE,
    @P_To_Due_Date           DATE,
    @P_Updated_By            INT,
    @P_Client_Parent_Id      INT,
    @check_Print_Date        DATE
)
WITH RECOMPILE
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    BEGIN TRY

        DECLARE @office     VARCHAR(30);
        DECLARE @clientIds  VARCHAR(500);

        /* ============================================================
           OFFICE LIST
        ============================================================ */
        ;WITH offices AS
        (
            SELECT DISTINCT
                   ofc.Office_Id AS office
            FROM CapsPay.Cl_Client_Coordinators ccl
            JOIN CapsPay.Sys_Security_User sys
                ON sys.Security_User_Id = ccl.Coordinator_User_Id
            JOIN CapsPay.Ax_Office ofc
                ON ofc.Office_Id = sys.Office_Id
               AND ofc.Is_Deleted = 0
            WHERE ccl.Coordinator_User_Id = @P_Coordinator_User_Id
              AND ccl.Is_Deleted = 0
              AND ccl.Coordinator_Type = 'M'
        )
        SELECT @office =
            STUFF((
                SELECT ',' + CAST(o.office AS VARCHAR(10))
                FROM offices o
                FOR XML PATH('')
            ), 1, 1, '');

        IF @P_Office_Id IS NOT NULL
            SET @office = CONCAT(@office, ',', @P_Office_Id);

        IF @office IS NULL
            SET @office = @P_Office_Id;

        /* ============================================================
           CLIENT IDS BY PARENT
        ============================================================ */
        IF @P_Client_Parent_Id IS NOT NULL
        BEGIN
            SELECT @clientIds =
                STUFF((
                    SELECT ',' + CAST(cl.Client_Id AS VARCHAR(10))
                    FROM CapsPay.Cl_Client cl
                    WHERE (cl.Client_Parent_Id = @P_Client_Parent_Id
                        OR cl.Client_Id = @P_Client_Parent_Id)
                      AND cl.Is_Active = 1
                      AND cl.Is_Deleted = 0
                    FOR XML PATH('')
                ), 1, 1, '');
        END;

        /* ============================================================
           WORKLIST
        ============================================================ */
        ;WITH
        officeIds AS (
            SELECT value FROM STRING_SPLIT(@office, ',')
        ),
        batchStatus AS (
            SELECT value FROM STRING_SPLIT(@P_Batch_Status, ',')
        ),
        clients AS (
            SELECT value FROM STRING_SPLIT(@clientIds, ',')
        ),

        worklist AS
        (
            SELECT
                pb.Batch_Id                    AS batchId,
                pb.Office_Id                   AS officeId,
                ofc.Office_Abrev               AS officeName,
                coor.Coordinator_User_Id       AS coordinatorUserId,
                cl.Client_Id                   AS clientId,
                cl.Client_Name                 AS clientName,
                proj.Project_Id                AS projectId,
                proj.Proj_Name                 AS projectName,
                pb.Due_Date                    AS dueDate,

                CASE
                    WHEN ofc.Office_Abrev = 'NY'
                        THEN FORMAT(
                            DATEADD(HOUR, 3,
                                ISNULL(
                                    CONVERT(DATETIME,
                                        CONCAT(CONVERT(DATE, pb.Arrival_Date_Time), ' ', pb.Arrival_Time)),
                                    pb.Arrival_Date_Time
                                )
                            ),
                            'yyyy-MM-dd HH:mm:ss'
                        )
                    ELSE FORMAT(
                        ISNULL(
                            CONVERT(DATETIME,
                                CONCAT(CONVERT(DATE, pb.Arrival_Date_Time), ' ', pb.Arrival_Time)),
                            pb.Arrival_Date_Time
                        ),
                        'yyyy-MM-dd HH:mm:ss'
                    )
                END AS batchArrivalDate,

                pb.Work_Start_Date             AS workStartDate,

                CASE
                    WHEN pb.Is_Etc_Batch = 1 AND pb.Batch_Status = 'Submitted'
                        THEN 'Submitted/ETC'
                    WHEN ig.Is_Finalized IS NULL
                        THEN pb.Batch_Status
                    WHEN ig.Is_Finalized = 0
                        THEN 'Pre-Invoiced'
                    WHEN ig.Is_Sent_To_Accounting = 1
                        THEN 'Sent to GL'
                    WHEN ig.Is_Check_Numbers_Assigned = 1
                        THEN 'Invoiced-cp'
                    WHEN ig.Is_Finalized = 1
                        THEN 'Invoiced'
                    ELSE ig.Status
                END AS batchStatus,

                ISNULL(pb.Is_Master_Filed, 0)  AS isMasterfiled,
                ISNULL(pb.Is_Checked_Keyed, 0) AS isKeyed,
                ISNULL(pb.Is_Audit_Sent, 0)    AS isAuditSent,
                ISNULL(pb.Is_Followed_Up, 0)   AS isFollowedUp,
                ISNULL(pb.Is_QC_QA, 0)         AS isQCQA,
                ISNULL(pb.Notes, '')           AS notes,

                FORMAT(pb.Check_Print_Date, 'yyyy-MM-dd') AS checkPrintDate,
                cl.Am_Customer_Num             AS amCustomerNum,
                ISNULL(ps.Payroll_Source, '')  AS batchSource,
                pb.Batch_Description           AS batchDescription

            FROM CapsPay.Pa_Batch pb
            JOIN CapsPay.Cl_Project proj
                ON proj.Project_Id = pb.Project_Id
               AND proj.Is_Deleted = 0
            JOIN CapsPay.Cl_Client cl
                ON cl.Client_Id = proj.Client_Id
               AND cl.Is_Deleted = 0
            JOIN CapsPay.Cl_Client_Coordinators coor
                ON coor.Client_Id = cl.Client_Id
               AND coor.Is_Deleted = 0
            JOIN CapsPay.Ax_Office ofc
                ON ofc.Office_Id = pb.Office_Id
               AND ofc.Is_Deleted = 0
            LEFT JOIN CapsPay.Payroll_Source ps
                ON ps.Payroll_Source_Id = pb.Payroll_Soruce_Id
               AND ps.Is_Deleted = 0
            LEFT JOIN CapsPay.Pr_Invoice inv
                ON inv.Invoice_Id = pb.Invoice_Id
               AND inv.Is_Deleted = 0
            LEFT JOIN CapsPay.Pr_Invoice_Group ig
                ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
               AND ig.Is_Deleted = 0

            WHERE pb.Is_Deleted = 0
              AND cl.Client_Name NOT LIKE 'TEST%'
              AND cl.Eor_Id = @P_Eor_Id
        )

        SELECT *
        FROM worklist
        ORDER BY dueDate ASC, batchArrivalDate ASC;

    END TRY
    BEGIN CATCH
        SELECT
            ERROR_NUMBER()    AS ErrorNumber,
            ERROR_SEVERITY()  AS ErrorSeverity,
            ERROR_STATE()     AS ErrorState,
            ERROR_PROCEDURE() AS ErrorProcedure,
            ERROR_LINE()      AS ErrorLine,
            ERROR_MESSAGE()   AS ErrorMessage;
    END CATCH
END;
GO