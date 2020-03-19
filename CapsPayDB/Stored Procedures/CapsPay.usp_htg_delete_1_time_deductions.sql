SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [CapsPay].[usp_htg_delete_1_time_deductions] @P_Batch_Id BIGINT,
                                                              @P_Tch_Id   BIGINT,
                                                              @P_User_Id  INT
AS
  BEGIN

       SET Nocount ON;
	  SET TRANSACTION Isolation Level READ Uncommitted;

      IF OBJECT_ID('tempdb..#tmp_timecard_deduction') IS NOT NULL
        DROP TABLE #tmp_timecard_deduction

      BEGIN TRY
          IF @P_Batch_Id IS NULL
              OR @P_User_Id IS NULL
            RETURN
              SELECT          tcd.timecard_deduction_id
              INTO            #tmp_timecard_deduction
              FROM            Capspay.Pa_Batch pb
              INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
              LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.timecard_header_id
                                                                            AND tcha.is_deleted = 0
                                                                            AND tch.batch_id = @P_Batch_Id
                                                                            AND tch.is_deleted = 0
                                                                            AND ISNULL(tcha.is_negative_adjustment, 0) = 0
              INNER JOIN      Capspay.Tc_Timecard_Deduction tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                                   AND (tcd.timecard_header_id = @P_Tch_Id
                                                                         OR @P_Tch_Id IS NULL)
                                                                   AND tcd.is_deleted = 0
              LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Deduction eor_ded ON tcd.eor_employee_deduction_id = eor_ded.eor_employee_deduction_id
              LEFT OUTER JOIN Capspay.Hg_Union_Contract_Deduction un_ded ON tcd.union_contract_deduction_id = un_ded.union_contract_deduction_id
              LEFT OUTER JOIN Capspay.Pa_Batch_Deduction pb_ded ON tcd.batch_deduction_id = pb_ded.batch_deduction_id
              WHERE     ((tcd.update_count = 0
                                AND (tcd.eor_employee_deduction_id IS NOT NULL
                                      OR tcd.union_contract_deduction_id IS NOT NULL
                                      OR tcd.batch_deduction_id IS NOT NULL))
                                OR (tcd.update_count > 0
                                    AND ((eor_ded.eor_employee_deduction_id IS NOT NULL
                                          AND (eor_ded.effective_date > COALESCE(pb.pay_date, pb.due_date, pb.work_start_date, GETDATE())
                                                OR eor_ded.is_active = 0
                                                OR eor_ded.is_deleted = 1))
                                          OR (un_ded.union_contract_deduction_id IS NOT NULL
                                              AND (un_ded.effective_date > COALESCE(pb.pay_date, pb.due_date, pb.work_start_date, GETDATE())
                                                    OR un_ded.is_active = 0
                                                    OR un_ded.is_deleted = 1))
                                          OR (pb_ded.batch_deduction_id IS NOT NULL
                                              AND pb_ded.is_deleted = 1))))
						AND ISNULL(tcha.is_negative_adjustment,0) =0

          CREATE INDEX Ix_#tmp_timecard_deduction
            ON #tmp_timecard_deduction(timecard_deduction_id)

          UPDATE tc_ded
          SET    is_deleted = 1,
                 updated_on = GETDATE(),
                 updated_by = @P_User_Id
          FROM   Capspay.Tc_Timecard_Deduction tc_ded
                 INNER JOIN #tmp_timecard_deduction zz ON tc_ded.timecard_deduction_id = zz.timecard_deduction_id
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH

      IF OBJECT_ID('tempdb..#tmp_timecard_deduction') IS NOT NULL
        DROP TABLE #tmp_timecard_deduction
  END






GO


