SET Quoted_identifier ON

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[usp_undelete_timecard] (@P_Tch_Id   VARCHAR(1000),
												  @P_Hour_Tch_Id BIGINT,
                                                  @P_User_Id  INT,
                                                  @P_Batch_Id BIGINT,
                                                  @Return     INT Output)
AS
  BEGIN
      DECLARE @V_Error INT
      DECLARE @V_Error_Msg NVARCHAR(4000)
      DECLARE @V_Tch_Id_Sql VARCHAR(8000)

      IF OBJECT_ID('tempdb..#v_tch_id_List') IS NOT NULL
        DROP TABLE #v_tch_id_list

      CREATE TABLE #v_tch_id_list
        (
           timecard_header_id BIGINT
        )

      IF(@P_Tch_Id IS NOT NULL)
        BEGIN
            SET @V_Tch_Id_Sql='Insert Into #v_tch_id_List Select '''
                              + REPLACE(@P_Tch_Id, ',', ''' Union ALL SELECT ''')
                              + ''''

            EXEC(@V_Tch_Id_Sql)
        END
      ELSE IF(@P_Tch_Id IS NULL
         AND @P_Batch_Id IS NOT NULL)
        BEGIN
            INSERT INTO #v_tch_id_list
            SELECT timecard_header_id
            FROM   Capspay.Tc_Timecard_Header
            WHERE  batch_id = @P_Batch_Id
                   AND is_deleted = 99
        END

      BEGIN Try
          IF @P_Tch_Id IS NULL
            RETURN

          BEGIN TRAN

          UPDATE Capspay.Tc_Timecard_Header
          SET    is_deleted = 0,
                 updated_by = @P_User_Id,
                 updated_on = GETDATE()
          FROM   Capspay.Tc_Timecard_Header tch
                 JOIN #v_tch_id_list tchid ON tch.timecard_header_id = tchid.timecard_header_id
                                              AND tch.is_deleted = 99

          UPDATE CapsPay.tc_timecard_gross
          SET    is_deleted = 0,
                 updated_by = @P_User_Id,
                 updated_on = GETDATE()
          FROM   CapsPay.tc_timecard_gross tcg
                 JOIN #v_tch_id_list tchid ON tcg.timecard_header_id = tchid.timecard_header_id
                                              AND tcg.is_deleted = 99

          UPDATE Capspay.Tc_Timecard_Deduction
          SET    is_deleted = 0,
                 updated_by = @P_User_Id,
                 updated_on = GETDATE()
          FROM   Capspay.Tc_Timecard_Deduction tc_ded
                 JOIN #v_tch_id_list tchid ON tc_ded.timecard_header_id = tchid.timecard_header_id
                                              AND tc_ded.is_deleted = 99

          UPDATE Capspay.Tc_Timecard_Billing_Deduction
          SET    is_deleted = 0
          FROM   Capspay.Tc_Timecard_Billing_Deduction tcb
                 JOIN #v_tch_id_list tchid ON tcb.timecard_header_id = tchid.timecard_header_id
                                              AND tcb.is_deleted = 99

          UPDATE Capspay.Tc_Timecard_Billing_Fee
          SET    is_deleted = 0
          FROM   Capspay.Tc_Timecard_Billing_Fee tcb
                 JOIN #v_tch_id_list tchid ON tcb.timecard_header_id = tchid.timecard_header_id
                                              AND tcb.is_deleted = 99

          --UPDATE Capspay.Tc_Timecard_Billing_Fringe
          --SET    is_deleted = 1
          --FROM   Capspay.Tc_Timecard_Billing_Fringe tcb
          --       JOIN #v_tch_id_list tchid ON tcb.timecard_header_id = tchid.timecard_header_id
          --                                    AND tcb.is_deleted = 0
          UPDATE Capspay.Tc_Timecard_Billing_Tax
          SET    is_deleted = 0
          FROM   Capspay.Tc_Timecard_Billing_Tax tcb
                 JOIN #v_tch_id_list tchid ON tcb.timecard_header_id = tchid.timecard_header_id
                                              AND tcb.is_deleted = 99

          UPDATE Capspay.Tc_Timecard_Billing_Workers_Comp
          SET    is_deleted = 0
          FROM   Capspay.Tc_Timecard_Billing_Workers_Comp tcb
                 JOIN #v_tch_id_list tchid ON tcb.timecard_header_id = tchid.timecard_header_id
                                              AND tcb.is_deleted = 99

          UPDATE CapsPay.tc_expense
          SET    is_deleted = 0,
                 updated_by = @P_User_Id,
                 updated_on = GETDATE()
          FROM   CapsPay.tc_expense tce
                 JOIN #v_tch_id_list tchid ON tce.timecard_header_id = tchid.timecard_header_id
                                              AND tce.is_deleted = 99

          UPDATE Capspay.Tc_Fringe
          SET    is_deleted = 0,
                 updated_by = @P_User_Id,
                 updated_on = GETDATE()
          FROM   Capspay.Tc_Fringe tcf
			    JOIN CapsPay.Fr_Fringe_Line frl ON frl.Fr_Fringe_Line_Id = tcf.Fr_Fringe_Line_Id 
			                                 AND frl.Is_Info_Only=0
                 JOIN #v_tch_id_list tchid ON tcf.timecard_header_id = tchid.timecard_header_id
                                              AND tcf.is_deleted = 99

          UPDATE Capspay.Tc_Timecard_Day
          SET    is_deleted = 0,
                 updated_by = @P_User_Id,
                 updated_on = GETDATE()
          FROM   Capspay.Tc_Timecard_Day tcd
                 JOIN #v_tch_id_list tchid ON tcd.timecard_header_id = tchid.timecard_header_id
                                              AND tcd.is_deleted = 99

          UPDATE CapsPay.Tc_Other_Pay
          SET    is_deleted = 0,
                 updated_by = @P_User_Id,
                 updated_on = GETDATE()
          FROM   CapsPay.Tc_Other_Pay tco
                 JOIN #v_tch_id_list tchid ON tco.timecard_header_id = tchid.timecard_header_id
                                              AND tco.is_deleted = 99

          UPDATE Capspay.Tc_Timecard_Header_Adjustment
          SET    is_deleted = 0,
                 updated_by = @P_User_Id,
				 Timecard_Header_Id = @P_Tch_Id,
                 updated_on = GETDATE()
          FROM   Capspay.Tc_Timecard_Header_Adjustment tcha
                 --JOIN #v_tch_id_list tchid ON tcha.timecard_header_id = tchid.timecard_header_id
          WHERE tcha.Timecard_Header_Id = @P_Hour_Tch_Id

          UPDATE Capspay.Tc_Timecard_Header_Tk
          SET    is_deleted = 0,
                 updated_by = @P_User_Id,
                 updated_on = GETDATE()
          FROM   Capspay.Tc_Timecard_Header_Tk tch_tk
                 JOIN #v_tch_id_list tchid ON tch_tk.timecard_header_id = tchid.timecard_header_id
                                              AND tch_tk.is_deleted = 99

          SET @Return = 1

          COMMIT TRAN
      END Try

      BEGIN Catch
          ROLLBACK TRAN

          SET @Return=0
          SET @V_Error = error_number()
          SET @V_Error_Msg = error_message()

          RAISERROR('Error Code: %d. %s',16,1,@V_Error,@V_Error_Msg)
      END Catch

      IF OBJECT_ID('TEMPDB..#v_tch_id_List') IS NOT NULL
        DROP TABLE #v_tch_id_list
  END

Go 
