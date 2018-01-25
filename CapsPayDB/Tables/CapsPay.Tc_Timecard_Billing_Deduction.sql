CREATE TABLE [CapsPay].[Tc_Timecard_Billing_Deduction]
(
[Timecard_Billing_Deduction_Id] [bigint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Timecard_Header_Id] [bigint] NULL,
[Deduction_Type_Id] [int] SPARSE NULL,
[Schedule_Occupation_Id] [int] NULL,
[Work_Date] [date] NULL,
[Work_State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Flat] [bit] NULL CONSTRAINT [DF_Tc_Timecard_Billing_Deduction_Is_Flat] DEFAULT ((0)),
[Amount_Billed_On] [decimal] (18, 2) NULL,
[Taxable_Amount] [decimal] (18, 2) NULL,
[Tax_Rate] [decimal] (16, 6) NULL,
[Calc_By] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Amount] [decimal] (18, 2) NULL,
[Description] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Country] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_Tc_Timecard_Billing_Deduction_Country] DEFAULT ('US'),
[State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Client_Prod_Job_Num_Id] [int] SPARSE NULL,
[Tk1_Val_Fringe] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk1_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS SPARSE NULL,
[Tk2_Val] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS SPARSE NULL,
[Tk3_Val] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS SPARSE NULL,
[Tk4_Val] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS SPARSE NULL,
[Tk5_Val] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS SPARSE NULL,
[Tk6_Val] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS SPARSE NULL,
[Tk7_Val] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS SPARSE NULL,
[Tk8_Val] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS SPARSE NULL,
[Tk9_Val] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS SPARSE NULL,
[Tk10_Val] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS SPARSE NULL,
[Tk_Work_State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [smallint] NULL CONSTRAINT [DF_Tc_Timecard_Billing_Deduction_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Tc_Timecard_Billing_Deduction_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Temp_Id] [bigint] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Deduction] ADD CONSTRAINT [PK__Tc_Timec__A53EEDE880880C15] PRIMARY KEY CLUSTERED  ([Timecard_Billing_Deduction_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Billing_Deduction_Deduction_Type_Id_Is_Deleted] ON [CapsPay].[Tc_Timecard_Billing_Deduction] ([Deduction_Type_Id], [Is_Deleted]) INCLUDE ([Amount], [Amount_Billed_On], [Timecard_Header_Id], [Work_State]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Billing_Deduction_Is_Deleted] ON [CapsPay].[Tc_Timecard_Billing_Deduction] ([Is_Deleted]) INCLUDE ([Amount], [Amount_Billed_On], [Client_Prod_Job_Num_Id], [Deduction_Type_Id], [Description], [Schedule_Occupation_Id], [Timecard_Billing_Deduction_Id], [Timecard_Header_Id], [Tk1_Val], [Tk1_Val_Fringe], [Tk10_Val], [Tk2_Val], [Tk3_Val], [Tk4_Val], [Tk5_Val], [Tk6_Val], [Tk7_Val], [Tk8_Val], [Tk9_Val], [Work_Date], [Work_State]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Billing_Deduction_State] ON [CapsPay].[Tc_Timecard_Billing_Deduction] ([State]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Billing_Deduction_Timecard_Header_Id_Is_Deleted] ON [CapsPay].[Tc_Timecard_Billing_Deduction] ([Timecard_Header_Id], [Is_Deleted]) INCLUDE ([Amount], [Amount_Billed_On], [Calc_By], [Client_Prod_Job_Num_Id], [Deduction_Type_Id], [Description], [Schedule_Occupation_Id], [State], [Tax_Rate], [Taxable_Amount], [Tk_Work_State], [Tk1_Val], [Tk1_Val_Fringe], [Tk10_Val], [Tk2_Val], [Tk3_Val], [Tk4_Val], [Tk5_Val], [Tk6_Val], [Tk7_Val], [Tk8_Val], [Tk9_Val], [Update_Count], [Work_Date], [Work_State]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Billing_Deduction_Tk1_Val_Is_Deleted] ON [CapsPay].[Tc_Timecard_Billing_Deduction] ([Tk1_Val], [Is_Deleted]) INCLUDE ([Deduction_Type_Id], [Description], [Schedule_Occupation_Id], [Timecard_Billing_Deduction_Id], [Timecard_Header_Id], [Work_Date], [Work_State]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Deduction] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Billing_Deduction_Client_Prod_Job_Num_Id_Cl_Client_Prod_Job_Num] FOREIGN KEY ([Client_Prod_Job_Num_Id]) REFERENCES [CapsPay].[Cl_Client_Prod_Job_Num] ([Client_Prod_Job_Num_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Deduction] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Billing_Deduction_Deduction_Type_Id_Pr_Deduction_Type] FOREIGN KEY ([Deduction_Type_Id]) REFERENCES [CapsPay].[Pr_Deduction_Type] ([Deduction_Type_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Deduction] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Billing_Deduction_Schedule_Occupation_Id_Hg_Schedule_Occupation] FOREIGN KEY ([Schedule_Occupation_Id]) REFERENCES [CapsPay].[Hg_Schedule_Occupation] ([Schedule_Occupation_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Deduction] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Billing_Deduction_Timecard_Header_Id_Tc_Timecard_Header] FOREIGN KEY ([Timecard_Header_Id]) REFERENCES [CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Id])
GO
