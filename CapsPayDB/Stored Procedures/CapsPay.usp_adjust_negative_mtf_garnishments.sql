SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[usp_adjust_negative_mtf_garnishments] (@P_Invoice_Group_Id BIGINT,
                                                               @P_User_Id          INT)
AS
  BEGIN
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
      --Negative pay_sheets
      SELECT     ps.pay_sheet_id,
                 tch_adj_from.pay_sheet_id AS orig_pay_sheet_id,
                 tcha.is_force_mtf_refund,
                 tcha.is_force_garnishments_refund
      INTO       #tmp_negative_pay_sheets
      FROM       Capspay.Ps_Pay_Sheet ps
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch_adj_from ON tch_adj_from.timecard_header_id = tch.timecard_header_adjusted_from_id
                                                            AND tch_adj_from.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                               AND tcha.is_deleted = 0
      WHERE      ps.invoice_group_id = @P_Invoice_Group_Id
                 --AND tcha.is_negative_adjustment = 1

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
                   updated_by,
                   work_period,
                   ps_deduction_adjustment_from_id)
      SELECT     DISTINCT
                 ps.pay_sheet_id,
                 eor_employee_garnishment_id,
                 eor_employee_minor_trust_fund_id,
                 deduction_date,
                 -amount,
                 calc_by,
                 -amount_calculated_on,
                 is_not_taken,
                 0 AS is_deleted,
                 0 AS update_count,
                 GETDATE() AS created_on,
                 GETDATE() AS updated_on,
                 @P_User_Id AS updated_by,
                 iif(sheet.pay_frequency = 'W', sheet.pay_period_w, iif(sheet.pay_frequency = 'BW', sheet.pay_period_bw, iif(sheet.pay_frequency = 'SM', sheet.pay_period_sm,
                                                                                                                         iif(sheet.pay_frequency = 'M', sheet.pay_period_m, NULL)))) AS Work_Period,
                 pd.ps_deduction_id AS Ps_Deduction_Adjustment_From_Id
      FROM       Capspay.Ps_Deduction pd
      INNER JOIN #tmp_negative_pay_sheets ps ON ps.orig_pay_sheet_id = pd.pay_sheet_id
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.pay_sheet_id = ps.orig_pay_sheet_id
                                               AND sheet.is_deleted = 0
      WHERE      pd.is_deleted = 0
                 AND ps.is_force_mtf_refund = 1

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
                   updated_by,
                   work_period,
                   ps_deduction_adjustment_from_id)
      SELECT     ps.pay_sheet_id,
                 eor_employee_garnishment_id,
                 eor_employee_minor_trust_fund_id,
                 deduction_date,
                 -amount,
                 calc_by,
                 -amount_calculated_on,
                 is_not_taken,
                 0 AS is_deleted,
                 0 AS update_count,
                 GETDATE() AS created_on,
                 GETDATE() AS updated_on,
                 @P_User_Id AS updated_by,
                 iif(sheet.pay_frequency = 'W', sheet.pay_period_w, iif(sheet.pay_frequency = 'BW', sheet.pay_period_bw, iif(sheet.pay_frequency = 'SM', sheet.pay_period_sm,
                                                                                                                         iif(sheet.pay_frequency = 'M', sheet.pay_period_m, NULL)))) AS Work_Period,
                 pd.ps_deduction_id AS Ps_Deduction_Adjustment_From_Id
      FROM       Capspay.Ps_Deduction pd
      INNER JOIN #tmp_negative_pay_sheets ps ON ps.orig_pay_sheet_id = pd.pay_sheet_id
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.pay_sheet_id = ps.orig_pay_sheet_id
                                               AND sheet.is_deleted = 0
      WHERE      pd.is_deleted = 0
                 AND ps.is_force_garnishments_refund = 1

      INSERT INTO Capspay.Eo_Eor_Employee_Minor_Trust_Fund_Credit
                  (eor_employee_minor_trust_fund_id,
                   invoice_group_id,
                   timecard_deduction_id,
                   amount,
                   is_deleted,
                   update_count,
                   created_on,
                   updated_on,
                   updated_by)
      SELECT     DISTINCT
                 pd.eor_employee_minor_trust_fund_id,
                 sheet.invoice_group_id AS Invoice_Group_Id,
                 NULL AS timecard_deduction_id,
                 pd.amount,
                 0 AS Is_Deleted,
                 0 AS Update_Count,
                 GETDATE() AS Created_On,
                 GETDATE() AS Updated_On,
                 @P_User_Id AS Updated_By
      FROM       Capspay.Ps_Deduction pd
      INNER JOIN #tmp_negative_pay_sheets ps ON ps.orig_pay_sheet_id = pd.pay_sheet_id
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.pay_sheet_id = ps.orig_pay_sheet_id
                                               AND sheet.is_deleted = 0
      WHERE      pd.is_deleted = 0
                 AND ps.is_force_mtf_refund = 0
                 AND pd.eor_employee_minor_trust_fund_id IS NOT NULL

      INSERT INTO Capspay.Eo_Eor_Employee_Garnishment_Credit
                  (eor_employee_garnishment_id,
                   invoice_group_id,
                   timecard_deduction_id,
                   amount,
                   is_deleted,
                   update_count,
                   created_on,
                   updated_on,
                   updated_by)
      SELECT     DISTINCT
                 pd.eor_employee_garnishment_id,
                 sheet.invoice_group_id AS Invoice_Group_Id,
                 NULL AS timecard_deduction_id,
                 pd.amount,
                 0 AS Is_Deleted,
                 0 AS Update_Count,
                 GETDATE() AS Created_On,
                 GETDATE() AS Updated_On,
                 @P_User_Id AS Updated_By
      FROM       Capspay.Ps_Deduction pd
      INNER JOIN #tmp_negative_pay_sheets ps ON ps.orig_pay_sheet_id = pd.pay_sheet_id
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.pay_sheet_id = ps.orig_pay_sheet_id
                                               AND sheet.is_deleted = 0
      WHERE      pd.is_deleted = 0
                 AND ps.is_force_garnishments_refund = 0
                 AND pd.eor_employee_garnishment_id IS NOT NULL
  END 
GO
