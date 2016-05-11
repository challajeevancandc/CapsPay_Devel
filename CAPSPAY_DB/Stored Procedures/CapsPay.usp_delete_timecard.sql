SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_delete_timecard] (@p_tch_id VARCHAR(1000),@p_user_id INT,
                                                @return   INT OUTPUT
									   )
AS
  BEGIN
      DECLARE @v_error INT
      DECLARE @v_error_msg NVARCHAR(4000)
      DECLARE @v_tch_id_sql VARCHAR(1200)
      
	 IF OBJECT_ID('tempdb..#v_tch_id_List') IS NOT NULL
	 DROP TABLE #v_tch_id_List
	 
	 CREATE TABLE #v_tch_id_List
        (
           timecard_header_id BIGINT
        )

      SET @v_tch_id_sql='Insert Into #v_tch_id_List Select '''
                        + REPLACE(@p_tch_id, ',', ''' Union ALL SELECT ''')
                        + ''''

      EXEC(@v_tch_id_sql)

      BEGIN TRY
          IF @p_tch_id IS NULL
            RETURN

          UPDATE CapsPay.tc_timecard_header
          SET    is_deleted = 1, Updated_By=@p_user_id,Updated_On=GETDATE()
          FROM   CapsPay.tc_timecard_header tch
                 JOIN #v_tch_id_List tchid ON tch.timecard_header_id = tchid.timecard_header_id
                                              AND tch.is_deleted = 0

          UPDATE CapsPay.tc_timecard_gross
          SET    is_deleted = 1, Updated_By=@p_user_id,Updated_On=GETDATE()
          FROM   CapsPay.tc_timecard_gross tcg
                 JOIN #v_tch_id_List tchid ON tcg.timecard_header_id = tchid.timecard_header_id
                                              AND tcg.is_deleted = 0

          UPDATE CapsPay.tc_timecard_deduction
          SET    is_deleted = 1, Updated_By=@p_user_id,Updated_On=GETDATE()
          FROM   CapsPay.tc_timecard_deduction tc_ded
                 JOIN #v_tch_id_List tchid ON tc_ded.timecard_header_id = tchid.timecard_header_id
                                              AND tc_ded.is_deleted = 0

          UPDATE CapsPay.Tc_Timecard_Billing_Deduction
          SET    is_deleted = 1
          FROM   CapsPay.Tc_Timecard_Billing_Deduction tcb
                 JOIN #v_tch_id_List tchid ON tcb.timecard_header_id = tchid.timecard_header_id
                                              AND tcb.is_deleted = 0

          UPDATE CapsPay.Tc_Timecard_Billing_Fee
          SET    is_deleted = 1
          FROM   CapsPay.Tc_Timecard_Billing_Fee tcb
                 JOIN #v_tch_id_List tchid ON tcb.timecard_header_id = tchid.timecard_header_id
                                              AND tcb.is_deleted = 0


          UPDATE CapsPay.Tc_Timecard_Billing_Fringe
          SET    is_deleted = 1
          FROM   CapsPay.Tc_Timecard_Billing_Fringe tcb
                 JOIN #v_tch_id_List tchid ON tcb.timecard_header_id = tchid.timecard_header_id
                                              AND tcb.is_deleted = 0


          UPDATE CapsPay.Tc_Timecard_Billing_Tax
          SET    is_deleted = 1
          FROM   CapsPay.Tc_Timecard_Billing_Tax tcb
                 JOIN #v_tch_id_List tchid ON tcb.timecard_header_id = tchid.timecard_header_id
                                              AND tcb.is_deleted = 0

          UPDATE CapsPay.Tc_Timecard_Billing_Workers_Comp
          SET    is_deleted = 1
          FROM   CapsPay.Tc_Timecard_Billing_Workers_Comp tcb
                 JOIN #v_tch_id_List tchid ON tcb.timecard_header_id = tchid.timecard_header_id
                                              AND tcb.is_deleted = 0

          UPDATE CapsPay.tc_expense
          SET    is_deleted = 1, Updated_By=@p_user_id,Updated_On=GETDATE()
          FROM   CapsPay.tc_expense tce
                 JOIN #v_tch_id_List tchid ON tce.timecard_header_id = tchid.timecard_header_id
                                              AND tce.is_deleted = 0

          UPDATE CapsPay.tc_fringe
          SET    is_deleted = 1, Updated_By=@p_user_id,Updated_On=GETDATE()
          FROM   CapsPay.tc_fringe tcf
                 JOIN #v_tch_id_List tchid ON tcf.timecard_header_id = tchid.timecard_header_id
                                              AND tcf.is_deleted = 0

          UPDATE CapsPay.tc_timecard_day
          SET    is_deleted = 1, Updated_By=@p_user_id,Updated_On=GETDATE()
          FROM   CapsPay.tc_timecard_day tcd
                 JOIN #v_tch_id_List tchid ON tcd.timecard_header_id = tchid.timecard_header_id
                                              AND tcd.is_deleted = 0

          UPDATE CapsPay.tc_other_pay
          SET    is_deleted = 1, Updated_By=@p_user_id,Updated_On=GETDATE()
          FROM   CapsPay.tc_other_pay tco
                 JOIN #v_tch_id_List tchid ON tco.timecard_header_id = tchid.timecard_header_id
                                              AND tco.is_deleted = 0

          SET @return = 1
      END TRY

      BEGIN CATCH
          SET @return=0
          SET @v_error = error_number()
          SET @v_error_msg = error_message()

          RAISERROR('Error Code: %d. %s',16,1,@v_error,@v_error_msg)
      END CATCH

	 IF OBJECT_ID('TEMPDB..#v_tch_id_List') IS NOT NULL
	 DROP TABLE #v_tch_id_List
  END

GO
