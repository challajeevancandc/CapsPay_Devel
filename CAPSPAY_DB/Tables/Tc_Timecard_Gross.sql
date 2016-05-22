CREATE TABLE [CapsPay].[Tc_Timecard_Gross]
(
[Timecard_Gross_Id] [bigint] NOT NULL IDENTITY(28805475, 1) NOT FOR REPLICATION,
[Timecard_Header_Id] [bigint] NULL,
[Timecard_Day_Id] [bigint] NULL,
[Tk1_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk2_Val] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk3_Val] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk4_Val] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk5_Val] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk6_Val] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk7_Val] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk8_Val] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk9_Val] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk10_Val] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Pay_Type_Code] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Pay_Type] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[G_Mp1units] [int] NULL,
[G_Mp2units] [int] NULL,
[G_Is_Force] [bit] NULL,
[G_Calc_Pay_Rate] [decimal] (16, 6) NULL,
[G_Mult] [int] NULL,
[G_Hours] [decimal] (9, 2) NULL,
[G_Gross] [decimal] (20, 6) NULL,
[Is_Actual_Work] [bit] NULL,
[Is_Pensionable] [bit] NULL,
[Is_Compable] [bit] NULL,
[Is_Billable] [bit] NULL,
[Is_Holidayable] [bit] NULL,
[Is_Vacationable] [bit] NULL,
[Is_Taxable] [bit] NULL,
[G_Pension_Hours] [decimal] (9, 2) NULL,
[Is_From_Calc] [bit] NULL,
[Schedule_Occupation_Id] [int] SPARSE NULL,
[Tc_Fringe_Payout_Id] [bigint] SPARSE NULL,
[Tc_Timecard_Day_Hnw_Payout_Id] [bigint] SPARSE NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Temp_Id] [bigint] NULL,
[Hourly_Scale_Rate] [decimal] (20, 6) NOT NULL CONSTRAINT [DF__Tc_Timeca__Hourl__78D718B7] DEFAULT ((0)),
[Benefit_Hourly_Scale_Rate] [decimal] (20, 6) NOT NULL CONSTRAINT [DF__Tc_Timeca__Benef__79CB3CF0] DEFAULT ((0)),
[Pay_Type_Id] [int] NULL,
[Scale] [decimal] (16, 4) NULL,
[Job_Gl] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Proj_Gl] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Work_Div] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Work_Dept] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Hide_Rate] [bit] NOT NULL CONSTRAINT [DF__Tc_Timeca__Is_Hi__7ABF6129] DEFAULT ((0)),
[Is_Override_Sick_Time_Hours] [bit] NOT NULL CONSTRAINT [DF__Tc_Timeca__Is_Ov__7BB38562] DEFAULT ((0)),
[Sick_Time_Hours] [decimal] (8, 2) NOT NULL CONSTRAINT [DF__Tc_Timeca__Sick___7CA7A99B] DEFAULT ((0)),
[Is_Override_Pay_Amount] [bit] NULL,
[Work_State] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Actual_Work_Hours] [decimal] (9, 2) NOT NULL CONSTRAINT [DF__Tc_Timeca__Actua__7D9BCDD4] DEFAULT ((0)),
[Sort_Order] [bit] NOT NULL CONSTRAINT [DF__Tc_Timeca__Sort___7E8FF20D] DEFAULT ((0)),
[Is_Multiple] [bit] NOT NULL CONSTRAINT [DF__Tc_Timeca__Is_Mu__7F841646] DEFAULT ((0)),
[Is_Usage] [bit] NOT NULL CONSTRAINT [DF__Tc_Timeca__Is_Us__00783A7F] DEFAULT ((0)),
[Exp_Mask] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Exp_Mask_Corp] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Commissionable] [bit] NULL,
[Is_Expense] [bit] NULL,
[Is_Feesable] [bit] NULL,
[Is_Misc] [bit] NULL,
[Is_Other_Pay] [bit] NULL,
[Is_Supplemental_Pay] [bit] NULL,
[Rev_Mask] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Rev_Mask_Corp] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Client_Prod_Job_Num_Id] [int] NULL,
[Voucher_Number] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Work_Zone] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Work_Status] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Work_Day_Num] [int] NULL,
[Is_On_Prod] [bit] NULL,
[Work_Start_Date] [date] NULL,
[Work_End_Date] [date] NULL,
[Pay_Rate] [decimal] (20, 6) NULL,
[Hourly_Pay_Rate] [decimal] (20, 6) NULL,
[Hourly_Ot_Rate] [decimal] (20, 6) NULL,
[Geocode] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Project_Employee_Id] [int] NULL,
[Contract_Id] [int] NULL,
[Union_Local_Id] [int] NULL,
[Union_Id] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Project_Location_Id] [int] NULL,
[Expense_Location] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Occupation_Id] [int] NULL
)
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross] ADD CONSTRAINT [PK_Tc_Timecard_Gross] PRIMARY KEY CLUSTERED  ([Timecard_Gross_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Compable_Is_Deleted] ON [CapsPay].[Tc_Timecard_Gross] ([Is_Compable], [Is_Deleted]) INCLUDE ([Client_Prod_Job_Num_Id], [G_Mult], [Geocode], [Pay_Type], [Project_Location_Id], [Schedule_Occupation_Id], [Timecard_Day_Id], [Timecard_Header_Id], [Tk1_Val], [Tk10_Val], [Tk2_Val], [Tk3_Val], [Tk4_Val], [Tk5_Val], [Tk6_Val], [Tk7_Val], [Tk8_Val], [Tk9_Val], [Work_Start_Date], [Work_State])
GO
CREATE NONCLUSTERED INDEX [Ix_tc_timecard_gross_is_deleted] ON [CapsPay].[Tc_Timecard_Gross] ([Is_Deleted]) INCLUDE ([Client_Prod_Job_Num_Id], [Contract_Id], [Exp_Mask], [G_Calc_Pay_Rate], [G_Gross], [G_Hours], [G_Pension_Hours], [Hourly_Scale_Rate], [Is_Expense], [Is_Taxable], [Occupation_Id], [Pay_Rate], [Pay_Type], [Pay_Type_Id], [Project_Employee_Id], [Project_Location_Id], [Rev_Mask], [Schedule_Occupation_Id], [Tc_Timecard_Day_Hnw_Payout_Id], [Timecard_Day_Id], [Timecard_Gross_Id], [Timecard_Header_Id], [Tk1_Val], [Union_Id], [Union_Local_Id], [Work_End_Date], [Work_Start_Date], [Work_State])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Deleted_Pay_Type_Code_G_Gross] ON [CapsPay].[Tc_Timecard_Gross] ([Is_Deleted], [Pay_Type_Code], [G_Gross]) INCLUDE ([Timecard_Day_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Deleted_Work_Start_Date] ON [CapsPay].[Tc_Timecard_Gross] ([Is_Deleted], [Work_Start_Date]) INCLUDE ([Client_Prod_Job_Num_Id], [G_Calc_Pay_Rate], [G_Gross], [G_Hours], [Pay_Type], [Pay_Type_Id], [Schedule_Occupation_Id], [Timecard_Day_Id], [Timecard_Gross_Id], [Timecard_Header_Id], [Tk1_Val])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Schedule_Occupation_Id_Is_Deleted] ON [CapsPay].[Tc_Timecard_Gross] ([Schedule_Occupation_Id], [Is_Deleted]) INCLUDE ([Pay_Type_Id], [Timecard_Header_Id])
GO
CREATE NONCLUSTERED INDEX [Ix_tc_timecard_gross_timecard_day_id_is_deleted] ON [CapsPay].[Tc_Timecard_Gross] ([Timecard_Day_Id], [Is_Deleted]) INCLUDE ([Tc_Timecard_Day_Hnw_Payout_Id])
GO
CREATE NONCLUSTERED INDEX [Ix_tc_timecard_gross_timecard_header_id_is_deleted] ON [CapsPay].[Tc_Timecard_Gross] ([Timecard_Header_Id], [Is_Deleted]) INCLUDE ([Client_Prod_Job_Num_Id], [Contract_Id], [Exp_Mask], [G_Calc_Pay_Rate], [G_Gross], [G_Hours], [G_Mult], [G_Pension_Hours], [Hourly_Scale_Rate], [Is_Expense], [Is_Holidayable], [Is_Taxable], [Is_Vacationable], [Occupation_Id], [Pay_Type], [Pay_Type_Code], [Pay_Type_Id], [Project_Employee_Id], [Project_Location_Id], [Rev_Mask], [Scale], [Schedule_Occupation_Id], [Tc_Fringe_Payout_Id], [Timecard_Day_Id], [Timecard_Gross_Id], [Tk1_Val], [Tk10_Val], [Tk2_Val], [Tk3_Val], [Tk4_Val], [Tk5_Val], [Tk6_Val], [Tk7_Val], [Tk8_Val], [Tk9_Val], [Union_Local_Id], [Work_End_Date], [Work_Start_Date], [Work_State])
GO
