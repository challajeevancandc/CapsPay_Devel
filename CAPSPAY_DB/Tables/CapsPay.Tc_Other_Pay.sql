CREATE TABLE [CapsPay].[Tc_Other_Pay]
(
[Timecard_Other_Pay_Id] [int] NOT NULL IDENTITY(99823, 1) NOT FOR REPLICATION,
[Other_Pay_Definition_Id] [smallint] NULL,
[Timecard_Header_Id] [bigint] NULL,
[Timecard_Day_Id] [bigint] NULL,
[Other_Pay_Date] [date] NULL,
[Other_Pay_Rate] [decimal] (16, 6) NULL,
[Other_Pay_Quantity] [decimal] (13, 4) NULL,
[Other_Pay_Total_Gross] [decimal] (13, 2) NULL,
[Tk1_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk2_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk3_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk4_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk5_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk6_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk7_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk8_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk9_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk10_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Temp_Id] [bigint] NULL,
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
ALTER TABLE [CapsPay].[Tc_Other_Pay] ADD CONSTRAINT [PK_Tc_Other_Pay] PRIMARY KEY CLUSTERED  ([Timecard_Other_Pay_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Other_Pay_Is_Deleted] ON [CapsPay].[Tc_Other_Pay] ([Is_Deleted]) INCLUDE ([is_holiday], [is_taxable], [is_vacation], [Other_Pay_Total_Gross], [Timecard_Header_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Other_Pay_Is_Deleted_is_misc_is_taxable] ON [CapsPay].[Tc_Other_Pay] ([Is_Deleted], [is_misc], [is_taxable]) INCLUDE ([Other_Pay_Definition_Id], [Other_Pay_Total_Gross], [sort_order], [Timecard_Header_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Other_Pay_Is_Deleted_Other_Pay_Date] ON [CapsPay].[Tc_Other_Pay] ([Is_Deleted], [Other_Pay_Date]) INCLUDE ([Other_Pay_Definition_Id], [Other_Pay_Quantity], [Other_Pay_Rate], [Other_Pay_Total_Gross], [Timecard_Header_Id], [Timecard_Other_Pay_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Other_Pay_Other_Pay_Definition_Id_Is_Deleted] ON [CapsPay].[Tc_Other_Pay] ([Other_Pay_Definition_Id], [Is_Deleted]) INCLUDE ([exp_mask], [exp_mask_corp], [is_commissionable], [is_compable], [is_expense], [is_feesable], [is_fringeable], [is_holiday], [is_misc], [is_multiple], [is_supplemental_pay], [is_taxable], [is_usage], [is_vacation], [Other_Pay_Date], [Other_Pay_Quantity], [Other_Pay_Rate], [Other_Pay_Total_Gross], [Pay_Type_Id], [rev_mask], [rev_mask_corp], [scale], [sort_order], [Timecard_Header_Id], [Timecard_Other_Pay_Id], [Tk1_Val], [Tk10_Val], [Tk2_Val], [Tk3_Val], [Tk4_Val], [Tk5_Val], [Tk6_Val], [Tk7_Val], [Tk8_Val], [Tk9_Val], [Update_Count], [Updated_By], [Updated_On])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Other_Pay_Timecard_Header_Id_Is_Deleted] ON [CapsPay].[Tc_Other_Pay] ([Timecard_Header_Id], [Is_Deleted]) INCLUDE ([Other_Pay_Total_Gross])
GO
ALTER TABLE [CapsPay].[Tc_Other_Pay] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Other_Pay_Other_Pay_Definition_Id_As_Other_Pay_Definition] FOREIGN KEY ([Other_Pay_Definition_Id]) REFERENCES [CapsPay].[As_Other_Pay_Definition] ([Other_Pay_Definition_Id])
GO
ALTER TABLE [CapsPay].[Tc_Other_Pay] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Other_Pay_Timecard_Header_Id_Tc_Timecard_Header] FOREIGN KEY ([Timecard_Header_Id]) REFERENCES [CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Id])
GO
