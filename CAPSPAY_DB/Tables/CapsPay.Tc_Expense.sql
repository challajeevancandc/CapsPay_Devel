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
[sort_order] [int] NULL,
[is_multiple] [bit] NULL,
[is_usage] [bit] NULL,
[is_session] [bit] NULL,
[scale] [decimal] (16, 4) NULL,
[is_vacation] [bit] NULL,
[is_holiday] [bit] NULL,
[is_misc] [bit] NULL,
[is_expense] [bit] NULL,
[is_taxable] [bit] NULL,
[is_compable] [bit] NULL,
[is_fringeable] [bit] NULL,
[is_commissionable] [bit] NULL,
[is_feesable] [bit] NULL,
[rev_mask] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[exp_mask] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[rev_mask_corp] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[exp_mask_corp] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[is_supplemental_pay] [bit] NULL,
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
CREATE NONCLUSTERED INDEX [IX_Tc_Expense_Is_Deleted_is_misc_is_taxable] ON [CapsPay].[Tc_Expense] ([Is_Deleted], [is_misc], [is_taxable]) INCLUDE ([Expense_Amount], [Expense_Definition_Id], [sort_order], [Timecard_Header_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Expense_Timecard_Header_Id_Is_Deleted] ON [CapsPay].[Tc_Expense] ([Timecard_Header_Id], [Is_Deleted]) INCLUDE ([Client_Prod_Job_Num_Id], [Expense_Amount], [Expense_Date], [Expense_Definition_Id], [Tk1_Val])
GO
ALTER TABLE [CapsPay].[Tc_Expense] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Expense_Expense_Definition_Id_As_Expense_Definition] FOREIGN KEY ([Expense_Definition_Id]) REFERENCES [CapsPay].[As_Expense_Definition] ([Expense_Definition_Id])
GO
ALTER TABLE [CapsPay].[Tc_Expense] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Expense_Timecard_Header_Id_Tc_Timecard_Header] FOREIGN KEY ([Timecard_Header_Id]) REFERENCES [CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Id])
GO
