SET Quoted_identifier ON

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[usp_adjust_wage_move] @P_Pay_Sheet_Id           INT,
                                                  @P_Batch_Id_New           BIGINT,
                                                  @P_User_Id                INT,
                                                  @P_Adjustment_Type        VARCHAR(15),
                                                  @P_Target_Eor_Employee_Id INT,
                                                  @P_Message                VARCHAR(255) Output
AS
  BEGIN
      SET Nocount ON;

      DECLARE @V_Error INT
      DECLARE @V_Error_Msg NVARCHAR(4000)
      DECLARE @V_Eor_Employee_Id INT

      BEGIN Try
          IF @P_Adjustment_Type != 'WAGE_MOVE'
            BEGIN
                SET @P_Message = 'Wrong adjustment-type - nothing done!'

                RETURN
            END

          IF @P_Target_Eor_Employee_Id = 0
            BEGIN
                SET @P_Message = 'No target eor-employee given - nothing done!'

                RETURN
            END

          SELECT @V_Eor_Employee_Id = eor_employee_id
          FROM   Capspay.Ps_Pay_Sheet
          WHERE  pay_sheet_id = @P_Pay_Sheet_Id

          IF @V_Eor_Employee_Id = 0
              OR @P_Target_Eor_Employee_Id = 0
            BEGIN
                SET @P_Message = 'Original eor-emplyee cannot be determined - nothing done!'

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
          FROM       Capspay.Ps_Pay_Sheet ps
          INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                       AND ps.eor_employee_id = @V_Eor_Employee_Id
                                                       AND tch.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = ps.invoice_group_id
                                               AND inv.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice_Sheet ivs ON ivs.invoice_id = inv.invoice_id
                                                     AND ivs.eor_employee_id = ps.eor_employee_id
                                                     AND ivs.is_deleted = 0

          CREATE INDEX Ix_zz_move_timecards
            ON #tmp_move_timecards (timecard_header_id)

          CREATE INDEX Ix2_zz_move_timecards
            ON #tmp_move_timecards (pay_sheet_id)

          UPDATE Capspay.Pr_Invoice_Sheet
          SET    eor_employee_id = @P_Target_Eor_Employee_Id
          FROM   Capspay.Pr_Invoice_Sheet ivs
                 INNER JOIN #tmp_move_timecards zz ON ivs.invoice_sheet_id = zz.invoice_sheet_id
          WHERE  ivs.is_deleted = 0
                 AND ivs.eor_employee_id = @V_Eor_Employee_Id

          UPDATE Capspay.Ps_Pay_Sheet
          SET    eor_employee_id = @P_Target_Eor_Employee_Id
          FROM   Capspay.Ps_Pay_Sheet ps
                 INNER JOIN #tmp_move_timecards zz ON ps.idpay_sheet = zz.idpay_sheet
          WHERE  ps.is_deleted = 0
                 AND ps.eor_employee_id = @V_Eor_Employee_Id

          UPDATE Capspay.Em_Employee
          SET    eor_employee_id = @P_Target_Eor_Employee_Id
          WHERE  eor_employee_id = @V_Eor_Employee_Id
                 AND is_deleted = 0
      END Try

      BEGIN Catch
          SET @V_Error = error_number()
          SET @V_Error_Msg = error_message()

          RAISERROR('Error Code: %d. %s',16,1,@V_Error,@V_Error_Msg)
      END Catch
  END

Go 
