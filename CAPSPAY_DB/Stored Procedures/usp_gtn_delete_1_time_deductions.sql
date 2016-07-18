SET Quoted_identifier ON

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[usp_gtn_delete_1_time_deductions] @P_Invoice_Group_Id BIGINT,
                                                              @P_User_Id          INT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @Swv_Error INT
      DECLARE @Swv_Error_Msg NVARCHAR(4000)

      BEGIN Try
          IF @P_Invoice_Group_Id = 0
              OR @P_User_Id = 0
            RETURN;

          IF OBJECT_ID('tempdb..#tmp_timecard_deduction') IS NOT NULL
            DROP TABLE #tmp_timecard_deduction

          SELECT          tc_ded.timecard_deduction_id
          INTO            #tmp_timecard_deduction
          FROM            Capspay.Pa_Batch pb
          INNER JOIN      Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                    AND inv.invoice_group_id = @P_Invoice_Group_Id
                                                    AND inv.is_deleted = 0
                                                    AND pb.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                         AND ig.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                            AND tch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                        AND isnull(tcha.is_negative_adjustment, 0) = 0
          INNER JOIN      Capspay.Tc_Timecard_Deduction tc_ded ON tc_ded.timecard_header_id = tch.timecard_header_id
                                                                  AND tc_ded.is_deleted = 0
          LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Deduction eor_ded ON eor_ded.eor_employee_deduction_id = tc_ded.eor_employee_deduction_id
          LEFT OUTER JOIN Capspay.Hg_Union_Contract_Deduction un_ded ON un_ded.union_contract_deduction_id = tc_ded.union_contract_deduction_id
          LEFT OUTER JOIN Capspay.Pa_Batch_Deduction pb_ded ON tc_ded.batch_deduction_id = pb_ded.batch_deduction_id
          WHERE           (tc_ded.update_count = 0
                           AND (tc_ded.eor_employee_deduction_id IS NOT NULL
                                 OR tc_ded.union_contract_deduction_id IS NOT NULL
                                 OR tc_ded.batch_deduction_id IS NOT NULL))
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

          UPDATE Capspay.Tc_Timecard_Deduction
          SET    is_deleted = 1,
                 updated_on = GETDATE(),
                 updated_by = @P_User_Id
          FROM   Capspay.Tc_Timecard_Deduction tc_ded
                 INNER JOIN #tmp_timecard_deduction tcded ON tc_ded.timecard_deduction_id = tcded.timecard_deduction_id
			  LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id=tc_ded.Timecard_Header_Id AND tcha.Is_Deleted=0
			  WHERE ISNULL(tcha.Is_Negative_Adjustment,0)=0

          TRUNCATE TABLE #tmp_timecard_deduction

          -- Now "Zero out" calculated amounts
          INSERT INTO #tmp_timecard_deduction
          SELECT          tc_ded.timecard_deduction_id
          FROM            Capspay.Pa_Batch pb
          INNER JOIN      Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                    AND inv.invoice_group_id = @P_Invoice_Group_Id
                                                    AND inv.is_deleted = 0
                                                    AND pb.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                            AND tch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                        AND isnull(tcha.is_negative_adjustment, 0) = 0
          INNER JOIN      Capspay.Tc_Timecard_Deduction tc_ded ON tc_ded.timecard_header_id = tch.timecard_header_id
                                                                  AND tc_ded.is_deleted = 0

          UPDATE Capspay.Tc_Timecard_Deduction
          SET    amount = 0.00,
                 updated_on = GETDATE(),
                 updated_by = @P_User_Id
          FROM   Capspay.Tc_Timecard_Deduction tc_ded
                 INNER JOIN #tmp_timecard_deduction tcded ON tcded.timecard_deduction_id = tc_ded.timecard_deduction_id
			  LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id=tc_ded.Timecard_Header_Id AND tcha.Is_Deleted=0
			  WHERE ISNULL(tcha.Is_Negative_Adjustment,0)=0

          IF OBJECT_ID('tempdb..#tmp_timecard_deduction') IS NOT NULL
            DROP TABLE #tmp_timecard_deduction
      END Try

      BEGIN Catch
          SET @Swv_Error = error_number()
          SET @Swv_Error_Msg = error_message()

          RAISERROR('Error Code: %d. %s',16,1,@Swv_Error,@Swv_Error_Msg)
      END Catch
  END

Go 
