SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[usp_update_zero_net_check_ded_garnishments] @P_Invoice_Group_Id BIGINT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      IF OBJECT_ID('tempdb..#tmp_garn_amnts') IS NOT NULL
        DROP TABLE #tmp_garn_amnts;

      SELECT     tch.timecard_header_id,
                 SUM(isnull(garn.amount, 0)) AS garnishmentAmount
      INTO       #tmp_garn_amnts
      FROM       CapsPay.Ps_Deduction garn
      INNER JOIN CapsPay.Ps_Pay_Sheet ps ON isnull(ps.pay_sheet_id, 0) = garn.pay_sheet_id
                                            AND ps.is_deleted = 0
      INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                   AND tch.is_deleted = 0
      WHERE      ps.invoice_group_id = @P_Invoice_Group_Id
                 AND garn.is_deleted = 0
                 AND garn.eor_employee_garnishment_id IS NOT NULL
      GROUP      BY
        tch.timecard_header_id

      --update tc_billing_deduction
      UPDATE tc_bill_ded
      SET    tc_bill_ded.Amount = isnull(tc_bill_ded.amount, 0)
                                  + isnull(ps_ded.garnishmentamount, 0)
      FROM   CapsPay.Tc_Timecard_Billing_Deduction tc_bill_ded
             JOIN CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tc_bill_ded.timecard_header_id
                                                    AND tch.is_deleted = 0
             JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                             AND ps.is_deleted = 0
             JOIN #tmp_garn_amnts ps_ded ON ps_ded.timecard_header_id = tc_bill_ded.timecard_header_id
             JOIN CapsPay.Tc_Timecard_Deduction tc_ded ON isnull(tc_ded.timecard_header_id, 0) = tch.timecard_header_id
                                                          AND tc_ded.is_deleted = 0
                                                          AND tc_ded.is_zero_net = 1
      WHERE  ps.invoice_group_id = @P_Invoice_Group_Id
             AND tc_bill_ded.is_deleted = 0;

      --update tc_deduction
      UPDATE tc_ded
      SET    tc_ded.Amount = isnull(tc_ded.amount, 0) - isnull(ps_ded.garnishmentamount, 0)
      FROM   CapsPay.Tc_Timecard_Deduction tc_ded
             JOIN CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tc_ded.timecard_header_id
                                                    AND tch.is_deleted = 0
             JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                             AND ps.is_deleted = 0
             JOIN #tmp_garn_amnts ps_ded ON ps_ded.timecard_header_id = tc_ded.timecard_header_id
      WHERE  ps.invoice_group_id = @P_Invoice_Group_Id
             AND tc_ded.is_deleted = 0
             AND tc_ded.is_zero_net = 1;

      IF OBJECT_ID('tempdb..#tmp_garn_amnts') IS NOT NULL
        DROP TABLE #tmp_garn_amnts;
  END 
