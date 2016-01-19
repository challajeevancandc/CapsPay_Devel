DROP PROCEDURE [CapsPay].[usp_insert_fee_batch]

GO

CREATE PROCEDURE [CapsPay].[usp_insert_fee_batch] @p_Batch_Id INT,
                                                  @p_User_Id  INT
AS
  BEGIN
      SET NOCOUNT ON;

      BEGIN TRY
          IF @p_Batch_Id IS NULL
            RETURN

          BEGIN TRANSACTION

          --  copy project batch fees to batch fee table
          IF OBJECT_ID('tempdb..#tmp_batch_fees') IS NOT NULL
            DROP TABLE #tmp_batch_fees

          SELECT     batch_id,
                     fee_type_id,
                     contract_id,
                     union_local_id,
                     is_flat_fee_for_batch,
                     is_default,
                     rate,
                     amount,
                     min_invoice_amt,
                     min_person_invoice_amt,
                     cap_person_invoice_amt,
                     min_person_day_invoice_amt,
                     cap_person_day_invoice_amt,
                     min_person_period_invoice_amt,
                     cap_person_period_invoice_amt,
                     cap_total_invoice_amt,
                     tk1_val,
                     tk2_val,
                     tk3_val,
                     tk4_val,
                     tk5_val,
                     tk6_val,
                     tk7_val,
                     tk8_val,
                     tk9_val,
                     tk10_val,
                     0 AS Deleted,
                     0 AS update_count,
                     GETDATE() AS create_datetime,
                     GETDATE() AS update_datetime,
                     @p_User_Id AS update_user
          INTO       #tmp_batch_fees
          FROM       capspay.cl_project_batch_fee pbf
          INNER JOIN capspay.pa_batch pb ON pb.project_id = pbf.project_id
                                            AND pbf.is_deleted = 0
          WHERE      pb.batch_id = @p_Batch_Id

          CREATE INDEX IX_tmp_batch_fees_batch_id_fee_type_id
            ON #tmp_batch_fees (batch_id, fee_type_id)

          INSERT INTO capspay.pa_batch_fee
                      (batch_id,
                       fee_type_id,
                       contract_id,
                       union_local_id,
                       is_flat_fee_for_batch,
                       is_default,
                       rate,
                       amount,
                       min_invoice_amt,
                       min_person_invoice_amt,
                       cap_person_invoice_amt,
                       min_person_day_invoice_amt,
                       cap_person_day_invoice_amt,
                       min_person_period_invoice_amt,
                       cap_person_period_invoice_amt,
                       cap_total_invoice_amt,
                       tk1_val,
                       tk2_val,
                       tk3_val,
                       tk4_val,
                       tk5_val,
                       tk6_val,
                       tk7_val,
                       tk8_val,
                       tk9_val,
                       tk10_val,
                       deleted,
                       update_count,
                       create_datetime,
                       update_datetime,
                       update_user)
          SELECT batch_id,
                 fee_type_id,
                 contract_id,
                 union_local_id,
                 is_flat_fee_for_batch,
                 is_default,
                 rate,
                 amount,
                 min_invoice_amt,
                 min_person_invoice_amt,
                 cap_person_invoice_amt,
                 min_person_day_invoice_amt,
                 cap_person_day_invoice_amt,
                 min_person_period_invoice_amt,
                 cap_person_period_invoice_amt,
                 cap_total_invoice_amt,
                 tk1_val,
                 tk2_val,
                 tk3_val,
                 tk4_val,
                 tk5_val,
                 tk6_val,
                 tk7_val,
                 tk8_val,
                 tk9_val,
                 tk10_val,
                 0 AS Deleted,
                 0 AS update_count,
                 GETDATE() AS create_datetime,
                 GETDATE() AS update_datetime,
                 update_user
          FROM   #tmp_batch_fees

          IF OBJECT_ID('tempdb..#tmp_batch_fees') IS NOT NULL
            DROP TABLE #tmp_batch_fees

          COMMIT
      END TRY

      BEGIN CATCH
          ROLLBACK;

          THROW;
      END CATCH
  END

GO