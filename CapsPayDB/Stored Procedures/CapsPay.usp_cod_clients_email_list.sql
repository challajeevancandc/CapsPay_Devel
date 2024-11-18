SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE CapsPay.usp_cod_clients_email_list
AS
    BEGIN
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
        DROP TABLE IF EXISTS #tmp;

        CREATE TABLE #tmp
            (
                id                       INT           IDENTITY(1, 1),
                clientName               VARCHAR(4000),
                projectName              VARCHAR(4000),
                batchId                  VARCHAR(4000),
                workPeriod               VARCHAR(100),
                invoiceNumber            VARCHAR(4000),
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
                            ISNULL(cpro.Other_Invoice_Delivery, '')                                AS emailRecipients,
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
							AND pb.Batch_Type NOT IN ('Adjustment','FeeOnly','Reissue-Checks')
                            AND DATEDIFF(MINUTE, ig.ACH_Debit_Date, GETDATE())                          >= cpro.FR_First_Follow_Up_Hours*60
                            AND
                                (
                                    ig.FR_First_Followed_Up_On IS NULL
                                    OR
                                        (
                                            ig.FR_First_Followed_Up_On IS NOT NULL
                                            AND DATEDIFF(HOUR, ig.FR_First_Followed_Up_On, GETDATE()) >= CONVERT( INT ,ig.FR_Followed_Up_Count)
                                                                                                         * CONVERT( INT ,cpro.FR_Follow_Up_Hours)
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

		DROP TABLE IF EXISTS #workdates;
		SELECT t.invoiceGroupId,MIN(tcg.Work_Start_Date) AS Work_Start_Date,MAX(tcg.Work_End_Date) AS Work_End_Date
		INTO #workdates
		FROM #tmp t
		JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id=t.invoiceGroupId AND ps.Is_Deleted=0		
		JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0
		JOIN CapsPay.tc_timecard_gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id AND tcg.Is_Deleted=0
		GROUP BY t.invoiceGroupId
		
		UPDATE t SET t.workPeriod=CONCAT(FORMAT(Work_Start_Date,'MM/dd/yyyy'),' - ', FORMAT(Work_End_Date,'MM/dd/yyyy'))
		FROM #tmp t
		JOIN #workdates w ON w.invoiceGroupId = t.invoiceGroupId

		DROP TABLE IF EXISTS #clientName
		SELECT clientName.invoiceGroupId,STRING_AGG(clientName.clientName,', ') AS clientName
		INTO #clientName
		FROM (
		SELECT DISTINCT invoiceGroupId, clientName
		FROM #tmp) clientName
		GROUP BY clientName.invoiceGroupId

		DROP TABLE IF EXISTS #projectName
		SELECT projectName.invoiceGroupId,STRING_AGG(projectName.projectName,', ') AS projectName
		INTO #projectName
		FROM (
		SELECT DISTINCT invoiceGroupId, projectName
		FROM #tmp) projectName
		GROUP BY projectName.invoiceGroupId

		DROP TABLE IF EXISTS #batchId
		SELECT batchId.invoiceGroupId,STRING_AGG(batchId.batchId,', ') AS batchId
		INTO #batchId
		FROM (
		SELECT DISTINCT invoiceGroupId, batchId
		FROM #tmp) batchId
		GROUP BY batchId.invoiceGroupId

		DROP TABLE IF EXISTS #invoiceNumber
		SELECT invoiceNumber.invoiceGroupId,STRING_AGG(invoiceNumber.invoiceNumber,', ') AS invoiceNumber
		INTO #invoiceNumber
		FROM (
		SELECT DISTINCT invoiceGroupId, invoiceNumber
		FROM #tmp) invoiceNumber
		GROUP BY invoiceNumber.invoiceGroupId

		UPDATE t SET t.clientName=map.clientName
		FROM #tmp t
		JOIN #clientName map ON map.invoiceGroupId = t.invoiceGroupId

		UPDATE t SET t.projectName=map.projectName
		FROM #tmp t
		JOIN #projectName map ON map.invoiceGroupId = t.invoiceGroupId

		UPDATE t SET t.batchId=map.batchId
		FROM #tmp t
		JOIN #batchId map ON map.invoiceGroupId = t.invoiceGroupId

		UPDATE t SET t.invoiceNumber=map.invoiceNumber
		FROM #tmp t
		JOIN #invoiceNumber map ON map.invoiceGroupId = t.invoiceGroupId



    SELECT DISTINCT
           ISNULL(t.clientName, '') AS clientName,
           ISNULL(t.projectName, '') AS projectName,
           ISNULL(t.workPeriod, '') AS workPeriod,
           ISNULL(t.invoiceNumber, '') AS invoiceNumber,
           ISNULL(t.invoiceAmount, 0) AS invoiceAmount,
           ISNULL(t.batchId, '') AS batchId,
           t.frFirstFollowedUpOn AS frFirstFollowedUpOn,
           ISNULL(t.frFirstFollowUpHours, 0) AS frFirstFollowUpHours,
           ISNULL(t.emailRecipients, '') AS emailRecipients,
           ISNULL(t.achDebitedHours, 0) AS achDebitedHours,
           ISNULL(t.frFirstFollowedUpOnHours, 0) AS frFirstFollowedUpOnHours,
           ISNULL(t.frFollowedUpCount, 0) AS frFollowedUpCount,
           ISNULL(t.frFollowUpHours, 0) AS frFollowUpHours,
           ISNULL(tcolist.coEmail, '') AS coEmail,
           ISNULL(t.invoiceGroupId, 0) AS invoiceGroupId
    FROM #tmp t
        LEFT JOIN #tmp_colist tcolist
            ON tcolist.id = t.id
    WHERE ISNULL(t.frFirstFollowUpHours, 0) > 0
          AND ISNULL(t.frFollowUpHours, 0) > 0;

END;