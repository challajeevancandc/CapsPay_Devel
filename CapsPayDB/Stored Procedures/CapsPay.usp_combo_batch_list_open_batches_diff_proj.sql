SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_combo_batch_list_open_batches_diff_proj] (@P_Batch_Id BIGINT)
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      BEGIN Try
          IF @P_Batch_Id IS NULL
            RETURN;

          -- This proc is called by ZzPaBatchCombo to fetch a list of open batches in other projects
          -- which could be targets of a batch-copy
          SELECT     TOP(200) pb.project_id AS projectId,
                              pb.batch_id AS batchId,
                              pb.batch_type AS batchType,
                              --0 AS idEor,
                              concat(pb.batch_id, ' - ', cl.am_customer_num, ' / ', proj.proj_name, ' - ', LEFT(pb.batch_description, 20) + '...') AS batchDescription,
                              pb.batch_status AS batchStatus,
                              cl.client_id AS clientId,
                              cl.client_name AS clientName
          --pb.is_deleted AS deleted,
          --pb.update_count AS updateCount,
          --pb.updated_by AS Updated_By
          FROM       Capspay.Pa_Batch pb
          INNER JOIN Capspay.Pa_Batch pb_orig ON pb_orig.batch_id = @P_Batch_Id
                                                 AND pb.batch_status IN('Open', 'submitted')
                                                 AND pb.batch_type = pb_orig.batch_type
                                                 AND pb.location_id = pb_orig.location_id
                                                 AND pb.work_start_date = pb_orig.work_start_date
                                                 AND pb.project_id != pb_orig.project_id
          INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                AND proj.is_deleted = 0
          INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                             AND cl.is_deleted = 0
          WHERE      pb.is_deleted = 0
                     AND pb.is_internal_use = 1
          ORDER      BY
            pb.batch_id DESC
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END





GO
