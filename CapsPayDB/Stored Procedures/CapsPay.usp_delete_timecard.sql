SET Quoted_identifier ON

GO

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[usp_delete_timecard] (@P_Tch_Id   VARCHAR(1000),
                                                  @P_User_Id  INT,
                                                  @P_Batch_Id BIGINT,
                                                  @Return     INT OUTPUT,
									          	  @P_Is_Overriden BIT=0)
AS
  BEGIN
  SET NOCOUNT ON;
  SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @V_Error INT
      DECLARE @V_Error_Msg NVARCHAR(4000)
      DECLARE @V_Tch_Id_Sql VARCHAR(8000)

      IF OBJECT_ID('tempdb..#v_tch_id_List') IS NOT NULL
        DROP TABLE #v_tch_id_list

      CREATE TABLE #v_tch_id_list
        (
		   is_override BIT NULL,		   
           timecard_header_id BIGINT
        )

      IF(@P_Tch_Id IS NOT NULL)
        BEGIN
            SET @V_Tch_Id_Sql='Insert Into #v_tch_id_List Select 0 AS is_override,'''
                              + REPLACE(@P_Tch_Id, ',', ''' Union ALL SELECT 0 AS is_override,''')
                              + ''''

            EXEC(@V_Tch_Id_Sql)
        END
      ELSE IF(@P_Tch_Id IS NULL
         AND @P_Batch_Id IS NOT NULL)
        BEGIN
            INSERT INTO #v_tch_id_list
            SELECT 0 AS is_override, 
			       timecard_header_id
            FROM   Capspay.Tc_Timecard_Header
            WHERE  batch_id = @P_Batch_Id
                   AND is_deleted = 0
        END

      BEGIN TRY
          IF @P_Tch_Id IS NULL
            RETURN

          BEGIN TRAN

		/*Is_Deleted=99 for overriden timecards*/

		  UPDATE tl SET tl.is_override=1
          FROM #v_tch_id_list tl 
		  JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Overriden_From_Id = tl.timecard_header_id
		  AND tch.Is_Deleted=0

		  UPDATE #v_tch_id_list SET is_override=0
		  WHERE is_override!=1
	      
          UPDATE Capspay.Tc_Timecard_Header
          SET    is_deleted = IIF((@P_Is_Overriden=1 OR is_override=1),99,1),
                 updated_by = @P_User_Id,
                 updated_on = GETDATE()
          FROM   Capspay.Tc_Timecard_Header tch
                 JOIN #v_tch_id_list tchid ON tch.timecard_header_id = tchid.timecard_header_id
                                              AND tch.is_deleted = 0
		
			UPDATE tch
			SET is_deleted = 1,
			updated_by = @P_User_Id,
			updated_on = GETDATE()
			FROM Capspay.Tc_Timecard_Modified_Tk tch
			JOIN #v_tch_id_list tchid ON tch.timecard_header_id = tchid.timecard_header_id
			AND tch.is_deleted = 0

          UPDATE tcg
          SET    is_deleted = IIF(@P_Is_Overriden=1 OR is_override=1,99,1),
                 updated_by = @P_User_Id,
                 updated_on = GETDATE()
          FROM   Capspay.Tc_Timecard_Gross tcg
                 JOIN #v_tch_id_list tchid ON tcg.timecard_header_id = tchid.timecard_header_id
                                              AND tcg.is_deleted = 0

          UPDATE Capspay.Tc_Timecard_Deduction
          SET    is_deleted = IIF(@P_Is_Overriden=1 OR is_override=1,99,1),
                 updated_by = @P_User_Id,
                 updated_on = GETDATE()
          FROM   Capspay.Tc_Timecard_Deduction tc_ded
                 JOIN #v_tch_id_list tchid ON tc_ded.timecard_header_id = tchid.timecard_header_id
                                              AND tc_ded.is_deleted = 0

          UPDATE Capspay.Tc_Timecard_Billing_Deduction
          SET    is_deleted = IIF(@P_Is_Overriden=1 OR is_override=1,99,1)
          FROM   Capspay.Tc_Timecard_Billing_Deduction tcb
                 JOIN #v_tch_id_list tchid ON tcb.timecard_header_id = tchid.timecard_header_id
                                              AND tcb.is_deleted = 0

          UPDATE Capspay.Tc_Timecard_Billing_Fee
          SET    is_deleted = IIF(@P_Is_Overriden=1 OR is_override=1,99,1)
          FROM   Capspay.Tc_Timecard_Billing_Fee tcb
                 JOIN #v_tch_id_list tchid ON tcb.timecard_header_id = tchid.timecard_header_id
                                              AND tcb.is_deleted = 0

          --UPDATE Capspay.Tc_Timecard_Billing_Fringe
          --SET    is_deleted = 1
          --FROM   Capspay.Tc_Timecard_Billing_Fringe tcb
          --       JOIN #v_tch_id_list tchid ON tcb.timecard_header_id = tchid.timecard_header_id
          --                                    AND tcb.is_deleted = 0
          UPDATE Capspay.Tc_Timecard_Billing_Tax
          SET    is_deleted = IIF(@P_Is_Overriden=1 OR is_override=1,99,1)
          FROM   Capspay.Tc_Timecard_Billing_Tax tcb
                 JOIN #v_tch_id_list tchid ON tcb.timecard_header_id = tchid.timecard_header_id
                                              AND tcb.is_deleted = 0

          UPDATE Capspay.Tc_Timecard_Billing_Workers_Comp
          SET    is_deleted = IIF(@P_Is_Overriden=1 OR is_override=1,99,1)
          FROM   Capspay.Tc_Timecard_Billing_Workers_Comp tcb
                 JOIN #v_tch_id_list tchid ON tcb.timecard_header_id = tchid.timecard_header_id
                                              AND tcb.is_deleted = 0

          UPDATE tce
          SET    is_deleted = IIF(@P_Is_Overriden=1 OR is_override=1,99,1),
                 updated_by = @P_User_Id,
                 updated_on = GETDATE()
          FROM   CapsPay.tc_expense tce
                 JOIN #v_tch_id_list tchid ON tce.timecard_header_id = tchid.timecard_header_id
                                              AND tce.is_deleted = 0

          UPDATE Capspay.Tc_Fringe
          SET    is_deleted = IIF(@P_Is_Overriden=1 OR is_override=1,99,1),
                 updated_by = @P_User_Id,
                 updated_on = GETDATE()
          FROM   Capspay.Tc_Fringe tcf
		         JOIN CapsPay.Fr_Fringe_Line frl ON frl.Fr_Fringe_Line_Id = tcf.Fr_Fringe_Line_Id AND frl.Is_Info_Only=0
                 JOIN #v_tch_id_list tchid ON tcf.timecard_header_id = tchid.timecard_header_id
                                              AND tcf.is_deleted = 0

          UPDATE Capspay.Tc_Timecard_Day
          SET    is_deleted = IIF(@P_Is_Overriden=1 OR is_override=1,99,1),
                 updated_by = @P_User_Id,
                 updated_on = GETDATE()
          FROM   Capspay.Tc_Timecard_Day tcd
                 JOIN #v_tch_id_list tchid ON tcd.timecard_header_id = tchid.timecard_header_id
                                              AND tcd.is_deleted = 0

          UPDATE tco
          SET    is_deleted = IIF(@P_Is_Overriden=1 OR is_override=1,99,1),
                 updated_by = @P_User_Id,
                 updated_on = GETDATE()
          FROM   CapsPay.Tc_Other_Pay tco
                 JOIN #v_tch_id_list tchid ON tco.timecard_header_id = tchid.timecard_header_id
                                              AND tco.is_deleted = 0

          UPDATE Capspay.Tc_Timecard_Header_Adjustment
          SET    is_deleted = IIF(@P_Is_Overriden=1 OR is_override=1,99,1),
                 updated_by = @P_User_Id,
                 updated_on = GETDATE()
          FROM   Capspay.Tc_Timecard_Header_Adjustment tcha
                 JOIN #v_tch_id_list tchid ON tcha.timecard_header_id = tchid.timecard_header_id
                                              AND tcha.is_deleted = 0

          UPDATE Capspay.Tc_Timecard_Header_Tk
          SET    is_deleted = IIF(@P_Is_Overriden=1 OR is_override=1,99,1),
                 updated_by = @P_User_Id,
                 updated_on = GETDATE()
          FROM   Capspay.Tc_Timecard_Header_Tk tch_tk
                 JOIN #v_tch_id_list tchid ON tch_tk.timecard_header_id = tchid.timecard_header_id
                                              AND tch_tk.is_deleted = 0

		  UPDATE Capspay.Tc_Timecard_Msgs
          SET    is_deleted = IIF(@P_Is_Overriden=1 OR is_override=1,99,1),
                 updated_by = @P_User_Id
          FROM   Capspay.Tc_Timecard_Msgs tch_msg
                 JOIN #v_tch_id_list tchid ON tch_msg.timecard_header_id = tchid.timecard_header_id
                                              AND tch_msg.is_deleted = 0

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
