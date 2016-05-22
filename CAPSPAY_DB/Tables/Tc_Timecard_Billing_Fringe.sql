CREATE TABLE [CapsPay].[Tc_Timecard_Billing_Fringe]
(
[Timecard_Billing_Fringe_Id] [bigint] NOT NULL IDENTITY(1, 1),
[Timecard_Header_Id] [bigint] NULL,
[Fr_Fringe_Line_Id] [int] SPARSE NULL,
[Schedule_Occupation_Id] [int] NULL,
[Work_Date] [date] NULL,
[Work_State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Flat] [bit] NULL CONSTRAINT [DF_Tc_Timecard_Billing_Fringe_Is_Flat] DEFAULT ((0)),
[Amount_Billed_On] [decimal] (18, 2) NULL,
[Taxable_Amount] [decimal] (18, 2) NULL,
[Tax_Rate] [decimal] (16, 6) NULL,
[Calc_By] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Amount] [decimal] (18, 2) NULL,
[Description] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Country] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_Tc_Timecard_Billing_Fringe_Country] DEFAULT ('US'),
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
[Is_Deleted] [smallint] NULL CONSTRAINT [DF_Tc_Timecard_Billing_Fringe_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Tc_Timecard_Billing_Fringe_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Temp_Id] [bigint] NULL
)
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Fringe] ADD CONSTRAINT [PK__Tc_Timec__008DA0A7D0ACCD2E] PRIMARY KEY CLUSTERED  ([Timecard_Billing_Fringe_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Billing_Fringe_Is_Deleted] ON [CapsPay].[Tc_Timecard_Billing_Fringe] ([Is_Deleted]) INCLUDE ([Timecard_Billing_Fringe_Id], [Timecard_Header_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Billing_Fringe_Timecard_Header_Id_Is_Deleted] ON [CapsPay].[Tc_Timecard_Billing_Fringe] ([Timecard_Header_Id], [Is_Deleted], [Fr_Fringe_Line_Id], [Schedule_Occupation_Id], [Work_Date], [Work_State], [Is_Flat], [Amount_Billed_On], [Taxable_Amount], [Tax_Rate], [Calc_By], [Amount], [Country], [State], [Tk1_Val_Fringe], [Tk_Work_State])
GO
