SET Ansi_nulls ON

Go

SET Quoted_identifier ON

Go

-- =============================================
-- Author:		Patil
-- Create date: 5/22/2016
-- Description:	Updates payment type information for timecard expenses
-- =============================================
CREATE PROCEDURE Capspay.usp_htg_update_expense_line_pay_type_flags @P_Timecard_Header_Id BIGINT
AS
  BEGIN
      SET Nocount ON;

      UPDATE Capspay.Tc_Expense
      SET    is_vacation = Pt.is_vacation,
             is_taxable = Pt.is_taxable,
             is_expense = Pt.is_expense,
             is_multiple = Pt.is_multiple,
             is_holiday = Pt.is_holiday,
             is_fringeable = Pt.is_fringeable,
             is_compable = Pt.is_compable,
             is_usage = Pt.is_usage,
             is_misc = Pt.is_misc,
             is_feesable = Pt.is_feesable,
             is_commissionable = Pt.is_commissionable,
             is_supplemental_pay = Pt.is_supplemental_pay,
             exp_mask = Pt.exp_mask,
             exp_mask_corp = Pt.exp_mask_corp,
             rev_mask = Pt.rev_mask,
             rev_mask_corp = Pt.rev_mask_corp,
             pay_type_id = pt.pay_type_id
      FROM   Capspay.Tc_Timecard_Header tch
             INNER JOIN Capspay.Tc_Expense tce ON Tch.timecard_header_id = Tce.timecard_header_id
                                                  AND Tce.is_deleted = 0
             INNER JOIN Capspay.As_Expense_Definition expense_def ON Tce.expense_definition_id = Expense_def.expense_definition_id
                                                                     AND Expense_def.is_deleted = 0
             INNER JOIN Capspay.Pr_Pay_Type pt ON Expense_def.am_pay_code = Pt.pay_type
                                                  AND Pt.is_deleted = 0
      WHERE  tch.is_deleted = 0
             AND tch.timecard_header_id = @P_Timecard_Header_Id
  END

Go 
