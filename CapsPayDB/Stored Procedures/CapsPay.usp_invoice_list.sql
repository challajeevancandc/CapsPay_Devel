

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [CapsPay].[usp_invoice_list] (@P_Eor_Id           TINYINT,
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
                                              @P_Pagelimit        INT,
											  @Is_Fms_Request BIT,
											  @P_show_Auto_Mode	  BIT)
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
				
            IF Object_id('tempdb..#tmp_ig_list_all') IS NOT NULL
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

          --Total Ig count for Pagination
            CREATE TABLE #tmp_ig_list_all
            (
                Invoice_group_id BIGINT
            );		  


	IF (ISNULL(@Is_Fms_Request, 0) = 1)
        BEGIN
		 IF (@P_Invoice_Group_Id IS NOT NULL)
		 BEGIN
		 INSERT  INTO  #tmp_ig_list_all
		  SELECT DISTINCT Ig.Invoice_group_id FROM CapsPay.Pr_Invoice_Group  Ig WHERE  Ig.Is_sent_to_accounting = IIF((@P_Show_Active IS NOT NULL AND @P_Show_Active=0),1,0) AND Ig.Is_deleted = 0
		  AND ig.Invoice_Group_Id=@P_Invoice_Group_Id AND ISNULL(ig.status,'')!='Running'  AND ISNULL(ig.status,'')!='ERRORED'
		 END;
		 ELSE
		 BEGIN
		INSERT  INTO  #tmp_ig_list_all
		  SELECT  Ig.Invoice_group_id FROM CapsPay.Pr_Invoice_Group  Ig WHERE  Ig.Is_sent_to_accounting = IIF((@P_Show_Active IS NOT NULL AND @P_Show_Active=0),1,0) AND Ig.Is_deleted = 0 AND Ig.is_ready_to_push_fms=1  AND ISNULL(ig.status,'')!='Running' AND ISNULL(ig.status,'')!='ERRORED'
		   ORDER BY ISNULL(Ig.Sent_To_GL, Ig.Hold_Release_On) DESC
		  END;
		END;
	ELSE
		BEGIN
		INSERT  INTO  #tmp_ig_list_all	
		SELECT DISTINCT Ig.Invoice_group_id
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
					AND ( ISNULL(@P_show_Auto_Mode, 0) = 0 OR Ig.Is_Auto_Mode = @P_show_Auto_Mode)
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
                    AND ( ISNULL(@P_Client_Id,0) = 0
                          OR Cl.Client_id = @P_Client_Id
                        )
                    AND ( ISNULL(@P_Project_Id,0) = 0
                          OR Proj.Project_id = @P_Project_Id
                        )
                    AND Ig.Is_sent_to_accounting <> @P_Show_Active
                    AND ( @P_Office_Id IS NULL
                          OR ISNULL(Ig.Invoice_office_id, Ig.Office_id) = @P_Office_Id
                        )
                    AND ( ISNULL(@P_User_Id, 0) = 0
                          OR Ig.Updated_by = @P_User_Id
                        )
                    AND ( @P_Pay_Date_From IS NULL
                          OR Ig.Pay_date BETWEEN @P_Pay_Date_From
                                         AND     @P_Pay_Date_To
                        )
                    AND ( @P_Ig_Status IS NULL
                          OR ( @P_Show_Active = 1
                               AND Ig.Is_sent_to_accounting = 0
                               AND IIF(Ig.Is_checks_printed = 1  AND ig.Status='Processed', IIF(Ig.Is_on_hold = 1, Ig.[status]
                               + '-cp(H)', Ig.[status] + '-cp'), IIF(ig.Is_Ready_To_Print=1 AND ig.Status='Processed','READY TO PRINT',Ig.[status])) = @P_Ig_Status
                             )
                        )
                    AND ( @P_Batch_Type IS NULL
                          OR Pb.Batch_type = @P_Batch_Type
                        );
		END;
		 

		  CREATE INDEX Ix_tmp_ig_list_all ON #tmp_ig_list_all(Invoice_group_id);

		  SELECT  @V_Total_Ig_Count = Count(Invoice_group_id) FROM #tmp_ig_list_all;

          --Filtered Invoice Groups Ids list
          CREATE TABLE #tmp_ig_list
          (
			Invoice_group_id BIGINT
          );

            INSERT  INTO #tmp_ig_list
			SELECT     DISTINCT
					ig.Invoice_group_id
			FROM #tmp_ig_list_all ig
			ORDER BY ig.Invoice_group_id DESC
					Offset @P_Pageoffset Rows FETCH Next @P_Pagelimit Rows Only;
          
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
            INCLUDE (Num_of_invoices);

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
            INCLUDE(Num_of_tc);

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
            INCLUDE(Num_of_notes);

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
            INCLUDE(Num_of_notes);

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
            INCLUDE(Num_of_warnings);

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




          --Batch and invoice List By Invoice Group
            SELECT  Tig.Invoice_group_id,
                    STUFF(( SELECT DISTINCT
                                    CONCAT(',',
                                           IIF(Pb.Batch_type = 'Adjustment', CONCAT(CONVERT(VARCHAR, Pb.Batch_id),
                                                              '*'), CONVERT(VARCHAR, Pb.Batch_id)))
                            FROM    Capspay.Pa_batch pb
                                    JOIN Capspay.Pr_invoice inv ON Inv.Invoice_id = Pb.Invoice_id
                                                              AND Inv.Is_deleted = 0
                            WHERE   Inv.Invoice_group_id = Tig.Invoice_group_id
                                    AND Pb.Is_deleted = 0
                          FOR
                            XML PATH('')
                          ), 1, 1, '') AS Batchlist,
                    STUFF(( SELECT DISTINCT
                                    CONCAT(',', Inv.Invoice_num)
                            FROM    Capspay.Pr_invoice inv
                            WHERE   Inv.Invoice_group_id = Tig.Invoice_group_id
                                    AND Inv.Is_deleted = 0
                          FOR
                            XML PATH('')
                          ), 1, 1, '') AS Invoicelist,
                    STUFF((SELECT     DISTINCT
                                    CONCAT(Cl.Client_name, ',')
                           FROM     Capspay.Cl_client cl
                                    INNER JOIN Capspay.Cl_project proj ON Proj.Client_id = Cl.Client_id
                                                              AND Proj.Is_deleted = 0
                                    INNER JOIN Capspay.Pa_batch pb ON Pb.Project_id = Proj.Project_id
                                                              AND Pb.Is_deleted = 0
                                    INNER JOIN Capspay.Pr_invoice inv ON Inv.Invoice_id = Pb.Invoice_id
                                                              AND Inv.Is_deleted = 0
                           WHERE    Inv.Invoice_group_id = Tig.Invoice_group_id
                                    AND Inv.Is_deleted = 0
                    FOR   XML PATH(''),
                              TYPE).value('.', 'NVARCHAR(MAX)'), 1, 0, '') AS Clientname,
					 STUFF((SELECT     DISTINCT
                                    CONCAT(Cl.am_customer_num, ',')
                           FROM     Capspay.Cl_client cl
                                    INNER JOIN Capspay.Cl_project proj ON Proj.Client_id = Cl.Client_id
                                                              AND Proj.Is_deleted = 0
                                    INNER JOIN Capspay.Pa_batch pb ON Pb.Project_id = Proj.Project_id
                                                              AND Pb.Is_deleted = 0
                                    INNER JOIN Capspay.Pr_invoice inv ON Inv.Invoice_id = Pb.Invoice_id
                                                              AND Inv.Is_deleted = 0
                           WHERE    Inv.Invoice_group_id = Tig.Invoice_group_id
                                    AND Inv.Is_deleted = 0
                    FOR   XML PATH(''),
                              TYPE).value('.', 'NVARCHAR(MAX)'), 1, 0, '') AS amCustomerNum,
                    STUFF((SELECT     DISTINCT
                                    CONCAT(Proj.Proj_name, ',')
                           FROM     Capspay.Cl_project proj
                                    INNER JOIN Capspay.Pa_batch pb ON Pb.Project_id = Proj.Project_id
                                                              AND Pb.Is_deleted = 0
                                    INNER JOIN Capspay.Pr_invoice inv ON Inv.Invoice_id = Pb.Invoice_id
                                                              AND Inv.Is_deleted = 0
                           WHERE    Inv.Invoice_group_id = Tig.Invoice_group_id
                                    AND Inv.Is_deleted = 0
                    FOR   XML PATH(''),
                              TYPE).value('.', 'NVARCHAR(MAX)'), 1, 0, '') AS Projectname,
							  
					(SELECT     MAX(Proj.Report_group_id)
                           FROM     Capspay.Cl_project proj
                                    INNER JOIN Capspay.Pa_batch pb ON Pb.Project_id = Proj.Project_id
                                                              AND Pb.Is_deleted = 0
                                    INNER JOIN Capspay.Pr_invoice inv ON Inv.Invoice_id = Pb.Invoice_id
                                                              AND Inv.Is_deleted = 0
                           WHERE    Inv.Invoice_group_id = Tig.Invoice_group_id
                                    AND Inv.Is_deleted = 0 ) AS reportGrpId,
									
                    STUFF((SELECT     DISTINCT
                                    CONCAT(Inv.Credit_Terms, ',')
                           FROM     Capspay.Pr_invoice inv
                           WHERE    Inv.Invoice_group_id = Tig.Invoice_group_id
                                    AND Inv.Is_deleted = 0
                    FOR   XML PATH('')), 1, 0, '') AS creditTerms
            INTO    #tmp_ig_batch_invoice
            FROM    #tmp_ig_list tig
            GROUP BY Tig.Invoice_group_id;

            CREATE INDEX Ix_tmp_ig_batch_invoice
            ON #tmp_ig_batch_invoice(Invoice_group_id)
            INCLUDE(Batchlist, Invoicelist, Clientname, Projectname);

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

            SELECT   ig.Invoice_group_id ,
                    MAX(ps.Pay_Date) AS checkDate
            INTO     #tmp_CheckDate
            FROM     #tmp_ig_list ig
                    JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_group_id
                                                    AND ps.Is_Deleted = 0
            GROUP BY ig.Invoice_group_id;

		 ;WITH coordinator
		  AS(
		  SELECT keys.Invoice_Group_Id, STRING_AGG(CONCAT(sysuser.last_name, ' ', sysuser.first_name),', ') AS clientCoordinatorName
		  FROM #tmp_ig_list keys
		  INNER JOIN CapsPay.pr_Invoice_group ig ON keys.invoice_group_id = ig.invoice_group_id AND ig.is_deleted=0
		   JOIN CapsPay.Pr_Invoice inv ON  inv.Invoice_Group_Id = ig.Invoice_Group_Id
		   AND inv.Is_Deleted=0 
		   JOIN CapsPay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id 
		   AND pb.Is_Deleted=0
		   JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id 
		   AND proj.Is_Deleted=0

		  INNER JOIN CapsPay.Cl_Client cl   ON cl.Client_Id = proj.Client_Id
				                                AND cl.Is_Deleted = 0
		  INNER JOIN CapsPay.Cl_Client_Coordinators co  ON co.Client_Id = cl.Client_Id
				                                AND co.Is_Deleted = 0 AND co.coordinator_type = 'M'
		  INNER JOIN CapsPay.Sys_Security_User sysuser ON sysuser.Security_User_Id = co.Coordinator_User_Id
		  AND sysuser.office_id = ig.office_id
			                                AND sysuser.Is_Deleted = 0
		  GROUP BY keys.Invoice_Group_Id)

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
                    IIF(Ig.Status='Running','Running',
					IIF(Ig.Status='Errored','Errored',
					IIF(Ig.Status='QUEUE','QUEUE',
					IIF(ig.Status = 'Processed',
					IIF(Ig.Is_sent_to_accounting = 1, 'Sent to GL',
					IIF(ig.Is_Ready_To_Print = 1, 'Ready to Print',
					IIF(Ig.Is_checks_printed = 1, IIF(Ig.Is_on_hold = 1, Ig.Status+ '-cp(H)', Ig.Status + '-cp'), Ig.Status))),ig.status)))) AS Invoicegroupstatus,
                    FORMAT(Ig.Due_date, 'yyyy-MM-dd') AS Duedate,
                    FORMAT(Ig.Pay_date, 'yyyy-MM-dd') AS Paydate,
                    ISNULL(Tinvc.Num_of_invoices, 0) AS Numberofinvoices,
                    ISNULL(Ttc.Num_of_tc, 0) AS Numberoftimecards,
                    ISNULL(Tin.Num_of_notes, 0) AS Notes,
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
                    ISNULL(Chks.Bank_no, '') AS Banknumber,
                    ISNULL(Chks.From_check_num, '') AS Fromchecknumber,
                    ISNULL(Chks.To_check_num, '') AS Tochecknumber,
                    ig.Check_Count AS Checkscount,
					ig.Net_Amount AS Netamount,
                    ISNULL(Igbi.reportGrpId, 0) AS Reportgroupid,
					ig.Invoice_Amount  AS Invoicetotal,
                    Ig.Is_executive_pay AS Isexecutivepay,
                    Batch_type.Batch_type AS Batchtype,
                    igbi.amCustomerNum AS Amcustomernumber,
                    Cl.Has_outstanding_balance AS Hasoutstandingbalance,
                    @V_Total_Ig_Count AS Totalcount,
                    Ig.Is_ach_debit AS Isachdebit,
					SWITCHOFFSET((Ig.ach_debit_date)  AT TIME ZONE 'Pacific Standard Time', '+00:00') AS achDebitDate,
                    ISNull(Ig.Is_ach_debit_approved, 0) AS Isachdebitapproved,
                    Ig.Ach_debit_approve_date AS Achdebitapproveddate,
                    Ig.Ach_debit_approve_by AS Achdebitapprovedby,
                    Ach_user.User_id AS Achdebitapprovedbyuser,
					ISNULL(client_ach.isCodAchClient, 0) AS isCodAchClient,						
					IIF(Igachnotes.Num_of_notes>0,1,0) AS Achdebitnotes,
					FORMAT(Checks_Printed_On, 'yyyy-MM-dd') AS datePrinted,
					FORMAT(Checks_Printed_On, 'HH:mm') AS timePrinted,
					IIF(SUBSTRING(igbi.creditTerms,LEN(igbi.creditTerms),LEN(igbi.creditTerms))=',',SUBSTRING(igbi.creditTerms,1,LEN(igbi.creditTerms)-1),igbi.creditTerms) AS creditTerms,
					--DATEPART(, Checks_Printed_On) AS timePrinted
					FORMAT(ig.Dd_Effective_Date, 'yyyy-MM-dd') AS ddEffectiveDate,
					ISNULL(ig.Is_Invoice_Locked_For_ACH_Debit, 0) AS isInvoiceLockedForACHDebit,
						CASE WHEN @Is_Fms_Request IS NOT NULL
                              AND @Is_Fms_Request = 1 THEN ig.file_reference_id
                         ELSE null
                    END AS fileRefId,
					CASE WHEN @Is_Fms_Request IS NOT NULL
                              AND @Is_Fms_Request = 1 THEN proj.project_org_id
                         ELSE NULL
                     END AS projectOrgId,
					 CASE WHEN @Is_Fms_Request IS NOT NULL
                              AND @Is_Fms_Request = 1 THEN cl.client_org_id
                         ELSE NULL
                     END AS clientOrgId,
					 CASE WHEN @Is_Fms_Request IS NOT NULL
                              AND @Is_Fms_Request = 1 THEN cl.parent_client_org_id 
                         ELSE NULL
                     END AS clientParentOrgId,
					 CASE WHEN @Is_Fms_Request IS NOT NULL
                              AND @Is_Fms_Request = 1 THEN Usr.Security_User_Id
                         ELSE NULL
                     END AS updateUser,
					 CASE WHEN @Is_Fms_Request IS NOT NULL
                              AND @Is_Fms_Request = 1 THEN cl.client_parent_id
                         ELSE NULL
                     END AS clientParentId,
					 CASE WHEN @Is_Fms_Request IS NOT NULL
                              AND @Is_Fms_Request = 1 THEN proj.Job_Number
                         ELSE NULL
                     END AS jobId,
					 ISNULL(checkDate.checkDate,ig.Pay_Date) AS checkDate,
					 inv.Invoice_Num AS invoiceNumber,
					 ig.Eor_Id AS eorId,
					 ig.Invoice_Rpt_Name as invoiceRptName,
					 case when ig.Approval_Status=1
						Then 'Client Approved'
						when ig.Approval_Status=2
						Then 'No Approval Required'
						when ig.Approval_Status=3
						Then 'Invoice Only'
						Else '' END as approvalStatus,
					 Format(ig.Check_Print_Date, 'yyyy-MM-dd') As checkPrintDate,
					 IIF(ISNULL(Is_Auto_Mode,0)=1,'Y','N') as isAutoMode,
					 ISNULL(coo.clientCoordinatorName,'') as clientCoordinatorName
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
					Left join coordinator coo on coo.invoice_group_id = tig.invoice_group_id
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
					   AND (cp.credit_terms IN ('COD ACH','COD CK', 'COD EFT') OR 
						  cl.credit_terms IN ('COD ACH','COD CK', 'COD EFT'))
				) client_ach ON client_ach.clientId = ig.Client_Id AND ig.Project_Id = client_ach.projectId

                    INNER JOIN Capspay.Ax_office ofc ON Ofc.Office_id = ISNULL(Ig.Invoice_office_id,
                                                              Ig.Office_id)
                    LEFT OUTER JOIN Capspay.Sys_security_user usr ON Usr.Security_user_id = Ig.Updated_by
                    LEFT OUTER JOIN Capspay.Sys_security_user ach_user ON Ach_user.Security_user_id = Ig.Ach_debit_approve_by
                    LEFT OUTER JOIN #tmp_inv_count tinvc ON Tinvc.Invoice_group_id = Ig.Invoice_group_id
                    LEFT OUTER JOIN #tmp_tc_count ttc ON Ttc.Invoice_group_id = Ig.Invoice_group_id
                    LEFT OUTER JOIN #tmp_ig_notes tin ON Tin.Invoice_group_id = Inv.Invoice_group_id
                    LEFT OUTER JOIN #tmp_ig_errors tie ON Tie.Invoice_group_id = Ig.Invoice_group_id
                    LEFT OUTER JOIN #tmp_ig_warnings tiw ON Tiw.Invoice_group_id = Ig.Invoice_group_id
                    LEFT OUTER JOIN #tmp_ig_chks chks ON Chks.Invoice_group_id = Tig.Invoice_group_id
                    --LEFT OUTER JOIN #tmp_ig_net_amount na ON Na.Invoice_group_id = Tig.Invoice_group_id
                    --LEFT OUTER JOIN #tmp_ig_gross igg ON Igg.Invoice_group_id = Tig.Invoice_group_id
                   -- LEFT OUTER JOIN #tmp_ig_billing igb ON Igb.Invoice_group_id = Tig.Invoice_group_id
                   -- LEFT OUTER JOIN #tmp_ig_fringes igf ON Igf.Invoice_group_id = Tig.Invoice_group_id
                    LEFT OUTER JOIN #tmp_ig_batch_invoice igbi ON Igbi.Invoice_group_id = Tig.Invoice_group_id
                   -- LEFT OUTER JOIN #tmp_ig_fee fee_only_batches ON Fee_only_batches.Invoice_group_id = Tig.Invoice_group_id
                    LEFT OUTER JOIN #tmp_ig_batch_type batch_type ON Batch_type.Invoice_group_id = Tig.Invoice_group_id
				    LEFT OUTER JOIN #tmp_ach_ig_notes igachnotes ON Igachnotes.Invoice_group_id = Ig.Invoice_group_id
				    LEFT OUTER JOIN #tmp_CheckDate checkDate ON checkDate.Invoice_group_id = ig.Invoice_group_id
		  WHERE   Ig.Is_deleted = 0 
            ORDER BY FORMAT(Ig.Pay_date, 'yyyy-MM-dd') DESC,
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
