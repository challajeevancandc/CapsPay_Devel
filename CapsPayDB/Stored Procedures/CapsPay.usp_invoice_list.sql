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
		  DROP TABLE IF EXISTS #tmp_ig_fee;

		  DROP TABLE IF EXISTS #tmp_ach_ig_notes;

		  DROP TABLE IF EXISTS #tmp_ig_batch_type;

          DROP TABLE IF EXISTS #tmp_ig_list;
				
          DROP TABLE IF EXISTS #tmp_ig_list_all;				

          DROP TABLE IF EXISTS #tmp_inv_count;

          DROP TABLE IF EXISTS #tmp_tc_count;

          DROP TABLE IF EXISTS #tmp_ig_notes;

          DROP TABLE IF EXISTS #tmp_ig_errors;

          DROP TABLE IF EXISTS #tmp_ig_warnings;

          DROP TABLE IF EXISTS #tmp_ig_chks;

          DROP TABLE IF EXISTS #tmp_ig_net_amount;

          DROP TABLE IF EXISTS #tmp_ig_gross;

          DROP TABLE IF EXISTS #tmp_ig_billing;

          DROP TABLE IF EXISTS #tmp_ig_fringes;

          DROP TABLE IF EXISTS #tmp_ig_batch_invoice;

          ----------------------------------
            DECLARE @V_Total_Ig_Count INT;
			DECLARE @OptimizeForClient BIT = 0 

			DROP TABLE IF EXISTS #tmp_ig_list_all
          --Total Ig count for Pagination
            CREATE TABLE #tmp_ig_list_all
            (
                Invoice_group_id BIGINT,
				Invoice_Num BIGINT,
				Batch_Id VARCHAR(1000),
				Client_Name VARCHAR(100),
				Am_Customer_Num VARCHAR(15),
				Proj_Name VARCHAR(45),
				Credit_Terms VARCHAR(10),
				Report_Group_Id SMALLINT,
				Batch_type VARCHAR(15)
            );


	IF (ISNULL(@Is_Fms_Request, 0) = 1)
        BEGIN
		 IF (@P_Invoice_Group_Id IS NOT NULL)
		 BEGIN
			 INSERT  INTO  #tmp_ig_list_all
			  SELECT  Ig.Invoice_group_id,
			  NULL AS Invoice_Num,
			  NULL AS Batch_Id,
			  NULL AS Client_Name,
			  NULL AS Am_Customer_Num,
			  NULL AS Proj_Name,
			  NULL AS Credit_Terms,
			  COALESCE(pb.Report_Group_Id,proj.Report_Group_Id,cl.Report_Group_Id) AS Report_Group_Id,
			  NULL AS Batch_Type 
			  FROM CapsPay.Pr_Invoice_Group  Ig WITH (NOLOCK)
		  		 JOIN CapsPay.Pr_Invoice inv WITH (NOLOCK)
					ON inv.Invoice_Group_Id = ig.Invoice_Group_Id 
				JOIN CapsPay.Pa_Batch pb WITH (NOLOCK)
					ON pb.Invoice_Id = inv.Invoice_Id
				JOIN CapsPay.Cl_Client cl WITH (NOLOCK)
					ON cl.Client_Id = Ig.Client_Id 
				JOIN CapsPay.Cl_Project proj WITH (NOLOCK)
					ON proj.Project_Id = Ig.Project_Id 
			  WHERE  Ig.Is_sent_to_accounting = IIF((@P_Show_Active IS NOT NULL AND @P_Show_Active=0),1,0) 
					AND Ig.Is_deleted = 0
					AND inv.Is_Deleted = 0 
					AND pb.Is_Deleted = 0
					AND cl.Is_Deleted = 0
					AND proj.Is_Deleted=0
					AND ig.Invoice_Group_Id=@P_Invoice_Group_Id 
					AND ISNULL(ig.status,'')!='Running'  
					AND ISNULL(ig.status,'')!='ERRORED';
		 END;
		 ELSE
		 BEGIN
			INSERT  INTO  #tmp_ig_list_all
			  SELECT  Ig.Invoice_group_id,
			  NULL AS Invoice_Num,
			  NULL AS Batch_Id,
			  NULL AS Client_Name,
			  NULL AS Am_Customer_Num,
			  NULL AS Proj_Name,
			  NULL AS Credit_Terms,
			  COALESCE(pb.Report_Group_Id,proj.Report_Group_Id,cl.Report_Group_Id) AS Report_Group_Id,
			  NULL AS Batch_Type
			FROM CapsPay.Pr_Invoice_Group Ig WITH (NOLOCK)
				 JOIN CapsPay.Pr_Invoice inv WITH (NOLOCK)
					ON inv.Invoice_Group_Id = ig.Invoice_Group_Id 
				JOIN CapsPay.Pa_Batch pb WITH (NOLOCK)
					ON pb.Invoice_Id = inv.Invoice_Id
				JOIN CapsPay.Cl_Client cl WITH (NOLOCK)
					ON cl.Client_Id = Ig.Client_Id 
				JOIN CapsPay.Cl_Project proj WITH (NOLOCK)
					ON proj.Project_Id = Ig.Project_Id 
			WHERE  Ig.Is_sent_to_accounting = IIF((@P_Show_Active IS NOT NULL AND @P_Show_Active=0),1,0) 
				AND Ig.Is_deleted = 0 
				AND inv.Is_Deleted = 0 
				AND pb.Is_Deleted = 0
				AND cl.Is_Deleted = 0
				AND proj.Is_Deleted=0
				AND Ig.is_ready_to_push_fms=1  
				AND ISNULL(ig.status,'')!='Running' 
				AND ISNULL(ig.status,'')!='ERRORED'
			   ORDER BY ISNULL(Ig.Sent_To_GL, Ig.Hold_Release_On) DESC OFFSET @P_Pageoffset ROWS FETCH NEXT @P_Pagelimit ROWS ONLY;

			INSERT  INTO  #tmp_ig_list_all
			  SELECT  Ig.Invoice_group_id,
			  NULL AS Invoice_Num,
			  NULL AS Batch_Id,
			  NULL AS Client_Name,
			  NULL AS Am_Customer_Num,
			  NULL AS Proj_Name,
			  NULL AS Credit_Terms,
			  COALESCE(pb.Report_Group_Id,proj.Report_Group_Id,cl.Report_Group_Id) AS Report_Group_Id,
			  NULL AS Batch_Type
			FROM CapsPay.Pr_Invoice_Group Ig WITH (NOLOCK)
			 JOIN CapsPay.Pr_Invoice inv WITH (NOLOCK)
					ON inv.Invoice_Group_Id = ig.Invoice_Group_Id 
				JOIN CapsPay.Pa_Batch pb WITH (NOLOCK)
					ON pb.Invoice_Id = inv.Invoice_Id
				JOIN CapsPay.Cl_Client cl WITH (NOLOCK)
					ON cl.Client_Id = Ig.Client_Id 
				JOIN CapsPay.Cl_Project proj WITH (NOLOCK)
					ON proj.Project_Id = Ig.Project_Id 
			WHERE  Ig.Is_sent_to_accounting = IIF((@P_Show_Active IS NOT NULL AND @P_Show_Active=0),1,0) 
				AND Ig.Is_deleted = 0 
				AND inv.Is_Deleted = 0 
				AND pb.Is_Deleted = 0
				AND cl.Is_Deleted = 0
				AND proj.Is_Deleted = 0
				AND Ig.is_ready_to_push_fms=0  AND ISNULL(ig.status,'')!='Running' AND ISNULL(ig.status,'')!='ERRORED'
			AND ig.File_Reference_Id IS NULL
			  AND DATEDIFF(HOUR,Ig.Hold_Release_On,GETDATE())>=2
			  AND DATEDIFF(DAY,Ig.Hold_Release_On,GETDATE())<=2
			  ORDER BY ISNULL(Ig.Sent_To_GL, Ig.Hold_Release_On) DESC OFFSET @P_Pageoffset ROWS FETCH NEXT @P_Pagelimit ROWS ONLY;

			   --UPDATE ing SET ing.Is_Ready_To_Push_Fms=0
			   --FROM CapsPay.Pr_Invoice_Group ing JOIN #tmp_ig_list_all tmp ON tmp.Invoice_group_id = ing.Invoice_Group_Id
						--AND ing.Is_Deleted=0
            END;
		END;
	ELSE
		BEGIN		 
			IF @P_Eor_Id IS NOT NULL 
				AND @P_Client_Id IS NOT NULL
				AND @P_Batch_Type IS NOT NULL 
				AND @P_Show_Active IS NOT NULL
				AND @P_Invoice_Group_Id IS NULL
				AND @P_Invoice_Num IS NULL 
				AND @P_Batch_Id IS NULL 
				AND @P_Office_Id IS NULL 
				AND @P_Project_Id IS NULL 
				AND @P_Ig_Status IS NULL 
				AND @P_User_Id IS NULL 
				AND @P_Pay_Date_From IS NULL 
				AND @P_Pay_Date_To IS NULL 
					BEGIN
						SET @OptimizeForClient = 1
					END;
		
		IF @OptimizeForClient = 1
		BEGIN
			DROP TABLE IF EXISTS #tmp_optimized_for_client_and_batch;

			SELECT 
				cl.Client_id, 
				cl.Client_Name, 
				cl.Am_Customer_Num,
				Proj.Project_id,
				proj.Proj_Name,
				proj.Report_Group_Id
			INTO #tmp_optimized_for_client_and_batch
			FROM 
						Capspay.Cl_client cl WITH (NOLOCK) 
			INNER JOIN	Capspay.Cl_project proj WITH (NOLOCK)
							ON Cl.Client_id = Proj.Client_id
			WHERE 
				 Cl.Is_deleted = 0
				 AND Proj.Is_deleted = 0
				 AND Cl.Eor_id = @P_Eor_Id
				 AND Cl.Client_id = @P_Client_Id;

			INSERT  INTO  #tmp_ig_list_all	
			SELECT  Ig.Invoice_group_id,inv.Invoice_Num,pb.Batch_Id,cl.Client_Name,cl.Am_Customer_Num,
				cl.Proj_Name,inv.Credit_Terms,cl.Report_Group_Id,pb.Batch_Type
			FROM    Capspay.Pr_invoice_group ig WITH (NOLOCK)
					INNER JOIN Capspay.Pr_invoice inv WITH (NOLOCK)
						ON Inv.Invoice_group_id = Ig.Invoice_group_id
					INNER JOIN Capspay.Pa_batch pb WITH (NOLOCK)
						ON Pb.Invoice_id = Inv.Invoice_id AND pb.Batch_type = @P_Batch_Type												  
					INNER JOIN #tmp_optimized_for_client_and_batch cl 	
						ON  cl.Project_id = Pb.Project_id
			WHERE   Ig.Is_deleted = 0
					AND Inv.Is_deleted = 0
					AND Pb.Is_deleted = 0					
					AND ( ISNULL(@P_show_Auto_Mode, 0) = 0 OR Ig.Is_Auto_Mode = @P_show_Auto_Mode)
                    AND Ig.Is_finalized = 1                    
                    AND Ig.Is_sent_to_accounting <> @P_Show_Active                    
                    AND ( ISNULL(@P_User_Id, 0) = 0
                          OR Ig.Updated_by = @P_User_Id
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
                        )				
					OPTION(RECOMPILE, MAXDOP 4);
			END;
		ELSE
		INSERT  INTO  #tmp_ig_list_all	
		SELECT  Ig.Invoice_group_id,inv.Invoice_Num,pb.Batch_Id,cl.Client_Name,cl.Am_Customer_Num,
		proj.Proj_Name,inv.Credit_Terms,proj.Report_Group_Id,pb.Batch_Type
            FROM    Capspay.Pr_invoice_group ig WITH (NOLOCK)
                    INNER JOIN Capspay.Pr_invoice inv WITH (NOLOCK)
						ON Inv.Invoice_group_id = Ig.Invoice_group_id
                    INNER JOIN Capspay.Pa_batch pb WITH (NOLOCK)
						ON Pb.Invoice_id = Inv.Invoice_id												  
                    INNER JOIN Capspay.Cl_project proj WITH (NOLOCK)
						ON Proj.Project_id = Pb.Project_id
                    INNER JOIN Capspay.Cl_client cl WITH (NOLOCK) 
						ON Cl.Client_id = Proj.Client_id
            WHERE   Ig.Is_deleted = 0
					AND Inv.Is_deleted = 0
					AND Pb.Is_deleted = 0
					AND Proj.Is_deleted = 0
					AND Cl.Is_deleted = 0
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
                        )
					--GROUP BY Ig.Invoice_group_id;
					OPTION(RECOMPILE);
		END;		

		CREATE INDEX Ix_tmp_ig_list_all ON #tmp_ig_list_all(Invoice_group_id);

		SELECT  @V_Total_Ig_Count = Count(DISTINCT Invoice_group_id) FROM #tmp_ig_list_all;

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
          
          --Number of Invoices By Invoice Group
            SELECT  tig.Invoice_group_id,
                    COUNT(DISTINCT tig.Invoice_Num) AS Num_of_invoices
            INTO    #tmp_inv_count
            FROM    #tmp_ig_list_all tig
            GROUP BY tig.Invoice_group_id;

            CREATE INDEX Ix_tmp_inv_count
            ON #tmp_inv_count(Invoice_group_id)
            INCLUDE (Num_of_invoices);

          --Number of Timecards By Invoice Group
            SELECT  tig.Invoice_group_id,
                    COUNT(DISTINCT Tch.Timecard_header_id) AS Num_of_tc
            INTO    #tmp_tc_count
            FROM    #tmp_ig_list_all tig
                    INNER JOIN Capspay.Tc_timecard_header tch WITH (NOLOCK)
						ON Tch.Batch_id = tig.Batch_id
            WHERE Tch.Is_deleted = 0  
            GROUP BY tig.Invoice_group_id;

			--Updating Number of batches By Invoice Group
			DROP TABLE IF EXISTS #batches;
			SELECT ig.Invoice_group_id,
			       STUFF(
			       (
			           SELECT DISTINCT
			                  CONCAT(',', pb.Batch_Id)
			           FROM CapsPay.Pr_Invoice inv
			               JOIN CapsPay.Pa_Batch pb
			                   ON pb.Invoice_Id = inv.Invoice_Id
			                      AND pb.Is_Deleted = 0
			           WHERE inv.Invoice_Group_Id = ig.Invoice_Group_Id
			           FOR XML PATH('')
			       ),
			       1,
			       1,
			       ''
			            ) AS batchList
			INTO #batches
			FROM #tmp_ig_list_all ig
			WHERE @Is_Fms_Request = 1;
			
			UPDATE ig
			SET ig.Batch_Id = b.batchList
			FROM #tmp_ig_list_all ig
			JOIN #batches b
	        ON b.Invoice_group_id = ig.Invoice_group_id;
	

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
            Tig.Invoice_group_id;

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
                    INNER JOIN Capspay.Aa_bank bnk ON Bnk.Bank_id = Chkaud.Bank_id;
                                                      -- AND Bnk.is_deleted = 0;

            CREATE INDEX Ix_tmp_ig_chks
            ON #tmp_ig_chks(Invoice_group_id);


          --Batch and invoice List By Invoice Group
            SELECT  Tig.Invoice_group_id,
                    --STUFF(( SELECT DISTINCT
                    --                CONCAT(',',
                    --                       IIF(Pb.Batch_type = 'Adjustment', CONCAT(CONVERT(VARCHAR, Pb.Batch_id),
                    --                                          '*'), CONVERT(VARCHAR, Pb.Batch_id)))
                    --        FROM    #tmp_ig_list_all pb
                    --        WHERE   pb.Invoice_group_id = Tig.Invoice_group_id
                    --      FOR
                    --        XML PATH('')
                    --      ), 1, 1, '') AS Batchlist,
						  STRING_AGG(IIF(tig.Batch_type = 'Adjustment', CONCAT(CONVERT(VARCHAR, tig.Batch_id),
                                                              '*'), CONVERT(VARCHAR, tig.Batch_id)),',')AS Batchlist,
                    --STUFF(( SELECT DISTINCT
                    --                CONCAT(',', Inv.Invoice_num)
                    --        FROM    #tmp_ig_list_all inv
                    --        WHERE   Inv.Invoice_group_id = Tig.Invoice_group_id
                    --      FOR
                    --        XML PATH('')
                    --      ), 1, 1, '') AS Invoicelist,
						STRING_AGG(tig.Invoice_Num,',') AS Invoicelist,
                    --STUFF((SELECT     DISTINCT
                    --                CONCAT(Cl.Client_name, ',')
                    --       FROM     #tmp_ig_list_all cl
                    --       WHERE    cl.Invoice_group_id = Tig.Invoice_group_id
                    --FOR   XML PATH(''),
                    --          TYPE).value('.', 'NVARCHAR(MAX)'), 1, 0, '') AS Clientname,
							STRING_AGG(tig.Client_Name,',')   AS Clientname,
					 --STUFF((SELECT     DISTINCT
      --                              CONCAT(Cl.am_customer_num, ',')
      --                     FROM     #tmp_ig_list_all cl
      --                     WHERE    cl.Invoice_group_id = Tig.Invoice_group_id
      --              FOR   XML PATH(''),
      --                        TYPE).value('.', 'NVARCHAR(MAX)'), 1, 0, '') AS amCustomerNum,
							  STRING_AGG(tig.am_customer_num,',')   AS amCustomerNum,
                    --STUFF((SELECT     DISTINCT
                    --                CONCAT(Proj.Proj_name, ',')
                    --       FROM     #tmp_ig_list_all proj
                    --       WHERE    proj.Invoice_group_id = Tig.Invoice_group_id
           
                    --FOR   XML PATH(''),
                    --          TYPE).value('.', 'NVARCHAR(MAX)'), 1, 0, '') AS Projectname,
							  STRING_AGG(tig.Proj_name,',')   AS Projectname,
							  
					--(SELECT     MAX(Proj.Report_group_id)
     --                      FROM     #tmp_ig_list_all proj
     --                      WHERE    proj.Invoice_group_id = Tig.Invoice_group_id) AS reportGrpId,
						   MAX(tig.Report_group_id)   AS reportGrpId,
									
                    --STUFF((SELECT     DISTINCT
                    --                CONCAT(Inv.Credit_Terms, ',')
                    --       FROM     #tmp_ig_list_all inv
                    --       WHERE    Inv.Invoice_group_id = Tig.Invoice_group_id
                    --FOR   XML PATH('')), 1, 0, '') AS creditTerms
					STRING_AGG(tig.Credit_Terms,',')   AS creditTerms
            INTO    #tmp_ig_batch_invoice
            FROM    #tmp_ig_list_all tig
			JOIN #tmp_ig_list ig ON ig.Invoice_group_id = tig.Invoice_group_id
            GROUP BY Tig.Invoice_group_id;

            CREATE INDEX Ix_tmp_ig_batch_invoice
            ON #tmp_ig_batch_invoice(Invoice_group_id)
            INCLUDE(Batchlist, Invoicelist, Clientname, Projectname);

          --Batch type by invoice group(always same batch types are consolidated, hence picking max of batch_type)
            SELECT  Tig.Invoice_group_id,
                    MAX(inv.Batch_type) AS Batch_type
            INTO    #tmp_ig_batch_type
            FROM    #tmp_ig_list tig
                    INNER JOIN #tmp_ig_list_all inv ON Inv.Invoice_group_id = Tig.Invoice_group_id
            GROUP BY Tig.Invoice_group_id;

			DROP TABLE IF EXISTS #tmp_CheckDate;

            SELECT   ig.Invoice_group_id ,
                    MAX(ps.Pay_Date) AS checkDate
            INTO     #tmp_CheckDate
            FROM     #tmp_ig_list ig
                    JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_group_id
                                                    AND ps.Is_Deleted = 0
            GROUP BY ig.Invoice_group_id;

		  DROP TABLE IF EXISTS #coordinator;

		  Select keys.Invoice_Group_Id, CONCAT(sysuser.last_name, ' ', sysuser.first_name) AS clientCoordinatorName
		  INTO #coordinator
		  From #tmp_ig_list keys
		  INNER JOIN CapsPay.pr_Invoice_group ig on keys.invoice_group_id = ig.invoice_group_id and ig.is_deleted=0
		  INNER JOIN CapsPay.Cl_Client cl   ON cl.Client_Id = ig.Client_Id
				                                AND cl.Is_Deleted = 0
		  INNER JOIN CapsPay.Cl_Client_Coordinators co  ON co.Client_Id = cl.Client_Id
				                                AND co.Is_Deleted = 0 and co.coordinator_type = 'M'
		  INNER JOIN CapsPay.Sys_Security_User sysuser ON sysuser.Security_User_Id = co.Coordinator_User_Id
		  AND sysuser.office_id = ig.office_id
			AND sysuser.Is_Deleted = 0
      GROUP BY keys.Invoice_Group_Id,CONCAT(sysuser.last_name, ' ', sysuser.first_name);

		
          --Result
            SELECT          DISTINCT
                    Ofc.Office_id AS Officeid,
                    Ofc.Office_abrev AS Officename,
                    Igbi.Clientname AS Clientname,
                    Ig.Client_id AS Clientid,
                    Igbi.Projectname AS Projectname,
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
                    ISNULL(Ig.Is_ach_debit_approved, 0) AS Isachdebitapproved,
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
                         ELSE NULL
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
					 ig.Invoice_Rpt_Name AS invoiceRptName,
					 ig.Batch_Entry_Rpt_Name AS BatchEntryRpName,
					 ig.Cl_Batch_Entry_Rpt_Name AS ClientBatchEntryRpName,
					 IIF(ig.is_Approved=1,'Approved',
					 CASE
					 WHEN ig.Approval_Status=1
						THEN 'Client Approved'
						WHEN ig.Approval_Status=2
						THEN 'No Approval Required'
						WHEN ig.Approval_Status=3
						THEN 'Invoice Only'
						ELSE '' END ) AS approvalStatus,
					 FORMAT(ig.Check_Print_Date, 'yyyy-MM-dd') AS checkPrintDate,
					 IIF(ISNULL(Is_Auto_Mode,0)=1,'Y','N') AS isAutoMode,
					 ISNULL(coo.clientCoordinatorName,'') AS clientCoordinatorName,
					 ig.Batch_Entry_File_Reference_Id AS batchEntryFileRefId,
					 ig.Cost_Code_File_Reference_Id AS costCodeFileRefId,
					 ausr.User_Id AS Approved_By,
					 ig.Approved_on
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
					LEFT JOIN #coordinator coo ON coo.invoice_group_id = tig.invoice_group_id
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
                    LEFT OUTER JOIN #tmp_ig_batch_invoice igbi ON Igbi.Invoice_group_id = Tig.Invoice_group_id
                    LEFT OUTER JOIN #tmp_ig_batch_type batch_type ON Batch_type.Invoice_group_id = Tig.Invoice_group_id
				    LEFT OUTER JOIN #tmp_ach_ig_notes igachnotes ON Igachnotes.Invoice_group_id = Ig.Invoice_group_id
				    LEFT OUTER JOIN #tmp_CheckDate checkDate ON checkDate.Invoice_group_id = ig.Invoice_group_id
					LEFT OUTER JOIN CapsPay.Sys_Security_User ausr ON ig.Approved_By=ausr.Security_user_id

		  WHERE Ig.Is_deleted = 0 
            ORDER BY FORMAT(Ig.Pay_date, 'yyyy-MM-dd') DESC,
                    Batchlist DESC;


          --Drop Temp tables
            DROP TABLE IF EXISTS #tmp_ig_list;

            DROP TABLE IF EXISTS #tmp_inv_count;

            DROP TABLE IF EXISTS #tmp_tc_count;

            DROP TABLE IF EXISTS #tmp_ig_notes;

            DROP TABLE IF EXISTS #tmp_ig_errors;

            DROP TABLE IF EXISTS #tmp_ig_warnings;

            DROP TABLE IF EXISTS #tmp_ig_chks;

            DROP TABLE IF EXISTS #tmp_ig_net_amount;

            DROP TABLE IF EXISTS #tmp_ig_gross;

            DROP TABLE IF EXISTS #tmp_ig_billing;

            DROP TABLE IF EXISTS #tmp_ig_fringes;

            DROP TABLE IF EXISTS #tmp_ig_batch_invoice;

			DROP TABLE IF EXISTS #batches

			DROP TABLE IF EXISTS #tmp_optimized_for_client_and_batch;

      ---------------------------------------------------
        END TRY

        BEGIN CATCH
            THROW;
        END CATCH;
    END;
