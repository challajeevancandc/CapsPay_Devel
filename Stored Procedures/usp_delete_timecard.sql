DROP PROCEDURE CapsPay.[usp_delete_timecard]
GO
CREATE PROCEDURE CapsPay.[usp_delete_timecard] (@p_tch_id       VARCHAR(1000),
                                                @p_update_Count INT,
                                                @return         INT OUTPUT)
AS
  BEGIN
      DECLARE @v_error INT
      DECLARE @v_error_msg NVARCHAR(4000)
	 DECLARE @v_tch_id_sql VARCHAR(1200)
	 DECLARE @v_tch_id_List TABLE(Timecard_Header_Id BIGINT)

	 SET @v_tch_id_sql='Insert Into @v_tch_id_List Select '''+REPLACE(@p_tch_id,',',''' Union ALL SELECT ''')+''''

	 EXEC(@v_tch_id_sql)


      BEGIN TRY
          IF @p_tch_id IS NULL
            RETURN

          UPDATE CapsPay.tc_timecard_header
          SET    is_deleted = 1
		FROM CapsPay.tc_timecard_header tch JOIN @v_tch_id_List tchid ON tch.timecard_header_id = tchid.Timecard_Header_Id AND tch.is_deleted = 0

          UPDATE CapsPay.tc_timecard_gross
          SET    is_deleted = 1
		FROM CapsPay.tc_timecard_gross tcg JOIN @v_tch_id_List tchid ON tcg.timecard_header_id = tchid.Timecard_Header_Id AND tcg.is_deleted = 0

          UPDATE CapsPay.tc_timecard_deduction
          SET    is_deleted = 1
		FROM CapsPay.tc_timecard_deduction tc_ded JOIN @v_tch_id_List tchid ON tc_ded.timecard_header_id = tchid.Timecard_Header_Id AND tc_ded.is_deleted = 0

          UPDATE CapsPay.tc_timecard_billing
          SET    is_deleted = 1
		FROM CapsPay.tc_timecard_billing tcb JOIN @v_tch_id_List tchid ON tcb.timecard_header_id = tchid.Timecard_Header_Id AND tcb.is_deleted = 0

          UPDATE CapsPay.tc_expense
          SET    is_deleted = 1
		FROM CapsPay.tc_expense tce JOIN @v_tch_id_List tchid ON tce.timecard_header_id = tchid.Timecard_Header_Id AND tce.is_deleted = 0

          UPDATE CapsPay.tc_fringe
          SET    is_deleted = 1
		FROM CapsPay.tc_fringe tcf JOIN @v_tch_id_List tchid ON tcf.timecard_header_id = tchid.Timecard_Header_Id AND tcf.is_deleted = 0

          UPDATE CapsPay.tc_timecard_day
          SET    is_deleted = 1
		FROM CapsPay.tc_timecard_day tcd JOIN @v_tch_id_List tchid ON tcd.timecard_header_id = tchid.Timecard_Header_Id AND tcd.is_deleted = 0

          UPDATE CapsPay.tc_other_pay
          SET    is_deleted = 1
		FROM CapsPay.tc_other_pay tco JOIN @v_tch_id_List tchid ON tco.timecard_header_id = tchid.Timecard_Header_Id AND tco.is_deleted = 0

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