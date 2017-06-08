SET Ansi_nulls ON

Go

SET Quoted_identifier ON

Go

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
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;
	

    BEGIN
      /*Usage: Invoicing Screen in the Main App*/
        BEGIN Try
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
            SELECT  @V_Total_Ig_Count = COUNT(DISTINCT Ig.Invoice_group_id)
            FROM    Capspay.Pr_invoice_group ig
                    INNER JOIN Capspay.Pr_invoice inv ON Inv.Invoice_group_id = Ig.Invoice_group_id
                                                         AND Inv.Is_deleted = 0
                    INNER JOIN Capspay.Pa_batch pb ON Pb.Invoice_id = Inv.Invoice_id
                                                      AND Pb.Is_deleted = 0
                    INNER JOIN Capspay.Cl_project proj ON Proj.Project_id = Pb.Project_id
                                                          AND Proj.Is_deleted = 0
                    INNER JOIN Capspay.Cl_client cl ON Cl.Client_id = Proj.Client_id
                                                       AND Cl.Is_deleted = 0
            WHERE   Ig.Is_deleted = 0
                    AND Cl.Eor_id = @P_Eor_Id
                    AND Ig.Is_finalized = 1
                    AND ( @P_Batch_Id IS NULL
                          OR Pb.Batch_id = @P_Batch_Id
                        )
                    AND ( @P_Invoice_Num IS NULL
                          OR Inv.Invoice_num = @P_Invoice_Num
                        )
                    AND ( @P_Invoice_Group_Id IS NULL
                          OR Ig.Invoice_group_id = @P_Invoice_Group_Id
                        )
                    AND ( isnull(@P_Client_Id,0) = 0
                          OR Cl.Client_id = @P_Client_Id
                        )
                    AND ( isnull(@P_Project_Id,0) = 0
                          OR Proj.Project_id = @P_Project_Id
                        )
                    AND Ig.Is_sent_to_accounting <> @P_Show_Active
                    AND ( @P_Office_Id IS NULL
                          OR isnull(Ig.Invoice_office_id, Ig.Office_id) = @P_Office_Id
                        )
                    AND ( isnull(@P_User_Id, 0) = 0
                          OR Ig.Updated_by = @P_User_Id
                        )
                    AND ( @P_Pay_Date_From IS NULL
                          OR Ig.Pay_date BETWEEN @P_Pay_Date_From
                                         AND     @P_Pay_Date_To
                        )
                    AND ( @P_Ig_Status IS NULL
                          OR ( @P_Show_Active = 1
                               AND Ig.Is_sent_to_accounting = 0
                               AND iif(Ig.Is_checks_printed = 1, iif(Ig.Is_on_hold = 1, Ig.[status]
                               + '-cp(H)', Ig.[status] + '-cp'), Ig.[status]) = @P_Ig_Status
                             )
                        )
                    AND ( @P_Batch_Type IS NULL
                          OR Pb.Batch_type = @P_Batch_Type
                        );

          --Filtered Invoice Groups Ids list
            CREATE TABLE #tmp_ig_list
                (
                  Invoice_group_id BIGINT
                );

            INSERT  INTO #tmp_ig_list
                    SELECT     DISTINCT
                            Ig.Invoice_group_id
                    FROM    Capspay.Pr_invoice_group ig
                            INNER JOIN Capspay.Pr_invoice inv ON Inv.Invoice_group_id = Ig.Invoice_group_id
                                                              AND Inv.Is_deleted = 0
                            INNER JOIN Capspay.Pa_batch pb ON Pb.Invoice_id = Inv.Invoice_id
                                                              AND Pb.Is_deleted = 0
                            INNER JOIN Capspay.Cl_project proj ON Proj.Project_id = Pb.Project_id
                                                              AND Proj.Is_deleted = 0
                            INNER JOIN Capspay.Cl_client cl ON Cl.Client_id = Proj.Client_id
                                                              AND Cl.Is_deleted = 0
                    WHERE   Ig.Is_deleted = 0
                            AND Cl.Eor_id = @P_Eor_Id
                            AND Ig.Is_finalized = 1
                            AND ( @P_Batch_Id IS NULL
                                  OR Pb.Batch_id = @P_Batch_Id
                                )
                            AND ( @P_Invoice_Num IS NULL
                                  OR Inv.Invoice_num = @P_Invoice_Num
                                )
                            AND ( @P_Invoice_Group_Id IS NULL
                                  OR Ig.Invoice_group_id = @P_Invoice_Group_Id
                                )
                            AND ( isnull(@P_Client_Id, 0) = 0
                                  OR Cl.Client_id = @P_Client_Id
                                )
                            AND ( isnull(@P_Project_Id, 0) = 0
                                  OR Proj.Project_id = @P_Project_Id
                                )
                            AND Ig.Is_sent_to_accounting <> @P_Show_Active
                            AND ( @P_Office_Id IS NULL
                                  OR isnull(Ig.Invoice_office_id, Ig.Office_id) = @P_Office_Id
                                )
                            AND ( isnull(@P_User_Id, 0) = 0
                                  OR Ig.Updated_by = @P_User_Id
                                )
                            AND ( @P_Pay_Date_From IS NULL
                                  OR Ig.Pay_date BETWEEN @P_Pay_Date_From
                                                 AND     @P_Pay_Date_To
                                )
                            AND ( @P_Ig_Status IS NULL
                                  OR ( @P_Show_Active = 1
                                       AND Ig.Is_sent_to_accounting = 0
                                       AND iif(Ig.Is_checks_printed = 1, iif(Ig.Is_on_hold = 1, Ig.[status]
                                       + '-cp(H)', Ig.[status] + '-cp'), Ig.[status]) = @P_Ig_Status
                                     )
                                )
                            AND ( @P_Batch_Type IS NULL
                                  OR Pb.Batch_type = @P_Batch_Type
                                )
                    ORDER BY Ig.Invoice_group_id DESC
                            Offset @P_Pageoffset Rows FETCH Next @P_Pagelimit
                            Rows Only;
          
            CREATE INDEX Ix_tmp_ig_list
            ON #tmp_ig_list(Invoice_group_id);

          --Number of Invoices By Invoice Group
            SELECT  Inv.Invoice_group_id,
                    COUNT(Inv.Invoice_id) AS Num_of_invoices
            INTO    #tmp_inv_count
            FROM    Capspay.Pr_invoice inv
                    INNER JOIN #tmp_ig_list tig ON Tig.Invoice_group_id = Inv.Invoice_group_id
            WHERE   Inv.Is_deleted = 0
            GROUP BY Inv.Invoice_group_id;

            CREATE INDEX Ix_tmp_inv_count
            ON #tmp_inv_count(Invoice_group_id)
            Include (Num_of_invoices);

          --Number of Timecards By Invoice Group
            SELECT  Inv.Invoice_group_id,
                    COUNT(Tch.Timecard_header_id) AS Num_of_tc
            INTO    #tmp_tc_count
            FROM    Capspay.Pr_invoice inv
                    INNER JOIN #tmp_ig_list tig ON Tig.Invoice_group_id = Inv.Invoice_group_id
                    INNER JOIN Capspay.Pa_batch pb ON Pb.Invoice_id = Inv.Invoice_id
                                                      AND Pb.Is_deleted = 0
                    INNER JOIN Capspay.Tc_timecard_header tch ON Tch.Batch_id = Pb.Batch_id
                                                              AND Tch.Is_deleted = 0
            WHERE   Inv.Is_deleted = 0
            GROUP BY Inv.Invoice_group_id;

            CREATE INDEX Ix_tmp_tc_count
            ON #tmp_tc_count(Invoice_group_id)
            Include(Num_of_tc);

          --Invoice Group Notes
            SELECT  Tig.Invoice_group_id,
                    COUNT(Tx.Text_id) AS Num_of_notes
            INTO    #tmp_ig_notes
            FROM    #tmp_ig_list tig
                    INNER JOIN Capspay.Su_text tx ON Tig.Invoice_group_id = Tx.Parent_key
                                                     AND Tx.Parent_table = 'INVG'
                                                     AND Tx.Is_deleted = 0
            GROUP BY Tig.Invoice_group_id;

            CREATE INDEX Ix_tmp_ig_notes
            ON #tmp_ig_notes(Invoice_group_id)
            Include(Num_of_notes);

          --ACH Invoice Group Notes
          SELECT     Tig.Invoice_group_id,
                     COUNT(Tx.Text_id) AS Num_of_notes
          INTO       #tmp_ach_ig_notes
          FROM       #tmp_ig_list tig
          INNER JOIN Capspay.Su_text tx ON Tig.Invoice_group_id = Tx.Parent_key
                                           AND Tx.Parent_table = 'ACHINVG'
                                           AND Tx.Is_deleted = 0
          GROUP      BY
            Tig.Invoice_group_id

            CREATE INDEX Ix_tmp_ach_ig_notes
            ON #tmp_ach_ig_notes(Invoice_group_id)
            Include(Num_of_notes);

          --Invoice Group Errors
            SELECT  Tig.Invoice_group_id,
                    COUNT(Inv_msg.Invoice_messages_id) AS Num_of_errors
            INTO    #tmp_ig_errors
            FROM    #tmp_ig_list tig
                    INNER JOIN Capspay.Pr_invoice_messages inv_msg ON Tig.Invoice_group_id = Inv_msg.Invoice_group_id
                                                              AND Inv_msg.Is_deleted = 0
                                                              AND Inv_msg.Severity = 'E'
            GROUP BY Tig.Invoice_group_id;

            CREATE INDEX Ix_tmp_ig_errors
            ON #tmp_ig_errors(Invoice_group_id);

          --Invoice Group Warnings
            SELECT  Tig.Invoice_group_id,
                    COUNT(Inv_msg.Invoice_messages_id) AS Num_of_warnings
            INTO    #tmp_ig_warnings
            FROM    #tmp_ig_list tig
                    INNER JOIN Capspay.Pr_invoice_messages inv_msg ON Tig.Invoice_group_id = Inv_msg.Invoice_group_id
                                                              AND Inv_msg.Is_deleted = 0
                                                              AND Inv_msg.Severity = 'W'
            GROUP BY Tig.Invoice_group_id;

            CREATE INDEX Ix_tmp_ig_warnings
            ON #tmp_ig_warnings(Invoice_group_id)
            Include(Num_of_warnings);

          --Invoice Groups Check Info
            SELECT  Tig.Invoice_group_id,
                    Bnk.Bank_no,
                    Chkaud.From_check_num,
                    Chkaud.To_check_num
            INTO    #tmp_ig_chks
            FROM    #tmp_ig_list tig
                    INNER JOIN Capspay.Aa_bank_check_num_audit chkaud ON Chkaud.Invoice_group_id = Tig.Invoice_group_id
                                                              AND Chkaud.Is_deleted = 0
                    INNER JOIN Capspay.Aa_bank bnk ON Bnk.Bank_id = Chkaud.Bank_id
                                                      -- AND Bnk.is_deleted = 0;

            CREATE INDEX Ix_tmp_ig_chks
            ON #tmp_ig_chks(Invoice_group_id);

          --Net Amount By Invoice Group
            SELECT  Tig.Invoice_group_id,
                    COALESCE(COUNT(*) + SUM(COALESCE(Pp.Is_sep_expense, 0)), 0) AS Chks_count,
                    format(SUM(Ps.Net_amount), 'N') AS Net_amount
            INTO    #tmp_ig_net_amount
            FROM    #tmp_ig_list tig
                    INNER JOIN Capspay.Ps_pay_sheet ps ON Ps.Invoice_group_id = Tig.Invoice_group_id
                                                          AND Ps.Is_deleted = 0
                    LEFT OUTER JOIN Capspay.Ps_payment pp ON Pp.Pay_sheet_id = Ps.Pay_sheet_id
                                                             AND Pp.Is_deleted = 0
                                                             AND Pp.Is_sep_expense = 1
                                                             AND Pp.Amount >= 0
                                                             AND Pp.Payment_status != 'V'
            WHERE   Ps.Net_amount >= 0
            GROUP BY Tig.Invoice_group_id;

            CREATE INDEX Ix_tmp_ig_net_amount
            ON #tmp_ig_net_amount(Invoice_group_id)
            Include(Chks_count, Net_amount);

            SELECT  Invoice_group_id,
                    SUM(isnull(Pay_amount, 0)) AS Pay_amount
            INTO    #tmp_ig_gross
            FROM    (
                 --Gross Amount By Invoice Group
                      SELECT    Tig.Invoice_group_id,
                                Tcg.G_gross AS Pay_amount
                      FROM      #tmp_ig_list tig
                                INNER JOIN Capspay.Pr_invoice inv ON Inv.Invoice_group_id = Tig.Invoice_group_id
                                                              AND Inv.Is_deleted = 0
                                INNER JOIN Capspay.Pa_batch pb ON Pb.Invoice_id = Inv.Invoice_id
                                                              AND Pb.Is_deleted = 0
                                INNER JOIN Capspay.Tc_timecard_header tch ON Tch.Batch_id = Pb.Batch_id
                                                              AND Tch.Is_deleted = 0
                                INNER JOIN Capspay.Tc_timecard_gross tcg ON Tcg.Timecard_header_id = Tch.Timecard_header_id
                                                              AND Tcg.Is_deleted = 0
                      UNION ALL
                 --Expenses
                      SELECT    Tig.Invoice_group_id,
                                Tce.Expense_amount AS Expense_pay_amount
                      FROM      #tmp_ig_list tig
                                INNER JOIN Capspay.Pr_invoice inv ON Inv.Invoice_group_id = Tig.Invoice_group_id
                                                              AND Inv.Is_deleted = 0
                                INNER JOIN Capspay.Pa_batch pb ON Pb.Invoice_id = Inv.Invoice_id
                                                              AND Pb.Is_deleted = 0
                                INNER JOIN Capspay.Tc_timecard_header tch ON Tch.Batch_id = Pb.Batch_id
                                                              AND Tch.Is_deleted = 0
                                                              AND Tch.Timecard_type_id != 5
                                INNER JOIN Capspay.Tc_expense tce ON Tce.Timecard_header_id = Tch.Timecard_header_id
                                                              AND Tce.Is_deleted = 0
                      UNION ALL
                  --Other Pay
                      SELECT    Tig.Invoice_group_id,
                                Tco.Other_pay_total_gross AS Other_pay_amount
                      FROM      #tmp_ig_list tig
                                INNER JOIN Capspay.Pr_invoice inv ON Inv.Invoice_group_id = Tig.Invoice_group_id
                                                              AND Inv.Is_deleted = 0
                                INNER JOIN Capspay.Pa_batch pb ON Pb.Invoice_id = Inv.Invoice_id
                                                              AND Pb.Is_deleted = 0
                                INNER JOIN Capspay.Tc_timecard_header tch ON Tch.Batch_id = Pb.Batch_id
                                                              AND Tch.Is_deleted = 0
                                                              AND Tch.Timecard_type_id != 5
                                INNER JOIN Capspay.Tc_other_pay tco ON Tco.Timecard_header_id = Tch.Timecard_header_id
                                                              AND Tco.Is_deleted = 0
                    ) AS A
            GROUP BY Invoice_group_id;

            CREATE INDEX Ix_tmp_ig_gross
            ON #tmp_ig_gross(Invoice_group_id)
            Include(Pay_amount);

          --Bill Amount By Invoice Group
            SELECT  Tig.Invoice_group_id,
                    SUM(Tcb.Amount) AS Bill_amount
            INTO    #tmp_ig_billing
            FROM    #tmp_ig_list tig
                    INNER JOIN Capspay.Pr_invoice inv ON Inv.Invoice_group_id = Tig.Invoice_group_id
                                                         AND Inv.Is_deleted = 0
                    INNER JOIN Capspay.Pa_batch pb ON Pb.Invoice_id = Inv.Invoice_id
                                                      AND Pb.Is_deleted = 0
                    INNER JOIN Capspay.Tc_timecard_header tch ON Tch.Batch_id = Pb.Batch_id
                                                              AND Tch.Is_deleted = 0
                    INNER JOIN Capspay.Vw_timecard_billing tcb ON Tcb.Timecard_header_id = Tch.Timecard_header_id
                                                              AND Tcb.Is_deleted = 0
            GROUP BY Tig.Invoice_group_id;

            CREATE INDEX Ix_tmp_ig_billing
            ON #tmp_ig_billing(Invoice_group_id);

          --Fringe Amount By Invoice Group
            SELECT  Tig.Invoice_group_id,
                    SUM(Tcf.Fringe_amount) AS Fringe_amount
            INTO    #tmp_ig_fringes
            FROM    #tmp_ig_list tig
                    INNER JOIN Capspay.Pr_invoice inv ON Inv.Invoice_group_id = Tig.Invoice_group_id
                                                         AND Inv.Is_deleted = 0
                    INNER JOIN Capspay.Pa_batch pb ON Pb.Invoice_id = Inv.Invoice_id
                                                      AND Pb.Is_deleted = 0
                    INNER JOIN Capspay.Tc_timecard_header tch ON Tch.Batch_id = Pb.Batch_id
                                                              AND Tch.Is_deleted = 0
                    INNER JOIN Capspay.Tc_fringe tcf ON Tcf.Timecard_header_id = Tch.Timecard_header_id
                                                        AND Tcf.Is_deleted = 0
                    INNER JOIN Capspay.Fr_fringe_line frl ON Frl.Fr_fringe_line_id = Tcf.Fr_fringe_line_id
                                                   --AND Frl.is_deleted = 0
                                                   /*removed is_deleted=0, because used fringe lines deleted */
                                                             AND Frl.Is_bill_to_client = 1
            GROUP BY Tig.Invoice_group_id;

            CREATE INDEX Ix_tmp_ig_fringes
            ON #tmp_ig_fringes(Invoice_group_id)
            Include(Fringe_amount);

          --Fee Only Batches
            SELECT  Tig.Invoice_group_id,
                    SUM(Pb_billing.Amount) AS Bill_amount
            INTO    #tmp_ig_fee
            FROM    #tmp_ig_list tig
                    INNER JOIN Capspay.Pr_invoice inv ON Inv.Invoice_group_id = Tig.Invoice_group_id
                                                         AND Inv.Is_deleted = 0
                    INNER JOIN Capspay.Pa_batch pb ON Pb.Invoice_id = Inv.Invoice_id
                                                      AND Pb.Is_deleted = 0
                    INNER JOIN Capspay.Pa_batch_billing pb_billing ON Pb_billing.Batch_id = Pb.Batch_id
                                                              AND Pb_billing.Is_deleted = 0
            GROUP BY Tig.Invoice_group_id;

            CREATE INDEX Ix_tmp_ig_fringes
            ON #tmp_ig_fee(Invoice_group_id)
            Include(Bill_amount);

          --Batch and invoice List By Invoice Group
            SELECT  Tig.Invoice_group_id,
                    STUFF(( SELECT DISTINCT
                                    concat(',',
                                           iif(Pb.Batch_type = 'Adjustment', concat(CONVERT(VARCHAR, Pb.Batch_id),
                                                              '*'), CONVERT(VARCHAR, Pb.Batch_id)))
                            FROM    Capspay.Pa_batch pb
                                    JOIN Capspay.Pr_invoice inv ON Inv.Invoice_id = Pb.Invoice_id
                                                              AND Inv.Is_deleted = 0
                            WHERE   Inv.Invoice_group_id = Tig.Invoice_group_id
                                    AND Pb.Is_deleted = 0
                          FOR
                            Xml Path('')
                          ), 1, 1, '') AS Batchlist,
                    STUFF(( SELECT DISTINCT
                                    concat(',', Inv.Invoice_num)
                            FROM    Capspay.Pr_invoice inv
                            WHERE   Inv.Invoice_group_id = Tig.Invoice_group_id
                                    AND Inv.Is_deleted = 0
                          FOR
                            Xml Path('')
                          ), 1, 1, '') AS Invoicelist,
                    STUFF((SELECT     DISTINCT
                                    concat(Cl.Client_name, ',')
                           FROM     Capspay.Cl_client cl
                                    INNER JOIN Capspay.Cl_project proj ON Proj.Client_id = Cl.Client_id
                                                              AND Proj.Is_deleted = 0
                                    INNER JOIN Capspay.Pa_batch pb ON Pb.Project_id = Proj.Project_id
                                                              AND Pb.Is_deleted = 0
                                    INNER JOIN Capspay.Pr_invoice inv ON Inv.Invoice_id = Pb.Invoice_id
                                                              AND Inv.Is_deleted = 0
                           WHERE    Inv.Invoice_group_id = Tig.Invoice_group_id
                                    AND Inv.Is_deleted = 0
                    FOR   Xml Path(''),
                              Type).value('.', 'NVARCHAR(MAX)'), 1, 0, '') AS Clientname,
                    STUFF((SELECT     DISTINCT
                                    concat(Proj.Proj_name, ',')
                           FROM     Capspay.Cl_project proj
                                    INNER JOIN Capspay.Pa_batch pb ON Pb.Project_id = Proj.Project_id
                                                              AND Pb.Is_deleted = 0
                                    INNER JOIN Capspay.Pr_invoice inv ON Inv.Invoice_id = Pb.Invoice_id
                                                              AND Inv.Is_deleted = 0
                           WHERE    Inv.Invoice_group_id = Tig.Invoice_group_id
                                    AND Inv.Is_deleted = 0
                    FOR   Xml Path(''),
                              Type).value('.', 'NVARCHAR(MAX)'), 1, 0, '') AS Projectname
            INTO    #tmp_ig_batch_invoice
            FROM    #tmp_ig_list tig
            GROUP BY Tig.Invoice_group_id;

            CREATE INDEX Ix_tmp_ig_batch_invoice
            ON #tmp_ig_batch_invoice(Invoice_group_id)
            Include(Batchlist, Invoicelist, Clientname, Projectname);

          --Batch type by invoice group(always same batch types are consolidated, hence picking max of batch_type)
            SELECT  Tig.Invoice_group_id,
                    MAX(Pb.Batch_type) AS Batch_type
            INTO    #tmp_ig_batch_type
            FROM    #tmp_ig_list tig
                    INNER JOIN Capspay.Pr_invoice inv ON Inv.Invoice_group_id = Tig.Invoice_group_id
                                                         AND Inv.Is_deleted = 0
                    INNER JOIN Capspay.Pa_batch pb ON Pb.Invoice_id = Inv.Invoice_id
                                                      AND Pb.Is_deleted = 0
            GROUP BY Tig.Invoice_group_id;

          --Result
            SELECT          DISTINCT
                    Ofc.Office_id AS Officeid,
                    Ofc.Office_abrev AS Officename,
                    LEFT(Igbi.Clientname, LEN(Igbi.Clientname) - 1) AS Clientname,
                    Ig.Client_id AS Clientid,
                    LEFT(Igbi.Projectname, LEN(Igbi.Projectname) - 1) AS Projectname,
                    Ig.Invoice_group_id AS Invoicegroupid,
                    Igbi.Invoicelist AS Invoicelist,
                    Igbi.Batchlist AS Batchlist,
                    iif(Ig.Is_sent_to_accounting = 1 AND Ig.Status='Processed', 'Sent to GL',iif(Ig.Is_sent_to_accounting = 1 AND Ig.Status='Running', Ig.Status, iif(Ig.Is_checks_printed = 1, iif(Ig.Is_on_hold = 1, Ig.Status
                    + '-cp(H)', Ig.Status + '-cp'), Ig.Status))) AS Invoicegroupstatus,
                    format(Ig.Due_date, 'yyyy-MM-dd') AS Duedate,
                    format(Ig.Pay_date, 'yyyy-MM-dd') AS Paydate,
                    isnull(Tinvc.Num_of_invoices, 0) AS Numberofinvoices,
                    isnull(Ttc.Num_of_tc, 0) AS Numberoftimecards,
                    isnull(Tin.Num_of_notes, 0) AS Notes,
                    Ig.Update_count AS Updatecount,
                    CASE WHEN Pb.Batch_type = 'Adjustment'
                              OR Pb.Batch_type = 'Reissue-Checks' THEN 1
                         ELSE 0
                    END AS Isadjustment,
                    Usr.User_id AS Userid,
                    Tie.Num_of_errors AS Errors,
                    Tiw.Num_of_warnings AS Warnings,
                    Ig.Is_check_reissue AS Ischeckreissue,
                    Cl.Has_outstanding_balance AS Hasoutstandingbalance,
                    Ig.Project_id AS Projectid,
                    Ig.Is_check_numbers_assigned AS Ischecknumbersassigned,
                    Ig.Is_checks_printed AS Ischecksprinted,
                    Ig.Is_sent_to_accounting AS Issenttoaccounting,
                    Ig.Is_on_hold AS Isonhold,
                    isnull(Chks.Bank_no, '') AS Banknumber,
                    isnull(Chks.From_check_num, '') AS Fromchecknumber,
                    isnull(Chks.To_check_num, '') AS Tochecknumber,
                    isnull(Na.Chks_count, 0) AS Checkscount,
                    isnull(Na.Net_amount, '0.00') AS Netamount,
                    isnull(Proj.Report_group_id, 0) AS Reportgroupid,
                    format(ROUND(isnull(Igb.Bill_amount, 0)
                                 + isnull(Igf.Fringe_amount, 0)
                                 + isnull(Igg.Pay_amount, 0)
                                 + isnull(Fee_only_batches.Bill_amount, 0), 2),
                           'N') AS Invoicetotal,
                    Ig.Is_executive_pay AS Isexecutivepay,
                    Batch_type.Batch_type AS Batchtype,
                    Cl.Am_customer_num AS Amcustomernumber,
                    Cl.Has_outstanding_balance AS Hasoutstandingbalance,
                    @V_Total_Ig_Count AS Totalcount,
                    Ig.Is_ach_debit AS Isachdebit,
                    Ig.Is_ach_debit_approved AS Isachdebitapproved,
                    Ig.Ach_debit_approve_date AS Achdebitapproveddate,
                    Ig.Ach_debit_approve_by AS Achdebitapprovedby,
                    Ach_user.User_id AS Achdebitapprovedbyuser,
					isnull(Client_ach.Iscodachclient, 0) AS Iscodachclient,
					ISNULL(isCodAchProject, 0) AS isCodAchProject, 
					IIF(Igachnotes.Num_of_notes>0,1,0) AS Achdebitnotes
            FROM    #tmp_ig_list tig
                    INNER JOIN Capspay.Pr_invoice_group ig ON Tig.Invoice_group_id = Ig.Invoice_group_id
                                                              AND Ig.Is_deleted = 0
                    INNER JOIN Capspay.Pr_invoice inv ON Inv.Invoice_group_id = Ig.Invoice_group_id
                                                         AND Inv.Is_deleted = 0
                    INNER JOIN Capspay.Pa_batch pb ON Pb.Invoice_id = Inv.Invoice_id
                                                      AND Pb.Is_deleted = 0
                    INNER JOIN Capspay.Cl_project proj ON Proj.Project_id = Pb.Project_id
                                                          AND Proj.Is_deleted = 0
                    INNER JOIN Capspay.Cl_client cl ON Cl.Client_id = Proj.Client_id
                                                       AND Cl.Is_deleted = 0
                    LEFT JOIN ( SELECT     DISTINCT
                                        Cl.Client_id AS Clientid,
                                        1 AS Iscodachclient
                                FROM    Capspay.Pr_invoice_group invg
                                        INNER JOIN #tmp_ig_list igl ON Invg.Invoice_group_id = Igl.Invoice_group_id
                                        INNER JOIN Capspay.Cl_client cl ON Cl.Client_id = Invg.Client_id
                                                              AND Cl.Is_deleted = 0
                                WHERE   Invg.Is_deleted = 0
                                        AND Cl.Credit_terms = 'COD ACH'
                              ) client_ach ON Client_ach.Clientid = Ig.Client_id

					LEFT JOIN ( SELECT     DISTINCT
										cp.Project_Id AS projectId,
										1 AS isCodAchProject
								FROM    Capspay.Pr_invoice_group invg
										INNER JOIN #tmp_ig_list igl ON Invg.Invoice_group_id = Igl.Invoice_group_id
										INNER JOIN CapsPay.Cl_Project cp ON cp.Project_Id = invg.Project_Id AND cp.Is_Deleted = 0
								WHERE   Invg.Is_deleted = 0
										AND cp.Credit_terms = 'COD ACH'
								) proj_ach ON proj_ach.projectId = ig.Project_Id

                    INNER JOIN Capspay.Ax_office ofc ON Ofc.Office_id = isnull(Ig.Invoice_office_id,
                                                              Ig.Office_id)
                    LEFT OUTER JOIN Capspay.Sys_security_user usr ON Usr.Security_user_id = Ig.Updated_by
                    LEFT OUTER JOIN Capspay.Sys_security_user ach_user ON Ach_user.Security_user_id = Ig.Ach_debit_approve_by
                    LEFT OUTER JOIN #tmp_inv_count tinvc ON Tinvc.Invoice_group_id = Ig.Invoice_group_id
                    LEFT OUTER JOIN #tmp_tc_count ttc ON Ttc.Invoice_group_id = Ig.Invoice_group_id
                    LEFT OUTER JOIN #tmp_ig_notes tin ON Tin.Invoice_group_id = Inv.Invoice_group_id
                    LEFT OUTER JOIN #tmp_ig_errors tie ON Tie.Invoice_group_id = Ig.Invoice_group_id
                    LEFT OUTER JOIN #tmp_ig_warnings tiw ON Tiw.Invoice_group_id = Ig.Invoice_group_id
                    LEFT OUTER JOIN #tmp_ig_chks chks ON Chks.Invoice_group_id = Tig.Invoice_group_id
                    LEFT OUTER JOIN #tmp_ig_net_amount na ON Na.Invoice_group_id = Tig.Invoice_group_id
                    LEFT OUTER JOIN #tmp_ig_gross igg ON Igg.Invoice_group_id = Tig.Invoice_group_id
                    LEFT OUTER JOIN #tmp_ig_billing igb ON Igb.Invoice_group_id = Tig.Invoice_group_id
                    LEFT OUTER JOIN #tmp_ig_fringes igf ON Igf.Invoice_group_id = Tig.Invoice_group_id
                    LEFT OUTER JOIN #tmp_ig_batch_invoice igbi ON Igbi.Invoice_group_id = Tig.Invoice_group_id
                    LEFT OUTER JOIN #tmp_ig_fee fee_only_batches ON Fee_only_batches.Invoice_group_id = Tig.Invoice_group_id
                    LEFT OUTER JOIN #tmp_ig_batch_type batch_type ON Batch_type.Invoice_group_id = Tig.Invoice_group_id
				LEFT OUTER JOIN #tmp_ach_ig_notes igachnotes ON Igachnotes.Invoice_group_id = Ig.Invoice_group_id
		  WHERE   Ig.Is_deleted = 0
            ORDER BY format(Ig.Pay_date, 'yyyy-MM-dd') DESC,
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
        END Try

        BEGIN Catch
            THROW;
        END Catch;
    END;
