DROP PROCEDURE CapsPay.usp_consolidate_batch_list

GO

CREATE PROCEDURE CapsPay.usp_consolidate_batch_list (@p_Eor_Id                 TINYINT,
                                                     @p_batch_id               BIGINT,
                                                     @p_Office_id              TINYINT,
                                                     @p_Client_id              INT,
                                                     @p_Project_id             INT,
                                                     @p_Parent_Client_id       INT,
                                                     @p_Client_Billing_Pool_Id SMALLINT,
                                                     @p_User_id                INT,
                                                     @p_batch_due_Date_From    DATE,
                                                     @p_batch_due_Date_To      DATE,
                                                     @p_PageOffset             SMALLINT,
                                                     @p_PageLimit              SMALLINT)
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

  /*Consolidate Approved Batches List*/
      --Filter batch_list
      IF(@p_PageOffset IS NULL
         AND @p_PageLimit IS NULL)
        BEGIN
            SELECT     COUNT(DISTINCT pb.batch_id) AS total_rows
            FROM       CapsPay.pa_batch pb
            INNER JOIN CapsPay.ax_office ofc ON ofc.office_id = pb.office_id
                                                AND ofc.is_deleted = 0
            INNER JOIN CapsPay.cl_project proj ON pb.project_id = proj.project_id
                                                  AND proj.is_deleted = 0
            INNER JOIN CapsPay.cl_client cl ON proj.client_id = cl.client_id
                                               AND cl.is_deleted = 0
            LEFT JOIN  CapsPay.cl_client cl_parent ON cl_parent.client_id = cl.client_parent_id
                                                      AND cl_parent.is_deleted = 0
            LEFT JOIN  CapsPay.cl_client_billing_pool billPool ON billPool.client_billing_pool_id = cl.client_billing_pool_id
                                                                  AND billPool.is_deleted = 0
            WHERE      pb.is_deleted = 0
                       AND cl.eor_id = @p_Eor_Id
                       AND pb.batch_status = 'Approved'
                       AND (@p_Client_id IS NULL
                             OR proj.client_id = @p_Client_id)
                       AND (@p_Office_id IS NULL
                             OR pb.invoice_office_id = @p_Office_id)
                       AND (@p_Project_id IS NULL
                             OR pb.project_id = @p_Project_id)
                       AND (@p_Parent_Client_id IS NULL
                             OR cl.client_parent_id = @p_Parent_Client_id)
                       AND (@p_Client_Billing_Pool_Id IS NULL
                             OR cl.client_billing_pool_id = @p_Client_Billing_Pool_Id)
                       AND (@p_User_id IS NULL
                             OR @p_User_id = pb.updated_by)
                       AND (@p_batch_due_Date_From IS NULL
                             OR pb.due_date BETWEEN @p_batch_due_Date_From AND @p_batch_due_Date_To)
        END
      ELSE
        BEGIN
            WITH batch_list(clientname, clientid, projectname, projectid, batchid, batchtype, batchdescription, batchstatus, workstartdate, officeid, officeinvoiceid, officename, clientparentid,
                 clientparentname,
                 clientbillingpoolid, billingpoolname, updatecount, wagebaseperclient)
                 AS (SELECT     DISTINCT
                                cl.client_name AS clientName,
                                cl.client_id AS clientId,
                                proj.proj_name AS projectName,
                                proj.project_id AS projectId,
                                pb.batch_id AS batchId,
                                pb.batch_type AS batchType,
                                pb.batch_description AS batchDescription,
                                pb.batch_status AS batchStatus,
                                format(pb.work_start_date, 'MM/dd/yyyy') AS workStartDate,
                                pb.office_id AS officeId,
                                isnull(pb.invoice_office_id, pb.office_id) AS officeInvoiceId,
                                ofc.office_abrev AS officeName,
                                cl.client_parent_id AS clientParentId,
                                concat(cl_parent.client_name, ' - ', cl_parent.am_customer_num) AS clientParentName,
                                cl.client_billing_pool_id AS clientBillingPoolId,
                                billPool.pool_name AS billingPoolName,
                                pb.update_count AS updateCount,
                                cl.is_wage_base_per_client AS wageBasePerClient
                     FROM       CapsPay.pa_batch pb
                     INNER JOIN CapsPay.ax_office ofc ON ofc.office_id = pb.office_id
                                                         AND ofc.is_deleted = 0
                     INNER JOIN CapsPay.cl_project proj ON pb.project_id = proj.project_id
                                                           AND proj.is_deleted = 0
                     INNER JOIN CapsPay.cl_client cl ON proj.client_id = cl.client_id
                                                        AND cl.is_deleted = 0
                     LEFT JOIN  CapsPay.cl_client cl_parent ON cl_parent.client_id = cl.client_parent_id
                                                               AND cl_parent.is_deleted = 0
                     LEFT JOIN  CapsPay.cl_client_billing_pool billPool ON billPool.client_billing_pool_id = cl.client_billing_pool_id
                                                                           AND billPool.is_deleted = 0
                     WHERE      pb.is_deleted = 0
                                AND cl.eor_id = @p_Eor_Id
                                AND pb.batch_status = 'Approved'
                                AND (@p_Client_id IS NULL
                                      OR proj.client_id = @p_Client_id)
                                AND (@p_Office_id IS NULL
                                      OR pb.invoice_office_id = @p_Office_id)
                                AND (@p_Project_id IS NULL
                                      OR pb.project_id = @p_Project_id)
                                AND (@p_Parent_Client_id IS NULL
                                      OR cl.client_parent_id = @p_Parent_Client_id)
                                AND (@p_Client_Billing_Pool_Id IS NULL
                                      OR cl.client_billing_pool_id = @p_Client_Billing_Pool_Id)
                                AND (@p_User_id IS NULL
                                      OR @p_User_id = pb.updated_by)
                                AND (@p_batch_due_Date_From IS NULL
                                      OR pb.due_date BETWEEN @p_batch_due_Date_From AND @p_batch_due_Date_To)
                    ORDER BY clientName,projectName,batchId DESC OFFSET @p_PageOffset ROWS FETCH NEXT @p_PageLimit  ROWS ONLY),
                 --batch tc count
                 appr_batch_tc_count(batch_id, tc_count)
                 AS (SELECT     tch.batch_id,
                                COUNT(*) AS tc_count
                     FROM       batch_list pb
                     INNER JOIN CapsPay.tc_timecard_header tch ON pb.batchid = tch.batch_id
                                                                  AND tch.is_deleted = 0
                     GROUP      BY
                      tch.batch_id),
                 --batch notes count
                 batch_notes_count(batch_id, nt_count)
                 AS (SELECT     parent_key AS batch_id,
                                COUNT(*) AS notes
                     FROM       batch_list pb
                     INNER JOIN CapsPay.su_text txt ON pb.batchid = txt.parent_key
                                                       AND txt.is_deleted = 0
                                                       AND txt.parent_table = 'BAT'
                     GROUP      BY
                      parent_key)
            --Result
            SELECT          bl.*,
                            isnull(atc.tc_count, 0) AS noOfTimecards,
                            isnull(bnc.nt_count, 0) AS notes
            FROM            batch_list bl
            LEFT OUTER JOIN appr_batch_tc_count atc ON atc.batch_id = bl.batchid
            LEFT OUTER JOIN batch_notes_count bnc ON bnc.batch_id = bl.batchid
        END
  END

GO 
