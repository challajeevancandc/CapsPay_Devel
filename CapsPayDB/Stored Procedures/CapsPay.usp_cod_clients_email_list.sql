SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE CapsPay.usp_cod_clients_email_list
AS
    BEGIN
        SET NOCOUNT ON;
        DROP TABLE IF EXISTS #tmp;

        CREATE TABLE #tmp
            (
                id                       INT           IDENTITY(1, 1),
                clientName               VARCHAR(500),
                projectName              VARCHAR(500),
                batchId                  BIGINT,
                workPeriod               VARCHAR(20),
                invoiceNumber            BIGINT,
                invoiceAmount            DECIMAL(18, 2),
                frFirstFollowedUpOn      DATETIME      NULL,
                frFollowedUpCount        INT,
                frFirstFollowUpHours     INT,
                frFollowUpHours          INT,
                emailRecipients          VARCHAR(4000),
                achDebitedHours          INT,
                frFirstFollowedUpOnHours INT,
                clientId                 BIGINT,
                officeId                 SMALLINT,
				invoiceGroupId           BIGINT
            );

        INSERT INTO #tmp
                    SELECT  DISTINCT
                            cl.Client_Name                                                           AS clientName,
                            proj.Proj_Name                                                           AS projectName,
                            pb.Batch_Id                                                              AS batchId,
                            ''                                                                       AS workPeriod,
                            inv.Invoice_Num                                                          AS invoiceNumber,
                            ig.Invoice_Amount                                                        AS invoiceAmount,
                            ig.FR_First_Followed_Up_On                                               AS frFirstFollowedUpOn,
                            ig.FR_Followed_Up_Count                                                  AS frFollowedUpCount,
                            cpro.FR_First_Follow_Up_Hours                                            AS frFirstFollowUpHours,
                            cpro.FR_Follow_Up_Hours                                                  AS frFollowUpHours,
                            ISNULL(cpro.Other_Invoice_Delivery, NULL)                                AS emailRecipients,
                            DATEDIFF(HOUR, ig.ACH_Debit_Date, GETDATE())                             AS achDebitedHours,
                            DATEDIFF(HOUR, ISNULL(ig.FR_First_Followed_Up_On, GETDATE()), GETDATE()) AS frFirstFollowedUpOnHours,
                            cl.Client_Id                                                             AS clientId,
                            ig.Office_Id                                                             AS officeId,
							ig.Invoice_Group_Id                                                      AS invoiceGroupId
                    FROM
                            CapsPay.Pr_Invoice_Group       ig
                        JOIN
                            CapsPay.Pr_Invoice             inv
                                ON inv.Invoice_Group_Id  = ig.Invoice_Group_Id
                                   AND  inv.Is_Deleted   = 0
                        JOIN
                            CapsPay.Pa_Batch               pb
                                ON pb.Invoice_Id         = inv.Invoice_Id
                                   AND  pb.Is_Deleted    = 0
                        JOIN
                            CapsPay.Cl_Project             proj
                                ON proj.Project_Id       = pb.Project_Id
                                   AND  proj.Is_Deleted  = 0
                        JOIN
                            CapsPay.Cl_Client              cl
                                ON cl.Client_Id          = proj.Client_Id
                                   AND  cl.Is_Deleted    = 0
                        JOIN
                            CapsPay.Cl_Client_Protocol     cpro
                                ON cpro.Client_Id        = cl.Client_Id
                                   AND  cpro.Is_Deleted  = 0
                        JOIN
                            CapsPay.Cl_Client_Coordinators clcod
                                ON clcod.Client_Id       = cl.Client_Id
                                   AND  clcod.Is_Deleted = 0
                        JOIN
                            CapsPay.Ax_Office              aa
                                ON aa.Office_Id          = ig.Office_Id
                                   AND  aa.Is_Deleted    = 0
                    WHERE
                            inv.Credit_Terms IN (
                                                    'COD CK', 'COD EFT'
                                                )
                            AND ig.Is_ACH_Debit                                                       = 1
                            AND ig.Is_ACH_Debit_Approved                                              = 0
                            AND ig.Is_Sent_To_Accounting                                              = 0
                            AND DATEDIFF(HOUR, ig.ACH_Debit_Date, GETDATE())                          >= cpro.FR_First_Follow_Up_Hours
                            AND
                                (
                                    ig.FR_First_Followed_Up_On IS NULL
                                    OR
                                        (
                                            ig.FR_First_Followed_Up_On IS NOT NULL
                                            AND DATEDIFF(HOUR, ig.FR_First_Followed_Up_On, GETDATE()) >= ig.FR_Followed_Up_Count
                                                                                                         * cpro.FR_Follow_Up_Hours
                                        )
                                );
        --AND cpro.Client_Protocol_Id=(SELECT MAX(iclpro.Client_Protocol_Id)
        --FROM CapsPay.Cl_Client_Protocol iclpro
        --WHERE iclpro.Client_Id=cpro.Client_Id
        --AND iclpro.Is_Deleted=0);

        DROP TABLE IF EXISTS #tmp_colist;
        SELECT
                t.id,
                STRING_AGG(usr.Email, ',') AS coEmail
        INTO
                #tmp_colist
        FROM
                #tmp                           t
            JOIN
                CapsPay.Cl_Client_Coordinators cl_co
                    ON cl_co.Client_Id       = t.clientId
                       AND  cl_co.Is_Deleted = 0
            JOIN
                CapsPay.Sys_Security_User      usr
                    ON usr.Security_User_Id  = cl_co.Coordinator_User_Id
                       AND  usr.Is_Deleted   = 0
                       AND  usr.Office_Id    = t.officeId
        GROUP BY
                id;

        SELECT
                t.*,
                tcolist.coEmail
        FROM
                #tmp        t
            LEFT JOIN
                #tmp_colist tcolist
                    ON tcolist.id = t.id;

    END;