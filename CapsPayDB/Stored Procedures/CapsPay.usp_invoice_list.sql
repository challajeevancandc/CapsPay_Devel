SET ANSI_NULLS ON;
GO

SET QUOTED_IDENTIFIER ON;
GO

CREATE PROCEDURE [CapsPay].[usp_invoice_list]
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
    /*Usage: Invoicing Screen in the Main App*/
    BEGIN TRY
        -----------Create Temp tables 
        IF OBJECT_ID('tempdb..#tmp_ig_fee') IS NOT NULL
            DROP TABLE #tmp_ig_fee;

        IF OBJECT_ID('tempdb..#tmp_ach_ig_notes') IS NOT NULL
            DROP TABLE #tmp_ach_ig_notes;

        IF OBJECT_ID('tempdb..#tmp_ig_batch_type') IS NOT NULL
            DROP TABLE #tmp_ig_batch_type;

        IF OBJECT_ID('tempdb..#tmp_Ig_List') IS NOT NULL
            DROP TABLE #tmp_ig_list;

        IF OBJECT_ID('tempdb..#tmp_ig_list_all') IS NOT NULL
            DROP TABLE #tmp_ig_list_all;

        IF OBJECT_ID('tempdb..#tmp_Inv_Count') IS NOT NULL
            DROP TABLE #tmp_inv_count;

        IF OBJECT_ID('tempdb..#tmp_tc_Count') IS NOT NULL
            DROP TABLE #tmp_tc_count;

        IF OBJECT_ID('tempdb..#tmp_ig_Notes') IS NOT NULL
            DROP TABLE #tmp_ig_notes;

        IF OBJECT_ID('tempdb..#tmp_ig_errors') IS NOT NULL
            DROP TABLE #tmp_ig_errors;

        IF OBJECT_ID('tempdb..#tmp_ig_warnings') IS NOT NULL
            DROP TABLE #tmp_ig_warnings;

        IF OBJECT_ID('tempdb..#tmp_ig_chks') IS NOT NULL
            DROP TABLE #tmp_ig_chks;

        IF OBJECT_ID('tempdb..#tmp_ig_Net_Amount') IS NOT NULL
            DROP TABLE #tmp_ig_net_amount;

        IF OBJECT_ID('tempdb..#tmp_ig_gross') IS NOT NULL
            DROP TABLE #tmp_ig_gross;

        IF OBJECT_ID('tempdb..#tmp_ig_billing') IS NOT NULL
            DROP TABLE #tmp_ig_billing;

        IF OBJECT_ID('tempdb..#tmp_ig_fringes') IS NOT NULL
            DROP TABLE #tmp_ig_fringes;

        IF OBJECT_ID('tempdb..#tmp_ig_batch_invoice') IS NOT NULL
            DROP TABLE #tmp_ig_batch_invoice;

        ----------------------------------
        DECLARE @V_Total_Ig_Count INT;

        DROP TABLE IF EXISTS #tmp_ig_list_all;
        --Total Ig count for Pagination
        CREATE TABLE #tmp_ig_list_all
        (
            Invoice_group_id BIGINT
        );


        IF (ISNULL(@Is_Fms_Request, 0) = 1)
        BEGIN
            IF (@P_Invoice_Group_Id IS NOT NULL)
            BEGIN
                INSERT INTO #tmp_ig_list_all
                SELECT Ig.Invoice_Group_Id
                FROM CapsPay.Pr_Invoice_Group Ig
                WHERE Ig.Is_Sent_To_Accounting = IIF((@P_Show_Active IS NOT NULL AND @P_Show_Active = 0), 1, 0)
                      AND Ig.Is_Deleted = 0
                      AND Ig.Invoice_Group_Id = @P_Invoice_Group_Id
                      AND ISNULL(Ig.Status, '') != 'Running'
                      AND ISNULL(Ig.Status, '') != 'ERRORED'
                GROUP BY Ig.Invoice_Group_Id;
            END;
            ELSE
            BEGIN
                INSERT INTO #tmp_ig_list_all
                SELECT Ig.Invoice_Group_Id
                FROM CapsPay.Pr_Invoice_Group Ig
                WHERE Ig.Is_Sent_To_Accounting = IIF((@P_Show_Active IS NOT NULL AND @P_Show_Active = 0), 1, 0)
                      AND Ig.Is_Deleted = 0
                      AND Ig.Is_Ready_To_Push_Fms = 1
                      AND ISNULL(Ig.Status, '') != 'Running'
                      AND ISNULL(Ig.Status, '') != 'ERRORED'
                ORDER BY ISNULL(Ig.Sent_To_GL, Ig.Hold_Release_On) DESC;
            END;
        END;
        ELSE
        BEGIN
            INSERT INTO #tmp_ig_list_all
            SELECT ig.Invoice_Group_Id
            FROM CapsPay.Pr_Invoice_Group ig
                INNER JOIN CapsPay.Pr_Invoice inv
                    ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                       AND inv.Is_Deleted = 0
                INNER JOIN CapsPay.Pa_Batch pb
                    ON pb.Invoice_Id = inv.Invoice_Id
                       AND pb.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Project proj
                    ON proj.Project_Id = pb.Project_Id
                       AND proj.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Client cl
                    ON cl.Client_Id = proj.Client_Id
                       AND cl.Is_Deleted = 0
            WHERE ig.Is_Deleted = 0
                  AND cl.Eor_Id = @P_Eor_Id
                  AND
                  (
                      ISNULL(@P_show_Auto_Mode, 0) = 0
                      OR ig.Is_Auto_Mode = @P_show_Auto_Mode
                  )
                  AND ig.Is_Finalized = 1
                  AND
                  (
                      @P_Batch_Id IS NULL
                      OR pb.Batch_Id = @P_Batch_Id
                  )
                  AND
                  (
                      @P_Invoice_Num IS NULL
                      OR inv.Invoice_Num = @P_Invoice_Num
                  )
                  AND
                  (
                      @P_Invoice_Group_Id IS NULL
                      OR ig.Invoice_Group_Id = @P_Invoice_Group_Id
                  )
                  AND
                  (
                      ISNULL(@P_Client_Id, 0) = 0
                      OR cl.Client_Id = @P_Client_Id
                  )
                  AND
                  (
                      ISNULL(@P_Project_Id, 0) = 0
                      OR proj.Project_Id = @P_Project_Id
                  )
                  AND ig.Is_Sent_To_Accounting <> @P_Show_Active
                  AND
                  (
                      @P_Office_Id IS NULL
                      OR ISNULL(ig.Invoice_Office_Id, ig.Office_Id) = @P_Office_Id
                  )
                  AND
                  (
                      ISNULL(@P_User_Id, 0) = 0
                      OR ig.Updated_By = @P_User_Id
                  )
                  AND
                  (
                      @P_Pay_Date_From IS NULL
                      OR ig.Pay_Date
                  BETWEEN @P_Pay_Date_From AND @P_Pay_Date_To
                  )
                  AND
                  (
                      @P_Ig_Status IS NULL
                      OR
                      (
                          @P_Show_Active = 1
                          AND ig.Is_Sent_To_Accounting = 0
                          AND IIF(
                                  ig.Is_Checks_Printed = 1
                                  AND ig.Status = 'Processed',
                                  IIF(ig.Is_On_Hold = 1, ig.[Status] + '-cp(H)', ig.[Status] + '-cp'),
                                  IIF(ig.Is_Ready_To_Print = 1 AND ig.Status = 'Processed',
                                      'READY TO PRINT',
                                      ig.[Status])) = @P_Ig_Status
                      )
                  )
                  AND
                  (
                      @P_Batch_Type IS NULL
                      OR pb.Batch_Type = @P_Batch_Type
                  )
            GROUP BY ig.Invoice_Group_Id;
        END;


        CREATE INDEX Ix_tmp_ig_list_all ON #tmp_ig_list_all (Invoice_group_id);

        SELECT @V_Total_Ig_Count = COUNT(Invoice_group_id)
        FROM #tmp_ig_list_all;

        --Filtered Invoice Groups Ids list
        CREATE TABLE #tmp_ig_list
        (
            Invoice_group_id BIGINT
        );

        INSERT INTO #tmp_ig_list
        SELECT DISTINCT
               ig.Invoice_group_id
        FROM #tmp_ig_list_all ig
        ORDER BY ig.Invoice_group_id DESC OFFSET @P_Pageoffset ROWS FETCH NEXT @P_Pagelimit ROWS ONLY;

        CREATE INDEX Ix_tmp_ig_list ON #tmp_ig_list (Invoice_group_id);

        --Number of Invoices By Invoice Group
        SELECT inv.Invoice_Group_Id,
               COUNT(inv.Invoice_Id) AS Num_of_invoices
        INTO #tmp_inv_count
        FROM CapsPay.Pr_Invoice inv
            INNER JOIN #tmp_ig_list tig
                ON tig.Invoice_group_id = inv.Invoice_Group_Id
        WHERE inv.Is_Deleted = 0
        GROUP BY inv.Invoice_Group_Id;

        CREATE INDEX Ix_tmp_inv_count
        ON #tmp_inv_count (Invoice_Group_Id)
        INCLUDE (Num_of_invoices);

        --Number of Timecards By Invoice Group
        SELECT inv.Invoice_Group_Id,
               COUNT(tch.Timecard_Header_Id) AS Num_of_tc
        INTO #tmp_tc_count
        FROM CapsPay.Pr_Invoice inv
            INNER JOIN #tmp_ig_list tig
                ON tig.Invoice_group_id = inv.Invoice_Group_Id
            INNER JOIN CapsPay.Pa_Batch pb
                ON pb.Invoice_Id = inv.Invoice_Id
                   AND pb.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Batch_Id = pb.Batch_Id
                   AND tch.Is_Deleted = 0
        WHERE inv.Is_Deleted = 0
        GROUP BY inv.Invoice_Group_Id;

        CREATE INDEX Ix_tmp_tc_count
        ON #tmp_tc_count (Invoice_Group_Id)
        INCLUDE (Num_of_tc);

        --Invoice Group Notes
        SELECT tig.Invoice_group_id,
               COUNT(tx.Text_Id) AS Num_of_notes
        INTO #tmp_ig_notes
        FROM #tmp_ig_list tig
            INNER JOIN CapsPay.Su_Text tx
                ON tig.Invoice_group_id = tx.Parent_Key
                   AND tx.Parent_Table = 'INVG'
                   AND tx.Is_Deleted = 0
        GROUP BY tig.Invoice_group_id;

        CREATE INDEX Ix_tmp_ig_notes
        ON #tmp_ig_notes (Invoice_group_id)
        INCLUDE (Num_of_notes);

        --ACH Invoice Group Notes
        SELECT tig.Invoice_group_id,
               COUNT(tx.Text_Id) AS Num_of_notes
        INTO #tmp_ach_ig_notes
        FROM #tmp_ig_list tig
            INNER JOIN CapsPay.Su_Text tx
                ON tig.Invoice_group_id = tx.Parent_Key
                   AND tx.Parent_Table = 'ACHINVG'
                   AND tx.Is_Deleted = 0
        GROUP BY tig.Invoice_group_id;

        CREATE INDEX Ix_tmp_ach_ig_notes
        ON #tmp_ach_ig_notes (Invoice_group_id)
        INCLUDE (Num_of_notes);

        --Invoice Group Errors
        SELECT tig.Invoice_group_id,
               COUNT(inv_msg.Invoice_Messages_Id) AS Num_of_errors
        INTO #tmp_ig_errors
        FROM #tmp_ig_list tig
            INNER JOIN CapsPay.Pr_Invoice_Messages inv_msg
                ON tig.Invoice_group_id = inv_msg.Invoice_Group_Id
                   AND inv_msg.Is_Deleted = 0
                   AND inv_msg.Severity = 'E'
        GROUP BY tig.Invoice_group_id;

        CREATE INDEX Ix_tmp_ig_errors ON #tmp_ig_errors (Invoice_group_id);

        --Invoice Group Warnings
        SELECT tig.Invoice_group_id,
               COUNT(inv_msg.Invoice_Messages_Id) AS Num_of_warnings
        INTO #tmp_ig_warnings
        FROM #tmp_ig_list tig
            INNER JOIN CapsPay.Pr_Invoice_Messages inv_msg
                ON tig.Invoice_group_id = inv_msg.Invoice_Group_Id
                   AND inv_msg.Is_Deleted = 0
                   AND inv_msg.Severity = 'W'
        GROUP BY tig.Invoice_group_id;

        CREATE INDEX Ix_tmp_ig_warnings
        ON #tmp_ig_warnings (Invoice_group_id)
        INCLUDE (Num_of_warnings);

        --Invoice Groups Check Info
        SELECT tig.Invoice_group_id,
               bnk.Bank_No,
               chkaud.From_Check_Num,
               chkaud.To_Check_Num
        INTO #tmp_ig_chks
        FROM #tmp_ig_list tig
            INNER JOIN CapsPay.Aa_Bank_Check_Num_Audit chkaud
                ON chkaud.Invoice_Group_Id = tig.Invoice_group_id
                   AND chkaud.Is_Deleted = 0
            INNER JOIN CapsPay.Aa_Bank bnk
                ON bnk.Bank_Id = chkaud.Bank_Id;
        -- AND Bnk.is_deleted = 0;

        CREATE INDEX Ix_tmp_ig_chks ON #tmp_ig_chks (Invoice_group_id);




        --Batch and invoice List By Invoice Group
        SELECT tig.Invoice_group_id,
               STUFF(
               (
                   SELECT DISTINCT
                          CONCAT(
                                    ',',
                                    IIF(pb.Batch_Type = 'Adjustment',
                                     CONCAT(CONVERT(VARCHAR, pb.Batch_Id), '*'),
                                     CONVERT(VARCHAR, pb.Batch_Id))
                                )
                   FROM CapsPay.Pa_Batch pb
                       JOIN CapsPay.Pr_Invoice inv
                           ON inv.Invoice_Id = pb.Invoice_Id
                              AND inv.Is_Deleted = 0
                   WHERE inv.Invoice_Group_Id = tig.Invoice_group_id
                         AND pb.Is_Deleted = 0
                   FOR XML PATH('')
               ),
               1,
               1,
               ''
                    ) AS Batchlist,
               STUFF(
               (
                   SELECT DISTINCT
                          CONCAT(',', inv.Invoice_Num)
                   FROM CapsPay.Pr_Invoice inv
                   WHERE inv.Invoice_Group_Id = tig.Invoice_group_id
                         AND inv.Is_Deleted = 0
                   FOR XML PATH('')
               ),
               1,
               1,
               ''
                    ) AS Invoicelist,
               STUFF(
                        (
                            SELECT DISTINCT
                                   CONCAT(cl.Client_Name, ',')
                            FROM CapsPay.Cl_Client cl
                                INNER JOIN CapsPay.Cl_Project proj
                                    ON proj.Client_Id = cl.Client_Id
                                       AND proj.Is_Deleted = 0
                                INNER JOIN CapsPay.Pa_Batch pb
                                    ON pb.Project_Id = proj.Project_Id
                                       AND pb.Is_Deleted = 0
                                INNER JOIN CapsPay.Pr_Invoice inv
                                    ON inv.Invoice_Id = pb.Invoice_Id
                                       AND inv.Is_Deleted = 0
                            WHERE inv.Invoice_Group_Id = tig.Invoice_group_id
                                  AND inv.Is_Deleted = 0
                            FOR XML PATH(''), TYPE
                        ).value('.', 'NVARCHAR(MAX)'),
                        1,
                        0,
                        ''
                    ) AS Clientname,
               STUFF(
                        (
                            SELECT DISTINCT
                                   CONCAT(cl.Am_Customer_Num, ',')
                            FROM CapsPay.Cl_Client cl
                                INNER JOIN CapsPay.Cl_Project proj
                                    ON proj.Client_Id = cl.Client_Id
                                       AND proj.Is_Deleted = 0
                                INNER JOIN CapsPay.Pa_Batch pb
                                    ON pb.Project_Id = proj.Project_Id
                                       AND pb.Is_Deleted = 0
                                INNER JOIN CapsPay.Pr_Invoice inv
                                    ON inv.Invoice_Id = pb.Invoice_Id
                                       AND inv.Is_Deleted = 0
                            WHERE inv.Invoice_Group_Id = tig.Invoice_group_id
                                  AND inv.Is_Deleted = 0
                            FOR XML PATH(''), TYPE
                        ).value('.', 'NVARCHAR(MAX)'),
                        1,
                        0,
                        ''
                    ) AS amCustomerNum,
               STUFF(
                        (
                            SELECT DISTINCT
                                   CONCAT(proj.Proj_Name, ',')
                            FROM CapsPay.Cl_Project proj
                                INNER JOIN CapsPay.Pa_Batch pb
                                    ON pb.Project_Id = proj.Project_Id
                                       AND pb.Is_Deleted = 0
                                INNER JOIN CapsPay.Pr_Invoice inv
                                    ON inv.Invoice_Id = pb.Invoice_Id
                                       AND inv.Is_Deleted = 0
                            WHERE inv.Invoice_Group_Id = tig.Invoice_group_id
                                  AND inv.Is_Deleted = 0
                            FOR XML PATH(''), TYPE
                        ).value('.', 'NVARCHAR(MAX)'),
                        1,
                        0,
                        ''
                    ) AS Projectname,
               (
                   SELECT MAX(proj.Report_Group_Id)
                   FROM CapsPay.Cl_Project proj
                       INNER JOIN CapsPay.Pa_Batch pb
                           ON pb.Project_Id = proj.Project_Id
                              AND pb.Is_Deleted = 0
                       INNER JOIN CapsPay.Pr_Invoice inv
                           ON inv.Invoice_Id = pb.Invoice_Id
                              AND inv.Is_Deleted = 0
                   WHERE inv.Invoice_Group_Id = tig.Invoice_group_id
                         AND inv.Is_Deleted = 0
               ) AS reportGrpId,
               STUFF(
               (
                   SELECT DISTINCT
                          CONCAT(inv.Credit_Terms, ',')
                   FROM CapsPay.Pr_Invoice inv
                   WHERE inv.Invoice_Group_Id = tig.Invoice_group_id
                         AND inv.Is_Deleted = 0
                   FOR XML PATH('')
               ),
               1,
               0,
               ''
                    ) AS creditTerms
        INTO #tmp_ig_batch_invoice
        FROM #tmp_ig_list tig
        GROUP BY tig.Invoice_group_id;

        CREATE INDEX Ix_tmp_ig_batch_invoice
        ON #tmp_ig_batch_invoice (Invoice_group_id)
        INCLUDE (
                    Batchlist,
                    Invoicelist,
                    Clientname,
                    Projectname
                );

        --Batch type by invoice group(always same batch types are consolidated, hence picking max of batch_type)
        SELECT tig.Invoice_group_id,
               MAX(pb.Batch_Type) AS Batch_type
        INTO #tmp_ig_batch_type
        FROM #tmp_ig_list tig
            INNER JOIN CapsPay.Pr_Invoice inv
                ON inv.Invoice_Group_Id = tig.Invoice_group_id
                   AND inv.Is_Deleted = 0
            INNER JOIN CapsPay.Pa_Batch pb
                ON pb.Invoice_Id = inv.Invoice_Id
                   AND pb.Is_Deleted = 0
        GROUP BY tig.Invoice_group_id;

        DROP TABLE IF EXISTS #tmp_CheckDate;
        SELECT ig.Invoice_group_id,
               MAX(ps.Pay_Date) AS checkDate
        INTO #tmp_CheckDate
        FROM #tmp_ig_list ig
            JOIN CapsPay.Ps_Pay_Sheet ps
                ON ps.Invoice_Group_Id = ig.Invoice_group_id
                   AND ps.Is_Deleted = 0
        GROUP BY ig.Invoice_group_id;

        DROP TABLE IF EXISTS #coordinator;
        SELECT keys.Invoice_group_id,
               CONCAT(sysuser.Last_Name, ' ', sysuser.First_Name) AS clientCoordinatorName
        INTO #coordinator
        FROM #tmp_ig_list keys
            INNER JOIN CapsPay.Pr_Invoice_Group ig
                ON keys.Invoice_group_id = ig.Invoice_Group_Id
                   AND ig.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Client cl
                ON cl.Client_Id = ig.Client_Id
                   AND cl.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Client_Coordinators co
                ON co.Client_Id = cl.Client_Id
                   AND co.Is_Deleted = 0
                   AND co.Coordinator_Type = 'M'
            INNER JOIN CapsPay.Sys_Security_User sysuser
                ON sysuser.Security_User_Id = co.Coordinator_User_Id
                   AND sysuser.Office_Id = ig.Office_Id
                   AND sysuser.Is_Deleted = 0
        GROUP BY keys.Invoice_group_id;


        --Result
        SELECT DISTINCT
               ofc.Office_Id AS Officeid,
               ofc.Office_Abrev AS Officename,
               LEFT(igbi.Clientname, LEN(igbi.Clientname) - 1) AS Clientname,
               ig.Client_Id AS Clientid,
               LEFT(igbi.Projectname, LEN(igbi.Projectname) - 1) AS Projectname,
               ig.Invoice_Group_Id AS Invoicegroupid,
               igbi.Invoicelist AS Invoicelist,
               igbi.Batchlist AS Batchlist,
               IIF(ig.Status = 'Running',
                   'Running',
                   IIF(ig.Status = 'Errored',
                       'Errored',
                       IIF(ig.Status = 'QUEUE',
                           'QUEUE',
                           IIF(ig.Status = 'Processed',
                               IIF(ig.Is_Sent_To_Accounting = 1,
                                   'Sent to GL',
                                   IIF(ig.Is_Ready_To_Print = 1,
                                       'Ready to Print',
                                       IIF(ig.Is_Checks_Printed = 1,
                                        IIF(ig.Is_On_Hold = 1, ig.Status + '-cp(H)', ig.Status + '-cp'),
                                        ig.Status))),
                               ig.Status)))) AS Invoicegroupstatus,
               FORMAT(ig.Due_Date, 'yyyy-MM-dd') AS Duedate,
               FORMAT(ig.Pay_Date, 'yyyy-MM-dd') AS Paydate,
               ISNULL(tinvc.Num_of_invoices, 0) AS Numberofinvoices,
               ISNULL(ttc.Num_of_tc, 0) AS Numberoftimecards,
               ISNULL(tin.Num_of_notes, 0) AS Notes,
               ig.Update_Count AS Updatecount,
               CASE
                   WHEN pb.Batch_Type = 'Adjustment'
                        OR pb.Batch_Type = 'Reissue-Checks' THEN
                       1
                   ELSE
                       0
               END AS Isadjustment,
               usr.User_Id AS Userid,
               tie.Num_of_errors AS Errors,
               tiw.Num_of_warnings AS Warnings,
               ig.Is_Check_Reissue AS Ischeckreissue,
               cl.Has_Outstanding_Balance AS Hasoutstandingbalance,
               ig.Project_Id AS Projectid,
               ig.Is_Check_Numbers_Assigned AS Ischecknumbersassigned,
               ig.Is_Checks_Printed AS Ischecksprinted,
               ig.Is_Sent_To_Accounting AS Issenttoaccounting,
               ig.Is_On_Hold AS Isonhold,
               ISNULL(chks.Bank_No, '') AS Banknumber,
               ISNULL(chks.From_Check_Num, '') AS Fromchecknumber,
               ISNULL(chks.To_Check_Num, '') AS Tochecknumber,
               ig.Check_Count AS Checkscount,
               ig.Net_Amount AS Netamount,
               ISNULL(igbi.reportGrpId, 0) AS Reportgroupid,
               ig.Invoice_Amount AS Invoicetotal,
               ig.Is_Executive_Pay AS Isexecutivepay,
               batch_type.Batch_type AS Batchtype,
               igbi.amCustomerNum AS Amcustomernumber,
               cl.Has_Outstanding_Balance AS Hasoutstandingbalance,
               @V_Total_Ig_Count AS Totalcount,
               ig.Is_ACH_Debit AS Isachdebit,
               SWITCHOFFSET((ig.ACH_Debit_Date) AT TIME ZONE 'Pacific Standard Time', '+00:00') AS achDebitDate,
               ISNULL(ig.Is_ACH_Debit_Approved, 0) AS Isachdebitapproved,
               ig.ACH_Debit_Approve_Date AS Achdebitapproveddate,
               ig.ACH_Debit_Approve_By AS Achdebitapprovedby,
               ach_user.User_Id AS Achdebitapprovedbyuser,
               ISNULL(client_ach.isCodAchClient, 0) AS isCodAchClient,
               IIF(igachnotes.Num_of_notes > 0, 1, 0) AS Achdebitnotes,
               FORMAT(Checks_Printed_On, 'yyyy-MM-dd') AS datePrinted,
               FORMAT(Checks_Printed_On, 'HH:mm') AS timePrinted,
               IIF(SUBSTRING(igbi.creditTerms, LEN(igbi.creditTerms), LEN(igbi.creditTerms)) = ',',
                   SUBSTRING(igbi.creditTerms, 1, LEN(igbi.creditTerms) - 1),
                   igbi.creditTerms) AS creditTerms,
               --DATEPART(, Checks_Printed_On) AS timePrinted
               FORMAT(ig.Dd_Effective_Date, 'yyyy-MM-dd') AS ddEffectiveDate,
               ISNULL(ig.Is_Invoice_Locked_For_ACH_Debit, 0) AS isInvoiceLockedForACHDebit,
               CASE
                   WHEN @Is_Fms_Request IS NOT NULL
                        AND @Is_Fms_Request = 1 THEN
                       ig.File_Reference_Id
                   ELSE
                       NULL
               END AS fileRefId,
               CASE
                   WHEN @Is_Fms_Request IS NOT NULL
                        AND @Is_Fms_Request = 1 THEN
                       proj.Project_Org_Id
                   ELSE
                       NULL
               END AS projectOrgId,
               CASE
                   WHEN @Is_Fms_Request IS NOT NULL
                        AND @Is_Fms_Request = 1 THEN
                       cl.Client_Org_Id
                   ELSE
                       NULL
               END AS clientOrgId,
               CASE
                   WHEN @Is_Fms_Request IS NOT NULL
                        AND @Is_Fms_Request = 1 THEN
                       cl.Parent_Client_Org_Id
                   ELSE
                       NULL
               END AS clientParentOrgId,
               CASE
                   WHEN @Is_Fms_Request IS NOT NULL
                        AND @Is_Fms_Request = 1 THEN
                       usr.Security_User_Id
                   ELSE
                       NULL
               END AS updateUser,
               CASE
                   WHEN @Is_Fms_Request IS NOT NULL
                        AND @Is_Fms_Request = 1 THEN
                       cl.Client_Parent_Id
                   ELSE
                       NULL
               END AS clientParentId,
               CASE
                   WHEN @Is_Fms_Request IS NOT NULL
                        AND @Is_Fms_Request = 1 THEN
                       proj.Job_Number
                   ELSE
                       NULL
               END AS jobId,
               ISNULL(checkDate.checkDate, ig.Pay_Date) AS checkDate,
               inv.Invoice_Num AS invoiceNumber,
               ig.Eor_Id AS eorId,
               ig.Invoice_Rpt_Name AS invoiceRptName,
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
               FORMAT(ig.Check_Print_Date, 'yyyy-MM-dd') AS checkPrintDate,
               IIF(ISNULL(Is_Auto_Mode, 0) = 1, 'Y', 'N') AS isAutoMode,
               ISNULL(coo.clientCoordinatorName, '') AS clientCoordinatorName
        FROM #tmp_ig_list tig
            INNER JOIN CapsPay.Pr_Invoice_Group ig
                ON tig.Invoice_group_id = ig.Invoice_Group_Id
                   AND ig.Is_Deleted = 0
            INNER JOIN CapsPay.Pr_Invoice inv
                ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                   AND inv.Is_Deleted = 0
            INNER JOIN CapsPay.Pa_Batch pb
                ON pb.Invoice_Id = inv.Invoice_Id
                   AND pb.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Project proj
                ON proj.Project_Id = pb.Project_Id
                   AND proj.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Client cl
                ON cl.Client_Id = proj.Client_Id
                   AND cl.Is_Deleted = 0
            LEFT JOIN #coordinator coo
                ON coo.Invoice_group_id = tig.Invoice_group_id
            LEFT JOIN
            (
                SELECT DISTINCT
                       cl.Client_Id AS clientId,
                       invg.Project_Id AS projectId,
                       1 AS isCodAchClient
                FROM CapsPay.Pr_Invoice_Group invg
                    INNER JOIN #tmp_ig_list igl
                        ON invg.Invoice_Group_Id = igl.Invoice_group_id
                    INNER JOIN CapsPay.Cl_Client cl
                        ON cl.Client_Id = invg.Client_Id
                           AND cl.Is_Deleted = 0
                    INNER JOIN CapsPay.Cl_Project cp
                        ON cp.Project_Id = invg.Project_Id
                           AND cp.Is_Deleted = 0
                WHERE invg.Is_Deleted = 0
                      AND
                      (
                          cp.Credit_Terms IN ( 'COD ACH', 'COD CK', 'COD EFT' )
                          OR cl.Credit_Terms IN ( 'COD ACH', 'COD CK', 'COD EFT' )
                      )
            ) client_ach
                ON client_ach.clientId = ig.Client_Id
                   AND ig.Project_Id = client_ach.projectId
            INNER JOIN CapsPay.Ax_Office ofc
                ON ofc.Office_Id = ISNULL(ig.Invoice_Office_Id, ig.Office_Id)
            LEFT OUTER JOIN CapsPay.Sys_Security_User usr
                ON usr.Security_User_Id = ig.Updated_By
            LEFT OUTER JOIN CapsPay.Sys_Security_User ach_user
                ON ach_user.Security_User_Id = ig.ACH_Debit_Approve_By
            LEFT OUTER JOIN #tmp_inv_count tinvc
                ON tinvc.Invoice_Group_Id = ig.Invoice_Group_Id
            LEFT OUTER JOIN #tmp_tc_count ttc
                ON ttc.Invoice_Group_Id = ig.Invoice_Group_Id
            LEFT OUTER JOIN #tmp_ig_notes tin
                ON tin.Invoice_group_id = inv.Invoice_Group_Id
            LEFT OUTER JOIN #tmp_ig_errors tie
                ON tie.Invoice_group_id = ig.Invoice_Group_Id
            LEFT OUTER JOIN #tmp_ig_warnings tiw
                ON tiw.Invoice_group_id = ig.Invoice_Group_Id
            LEFT OUTER JOIN #tmp_ig_chks chks
                ON chks.Invoice_group_id = tig.Invoice_group_id
            LEFT OUTER JOIN #tmp_ig_batch_invoice igbi
                ON igbi.Invoice_group_id = tig.Invoice_group_id
            LEFT OUTER JOIN #tmp_ig_batch_type batch_type
                ON batch_type.Invoice_group_id = tig.Invoice_group_id
            LEFT OUTER JOIN #tmp_ach_ig_notes igachnotes
                ON igachnotes.Invoice_group_id = ig.Invoice_Group_Id
            LEFT OUTER JOIN #tmp_CheckDate checkDate
                ON checkDate.Invoice_group_id = ig.Invoice_Group_Id
        WHERE ig.Is_Deleted = 0
        ORDER BY FORMAT(ig.Pay_Date, 'yyyy-MM-dd') DESC,
                 Batchlist DESC;

        --Drop Temp tables
        IF OBJECT_ID('tempdb..#tmp_Ig_List') IS NOT NULL
            DROP TABLE #tmp_ig_list;

        IF OBJECT_ID('tempdb..#tmp_Inv_Count') IS NOT NULL
            DROP TABLE #tmp_inv_count;

        IF OBJECT_ID('tempdb..#tmp_tc_Count') IS NOT NULL
            DROP TABLE #tmp_tc_count;

        IF OBJECT_ID('tempdb..#tmp_ig_Notes') IS NOT NULL
            DROP TABLE #tmp_ig_notes;

        IF OBJECT_ID('tempdb..#tmp_ig_errors') IS NOT NULL
            DROP TABLE #tmp_ig_errors;

        IF OBJECT_ID('tempdb..#tmp_ig_warnings') IS NOT NULL
            DROP TABLE #tmp_ig_warnings;

        IF OBJECT_ID('tempdb..#tmp_ig_chks') IS NOT NULL
            DROP TABLE #tmp_ig_chks;

        IF OBJECT_ID('tempdb..#tmp_ig_Net_Amount') IS NOT NULL
            DROP TABLE #tmp_ig_net_amount;

        IF OBJECT_ID('tempdb..#tmp_ig_gross') IS NOT NULL
            DROP TABLE #tmp_ig_gross;

        IF OBJECT_ID('tempdb..#tmp_ig_billing') IS NOT NULL
            DROP TABLE #tmp_ig_billing;

        IF OBJECT_ID('tempdb..#tmp_ig_fringes') IS NOT NULL
            DROP TABLE #tmp_ig_fringes;

        IF OBJECT_ID('tempdb..#tmp_ig_batch_invoice') IS NOT NULL
            DROP TABLE #tmp_ig_batch_invoice;
    ---------------------------------------------------
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH;
END;
