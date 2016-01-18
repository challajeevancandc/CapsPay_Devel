DROP PROCEDURE CapsPay.[usp_delete_timecard]
GO
CREATE PROCEDURE CapsPay.[usp_delete_timecard] (@p_tch_id       INT,
                                                @p_update_Count INT,
                                                @return         INT OUTPUT)
AS
  BEGIN
      DECLARE @v_error INT
      DECLARE @v_error_msg NVARCHAR(4000)

      BEGIN TRY
          IF @p_tch_id IS NULL
            RETURN

          UPDATE CapsPay.tc_timecard_header
          SET    is_deleted = 1
          WHERE  timecard_header_id = @p_tch_id
                 AND is_deleted = 0

          UPDATE CapsPay.tc_timecard_gross
          SET    is_deleted = 1
          WHERE  timecard_header_id = @p_tch_id
                 AND is_deleted = 0

          UPDATE CapsPay.tc_timecard_deduction
          SET    is_deleted = 1
          WHERE  timecard_header_id = @p_tch_id
                 AND is_deleted = 0

          UPDATE CapsPay.tc_timecard_billing
          SET    is_deleted = 1
          WHERE  timecard_header_id = @p_tch_id
                 AND is_deleted = 0

          UPDATE CapsPay.tc_expense
          SET    is_deleted = 1
          WHERE  timecard_header_id = @p_tch_id
                 AND is_deleted = 0

          UPDATE CapsPay.tc_fringe
          SET    is_deleted = 1
          WHERE  timecard_header_id = @p_tch_id
                 AND is_deleted = 0

          UPDATE CapsPay.tc_timecard_day
          SET    is_deleted = 1
          WHERE  timecard_header_id = @p_tch_id
                 AND is_deleted = 0

          UPDATE CapsPay.tc_other_pay
          SET    is_deleted = 1
          WHERE  timecard_header_id = @p_tch_id
                 AND is_deleted = 0

          SET @return = 1
      END TRY

      BEGIN CATCH
          SET @return=0
          SET @v_error = error_number()
          SET @v_error_msg = error_message()

          RAISERROR('Error Code: %d. %s',16,1,@v_error,@v_error_msg)
      END CATCH
  END

GO