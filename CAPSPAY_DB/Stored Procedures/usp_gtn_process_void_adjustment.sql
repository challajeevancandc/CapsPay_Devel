SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_gtn_process_void_adjustment](@P_Invoice_Group_Id BIGINT,
                                                        @P_User_Id          INT,
                                                        @P_Void_Type        VARCHAR(20),
                                                        @P_Net_Returned     BIT)
AS
  BEGIN    

      -- Get all invoice sheets
      SELECT     sheet.pay_sheet_id,
                 origSheet.pay_sheet_id AS orig_pay_sheet_id,
                 origSheet.net_amount,
			  tcha.Is_Force_Mtf_Refund,
			  tcha.Is_Force_Garnishments_Refund
      INTO       #zz_pay_sheets
      FROM       Capspay.Ps_Pay_Sheet sheet
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = sheet.pay_sheet_id
      INNER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
      INNER JOIN Capspay.Tc_Timecard_Header origTch ON origTch.timecard_header_id = tch.timecard_header_adjusted_from_id
      INNER JOIN Capspay.Ps_Pay_Sheet origSheet ON origSheet.pay_sheet_id = origTch.pay_sheet_id
      WHERE      sheet.is_deleted = 0
                 AND tch.is_deleted = 0
                 AND tcha.is_deleted = 0
                 AND origTch.is_deleted = 0
                 AND origSheet.is_deleted = 0
                 AND sheet.invoice_group_id = @P_Invoice_Group_Id;

	 -- Update netgetive amount
	 UPDATE CapsPay.Ps_Pay_Sheet
	 SET Net_Amount = -t1.Net_Amount
	 FROM CapsPay.Ps_Pay_Sheet sheet
	 INNER JOIN #zz_pay_sheets t1 ON t1.Pay_Sheet_Id = sheet.Pay_Sheet_Id
	 WHERE sheet.Is_Deleted = 0 AND sheet.Invoice_Group_Id = @P_Invoice_Group_Id;

	 -- Update netgetive amount
      INSERT INTO Capspay.Ps_Payment
                  (pay_sheet_id,
                   bank_id,
                   ps_payment_void_from_id,
                   ps_payment_reissue_from_id,
                   payment_type,
                   is_sep_expense,
                   payment_status,
                   payment_number,
                   amount,
                   check_number,
                   bank_name,
                   bank_route,
                   acct_type,
                   bank_acct,
                   limit_amount,
                   memo_line,
                   is_deleted,
                   update_count,
                   created_on,
                   cleared_datetime,
                   updated_on,
                   updated_by,
                   timecard_header_void_id)
      SELECT     t1.pay_sheet_id,
                 t2.bank_id,
                 t2.ps_payment_id AS ps_payment_void_from_id,
                 NULL ps_payment_reissue_from_id,
                 t2.payment_type,
                 t2.is_sep_expense,
                 'V' payment_status,
                 t2.payment_number,
                 -t2.amount AS amount,
                 NULL check_number,
                 t2.bank_name,
                 t2.bank_route,
                 t2.acct_type,
                 t2.bank_acct,
                 t2.limit_amount,
                 t2.memo_line,
                 0 is_deleted,
                 0 update_count,
                 GETDATE() AS created_on,
                 NULL AS cleared_datetime,
                 GETDATE() AS updated_on,
                 @P_User_Id updated_by,
                 NULL timecard_header_void_id
      FROM       #zz_pay_sheets t1
      INNER JOIN Capspay.Ps_Payment t2 ON t2.pay_sheet_id = t1.orig_pay_sheet_id
                                          AND t2.is_deleted = 0

      --INSERT INTO Capspay.Tc_Timecard_Deduction
      --            (timecard_header_id,
      --             deduction_type_id,
      --             eor_employee_deduction_id,
      --             union_contract_deduction_id,
      --             batch_deduction_id,
      --             eor_employee_garnishment_id,
      --             eor_employee_minor_trust_fund_id,
      --             client_prod_job_num_id,
      --             deduction_date,
      --             amount,
      --             amount_calculated_on,
      --             is_not_taken,
      --             is_one_time_deduction,
      --             is_zero_net,
      --             calc_by,
      --             calc_rate,
      --             pr_vendor_id,
      --             tk1_val,
      --             tk2_val,
      --             tk3_val,
      --             tk4_val,
      --             tk5_val,
      --             tk6_val,
      --             tk7_val,
      --             tk8_val,
      --             tk9_val,
      --             tk10_val,
      --             note,
      --             is_deleted,
      --             update_count,
      --             created_on,
      --             updated_on,
      --             updated_by,
      --             is_split)
      --SELECT     DISTINCT
      --           tch_new.timecard_header_id,
      --           1139 deduction_type_id,
      --           NULL AS eor_employee_deduction_id,
      --           NULL AS union_contract_deduction_id,
      --           NULL AS batch_deduction_id,
      --           NULL AS eor_employee_garnishment_id,
      --           NULL AS eor_employee_minor_trust_fund_id,
      --           NULL AS client_prod_job_num_id,
      --           CONVERT(DATE, GETDATE()) deduction_date,
      --           -ps.net_amount AS amount,
      --           0 AS amount_calculated_on,
      --           0 AS is_not_taken,
      --           1 AS is_one_time_deduction,
      --           0 AS is_zero_net,
      --           'F' AS calc_by,
      --           -ps.net_amount AS calc_rate,
      --           NULL AS pr_vendor_id,
      --           NULL AS tk1_val,
      --           NULL AS tk2_val,
      --           NULL AS tk3_val,
      --           NULL AS tk4_val,
      --           NULL AS tk5_val,
      --           NULL AS tk6_val,
      --           NULL AS tk7_val,
      --           NULL AS tk8_val,
      --           NULL AS tk9_val,
      --           NULL AS tk10_val,
      --           'System Generated 1-Time Offsetting Deduction for previously Cashed /Returned amount for Invoice Group - ' AS note,
      --           0 AS Is_Deleted,
      --           0 AS Update_Count,
      --           GETDATE() AS Created_On,
      --           GETDATE() AS Updated_On,
      --           @P_User_Id AS Updated_By,
      --           0 AS Is_Split
      --FROM       Capspay.Tc_Timecard_Header tch
      --INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
      --                                      AND ps.is_deleted = 0
      --INNER JOIN Capspay.Tc_Timecard_Header tch_new ON tch_new.temp_id = tch.timecard_header_id
      --                                                 AND tch_new.is_deleted = 0
      --WHERE      tch.is_deleted = 0                 
      --           AND @P_Net_Returned = 0
      --           AND @P_Void_Type = 'ChkCashed'
      --           AND ps.invoice_group_id = @P_Invoice_Group_Id
  END 
GO
