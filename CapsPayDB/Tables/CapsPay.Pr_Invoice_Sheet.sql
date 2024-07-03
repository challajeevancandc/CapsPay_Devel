CREATE TABLE [CapsPay].[Pr_Invoice_Sheet]
(
[Invoice_Sheet_Id] [int] NOT NULL IDENTITY(1960303, 1) NOT FOR REPLICATION,
[Invoice_Id] [bigint] NULL,
[Pay_Date] [date] NULL,
[Pay_Year] [int] NULL,
[Pay_Year_Month] [int] NULL,
[Project_Employee_Id] [int] NULL,
[Eor_Employee_Id] [int] NULL,
[Is_Error] [bit] NULL CONSTRAINT [DF_Pr_Invoice_Sheet_Is_Error] DEFAULT ((0)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Pr_Invoice_Sheet_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Pr_Invoice_Sheet_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pr_Invoice_Sheet] ADD CONSTRAINT [PK_Pr_Invoice_Sheet] PRIMARY KEY CLUSTERED  ([Invoice_Sheet_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Sheet_Eor_Employee_Id_Is_Deleted] ON [CapsPay].[Pr_Invoice_Sheet] ([Eor_Employee_Id], [Is_Deleted]) INCLUDE ([Invoice_Id], [Invoice_Sheet_Id], [Project_Employee_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Sheet_Eor_Employee_Id_Is_Deleted_Pay_Date] ON [CapsPay].[Pr_Invoice_Sheet] ([Eor_Employee_Id], [Is_Deleted], [Pay_Date]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Sheet_Invoice_Id_Is_Deleted] ON [CapsPay].[Pr_Invoice_Sheet] ([Invoice_Id], [Is_Deleted], [Eor_Employee_Id], [Pay_Date]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Sheet_Project_Employee_Id_Is_Deleted] ON [CapsPay].[Pr_Invoice_Sheet] ([Project_Employee_Id], [Is_Deleted]) INCLUDE ([Invoice_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Invoice_Sheet_Is_Deleted] ON [CapsPay].[Pr_Invoice_Sheet] ([Is_Deleted]) INCLUDE ([Project_Employee_Id], [Invoice_Id], [Eor_Employee_Id]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pr_Invoice_Sheet] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Invoice_Sheet_Eor_Employee_Id_Eo_Eor_Employee] FOREIGN KEY ([Eor_Employee_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee] ([Eor_Employee_Id])
GO
ALTER TABLE [CapsPay].[Pr_Invoice_Sheet] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Invoice_Sheet_Invoice_Id_Pr_Invoice] FOREIGN KEY ([Invoice_Id]) REFERENCES [CapsPay].[Pr_Invoice] ([Invoice_Id])
GO
ALTER TABLE [CapsPay].[Pr_Invoice_Sheet] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Invoice_Sheet_Project_Employee_Id_Em_Project_Employee] FOREIGN KEY ([Project_Employee_Id]) REFERENCES [CapsPay].[Em_Project_Employee] ([Project_Employee_Id])
GO
