DROP PROCEDURE Capspay.[usp_htg_update_gross_line_pay_type_flags]

Go

CREATE PROCEDURE Capspay.[usp_htg_update_gross_line_pay_type_flags] @P_Timecard_Header_Id BIGINT
AS
  BEGIN
      BEGIN Try
          UPDATE Capspay.Tc_Timecard_Gross
          SET    is_other_pay = pt.is_other_pay,
                 is_vacationable = pt.is_vacation,
                 is_taxable = pt.is_taxable,
                 is_expense = pt.is_expense,
                 is_multiple = pt.is_multiple,
                 is_holidayable = pt.is_holiday,
                 is_pensionable = pt.is_fringeable,
                 is_compable = pt.is_compable,
                 is_usage = pt.is_usage,
                 is_misc = pt.is_misc,
                 is_feesable = pt.is_feesable,
                 is_commissionable = pt.is_commissionable,
                 is_supplemental_pay = pt.is_supplemental_pay,
                 exp_mask = pt.exp_mask,
                 exp_mask_corp = pt.exp_mask_corp,
                 rev_mask = pt.rev_mask,
                 rev_mask_corp = pt.rev_mask_corp
          FROM   Capspay.Tc_Timecard_Gross tcg
                 INNER JOIN Capspay.Pr_Pay_Type pt ON tcg.pay_type = pt.pay_type
                                                      AND pt.is_deleted = 0
          WHERE  tcg.timecard_header_id = @P_Timecard_Header_Id

          UPDATE Capspay.Tc_Expense
          SET    is_vacation = pt.is_vacation,
                 is_taxable = pt.is_taxable,
                 is_expense = pt.is_expense,
                 is_multiple = pt.is_multiple,
                 is_holiday = pt.is_holiday,
                 is_fringeable = pt.is_fringeable,
                 is_compable = pt.is_compable,
                 is_usage = pt.is_usage,
                 is_misc = pt.is_misc,
                 is_feesable = pt.is_feesable,
                 is_commissionable = pt.is_commissionable,
                 is_supplemental_pay = pt.is_supplemental_pay,
                 exp_mask = pt.exp_mask,
                 exp_mask_corp = pt.exp_mask_corp,
                 rev_mask = pt.rev_mask,
                 rev_mask_corp = pt.rev_mask_corp
          FROM   Capspay.Tc_Expense tce
                 INNER JOIN Capspay.As_Expense_Definition expense_def ON tce.expense_definition_id = expense_def.expense_definition_id
                                                                         AND expense_def.is_deleted = 0
                 INNER JOIN Capspay.Pr_Pay_Type pt ON expense_def.am_pay_code = pt.pay_type
                                                      AND pt.is_deleted = 0
          WHERE  tce.timecard_header_id = @P_Timecard_Header_Id

          UPDATE Capspay.Tc_Other_Pay
          SET    is_vacation = pt.is_vacation,
                 is_taxable = pt.is_taxable,
                 is_expense = pt.is_expense,
                 is_multiple = pt.is_multiple,
                 is_holiday = pt.is_holiday,
                 is_fringeable = pt.is_fringeable,
                 is_compable = pt.is_compable,
                 is_usage = pt.is_usage,
                 is_misc = pt.is_misc,
                 is_feesable = pt.is_feesable,
                 is_commissionable = pt.is_commissionable,
                 is_supplemental_pay = pt.is_supplemental_pay,
                 exp_mask = pt.exp_mask,
                 exp_mask_corp = pt.exp_mask_corp,
                 rev_mask = pt.rev_mask,
                 rev_mask_corp = pt.rev_mask_corp
          FROM   Capspay.Tc_Other_Pay tco
                 INNER JOIN Capspay.As_Other_Pay_Definition other_pay_def ON tco.other_pay_definition_id = other_pay_def.other_pay_definition_id
                                                                             AND other_pay_def.is_deleted = 0
                 INNER JOIN Capspay.Pr_Pay_Type pt ON other_pay_def.am_pay_code = pt.pay_type
                                                      AND pt.is_deleted = 0
          WHERE  tco.timecard_header_id = @P_Timecard_Header_Id
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END