CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Gross_Is_Deleted_Project_Location_Id
ON [CapsPay].[Tc_Timecard_Gross] ([Is_Deleted],[Project_Location_Id])
GO

CREATE NONCLUSTERED INDEX IX_Tc_Expense_Is_Deleted
ON [CapsPay].[Tc_Expense] ([Is_Deleted])
INCLUDE ([Project_Location_Id])
GO


CREATE NONCLUSTERED INDEX IX_Tc_Expense_Is_Deleted_Project_Location_Id
ON [CapsPay].[Tc_Expense] ([Is_Deleted],[Project_Location_Id])
GO

CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Day_Is_Deleted_Project_Location_Id
ON [CapsPay].[Tc_Timecard_Day] ([Project_Location_Id],[Is_Deleted])
GO