SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

create PROCEDURE [CapsPay].[usp_preinvoice_list] (@P_Eor_Id           TINYINT,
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
                                                  @P_Pagelimit        INT,
												  @P_show_Auto_Mode   BIT)
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

  BEGIN
      /*Usage: Pre-Invoice/Audit Screen in the Main App*/
      BEGIN TRY
          --Create Temp tables 
          IF Object_id('tempdb..#tmp_Ig_List') IS NOT NULL
            DROP TABLE #tmp_ig_list

          IF Object_id('tempdb..#tmp_ig_list_all') IS NOT NULL
                DROP TABLE #tmp_ig_list_all;

          IF Object_id('tempdb..#tmp_Inv_Count') IS NOT NULL
            DROP TABLE #tmp_inv_count

          IF Object_id('tempdb..#tmp_tc_Count') IS NOT NULL
            DROP TABLE #tmp_tc_count

          IF Object_id('tempdb..#tmp_ig_Notes') IS NOT NULL
            DROP TABLE #tmp_ig_notes

          IF Object_id('tempdb..#tmp_ig_errors') IS NOT NULL
            DROP TABLE #tmp_ig_errors

          IF Object_id('tempdb..#tmp_ig_batch_invoice') IS NOT NULL
            DROP TABLE #tmp_ig_batch_invoice;

			DROP TABLE IF EXISTS #tmp_ACH_ig_notes;
			DROP TABLE IF EXISTS #tmp_ig_warnings;
			DROP TABLE IF EXISTS #tmp_report_grp_id;

          --------------------------------------------------
          DECLARE @V_Total_Ig_Count INT;
		
		CREATE TABLE #tmp_ig_list_all
           (
                Invoice_group_id BIGINT
            );


		INSERT  INTO  #tmp_ig_list_all
		  SELECT DISTINCT Ig.Invoice_group_id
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
					 AND ( ISNULL(@P_show_Auto_Mode, 0) = 0 OR Ig.Is_Auto_Mode = @P_show_Auto_Mode)
                     AND Ig.is_finalized = 0
                     AND Pb.batch_status IN ('Invoiced', 'Pre-Invoiced')
                     AND (@P_Batch_Id IS NULL
                           OR Pb.batch_id = @P_Batch_Id)
                     AND (@P_Invoice_Num IS NULL
                           OR Inv.invoice_num = @P_Invoice_Num)
                     AND (@P_Invoice_Group_Id IS NULL
                           OR Ig.invoice_group_id = @P_Invoice_Group_Id)
                     AND (Isnull(@P_Client_Id,0) =0
                           OR Cl.client_id = @P_Client_Id)
                     AND (Isnull(@P_Project_Id,0) =0
                           OR Proj.project_id = @P_Project_Id)
                     AND Ig.is_sent_to_accounting = 0
                     AND (@P_Office_Id IS NULL
                           OR Isnull(Ig.invoice_office_id, Ig.office_id) = @P_Office_Id)
                     AND (Isnull(@P_User_Id,0) =0
                           OR Ig.updated_by = @P_User_Id)
                     AND (@P_Pay_Date_From IS NULL
                           OR Ig.pay_date BETWEEN @P_Pay_Date_From AND @P_Pay_Date_To)
                     AND (@P_Ig_Status IS NULL
                           OR Ig.[status] = @P_Ig_Status)
                     AND (@P_Batch_Type IS NULL
                           OR Pb.batch_type = @P_Batch_Type)

	     CREATE INDEX Ix_tmp_ig_list_all ON #tmp_ig_list_all(Invoice_group_id);
		--Total Ig count for Pagination
		SELECT  @V_Total_Ig_Count = Count(Invoice_group_id) FROM #tmp_ig_list_all;

          --Filtered Invoice Groups Ids list
          CREATE TABLE #tmp_ig_list
            (
               invoice_group_id BIGINT
            )

          INSERT INTO #tmp_ig_list
          SELECT     DISTINCT
                     Ig.invoice_group_id
          FROM       #tmp_ig_list_all ig
          ORDER BY Ig.Invoice_group_id DESC OFFSET @P_Pageoffset ROWS FETCH NEXT @P_Pagelimit ROWS ONLY
          
          CREATE INDEX Ix_tmp_ig_list
            ON #tmp_ig_list(invoice_group_id)

          --Number of Invoices By Invoice Group
          SELECT     Inv.invoice_group_id,
                     Count(Inv.invoice_id) AS Num_of_invoices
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
                     Count(Tch.timecard_header_id) AS Num_of_tc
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
                     Count(Tx.text_id) AS Num_of_notes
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
                     Count(Tx.text_id) AS Num_of_notes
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
                     Count(Inv_msg.invoice_messages_id) AS Num_of_errors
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
                     Count(Inv_msg.invoice_messages_id) AS Num_of_warnings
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

        
		--Report group ID
        SELECT     DISTINCT Tig.invoice_group_id,
                   COALESCE(ba.Report_Group_Id,proj.report_group_id, cli.report_group_id) AS reportGroupId
        INTO       #tmp_report_grp_id
        FROM       #tmp_ig_list tig
        INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = tig.invoice_group_id
                                             AND inv.is_deleted = 0
        INNER JOIN CapsPay.Pa_Batch ba ON ba.invoice_id = inv.invoice_id
                                          AND ba.is_deleted = 0
        INNER JOIN CapsPay.Cl_Project proj ON proj.project_id = ba.project_id
                                              AND proj.is_deleted = 0
        INNER JOIN CapsPay.Cl_Client cli ON cli.client_id = proj.client_id
                                            AND cli.is_deleted = 0
      
        
        CREATE INDEX Ix_tmp_report_grp_id
          ON #tmp_report_grp_id(invoice_group_id)
          INCLUDE(reportGroupId) 
        

          --Batch and invoice List By Invoice Group
          SELECT Tig.invoice_group_id,
                 Stuff((SELECT DISTINCT
                               Concat(',', Pb.batch_id)
                        FROM   Capspay.Pa_Batch pb
                        JOIN   Capspay.Pr_Invoice inv ON Inv.invoice_id = Pb.invoice_id
                                                         AND Inv.is_deleted = 0
                        WHERE  Inv.invoice_group_id = Tig.invoice_group_id
                               AND Pb.is_deleted = 0
                        FOR XML PATH('')), 1, 1, '') AS Batchlist,
                 Stuff((SELECT DISTINCT
                               Concat(',', Inv.invoice_num)
                        FROM   Capspay.Pr_Invoice inv
                        WHERE  Inv.invoice_group_id = Tig.invoice_group_id
                               AND Inv.is_deleted = 0
                        FOR XML PATH('')), 1, 1, '') AS Invoicelist,
                 Stuff((SELECT     DISTINCT
                                   Concat(',', Cl.client_id)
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
                 Stuff((SELECT     DISTINCT
                                   Concat(Proj.project_id, ',')
                        FROM       Capspay.Cl_Project proj
                        INNER JOIN Capspay.Pa_Batch pb ON Pb.project_id = Proj.project_id
                                                          AND Pb.is_deleted = 0
                        INNER JOIN Capspay.Pr_Invoice inv ON Inv.invoice_id = Pb.invoice_id
                                                             AND Inv.is_deleted = 0
                        WHERE      Inv.invoice_group_id = Tig.invoice_group_id
                                   AND Inv.is_deleted = 0
                        FOR XML PATH('')), 1, 1, '') AS Projectids,
                 Stuff((SELECT     DISTINCT
                                   Concat(Cl.client_name, ',')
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
                 Stuff((SELECT     DISTINCT
                                   Concat(Proj.proj_name, ',')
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
          SELECT     DISTINCT
		                  
		                   Ofc.office_id AS Officeid,
                          Ofc.office_abrev AS Officename,
                          LEFT(Igbi.clientname, Len(Igbi.clientname) - 1) AS Clientname,
                          Ig.client_id AS Clientid,
                          Igbi.clientids AS Clientids,
                          LEFT(Igbi.projectname, Len(Igbi.projectname) - 1) AS Projectname,
                          Ig.project_id AS Projectid,
                          Igbi.projectids AS Projectids,
                          Ig.invoice_group_id AS Invoicegroupid,
                          Igbi.invoicelist AS Invoicelist,
                          CASE
                            WHEN Pb.batch_type = 'Adjustment' THEN
                              Concat(CONVERT(VARCHAR, Pb.batch_id), '*')
                            ELSE
                              Igbi.batchlist
                          END AS Batchlist,
                          Ig.status AS Invoicegroupstatus,
                          Format(Ig.due_date, 'yyyy-MM-dd') AS Duedate,
                          Format(Ig.pay_date, 'yyyy-MM-dd') AS Paydate,
                          Isnull(Tinvc.num_of_invoices, 0) AS Numberofinvoices,
                          Isnull(Ttc.num_of_tc, 0) AS Numberoftimecards,
                          Isnull(Tin.num_of_notes, 0) AS Notes,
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
						  SWITCHOFFSET((Ig.ach_debit_date)  AT TIME ZONE 'Pacific Standard Time', '+00:00') AS achDebitDate,
					 ig.Is_ACH_Debit_Approved AS isAchDebitApproved,
					 ig.ACH_Debit_Approve_Date AS achDebitApprovedDate,
					 ig.ACH_Debit_Approve_By AS achDebitApprovedBy,
					 ach_user.User_Id AS achDebitApprovedByUser,
					 Isnull(client_ach.isCodAchClient, 0) AS isCodAchClient,
					 Iif(igachnotes.Num_of_notes>0,1,0) AS achDebitNotes,
					 ISNULL(ig.Is_Invoice_Locked_For_ACH_Debit, 0) AS isInvoiceLockedForACHDebit,
					 ig.Invoice_Rpt_Name as invoiceRptName,
					 ig.Cl_Batch_Entry_Rpt_Name as clientBatchEntryRptName,
					 ig.batch_entry_rpt_name as batchEntryRptName,
					 case when ig.Approval_Status=1
						Then 'Client Approved'
						when ig.Approval_Status=2
						Then 'No Approval Required'
						when ig.Approval_Status=3
						Then 'Invoice Only'
						Else '' END as approvalStatus,
					 Format(ig.Check_Print_Date, 'yyyy-MM-dd') As checkPrintDate,
					 IIF(ISNULL(Is_Auto_Mode,0)=1,'Y','N') as isAutoMode,
					 ig.Invoice_Rpt_Name as invoiceRptName,
					 ig.Cl_Batch_Entry_Rpt_Name as clientBatchEntryRptName,
					 ig.batch_entry_rpt_name as batchEntryRptName,
					 isnull(inv.Credit_Terms, '') as creditTerms,
					 pb.Batch_Type AS batchlistType,
					 ig.Invoice_Amount as invoiceTotal,
					 ig.Is_net_Calc_Error AS isNetCalcError,
					 ig.Is_Invoice_Total_Mismatch  AS isInvoiceTotalMismatch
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
						  cl.Client_Id AS clientId, invg.Project_Id AS projectId,
						  1 AS isCodAchClient
				    FROM    Capspay.Pr_Invoice_Group invg
						  INNER JOIN #tmp_ig_list igl ON invg.invoice_group_id = igl.invoice_group_id
						  INNER JOIN Capspay.Cl_Client cl ON cl.client_id = invg.client_id
											 AND cl.is_deleted = 0
						  INNER JOIN Capspay.Cl_Project cp ON cp.Project_Id = invg.Project_Id
											 AND cp.is_deleted = 0
				    WHERE   invg.is_deleted = 0
						   AND (cp.credit_terms IN ('COD ACH','COD CK','COD EFT') OR
								cl.credit_terms IN ('COD ACH','COD CK','COD EFT'))
				    ) client_ach ON client_ach.clientId = ig.Client_Id AND client_ach.projectId = ig.Project_Id

          INNER JOIN      Capspay.Ax_Office ofc ON Ofc.office_id = Isnull(Ig.invoice_office_id, Ig.office_id)
          LEFT OUTER JOIN Capspay.Sys_Security_User usr ON Usr.security_user_id = Ig.updated_by
		LEFT OUTER JOIN Capspay.Sys_Security_User ach_user ON ach_user.security_user_id = ig.ACH_Debit_Approve_By
          LEFT OUTER JOIN #tmp_inv_count tinvc ON Tinvc.invoice_group_id = Ig.invoice_group_id
          LEFT OUTER JOIN #tmp_tc_count ttc ON Ttc.invoice_group_id = Ig.invoice_group_id
          LEFT OUTER JOIN #tmp_ig_notes tin ON Tin.invoice_group_id = Inv.invoice_group_id
          LEFT OUTER JOIN #tmp_ig_errors tie ON Tie.invoice_group_id = Ig.invoice_group_id
          LEFT OUTER JOIN #tmp_ig_warnings tiw ON Tiw.invoice_group_id = Ig.invoice_group_id
          LEFT OUTER JOIN #tmp_ig_batch_invoice igbi ON Igbi.invoice_group_id = Tig.invoice_group_id
		LEFT OUTER JOIN #tmp_ACH_ig_notes igachnotes ON igachnotes.invoice_group_id = ig.Invoice_Group_Id
		LEFT OUTER JOIN #tmp_report_grp_id rgi ON rgi.invoice_group_id = ig.Invoice_Group_Id
          WHERE           Ig.is_deleted = 0
       
           ORDER  BY
		  clientname,
          Projectname,
          Paydate DESC,
          Batchlisttype DESC

          --Drop Temp tables 
          IF Object_id('tempdb..#tmp_Ig_List') IS NOT NULL
            DROP TABLE #tmp_ig_list

          IF Object_id('tempdb..#tmp_Inv_Count') IS NOT NULL
            DROP TABLE #tmp_inv_count

          IF Object_id('tempdb..#tmp_tc_Count') IS NOT NULL
            DROP TABLE #tmp_tc_count

          IF Object_id('tempdb..#tmp_ig_Notes') IS NOT NULL
            DROP TABLE #tmp_ig_notes

          IF Object_id('tempdb..#tmp_ig_errors') IS NOT NULL
            DROP TABLE #tmp_ig_errors

          IF Object_id('tempdb..#tmp_ig_batch_invoice') IS NOT NULL
            DROP TABLE #tmp_ig_batch_invoice

		  IF Object_id('tempdb..##tmp_report_grp_id') IS NOT NULL
            DROP TABLE #tmp_report_grp_id
      --------------------------------------------------
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END
