SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE  PROCEDURE [CapsPay].[usp_invoice_list] (@P_Eor_Id           TINYINT,
                                              @P_Invoice_Group_Id BIGINT,
                                              @P_Invoice_Num      BIGINT,
                                              @P_Batch_Id         BIGINT,
                                              @P_Office_Id        TINYINT,
                                              @P_Client_Id        INT,
                                              @P_Project_Id       INT,
                                              @P_Batch_Type       VARCHAR(15),
                                              @P_Ig_Status        VARCHAR(15),
                                              @P_Show_Active      BIT,
                                              @P_User_Id          INT,
                                              @P_Pay_Date_From    DATE,
                                              @P_Pay_Date_To      DATE,
                                              @P_Pageoffset       INT,
                                              @P_Pagelimit        INT)
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED; 
	

    BEGIN
      /*Usage: Invoicing Screen in the Main App*/
        BEGIN TRY
          -----------Create Temp tables 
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

          ----------------------------------
            DECLARE @V_Total_Ig_Count INT;

          --Total Ig count for Pagination
            SELECT  @V_Total_Ig_Count = COUNT(DISTINCT Ig.invoice_group_id)
            FROM    Capspay.Pr_Invoice_Group ig
                    INNER JOIN Capspay.Pr_Invoice inv ON Inv.invoice_group_id = Ig.invoice_group_id
                                                         AND Inv.is_deleted = 0
                    INNER JOIN Capspay.Pa_Batch pb ON Pb.invoice_id = Inv.invoice_id
                                                      AND Pb.is_deleted = 0
                    INNER JOIN Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id
                                                          AND Proj.is_deleted = 0
                    INNER JOIN Capspay.Cl_Client cl ON Cl.client_id = Proj.client_id
                                                       AND Cl.is_deleted = 0
            WHERE   Ig.is_deleted = 0
                    AND Cl.eor_id = @P_Eor_Id
                    AND Ig.is_finalized = 1
                    AND ( @P_Batch_Id IS NULL
                          OR Pb.batch_id = @P_Batch_Id
                        )
                    AND ( @P_Invoice_Num IS NULL
                          OR Inv.invoice_num = @P_Invoice_Num
                        )
                    AND ( @P_Invoice_Group_Id IS NULL
                          OR Ig.invoice_group_id = @P_Invoice_Group_Id
                        )
                    AND ( @P_Client_Id = 0
                          OR Cl.client_id = @P_Client_Id
                        )
                    AND ( @P_Project_Id = 0
                          OR Proj.project_id = @P_Project_Id
                        )
                    AND Ig.is_sent_to_accounting <> @P_Show_Active
                    AND ( @P_Office_Id IS NULL
                          OR ISNULL(Ig.invoice_office_id, Ig.office_id) = @P_Office_Id
                        )
                    AND ( ISNULL(@P_User_Id, 0) = 0
                          OR Ig.updated_by = @P_User_Id
                        )
                    AND ( @P_Pay_Date_From IS NULL
                          OR Ig.pay_date BETWEEN @P_Pay_Date_From
                                         AND     @P_Pay_Date_To
                        )
                    AND ( @P_Ig_Status IS NULL
                          OR ( @P_Show_Active = 1
                               AND Ig.is_sent_to_accounting = 0
                               AND IIF(Ig.is_checks_printed = 1, IIF(Ig.is_on_hold = 1, Ig.[status]
                               + '-cp(H)', Ig.[status] + '-cp'), Ig.[status]) = @P_Ig_Status
                             )
                        )
                    AND ( @P_Batch_Type IS NULL
                          OR Pb.batch_type = @P_Batch_Type
                        );

          --Filtered Invoice Groups Ids list
            CREATE TABLE #tmp_ig_list
                (
                  invoice_group_id BIGINT
                );

            INSERT  INTO #tmp_ig_list
                    SELECT     DISTINCT
                            Ig.invoice_group_id
                    FROM    Capspay.Pr_Invoice_Group ig
                            INNER JOIN Capspay.Pr_Invoice inv ON Inv.invoice_group_id = Ig.invoice_group_id
                                                              AND Inv.is_deleted = 0
                            INNER JOIN Capspay.Pa_Batch pb ON Pb.invoice_id = Inv.invoice_id
                                                              AND Pb.is_deleted = 0
                            INNER JOIN Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id
                                                              AND Proj.is_deleted = 0
                            INNER JOIN Capspay.Cl_Client cl ON Cl.client_id = Proj.client_id
                                                              AND Cl.is_deleted = 0
                    WHERE   Ig.is_deleted = 0
                            AND Cl.eor_id = @P_Eor_Id
                            AND Ig.is_finalized = 1
                            AND ( @P_Batch_Id IS NULL
                                  OR Pb.batch_id = @P_Batch_Id
                                )
                            AND ( @P_Invoice_Num IS NULL
                                  OR Inv.invoice_num = @P_Invoice_Num
                                )
                            AND ( @P_Invoice_Group_Id IS NULL
                                  OR Ig.invoice_group_id = @P_Invoice_Group_Id
                                )
                            AND ( ISNULL(@P_Client_Id, 0) = 0
                                  OR Cl.client_id = @P_Client_Id
                                )
                            AND ( ISNULL(@P_Project_Id, 0) = 0
                                  OR Proj.project_id = @P_Project_Id
                                )
                            AND Ig.is_sent_to_accounting <> @P_Show_Active
                            AND ( @P_Office_Id IS NULL
                                  OR ISNULL(Ig.invoice_office_id, Ig.office_id) = @P_Office_Id
                                )
                            AND ( ISNULL(@P_User_Id, 0) = 0
                                  OR Ig.updated_by = @P_User_Id
                                )
                            AND ( @P_Pay_Date_From IS NULL
                                  OR Ig.pay_date BETWEEN @P_Pay_Date_From
                                                 AND     @P_Pay_Date_To
                                )
                            AND ( @P_Ig_Status IS NULL
                                  OR ( @P_Show_Active = 1
                                       AND Ig.is_sent_to_accounting = 0
                                       AND IIF(Ig.is_checks_printed = 1, IIF(Ig.is_on_hold = 1, Ig.[status]
                                       + '-cp(H)', Ig.[status] + '-cp'), Ig.[status]) = @P_Ig_Status
                                     )
                                )
                            AND ( @P_Batch_Type IS NULL
                                  OR Pb.batch_type = @P_Batch_Type
                                )
                    ORDER BY Ig.Invoice_group_id DESC
                            OFFSET @P_Pageoffset ROWS FETCH NEXT @P_Pagelimit
                            ROWS ONLY;
          
            CREATE INDEX Ix_tmp_ig_list
            ON #tmp_ig_list(invoice_group_id);

          --Number of Invoices By Invoice Group
            SELECT  Inv.invoice_group_id,
                    COUNT(Inv.invoice_id) AS Num_of_invoices
            INTO    #tmp_inv_count
            FROM    Capspay.Pr_Invoice inv
                    INNER JOIN #tmp_ig_list tig ON Tig.invoice_group_id = Inv.invoice_group_id
            WHERE   Inv.is_deleted = 0
            GROUP BY Inv.invoice_group_id;

            CREATE INDEX Ix_tmp_inv_count
            ON #tmp_inv_count(invoice_group_id)
            INCLUDE (Num_of_invoices);

          --Number of Timecards By Invoice Group
            SELECT  Inv.invoice_group_id,
                    COUNT(Tch.timecard_header_id) AS Num_of_tc
            INTO    #tmp_tc_count
            FROM    Capspay.Pr_Invoice inv
                    INNER JOIN #tmp_ig_list tig ON Tig.invoice_group_id = Inv.invoice_group_id
                    INNER JOIN Capspay.Pa_Batch pb ON Pb.invoice_id = Inv.invoice_id
                                                      AND Pb.is_deleted = 0
                    INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.batch_id = Pb.batch_id
                                                              AND Tch.is_deleted = 0
            WHERE   Inv.is_deleted = 0
            GROUP BY Inv.invoice_group_id;

            CREATE INDEX Ix_tmp_tc_count
            ON #tmp_tc_count(invoice_group_id)
            INCLUDE(Num_of_tc);

          --Invoice Group Notes
            SELECT  Tig.invoice_group_id,
                    COUNT(Tx.text_id) AS Num_of_notes
            INTO    #tmp_ig_notes
            FROM    #tmp_ig_list tig
                    INNER JOIN Capspay.Su_Text tx ON Tig.invoice_group_id = Tx.parent_key
                                                     AND Tx.parent_table = 'INVG'
                                                     AND Tx.is_deleted = 0
            GROUP BY Tig.invoice_group_id;

            CREATE INDEX Ix_tmp_ig_notes
            ON #tmp_ig_notes(invoice_group_id)
            INCLUDE(Num_of_notes);

          --ACH Invoice Group Notes
          SELECT     Tig.invoice_group_id,
                     COUNT(Tx.text_id) AS Num_of_notes
          INTO       #tmp_ACH_ig_notes
          FROM       #tmp_ig_list tig
          INNER JOIN Capspay.Su_Text tx ON Tig.invoice_group_id = Tx.parent_key
                                           AND Tx.parent_table = 'ACHINVG'
                                           AND Tx.is_deleted = 0
          GROUP      BY
            Tig.invoice_group_id

            CREATE INDEX Ix_tmp_ACH_ig_notes
            ON #tmp_ACH_ig_notes(invoice_group_id)
            INCLUDE(Num_of_notes);

          --Invoice Group Errors
            SELECT  Tig.invoice_group_id,
                    COUNT(Inv_msg.invoice_messages_id) AS Num_of_errors
            INTO    #tmp_ig_errors
            FROM    #tmp_ig_list tig
                    INNER JOIN Capspay.Pr_Invoice_Messages inv_msg ON Tig.invoice_group_id = Inv_msg.invoice_group_id
                                                              AND Inv_msg.is_deleted = 0
                                                              AND Inv_msg.severity = 'E'
            GROUP BY Tig.invoice_group_id;

            CREATE INDEX Ix_tmp_ig_errors
            ON #tmp_ig_errors(invoice_group_id);

          --Invoice Group Warnings
            SELECT  Tig.invoice_group_id,
                    COUNT(Inv_msg.invoice_messages_id) AS Num_of_warnings
            INTO    #tmp_ig_warnings
            FROM    #tmp_ig_list tig
                    INNER JOIN Capspay.Pr_Invoice_Messages inv_msg ON Tig.invoice_group_id = Inv_msg.invoice_group_id
                                                              AND Inv_msg.is_deleted = 0
                                                              AND Inv_msg.severity = 'W'
            GROUP BY Tig.invoice_group_id;

            CREATE INDEX Ix_tmp_ig_warnings
            ON #tmp_ig_warnings(invoice_group_id)
            INCLUDE(Num_of_warnings);

          --Invoice Groups Check Info
            SELECT  Tig.invoice_group_id,
                    Bnk.bank_no,
                    Chkaud.from_check_num,
                    Chkaud.to_check_num
            INTO    #tmp_ig_chks
            FROM    #tmp_ig_list tig
                    INNER JOIN Capspay.Aa_Bank_Check_Num_Audit chkaud ON Chkaud.invoice_group_id = Tig.invoice_group_id
                                                              AND Chkaud.is_deleted = 0
                    INNER JOIN Capspay.Aa_Bank bnk ON Bnk.bank_id = Chkaud.bank_id
                                                      -- AND Bnk.is_deleted = 0;

            CREATE INDEX Ix_tmp_ig_chks
            ON #tmp_ig_chks(invoice_group_id);

          --Net Amount By Invoice Group
            SELECT  Tig.invoice_group_id,
                    COALESCE(COUNT(*) + SUM(COALESCE(Pp.is_sep_expense, 0)), 0) AS Chks_count,
                    FORMAT(SUM(Ps.net_amount), 'N') AS Net_amount
            INTO    #tmp_ig_net_amount
            FROM    #tmp_ig_list tig
                    INNER JOIN Capspay.Ps_Pay_Sheet ps ON Ps.invoice_group_id = Tig.invoice_group_id
                                                          AND Ps.is_deleted = 0
                    LEFT OUTER JOIN Capspay.Ps_Payment pp ON Pp.pay_sheet_id = Ps.pay_sheet_id
                                                             AND Pp.is_deleted = 0
                                                             AND Pp.is_sep_expense = 1
                                                             AND Pp.amount >= 0
                                                             AND Pp.payment_status != 'V'
            WHERE   Ps.net_amount >= 0
            GROUP BY Tig.invoice_group_id;

            CREATE INDEX Ix_tmp_ig_net_amount
            ON #tmp_ig_net_amount(invoice_group_id)
            INCLUDE(Chks_count, Net_amount);

            SELECT  invoice_group_id,
                    SUM(ISNULL(pay_amount, 0)) AS Pay_amount
            INTO    #tmp_ig_gross
            FROM    (
                 --Gross Amount By Invoice Group
                      SELECT    Tig.invoice_group_id,
                                Tcg.g_gross AS Pay_amount
                      FROM      #tmp_ig_list tig
                                INNER JOIN Capspay.Pr_Invoice inv ON Inv.invoice_group_id = Tig.invoice_group_id
                                                              AND Inv.is_deleted = 0
                                INNER JOIN Capspay.Pa_Batch pb ON Pb.invoice_id = Inv.invoice_id
                                                              AND Pb.is_deleted = 0
                                INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.batch_id = Pb.batch_id
                                                              AND Tch.is_deleted = 0
                                INNER JOIN Capspay.Tc_Timecard_Gross tcg ON Tcg.timecard_header_id = Tch.timecard_header_id
                                                              AND Tcg.is_deleted = 0
                      UNION ALL
                 --Expenses
                      SELECT    Tig.invoice_group_id,
                                Tce.expense_amount AS Expense_pay_amount
                      FROM      #tmp_ig_list tig
                                INNER JOIN Capspay.Pr_Invoice inv ON Inv.invoice_group_id = Tig.invoice_group_id
                                                              AND Inv.is_deleted = 0
                                INNER JOIN Capspay.Pa_Batch pb ON Pb.invoice_id = Inv.invoice_id
                                                              AND Pb.is_deleted = 0
                                INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.batch_id = Pb.batch_id
                                                              AND Tch.is_deleted = 0
                                                              AND Tch.timecard_type_id != 5
                                INNER JOIN Capspay.Tc_Expense tce ON Tce.timecard_header_id = Tch.timecard_header_id
                                                              AND Tce.is_deleted = 0
                      UNION ALL
                  --Other Pay
                      SELECT    Tig.invoice_group_id,
                                Tco.other_pay_total_gross AS Other_pay_amount
                      FROM      #tmp_ig_list tig
                                INNER JOIN Capspay.Pr_Invoice inv ON Inv.invoice_group_id = Tig.invoice_group_id
                                                              AND Inv.is_deleted = 0
                                INNER JOIN Capspay.Pa_Batch pb ON Pb.invoice_id = Inv.invoice_id
                                                              AND Pb.is_deleted = 0
                                INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.batch_id = Pb.batch_id
                                                              AND Tch.is_deleted = 0
                                                              AND Tch.timecard_type_id != 5
                                INNER JOIN Capspay.Tc_Other_Pay tco ON Tco.timecard_header_id = Tch.timecard_header_id
                                                              AND Tco.is_deleted = 0
                    ) AS A
            GROUP BY invoice_group_id;

            CREATE INDEX Ix_tmp_ig_gross
            ON #tmp_ig_gross(invoice_group_id)
            INCLUDE(Pay_amount);

          --Bill Amount By Invoice Group
            SELECT  Tig.invoice_group_id,
                    SUM(Tcb.amount) AS Bill_amount
            INTO    #tmp_ig_billing
            FROM    #tmp_ig_list tig
                    INNER JOIN Capspay.Pr_Invoice inv ON Inv.invoice_group_id = Tig.invoice_group_id
                                                         AND Inv.is_deleted = 0
                    INNER JOIN Capspay.Pa_Batch pb ON Pb.invoice_id = Inv.invoice_id
                                                      AND Pb.is_deleted = 0
                    INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.batch_id = Pb.batch_id
                                                              AND Tch.is_deleted = 0
                    INNER JOIN Capspay.Vw_Timecard_Billing tcb ON Tcb.timecard_header_id = Tch.timecard_header_id
                                                              AND Tcb.is_deleted = 0
            GROUP BY Tig.invoice_group_id;

            CREATE INDEX Ix_tmp_ig_billing
            ON #tmp_ig_billing(invoice_group_id);

          --Fringe Amount By Invoice Group
            SELECT  Tig.invoice_group_id,
                    SUM(Tcf.fringe_amount) AS Fringe_amount
            INTO    #tmp_ig_fringes
            FROM    #tmp_ig_list tig
                    INNER JOIN Capspay.Pr_Invoice inv ON Inv.invoice_group_id = Tig.invoice_group_id
                                                         AND Inv.is_deleted = 0
                    INNER JOIN Capspay.Pa_Batch pb ON Pb.invoice_id = Inv.invoice_id
                                                      AND Pb.is_deleted = 0
                    INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.batch_id = Pb.batch_id
                                                              AND Tch.is_deleted = 0
                    INNER JOIN Capspay.Tc_Fringe tcf ON Tcf.timecard_header_id = Tch.timecard_header_id
                                                        AND Tcf.is_deleted = 0
                    INNER JOIN Capspay.Fr_Fringe_Line frl ON Frl.fr_fringe_line_id = Tcf.fr_fringe_line_id
                                                   --AND Frl.is_deleted = 0
                                                   /*removed is_deleted=0, because used fringe lines deleted */
                                                             AND Frl.is_bill_to_client = 1
            GROUP BY Tig.invoice_group_id;

            CREATE INDEX Ix_tmp_ig_fringes
            ON #tmp_ig_fringes(invoice_group_id)
            INCLUDE(Fringe_amount);

          --Fee Only Batches
            SELECT  Tig.invoice_group_id,
                    SUM(Pb_billing.amount) AS Bill_amount
            INTO    #tmp_ig_fee
            FROM    #tmp_ig_list tig
                    INNER JOIN Capspay.Pr_Invoice inv ON Inv.invoice_group_id = Tig.invoice_group_id
                                                         AND Inv.is_deleted = 0
                    INNER JOIN Capspay.Pa_Batch pb ON Pb.invoice_id = Inv.invoice_id
                                                      AND Pb.is_deleted = 0
                    INNER JOIN Capspay.Pa_Batch_Billing pb_billing ON Pb_billing.batch_id = Pb.batch_id
                                                              AND Pb_billing.is_deleted = 0
            GROUP BY Tig.invoice_group_id;

            CREATE INDEX Ix_tmp_ig_fringes
            ON #tmp_ig_fee(invoice_group_id)
            INCLUDE(Bill_amount);

          --Batch and invoice List By Invoice Group
            SELECT  Tig.invoice_group_id,
                    STUFF(( SELECT DISTINCT
                                    CONCAT(',',
                                           IIF(Pb.batch_type = 'Adjustment', CONCAT(CONVERT(VARCHAR, Pb.batch_id),
                                                              '*'), CONVERT(VARCHAR, Pb.batch_id)))
                            FROM    Capspay.Pa_Batch pb
                                    JOIN Capspay.Pr_Invoice inv ON Inv.invoice_id = Pb.invoice_id
                                                              AND Inv.is_deleted = 0
                            WHERE   Inv.invoice_group_id = Tig.invoice_group_id
                                    AND Pb.is_deleted = 0
                          FOR
                            XML PATH('')
                          ), 1, 1, '') AS Batchlist,
                    STUFF(( SELECT DISTINCT
                                    CONCAT(',', Inv.invoice_num)
                            FROM    Capspay.Pr_Invoice inv
                            WHERE   Inv.invoice_group_id = Tig.invoice_group_id
                                    AND Inv.is_deleted = 0
                          FOR
                            XML PATH('')
                          ), 1, 1, '') AS Invoicelist,
                    STUFF((SELECT     DISTINCT
                                    CONCAT(Cl.client_name, ',')
                           FROM     Capspay.Cl_Client cl
                                    INNER JOIN Capspay.Cl_Project proj ON Proj.client_id = Cl.client_id
                                                              AND Proj.is_deleted = 0
                                    INNER JOIN Capspay.Pa_Batch pb ON Pb.project_id = Proj.project_id
                                                              AND Pb.is_deleted = 0
                                    INNER JOIN Capspay.Pr_Invoice inv ON Inv.invoice_id = Pb.invoice_id
                                                              AND Inv.is_deleted = 0
                           WHERE    Inv.invoice_group_id = Tig.invoice_group_id
                                    AND Inv.is_deleted = 0
                    FOR   XML PATH(''),
                              TYPE).value('.', 'NVARCHAR(MAX)'), 1, 0, '') AS Clientname,
                    STUFF((SELECT     DISTINCT
                                    CONCAT(Proj.proj_name, ',')
                           FROM     Capspay.Cl_Project proj
                                    INNER JOIN Capspay.Pa_Batch pb ON Pb.project_id = Proj.project_id
                                                              AND Pb.is_deleted = 0
                                    INNER JOIN Capspay.Pr_Invoice inv ON Inv.invoice_id = Pb.invoice_id
                                                              AND Inv.is_deleted = 0
                           WHERE    Inv.invoice_group_id = Tig.invoice_group_id
                                    AND Inv.is_deleted = 0
                    FOR   XML PATH(''),
                              TYPE).value('.', 'NVARCHAR(MAX)'), 1, 0, '') AS Projectname
            INTO    #tmp_ig_batch_invoice
            FROM    #tmp_ig_list tig
            GROUP BY Tig.invoice_group_id;

            CREATE INDEX Ix_tmp_ig_batch_invoice
            ON #tmp_ig_batch_invoice(invoice_group_id)
            INCLUDE(Batchlist, Invoicelist, Clientname, Projectname);

          --Batch type by invoice group(always same batch types are consolidated, hence picking max of batch_type)
            SELECT  Tig.invoice_group_id,
                    MAX(Pb.batch_type) AS Batch_type
            INTO    #tmp_ig_batch_type
            FROM    #tmp_ig_list tig
                    INNER JOIN Capspay.Pr_Invoice inv ON Inv.invoice_group_id = Tig.invoice_group_id
                                                         AND Inv.is_deleted = 0
                    INNER JOIN Capspay.Pa_Batch pb ON Pb.invoice_id = Inv.invoice_id
                                                      AND Pb.is_deleted = 0
            GROUP BY Tig.invoice_group_id;

          --Result
            SELECT          DISTINCT
                    Ofc.office_id AS Officeid,
                    Ofc.office_abrev AS Officename,
                    LEFT(Igbi.clientname, LEN(Igbi.clientname) - 1) AS Clientname,
                    Ig.client_id AS Clientid,
                    LEFT(Igbi.projectname, LEN(Igbi.projectname) - 1) AS Projectname,
                    Ig.invoice_group_id AS Invoicegroupid,
                    Igbi.invoicelist AS Invoicelist,
                    Igbi.batchlist AS Batchlist,
                    IIF(Ig.is_sent_to_accounting = 1 AND ig.STATUS='Processed', 'Sent to GL',IIF(Ig.is_sent_to_accounting = 1 AND ig.STATUS='Running', ig.STATUS, IIF(Ig.is_checks_printed = 1, IIF(Ig.is_on_hold = 1, Ig.status
                    + '-cp(H)', Ig.status + '-cp'), Ig.status))) AS Invoicegroupstatus,
                    FORMAT(Ig.due_date, 'yyyy-MM-dd') AS Duedate,
                    FORMAT(Ig.pay_date, 'yyyy-MM-dd') AS Paydate,
                    ISNULL(Tinvc.num_of_invoices, 0) AS Numberofinvoices,
                    ISNULL(Ttc.num_of_tc, 0) AS Numberoftimecards,
                    ISNULL(Tin.num_of_notes, 0) AS Notes,
                    Ig.update_count AS Updatecount,
                    CASE WHEN Pb.batch_type = 'Adjustment'
                              OR Pb.batch_type = 'Reissue-Checks' THEN 1
                         ELSE 0
                    END AS Isadjustment,
                    Usr.user_id AS Userid,
                    Tie.num_of_errors AS Errors,
                    Tiw.num_of_warnings AS Warnings,
                    Ig.is_check_reissue AS Ischeckreissue,
                    Cl.has_outstanding_balance AS Hasoutstandingbalance,
                    Ig.project_id AS Projectid,
                    Ig.is_check_numbers_assigned AS Ischecknumbersassigned,
                    Ig.is_checks_printed AS Ischecksprinted,
                    Ig.is_sent_to_accounting AS Issenttoaccounting,
                    Ig.is_on_hold AS Isonhold,
                    ISNULL(Chks.bank_no, '') AS Banknumber,
                    ISNULL(Chks.from_check_num, '') AS Fromchecknumber,
                    ISNULL(Chks.to_check_num, '') AS Tochecknumber,
                    ISNULL(Na.chks_count, 0) AS Checkscount,
                    ISNULL(Na.net_amount, '0.00') AS Netamount,
                    ISNULL(Proj.report_group_id, 0) AS Reportgroupid,
                    FORMAT(ROUND(ISNULL(Igb.bill_amount, 0)
                                 + ISNULL(Igf.fringe_amount, 0)
                                 + ISNULL(Igg.pay_amount, 0)
                                 + ISNULL(Fee_only_batches.bill_amount, 0), 2),
                           'N') AS Invoicetotal,
                    Ig.is_executive_pay AS Isexecutivepay,
                    Batch_type.batch_type AS Batchtype,
                    Cl.am_customer_num AS Amcustomernumber,
                    cl.Has_Outstanding_Balance AS hasOutstandingBalance,
                    @V_Total_Ig_Count AS Totalcount,
                    ig.Is_ACH_Debit AS isAchDebit,
                    ig.Is_ACH_Debit_Approved AS isAchDebitApproved,
                    ig.ACH_Debit_Approve_Date AS achDebitApprovedDate,
                    ig.ACH_Debit_Approve_By AS achDebitApprovedBy,
                    ach_user.User_Id AS achDebitApprovedByUser,
				ISNULL(client_ach.isCodAchClient, 0) AS isCodAchClient,
				IIF(igachnotes.Num_of_notes>0,1,0) AS achDebitNotes
            FROM    #tmp_ig_list tig
                    INNER JOIN Capspay.Pr_Invoice_Group ig ON Tig.invoice_group_id = Ig.invoice_group_id
                                                              AND Ig.is_deleted = 0
                    INNER JOIN Capspay.Pr_Invoice inv ON Inv.invoice_group_id = Ig.invoice_group_id
                                                         AND Inv.is_deleted = 0
                    INNER JOIN Capspay.Pa_Batch pb ON Pb.invoice_id = Inv.invoice_id
                                                      AND Pb.is_deleted = 0
                    INNER JOIN Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id
                                                          AND Proj.is_deleted = 0
                    INNER JOIN Capspay.Cl_Client cl ON Cl.client_id = Proj.client_id
                                                       AND Cl.is_deleted = 0
                    LEFT JOIN ( SELECT     DISTINCT
                                        cl.Client_Id AS clientId,
                                        1 AS isCodAchClient
                                FROM    Capspay.Pr_Invoice_Group invg
                                        INNER JOIN #tmp_ig_list igl ON invg.invoice_group_id = igl.invoice_group_id
                                        INNER JOIN Capspay.Cl_Client cl ON cl.client_id = invg.client_id
                                                              AND cl.is_deleted = 0
                                WHERE   invg.is_deleted = 0
                                        AND cl.credit_terms = 'COD ACH'
                              ) client_ach ON client_ach.clientId = ig.Client_Id
                    INNER JOIN Capspay.Ax_Office ofc ON Ofc.office_id = ISNULL(Ig.invoice_office_id,
                                                              Ig.office_id)
                    LEFT OUTER JOIN Capspay.Sys_Security_User usr ON Usr.security_user_id = Ig.updated_by
                    LEFT OUTER JOIN Capspay.Sys_Security_User ach_user ON ach_user.security_user_id = Ig.ACH_Debit_Approve_By
                    LEFT OUTER JOIN #tmp_inv_count tinvc ON Tinvc.invoice_group_id = Ig.invoice_group_id
                    LEFT OUTER JOIN #tmp_tc_count ttc ON Ttc.invoice_group_id = Ig.invoice_group_id
                    LEFT OUTER JOIN #tmp_ig_notes tin ON Tin.invoice_group_id = Inv.invoice_group_id
                    LEFT OUTER JOIN #tmp_ig_errors tie ON Tie.invoice_group_id = Ig.invoice_group_id
                    LEFT OUTER JOIN #tmp_ig_warnings tiw ON Tiw.invoice_group_id = Ig.invoice_group_id
                    LEFT OUTER JOIN #tmp_ig_chks chks ON Chks.invoice_group_id = Tig.invoice_group_id
                    LEFT OUTER JOIN #tmp_ig_net_amount na ON Na.invoice_group_id = Tig.invoice_group_id
                    LEFT OUTER JOIN #tmp_ig_gross igg ON Igg.invoice_group_id = Tig.invoice_group_id
                    LEFT OUTER JOIN #tmp_ig_billing igb ON Igb.invoice_group_id = Tig.invoice_group_id
                    LEFT OUTER JOIN #tmp_ig_fringes igf ON Igf.invoice_group_id = Tig.invoice_group_id
                    LEFT OUTER JOIN #tmp_ig_batch_invoice igbi ON Igbi.invoice_group_id = Tig.invoice_group_id
                    LEFT OUTER JOIN #tmp_ig_fee fee_only_batches ON Fee_only_batches.invoice_group_id = Tig.invoice_group_id
                    LEFT OUTER JOIN #tmp_ig_batch_type batch_type ON Batch_type.invoice_group_id = Tig.invoice_group_id
				LEFT OUTER JOIN #tmp_ACH_ig_notes igachnotes ON igachnotes.invoice_group_id = ig.Invoice_Group_Id
		  WHERE   Ig.is_deleted = 0
            ORDER BY FORMAT(Ig.pay_date, 'yyyy-MM-dd') DESC,
                    batchlist DESC;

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