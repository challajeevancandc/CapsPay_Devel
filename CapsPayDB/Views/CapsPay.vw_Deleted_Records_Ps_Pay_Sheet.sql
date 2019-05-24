SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE VIEW [CapsPay].[vw_Deleted_Records_Ps_Pay_Sheet]
AS
  SELECT ps.Pay_Sheet_Id,Is_Deleted,Updated_On AS Last_Updated_On
  FROM   CapsPay.Ps_Pay_Sheet ps WITH (NOLOCK)
  WHERE  ps.is_deleted >= 1
         AND ps.pay_sheet_id NOT IN (SELECT pay_sheet_reprint_id AS Pay_Sheet_Id
                                     FROM   CapsPay.Ps_Pay_Sheet
                                     WHERE  pay_sheet_reprint_id IS NOT NULL
                                     UNION ALL
                                     SELECT pay_sheet_id
                                     FROM   CapsPay.Ps_Payment
                                     WHERE  pay_sheet_id IS NOT NULL
                                     UNION ALL
                                     SELECT pay_sheet_id
                                     FROM   CapsPay.Ps_Deduction
                                     WHERE  pay_sheet_id IS NOT NULL
									 UNION ALL
									 SELECT Pay_Sheet_Id
									 FROM CapsPay.Tc_Timecard_Header
									 WHERE Pay_Sheet_Id IS NOT NULL
									 UNION ALL
									 SELECT Pay_Sheet_Id
									 FROM CapsPay.Ps_Garnishment
									 WHERE Pay_Sheet_Id IS NOT NULL
									 UNION ALL
									 SELECT Pay_Sheet_Id
									 FROM CapsPay.Ps_Gtn_Messages
									 WHERE Pay_Sheet_Id IS NOT NULL)
GO