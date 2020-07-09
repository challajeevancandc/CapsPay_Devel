CREATE TABLE [CapsPay].[Tc_Timecard_Billing_Workers_Comp]
(
[Timecard_Billing_Workers_Comp_Id] [bigint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Timecard_Header_Id] [bigint] NULL,
[Wc_Code_Id] [smallint] SPARSE NULL,
[Wc_State_Id] [int] SPARSE NULL,
[Schedule_Occupation_Id] [int] NULL,
[Work_Date] [date] NULL,
[Work_State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Flat] [bit] NULL CONSTRAINT [DF_Tc_Timecard_Billing_Workers_Comp_Is_Flat] DEFAULT ((0)),
[Amount_Billed_On] [decimal] (18, 2) NULL,
[Taxable_Amount] [decimal] (18, 2) NULL,
[Tax_Rate] [decimal] (16, 6) NULL,
[Calc_By] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Amount] [decimal] (18, 2) NULL,
[Description] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Country] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_Tc_Timecard_Billing_Workers_Comp_Country] DEFAULT ('US'),
[State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Client_Prod_Job_Num_Id] [int] SPARSE NULL,
[Tk1_Val_Fringe] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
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
[Tk_Work_State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [smallint] NULL CONSTRAINT [DF_Tc_Timecard_Billing_Workers_Comp_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Tc_Timecard_Billing_Workers_Comp_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Temp_Id] [bigint] NULL
) ON [Partition_By_Year_PS] ([Updated_On])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Workers_Comp] ADD CONSTRAINT [PK__Tc_Timecard_Billing_Workers_Comp_Timecard_Billing_Workers_Comp_Id] PRIMARY KEY NONCLUSTERED  ([Timecard_Billing_Workers_Comp_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Billing_Workers_Comp_Is_Deleted] ON [CapsPay].[Tc_Timecard_Billing_Workers_Comp] ([Is_Deleted]) INCLUDE ([Amount], [Amount_Billed_On], [Calc_By], [Client_Prod_Job_Num_Id], [Country], [Created_On], [Description], [Is_Flat], [Schedule_Occupation_Id], [State], [Tax_Rate], [Taxable_Amount], [Temp_Id], [Timecard_Billing_Workers_Comp_Id], [Timecard_Header_Id], [Tk_Work_State], [Tk1_Val], [Tk1_Val_Fringe], [Tk10_Val], [Tk2_Val], [Tk3_Val], [Tk4_Val], [Tk5_Val], [Tk6_Val], [Tk7_Val], [Tk8_Val], [Tk9_Val], [Update_Count], [Updated_By], [Updated_On], [Wc_Code_Id], [Wc_State_Id], [Work_Date], [Work_State]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Billing_Workers_Comp_Is_Deleted_Wc_Code_Id] ON [CapsPay].[Tc_Timecard_Billing_Workers_Comp] ([Is_Deleted], [Wc_Code_Id]) INCLUDE ([Amount], [Amount_Billed_On], [Schedule_Occupation_Id], [Timecard_Header_Id], [Tk1_Val], [Tk10_Val], [Tk2_Val], [Tk3_Val], [Tk4_Val], [Tk5_Val], [Tk6_Val], [Tk7_Val], [Tk8_Val], [Tk9_Val], [Work_Date]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [Ix_tc_timecard_billing_workers_comp_timecard_header_id_is_deleted] ON [CapsPay].[Tc_Timecard_Billing_Workers_Comp] ([Timecard_Header_Id], [Is_Deleted]) INCLUDE ([Amount], [Amount_Billed_On], [Calc_By], [Client_Prod_Job_Num_Id], [Country], [Created_On], [Description], [Is_Flat], [Schedule_Occupation_Id], [State], [Tax_Rate], [Taxable_Amount], [Temp_Id], [Timecard_Billing_Workers_Comp_Id], [Tk_Work_State], [Tk1_Val], [Tk1_Val_Fringe], [Tk10_Val], [Tk2_Val], [Tk3_Val], [Tk4_Val], [Tk5_Val], [Tk6_Val], [Tk7_Val], [Tk8_Val], [Tk9_Val], [Update_Count], [Updated_By], [Updated_On], [Wc_Code_Id], [Wc_State_Id], [Work_Date], [Work_State]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Billing_Workers_Comp_Timecard_Header_Id_Work_Date_Is_Deleted_Wc_Code_Id] ON [CapsPay].[Tc_Timecard_Billing_Workers_Comp] ([Timecard_Header_Id], [Work_Date], [Is_Deleted], [Wc_Code_Id]) INCLUDE ([Amount], [Amount_Billed_On], [Schedule_Occupation_Id], [Tk1_Val], [Tk10_Val], [Tk2_Val], [Tk3_Val], [Tk4_Val], [Tk5_Val], [Tk6_Val], [Tk7_Val], [Tk8_Val], [Tk9_Val]) ON [PRIMARY]
GO
CREATE CLUSTERED INDEX [ClusteredIndex_on_Partition_By_Year_PS_Updated_On] ON [CapsPay].[Tc_Timecard_Billing_Workers_Comp] ([Updated_On]) ON [Partition_By_Year_PS] ([Updated_On])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Workers_Comp] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Billing_Workers_Comp_Client_Prod_Job_Num_Id_Cl_Client_Prod_Job_Num] FOREIGN KEY ([Client_Prod_Job_Num_Id]) REFERENCES [CapsPay].[Cl_Client_Prod_Job_Num] ([Client_Prod_Job_Num_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Workers_Comp] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Billing_Workers_Comp_Schedule_Occupation_Id_Hg_Schedule_Occupation] FOREIGN KEY ([Schedule_Occupation_Id]) REFERENCES [CapsPay].[Hg_Schedule_Occupation] ([Schedule_Occupation_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Workers_Comp] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Billing_Workers_Comp_Timecard_Header_Id_Tc_Timecard_Header] FOREIGN KEY ([Timecard_Header_Id]) REFERENCES [CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Workers_Comp] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Billing_Workers_Comp_Wc_Code_Id_Cf_Wc_Code] FOREIGN KEY ([Wc_Code_Id]) REFERENCES [CapsPay].[Cf_Wc_Code] ([Wc_Code_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Workers_Comp] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Billing_Workers_Comp_Wc_State_Id_Cf_Wc_State] FOREIGN KEY ([Wc_State_Id]) REFERENCES [CapsPay].[Cf_Wc_State] ([Wc_State_Id])
GO
