SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE VIEW [CapsPay].[vw_Deleted_Records_Tc_Expense]
AS
  SELECT tce.Timecard_Expense_Id,Is_Deleted,Updated_On AS Last_Updated_On
  FROM   CapsPay.Tc_Expense tce WITH (NOLOCK)
  WHERE  tce.is_deleted >= 1
         AND NOT EXISTS(SELECT 1
                        FROM   CapsPay.Tc_Timecard_Expense_Alloc tcea WITH (NOLOCK)
                        WHERE  tcea.timecard_expense_id = tce.timecard_expense_id)

GO 
