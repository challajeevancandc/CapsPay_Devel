SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE VIEW [CapsPay].[vw_Deleted_Records_Tc_Timecard_Header]
AS
  SELECT tch.Timecard_Header_Id,Is_Deleted,tch.Updated_On AS Last_Updated_On
  FROM   CapsPay.Tc_Timecard_Header tch WITH (NOLOCK)
  WHERE  tch.is_deleted >= 1
         AND tch.timecard_header_id NOT IN (SELECT tcd.timecard_header_id
                                            FROM   CapsPay.Tc_Timecard_Day tcd
                                            WHERE  tcd.timecard_header_id IS NOT NULL
                                            UNION ALL
                                            SELECT timecard_header_id
                                            FROM   CapsPay.Tc_Expense
                                            WHERE  timecard_header_id IS NOT NULL
                                            UNION ALL
                                            SELECT timecard_header_id
                                            FROM   CapsPay.Tc_Other_Pay
                                            WHERE  timecard_header_id IS NOT NULL
                                            UNION ALL
                                            SELECT timecard_header_id
                                            FROM   CapsPay.Tc_Fringe
                                            WHERE  timecard_header_id IS NOT NULL
                                            UNION ALL
                                            SELECT timecard_header_id
                                            FROM   CapsPay.Tc_Timecard_Deduction
                                            WHERE  timecard_header_id IS NOT NULL
                                            UNION ALL
                                            SELECT timecard_header_id
                                            FROM   CapsPay.Tc_Timecard_Billing_Workers_Comp
                                            WHERE  timecard_header_id IS NOT NULL
                                            UNION ALL
                                            SELECT timecard_header_id
                                            FROM   CapsPay.Ps_Eor_Tax
                                            WHERE  timecard_header_id IS NOT NULL
                                            UNION ALL
                                            SELECT timecard_header_void_id
                                            FROM   CapsPay.Ps_Eor_Tax
                                            WHERE  timecard_header_void_id IS NOT NULL
                                            UNION ALL
                                            SELECT timecard_header_id
                                            FROM   CapsPay.Tc_Timecard_Gross
                                            WHERE  timecard_header_id IS NOT NULL
                                            UNION ALL
                                            SELECT timecard_header_id
                                            FROM   CapsPay.Vi_Interface_Timecard
                                            WHERE  timecard_header_id IS NOT NULL
                                            UNION ALL
                                            SELECT timecard_header_void_id
                                            FROM   CapsPay.Ps_Payment
                                            WHERE  timecard_header_void_id IS NOT NULL
                                            UNION ALL
                                            SELECT timecard_header_id
                                            FROM   CapsPay.Tc_Timecard_Header_Adjustment
                                            WHERE  timecard_header_id IS NOT NULL
                                            UNION ALL
                                            SELECT timecard_header_id
                                            FROM   CapsPay.Tc_Timecard_Header_Tk
                                            WHERE  timecard_header_id IS NOT NULL
                                            UNION ALL
                                            SELECT timecard_header_adjusted_from_id
                                            FROM   CapsPay.Tc_Timecard_Header
                                            WHERE  timecard_header_adjusted_from_id IS NOT NULL
                                            UNION ALL
                                            SELECT timecard_header_overriden_from_id
                                            FROM   CapsPay.Tc_Timecard_Header
                                            WHERE  timecard_header_overriden_from_id IS NOT NULL
                                            UNION ALL
                                            SELECT timecard_header_id
                                            FROM   CapsPay.Tc_Timecard_Msgs
                                            WHERE  timecard_header_id IS NOT NULL
                                            UNION ALL
                                            SELECT timecard_header_id
                                            FROM   CapsPay.Tc_Timecard_Billing_Deduction
                                            WHERE  timecard_header_id IS NOT NULL)
GO