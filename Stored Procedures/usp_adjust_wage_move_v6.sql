DROP PROCEDURE [CapsPay].[usp_adjust_wage_move_v6]

GO

CREATE PROCEDURE [CapsPay].[usp_adjust_wage_move_v6] @p_Pay_Sheet_Id           INT,
                                                     @p_Batch_Id_New           BIGINT,
                                                     @p_User_Id                INT,
                                                     @p_adjustment_type        VARCHAR(15),
                                                     @p_Target_Eor_Employee_Id VARCHAR(255),
                                                     @p_message                VARCHAR(255) OUTPUT
AS
  BEGIN
      SET NOCOUNT ON;

      DECLARE @v_error INT
      DECLARE @v_error_msg NVARCHAR(4000)
      DECLARE @v_Eor_Employee_Id INT

      BEGIN TRY
          IF @p_adjustment_type != 'WAGE_MOVE'
            BEGIN
                SET @p_message = 'Wrong adjustment-type - nothing done!'

                RETURN
            END

          IF @p_Target_Eor_Employee_Id = 0
            BEGIN
                SET @p_message = 'No target eor-employee given - nothing done!'

                RETURN
            END

          SELECT @v_Eor_Employee_Id = eor_employee_id
          FROM   CapsPay.ps_pay_sheet
          WHERE  pay_sheet_id = @p_Pay_Sheet_Id

          IF @v_Eor_Employee_Id = 0
              OR @p_Target_Eor_Employee_Id = 0
            BEGIN
                SET @p_message = 'Original eor-emplyee cannot be determined - nothing done!'

                RETURN
            END

          IF OBJECT_ID('tempdb..#tmp_move_timecards') IS NOT NULL
            DROP TABLE #tmp_move_timecards

          SELECT     DISTINCT
                     tch.timecard_header_id,
                     tch.pay_sheet_id,
                     ps.eor_employee_id,
                     ivs.invoice_sheet_id
          INTO       #tmp_move_timecards
          FROM       CapsPay.ps_pay_sheet ps
          INNER JOIN CapsPay.tc_timecard_header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                       AND ps.eor_employee_id = @v_Eor_Employee_Id
                                                       AND tch.is_deleted = 0
          INNER JOIN CapsPay.pr_invoice inv ON inv.invoice_group_id = ps.invoice_group_id
                                               AND inv.is_deleted = 0
          INNER JOIN CapsPay.pr_invoice_sheet ivs ON ivs.invoice_id = inv.invoice_id
                                                     AND ivs.eor_employee_id = ps.eor_employee_id
                                                     AND ivs.is_deleted = 0

          CREATE INDEX ix_zz_move_timecards
            ON #tmp_move_timecards (timecard_header_id)

          CREATE INDEX ix2_zz_move_timecards
            ON #tmp_move_timecards (pay_sheet_id)

          UPDATE CapsPay.pr_invoice_sheet
          SET    eor_employee_id = @p_Target_Eor_Employee_Id
          FROM   CapsPay.pr_invoice_sheet ivs
                 INNER JOIN #tmp_move_timecards zz ON ivs.invoice_sheet_id = zz.invoice_sheet_id
          WHERE  ivs.is_deleted = 0
                 AND ivs.eor_employee_id = @v_Eor_Employee_Id

          UPDATE CapsPay.ps_pay_sheet
          SET    eor_employee_id = @p_Target_Eor_Employee_Id
          FROM   CapsPay.ps_pay_sheet ps
                 INNER JOIN #tmp_move_timecards zz ON ps.idpay_sheet = zz.idpay_sheet
          WHERE  ps.is_deleted = 0
                 AND ps.eor_employee_id = @v_Eor_Employee_Id

          UPDATE CapsPay.em_employee
          SET    eor_employee_id = @p_Target_Eor_Employee_Id
          WHERE  eor_employee_id = @v_Eor_Employee_Id
                 AND is_deleted = 0
      END TRY

      BEGIN CATCH
          SET @v_error = error_number()
          SET @v_error_msg = error_message()

          RAISERROR('Error Code: %d. %s',16,1,@v_error,@v_error_msg)
      END CATCH
  END

GO