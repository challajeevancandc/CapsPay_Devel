SET ANSI_NULLS ON

GO

SET QUOTED_IDENTIFIER ON

GO

CREATE PROCEDURE [CapsPay].[usp_preinvoice_list] (@P_Eor_Id           TINYINT,
                                                  @P_Invoice_Group_Id BIGINT,
                                                  @P_Invoice_Num      BIGINT,
                                                  @P_Batch_Id         BIGINT,
                                                  @P_Office_Id        TINYINT,
                                                  @P_Client_Id        INT,
                                                  @P_Project_Id       INT,
                                                  @P_Batch_Type       VARCHAR(15),
                                                  @P_Ig_Status        VARCHAR(15),
                                                  @P_User_Id          INT,
                                                  @P_Pay_Date_From    DATE,
                                                  @P_Pay_Date_To      DATE,
                                                  @P_Pageoffset       INT,
                                                  @P_Pagelimit        INT)
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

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
          DECLARE @V_Total_Ig_Count INT;

          --Total Ig count for Pagination
          SELECT     @V_Total_Ig_Count = COUNT(DISTINCT Ig.invoice_group_id)
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Pr_Invoice inv ON Inv.invoice_group_id = Ig.invoice_group_id
                                               AND Inv.is_deleted = 0
          INNER JOIN Capspay.Pa_Batch pb ON Pb.invoice_id = Inv.invoice_id
                                            AND Pb.is_deleted = 0
          INNER JOIN Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id
                                                AND Proj.is_deleted = 0
          INNER JOIN Capspay.Cl_Client cl ON Cl.client_id = Proj.client_id
                                             AND Cl.is_deleted = 0
          WHERE      Ig.is_deleted = 0
                     AND Cl.eor_id = @P_Eor_Id
                     AND Ig.is_finalized = 0
                     AND Pb.batch_status IN ('Invoiced', 'Pre-Invoiced')
                     AND (@P_Batch_Id IS NULL
                           OR Pb.batch_id = @P_Batch_Id)
                     AND (@P_Invoice_Num IS NULL
                           OR Inv.invoice_num = @P_Invoice_Num)
                     AND (@P_Invoice_Group_Id IS NULL
                           OR Ig.invoice_group_id = @P_Invoice_Group_Id)
                     AND (ISNULL(@P_Client_Id,0) =0
                           OR Cl.client_id = @P_Client_Id)
                     AND (ISNULL(@P_Project_Id,0) =0
                           OR Proj.project_id = @P_Project_Id)
                     AND Ig.is_sent_to_accounting = 0
                     AND (@P_Office_Id IS NULL
                           OR ISNULL(Ig.invoice_office_id, Ig.office_id) = @P_Office_Id)
                     AND (ISNULL(@P_User_Id,0) =0
                           OR Ig.updated_by = @P_User_Id)
                     AND (@P_Pay_Date_From IS NULL
                           OR Ig.pay_date BETWEEN @P_Pay_Date_From AND @P_Pay_Date_To)
                     AND (@P_Ig_Status IS NULL
                           OR Ig.[status] = @P_Ig_Status)
                     AND (@P_Batch_Type IS NULL
                           OR Pb.batch_type = @P_Batch_Type)

          --Filtered Invoice Groups Ids list
          CREATE TABLE #tmp_ig_list
            (
               invoice_group_id BIGINT
            )

          INSERT INTO #tmp_ig_list
          SELECT     DISTINCT
                     Ig.invoice_group_id
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Pr_Invoice inv ON Inv.invoice_group_id = Ig.invoice_group_id
                                               AND Inv.is_deleted = 0
          INNER JOIN Capspay.Pa_Batch pb ON Pb.invoice_id = Inv.invoice_id
                                            AND Pb.is_deleted = 0
          INNER JOIN Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id
                                                AND Proj.is_deleted = 0
          INNER JOIN Capspay.Cl_Client cl ON Cl.client_id = Proj.client_id
                                             AND Cl.is_deleted = 0
          WHERE      Ig.is_deleted = 0
                     AND Cl.eor_id = @P_Eor_Id
                     AND Ig.is_finalized = 0
                     AND Pb.batch_status IN ('Invoiced', 'Pre-Invoiced')
                     AND (@P_Batch_Id IS NULL
                           OR Pb.batch_id = @P_Batch_Id)
                     AND (@P_Invoice_Num IS NULL
                           OR Inv.invoice_num = @P_Invoice_Num)
                     AND (@P_Invoice_Group_Id IS NULL
                           OR Ig.invoice_group_id = @P_Invoice_Group_Id)
                     AND (ISNULL(@P_Client_Id,0) =0
                           OR Cl.client_id = @P_Client_Id)
                     AND (ISNULL(@P_Project_Id,0) =0
                           OR Proj.project_id = @P_Project_Id)
                     AND Ig.is_sent_to_accounting = 0
                     AND (@P_Office_Id IS NULL
                           OR ISNULL(Ig.invoice_office_id, Ig.office_id) = @P_Office_Id)
                     AND (ISNULL(@P_User_Id,0) =0
                           OR Ig.updated_by = @P_User_Id)
                     AND (@P_Pay_Date_From IS NULL
                           OR Ig.pay_date BETWEEN @P_Pay_Date_From AND @P_Pay_Date_To)
                     AND (@P_Ig_Status IS NULL
                           OR Ig.[status] = @P_Ig_Status)
                     AND (@P_Batch_Type IS NULL
                           OR Pb.batch_type = @P_Batch_Type)
          ORDER BY Ig.Invoice_group_id DESC OFFSET @P_Pageoffset ROWS FETCH NEXT @P_Pagelimit ROWS ONLY
          
          CREATE INDEX Ix_tmp_ig_list
            ON #tmp_ig_list(invoice_group_id)

          --Number of Invoices By Invoice Group
          SELECT     Inv.invoice_group_id,
                     COUNT(Inv.invoice_id) AS Num_of_invoices
          INTO       #tmp_inv_count
          FROM       Capspay.Pr_Invoice inv
          INNER JOIN #tmp_ig_list tig ON Tig.invoice_group_id = Inv.invoice_group_id
          WHERE      Inv.is_deleted = 0
          GROUP      BY
            Inv.invoice_group_id

          CREATE INDEX Ix_tmp_inv_count
            ON #tmp_inv_count(invoice_group_id)
            INCLUDE(Num_of_invoices)

          --Number of Timecards By Invoice Group
          SELECT     Inv.invoice_group_id,
                     COUNT(Tch.timecard_header_id) AS Num_of_tc
          INTO       #tmp_tc_count
          FROM       Capspay.Pr_Invoice inv
          INNER JOIN #tmp_ig_list tig ON Tig.invoice_group_id = Inv.invoice_group_id
          INNER JOIN Capspay.Pa_Batch pb ON Pb.invoice_id = Inv.invoice_id
                                            AND Pb.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.batch_id = Pb.batch_id
                                                       AND Tch.is_deleted = 0
          WHERE      Inv.is_deleted = 0
          GROUP      BY
            Inv.invoice_group_id

          CREATE INDEX Ix_tmp_tc_count
            ON #tmp_tc_count(invoice_group_id)
            INCLUDE(Num_of_tc)

          --Invoice Group Notes
          SELECT     Tig.invoice_group_id,
                     COUNT(Tx.text_id) AS Num_of_notes
          INTO       #tmp_ig_notes
          FROM       #tmp_ig_list tig
          INNER JOIN Capspay.Su_Text tx ON Tig.invoice_group_id = Tx.parent_key
                                           AND Tx.parent_table = 'INVG'
                                           AND Tx.is_deleted = 0
          GROUP      BY
            Tig.invoice_group_id

          CREATE INDEX Ix_tmp_ig_notes
            ON #tmp_ig_notes(invoice_group_id)
            INCLUDE(Num_of_notes)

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
          SELECT     Tig.invoice_group_id,
                     COUNT(Inv_msg.invoice_messages_id) AS Num_of_errors
          INTO       #tmp_ig_errors
          FROM       #tmp_ig_list tig
          INNER JOIN Capspay.Pr_Invoice_Messages inv_msg ON Tig.invoice_group_id = Inv_msg.invoice_group_id
                                                            AND Inv_msg.is_deleted = 0
                                                            AND Inv_msg.severity = 'E'
          GROUP      BY
            Tig.invoice_group_id

          CREATE INDEX Ix_tmp_ig_errors
            ON #tmp_ig_errors(invoice_group_id)
            INCLUDE(Num_of_errors)

          --Invoice Group Warnings
          SELECT     Tig.invoice_group_id,
                     COUNT(Inv_msg.invoice_messages_id) AS Num_of_warnings
          INTO       #tmp_ig_warnings
          FROM       #tmp_ig_list tig
          INNER JOIN Capspay.Pr_Invoice_Messages inv_msg ON Tig.invoice_group_id = Inv_msg.invoice_group_id
                                                            AND Inv_msg.is_deleted = 0
                                                            AND Inv_msg.severity = 'W'
          GROUP      BY
            Tig.invoice_group_id

          CREATE INDEX Ix_tmp_ig_warnings
            ON #tmp_ig_warnings(invoice_group_id)
            INCLUDE(Num_of_warnings)

          --Batch and invoice List By Invoice Group
          SELECT Tig.invoice_group_id,
                 STUFF((SELECT DISTINCT
                               CONCAT(',', Pb.batch_id)
                        FROM   Capspay.Pa_Batch pb
                        JOIN   Capspay.Pr_Invoice inv ON Inv.invoice_id = Pb.invoice_id
                                                         AND Inv.is_deleted = 0
                        WHERE  Inv.invoice_group_id = Tig.invoice_group_id
                               AND Pb.is_deleted = 0
                        FOR XML PATH('')), 1, 1, '') AS Batchlist,
                 STUFF((SELECT DISTINCT
                               CONCAT(',', Inv.invoice_num)
                        FROM   Capspay.Pr_Invoice inv
                        WHERE  Inv.invoice_group_id = Tig.invoice_group_id
                               AND Inv.is_deleted = 0
                        FOR XML PATH('')), 1, 1, '') AS Invoicelist,
                 STUFF((SELECT     DISTINCT
                                   CONCAT(',', Cl.client_id)
                        FROM       Capspay.Cl_Client cl
                        INNER JOIN Capspay.Cl_Project proj ON Proj.client_id = Cl.client_id
                                                              AND Proj.is_deleted = 0
                        INNER JOIN Capspay.Pa_Batch pb ON Pb.project_id = Proj.project_id
                                                          AND Pb.is_deleted = 0
                        INNER JOIN Capspay.Pr_Invoice inv ON Inv.invoice_id = Pb.invoice_id
                                                             AND Inv.is_deleted = 0
                        WHERE      Inv.invoice_group_id = Tig.invoice_group_id
                                   AND Inv.is_deleted = 0
                        FOR XML PATH('')), 1, 1, '') AS Clientids,
                 STUFF((SELECT     DISTINCT
                                   CONCAT(Proj.project_id, ',')
                        FROM       Capspay.Cl_Project proj
                        INNER JOIN Capspay.Pa_Batch pb ON Pb.project_id = Proj.project_id
                                                          AND Pb.is_deleted = 0
                        INNER JOIN Capspay.Pr_Invoice inv ON Inv.invoice_id = Pb.invoice_id
                                                             AND Inv.is_deleted = 0
                        WHERE      Inv.invoice_group_id = Tig.invoice_group_id
                                   AND Inv.is_deleted = 0
                        FOR XML PATH('')), 1, 1, '') AS Projectids,
                 STUFF((SELECT     DISTINCT
                                   CONCAT(Cl.client_name, ',')
                        FROM       Capspay.Cl_Client cl
                        INNER JOIN Capspay.Cl_Project proj ON Proj.client_id = Cl.client_id
                                                              AND Proj.is_deleted = 0
                        INNER JOIN Capspay.Pa_Batch pb ON Pb.project_id = Proj.project_id
                                                          AND Pb.is_deleted = 0
                        INNER JOIN Capspay.Pr_Invoice inv ON Inv.invoice_id = Pb.invoice_id
                                                             AND Inv.is_deleted = 0
                        WHERE      Inv.invoice_group_id = Tig.invoice_group_id
                                   AND Inv.is_deleted = 0
                        FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 0, '') AS Clientname,
                 STUFF((SELECT     DISTINCT
                                   CONCAT(Proj.proj_name, ',')
                        FROM       Capspay.Cl_Project proj
                        INNER JOIN Capspay.Pa_Batch pb ON Pb.project_id = Proj.project_id
                                                          AND Pb.is_deleted = 0
                        INNER JOIN Capspay.Pr_Invoice inv ON Inv.invoice_id = Pb.invoice_id
                                                             AND Inv.is_deleted = 0
                        WHERE      Inv.invoice_group_id = Tig.invoice_group_id
                                   AND Inv.is_deleted = 0
                        FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 0, '') AS Projectname
          INTO   #tmp_ig_batch_invoice
          FROM   #tmp_ig_list tig
          GROUP  BY
            Tig.invoice_group_id

          --Result
          SELECT          Ofc.office_id AS Officeid,
                          Ofc.office_abrev AS Officename,
                          LEFT(Igbi.clientname, LEN(Igbi.clientname) - 1) AS Clientname,
                          Ig.client_id AS Clientid,
                          Igbi.clientids AS Clientids,
                          LEFT(Igbi.projectname, LEN(Igbi.projectname) - 1) AS Projectname,
                          Ig.project_id AS Projectid,
                          Igbi.projectids AS Projectids,
                          Ig.invoice_group_id AS Invoicegroupid,
                          Igbi.invoicelist AS Invoicelist,
                          CASE
                            WHEN Pb.batch_type = 'Adjustment' THEN
                              CONCAT(CONVERT(VARCHAR, Pb.batch_id), '*')
                            ELSE
                              Igbi.batchlist
                          END AS Batchlist,
                          Ig.status AS Invoicegroupstatus,
                          FORMAT(Ig.due_date, 'yyyy-MM-dd') AS Duedate,
                          FORMAT(Ig.pay_date, 'yyyy-MM-dd') AS Paydate,
                          ISNULL(Tinvc.num_of_invoices, 0) AS Numberofinvoices,
                          ISNULL(Ttc.num_of_tc, 0) AS Numberoftimecards,
                          ISNULL(Tin.num_of_notes, 0) AS Notes,
                          Ig.update_count AS Updatecount,
                          CASE
                            WHEN Pb.batch_type = 'Adjustment'
                                  OR Pb.batch_type = 'Reissue-Checks' THEN
                              1
                            ELSE
                              0
                          END AS Isadjustment,
                          Usr.[user_id] AS Userid,
                          Tie.num_of_errors AS Errors,
                          Tiw.num_of_warnings AS Warnings,
                          Ig.is_check_reissue AS Ischeckreissue,
                          @V_Total_Ig_Count AS Totalcount,
						  ig.Is_ACH_Debit AS isAchDebit,
					 ig.Is_ACH_Debit_Approved AS isAchDebitApproved,
					 ig.ACH_Debit_Approve_Date AS achDebitApprovedDate,
					 ig.ACH_Debit_Approve_By AS achDebitApprovedBy,
					 ach_user.User_Id AS achDebitApprovedByUser,
					 ISNULL(client_ach.isCodAchClient, 0) AS isCodAchClient,
					 ISNULL(proj_ach.isCodAchProject, 0) AS isCodAchProject,
					 IIF(igachnotes.Num_of_notes>0,1,0) AS achDebitNotes
          FROM            #tmp_ig_list tig
          INNER JOIN      Capspay.Pr_Invoice_Group ig ON Tig.invoice_group_id = Ig.invoice_group_id
                                                         AND Ig.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice inv ON Inv.invoice_group_id = Ig.invoice_group_id
                                                    AND Inv.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON Pb.invoice_id = Inv.invoice_id
                                                 AND Pb.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id
                                                     AND Proj.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client cl ON Cl.client_id = Proj.client_id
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

		  LEFT JOIN ( SELECT     DISTINCT
						  cp.Project_Id AS projectId,
						  1 AS isCodAchProject
				    FROM    Capspay.Pr_Invoice_Group invg
						  INNER JOIN #tmp_ig_list igl ON invg.invoice_group_id = igl.invoice_group_id
						  INNER JOIN Capspay.Cl_Project cp ON cp.Project_Id = invg.Project_Id
											 AND cp.is_deleted = 0
				    WHERE   invg.is_deleted = 0
						  AND cp.credit_terms = 'COD ACH'
				    ) proj_ach ON proj_ach.projectId = ig.Project_Id

          INNER JOIN      Capspay.Ax_Office ofc ON Ofc.office_id = ISNULL(Ig.invoice_office_id, Ig.office_id)
          LEFT OUTER JOIN Capspay.Sys_Security_User usr ON Usr.security_user_id = Ig.updated_by
		LEFT OUTER JOIN Capspay.Sys_Security_User ach_user ON ach_user.security_user_id = ig.ACH_Debit_Approve_By
          LEFT OUTER JOIN #tmp_inv_count tinvc ON Tinvc.invoice_group_id = Ig.invoice_group_id
          LEFT OUTER JOIN #tmp_tc_count ttc ON Ttc.invoice_group_id = Ig.invoice_group_id
          LEFT OUTER JOIN #tmp_ig_notes tin ON Tin.invoice_group_id = Inv.invoice_group_id
          LEFT OUTER JOIN #tmp_ig_errors tie ON Tie.invoice_group_id = Ig.invoice_group_id
          LEFT OUTER JOIN #tmp_ig_warnings tiw ON Tiw.invoice_group_id = Ig.invoice_group_id
          LEFT OUTER JOIN #tmp_ig_batch_invoice igbi ON Igbi.invoice_group_id = Tig.invoice_group_id
		LEFT OUTER JOIN #tmp_ACH_ig_notes igachnotes ON igachnotes.invoice_group_id = ig.Invoice_Group_Id
          WHERE           Ig.is_deleted = 0
          ORDER           BY
            Cl.client_name,
            Proj.proj_name,
            Ig.pay_date DESC,
            Pb.batch_id DESC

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
