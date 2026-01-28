SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_gtn_delete_taxes_fees_by_invg] @P_Invoice_Group_Id BIGINT,
                                                               @P_User_Id          INT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      IF OBJECT_ID('tempdb..#tmp_timecard_billing') IS NOT NULL
        DROP TABLE #tmp_timecard_billing;

      --Retrieving the billing taxes and fees list
      SELECT     tcb.timecard_billing_id,
                 tch.timecard_header_id,
                 tcb.line_type
      INTO       #tmp_timecard_billing
      FROM       Capspay.Ps_Pay_Sheet sheet
      INNER JOIN Capspay.Tc_Timecard_Header tch ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                   AND sheet.is_deleted = 0
      INNER JOIN Capspay.Vw_Timecard_Billing tcb ON tch.timecard_header_id = tcb.timecard_header_id
                                                    AND tch.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                               AND tcha.is_deleted = 0
      WHERE      tcb.is_deleted = 0
                 AND isnull(tcha.is_negative_adjustment, 0) = 0
                 AND sheet.invoice_group_id = @P_Invoice_Group_Id

      CREATE INDEX Ix_#tmp_timecard_billing_timecard_billing_id
        ON #tmp_timecard_billing(timecard_billing_id, line_type);

      IF OBJECT_ID('tempdb..#tmp_timecard_eor_tax') IS NOT NULL
        DROP TABLE #tmp_timecard_eor_tax;

      --Retrieving the eor taxes list
      SELECT     tax.ps_eor_tax_id,
                 tch.timecard_header_id
      INTO       #tmp_timecard_eor_tax
      FROM       Capspay.Ps_Pay_Sheet sheet
      INNER JOIN Capspay.Tc_Timecard_Header tch ON sheet.pay_sheet_id = tch.pay_sheet_id
      INNER JOIN Capspay.Ps_Eor_Tax tax ON tch.timecard_header_id = tax.timecard_header_id
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                               AND tcha.is_deleted = 0
      WHERE      tax.is_deleted = 0
                 AND tch.is_deleted = 0
                 AND sheet.is_deleted = 0
                 AND isnull(tcha.is_negative_adjustment, 0) = 0
                 AND sheet.invoice_group_id = @P_Invoice_Group_Id

      CREATE INDEX Ix_#tmp_timecard_eor_tax_ps_eor_tax_id
        ON #tmp_timecard_eor_tax(ps_eor_tax_id);

      IF OBJECT_ID('tempdb..#tmp_timecard_billing_wc') IS NOT NULL
        DROP TABLE #tmp_timecard_billing_wc;

      --Retrieving the worker comp list
      SELECT     tax.timecard_billing_workers_comp_id,
                 tch.timecard_header_id
      INTO       #tmp_timecard_billing_wc
      FROM       Capspay.Ps_Pay_Sheet sheet
      INNER JOIN Capspay.Tc_Timecard_Header tch ON sheet.pay_sheet_id = tch.pay_sheet_id
      INNER JOIN Capspay.Tc_Timecard_Billing_Workers_Comp tax ON tch.timecard_header_id = tax.timecard_header_id
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                               AND tcha.is_deleted = 0
      WHERE      tax.is_deleted = 0
                 AND tch.is_deleted = 0
                 AND sheet.is_deleted = 0
                 AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                 AND sheet.invoice_group_id = @P_Invoice_Group_Id

      CREATE INDEX Ix_#tmp_timecard_billing_wc
        ON #tmp_timecard_billing_wc(timecard_billing_workers_comp_id);

      IF OBJECT_ID('tempdb..#tmp_timecard_billing_deductions') IS NOT NULL
        DROP TABLE #tmp_timecard_billing_deductions;

      --Retrieving the Deductions list
      SELECT     tax.timecard_billing_deduction_id,
                 tch.timecard_header_id
      INTO       #tmp_timecard_billing_deductions
      FROM       Capspay.Ps_Pay_Sheet sheet
      INNER JOIN Capspay.Tc_Timecard_Header tch ON sheet.pay_sheet_id = tch.pay_sheet_id
      INNER JOIN Capspay.Tc_Timecard_Billing_Deduction tax ON tch.timecard_header_id = tax.timecard_header_id
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                               AND tcha.is_deleted = 0
      WHERE      tax.is_deleted = 0
                 AND tch.is_deleted = 0
                 AND sheet.is_deleted = 0
                 AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                 AND sheet.invoice_group_id = @P_Invoice_Group_Id

      CREATE INDEX Ix_#tmp_timecard_billing_deduction
        ON #tmp_timecard_billing_deductions(timecard_billing_deduction_id);

      --Delete the billing taxes and fees
      UPDATE Capspay.Tc_Timecard_Billing_Fee
      SET    is_deleted = 1
      FROM   Capspay.Tc_Timecard_Billing_Fee tcb
             INNER JOIN #tmp_timecard_billing t ON t.timecard_billing_id = tcb.timecard_billing_fee_id
                                                   AND t.timecard_header_id = tcb.timecard_header_id

      UPDATE Capspay.Tc_Timecard_Billing_Tax
      SET    is_deleted = 1
      FROM   Capspay.Tc_Timecard_Billing_Tax tax
             INNER JOIN #tmp_timecard_billing t ON t.timecard_billing_id = tax.timecard_billing_tax_id
                                                   AND t.timecard_header_id = tax.timecard_header_id

      --Delete eor taxes
      UPDATE Capspay.Ps_Eor_Tax
      SET    is_deleted = 1
      FROM   Capspay.Ps_Eor_Tax tax
             INNER JOIN #tmp_timecard_eor_tax t ON t.ps_eor_tax_id = tax.ps_eor_tax_id

      --Delete workers comp 
      UPDATE Capspay.Tc_Timecard_Billing_Workers_Comp
      SET    is_deleted = 1
      FROM   Capspay.Tc_Timecard_Billing_Workers_Comp tcbw
             INNER JOIN #tmp_timecard_billing_wc t ON t.timecard_billing_workers_comp_id = tcbw.timecard_billing_workers_comp_id
                                                      AND t.timecard_header_id = tcbw.timecard_header_id

      --Delete deductions  
      UPDATE Capspay.Tc_Timecard_Billing_Deduction
      SET    is_deleted = 1
      FROM   Capspay.Tc_Timecard_Billing_Deduction tcbw
             INNER JOIN #tmp_timecard_billing_deductions t ON t.timecard_billing_deduction_id = tcbw.timecard_billing_deduction_id
                                                              AND t.timecard_header_id = tcbw.timecard_header_id

      --Delete batch fees
      UPDATE pb_billing
      SET    is_deleted = 1
      FROM   Capspay.Pr_Invoice inv
             INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                               AND pb.is_deleted = 0
             INNER JOIN Capspay.Pa_Batch_Billing pb_billing ON pb_billing.batch_id = pb.batch_id
                                                               AND pb_billing.is_deleted = 0
      WHERE  inv.invoice_group_id = @P_Invoice_Group_Id
             AND inv.is_deleted = 0
		

	  

      ---- Delete Errors and Warnings From pr_Invoice message for this Invoice Group
      --UPDATE inv_msgs
      --SET    is_deleted = 1
      --FROM   Capspay.Pr_Invoice_Messages inv_msgs
      --WHERE  inv_msgs.invoice_group_id = @P_Invoice_Group_Id
      --       AND inv_msgs.is_deleted = 0

      UPDATE Capspay.Ps_Deduction
      SET    is_deleted = 1
      FROM   Capspay.Ps_Deduction pd
             INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.pay_sheet_id = pd.pay_sheet_id
      WHERE  pd.is_deleted = 0
             AND sheet.is_deleted = 0
             AND pd.amount >= 0
             AND sheet.invoice_group_id = @P_Invoice_Group_Id;

      UPDATE Capspay.Eo_Eor_Employee_Garnishment_Credit
      SET    is_deleted = 1
      FROM   Capspay.Eo_Eor_Employee_Garnishment_Credit pd
             INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.pay_sheet_id = pd.pay_sheet_id
      WHERE  pd.is_deleted = 0
             AND sheet.is_deleted = 0
             AND sheet.invoice_group_id = @P_Invoice_Group_Id;

	  UPDATE vacc_pross
      SET    vacc_pross.is_deleted = 1,
			 vacc_pross.updated_by = @P_User_Id,
			 vacc_pross.updated_On = GETDATE()
      FROM   Capspay.Vacation_Accrual_Process_Data vacc_pross
             INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.pay_sheet_id = vacc_pross.pay_sheet_id
      WHERE  vacc_pross.is_deleted = 0
             AND sheet.is_deleted = 0
             AND sheet.invoice_group_id = @P_Invoice_Group_Id;

	  UPDATE sick_ps
      SET    sick_ps.is_deleted = 1,
	      sick_ps.updated_by = @P_User_Id,
	      sick_ps.updated_On = GETDATE()
      FROM   Capspay.Sick_Time_Pay_Sheet_History sick_ps
             INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.pay_sheet_id = sick_ps.pay_sheet_id
      WHERE  sick_ps.is_deleted = 0
             AND sheet.is_deleted = 0
             AND sheet.invoice_group_id = @P_Invoice_Group_Id;
  END 
GO
