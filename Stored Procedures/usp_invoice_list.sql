DROP PROCEDURE [CapsPay].[usp_invoice_list]

GO

CREATE PROCEDURE [CapsPay].[usp_invoice_list] (@p_Eor_Id           TINYINT,
                                               @p_Invoice_Group_Id BIGINT,
                                               @p_Invoice_Num      BIGINT,
                                               @p_batch_id         BIGINT,
                                               @p_Office_id        TINYINT,
                                               @p_Client_id        INT,
                                               @p_Project_id       INT,
                                               @p_batch_type       VARCHAR(15),
                                               @p_Ig_Status        VARCHAR(15),
                                               @p_show_active      BIT,
                                               @p_User_id          INT,
                                               @p_Pay_Date_From    DATE,
                                               @p_Pay_Date_To      DATE,
                                               @p_PageOffset       SMALLINT,
                                               @p_PageLimit        SMALLINT)
AS
    SET NOCOUNT ON
    SET TRANSACTION isolation level READ uncommitted

  BEGIN
      /*Usage: Invoicing Screen in the Main App*/
      BEGIN TRY
          -----------Create Temp tables 
          IF OBJECT_ID('tempdb..#tmp_Ig_List') IS NOT NULL
            DROP TABLE #tmp_ig_list

          IF OBJECT_ID('tempdb..#tmp_Inv_Count') IS NOT NULL
            DROP TABLE #tmp_inv_count

          IF OBJECT_ID('tempdb..#tmp_tc_Count') IS NOT NULL
            DROP TABLE #tmp_tc_count

          IF OBJECT_ID('tempdb..#tmp_ig_Notes') IS NOT NULL
            DROP TABLE #tmp_ig_notes

          IF OBJECT_ID('tempdb..#tmp_ig_errors') IS NOT NULL
            DROP TABLE #tmp_ig_errors

          IF OBJECT_ID('tempdb..#tmp_ig_warnings') IS NOT NULL
            DROP TABLE #tmp_ig_warnings

          IF OBJECT_ID('tempdb..#tmp_ig_chks') IS NOT NULL
            DROP TABLE #tmp_ig_chks

          IF OBJECT_ID('tempdb..#tmp_ig_Net_Amount') IS NOT NULL
            DROP TABLE #tmp_ig_net_amount

          IF OBJECT_ID('tempdb..#tmp_ig_gross') IS NOT NULL
            DROP TABLE #tmp_ig_gross

          IF OBJECT_ID('tempdb..#tmp_ig_billing') IS NOT NULL
            DROP TABLE #tmp_ig_billing

          IF OBJECT_ID('tempdb..#tmp_ig_fringes') IS NOT NULL
            DROP TABLE #tmp_ig_fringes

		IF OBJECT_ID('tempdb..#tmp_ig_batch_invoice') IS NOT NULL
            DROP TABLE #tmp_ig_batch_invoice

          ----------------------------------
          --Filtered Invoice Groups Ids list
          CREATE TABLE #tmp_ig_list
            (
               invoice_group_id BIGINT
            )

          IF(@p_PageOffset IS NULL
             AND @p_PageLimit IS NULL)
            BEGIN
                INSERT INTO #tmp_ig_list
                SELECT     DISTINCT
                           ig.invoice_group_id
                FROM       capspay.pr_invoice_group ig
                INNER JOIN capspay.pr_invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                                     AND inv.is_deleted = 0
                INNER JOIN capspay.pa_batch pb ON pb.invoice_id = inv.invoice_id
                                                  AND pb.is_deleted = 0
                INNER JOIN capspay.cl_project proj ON proj.project_id = pb.project_id
                                                      AND proj.is_deleted = 0
                INNER JOIN capspay.cl_client cl ON cl.client_id = proj.client_id
                                                   AND cl.is_deleted = 0
                WHERE      ig.is_deleted = 0
                           AND cl.eor_id = @p_Eor_Id
                           AND ig.is_finalized = 1
                           AND (@p_batch_id IS NULL
                                 OR pb.batch_id = @p_batch_id)
                           AND (@p_Invoice_Num IS NULL
                                 OR inv.invoice_num = @p_Invoice_Num)
                           AND (@p_Invoice_Group_Id IS NULL
                                 OR ig.invoice_group_id = @p_Invoice_Group_Id)
                           AND (@p_Client_id IS NULL
                                 OR cl.client_id = @p_Client_id)
                           AND (@p_Project_id IS NULL
                                 OR proj.project_id = @p_Project_id)
                           AND ig.is_sent_to_accounting <> @p_show_active
                           AND (@p_Office_id IS NULL
                                 OR isnull(ig.invoice_office_id, ig.office_id) = @p_Office_id)
                           AND (@p_User_id IS NULL
                                 OR ig.updated_by = @p_User_id)
                           AND (@p_Pay_Date_From IS NULL
                                 OR ig.pay_date BETWEEN @p_Pay_Date_From AND @p_Pay_Date_To)
                           AND (@p_Ig_Status IS NULL
                                 OR (@p_show_active = 1 AND ig.Is_Sent_To_Accounting=0
                                 AND iif(ig.is_checks_printed = 1,IIF(ig.is_on_hold = 1, ig.[status] + '-cp(H)', ig.[status] + '-cp'), ig.[status]) = @p_Ig_Status))
                           AND (@p_batch_type IS NULL
                                 OR pb.batch_type = @p_batch_type)

                SELECT COUNT(*) AS total_rows
                FROM   #tmp_ig_list
            END
          ELSE
            BEGIN
                INSERT INTO #tmp_ig_list
                SELECT     DISTINCT
                           ig.invoice_group_id
                FROM       capspay.pr_invoice_group ig
                INNER JOIN capspay.pr_invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                                     AND inv.is_deleted = 0
                INNER JOIN capspay.pa_batch pb ON pb.invoice_id = inv.invoice_id
                                                  AND pb.is_deleted = 0
                INNER JOIN capspay.cl_project proj ON proj.project_id = pb.project_id
                                                      AND proj.is_deleted = 0
                INNER JOIN capspay.cl_client cl ON cl.client_id = proj.client_id
                                                   AND cl.is_deleted = 0
                WHERE      ig.is_deleted = 0
                           AND cl.eor_id = @p_Eor_Id
                           AND ig.is_finalized = 1
                           AND (@p_batch_id IS NULL
                                 OR pb.batch_id = @p_batch_id)
                           AND (@p_Invoice_Num IS NULL
                                 OR inv.invoice_num = @p_Invoice_Num)
                           AND (@p_Invoice_Group_Id IS NULL
                                 OR ig.invoice_group_id = @p_Invoice_Group_Id)
                           AND (@p_Client_id IS NULL
                                 OR cl.client_id = @p_Client_id)
                           AND (@p_Project_id IS NULL
                                 OR proj.project_id = @p_Project_id)
                           AND ig.is_sent_to_accounting <> @p_show_active
                           AND (@p_Office_id IS NULL
                                 OR isnull(ig.invoice_office_id, ig.office_id) = @p_Office_id)
                           AND (@p_User_id IS NULL
                                 OR ig.updated_by = @p_User_id)
                           AND (@p_Pay_Date_From IS NULL
                                 OR ig.pay_date BETWEEN @p_Pay_Date_From AND @p_Pay_Date_To)
                           AND (@p_Ig_Status IS NULL
                                 OR (@p_show_active = 1 AND ig.Is_Sent_To_Accounting=0
                                 AND iif(ig.is_checks_printed = 1,IIF(ig.is_on_hold = 1, ig.[status] + '-cp(H)', ig.[status] + '-cp'), ig.[status]) = @p_Ig_Status))
                           AND (@p_batch_type IS NULL
                                 OR pb.batch_type = @p_batch_type)
                ORDER BY ig.Invoice_Group_Id DESC OFFSET @p_PageOffset ROWS FETCH NEXT @p_PageLimit ROWS ONLY

                CREATE INDEX ix_tmp_ig_list
                  ON #tmp_ig_list(invoice_group_id)

                --Number of Invoices By Invoice Group
                SELECT     inv.invoice_group_id,
                           COUNT(inv.invoice_id) AS Num_Of_Invoices
                INTO       #tmp_inv_count
                FROM       capspay.pr_invoice inv
                INNER JOIN #tmp_ig_list tig ON tig.invoice_group_id = inv.invoice_group_id
                WHERE      inv.is_deleted = 0
                GROUP      BY
                  inv.invoice_group_id

                CREATE INDEX ix_tmp_inv_count
                  ON #tmp_inv_count(invoice_group_id)
                  INCLUDE (Num_Of_Invoices)

                --Number of Timecards By Invoice Group
                SELECT     inv.invoice_group_id,
                           COUNT(tch.timecard_header_id) AS Num_Of_Tc
                INTO       #tmp_tc_count
                FROM       capspay.pr_invoice inv
                INNER JOIN #tmp_ig_list tig ON tig.invoice_group_id = inv.invoice_group_id
                INNER JOIN capspay.pa_batch pb ON pb.invoice_id = inv.invoice_id
                                                  AND pb.is_deleted = 0
                INNER JOIN capspay.tc_timecard_header tch ON tch.batch_id = pb.batch_id
                                                             AND tch.is_deleted = 0
                WHERE      inv.is_deleted = 0
                GROUP      BY
                  inv.invoice_group_id

                CREATE INDEX ix_tmp_tc_count
                  ON #tmp_tc_count(invoice_group_id)
                  INCLUDE(Num_Of_Tc)

                --Invoice Group Notes
                SELECT     tig.invoice_group_id,
                           COUNT(tx.text_id) AS Num_Of_notes
                INTO       #tmp_ig_notes
                FROM       #tmp_ig_list tig
                INNER JOIN capspay.su_text tx ON tig.invoice_group_id = tx.parent_key
                                                 AND tx.parent_table = 'INVG'
                                                 AND tx.is_deleted = 0
                GROUP      BY
                  tig.invoice_group_id

                CREATE INDEX ix_tmp_ig_notes
                  ON #tmp_ig_notes(invoice_group_id)
                  INCLUDE(Num_Of_notes)

                --Invoice Group Errors
                SELECT     tig.invoice_group_id,
                           COUNT(inv_msg.invoice_messages_id) AS Num_Of_errors
                INTO       #tmp_ig_errors
                FROM       #tmp_ig_list tig
                INNER JOIN capspay.pr_invoice_messages inv_msg ON tig.invoice_group_id = inv_msg.invoice_group_id
                                                                  AND inv_msg.is_deleted = 0
                                                                  AND inv_msg.message_type = 'E'
                GROUP      BY
                  tig.invoice_group_id

                CREATE INDEX ix_tmp_ig_errors
                  ON #tmp_ig_errors(invoice_group_id)

                --Invoice Group Warnings
                SELECT     tig.invoice_group_id,
                           COUNT(inv_msg.invoice_messages_id) AS Num_Of_warnings
                INTO       #tmp_ig_warnings
                FROM       #tmp_ig_list tig
                INNER JOIN capspay.pr_invoice_messages inv_msg ON tig.invoice_group_id = inv_msg.invoice_group_id
                                                                  AND inv_msg.is_deleted = 0
                                                                  AND inv_msg.message_type = 'W'
                GROUP      BY
                  tig.invoice_group_id

                CREATE INDEX ix_tmp_ig_warnings
                  ON #tmp_ig_warnings(invoice_group_id)
                  INCLUDE(Num_Of_warnings)

                --Invoice Groups Check Info
                SELECT     tig.invoice_group_id,
                           bnk.bank_no,
                           chkaud.from_check_num,
                           chkaud.to_check_num
                INTO       #tmp_ig_chks
                FROM       #tmp_ig_list tig
                INNER JOIN capspay.aa_bank_check_num_audit chkaud ON chkaud.invoice_group_id = tig.invoice_group_id
                                                                     AND chkaud.is_deleted = 0
                INNER JOIN capspay.aa_bank bnk ON bnk.bank_id = chkaud.bank_id
                                                  AND bnk.is_deleted = 0

                CREATE INDEX ix_tmp_ig_chks
                  ON #tmp_ig_chks(invoice_group_id)

                --Net Amount By Invoice Group
                SELECT          tig.invoice_group_id,
                                COALESCE(COUNT(*)
                                         + SUM(COALESCE(pp.is_sep_expense, 0)), 0) AS chks_count,
                                format(SUM(ps.net_amount), 'N') AS net_amount
                INTO            #tmp_ig_net_amount
                FROM            #tmp_ig_list tig
                INNER JOIN      capspay.ps_pay_sheet ps ON ps.invoice_group_id = tig.invoice_group_id
                                                           AND ps.is_deleted = 0
                LEFT OUTER JOIN capspay.ps_payment pp ON pp.pay_sheet_id = ps.pay_sheet_id
                                                         AND pp.is_deleted = 0
                                                         AND pp.is_sep_expense = 1
                                                         AND pp.amount >= 0
                                                         AND pp.payment_status != 'V'
                WHERE           ps.net_amount >= 0
                GROUP           BY
                  tig.invoice_group_id

                CREATE INDEX ix_tmp_ig_net_amount
                  ON #tmp_ig_net_amount(invoice_group_id)
                  INCLUDE(chks_count, net_amount)

			 SELECT invoice_group_id, SUM(ISNULL(pay_amount,0)) AS pay_amount
			 INTO       #tmp_ig_gross
			 FROM (
                --Gross Amount By Invoice Group
                SELECT     tig.invoice_group_id,
                           tcg.g_gross AS pay_amount
                FROM       #tmp_ig_list tig
                INNER JOIN capspay.pr_invoice inv ON inv.invoice_group_id = tig.invoice_group_id
                                                     AND inv.is_deleted = 0
                INNER JOIN capspay.pa_batch pb ON pb.invoice_id = inv.invoice_id
                                                  AND pb.is_deleted = 0
                INNER JOIN capspay.tc_timecard_header tch ON tch.batch_id = pb.batch_id
                                                             AND tch.is_deleted = 0
                INNER JOIN capspay.tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                            AND tcg.is_deleted = 0
                UNION ALL
			 --Expenses
                SELECT     tig.invoice_group_id,
                           tce.Expense_Amount AS expense_pay_amount
                FROM       #tmp_ig_list tig
                INNER JOIN capspay.pr_invoice inv ON inv.invoice_group_id = tig.invoice_group_id
                                                     AND inv.is_deleted = 0
                INNER JOIN capspay.pa_batch pb ON pb.invoice_id = inv.invoice_id
                                                  AND pb.is_deleted = 0
                INNER JOIN capspay.tc_timecard_header tch ON tch.batch_id = pb.batch_id
                                                             AND tch.is_deleted = 0 AND tch.Timecard_Type_Id!=5
                INNER JOIN capspay.Tc_Expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                                            AND tce.is_deleted = 0
			 UNION ALL
			 --Other Pay
                SELECT     tig.invoice_group_id,
                           tco.Other_Pay_Total_Gross AS other_pay_amount
                FROM       #tmp_ig_list tig
                INNER JOIN capspay.pr_invoice inv ON inv.invoice_group_id = tig.invoice_group_id
                                                     AND inv.is_deleted = 0
                INNER JOIN capspay.pa_batch pb ON pb.invoice_id = inv.invoice_id
                                                  AND pb.is_deleted = 0
                INNER JOIN capspay.tc_timecard_header tch ON tch.batch_id = pb.batch_id
                                                             AND tch.is_deleted = 0 AND tch.Timecard_Type_Id!=5
                INNER JOIN capspay.Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
                                                            AND tco.is_deleted = 0) AS a
			 GROUP BY invoice_group_id

                CREATE INDEX ix_tmp_ig_gross
                  ON #tmp_ig_gross(invoice_group_id)
                  INCLUDE(pay_amount)

                --Bill Amount By Invoice Group
                SELECT     tig.invoice_group_id,
                           SUM(tcb.amount) AS bill_amount
                INTO       #tmp_ig_billing
                FROM       #tmp_ig_list tig
                INNER JOIN capspay.pr_invoice inv ON inv.invoice_group_id = tig.invoice_group_id
                                                     AND inv.is_deleted = 0
                INNER JOIN capspay.pa_batch pb ON pb.invoice_id = inv.invoice_id
                                                  AND pb.is_deleted = 0
                INNER JOIN capspay.tc_timecard_header tch ON tch.batch_id = pb.batch_id
                                                             AND tch.is_deleted = 0
                INNER JOIN capspay.vw_timecard_billing tcb ON tcb.timecard_header_id = tch.timecard_header_id
                                                              AND tcb.is_deleted = 0
                GROUP      BY
                  tig.invoice_group_id

                CREATE INDEX ix_tmp_ig_billing
                  ON #tmp_ig_billing(invoice_group_id)

                --Fringe Amount By Invoice Group
                SELECT     tig.invoice_group_id,
                           SUM(tcf.fringe_amount) AS fringe_amount
                INTO       #tmp_ig_fringes
                FROM       #tmp_ig_list tig
                INNER JOIN capspay.pr_invoice inv ON inv.invoice_group_id = tig.invoice_group_id
                                                     AND inv.is_deleted = 0
                INNER JOIN capspay.pa_batch pb ON pb.invoice_id = inv.invoice_id
                                                  AND pb.is_deleted = 0
                INNER JOIN capspay.tc_timecard_header tch ON tch.batch_id = pb.batch_id
                                                             AND tch.is_deleted = 0
                INNER JOIN capspay.tc_fringe tcf ON tcf.timecard_header_id = tch.timecard_header_id
                                                    AND tcf.is_deleted = 0
                INNER JOIN capspay.fr_fringe_line frl ON frl.fr_fringe_line_id = tcf.fr_fringe_line_id
                                                         AND frl.is_deleted = 0
                                                         AND frl.is_bill_to_client = 1
                GROUP      BY
                  tig.invoice_group_id

                CREATE INDEX ix_tmp_ig_fringes
                  ON #tmp_ig_fringes(invoice_group_id)
                  INCLUDE(fringe_amount)


			   --Fee Only Batches
			 SELECT     tig.invoice_group_id,
					   SUM(pb_billing.amount) AS bill_amount
			 INTO #tmp_ig_fee
			 FROM       #tmp_ig_list tig
                INNER JOIN capspay.pr_invoice inv ON inv.invoice_group_id = tig.invoice_group_id
                                                     AND inv.is_deleted = 0
                INNER JOIN capspay.pa_batch pb ON pb.invoice_id = inv.invoice_id
                                                  AND pb.is_deleted = 0
			 INNER JOIN CapsPay.Pa_Batch_Billing pb_billing ON pb_billing.Batch_Id = pb.Batch_Id AND pb_billing.Is_Deleted = 0
			 GROUP      BY
				tig.invoice_group_id

                CREATE INDEX ix_tmp_ig_fringes
                  ON #tmp_ig_fee(invoice_group_id)
                  INCLUDE(bill_amount)

                --Batch and invoice List By Invoice Group
                SELECT tig.invoice_group_id,
                       STUFF((SELECT DISTINCT
                                     concat(',', iif(pb.batch_type = 'Adjustment', concat(CONVERT(VARCHAR, pb.batch_id), '*'),CONVERT(VARCHAR, pb.batch_id)))
                              FROM   CapsPay.pa_batch pb
                              JOIN   CapsPay.pr_invoice inv ON inv.invoice_id = pb.invoice_id
                                                               AND inv.is_deleted = 0
                              WHERE  inv.invoice_group_id = tig.invoice_group_id
                                     AND pb.is_deleted = 0
                              FOR XML PATH('')), 1, 1, '') AS batchList,
                       STUFF((SELECT DISTINCT
                                     concat(',', inv.invoice_num)
                              FROM   CapsPay.pr_invoice inv
                              WHERE  inv.invoice_group_id = tig.invoice_group_id
                                     AND inv.is_deleted = 0
                              FOR XML PATH('')), 1, 1, '') AS invoiceList,
                       STUFF((SELECT     DISTINCT
                                         concat(',', cl.client_id)
                              FROM       CapsPay.cl_client cl
                              INNER JOIN CapsPay.cl_project proj ON proj.client_id = cl.client_id
                                                                    AND proj.is_deleted = 0
                              INNER JOIN CapsPay.pa_batch pb ON pb.project_id = proj.project_id
                                                                AND pb.is_deleted = 0
                              INNER JOIN CapsPay.pr_invoice inv ON inv.invoice_id = pb.invoice_id
                                                                   AND inv.is_deleted = 0
                              WHERE      inv.invoice_group_id = tig.invoice_group_id
                                         AND inv.is_deleted = 0
                              FOR XML PATH('')), 1, 1, '') AS clientId,
                       STUFF((SELECT     DISTINCT
                                         concat(cl.client_name, ',')
                              FROM       CapsPay.cl_client cl
                              INNER JOIN CapsPay.cl_project proj ON proj.client_id = cl.client_id
                                                                    AND proj.is_deleted = 0
                              INNER JOIN CapsPay.pa_batch pb ON pb.project_id = proj.project_id
                                                                AND pb.is_deleted = 0
                              INNER JOIN CapsPay.pr_invoice inv ON inv.invoice_id = pb.invoice_id
                                                                   AND inv.is_deleted = 0
                              WHERE      inv.invoice_group_id = tig.invoice_group_id
                                         AND inv.is_deleted = 0
                              FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 0, '') AS clientName,
                       STUFF((SELECT     DISTINCT
                                         concat(',', proj.project_id)
                              FROM       CapsPay.cl_project proj
                              INNER JOIN CapsPay.pa_batch pb ON pb.project_id = proj.project_id
                                                                AND pb.is_deleted = 0
                              INNER JOIN CapsPay.pr_invoice inv ON inv.invoice_id = pb.invoice_id
                                                                   AND inv.is_deleted = 0
                              WHERE      inv.invoice_group_id = tig.invoice_group_id
                                         AND inv.is_deleted = 0
                              FOR XML PATH('')), 1, 1, '') AS project_id,
                       STUFF((SELECT     DISTINCT
                                         concat(proj.proj_name, ',')
                              FROM       CapsPay.cl_project proj
                              INNER JOIN CapsPay.pa_batch pb ON pb.project_id = proj.project_id
                                                                AND pb.is_deleted = 0
                              INNER JOIN CapsPay.pr_invoice inv ON inv.invoice_id = pb.invoice_id
                                                                   AND inv.is_deleted = 0
                              WHERE      inv.invoice_group_id = tig.invoice_group_id
                                         AND inv.is_deleted = 0
                              FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 0, '') AS projectName
                INTO   #tmp_ig_batch_invoice
                FROM   #tmp_ig_list tig
                GROUP  BY
                  tig.invoice_group_id

                CREATE INDEX ix_tmp_ig_batch_invoice
                  ON #tmp_ig_batch_invoice(invoice_group_id)
                  INCLUDE(batchList, invoiceList, clientId, clientName, project_id, projectName)

                --Result
                SELECT          DISTINCT
                                ofc.office_id AS officeId,
                                ofc.office_abrev AS officeName,
                                LEFT(igbi.clientname,LEN(igbi.clientName)-1) AS clientName,
                                igbi.clientid AS clientId,
                                LEFT(igbi.projectname,LEN(igbi.projectName)-1) AS projectName,
                                ig.invoice_group_id AS invoiceGroupId,
                                igbi.invoicelist AS invoiceList,
                                igbi.batchlist AS batchList,
                                iif(ig.is_sent_to_accounting = 1, 'Sent to GL', iif(ig.is_checks_printed = 1, iif(ig.is_on_hold = 1, ig.status + '-cp(H)', ig.status + '-cp'), ig.status)) AS
                                invoiceGroupStatus,
                                format(ig.due_date, 'yyyy-MM-dd') AS dueDate,
                                format(ig.pay_date, 'yyyy-MM-dd') AS payDate,
                                isnull(tinvc.num_of_invoices, 0) AS numberOfInvoices,
                                isnull(ttc.num_of_tc, 0) AS numberOfTimecards,
                                isnull(tin.num_of_notes, 0) AS notes,
                                ig.update_count AS updateCount,
                                CASE
                                  WHEN pb.batch_type = 'Adjustment'
                                        OR pb.batch_type = 'Reissue-Checks' THEN
                                    1
                                  ELSE
                                    0
                                END AS isAdjustment,
                                usr.user_id AS userId,
                                tie.num_of_errors AS errors,
                                tiw.num_of_warnings AS warnings,
                                ig.is_check_reissue AS isCheckReIssue,
                                CL.has_outstanding_balance AS hasOutstandingBalance,
                                igbi.project_id AS projectId,
                                ig.is_check_numbers_assigned AS isCheckNumbersAssigned,
                                ig.is_checks_printed AS isChecksPrinted,
                                ig.is_sent_to_accounting AS isSentToAccounting,
                                ig.is_on_hold AS isOnHold,
                                isnull(chks.bank_no, '') AS bankNumber,
                                isnull(chks.from_check_num, '') AS fromCheckNumber,
                                isnull(chks.to_check_num, '') AS toCheckNumber,
                                isnull(na.chks_count, 0) AS checksCount,
                                isnull(na.net_amount, '0.00') AS netAmount,
                                isnull(proj.report_group_id, 0) AS reportGroupId,
                                format(ROUND(isnull(igb.bill_amount, 0)
                                             + isnull(igf.fringe_amount, 0)
                                             + isnull(igg.pay_amount, 0)+ISNULL(fee_only_batches.bill_amount,0), 2), 'N') AS invoiceTotal,
                                ig.is_executive_pay AS isExecutivePay
                FROM            #tmp_ig_list tig
                INNER JOIN      capspay.pr_invoice_group ig ON tig.invoice_group_id = ig.invoice_group_id
                                                               AND ig.is_deleted = 0
                INNER JOIN      capspay.pr_invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                                          AND inv.is_deleted = 0
                INNER JOIN      capspay.pa_batch pb ON pb.invoice_id = inv.invoice_id
                                                       AND pb.is_deleted = 0
                INNER JOIN      capspay.cl_project proj ON proj.project_id = pb.project_id
                                                           AND proj.is_deleted = 0
                INNER JOIN      capspay.cl_client cl ON cl.client_id = proj.client_id
                                                        AND cl.is_deleted = 0
                INNER JOIN      capspay.ax_office ofc ON ofc.office_id = isnull(ig.invoice_office_id, ig.office_id)
                LEFT OUTER JOIN capspay.sys_security_user usr ON usr.security_user_id = ig.updated_by
                LEFT OUTER JOIN #tmp_inv_count tinvc ON tinvc.invoice_group_id = ig.invoice_group_id
                LEFT OUTER JOIN #tmp_tc_count ttc ON ttc.invoice_group_id = ig.invoice_group_id
                LEFT OUTER JOIN #tmp_ig_notes tin ON tin.invoice_group_id = inv.invoice_group_id
                LEFT OUTER JOIN #tmp_ig_errors tie ON tie.invoice_group_id = ig.invoice_group_id
                LEFT OUTER JOIN #tmp_ig_warnings tiw ON tiw.invoice_group_id = ig.invoice_group_id
                LEFT OUTER JOIN #tmp_ig_chks chks ON chks.invoice_group_id = tig.invoice_group_id
                LEFT OUTER JOIN #tmp_ig_net_amount na ON na.invoice_group_id = tig.invoice_group_id
                LEFT OUTER JOIN #tmp_ig_gross igg ON igg.invoice_group_id = tig.invoice_group_id
                LEFT OUTER JOIN #tmp_ig_billing igb ON igb.invoice_group_id = tig.invoice_group_id
                LEFT OUTER JOIN #tmp_ig_fringes igf ON igf.invoice_group_id = tig.invoice_group_id
                LEFT OUTER JOIN #tmp_ig_batch_invoice igbi ON igbi.invoice_group_id = tig.invoice_group_id
			 LEFT OUTER JOIN #tmp_ig_fee fee_only_batches ON fee_only_batches.invoice_group_id = tig.invoice_group_id
                WHERE           ig.is_deleted = 0
                ORDER           BY
                  ig.invoice_group_id,
                  clientname,
                  projectname,
                  batchlist DESC
            END

          --Drop Temp tables
          IF OBJECT_ID('tempdb..#tmp_Ig_List') IS NOT NULL
            DROP TABLE #tmp_ig_list

          IF OBJECT_ID('tempdb..#tmp_Inv_Count') IS NOT NULL
            DROP TABLE #tmp_inv_count

          IF OBJECT_ID('tempdb..#tmp_tc_Count') IS NOT NULL
            DROP TABLE #tmp_tc_count

          IF OBJECT_ID('tempdb..#tmp_ig_Notes') IS NOT NULL
            DROP TABLE #tmp_ig_notes

          IF OBJECT_ID('tempdb..#tmp_ig_errors') IS NOT NULL
            DROP TABLE #tmp_ig_errors

          IF OBJECT_ID('tempdb..#tmp_ig_warnings') IS NOT NULL
            DROP TABLE #tmp_ig_warnings

          IF OBJECT_ID('tempdb..#tmp_ig_chks') IS NOT NULL
            DROP TABLE #tmp_ig_chks

          IF OBJECT_ID('tempdb..#tmp_ig_Net_Amount') IS NOT NULL
            DROP TABLE #tmp_ig_net_amount

          IF OBJECT_ID('tempdb..#tmp_ig_gross') IS NOT NULL
            DROP TABLE #tmp_ig_gross

          IF OBJECT_ID('tempdb..#tmp_ig_billing') IS NOT NULL
            DROP TABLE #tmp_ig_billing

          IF OBJECT_ID('tempdb..#tmp_ig_fringes') IS NOT NULL
            DROP TABLE #tmp_ig_fringes

          IF OBJECT_ID('tempdb..#tmp_ig_batch_invoice') IS NOT NULL
            DROP TABLE #tmp_ig_batch_invoice
      ---------------------------------------------------
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END

GO 
