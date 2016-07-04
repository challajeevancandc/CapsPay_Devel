SET Quoted_identifier ON

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[usp_consolidate_batch_list] (@P_Eor_Id                 TINYINT,
                                                         @P_Batch_Id               BIGINT,
                                                         @P_Office_Id              TINYINT,
                                                         @P_Client_Id              INT,
                                                         @P_Project_Id             INT,
                                                         @P_Parent_Client_Id       INT,
                                                         @P_Client_Billing_Pool_Id SMALLINT,
                                                         @P_User_Id                INT,
                                                         @P_Batch_Due_Date_From    DATE,
                                                         @P_Batch_Due_Date_To      DATE,
                                                         @P_Pageoffset             SMALLINT,
                                                         @P_Pagelimit              SMALLINT)
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

  /*Consolidate Approved Batches List*/
      --Filter batch_list
      IF(@P_Pageoffset IS NULL
         AND @P_Pagelimit IS NULL)
        BEGIN
            SELECT     COUNT(DISTINCT Pb.batch_id) AS Total_rows
            FROM       Capspay.Pa_Batch pb
            INNER JOIN Capspay.Ax_Office ofc ON Ofc.office_id = Pb.office_id
                                                AND Ofc.is_deleted = 0
            INNER JOIN Capspay.Cl_Project proj ON Pb.project_id = Proj.project_id
                                                  AND Proj.is_deleted = 0
            INNER JOIN Capspay.Cl_Client cl ON Proj.client_id = Cl.client_id
                                               AND Cl.is_deleted = 0
            LEFT JOIN  Capspay.Cl_Client cl_parent ON Cl_parent.client_id = Cl.client_parent_id
                                                      AND Cl_parent.is_deleted = 0
            LEFT JOIN  Capspay.Cl_Client_Billing_Pool billPool ON Billpool.client_billing_pool_id = Cl.client_billing_pool_id
                                                                  AND Billpool.is_deleted = 0
            WHERE      Pb.is_deleted = 0
                       AND Cl.eor_id = @P_Eor_Id
                       AND Pb.batch_status = 'Approved'
                       AND (@P_Client_Id IS NULL
                             OR Proj.client_id = @P_Client_Id)
                       AND (@P_Office_Id IS NULL
                             OR Pb.invoice_office_id = @P_Office_Id)
                       AND (@P_Project_Id IS NULL
                             OR Pb.project_id = @P_Project_Id)
                       AND (@P_Parent_Client_Id IS NULL
                             OR Cl.client_parent_id = @P_Parent_Client_Id)
                       AND (@P_Client_Billing_Pool_Id IS NULL
                             OR Cl.client_billing_pool_id = @P_Client_Billing_Pool_Id)
                       AND (@P_User_Id IS NULL
                             OR @P_User_Id = Pb.updated_by)
                       AND (@P_Batch_Due_Date_From IS NULL
                             OR Pb.due_date BETWEEN @P_Batch_Due_Date_From AND @P_Batch_Due_Date_To)
        END
      ELSE
        BEGIN
            WITH Batch_list(clientname, clientid, projectname, projectid, batchid, batchtype, batchdescription, batchstatus, workstartdate, officeid, officeinvoiceid, officename, clientparentid,
                 clientparentname,
                 clientbillingpoolid, billingpoolname, updatecount, wagebaseperclient)
                 AS (SELECT     DISTINCT
                                Cl.client_name AS Clientname,
                                Cl.client_id AS Clientid,
                                Proj.proj_name AS Projectname,
                                Proj.project_id AS Projectid,
                                Pb.batch_id AS Batchid,
                                Pb.batch_type AS Batchtype,
                                Pb.batch_description AS Batchdescription,
                                Pb.batch_status AS Batchstatus,
                                format(Pb.work_start_date, 'MM/dd/yyyy') AS Workstartdate,
                                Pb.office_id AS Officeid,
                                isnull(Pb.invoice_office_id, Pb.office_id) AS Officeinvoiceid,
                                Ofc.office_abrev AS Officename,
                                Cl.client_parent_id AS Clientparentid,
                                concat(Cl_parent.client_name, ' - ', Cl_parent.am_customer_num) AS Clientparentname,
                                Cl.client_billing_pool_id AS Clientbillingpoolid,
                                Billpool.pool_name AS Billingpoolname,
                                Pb.update_count AS Updatecount,
                                Cl.is_wage_base_per_client AS Wagebaseperclient
                     FROM       Capspay.Pa_Batch pb
                     INNER JOIN Capspay.Ax_Office ofc ON Ofc.office_id = Pb.office_id
                                                         AND Ofc.is_deleted = 0
                     INNER JOIN Capspay.Cl_Project proj ON Pb.project_id = Proj.project_id
                                                           AND Proj.is_deleted = 0
                     INNER JOIN Capspay.Cl_Client cl ON Proj.client_id = Cl.client_id
                                                        AND Cl.is_deleted = 0
                     LEFT JOIN  Capspay.Cl_Client cl_parent ON Cl_parent.client_id = Cl.client_parent_id
                                                               AND Cl_parent.is_deleted = 0
                     LEFT JOIN  Capspay.Cl_Client_Billing_Pool billPool ON Billpool.client_billing_pool_id = Cl.client_billing_pool_id
                                                                           AND Billpool.is_deleted = 0
                     WHERE      Pb.is_deleted = 0
                                AND Cl.eor_id = @P_Eor_Id
                                AND Pb.batch_status = 'Approved'
                                AND (@P_Client_Id IS NULL
                                      OR Proj.client_id = @P_Client_Id)
                                AND (@P_Office_Id IS NULL
                                      OR Pb.invoice_office_id = @P_Office_Id)
                                AND (@P_Project_Id IS NULL
                                      OR Pb.project_id = @P_Project_Id)
                                AND (@P_Parent_Client_Id IS NULL
                                      OR Cl.client_parent_id = @P_Parent_Client_Id)
                                AND (@P_Client_Billing_Pool_Id IS NULL
                                      OR Cl.client_billing_pool_id = @P_Client_Billing_Pool_Id)
                                AND (@P_User_Id IS NULL
                                      OR @P_User_Id = Pb.updated_by)
                                AND (@P_Batch_Due_Date_From IS NULL
                                      OR Pb.due_date BETWEEN @P_Batch_Due_Date_From AND @P_Batch_Due_Date_To)
                    ORDER BY Clientname,Projectname,Batchid DESC Offset @P_Pageoffset Rows FETCH Next @P_Pagelimit  Rows ONLY
                    ),
                 --batch tc count
                 Appr_batch_tc_count(batch_id, tc_count)
                 AS (SELECT     Tch.batch_id,
                                COUNT(*) AS Tc_count
                     FROM       Batch_list pb
                     INNER JOIN Capspay.Tc_Timecard_Header tch ON Pb.batchid = Tch.batch_id
                                                                  AND Tch.is_deleted = 0
                     GROUP      BY
                      Tch.batch_id),
                 --batch notes count
                 Batch_notes_count(batch_id, nt_count)
                 AS (SELECT     parent_key AS Batch_id,
                                COUNT(*) AS Notes
                     FROM       Batch_list pb
                     INNER JOIN Capspay.Su_Text txt ON Pb.batchid = Txt.parent_key
                                                       AND Txt.is_deleted = 0
                                                       AND Txt.parent_table = 'BAT'
                     GROUP      BY
                      parent_key)
            --Result
            SELECT          Bl.*,
                            isnull(Atc.tc_count, 0) AS Nooftimecards,
                            isnull(Bnc.nt_count, 0) AS Notes
            FROM            Batch_list bl
            LEFT OUTER JOIN Appr_batch_tc_count atc ON Atc.batch_id = Bl.batchid
            LEFT OUTER JOIN Batch_notes_count bnc ON Bnc.batch_id = Bl.batchid
        END
  END

Go 
