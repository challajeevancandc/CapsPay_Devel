SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_preinvoice_list] (@p_Eor_Id           TINYINT,
                                                  @p_Invoice_Group_Id BIGINT,
                                                  @p_Invoice_Num      BIGINT,
                                                  @p_batch_id         BIGINT,
                                                  @p_Office_id        TINYINT,
                                                  @p_Client_id        INT,
                                                  @p_Project_id       INT,
                                                  @p_batch_type		VARCHAR(15),
                                                  @p_Ig_Status        VARCHAR(15),
                                                  @p_User_id          INT,
                                                  @p_Pay_Date_From    VARCHAR(20),
                                                  @p_Pay_Date_To      VARCHAR(20),
                                                  @p_PageOffset       SMALLINT,
                                                  @p_PageLimit        SMALLINT)
AS
    SET nocount ON;
    SET TRANSACTION isolation level READ uncommitted;

  BEGIN
      /*Usage: Pre-Invoice/Audit Screen in the Main App*/
      BEGIN TRY
          --Create Temp tables 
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

          IF OBJECT_ID('tempdb..#tmp_ig_batch_invoice') IS NOT NULL
            DROP TABLE #tmp_ig_batch_invoice

          --------------------------------------------------
          --Filtered Invoice Groups Ids list
          CREATE TABLE #tmp_ig_list
            (
               invoice_group_id BIGINT
            )

          IF(@p_PageOffset IS NULL
             AND @p_PageLimit IS NULL) --For Pagination total rows count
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
                           AND ig.is_finalized = 0
                           AND pb.batch_status IN ('Invoiced', 'Pre-Invoiced')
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
                           AND ig.is_sent_to_accounting = 0
                           AND (@p_Office_id IS NULL
                                 OR isnull(ig.invoice_office_id, ig.office_id) = @p_Office_id)
                           AND (@p_User_id IS NULL
                                 OR ig.updated_by = @p_User_id)
                           AND (@p_Pay_Date_From IS NULL
                                 OR ig.pay_date BETWEEN @p_Pay_Date_From AND @p_Pay_Date_To)
                           AND (@p_Ig_Status IS NULL
                                 OR ig.[Status] =
                                    @p_Ig_Status)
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
                           AND ig.is_finalized = 0
                           AND pb.batch_status IN ('Invoiced', 'Pre-Invoiced')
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
                           AND ig.is_sent_to_accounting = 0
                           AND (@p_Office_id IS NULL
                                 OR isnull(ig.invoice_office_id, ig.office_id) = @p_Office_id)
                           AND (@p_User_id IS NULL
                                 OR ig.updated_by = @p_User_id)
                           AND (@p_Pay_Date_From IS NULL
                                 OR ig.pay_date BETWEEN @p_Pay_Date_From AND @p_Pay_Date_To)
                           AND (@p_Ig_Status IS NULL
                                 OR ig.[Status] =
                                    @p_Ig_Status)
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

                CREATE INDEX ix_tmp_Inv_Count
                  ON #tmp_Inv_Count(invoice_group_id) INCLUDE(Num_Of_Invoices)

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

                CREATE INDEX ix_tmp_tc_Count
                  ON #tmp_tc_Count(invoice_group_id) INCLUDE(Num_Of_Tc)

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

                CREATE INDEX ix_tmp_ig_Notes
                  ON #tmp_ig_Notes(invoice_group_id) INCLUDE(Num_Of_notes)

                --Invoice Group Errors
                SELECT     tig.invoice_group_id,
                           COUNT(inv_msg.invoice_messages_id) AS Num_Of_errors
                INTO       #tmp_ig_errors
                FROM       #tmp_ig_list tig
                INNER JOIN capspay.pr_invoice_messages inv_msg ON tig.invoice_group_id = inv_msg.invoice_group_id
                                                                  AND inv_msg.is_deleted = 0
                                                                  AND inv_msg.severity = 'E'
                GROUP      BY
                  tig.invoice_group_id

                CREATE INDEX ix_tmp_ig_errors
                  ON #tmp_ig_errors(invoice_group_id) INCLUDE(Num_Of_errors)

                --Invoice Group Warnings
                SELECT     tig.invoice_group_id,
                           COUNT(inv_msg.invoice_messages_id) AS Num_Of_warnings
                INTO       #tmp_ig_warnings
                FROM       #tmp_ig_list tig
                INNER JOIN capspay.pr_invoice_messages inv_msg ON tig.invoice_group_id = inv_msg.invoice_group_id
                                                                  AND inv_msg.is_deleted = 0
                                                                  AND inv_msg.severity = 'W'
                GROUP      BY
                  tig.invoice_group_id

                CREATE INDEX ix_tmp_ig_warnings
                  ON #tmp_ig_warnings(invoice_group_id) INCLUDE(Num_Of_warnings)

                --Batch and invoice List By Invoice Group
                SELECT tig.invoice_group_id,
                       STUFF((SELECT DISTINCT
                                     concat(',', pb.batch_id)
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
                              FOR XML PATH('')), 1, 1, '') AS clientIds,
                       STUFF((SELECT     DISTINCT
                                         concat(proj.Project_Id, ',')
                              FROM       CapsPay.cl_project proj
                              INNER JOIN CapsPay.pa_batch pb ON pb.project_id = proj.project_id
                                                                AND pb.is_deleted = 0
                              INNER JOIN CapsPay.pr_invoice inv ON inv.invoice_id = pb.invoice_id
                                                                   AND inv.is_deleted = 0
                              WHERE      inv.invoice_group_id = tig.invoice_group_id
                                         AND inv.is_deleted = 0
                              FOR XML PATH('')), 1, 1, '') AS projectIds,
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

                --Result
                SELECT          ofc.office_id AS officeId,
                                ofc.office_abrev AS officeName,
                                LEFT(igbi.clientName,LEN(igbi.clientName)-1) AS clientName,
                                ig.client_id AS clientId,
						  igbi.clientIds AS clientIds,
                                LEFT(igbi.projectName,LEN(igbi.projectName)-1) AS projectName,
						  ig.project_id AS projectId,
						  igbi.projectIds AS projectIds,
                                ig.invoice_group_id AS invoiceGroupId,
                                igbi.invoiceList AS invoiceList,
                                CASE
                                  WHEN pb.batch_type = 'Adjustment' THEN
                                    concat(CONVERT(VARCHAR, pb.batch_id), '*')
                                  ELSE
                                    igbi.batchList
                                END AS batchList,
                                ig.status AS invoiceGroupStatus,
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
                                usr.[user_id] AS userId,
                                tie.num_of_errors AS errors,
                                tiw.num_of_warnings AS warnings,
                                ig.is_check_reissue AS isCheckReIssue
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
			 LEFT OUTER JOIN #tmp_ig_batch_invoice igbi ON igbi.invoice_group_id = tig.invoice_group_id
                WHERE           ig.is_deleted = 0
                ORDER           BY
                  ig.invoice_group_id,
                  cl.client_name,
                  proj.proj_name,
                  pb.batch_id DESC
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

          IF OBJECT_ID('tempdb..#tmp_ig_batch_invoice') IS NOT NULL
            DROP TABLE #tmp_ig_batch_invoice
      --------------------------------------------------
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END

GO
