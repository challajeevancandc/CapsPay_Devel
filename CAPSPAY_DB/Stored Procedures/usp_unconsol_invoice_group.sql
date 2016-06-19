SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_unconsol_invoice_group] @p_Invoice_Group_Id BIGINT,
                                                    @p_User_id          INT,
                                                    @p_row_count_OP     INT OUTPUT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @v_ig_status VARCHAR(255)
      DECLARE @v_error_message VARCHAR(100)
      DECLARE @v_num_batches INT
      DECLARE @v_pcg_rows INT
      DECLARE @v_tcd_rows INT
      DECLARE @v_bat_rows INT
      DECLARE @v_ins_rows INT
      DECLARE @v_ps_rows INT
      DECLARE @v_inv_rows INT
      DECLARE @v_ing_rows INT
      DECLARE @v_msg_rows INT
      DECLARE @v_ded_rows INT
      DECLARE @v_p_idUser INT
      DECLARE @v_tot_rows INT

      BEGIN TRY
          IF @p_Invoice_Group_Id = 0
              OR @p_User_id = 0
            BEGIN
                SET @p_row_count_OP = -1

                RETURN
            END

          SET @p_row_count_OP = 0
          SET @v_error_message = ''
          SET @v_ig_status = ''

          SELECT @v_ig_status = ig.status
          FROM   CapsPay.pr_invoice_group ig
          WHERE  ig.invoice_group_id = @p_Invoice_Group_Id

          IF @v_ig_status NOT IN('Processed', 'Open', 'Errored')
            BEGIN
                SET @p_row_count_OP = -1
                SET @v_error_message = 'Cannot unconsolidate.  Status = '
                                       + @v_ig_status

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
          FROM            CapsPay.pr_invoice_group ing
          INNER JOIN      CapsPay.pr_invoice inv ON inv.invoice_group_id = ing.invoice_group_id
                                                    AND inv.is_deleted = 0
                                                    AND ing.is_deleted = 0
                                                    AND ing.invoice_group_id = @p_Invoice_Group_Id
          INNER JOIN      CapsPay.pa_batch bat ON inv.invoice_id = bat.invoice_id
                                                  AND bat.is_deleted = 0
          LEFT OUTER JOIN CapsPay.ps_pay_sheet ps ON ps.invoice_group_id = ing.invoice_group_id
                                                     AND ps.is_deleted = 0
          LEFT OUTER JOIN CapsPay.tc_timecard_header tch ON tch.Batch_Id = bat.Batch_Id AND ps.pay_sheet_id = tch.pay_sheet_id
                                                            AND tch.is_deleted = 0
          LEFT OUTER JOIN CapsPay.tc_timecard_header_adjustment tcha ON tcha.timecard_header_adjustment_id = tch.Timecard_Header_Id
                                                                        AND tcha.is_deleted = 0

          SET @v_num_batches = 0

          SELECT @v_num_batches = COUNT(DISTINCT batch_id)
          FROM   #tmp_unconsol_rows

          IF COALESCE(@v_num_batches, 0) = 0
            SET @v_num_batches = 0

          --
          UPDATE CapsPay.tc_timecard_header
          SET    pay_sheet_id = NULL
          FROM   CapsPay.tc_timecard_header tch
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.timecard_header_id = tch.timecard_header_id

          SET @v_pcg_rows = @@ROWCOUNT

          UPDATE CapsPay.tc_timecard_deduction
          SET    is_deleted = 1
          FROM   #tmp_unconsol_rows ucr
                 INNER JOIN CapsPay.tc_timecard_deduction tcded ON tcded.timecard_header_id = ucr.timecard_header_id
                                                                   AND SUBSTRING(tcded.note, 1, 16) = 'System Generated'
                                                                   AND tcded.is_deleted = 0

          SET @v_tcd_rows = @@ROWCOUNT

          --
          UPDATE CapsPay.pa_batch
          SET    batch_status = CASE
                                  WHEN is_etc_batch = 1 THEN
                                    'Submitted'
                                  ELSE
                                    'Approved'
                                END,
                 is_reviewed = 0,
                 process_status = ''
          FROM   CapsPay.pa_batch bat
                 INNER JOIN #tmp_unconsol_rows ucr ON bat.Batch_Id = ucr.Batch_Id
                                                      AND bat.Is_deleted = 0

          SET @v_bat_rows = @@ROWCOUNT

          --
          UPDATE CapsPay.pa_batch
          SET    invoice_id = NULL
          FROM   CapsPay.pa_batch pb
                 INNER JOIN #tmp_unconsol_rows ucr ON pb.batch_id = ucr.batch_id
                                                      AND pb.is_deleted = 0
          WHERE  (pb.batch_type IN('Adjustment', 'Reissue-Checks', 'FeeOnly')
                   OR (@v_num_batches > 1))

          --
          UPDATE CapsPay.pr_invoice_sheet
          SET    is_deleted = 1
          FROM   CapsPay.pr_invoice_sheet inv_sht
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.invoice_id = inv_sht.invoice_id

          SET @v_ins_rows = @@ROWCOUNT

          --
          UPDATE CapsPay.ps_eor_tax
          SET    is_deleted = 1
          FROM   CapsPay.ps_eor_tax eor_tx
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.timecard_header_id = eor_tx.timecard_header_id
                                                      AND eor_tx.is_deleted = 0
                 INNER JOIN CapsPay.tc_timecard_header tch ON tch.pay_sheet_id = ucr.pay_sheet_id
                                                              AND tch.is_deleted = 0

          --SET @eort_rows = ROW_COUNT();
          --
          UPDATE CapsPay.ps_deduction
          SET    is_deleted = 1
          FROM   CapsPay.ps_deduction ps_ded
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.pay_sheet_id = ps_ded.pay_sheet_id
                                                      AND ps_ded.is_deleted = 0

          --SET @eort_rows = ROW_COUNT();
          --
          UPDATE CapsPay.ps_gtn_messages
          SET    is_deleted = 1
          FROM   CapsPay.ps_gtn_messages ps_gtn_msg
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.pay_sheet_id = ps_gtn_msg.pay_sheet_id
                                                      AND ps_gtn_msg.is_deleted = 0

          --SET @eort_rows = ROW_COUNT();
          --
          UPDATE CapsPay.ps_payment
          SET    is_deleted = 1
          FROM   CapsPay.ps_payment pp
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.pay_sheet_id = pp.pay_sheet_id
                                                      AND pp.is_deleted = 0

          --SET @eort_rows = ROW_COUNT();
          --
          UPDATE CapsPay.ps_pay_sheet
          SET    is_deleted = 1
          WHERE  invoice_group_id = @p_Invoice_Group_Id

          SET @v_ps_rows = @@ROWCOUNT

          --
          UPDATE CapsPay.pr_invoice
          SET    is_deleted = 1
          WHERE  invoice_group_id = @p_Invoice_Group_Id

          SET @v_inv_rows = @@ROWCOUNT

          --
          UPDATE CapsPay.pr_invoice_group
          SET    is_deleted = 1
          WHERE  invoice_group_id = @p_Invoice_Group_Id

          SET @v_ing_rows = @@ROWCOUNT

          --
          UPDATE CapsPay.rp_report_audit
          SET    remove_datetime = GETDATE(),
                 viewer_id = @p_User_id
          WHERE  invoice_group_id = @p_Invoice_Group_Id
                 AND remove_datetime IS NULL
                 AND is_user_viewable = 1

          --
          UPDATE CapsPay.tc_timecard_msgs
          SET    is_deleted = 1
          FROM   CapsPay.tc_timecard_msgs tc_msgs
                 INNER JOIN CapsPay.pa_batch pb ON pb.batch_id = tc_msgs.batch_id
                                                   AND pb.is_deleted = 0
                 INNER JOIN CapsPay.pr_invoice inv ON inv.invoice_id = pb.invoice_id
                                                      AND inv.is_deleted = 0
          WHERE  inv.invoice_group_id = @p_Invoice_Group_Id

          SET @v_msg_rows = @@ROWCOUNT

          --
          -- 
          -- Delete Recoup Deductions
          -- 
          UPDATE CapsPay.eo_eor_employee_deduction
          SET    is_deleted = 1
          FROM   CapsPay.eo_eor_employee_deduction eor_ded
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.eor_employee_id = eor_ded.eor_employee_id
                                                      AND eor_ded.is_deleted = 0
                 INNER JOIN CapsPay.pr_deduction_type ded_type ON ded_type.deduction_type_id = eor_ded.deduction_type_id
                                                                  AND ded_type.Is_Deleted = 0
                 INNER JOIN CapsPay.su_lookup lkp ON ded_type.deduction_type = lkp.value
                                                     AND lkp.lookup_name = 'DEDUCTION_TYPE_AUTO_RECOUP'
                                                     AND lkp.is_deleted = 0
          WHERE  eor_ded.invoice_group_id = @p_Invoice_Group_Id

          SET @v_ded_rows = @@ROWCOUNT

          --
          -- 
          -- Delete 1-Time Correction Deductions
          -- 
          UPDATE CapsPay.tc_timecard_deduction
          SET    is_deleted = 1
          FROM   CapsPay.tc_timecard_deduction tc_ded
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.timecard_header_id = tc_ded.timecard_header_id
                                                      AND tc_ded.is_deleted = 0
                 INNER JOIN CapsPay.pr_deduction_type ded_type ON tc_ded.deduction_type_id = ded_type.deduction_type_id
                                                                  AND ded_type.is_deleted = 0
                 INNER JOIN CapsPay.su_lookup lkp ON ded_type.deduction_type = lkp.value
                                                     AND (lkp.lookup_name = 'DEDUCTION_TYPE_GARN_CORRECTION'
                                                           OR lkp.lookup_name = 'DEDUCTION_TYPE_MTF_CORRECTION')
                                                     AND lkp.is_deleted = 0

          --
          -- Delete System Generated 1-Time Deductions
          --
          UPDATE CapsPay.tc_timecard_deduction
          SET    is_deleted = 1,
                 updated_on = GETDATE(),
                 updated_by = @v_p_idUser
          FROM   CapsPay.tc_timecard_deduction tc_ded
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.timecard_header_id = tc_ded.timecard_header_id
                                                      AND tc_ded.is_deleted = 0
                 INNER JOIN CapsPay.pr_deduction_type ded_type ON ded_type.deduction_type_id = tc_ded.deduction_type_id
                                                                  AND ded_type.is_deleted = 0
                 INNER JOIN CapsPay.su_lookup lkp ON ded_type.deduction_type = lkp.value
                                                     AND lkp.lookup_name = 'DEDUCTION_TYPE_AUTO_OFFSET'
                                                     AND lkp.value = 'OSET'
                                                     AND lkp.is_deleted = 0

          -- 
          -- Un-Delete Off-Setting Garnishment and MTF Deductions (outside "Weekly Window")
          -- 
          UPDATE CapsPay.tc_timecard_deduction
          SET    is_deleted = 0
          FROM   CapsPay.tc_timecard_deduction tc_ded
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.timecard_header_id = tc_ded.Timecard_Header_Id
                                                      AND tc_ded.is_deleted = 1 -- or 0?
                 INNER JOIN CapsPay.pr_deduction_type ded_type ON ded_type.deduction_type_id = tc_ded.deduction_type_id
                                                                  AND ded_type.is_deleted = 0
                 INNER JOIN CapsPay.su_lookup lkp ON ded_type.deduction_type = lkp.value
                                                     AND lkp.lookup_name = 'DEDUCTION_TYPE_AUTO_OFFSET'
                                                     AND (lkp.value = 'OSETGARN2'
                                                           OR lkp.value = 'OSETMTF2')
                                                     AND lkp.is_deleted = 0

          -- 
          -- Update timecard_billing so billed_on does not get re-adjusted 
          -- 
          --UPDATE CapsPay.Tc_Timecard_Billing_Fringe
          --SET    update_count = 1
          --FROM   CapsPay.Tc_Timecard_Billing_Fringe tcb
          --       INNER JOIN #tmp_unconsol_rows ucr ON ucr.timecard_header_id = tcb.timecard_header_id
          --                                            AND tcb.is_deleted = 0
          --                                            AND tcb.update_count = 0
          --                                            AND ucr.is_negative_adjustment = 1
          --                                            AND ucr.batch_type = 'Adjustment'
          UPDATE CapsPay.Tc_Timecard_Billing_Workers_Comp
          SET    update_count = 1
          FROM   CapsPay.Tc_Timecard_Billing_Workers_Comp tcb
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.timecard_header_id = tcb.timecard_header_id
                                                      AND tcb.is_deleted = 0
                                                      AND tcb.update_count = 0
                                                      AND ucr.is_negative_adjustment = 1
                                                      AND ucr.batch_type = 'Adjustment'
          
		UPDATE CapsPay.Tc_Timecard_Billing_Tax
          SET    update_count = 1
          FROM   CapsPay.Tc_Timecard_Billing_Tax tcb
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.timecard_header_id = tcb.timecard_header_id
                                                      AND tcb.is_deleted = 0
                                                      AND tcb.update_count = 0
                                                      AND ucr.is_negative_adjustment = 1
                                                      AND ucr.batch_type = 'Adjustment'

		UPDATE CapsPay.Tc_Timecard_Billing_Deduction
          SET    update_count = 1
          FROM   CapsPay.Tc_Timecard_Billing_Deduction tcb
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.timecard_header_id = tcb.timecard_header_id
                                                      AND tcb.is_deleted = 0
                                                      AND tcb.update_count = 0
                                                      AND ucr.is_negative_adjustment = 1
                                                      AND ucr.batch_type = 'Adjustment'

		UPDATE CapsPay.Tc_Timecard_Billing_Fee
          SET    update_count = 1
          FROM   CapsPay.Tc_Timecard_Billing_Fee tcb
                 INNER JOIN #tmp_unconsol_rows ucr ON ucr.timecard_header_id = tcb.timecard_header_id
                                                      AND tcb.is_deleted = 0
                                                      AND tcb.update_count = 0
                                                      AND ucr.is_negative_adjustment = 1
                                                      AND ucr.batch_type = 'Adjustment'

          -- 
          -- Delete Garnishment Credits for this Invoice Group (outside "Weekly Window")
          -- 
          UPDATE CapsPay.eo_eor_employee_garnishment_credit
          SET    is_deleted = 1
          WHERE  invoice_group_id = @p_Invoice_Group_Id
                 AND amount >= 0

          -- 
          -- Delete MTF Credits for this Invoice Group (outside "Weekly Window")
          -- 
          UPDATE CapsPay.eo_eor_employee_minor_trust_fund_credit
          SET    is_deleted = 1
          WHERE  invoice_group_id = @p_Invoice_Group_Id
                 AND amount >= 0

          --   
          SET @v_tot_rows = @v_msg_rows + @v_ing_rows + @v_inv_rows
                            + @v_ps_rows + @v_ins_rows + @v_bat_rows
                            + @v_tcd_rows + @v_pcg_rows + @v_ded_rows
          SET @p_row_count_OP = @v_tot_rows

          --
          EXECUTE CapsPay.usp_gtn_delete_1_time_deductions
            @p_Invoice_Group_Id,
            @p_User_id

          IF OBJECT_ID('tempdb..#tmp_unconsol_rows') IS NOT NULL
            DROP TABLE #tmp_unconsol_rows
      END TRY

      BEGIN CATCH
          THROW ;
      END CATCH
  END

GO
