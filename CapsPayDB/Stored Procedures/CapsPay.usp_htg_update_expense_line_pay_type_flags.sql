SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		Patil
-- Create date: 5/22/2016
-- Description:	Updates payment type information for timecard expenses
-- =============================================
CREATE PROCEDURE [CapsPay].[usp_htg_update_expense_line_pay_type_flags] @P_Timecard_Header_Id BIGINT
AS
  BEGIN
      SET Nocount ON;
	 SET TRANSACTION Isolation Level READ Uncommitted;

      UPDATE CapsPay.tc_expense
      SET    is_vacation = ISNULL(Pt.is_vacation,0),
             is_taxable = ISNULL(Pt.is_taxable,0),
             is_expense = ISNULL(Pt.is_expense,0),
             is_multiple = ISNULL(Pt.is_multiple,0),
             is_holiday = ISNULL(Pt.is_holiday,0),
             is_fringeable = ISNULL(Pt.is_fringeable,0),
             is_compable = ISNULL(Pt.is_compable,0),
             is_usage = ISNULL(Pt.is_usage,0),
             is_misc = ISNULL(Pt.is_misc,0),
             is_feesable = ISNULL(Pt.is_feesable,0),
             is_commissionable = ISNULL(Pt.is_commissionable,0),
             is_supplemental_pay = ISNULL(Pt.is_supplemental_pay,0),
             exp_mask = ISNULL(Pt.exp_mask,0),
             exp_mask_corp = ISNULL(Pt.exp_mask_corp,0),
             rev_mask = ISNULL(Pt.rev_mask,0),
             rev_mask_corp = ISNULL(Pt.rev_mask_corp,0),
             pay_type_id = pt.pay_type_id,
		   Sort_Order=pt.Sort_Order,
		   Scale=pt.Scale,
		   Is_Session=pt.Is_Other_Pay,
		   Is_Nondiscretionary=ISNULL(pt.Is_Nondiscretionary,0)
      FROM   Capspay.Tc_Timecard_Header tch
             INNER JOIN CapsPay.tc_expense tce ON Tch.timecard_header_id = Tce.timecard_header_id
                                                  AND Tce.is_deleted = 0
             INNER JOIN Capspay.As_Expense_Definition expense_def ON Tce.expense_definition_id = Expense_def.expense_definition_id
                                                                     AND Expense_def.is_deleted = 0
             INNER JOIN Capspay.Pr_Pay_Type pt ON Expense_def.am_pay_code = Pt.pay_type
                                                  AND Pt.is_deleted = 0
      WHERE  tch.is_deleted = 0
             AND tch.timecard_header_id = @P_Timecard_Header_Id
     
	 --Updating schedule occupation id and work state for expenses and other pay
	 UPDATE tce
	 SET Schedule_Occupation_Id=occ.Schedule_Occupation_Id
	 FROM CapsPay.tc_expense tce
	 INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tce.Timecard_Header_Id AND tch.Is_Deleted=0
	 INNER JOIN CapsPay.Em_Occupation occ ON occ.Occupation_Id = tch.Occupation_Id AND occ.Is_Deleted=0
	 WHERE tch.Timecard_Header_Id=@P_Timecard_Header_Id

	 UPDATE tce
	 SET Work_State=loc.Loc_State
	 FROM CapsPay.tc_expense tce
	 INNER JOIN CapsPay.Su_Location loc ON loc.Location_Id = tce.Location_Id AND loc.Is_Deleted=0
	 WHERE tce.Timecard_Header_Id=@P_Timecard_Header_Id

	 UPDATE tco
	 SET Schedule_Occupation_Id=occ.Schedule_Occupation_Id
	 FROM CapsPay.Tc_Other_Pay tco
	 INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tco.Timecard_Header_Id AND tch.Is_Deleted=0
	 INNER JOIN CapsPay.Em_Occupation occ ON occ.Occupation_Id = tch.Occupation_Id AND occ.Is_Deleted=0
	 WHERE tch.Timecard_Header_Id=@P_Timecard_Header_Id

	 UPDATE tco
	 SET Work_State=loc.Loc_State
	 FROM CapsPay.Tc_Other_Pay tco
	 INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tco.Timecard_Header_Id AND tch.Is_Deleted=0
	 INNER JOIN CapsPay.Su_Location loc ON loc.Location_Id = tch.Location_Id AND loc.Is_Deleted=0
	 WHERE tco.Timecard_Header_Id=@P_Timecard_Header_Id
  
  END;

GO
