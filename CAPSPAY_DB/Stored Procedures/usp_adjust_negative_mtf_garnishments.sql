CREATE PROCEDURE Capspay.usp_adjust_negative_mtf_garnishments (@P_Invoice_Group_Id BIGINT,
                                                               @P_User_Id          INT)
AS
  BEGIN
      --Negative pay_sheets
      SELECT     ps.pay_sheet_id,
                 tch_adj_from.pay_sheet_id AS orig_pay_sheet_id
      INTO       #tmp_negative_mtf_pay_sheets
      FROM       Capspay.Ps_Pay_Sheet ps
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch_adj_from ON tch_adj_from.timecard_header_id = tch.timecard_header_adjusted_from_id
                                                            AND tch_adj_from.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                               AND tcha.is_deleted = 0
      WHERE      tcha.is_force_mtf_refund = 1
                 AND ps.invoice_group_id = @P_Invoice_Group_Id

      SELECT     ps.pay_sheet_id,
                 tch_adj_from.pay_sheet_id AS orig_pay_sheet_id
      INTO       #tmp_negative_garn_pay_sheets
      FROM       Capspay.Ps_Pay_Sheet ps
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch_adj_from ON tch_adj_from.timecard_header_id = tch.timecard_header_adjusted_from_id
                                                            AND tch_adj_from.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                               AND tcha.is_deleted = 0
      WHERE      tcha.is_force_garnishments_refund = 1
                 AND ps.invoice_group_id = @P_Invoice_Group_Id

      --Refund MTF
      INSERT INTO Capspay.Ps_Deduction
                  (pay_sheet_id,
                   eor_employee_garnishment_id,
                   eor_employee_minor_trust_fund_id,
                   deduction_date,
                   amount,
                   calc_by,
                   amount_calculated_on,
                   is_not_taken,
                   is_deleted,
                   update_count,
                   created_on,
                   updated_on,
                   updated_by)
      SELECT     ps.pay_sheet_id,
                 eor_employee_garnishment_id,
                 eor_employee_minor_trust_fund_id,
                 deduction_date,
                 -amount,
                 -calc_by,
                 -amount_calculated_on,
                 is_not_taken,
                 0 AS is_deleted,
                 0 AS update_count,
                 GETDATE() AS created_on,
                 GETDATE() AS updated_on,
                 @P_User_Id AS updated_by
      FROM       Capspay.Ps_Deduction pd
      INNER JOIN #tmp_negative_mtf_pay_sheets ps ON ps.orig_pay_sheet_id = pd.pay_sheet_id
      WHERE      pd.is_deleted = 0

      --Refund Garnishments
      INSERT INTO Capspay.Ps_Deduction
                  (pay_sheet_id,
                   eor_employee_garnishment_id,
                   eor_employee_minor_trust_fund_id,
                   deduction_date,
                   amount,
                   calc_by,
                   amount_calculated_on,
                   is_not_taken,
                   is_deleted,
                   update_count,
                   created_on,
                   updated_on,
                   updated_by)
      SELECT     ps.pay_sheet_id,
                 eor_employee_garnishment_id,
                 eor_employee_minor_trust_fund_id,
                 deduction_date,
                 -amount,
                 -calc_by,
                 -amount_calculated_on,
                 is_not_taken,
                 0 AS is_deleted,
                 0 AS update_count,
                 GETDATE() AS created_on,
                 GETDATE() AS updated_on,
                 @P_User_Id AS updated_by
      FROM       Capspay.Ps_Deduction pd
      INNER JOIN #tmp_negative_garn_pay_sheets ps ON ps.orig_pay_sheet_id = pd.pay_sheet_id
      WHERE      pd.is_deleted = 0
  END 
