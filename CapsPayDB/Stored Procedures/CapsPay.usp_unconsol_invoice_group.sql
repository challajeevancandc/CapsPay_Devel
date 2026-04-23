SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_unconsol_invoice_group] @P_Invoice_Group_Id BIGINT,
                                                        @P_User_Id          INT,
                                                        @P_Row_Count_Op     INT Output
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @V_Ig_Status VARCHAR(255)
      DECLARE @V_Error_Message VARCHAR(100)
      DECLARE @V_Num_Batches INT
      DECLARE @V_Pcg_Rows INT
      DECLARE @V_Tcd_Rows INT
      DECLARE @V_Bat_Rows INT
      DECLARE @V_Ins_Rows INT
      DECLARE @V_Ps_Rows INT
      DECLARE @V_Inv_Rows INT
      DECLARE @V_Ing_Rows INT
      DECLARE @V_Msg_Rows INT
      DECLARE @V_Ded_Rows INT
      DECLARE @V_P_Iduser INT
      DECLARE @V_Tot_Rows INT
	  DECLARE @V_Is_Finalized BIT
	  --DECLARE @V_inv_total INT = 0
	  DECLARE @V_Pay_Date DATE = (SELECT Pay_Date FROM CapsPay.Pr_Invoice_Group WHERE Invoice_Group_Id=@P_Invoice_Group_Id)

      BEGIN TRY
          IF @P_Invoice_Group_Id = 0
              OR @P_User_Id = 0
            BEGIN
                SET @P_Row_Count_Op = -1

                RETURN
            END

          SET @P_Row_Count_Op = 0
          SET @V_Error_Message = ''
          SET @V_Ig_Status = ''

          SELECT @V_Ig_Status = ig.status,
				@V_Is_Finalized = ig.Is_Finalized
          FROM   Capspay.Pr_Invoice_Group ig
          WHERE  ig.invoice_group_id = @P_Invoice_Group_Id

		  IF @V_Is_Finalized = 1
            BEGIN
                SET @P_Row_Count_Op = -2
				SET @V_Error_Message = 'Already finalized, Cannot unconsolidate.  Status = '
                                       + @V_Ig_Status
                RETURN
            END
          IF @V_Ig_Status NOT IN('Processed', 'Open', 'Errored')
            BEGIN
                SET @P_Row_Count_Op = -1
                SET @V_Error_Message = 'Cannot unconsolidate.  Status = '
                                       + @V_Ig_Status

                RETURN
            END

          IF OBJECT_ID('tempdb..#tmp_unconsol_rows') IS NOT NULL
            DROP TABLE #tmp_unconsol_rows

			CREATE TABLE #tmp_unconsol_rows
			(invoice_group_id BIGINT NULL,
             invoice_id BIGINT NULL,
             batch_id BIGINT NULL,
             pay_sheet_id BIGINT NULL,
             eor_employee_id INT NULL,
             timecard_header_id BIGINT NULL,
             batch_type VARCHAR(15) NULL,
             is_negative_adjustment BIT,
	      Client_Id INT NULL 
			 )

		  INSERT INTO #tmp_unconsol_rows
		      (
		          invoice_group_id,
		          invoice_id,
		          batch_id,
		          pay_sheet_id,
		          eor_employee_id,
		          timecard_header_id,
		          batch_type,
		          is_negative_adjustment,
			   Client_Id
		      )
          SELECT          ps.invoice_group_id,
                          bat.invoice_id,
                          bat.batch_id,
                          ps.pay_sheet_id,
                          ps.eor_employee_id,
                          tch.timecard_header_id,
                          bat.batch_type,
                          ISNULL(tcha.is_negative_adjustment,0) AS is_negative_adjustment,
			     NULL

          FROM            CapsPay.Ps_Pay_Sheet ps 
		  JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
		  AND tch.Is_Deleted=0
          JOIN CapsPay.Pa_Batch bat ON bat.Batch_Id = tch.Batch_Id
		        AND bat.Is_Deleted=0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.timecard_header_id
                                                                        AND tcha.is_deleted = 0
          WHERE ps.invoice_group_id = @P_Invoice_Group_Id
		AND ps.is_deleted = 0

		INSERT INTO #tmp_unconsol_rows
		    (
		        invoice_group_id,
		        invoice_id,
		        batch_id,
		        pay_sheet_id,
		        eor_employee_id,
		        timecard_header_id,
		        batch_type,
		        is_negative_adjustment,
				Client_Id
		    )

		          SELECT          ig.invoice_group_id,
                          inv.invoice_id,
                          tch.Batch_Id AS batch_id,
                          tch.Pay_Sheet_Id AS pay_sheet_id,
                          tch.Eor_Employee_Id AS eor_employee_id,
                          tch.Timecard_Header_Id AS timecard_header_id,
                          pb.Batch_Type AS batch_type,
                          0 AS is_negative_adjustment,
						  ig.Client_Id
          FROM            CapsPay.Pr_Invoice_Group ig
		  JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = ig.Invoice_Group_Id AND inv.Is_Deleted=0
		  JOIN CapsPay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted=0
		  JOIN CapsPay.Tc_Timecard_Header tch ON tch.Batch_Id = pb.Batch_Id AND tch.Is_Deleted=0
		  LEFT JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0
          WHERE ig.invoice_group_id = @P_Invoice_Group_Id
		  AND ig.is_deleted = 0 AND ps.Pay_Sheet_Id IS NULL

		CREATE INDEX IX_#tmp_unconsol_rows_timecard_header_Id ON #tmp_unconsol_rows(Timecard_Header_Id)INCLUDE(Batch_Type,Is_Negative_Adjustment)

		CREATE INDEX IX_#tmp_unconsol_rows_pay_sheet_id ON #tmp_unconsol_rows(pay_sheet_id)

		CREATE INDEX IX_#tmp_unconsol_rows_Batch_Id ON #tmp_unconsol_rows(Batch_Id)

		CREATE INDEX IX_#tmp_unconsol_rows_Invoice_Id ON #tmp_unconsol_rows(Invoice_Id)

		CREATE INDEX IX_#tmp_unconsol_rows_Eor_Employee_Id ON #tmp_unconsol_rows(Eor_Employee_Id)


             

          SET @V_Num_Batches = 0

          SELECT @V_Num_Batches = COUNT(DISTINCT batch_id)
          FROM   #tmp_unconsol_rows

          IF COALESCE(@V_Num_Batches, 0) = 0
            SET @V_Num_Batches = 0
           

          UPDATE tch
          SET   
		   tch.Is_Sick_Time_Processed = 0
          FROM   Capspay.Tc_Timecard_Header tch
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.timecard_header_id = tch.timecard_header_id

          SET @V_Pcg_Rows = @@ROWCOUNT

	  exec capspay.usp_sick_time_process_Chicago @P_Invoice_Group_Id , @P_User_Id, 1
         exec capspay.usp_sick_time_process_west_hollywood @P_Invoice_Group_Id , @P_User_Id, 1
         exec capspay.usp_sick_time_process  @P_Invoice_Group_Id , @P_User_Id, 1
         exec capspay.usp_general_sick_time @P_Invoice_Group_Id , @P_User_Id, 1
         exec capspay.usp_general_pool_sick_time @P_Invoice_Group_Id , @P_User_Id, 1

		
	   UPDATE tch
          SET    pay_sheet_id = NULL
          FROM   Capspay.Tc_Timecard_Header tch
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.timecard_header_id = tch.timecard_header_id

          UPDATE tcded
          SET    is_deleted = 1
          FROM   #tmp_unconsol_rows ucr
                 INNER JOIN Capspay.Tc_Timecard_Deduction tcded ON tcded.timecard_header_id = ucr.timecard_header_id
                                                                   AND SUBSTRING(tcded.note, 1, 16) = 'System Generated'
                                                                   AND tcded.is_deleted = 0

          SET @V_Tcd_Rows = @@ROWCOUNT

          --
		   UPDATE pb
			SET    batch_status = CASE
                                  WHEN is_etc_batch = 1 OR Is_Internal_Use=0 THEN
                                    'Submitted'
                                  ELSE
                                    'Approved'
                                END,
                 is_reviewed = 0,
                 process_status = '',
				 Invoice_Id = NULL
				FROM   Capspay.Pa_Batch pb
			JOIN CapsPay.Pr_Invoice inv
			ON inv.Invoice_Id = pb.Invoice_Id
          WHERE inv.invoice_group_id = @P_Invoice_Group_Id AND pb.Batch_Type = 'FeeOnly'

          UPDATE pb
          SET    batch_status = CASE
                                  WHEN is_etc_batch = 1 OR Is_Internal_Use=0 THEN
                                    'Submitted'
                                  ELSE
                                    'Approved'
                                END,
                 is_reviewed = 0,
                 process_status = '',
			  invoice_id=IIF((pb.batch_type IN('Adjustment', 'Reissue-Checks','FeeOnly')
                   OR (@V_Num_Batches > 1)),NULL,pb.invoice_id)
          FROM   Capspay.Pa_Batch pb
                 INNER JOIN #tmp_unconsol_rows ucr ON pb.batch_id = ucr.batch_id
                                                      AND pb.is_deleted = 0

          SET @V_Bat_Rows = @@ROWCOUNT
          --
          UPDATE inv_sht
          SET    is_deleted = 1
          FROM   Capspay.Pr_Invoice_Sheet inv_sht
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.invoice_id = inv_sht.invoice_id

          SET @V_Ins_Rows = @@ROWCOUNT

          --
          UPDATE eor_tx
          SET    is_deleted = 1
          FROM   Capspay.Ps_Eor_Tax eor_tx
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.timecard_header_id = eor_tx.timecard_header_id
                                                      AND eor_tx.is_deleted = 0

          UPDATE ps_ded
          SET    is_deleted = 1
          FROM   Capspay.Ps_Deduction ps_ded
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.pay_sheet_id = ps_ded.pay_sheet_id
                                                      AND ps_ded.is_deleted = 0

		  UPDATE uncon
		  SET uncon.client_id  = pig.Client_Id
		  FROM  CapsPay.Pr_Invoice_Group AS pig 
		  INNER JOIN #tmp_unconsol_rows uncon
		  ON pig.Invoice_Group_Id = uncon.Invoice_Group_Id
		  AND pig.Is_Deleted  = 0
		  WHERE ISNULL( uncon.client_id , '') = ''

		-- Drop temp tables if they exist
		DROP TABLE IF EXISTS #maxVacation_Accrual_Employee;
		DROP TABLE IF EXISTS #unConsol_Accrual;

		-- Get max Pay_Sheet_Id per employee and client
		SELECT
			ucr.Client_Id,
			ucr.Eor_Employee_Id,
			vapd.Vacation_Accrual_Employee_Id,
			MAX(ps.Pay_Sheet_Id) AS Pay_Sheet_Id_Max
		INTO #maxVacation_Accrual_Employee
		FROM CapsPay.Vacation_Accrual_Process_Data AS vapd
		INNER JOIN CapsPay.Ps_Pay_Sheet ps
			ON ps.Pay_Sheet_Id = vapd.Pay_Sheet_Id
		   AND vapd.Is_Deleted = 0
		   AND ps.Is_Deleted = 0
		INNER JOIN #tmp_unconsol_rows ucr
			ON ucr.Eor_Employee_Id = ps.Eor_Employee_Id
		INNER JOIN CapsPay.Pr_Invoice_Group pig
			ON pig.Client_Id = ucr.Client_Id
		   AND pig.Is_Deleted = 0
		GROUP BY
			ucr.Client_Id,
			ucr.Eor_Employee_Id,
			vapd.Vacation_Accrual_Employee_Id;

		-- Get unconsolidated paysheet vaction accruals
		SELECT
			ucr.Client_Id,
			ucr.Eor_Employee_Id,
			vapd.Vacation_Accrual_Employee_Id,
			vapd.Pay_Sheet_Id,
			vapd.Created_On,
			ps.Paysheet_Vacation_Hours,
			ps.Paysheet_Vacation_Accrued,
			ps.Paysheet_Vacation_Taken
		INTO #unConsol_Accrual
		FROM CapsPay.Vacation_Accrual_Process_Data AS vapd
		INNER JOIN CapsPay.Ps_Pay_Sheet ps
			ON ps.Pay_Sheet_Id = vapd.Pay_Sheet_Id
		   AND ps.Is_Deleted = 0
		   AND vapd.Is_Deleted = 0
		INNER JOIN #tmp_unconsol_rows ucr
			ON ucr.Pay_Sheet_Id = ps.Pay_Sheet_Id;

		-- Update Vacation_Balance for max records minus unconsolidated accrual

		UPDATE ps
		SET ps.Vacation_Balance         = ( ps.Vacation_Balance - uncon.Paysheet_Vacation_Accrued ) + uncon.Paysheet_Vacation_Taken , 
			ps.Vacation_Accrued         = ps.Vacation_Accrued - uncon.Paysheet_Vacation_Accrued,
			ps.Vacation_Taken           = ps.Vacation_Taken   - uncon.Paysheet_Vacation_Taken,
			ps.Vacation_Qualified_Hours = ps.Vacation_Qualified_Hours - uncon.Paysheet_Vacation_Hours
		FROM #maxVacation_Accrual_Employee AS maxemp
		INNER JOIN CapsPay.Ps_Pay_Sheet AS ps
			ON ps.Pay_Sheet_Id = maxemp.Pay_Sheet_Id_Max
		INNER JOIN CapsPay.Vacation_Accrual_Process_Data AS vacpd
			ON vacpd.Pay_Sheet_Id = ps.Pay_Sheet_Id
		   AND vacpd.Is_Deleted = 0
		INNER JOIN #unConsol_Accrual AS uncon
			ON uncon.Client_Id = maxemp.Client_Id
		   AND uncon.Eor_Employee_Id = maxemp.Eor_Employee_Id
		   AND uncon.Vacation_Accrual_Employee_Id = maxemp.Vacation_Accrual_Employee_Id
		   AND uncon.Pay_Sheet_Id <> maxemp.Pay_Sheet_Id_Max;  -- only unconsolidated not the max
		-- vacation balance END


          UPDATE ps_gtn_msg
          SET    is_deleted = 1
          FROM   Capspay.Ps_Gtn_Messages ps_gtn_msg
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.pay_sheet_id = ps_gtn_msg.pay_sheet_id
                                                      AND ps_gtn_msg.is_deleted = 0

          UPDATE pp
          SET    is_deleted = 1
          FROM   Capspay.Ps_Payment pp
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.pay_sheet_id = pp.pay_sheet_id
                                                      AND pp.is_deleted = 0

          UPDATE Capspay.Ps_Pay_Sheet
          SET    is_deleted = 1
          WHERE  invoice_group_id = @P_Invoice_Group_Id
		  AND Is_Deleted=0

          SET @V_Ps_Rows = @@ROWCOUNT

          --
          UPDATE Capspay.Pr_Invoice
          SET    is_deleted = 1
          WHERE  invoice_group_id = @P_Invoice_Group_Id
		  AND Is_Deleted=0

          SET @V_Inv_Rows = @@ROWCOUNT

          --
          UPDATE Capspay.Pr_Invoice_Group
          SET    is_deleted = 1,
		         File_Reference_Id = NULL,
				 Batch_Entry_File_Reference_Id = NULL,
				 Client_Batch_Entry_File_Reference_Id = NULL,
				 Cost_Code_File_Reference_Id = NULL,
				 Approval_Status=NULL,
				 Check_Print_Date=NULL,
				 Is_Auto_Mode=0,
				 Auto_Fields_Updated_On=NULL,
				 Auto_Fields_Updated_By=NULL,
				 Is_Ready_To_Print=0,
				 FR_First_Followed_Up_On=NULL,
				 FR_Followed_Up_Count=NULL,
				 Invoice_Amount=0,
				 is_net_calc_error=0,
				 Is_Invoice_Total_Mismatch=0,
				 is_Approved=0,
				 Approved_on=NULL,
				 Approved_By=NULL 
          WHERE  invoice_group_id = @P_Invoice_Group_Id

          SET @V_Ing_Rows = @@ROWCOUNT


		  --UPDATE unconso_igt
    --   SET    is_deleted = 1
	   --FROM   Capspay.Invoice_Group_Totals unconso_igt
    --   WHERE  Invoice_Group_Id = @P_Invoice_Group_Id
		  --AND Is_Deleted=0

		  --SET @V_inv_total =@@ROWCOUNT
          --
          UPDATE Capspay.Rp_Report_Audit
          SET    remove_datetime = GETDATE(),
                 viewer_id = @P_User_Id
          WHERE  invoice_group_id = @P_Invoice_Group_Id
                 AND remove_datetime IS NULL
                 AND is_user_viewable = 1

          --
          UPDATE tc_msgs
          SET    is_deleted = 1
          FROM   Capspay.Tc_Timecard_Msgs tc_msgs
                 JOIN #tmp_unconsol_rows tmpun ON tmpun.Batch_Id = tc_msgs.Batch_Id
				    AND tc_msgs.Is_Deleted=0

          SET @V_Msg_Rows = @@ROWCOUNT

          -- Delete Recoup Deductions
          UPDATE eor_ded
          SET    is_deleted = 1
          FROM   Capspay.Eo_Eor_Employee_Deduction eor_ded
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.eor_employee_id = eor_ded.eor_employee_id
                                                      AND eor_ded.is_deleted = 0
                 INNER JOIN Capspay.Pr_Deduction_Type ded_type ON ded_type.deduction_type_id = eor_ded.deduction_type_id
                                                                  AND ded_type.Is_Active = 1
                                                                  AND ded_type.is_deleted = 0
                 INNER JOIN Capspay.Su_Lookup lkp ON ded_type.deduction_type = lkp.value
                                                     AND lkp.lookup_name = 'DEDUCTION_TYPE_AUTO_RECOUP'
                                                     AND lkp.is_deleted = 0
          WHERE  eor_ded.invoice_group_id = @P_Invoice_Group_Id

          SET @V_Ded_Rows = @@ROWCOUNT

          -- Delete 1-Time Correction Deductions
          UPDATE tc_ded
          SET    is_deleted = 1
          FROM   Capspay.Tc_Timecard_Deduction tc_ded
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.timecard_header_id = tc_ded.timecard_header_id
                                                      AND tc_ded.is_deleted = 0
                 INNER JOIN Capspay.Pr_Deduction_Type ded_type ON tc_ded.deduction_type_id = ded_type.deduction_type_id
                                                                                   AND ded_type.Is_Active = 1
                                                                  AND ded_type.is_deleted = 0
                 INNER JOIN Capspay.Su_Lookup lkp ON ded_type.deduction_type = lkp.value
                                                     AND (lkp.lookup_name = 'DEDUCTION_TYPE_GARN_CORRECTION'
                                                           OR lkp.lookup_name = 'DEDUCTION_TYPE_MTF_CORRECTION')
                                                     AND lkp.is_deleted = 0

          -- Delete System Generated 1-Time Deductions
          UPDATE tc_ded
          SET    is_deleted = 1,
                 updated_on = GETDATE(),
                 updated_by = @V_P_Iduser
          FROM   Capspay.Tc_Timecard_Deduction tc_ded
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.timecard_header_id = tc_ded.timecard_header_id
                                                      AND tc_ded.is_deleted = 0
                 INNER JOIN Capspay.Pr_Deduction_Type ded_type ON ded_type.deduction_type_id = tc_ded.deduction_type_id
                                                                                   AND ded_type.Is_Active = 1
                                                                  AND ded_type.is_deleted = 0
                 INNER JOIN Capspay.Su_Lookup lkp ON ded_type.deduction_type = lkp.value
                                                     AND lkp.lookup_name = 'DEDUCTION_TYPE_AUTO_OFFSET'
                                                     AND lkp.value = 'OSET'
                                                     AND lkp.is_deleted = 0

          -- Un-Delete Off-Setting Garnishment and MTF Deductions (outside "Weekly Window")
          UPDATE tc_ded
          SET    is_deleted = 0
          FROM   Capspay.Tc_Timecard_Deduction tc_ded
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.timecard_header_id = tc_ded.timecard_header_id
                                                      AND tc_ded.is_deleted = 1
                 INNER JOIN Capspay.Pr_Deduction_Type ded_type ON ded_type.deduction_type_id = tc_ded.deduction_type_id
                                                                                   AND ded_type.Is_Active = 1
                                                                  AND ded_type.is_deleted = 0
                 INNER JOIN Capspay.Su_Lookup lkp ON ded_type.deduction_type = lkp.value
                                                     AND lkp.lookup_name = 'DEDUCTION_TYPE_AUTO_OFFSET'
                                                     AND (lkp.value = 'OSETGARN2'
                                                           OR lkp.value = 'OSETMTF2')
                                                     AND lkp.is_deleted = 0

          -- Update timecard_billing so billed_on does not get re-adjusted 
/*          UPDATE tcb
          SET    update_count = 1
          FROM   Capspay.Tc_Timecard_Billing_Workers_Comp tcb
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.timecard_header_id = tcb.timecard_header_id
                                                      AND tcb.is_deleted = 0
                                                      AND tcb.update_count = 0
                                                      AND ucr.is_negative_adjustment = 1
                                                      AND ucr.batch_type = 'Adjustment'
*/
          UPDATE tcb
          SET    tcb.is_deleted = 1, tcb.update_count=
IIF(tcb.update_count = 0 and ucr.is_negative_adjustment=1 and ucr.batch_type = 'Adjustment',1,tcb.update_count)
          FROM   Capspay.Tc_Timecard_Billing_Workers_Comp tcb
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.timecard_header_id = tcb.timecard_header_id
          WHERE  tcb.is_deleted = 0
/*
          UPDATE tcb
          SET    update_count = 1
          FROM   Capspay.Tc_Timecard_Billing_Tax tcb
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.timecard_header_id = tcb.timecard_header_id
                                                      AND tcb.is_deleted = 0
                                                      AND tcb.update_count = 0
                                                      AND ucr.is_negative_adjustment = 1
                                                      AND ucr.batch_type = 'Adjustment'
*/
          UPDATE tcb
          SET    tcb.is_deleted = 1, tcb.update_count=
IIF(tcb.update_count = 0 and ucr.is_negative_adjustment=1 and ucr.batch_type = 'Adjustment',1,tcb.update_count)
          FROM   Capspay.Tc_Timecard_Billing_Tax tcb
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.timecard_header_id = tcb.timecard_header_id
          WHERE  tcb.is_deleted = 0
/*
          UPDATE tcb
          SET    update_count = 1
          FROM   Capspay.Tc_Timecard_Billing_Deduction tcb
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.timecard_header_id = tcb.timecard_header_id
                                                      AND tcb.is_deleted = 0
                                                      AND tcb.update_count = 0
                                                      AND ucr.is_negative_adjustment = 1
                                                      AND ucr.batch_type = 'Adjustment'
*/
          UPDATE tcb
          SET    tcb.is_deleted = 1, tcb.update_count=
IIF(tcb.update_count = 0 and ucr.is_negative_adjustment=1 and ucr.batch_type = 'Adjustment',1,tcb.update_count)
          FROM   Capspay.Tc_Timecard_Billing_Deduction tcb
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.timecard_header_id = tcb.timecard_header_id
          WHERE  tcb.is_deleted = 0
/*
          UPDATE tcb
          SET    update_count = 1
          FROM   Capspay.Tc_Timecard_Billing_Fee tcb
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.timecard_header_id = tcb.timecard_header_id
                                                      AND tcb.is_deleted = 0
                                                      AND tcb.update_count = 0
                                                      AND ucr.is_negative_adjustment = 1
                                                      AND ucr.batch_type = 'Adjustment'
*/
          UPDATE tcb
          SET    tcb.is_deleted = 1, tcb.update_count=IIF(tcb.update_count = 0 and ucr.is_negative_adjustment=1 and ucr.batch_type = 'Adjustment',
														  1,tcb.update_count)
          FROM   Capspay.Tc_Timecard_Billing_Fee tcb
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.timecard_header_id = tcb.timecard_header_id
          WHERE  tcb.is_deleted = 0

          -- Delete Garnishment Credits for this Invoice Group (outside "Weekly Window")
          UPDATE Capspay.Eo_Eor_Employee_Garnishment_Credit
          SET    is_deleted = 1
          WHERE  invoice_group_id = @P_Invoice_Group_Id
                 AND amount >= 0

          -- Delete MTF Credits for this Invoice Group (outside "Weekly Window")
          UPDATE Capspay.Eo_Eor_Employee_Minor_Trust_Fund_Credit
          SET    is_deleted = 1
          WHERE  invoice_group_id = @P_Invoice_Group_Id
                 AND amount >= 0

          SET @V_Tot_Rows = @V_Msg_Rows + @V_Ing_Rows + @V_Inv_Rows
                            + @V_Ps_Rows + @V_Ins_Rows + @V_Bat_Rows
                            + @V_Tcd_Rows + @V_Pcg_Rows + @V_Ded_Rows
							--+ @V_inv_total
          SET @P_Row_Count_Op = @V_Tot_Rows

          --EXECUTE Capspay.usp_gtn_delete_1_time_deductions
          --  @P_Invoice_Group_Id,
          --  @P_User_Id

          IF OBJECT_ID('tempdb..#tmp_timecard_deduction') IS NOT NULL
            DROP TABLE #tmp_timecard_deduction

			CREATE TABLE #tmp_timecard_deduction(timecard_deduction_id BIGINT NOT NULL);

          INSERT INTO            #tmp_timecard_deduction
		  SELECT          tc_ded.timecard_deduction_id          
          FROM          #tmp_unconsol_rows tch
          INNER JOIN      Capspay.Tc_Timecard_Deduction tc_ded ON tc_ded.timecard_header_id = tch.timecard_header_id
                                                                  AND tc_ded.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee_Deduction eor_ded ON eor_ded.eor_employee_deduction_id = tc_ded.eor_employee_deduction_id
		  INNER JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Id = tch.Invoice_Id
		  AND inv.Is_Deleted=0
          WHERE      (eor_ded.effective_date > @V_Pay_Date
                                     OR eor_ded.is_active = 0
                                     OR eor_ded.is_deleted = 1)
					AND tch.Is_Negative_Adjustment= 0

          INSERT INTO            #tmp_timecard_deduction
		  SELECT          tc_ded.timecard_deduction_id          
          FROM          #tmp_unconsol_rows tch
          INNER JOIN      Capspay.Tc_Timecard_Deduction tc_ded ON tc_ded.timecard_header_id = tch.timecard_header_id
                                                                  AND tc_ded.is_deleted = 0
          INNER JOIN Capspay.Hg_Union_Contract_Deduction un_ded ON un_ded.union_contract_deduction_id = tc_ded.union_contract_deduction_id
		  INNER JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Id = tch.Invoice_Id
		  AND inv.Is_Deleted=0
          WHERE      (un_ded.effective_date > @V_Pay_Date
                                     OR un_ded.is_active = 0
                                     OR un_ded.is_deleted = 1)
					AND tch.Is_Negative_Adjustment= 0

          INSERT INTO            #tmp_timecard_deduction
		  SELECT          tc_ded.timecard_deduction_id          
          FROM          #tmp_unconsol_rows tch
          INNER JOIN      Capspay.Tc_Timecard_Deduction tc_ded ON tc_ded.timecard_header_id = tch.timecard_header_id
                                                                  AND tc_ded.is_deleted = 0
          INNER JOIN Capspay.Pa_Batch_Deduction pb_ded ON tc_ded.batch_deduction_id = pb_ded.batch_deduction_id
		  INNER JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Id = tch.Invoice_Id
		  AND inv.Is_Deleted=0
          WHERE      pb_ded.is_deleted = 1
					AND tch.Is_Negative_Adjustment= 0

          UPDATE tc_ded
          SET    is_deleted = 1,
                 updated_on = GETDATE(),
                 updated_by = @P_User_Id
          FROM   Capspay.Tc_Timecard_Deduction tc_ded
                 INNER JOIN #tmp_timecard_deduction tcded ON tc_ded.timecard_deduction_id = tcded.timecard_deduction_id

          TRUNCATE TABLE #tmp_timecard_deduction

          -- Now "Zero out" calculated amounts
          INSERT INTO #tmp_timecard_deduction
          SELECT          tc_ded.timecard_deduction_id
          FROM         #tmp_unconsol_rows tch
          INNER JOIN Capspay.Tc_Timecard_Deduction tc_ded ON tc_ded.timecard_header_id = tch.timecard_header_id
                                                    AND  tch.is_negative_adjustment=0   AND tc_ded.is_deleted = 0
		  INNER JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Id = tch.Invoice_Id
		  AND inv.Is_Deleted=0

          UPDATE tc_ded
          SET    amount = 0.00,
                 updated_on = GETDATE(),
                 updated_by = @P_User_Id
          FROM   Capspay.Tc_Timecard_Deduction tc_ded
                 INNER JOIN #tmp_timecard_deduction tcded ON tcded.timecard_deduction_id = tc_ded.timecard_deduction_id

		  UPDATE sick_ps
		  SET    sick_ps.is_deleted = 1,
			  sick_ps.updated_by = @P_User_Id,
			  sick_ps.updated_On = GETDATE()
		  FROM   Capspay.Sick_Time_Pay_Sheet sick_ps
				 INNER JOIN #tmp_unconsol_rows unsheet ON unsheet.pay_sheet_id = sick_ps.pay_sheet_id
		  WHERE  sick_ps.is_deleted = 0

               UPDATE vacc_pross
               SET    vacc_pross.is_deleted = 1,
                     vacc_pross.updated_by = @P_User_Id,
                     vacc_pross.updated_On = GETDATE()
               FROM   Capspay.Vacation_Accrual_Process_Data vacc_pross
                     INNER JOIN #tmp_unconsol_rows unsheet ON unsheet.pay_sheet_id = vacc_pross.pay_sheet_id
               WHERE  vacc_pross.is_deleted = 0


          IF OBJECT_ID('tempdb..#tmp_timecard_deduction') IS NOT NULL
            DROP TABLE #tmp_timecard_deduction

          IF OBJECT_ID('tempdb..#tmp_unconsol_rows') IS NOT NULL
            DROP TABLE #tmp_unconsol_rows
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

GO
