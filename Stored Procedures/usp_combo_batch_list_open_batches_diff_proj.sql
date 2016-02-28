DROP PROCEDURE [CapsPay].[usp_combo_batch_list_open_batches_diff_proj]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [CapsPay].[usp_combo_batch_list_open_batches_diff_proj] (@p_batch_id BIGINT)
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      BEGIN TRY
          IF @p_batch_id IS NULL
            RETURN;

          -- This proc is called by ZzPaBatchCombo to fetch a list of open batches in other projects
          -- which could be targets of a batch-copy
          SELECT     TOP(200) pb.project_id AS projectId,
                              pb.batch_id AS batchId,
                              pb.batch_type AS batchType,
                              --0 AS idEor,
                              CONCAT(pb.batch_id, ' - ', cl.am_customer_num, ' / ', proj.proj_name, ' - ', LEFT(pb.batch_description, 20) + '...') AS batchDescription,
						pb.Batch_Status AS batchStatus,
						cl.Client_Id AS clientId,
						cl.Client_Name AS clientName
                              --pb.is_deleted AS deleted,
                              --pb.update_count AS updateCount,
                              --pb.updated_by AS Updated_By
          FROM       CapsPay.pa_batch pb
          INNER JOIN CapsPay.pa_batch pb_orig ON pb_orig.batch_id = @p_batch_id
                                                 AND pb.batch_status IN('Open', 'submitted')
                                                 AND pb.batch_type = pb_orig.batch_type
                                                 AND pb.location_id = pb_orig.Location_Id
                                                 AND pb.work_start_date = pb_orig.work_start_date
                                                 AND pb.project_id != pb_orig.project_id
          INNER JOIN CapsPay.cl_project proj ON pb.project_id = proj.project_id
                                                AND proj.is_deleted = 0
          INNER JOIN CapsPay.cl_client cl ON proj.client_id = cl.client_id
                                             AND cl.is_deleted = 0
          WHERE      pb.is_deleted = 0
                     AND pb.is_internal_use = 1
          ORDER      BY
            pb.batch_id DESC
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END



GO


