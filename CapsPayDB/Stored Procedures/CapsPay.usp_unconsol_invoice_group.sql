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

      BEGIN Try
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

          SELECT          ing.invoice_group_id,
                          inv.invoice_id,
                          bat.batch_id,
                          ps.pay_sheet_id,
                          ps.eor_employee_id,
                          tch.timecard_header_id,
                          bat.batch_type,
                          tcha.is_negative_adjustment
          INTO            #tmp_unconsol_rows
          FROM            Capspay.Pr_Invoice_Group ing
          INNER JOIN      Capspay.Pr_Invoice inv ON inv.invoice_group_id = ing.invoice_group_id
                                                    AND inv.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch bat ON inv.invoice_id = bat.invoice_id
                                                  AND bat.is_deleted = 0
          LEFT OUTER JOIN Capspay.Ps_Pay_Sheet ps ON ps.invoice_group_id = ing.invoice_group_id
                                                     AND ps.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = bat.batch_id
                                                            AND ps.pay_sheet_id = tch.pay_sheet_id
                                                            AND tch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.timecard_header_id
                                                                        AND tcha.is_deleted = 0
          WHERE ing.invoice_group_id = @P_Invoice_Group_Id
		AND ing.is_deleted = 0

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

          --
          UPDATE Capspay.Tc_Timecard_Header
          SET    pay_sheet_id = NULL
          FROM   Capspay.Tc_Timecard_Header tch
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.timecard_header_id = tch.timecard_header_id

          SET @V_Pcg_Rows = @@ROWCOUNT

          UPDATE Capspay.Tc_Timecard_Deduction
          SET    is_deleted = 1
          FROM   #tmp_unconsol_rows ucr
                 INNER JOIN Capspay.Tc_Timecard_Deduction tcded ON tcded.timecard_header_id = ucr.timecard_header_id
                                                                   AND SUBSTRING(tcded.note, 1, 16) = 'System Generated'
                                                                   AND tcded.is_deleted = 0

          SET @V_Tcd_Rows = @@ROWCOUNT

          --
          UPDATE Capspay.Pa_Batch
          SET    batch_status = CASE
                                  WHEN is_etc_batch = 1 THEN
                                    'Submitted'
                                  ELSE
                                    'Approved'
                                END,
                 is_reviewed = 0,
                 process_status = '',
			  invoice_id=IIF((pb.batch_type IN('Adjustment', 'Reissue-Checks', 'FeeOnly')
                   OR (@V_Num_Batches > 1)),NULL,pb.invoice_id)
          FROM   Capspay.Pa_Batch pb
                 INNER JOIN #tmp_unconsol_rows ucr ON pb.batch_id = ucr.batch_id
                                                      AND pb.is_deleted = 0

          SET @V_Bat_Rows = @@ROWCOUNT
          --
          UPDATE Capspay.Pr_Invoice_Sheet
          SET    is_deleted = 1
          FROM   Capspay.Pr_Invoice_Sheet inv_sht
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.invoice_id = inv_sht.invoice_id

          SET @V_Ins_Rows = @@ROWCOUNT

          --
          UPDATE Capspay.Ps_Eor_Tax
          SET    is_deleted = 1
          FROM   Capspay.Ps_Eor_Tax eor_tx
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.timecard_header_id = eor_tx.timecard_header_id
                                                      AND eor_tx.is_deleted = 0

          UPDATE Capspay.Ps_Deduction
          SET    is_deleted = 1
          FROM   Capspay.Ps_Deduction ps_ded
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.pay_sheet_id = ps_ded.pay_sheet_id
                                                      AND ps_ded.is_deleted = 0

          UPDATE Capspay.Ps_Gtn_Messages
          SET    is_deleted = 1
          FROM   Capspay.Ps_Gtn_Messages ps_gtn_msg
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.pay_sheet_id = ps_gtn_msg.pay_sheet_id
                                                      AND ps_gtn_msg.is_deleted = 0

          UPDATE Capspay.Ps_Payment
          SET    is_deleted = 1
          FROM   Capspay.Ps_Payment pp
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.pay_sheet_id = pp.pay_sheet_id
                                                      AND pp.is_deleted = 0

          UPDATE Capspay.Ps_Pay_Sheet
          SET    is_deleted = 1
          WHERE  invoice_group_id = @P_Invoice_Group_Id

          SET @V_Ps_Rows = @@ROWCOUNT

          --
          UPDATE Capspay.Pr_Invoice
          SET    is_deleted = 1
          WHERE  invoice_group_id = @P_Invoice_Group_Id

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
				 Is_Ready_To_Print=0
          WHERE  invoice_group_id = @P_Invoice_Group_Id

          SET @V_Ing_Rows = @@ROWCOUNT

          --
          UPDATE Capspay.Rp_Report_Audit
          SET    remove_datetime = GETDATE(),
                 viewer_id = @P_User_Id
          WHERE  invoice_group_id = @P_Invoice_Group_Id
                 AND remove_datetime IS NULL
                 AND is_user_viewable = 1

          --
          UPDATE Capspay.Tc_Timecard_Msgs
          SET    is_deleted = 1
          FROM   Capspay.Tc_Timecard_Msgs tc_msgs
                 INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tc_msgs.batch_id
                                                   AND pb.is_deleted = 0
                 INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                      AND inv.is_deleted = 0
          WHERE  inv.invoice_group_id = @P_Invoice_Group_Id

          SET @V_Msg_Rows = @@ROWCOUNT

          -- Delete Recoup Deductions
          UPDATE Capspay.Eo_Eor_Employee_Deduction
          SET    is_deleted = 1
          FROM   Capspay.Eo_Eor_Employee_Deduction eor_ded
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.eor_employee_id = eor_ded.eor_employee_id
                                                      AND eor_ded.is_deleted = 0
                 INNER JOIN Capspay.Pr_Deduction_Type ded_type ON ded_type.deduction_type_id = eor_ded.deduction_type_id
                                                                  AND ded_type.is_deleted = 0
                 INNER JOIN Capspay.Su_Lookup lkp ON ded_type.deduction_type = lkp.value
                                                     AND lkp.lookup_name = 'DEDUCTION_TYPE_AUTO_RECOUP'
                                                     AND lkp.is_deleted = 0
          WHERE  eor_ded.invoice_group_id = @P_Invoice_Group_Id

          SET @V_Ded_Rows = @@ROWCOUNT

          -- Delete 1-Time Correction Deductions
          UPDATE Capspay.Tc_Timecard_Deduction
          SET    is_deleted = 1
          FROM   Capspay.Tc_Timecard_Deduction tc_ded
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.timecard_header_id = tc_ded.timecard_header_id
                                                      AND tc_ded.is_deleted = 0
                 INNER JOIN Capspay.Pr_Deduction_Type ded_type ON tc_ded.deduction_type_id = ded_type.deduction_type_id
                                                                  AND ded_type.is_deleted = 0
                 INNER JOIN Capspay.Su_Lookup lkp ON ded_type.deduction_type = lkp.value
                                                     AND (lkp.lookup_name = 'DEDUCTION_TYPE_GARN_CORRECTION'
                                                           OR lkp.lookup_name = 'DEDUCTION_TYPE_MTF_CORRECTION')
                                                     AND lkp.is_deleted = 0

          -- Delete System Generated 1-Time Deductions
          UPDATE Capspay.Tc_Timecard_Deduction
          SET    is_deleted = 1,
                 updated_on = GETDATE(),
                 updated_by = @V_P_Iduser
          FROM   Capspay.Tc_Timecard_Deduction tc_ded
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.timecard_header_id = tc_ded.timecard_header_id
                                                      AND tc_ded.is_deleted = 0
                 INNER JOIN Capspay.Pr_Deduction_Type ded_type ON ded_type.deduction_type_id = tc_ded.deduction_type_id
                                                                  AND ded_type.is_deleted = 0
                 INNER JOIN Capspay.Su_Lookup lkp ON ded_type.deduction_type = lkp.value
                                                     AND lkp.lookup_name = 'DEDUCTION_TYPE_AUTO_OFFSET'
                                                     AND lkp.value = 'OSET'
                                                     AND lkp.is_deleted = 0

          -- Un-Delete Off-Setting Garnishment and MTF Deductions (outside "Weekly Window")
          UPDATE Capspay.Tc_Timecard_Deduction
          SET    is_deleted = 0
          FROM   Capspay.Tc_Timecard_Deduction tc_ded
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.timecard_header_id = tc_ded.timecard_header_id
                                                      AND tc_ded.is_deleted = 1
                 INNER JOIN Capspay.Pr_Deduction_Type ded_type ON ded_type.deduction_type_id = tc_ded.deduction_type_id
                                                                  AND ded_type.is_deleted = 0
                 INNER JOIN Capspay.Su_Lookup lkp ON ded_type.deduction_type = lkp.value
                                                     AND lkp.lookup_name = 'DEDUCTION_TYPE_AUTO_OFFSET'
                                                     AND (lkp.value = 'OSETGARN2'
                                                           OR lkp.value = 'OSETMTF2')
                                                     AND lkp.is_deleted = 0

          -- Update timecard_billing so billed_on does not get re-adjusted 
          UPDATE Capspay.Tc_Timecard_Billing_Workers_Comp
          SET    update_count = 1
          FROM   Capspay.Tc_Timecard_Billing_Workers_Comp tcb
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.timecard_header_id = tcb.timecard_header_id
                                                      AND tcb.is_deleted = 0
                                                      AND tcb.update_count = 0
                                                      AND ucr.is_negative_adjustment = 1
                                                      AND ucr.batch_type = 'Adjustment'

          UPDATE Capspay.Tc_Timecard_Billing_Workers_Comp
          SET    is_deleted = 1
          FROM   Capspay.Tc_Timecard_Billing_Workers_Comp tcb
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.timecard_header_id = tcb.timecard_header_id
          WHERE  tcb.is_deleted = 0

          UPDATE Capspay.Tc_Timecard_Billing_Tax
          SET    update_count = 1
          FROM   Capspay.Tc_Timecard_Billing_Tax tcb
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.timecard_header_id = tcb.timecard_header_id
                                                      AND tcb.is_deleted = 0
                                                      AND tcb.update_count = 0
                                                      AND ucr.is_negative_adjustment = 1
                                                      AND ucr.batch_type = 'Adjustment'

          UPDATE Capspay.Tc_Timecard_Billing_Tax
          SET    is_deleted = 1
          FROM   Capspay.Tc_Timecard_Billing_Tax tcb
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.timecard_header_id = tcb.timecard_header_id
          WHERE  tcb.is_deleted = 0

          UPDATE Capspay.Tc_Timecard_Billing_Deduction
          SET    update_count = 1
          FROM   Capspay.Tc_Timecard_Billing_Deduction tcb
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.timecard_header_id = tcb.timecard_header_id
                                                      AND tcb.is_deleted = 0
                                                      AND tcb.update_count = 0
                                                      AND ucr.is_negative_adjustment = 1
                                                      AND ucr.batch_type = 'Adjustment'

          UPDATE Capspay.Tc_Timecard_Billing_Deduction
          SET    is_deleted = 1
          FROM   Capspay.Tc_Timecard_Billing_Deduction tcb
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.timecard_header_id = tcb.timecard_header_id
          WHERE  tcb.is_deleted = 0

          UPDATE Capspay.Tc_Timecard_Billing_Fee
          SET    update_count = 1
          FROM   Capspay.Tc_Timecard_Billing_Fee tcb
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.timecard_header_id = tcb.timecard_header_id
                                                      AND tcb.is_deleted = 0
                                                      AND tcb.update_count = 0
                                                      AND ucr.is_negative_adjustment = 1
                                                      AND ucr.batch_type = 'Adjustment'

          UPDATE Capspay.Tc_Timecard_Billing_Fee
          SET    is_deleted = 1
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
          SET @P_Row_Count_Op = @V_Tot_Rows

          --EXECUTE Capspay.usp_gtn_delete_1_time_deductions
          --  @P_Invoice_Group_Id,
          --  @P_User_Id

          IF OBJECT_ID('tempdb..#tmp_timecard_deduction') IS NOT NULL
            DROP TABLE #tmp_timecard_deduction

          SELECT          tc_ded.timecard_deduction_id
          INTO            #tmp_timecard_deduction
          FROM            Capspay.Pr_Invoice inv
          INNER JOIN      Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id                                                    
                                                    AND inv.is_deleted = 0
                                                    AND pb.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                         AND ig.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                            AND tch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                        
          INNER LOOP JOIN      Capspay.Tc_Timecard_Deduction tc_ded ON tc_ded.timecard_header_id = tch.timecard_header_id
                                                                  AND tc_ded.is_deleted = 0
          LEFT LOOP JOIN Capspay.Eo_Eor_Employee_Deduction eor_ded ON eor_ded.eor_employee_deduction_id = tc_ded.eor_employee_deduction_id
          LEFT OUTER JOIN Capspay.Hg_Union_Contract_Deduction un_ded ON un_ded.union_contract_deduction_id = tc_ded.union_contract_deduction_id
          LEFT OUTER JOIN Capspay.Pa_Batch_Deduction pb_ded ON tc_ded.batch_deduction_id = pb_ded.batch_deduction_id
          WHERE     inv.invoice_group_id = @P_Invoice_Group_Id AND ((tc_ded.update_count = 0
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
                               AND pb_ded.is_deleted = 1))
					AND ISNULL(tcha.Is_Negative_Adjustment,0) =0

          UPDATE Capspay.Tc_Timecard_Deduction
          SET    is_deleted = 1,
                 updated_on = GETDATE(),
                 updated_by = @P_User_Id
          FROM   Capspay.Tc_Timecard_Deduction tc_ded
                 INNER JOIN #tmp_timecard_deduction tcded ON tc_ded.timecard_deduction_id = tcded.timecard_deduction_id
			  LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id=tc_ded.Timecard_Header_Id AND tcha.Is_Deleted=0
			  WHERE ISNULL(tcha.Is_Negative_Adjustment,0) =0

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
			 WHERE ISNULL(tcha.Is_Negative_Adjustment,0) =0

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
