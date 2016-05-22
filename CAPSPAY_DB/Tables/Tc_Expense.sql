CREATE TABLE [CapsPay].[Tc_Expense]
(
[Timecard_Expense_Id] [bigint] NOT NULL IDENTITY(602297, 1) NOT FOR REPLICATION,
[Expense_Definition_Id] [smallint] NULL,
[Timecard_Header_Id] [bigint] NULL,
[Client_Prod_Job_Num_Id] [bigint] NULL,
[Tk1_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk2_Val] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk3_Val] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk4_Val] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk5_Val] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk6_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk7_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk8_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk9_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk10_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Expense_Date] [date] NULL CONSTRAINT [DF_Tc_Expense_Expense_Date] DEFAULT ('2009-04-01'),
[Expense_Rate] [decimal] (16, 6) NULL CONSTRAINT [DF_Tc_Expense_Expense_Rate] DEFAULT ((1.0000)),
[Location_Id] [smallint] NULL,
[Expense_Quantity] [decimal] (13, 4) NULL,
[Expense_Amount] [decimal] (13, 4) NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Temp_Id] [bigint] NULL,
[Expense_Location] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Project_Location_Id] [int] NULL,
[Is_Split] [bit] SPARSE NULL,
[Sort_Order] [int] NULL,
[Is_Multiple] [bit] NULL,
[Is_Usage] [bit] NULL,
[Is_Session] [bit] NULL,
[Scale] [decimal] (16, 4) NULL,
[Is_Vacation] [bit] NULL,
[Is_Holiday] [bit] NULL,
[Is_Misc] [bit] NULL,
[Is_Expense] [bit] NULL,
[Is_Taxable] [bit] NULL,
[Is_Compable] [bit] NULL,
[Is_Fringeable] [bit] NULL,
[Is_Commissionable] [bit] NULL,
[Is_Feesable] [bit] NULL,
[Rev_Mask] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Exp_Mask] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Rev_Mask_Corp] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Exp_Mask_Corp] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Supplemental_Pay] [bit] NULL,
[Pay_Type_Id] [int] NULL
)
GO
ALTER TABLE [CapsPay].[Tc_Expense] ADD CONSTRAINT [PK_Tc_Expense] PRIMARY KEY CLUSTERED  ([Timecard_Expense_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Expense_Expense_Date_Is_Deleted] ON [CapsPay].[Tc_Expense] ([Expense_Date], [Is_Deleted]) INCLUDE ([Client_Prod_Job_Num_Id], [Expense_Amount], [Expense_Definition_Id], [Expense_Quantity], [Expense_Rate], [Timecard_Expense_Id], [Timecard_Header_Id], [Tk1_Val])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Expense_Is_Deleted] ON [CapsPay].[Tc_Expense] ([Is_Deleted]) INCLUDE ([Client_Prod_Job_Num_Id], [Expense_Amount], [Expense_Date], [Expense_Definition_Id], [Expense_Quantity], [Expense_Rate], [Timecard_Expense_Id], [Timecard_Header_Id], [Tk1_Val])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Expense_Is_Deleted_Expense_Date] ON [CapsPay].[Tc_Expense] ([Is_Deleted], [Expense_Date]) INCLUDE ([Expense_Amount], [Expense_Definition_Id], [Expense_Quantity], [Expense_Rate], [Location_Id], [Timecard_Expense_Id], [Timecard_Header_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Expense_Is_Deleted_is_misc_is_taxable] ON [CapsPay].[Tc_Expense] ([Is_Deleted], [Is_Misc], [Is_Taxable]) INCLUDE ([Expense_Amount], [Expense_Definition_Id], [Sort_Order], [Timecard_Header_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Expense_Is_Deleted_Pay_Type_Id] ON [CapsPay].[Tc_Expense] ([Is_Deleted], [Pay_Type_Id]) INCLUDE ([Client_Prod_Job_Num_Id], [Exp_Mask], [Exp_Mask_Corp], [Expense_Amount], [Expense_Date], [Expense_Definition_Id], [Expense_Location], [Expense_Quantity], [Expense_Rate], [Is_Commissionable], [Is_Compable], [Is_Expense], [Is_Feesable], [Is_Fringeable], [Is_Holiday], [Is_Misc], [Is_Multiple], [Is_Session], [Is_Split], [Is_Supplemental_Pay], [Is_Taxable], [Is_Usage], [Is_Vacation], [Location_Id], [Project_Location_Id], [Rev_Mask], [Rev_Mask_Corp], [Scale], [Sort_Order], [Temp_Id], [Timecard_Expense_Id], [Timecard_Header_Id], [Tk1_Val], [Tk10_Val], [Tk2_Val], [Tk3_Val], [Tk4_Val], [Tk5_Val], [Tk6_Val], [Tk7_Val], [Tk8_Val], [Tk9_Val], [Update_Count], [Updated_By], [Updated_On])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Expense_Timecard_Header_Id_Is_Deleted] ON [CapsPay].[Tc_Expense] ([Timecard_Header_Id], [Is_Deleted]) INCLUDE ([Client_Prod_Job_Num_Id], [Expense_Amount], [Expense_Date], [Expense_Definition_Id], [Tk1_Val])
GO
ALTER TABLE [CapsPay].[Tc_Expense] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Expense_Expense_Definition_Id_As_Expense_Definition] FOREIGN KEY ([Expense_Definition_Id]) REFERENCES [CapsPay].[As_Expense_Definition] ([Expense_Definition_Id])
GO
ALTER TABLE [CapsPay].[Tc_Expense] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Expense_Timecard_Header_Id_Tc_Timecard_Header] FOREIGN KEY ([Timecard_Header_Id]) REFERENCES [CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Id])
GO
