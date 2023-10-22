SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_insert_fee_batch] @P_Batch_Id INT,
                                                  @P_User_Id  INT
AS
  BEGIN
      SET Nocount ON;

      BEGIN Try
          IF @P_Batch_Id IS NULL
            RETURN

          BEGIN TRANSACTION

          --  copy project batch fees to batch fee table
          IF OBJECT_ID('tempdb..#tmp_batch_fees') IS NOT NULL
            DROP TABLE #tmp_batch_fees

          SELECT     batch_id,
                     fee_type_id,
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
                     @P_User_Id AS update_user
          INTO       #tmp_batch_fees
          FROM       Capspay.Cl_Project_Batch_Fee pbf
          INNER JOIN Capspay.Pa_Batch pb ON pb.project_id = pbf.project_id
                                            AND pbf.is_deleted = 0
          AND pbf.Effective_Date=(SELECT MAX(fee.Effective_Date)
		  FROM CapsPay.Cl_Project_Batch_Fee fee
		  WHERE pbf.Project_Batch_Fee_Id=fee.Project_Batch_Fee_Id
		  AND fee.Is_Deleted=0  AND fee.Effective_Date<=pb.Pay_Date
	   	  AND (CASE WHEN fee.Expiry_Date IS NOT NULL
		      THEN
            fee.Expiry_Date
		 ELSE
		 DATEADD(DAY,1,pb.Pay_Date)
		 END )>pb.Pay_Date)
          WHERE      pb.batch_id = @P_Batch_Id

          CREATE INDEX Ix_tmp_batch_fees_batch_id_fee_type_id
            ON #tmp_batch_fees (batch_id, fee_type_id)

          INSERT INTO Capspay.Pa_Batch_Fee
                      (batch_id,
                       fee_type_id,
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
                       is_deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by)
          SELECT batch_id,
                 fee_type_id,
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
      END Try

      BEGIN Catch
          ROLLBACK;

          THROW;
      END Catch
  END

GO
