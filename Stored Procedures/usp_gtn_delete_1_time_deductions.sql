DROP PROCEDURE [CapsPay].[usp_gtn_delete_1_time_deductions]
GO
CREATE PROCEDURE [CapsPay].[usp_gtn_delete_1_time_deductions] @p_Invoice_Group_Id VARCHAR(255),
                                                             @p_User_id          INT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @SWV_error INT
      DECLARE @SWV_error_msg NVARCHAR(4000)

      BEGIN TRY
          IF @p_Invoice_Group_Id = 0
              OR @p_User_id = 0
            RETURN

          IF OBJECT_ID('tempdb..#tmp_timecard_deduction') IS NOT NULL
            DROP TABLE #tmp_timecard_deduction

          SELECT          tc_ded.timecard_deduction_id
          INTO            #tmp_timecard_deduction
          FROM            CapsPay.pa_batch pb
          INNER JOIN      CapsPay.pr_invoice inv ON inv.invoice_id = pb.invoice_id
                                                    AND inv.invoice_group_id = @p_Invoice_Group_Id
                                                    AND inv.is_deleted = 0
                                                    AND pb.is_deleted = 0
          INNER JOIN      CapsPay.pr_invoice_group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                         AND ig.is_deleted = 0
          INNER JOIN      CapsPay.tc_timecard_header tch ON tch.batch_id = pb.batch_id
                                                            AND tch.is_deleted = 0
          INNER JOIN      CapsPay.tc_timecard_header_adjustment tcha ON tcha.timecard_header_adjustment_id = tch.timecard_header_adjusted_from_id
                                                                        AND tcha.is_negative_adjustment = 0
          INNER JOIN      CapsPay.tc_timecard_deduction tc_ded ON tc_ded.timecard_header_id = tch.timecard_header_id
                                                                  AND tc_ded.is_deleted = 0
          LEFT OUTER JOIN CapsPay.eo_eor_employee_deduction eor_ded ON eor_ded.eor_employee_deduction_id = tc_ded.eor_employee_deduction_id
          LEFT OUTER JOIN CapsPay.hg_union_contract_deduction un_ded ON un_ded.union_contract_deduction_id = tc_ded.union_contract_deduction_id
          LEFT OUTER JOIN CapsPay.pa_batch_deduction pb_ded ON tc_ded.drop_drop_batch_deduction_id = pb_ded.batch_deduction_id
          WHERE           (tc_ded.update_count = 0 
                           AND (tc_ded.eor_employee_deduction_id IS NOT NULL
                                 OR tc_ded.union_contract_deduction_id IS NOT NULL
                                 OR tc_ded.drop_drop_batch_deduction_id IS NOT NULL))
                           OR (eor_ded.eor_employee_deduction_id IS NOT NULL
                               AND (eor_ded.effective_date > ig.pay_date
                                     OR eor_ded.is_active = 0
                                     OR eor_ded.is_deleted = 1))
                           OR (un_ded.union_contract_deduction_id IS NOT NULL
                               AND (un_ded.effective_date > ig.pay_date
                                     OR un_ded.is_active = 0
                                     OR un_ded.is_deleted = 1))
                           OR (pb_ded.batch_deduction_id IS NOT NULL
                               AND pb_ded.is_deleted = 1)

          UPDATE CapsPay.tc_timecard_deduction
          SET    is_deleted = 1,
                 updated_on = GETDATE(),
                 updated_by = @p_User_id
          FROM   CapsPay.tc_timecard_deduction tc_ded
                 INNER JOIN #tmp_timecard_deduction tcded ON tc_ded.timecard_deduction_id = tcded.timecard_deduction_id

	    TRUNCATE TABLE #tmp_timecard_deduction

          -- Now "Zero out" calculated amounts
          INSERT INTO       #tmp_timecard_deduction
		SELECT     tc_ded.timecard_deduction_id          
          FROM       CapsPay.pa_batch pb
          INNER JOIN CapsPay.pr_invoice inv ON inv.invoice_id = pb.invoice_id
                                               AND inv.invoice_group_id = @p_Invoice_Group_Id
                                               AND inv.is_deleted = 0
                                               AND pb.is_deleted = 0
          INNER JOIN CapsPay.tc_timecard_header tch ON tch.batch_id = pb.batch_id
                                                       AND tch.is_deleted = 0
          INNER JOIN CapsPay.tc_timecard_header_adjustment tcha ON tcha.timecard_header_adjustment_id = tch.timecard_header_id
                                                                   AND tcha.is_negative_adjustment = 0
          INNER JOIN CapsPay.tc_timecard_deduction tc_ded ON tc_ded.timecard_header_id = tch.timecard_header_id
                                                             AND tc_ded.is_deleted = 0

          UPDATE CapsPay.tc_timecard_deduction
          SET    amount = 0.00,
                 updated_on = GETDATE(),
                 updated_by = @p_User_id
          FROM   CapsPay.tc_timecard_deduction tc_ded
                 INNER JOIN #tmp_timecard_deduction tcded ON tcded.timecard_deduction_id = tc_ded.timecard_deduction_id

          IF OBJECT_ID('tempdb..#tmp_timecard_deduction') IS NOT NULL
            DROP TABLE #tmp_timecard_deduction
      END TRY

      BEGIN CATCH
          SET @SWV_error = error_number()
          SET @SWV_error_msg = error_message()

          RAISERROR('Error Code: %d. %s',16,1,@SWV_error,@SWV_error_msg)
      END CATCH
  END

GO 
