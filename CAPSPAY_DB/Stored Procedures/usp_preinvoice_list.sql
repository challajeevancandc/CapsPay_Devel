SET Quoted_identifier ON

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[usp_preinvoice_list] (@P_Eor_Id           TINYINT,
                                                  @P_Invoice_Group_Id BIGINT,
                                                  @P_Invoice_Num      BIGINT,
                                                  @P_Batch_Id         BIGINT,
                                                  @P_Office_Id        TINYINT,
                                                  @P_Client_Id        INT,
                                                  @P_Project_Id       INT,
                                                  @P_Batch_Type		VARCHAR(15),
                                                  @P_Ig_Status        VARCHAR(15),
                                                  @P_User_Id          INT,
                                                  @P_Pay_Date_From    DATE,
                                                  @P_Pay_Date_To      DATE,
                                                  @P_Pageoffset       SMALLINT,
                                                  @P_Pagelimit        SMALLINT)
AS
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
      /*Usage: Pre-Invoice/Audit Screen in the Main App*/
      BEGIN Try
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
               Invoice_group_id BIGINT
            )

          IF(@P_Pageoffset IS NULL
             AND @P_Pagelimit IS NULL) --For Pagination total rows count
            BEGIN
                INSERT INTO #tmp_ig_list
                SELECT     DISTINCT
                           Ig.Invoice_group_id
                FROM       Capspay.Pr_invoice_group ig
                INNER JOIN Capspay.Pr_invoice inv ON Inv.Invoice_group_id = Ig.Invoice_group_id
                                                     AND Inv.Is_deleted = 0
                INNER JOIN Capspay.Pa_batch pb ON Pb.Invoice_id = Inv.Invoice_id
                                                  AND Pb.Is_deleted = 0
                INNER JOIN Capspay.Cl_project proj ON Proj.Project_id = Pb.Project_id
                                                      AND Proj.Is_deleted = 0
                INNER JOIN Capspay.Cl_client cl ON Cl.Client_id = Proj.Client_id
                                                   AND Cl.Is_deleted = 0
                WHERE      Ig.Is_deleted = 0
                           AND Cl.Eor_id = @P_Eor_Id
                           AND Ig.Is_finalized = 0
                           AND Pb.Batch_status IN ('Invoiced', 'Pre-Invoiced')
                           AND (@P_Batch_Id IS NULL
                                 OR Pb.Batch_id = @P_Batch_Id)
                           AND (@P_Invoice_Num IS NULL
                                 OR Inv.Invoice_num = @P_Invoice_Num)
                           AND (@P_Invoice_Group_Id IS NULL
                                 OR Ig.Invoice_group_id = @P_Invoice_Group_Id)
                           AND (@P_Client_Id IS NULL
                                 OR Cl.Client_id = @P_Client_Id)
                           AND (@P_Project_Id IS NULL
                                 OR Proj.Project_id = @P_Project_Id)
                           AND Ig.Is_sent_to_accounting = 0
                           AND (@P_Office_Id IS NULL
                                 OR isnull(Ig.Invoice_office_id, Ig.Office_id) = @P_Office_Id)
                           AND (@P_User_Id IS NULL
                                 OR Ig.Updated_by = @P_User_Id)
                           AND (@P_Pay_Date_From IS NULL
                                 OR Ig.Pay_date BETWEEN @P_Pay_Date_From AND @P_Pay_Date_To)
                           AND (@P_Ig_Status IS NULL
                                 OR Ig.[Status] =
                                    @P_Ig_Status)
                           AND (@P_Batch_Type IS NULL
                                 OR Pb.Batch_type = @P_Batch_Type)

                SELECT COUNT(*) AS Total_rows
                FROM   #tmp_ig_list
            END
          ELSE
            BEGIN
                INSERT INTO #tmp_ig_list
                SELECT     DISTINCT
                           Ig.Invoice_group_id
                FROM       Capspay.Pr_invoice_group ig
                INNER JOIN Capspay.Pr_invoice inv ON Inv.Invoice_group_id = Ig.Invoice_group_id
                                                     AND Inv.Is_deleted = 0
                INNER JOIN Capspay.Pa_batch pb ON Pb.Invoice_id = Inv.Invoice_id
                                                  AND Pb.Is_deleted = 0
                INNER JOIN Capspay.Cl_project proj ON Proj.Project_id = Pb.Project_id
                                                      AND Proj.Is_deleted = 0
                INNER JOIN Capspay.Cl_client cl ON Cl.Client_id = Proj.Client_id
                                                   AND Cl.Is_deleted = 0
                WHERE      Ig.Is_deleted = 0
                           AND Cl.Eor_id = @P_Eor_Id
                           AND Ig.Is_finalized = 0
                           AND Pb.Batch_status IN ('Invoiced', 'Pre-Invoiced')
                           AND (@P_Batch_Id IS NULL
                                 OR Pb.Batch_id = @P_Batch_Id)
                           AND (@P_Invoice_Num IS NULL
                                 OR Inv.Invoice_num = @P_Invoice_Num)
                           AND (@P_Invoice_Group_Id IS NULL
                                 OR Ig.Invoice_group_id = @P_Invoice_Group_Id)
                           AND (@P_Client_Id IS NULL
                                 OR Cl.Client_id = @P_Client_Id)
                           AND (@P_Project_Id IS NULL
                                 OR Proj.Project_id = @P_Project_Id)
                           AND Ig.Is_sent_to_accounting = 0
                           AND (@P_Office_Id IS NULL
                                 OR isnull(Ig.Invoice_office_id, Ig.Office_id) = @P_Office_Id)
                           AND (@P_User_Id IS NULL
                                 OR Ig.Updated_by = @P_User_Id)
                           AND (@P_Pay_Date_From IS NULL
                                 OR Ig.Pay_date BETWEEN @P_Pay_Date_From AND @P_Pay_Date_To)
                           AND (@P_Ig_Status IS NULL
                                 OR Ig.[Status] =
                                    @P_Ig_Status)
                           AND (@P_Batch_Type IS NULL
                                 OR Pb.Batch_type = @P_Batch_Type)
                ORDER BY Ig.Invoice_group_id DESC Offset @P_Pageoffset Rows FETCH Next @P_Pagelimit Rows Only

                CREATE INDEX Ix_tmp_ig_list
                  ON #tmp_ig_list(Invoice_group_id)

                --Number of Invoices By Invoice Group
                SELECT     Inv.Invoice_group_id,
                           COUNT(Inv.Invoice_id) AS Num_of_invoices
                INTO       #tmp_inv_count
                FROM       Capspay.Pr_invoice inv
                INNER JOIN #tmp_ig_list tig ON Tig.Invoice_group_id = Inv.Invoice_group_id
                WHERE      Inv.Is_deleted = 0
                GROUP      BY
                  Inv.Invoice_group_id

                CREATE INDEX Ix_tmp_inv_count
                  ON #tmp_inv_count(Invoice_group_id) Include(Num_of_invoices)

                --Number of Timecards By Invoice Group
                SELECT     Inv.Invoice_group_id,
                           COUNT(Tch.Timecard_header_id) AS Num_of_tc
                INTO       #tmp_tc_count
                FROM       Capspay.Pr_invoice inv
                INNER JOIN #tmp_ig_list tig ON Tig.Invoice_group_id = Inv.Invoice_group_id
                INNER JOIN Capspay.Pa_batch pb ON Pb.Invoice_id = Inv.Invoice_id
                                                  AND Pb.Is_deleted = 0
                INNER JOIN Capspay.Tc_timecard_header tch ON Tch.Batch_id = Pb.Batch_id
                                                             AND Tch.Is_deleted = 0
                WHERE      Inv.Is_deleted = 0
                GROUP      BY
                  Inv.Invoice_group_id

                CREATE INDEX Ix_tmp_tc_count
                  ON #tmp_tc_count(Invoice_group_id) Include(Num_of_tc)

                --Invoice Group Notes
                SELECT     Tig.Invoice_group_id,
                           COUNT(Tx.Text_id) AS Num_of_notes
                INTO       #tmp_ig_notes
                FROM       #tmp_ig_list tig
                INNER JOIN Capspay.Su_text tx ON Tig.Invoice_group_id = Tx.Parent_key
                                                 AND Tx.Parent_table = 'INVG'
                                                 AND Tx.Is_deleted = 0
                GROUP      BY
                  Tig.Invoice_group_id

                CREATE INDEX Ix_tmp_ig_notes
                  ON #tmp_ig_notes(Invoice_group_id) Include(Num_of_notes)

                --Invoice Group Errors
                SELECT     Tig.Invoice_group_id,
                           COUNT(Inv_msg.Invoice_messages_id) AS Num_of_errors
                INTO       #tmp_ig_errors
                FROM       #tmp_ig_list tig
                INNER JOIN Capspay.Pr_invoice_messages inv_msg ON Tig.Invoice_group_id = Inv_msg.Invoice_group_id
                                                                  AND Inv_msg.Is_deleted = 0
                                                                  AND Inv_msg.Severity = 'E'
                GROUP      BY
                  Tig.Invoice_group_id

                CREATE INDEX Ix_tmp_ig_errors
                  ON #tmp_ig_errors(Invoice_group_id) Include(Num_of_errors)

                --Invoice Group Warnings
                SELECT     Tig.Invoice_group_id,
                           COUNT(Inv_msg.Invoice_messages_id) AS Num_of_warnings
                INTO       #tmp_ig_warnings
                FROM       #tmp_ig_list tig
                INNER JOIN Capspay.Pr_invoice_messages inv_msg ON Tig.Invoice_group_id = Inv_msg.Invoice_group_id
                                                                  AND Inv_msg.Is_deleted = 0
                                                                  AND Inv_msg.Severity = 'W'
                GROUP      BY
                  Tig.Invoice_group_id

                CREATE INDEX Ix_tmp_ig_warnings
                  ON #tmp_ig_warnings(Invoice_group_id) Include(Num_of_warnings)

                --Batch and invoice List By Invoice Group
                SELECT Tig.Invoice_group_id,
                       STUFF((SELECT DISTINCT
                                     concat(',', Pb.Batch_id)
                              FROM   Capspay.Pa_batch pb
                              JOIN   Capspay.Pr_invoice inv ON Inv.Invoice_id = Pb.Invoice_id
                                                               AND Inv.Is_deleted = 0
                              WHERE  Inv.Invoice_group_id = Tig.Invoice_group_id
                                     AND Pb.Is_deleted = 0
                              FOR Xml Path('')), 1, 1, '') AS Batchlist,
                       STUFF((SELECT DISTINCT
                                     concat(',', Inv.Invoice_num)
                              FROM   Capspay.Pr_invoice inv
                              WHERE  Inv.Invoice_group_id = Tig.Invoice_group_id
                                     AND Inv.Is_deleted = 0
                              FOR Xml Path('')), 1, 1, '') AS Invoicelist,
                       STUFF((SELECT     DISTINCT
                                         concat(',', Cl.Client_id)
                              FROM       Capspay.Cl_client cl
                              INNER JOIN Capspay.Cl_project proj ON Proj.Client_id = Cl.Client_id
                                                                    AND Proj.Is_deleted = 0
                              INNER JOIN Capspay.Pa_batch pb ON Pb.Project_id = Proj.Project_id
                                                                AND Pb.Is_deleted = 0
                              INNER JOIN Capspay.Pr_invoice inv ON Inv.Invoice_id = Pb.Invoice_id
                                                                   AND Inv.Is_deleted = 0
                              WHERE      Inv.Invoice_group_id = Tig.Invoice_group_id
                                         AND Inv.Is_deleted = 0
                              FOR Xml Path('')), 1, 1, '') AS Clientids,
                       STUFF((SELECT     DISTINCT
                                         concat(Proj.Project_id, ',')
                              FROM       Capspay.Cl_project proj
                              INNER JOIN Capspay.Pa_batch pb ON Pb.Project_id = Proj.Project_id
                                                                AND Pb.Is_deleted = 0
                              INNER JOIN Capspay.Pr_invoice inv ON Inv.Invoice_id = Pb.Invoice_id
                                                                   AND Inv.Is_deleted = 0
                              WHERE      Inv.Invoice_group_id = Tig.Invoice_group_id
                                         AND Inv.Is_deleted = 0
                              FOR Xml Path('')), 1, 1, '') AS Projectids,
                       STUFF((SELECT     DISTINCT
                                         concat(Cl.Client_name, ',')
                              FROM       Capspay.Cl_client cl
                              INNER JOIN Capspay.Cl_project proj ON Proj.Client_id = Cl.Client_id
                                                                    AND Proj.Is_deleted = 0
                              INNER JOIN Capspay.Pa_batch pb ON Pb.Project_id = Proj.Project_id
                                                                AND Pb.Is_deleted = 0
                              INNER JOIN Capspay.Pr_invoice inv ON Inv.Invoice_id = Pb.Invoice_id
                                                                   AND Inv.Is_deleted = 0
                              WHERE      Inv.Invoice_group_id = Tig.Invoice_group_id
                                         AND Inv.Is_deleted = 0
                              FOR Xml Path(''), Type).value('.', 'NVARCHAR(MAX)'), 1, 0, '') AS Clientname,
                       STUFF((SELECT     DISTINCT
                                         concat(Proj.Proj_name, ',')
                              FROM       Capspay.Cl_project proj
                              INNER JOIN Capspay.Pa_batch pb ON Pb.Project_id = Proj.Project_id
                                                                AND Pb.Is_deleted = 0
                              INNER JOIN Capspay.Pr_invoice inv ON Inv.Invoice_id = Pb.Invoice_id
                                                                   AND Inv.Is_deleted = 0
                              WHERE      Inv.Invoice_group_id = Tig.Invoice_group_id
                                         AND Inv.Is_deleted = 0
                              FOR Xml Path(''), Type).value('.', 'NVARCHAR(MAX)'), 1, 0, '') AS Projectname
                INTO   #tmp_ig_batch_invoice
                FROM   #tmp_ig_list tig
                GROUP  BY
                  Tig.Invoice_group_id

                --Result
                SELECT          Ofc.Office_id AS Officeid,
                                Ofc.Office_abrev AS Officename,
                                LEFT(Igbi.Clientname,LEN(Igbi.Clientname)-1) AS Clientname,
                                Ig.Client_id AS Clientid,
						  Igbi.Clientids AS Clientids,
                                LEFT(Igbi.Projectname,LEN(Igbi.Projectname)-1) AS Projectname,
						  Ig.Project_id AS Projectid,
						  Igbi.Projectids AS Projectids,
                                Ig.Invoice_group_id AS Invoicegroupid,
                                Igbi.Invoicelist AS Invoicelist,
                                CASE
                                  WHEN Pb.Batch_type = 'Adjustment' THEN
                                    concat(CONVERT(VARCHAR, Pb.Batch_id), '*')
                                  ELSE
                                    Igbi.Batchlist
                                END AS Batchlist,
                                Ig.Status AS Invoicegroupstatus,
                                format(Ig.Due_date, 'yyyy-MM-dd') AS Duedate,
                                format(Ig.Pay_date, 'yyyy-MM-dd') AS Paydate,
                                isnull(Tinvc.Num_of_invoices, 0) AS Numberofinvoices,
                                isnull(Ttc.Num_of_tc, 0) AS Numberoftimecards,
                                isnull(Tin.Num_of_notes, 0) AS Notes,
                                Ig.Update_count AS Updatecount,
                                CASE
                                  WHEN Pb.Batch_type = 'Adjustment'
                                        OR Pb.Batch_type = 'Reissue-Checks' THEN
                                    1
                                  ELSE
                                    0
                                END AS Isadjustment,
                                Usr.[user_id] AS Userid,
                                Tie.Num_of_errors AS Errors,
                                Tiw.Num_of_warnings AS Warnings,
                                Ig.Is_check_reissue AS Ischeckreissue
                FROM            #tmp_ig_list tig
                INNER JOIN      Capspay.Pr_invoice_group ig ON Tig.Invoice_group_id = Ig.Invoice_group_id
                                                               AND Ig.Is_deleted = 0
                INNER JOIN      Capspay.Pr_invoice inv ON Inv.Invoice_group_id = Ig.Invoice_group_id
                                                          AND Inv.Is_deleted = 0
                INNER JOIN      Capspay.Pa_batch pb ON Pb.Invoice_id = Inv.Invoice_id
                                                       AND Pb.Is_deleted = 0
                INNER JOIN      Capspay.Cl_project proj ON Proj.Project_id = Pb.Project_id
                                                           AND Proj.Is_deleted = 0
                INNER JOIN      Capspay.Cl_client cl ON Cl.Client_id = Proj.Client_id
                                                        AND Cl.Is_deleted = 0
                INNER JOIN      Capspay.Ax_office ofc ON Ofc.Office_id = isnull(Ig.Invoice_office_id, Ig.Office_id)
                LEFT OUTER JOIN Capspay.Sys_security_user usr ON Usr.Security_user_id = Ig.Updated_by
                LEFT OUTER JOIN #tmp_inv_count tinvc ON Tinvc.Invoice_group_id = Ig.Invoice_group_id
                LEFT OUTER JOIN #tmp_tc_count ttc ON Ttc.Invoice_group_id = Ig.Invoice_group_id
                LEFT OUTER JOIN #tmp_ig_notes tin ON Tin.Invoice_group_id = Inv.Invoice_group_id
                LEFT OUTER JOIN #tmp_ig_errors tie ON Tie.Invoice_group_id = Ig.Invoice_group_id
                LEFT OUTER JOIN #tmp_ig_warnings tiw ON Tiw.Invoice_group_id = Ig.Invoice_group_id
			 LEFT OUTER JOIN #tmp_ig_batch_invoice igbi ON Igbi.Invoice_group_id = Tig.Invoice_group_id
                WHERE           Ig.Is_deleted = 0
                ORDER           BY
                  Ig.Invoice_group_id,
                  Cl.Client_name,
                  Proj.Proj_name,
                  Pb.Batch_id DESC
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
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END
Go 
