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
      WITH batch_list(client_name, client_id, proj_name, project_id, batch_id, batch_type, batch_description, batch_status, workstartdate, office_id, idofficeinvoice, office_abrev, client_parent_id,
           clientparentname, client_billing_pool_id, pool_name, update_count, is_wage_base_per_client)
           AS (SELECT     DISTINCT
                          cl.client_name,
                          cl.client_id,
                          proj.proj_name,
                          proj.project_id,
                          pb.batch_id,
                          pb.batch_type,
                          pb.batch_description,
                          pb.batch_status,
                          format(pb.work_start_date, 'MM/dd/yyyy') AS workStartDate,
                          pb.office_id,
                          isnull(pb.invoice_office_id, pb.office_id) AS idofficeInvoice,
                          ofc.office_abrev,
                          cl.client_parent_id,
                          concat(cl_parent.client_name, ' - ', cl_parent.am_customer_num) AS clientParentName,
                          cl.client_billing_pool_id,
                          billPool.pool_name,
                          pb.update_count,
                          cl.is_wage_base_per_client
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
                          AND @p_batch_due_Date_From IS NULL
                           OR pb.due_date BETWEEN @p_batch_due_Date_From AND @p_batch_due_Date_To
			ORDER BY client_name,proj_name,batch_id DESC OFFSET @p_PageOffset ROWS FETCH NEXT @p_PageLimit  ROWS ONLY),
           --batch tc count
           appr_batch_tc_count(batch_id, tc_count)
           AS (SELECT     tch.batch_id,
                          COUNT(*) AS tc_count
               FROM       batch_list pb
               INNER JOIN CapsPay.tc_timecard_header tch ON pb.batch_id = tch.batch_id
                                                            AND tch.is_deleted = 0
               GROUP      BY
                tch.batch_id),
           --batch notes count
           batch_notes_count(batch_id, nt_count)
           AS (SELECT     parent_key AS batch_id,
                          COUNT(*) AS notes
               FROM       batch_list pb
               INNER JOIN CapsPay.su_text txt ON pb.batch_id = txt.parent_key
                                                 AND txt.is_deleted = 0
                                                 AND txt.parent_table = 'BAT'
               GROUP      BY
                parent_key)
      --Result
      SELECT          bl.*,
                      isnull(atc.tc_count, 0) AS numCards,
                      isnull(bnc.nt_count, 0) AS notes
      FROM            batch_list bl
      LEFT OUTER JOIN appr_batch_tc_count atc ON atc.batch_id = bl.batch_id
      LEFT OUTER JOIN batch_notes_count bnc ON bnc.batch_id = bl.batch_id
  END
  GO