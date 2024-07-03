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
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_As_Expense_Scale_Rate] PRIMARY KEY CLUSTERED 
(
	[Expense_Scale_Rate_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[As_Expense_Scale_Rate] )
--)
--GO
CREATE NONCLUSTERED INDEX [IX_As_Expense_Scale_Rate_Contract_Id_Is_Deleted] ON [CapsPay].[As_Expense_Scale_Rate] ([Contract_Id], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_As_Expense_Scale_Rate_Expense_Definition_Id_Contract_Id_Is_Deleted] ON [CapsPay].[As_Expense_Scale_Rate] ([Expense_Definition_Id], [Contract_Id], [Is_Deleted]) INCLUDE ([Scale_Rate]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_As_Expense_Scale_Rate_Is_Deleted] ON [CapsPay].[As_Expense_Scale_Rate] ([Is_Deleted]) INCLUDE ([Contract_Id], [Expense_Definition_Id], [Scale_Rate]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_As_Expense_Scale_Rate_Expense_Definition_Id] ON [CapsPay].[As_Expense_Scale_Rate] ([Expense_Definition_Id]) INCLUDE ([Contract_Id], [Is_Deleted], [Scale_Rate], [Update_Count], [Updated_By], [Updated_On]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[As_Expense_Scale_Rate] WITH NOCHECK ADD CONSTRAINT [FK_As_Expense_Scale_Rate_Contract_Id_Hg_Contract] FOREIGN KEY ([Contract_Id]) REFERENCES [CapsPay].[Hg_Contract] ([Contract_Id])
GO
ALTER TABLE [CapsPay].[As_Expense_Scale_Rate] WITH NOCHECK ADD CONSTRAINT [FK_As_Expense_Scale_Rate_Expense_Definition_Id_As_Expense_Definition] FOREIGN KEY ([Expense_Definition_Id]) REFERENCES [CapsPay].[As_Expense_Definition] ([Expense_Definition_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_As_Expense_Scale_Rate]
ON [CapsPay].[As_Expense_Scale_Rate]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.As_Expense_Scale_Rate
    (
        Expense_Scale_Rate_Id,
        Expense_Definition_Id,
        Contract_Id,
        Scale_Rate,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By
    )
    SELECT dd.Expense_Scale_Rate_Id,
           dd.Expense_Definition_Id,
           dd.Contract_Id,
           dd.Scale_Rate,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Expense_Scale_Rate_Id = dd.Expense_Scale_Rate_Id
    WHERE (
              ISNULL(id.Expense_Definition_Id, 0) != ISNULL(dd.Expense_Definition_Id, 0)
              OR ISNULL(id.Contract_Id, 0) != ISNULL(dd.Contract_Id, 0)
              OR ISNULL(id.Scale_Rate, 0) != ISNULL(dd.Scale_Rate, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              
          );
END;
GO