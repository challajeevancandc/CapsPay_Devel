CREATE TABLE [CapsPay].[As_Expense_Scale_Rate]
(
[Expense_Scale_Rate_Id] [int] NOT NULL IDENTITY(75, 1) NOT FOR REPLICATION,
[Expense_Definition_Id] [smallint] NULL,
[Contract_Id] [int] NULL,
[Scale_Rate] [decimal] (16, 6) NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[As_Expense_Scale_Rate] ADD CONSTRAINT [PK_As_Expense_Scale_Rate] PRIMARY KEY CLUSTERED  ([Expense_Scale_Rate_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[As_Expense_Scale_Rate] WITH NOCHECK ADD CONSTRAINT [FK_As_Expense_Scale_Rate_Contract_Id_Hg_Contract] FOREIGN KEY ([Contract_Id]) REFERENCES [CapsPay].[Hg_Contract] ([Contract_Id])
GO
ALTER TABLE [CapsPay].[As_Expense_Scale_Rate] WITH NOCHECK ADD CONSTRAINT [FK_As_Expense_Scale_Rate_Expense_Definition_Id_As_Expense_Definition] FOREIGN KEY ([Expense_Definition_Id]) REFERENCES [CapsPay].[As_Expense_Definition] ([Expense_Definition_Id])
GO
