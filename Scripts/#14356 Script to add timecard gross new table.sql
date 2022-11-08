--Part1-------------------

/****** Object:  Table [CapsPay].[Tc_Timecard_Gross_new]    Script Date: 9/22/2022 4:26:29 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO
--drop table if exists [CapsPay].[Tc_Timecard_Gross_new];

CREATE TABLE [CapsPay].[Tc_Timecard_Gross_new](
	[Timecard_Gross_Id] [bigint]  NOT NULL IDENTITY(28805475, 1) NOT FOR REPLICATION,
	[Timecard_Header_Id] [bigint] NULL,
	[Timecard_Day_Id] [bigint] NULL,
	[Tk1_Val] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Tk2_Val] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Tk3_Val] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Tk4_Val] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Tk5_Val] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Tk6_Val] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Tk7_Val] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Tk8_Val] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Tk9_Val] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Tk10_Val] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Pay_Type_Code] [varchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Pay_Type] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[G_Mp1units] [int] NULL,
	[G_Mp2units] [int] NULL,
	[G_Is_Force] [bit] NULL,
	[G_Calc_Pay_Rate] [decimal](16, 6) NULL,
	[G_Mult] [decimal](16, 6) NULL,
	[G_Hours] [decimal](9, 2) NULL,
	[G_Gross] [decimal](20, 6) NULL,
	[Is_Actual_Work] [bit] NULL,
	[Is_Pensionable] [bit] NULL,
	[Is_Compable] [bit] NULL,
	[Is_Billable] [bit] NULL,
	[Is_Holidayable] [bit] NULL,
	[Is_Vacationable] [bit] NULL,
	[Is_Taxable] [bit] NULL,
	[G_Pension_Hours] [decimal](9, 2) NULL,
	[Is_From_Calc] [bit] NULL,
	[Schedule_Occupation_Id] [int] SPARSE  NULL,
	[Tc_Fringe_Payout_Id] [bigint] SPARSE  NULL,
	[Tc_Timecard_Day_Hnw_Payout_Id] [bigint] SPARSE  NULL,
	[Is_Deleted] [smallint] NULL,
	[Update_Count] [int] NULL,
	[Updated_On] [datetime] NOT NULL,
	[Updated_By] [int] NULL,
	[Temp_Id] [bigint] NULL,
	[Hourly_Scale_Rate] [decimal](20, 6) NOT NULL,
	[Benefit_Hourly_Scale_Rate] [decimal](20, 6) NOT NULL,
	[Pay_Type_Id] [int] NULL,
	[Scale] [decimal](16, 4) NULL,
	[Job_Gl] [varchar](15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Proj_Gl] [varchar](15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Work_Div] [varchar](15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Work_Dept] [varchar](15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Is_Hide_Rate] [bit] NOT NULL,
	[Is_Override_Sick_Time_Hours] [bit] NOT NULL,
	[Sick_Time_Hours] [decimal](8, 2) NOT NULL,
	[Is_Override_Pay_Amount] [bit] NULL,
	[Work_State] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Actual_Work_Hours] [decimal](9, 2) NOT NULL,
	[Sort_Order] [int] NOT NULL,
	[Is_Multiple] [bit] NOT NULL,
	[Is_Usage] [bit] NOT NULL,
	[Exp_Mask] [varchar](30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Exp_Mask_Corp] [varchar](30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Is_Commissionable] [bit] NULL,
	[Is_Expense] [bit] NULL,
	[Is_Feesable] [bit] NULL,
	[Is_Misc] [bit] NULL,
	[Is_Other_Pay] [bit] NULL,
	[Is_Supplemental_Pay] [bit] NULL,
	[Rev_Mask] [varchar](30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Rev_Mask_Corp] [varchar](30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Client_Prod_Job_Num_Id] [int] NULL,
	[Voucher_Number] [varchar](15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Work_Zone] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Work_Status] [varchar](30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Work_Day_Num] [int] NULL,
	[Is_On_Prod] [bit] NULL,
	[Work_Start_Date] [date] NULL,
	[Work_End_Date] [date] NULL,
	[Pay_Rate] [decimal](20, 6) NULL,
	[Hourly_Pay_Rate] [decimal](20, 6) NULL,
	[Hourly_Ot_Rate] [decimal](20, 6) NULL,
	[Geocode] [varchar](40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Project_Employee_Id] [int] NULL,
	[Contract_Id] [int] NULL,
	[Union_Local_Id] [int] NULL,
	[Union_Id] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Project_Location_Id] [int] NULL,
	[Expense_Location] [varchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Occupation_Id] [int] NULL,
	[Location_Id] [smallint] NULL,
	[Is_Split] [bit] NULL,
	[Is_Pay_Type_Sick_Time_Accrual] [bit] NOT NULL,
	[is_worked_hours] [bit] NOT NULL,
	[G_Pension_Gross] [decimal](9, 2) NULL,
	[G_Pension_Units] [decimal](9, 2) NULL,
	[Is_Cfwt_Exempt] [bit] NULL,
	[Created_On] datetime not null CONSTRAINT DF_Tc_Timecard_Gross_new_Created_On DEFAULT getdate()
) 
GO

SET IDENTITY_INSERT [CapsPay].[Tc_Timecard_Gross_new] ON; 

INSERT INTO [CapsPay].[Tc_Timecard_Gross_new] with(tablock)
      ([Timecard_Gross_Id]
      ,[Timecard_Header_Id]
      ,[Timecard_Day_Id]
      ,[Tk1_Val]
      ,[Tk2_Val]
      ,[Tk3_Val]
      ,[Tk4_Val]
      ,[Tk5_Val]
      ,[Tk6_Val]
      ,[Tk7_Val]
      ,[Tk8_Val]
      ,[Tk9_Val]
      ,[Tk10_Val]
      ,[Pay_Type_Code]
      ,[Pay_Type]
      ,[G_Mp1units]
      ,[G_Mp2units]
      ,[G_Is_Force]
      ,[G_Calc_Pay_Rate]
      ,[G_Mult]
      ,[G_Hours]
      ,[G_Gross]
      ,[Is_Actual_Work]
      ,[Is_Pensionable]
      ,[Is_Compable]
      ,[Is_Billable]
      ,[Is_Holidayable]
      ,[Is_Vacationable]
      ,[Is_Taxable]
      ,[G_Pension_Hours]
      ,[Is_From_Calc]
	  ,Schedule_Occupation_Id
	  ,Tc_Fringe_Payout_Id
	  ,Tc_Timecard_Day_Hnw_Payout_Id
      ,[Is_Deleted]
      ,[Update_Count]
      ,[Updated_On]
      ,[Updated_By]
      ,[Temp_Id]
      ,[Hourly_Scale_Rate]
      ,[Benefit_Hourly_Scale_Rate]
      ,[Pay_Type_Id]
      ,[Scale]
      ,[Job_Gl]
      ,[Proj_Gl]
      ,[Work_Div]
      ,[Work_Dept]
      ,[Is_Hide_Rate]
      ,[Is_Override_Sick_Time_Hours]
      ,[Sick_Time_Hours]
      ,[Is_Override_Pay_Amount]
      ,[Work_State]
      ,[Actual_Work_Hours]
      ,[Sort_Order]
      ,[Is_Multiple]
      ,[Is_Usage]
      ,[Exp_Mask]
      ,[Exp_Mask_Corp]
      ,[Is_Commissionable]
      ,[Is_Expense]
      ,[Is_Feesable]
      ,[Is_Misc]
      ,[Is_Other_Pay]
      ,[Is_Supplemental_Pay]
      ,[Rev_Mask]
      ,[Rev_Mask_Corp]
      ,[Client_Prod_Job_Num_Id]
      ,[Voucher_Number]
      ,[Work_Zone]
      ,[Work_Status]
      ,[Work_Day_Num]
      ,[Is_On_Prod]
      ,[Work_Start_Date]
      ,[Work_End_Date]
      ,[Pay_Rate]
      ,[Hourly_Pay_Rate]
      ,[Hourly_Ot_Rate]
      ,[Geocode]
      ,[Project_Employee_Id]
      ,[Contract_Id]
      ,[Union_Local_Id]
      ,[Union_Id]
      ,[Project_Location_Id]
      ,[Expense_Location]
      ,[Occupation_Id]
      ,[Location_Id]
      ,[Is_Split]
      ,[Is_Pay_Type_Sick_Time_Accrual]
      ,[is_worked_hours]
      ,[G_Pension_Gross]
      ,[G_Pension_Units]
      ,[Is_Cfwt_Exempt]
      ,[Created_On])
  SELECT 
       [Timecard_Gross_Id]
      ,[Timecard_Header_Id]
      ,[Timecard_Day_Id]
      ,[Tk1_Val]
      ,[Tk2_Val]
      ,[Tk3_Val]
      ,[Tk4_Val]
      ,[Tk5_Val]
      ,[Tk6_Val]
      ,[Tk7_Val]
      ,[Tk8_Val]
      ,[Tk9_Val]
      ,[Tk10_Val]
      ,[Pay_Type_Code]
      ,[Pay_Type]
      ,[G_Mp1units]
      ,[G_Mp2units]
      ,[G_Is_Force]
      ,[G_Calc_Pay_Rate]
      ,[G_Mult]
      ,[G_Hours]
      ,[G_Gross]
      ,[Is_Actual_Work]
      ,[Is_Pensionable]
      ,[Is_Compable]
      ,[Is_Billable]
      ,[Is_Holidayable]
      ,[Is_Vacationable]
      ,[Is_Taxable]
      ,[G_Pension_Hours]
      ,[Is_From_Calc]
	  ,Schedule_Occupation_Id
	  ,Tc_Fringe_Payout_Id
	  ,Tc_Timecard_Day_Hnw_Payout_Id
      ,[Is_Deleted]
      ,[Update_Count]
      ,[Updated_On]
      ,[Updated_By]
      ,[Temp_Id]
      ,[Hourly_Scale_Rate]
      ,[Benefit_Hourly_Scale_Rate]
      ,[Pay_Type_Id]
      ,[Scale]
      ,[Job_Gl]
      ,[Proj_Gl]
      ,[Work_Div]
      ,[Work_Dept]
      ,[Is_Hide_Rate]
      ,[Is_Override_Sick_Time_Hours]
      ,[Sick_Time_Hours]
      ,[Is_Override_Pay_Amount]
      ,[Work_State]
      ,[Actual_Work_Hours]
      ,[Sort_Order]
      ,[Is_Multiple]
      ,[Is_Usage]
      ,[Exp_Mask]
      ,[Exp_Mask_Corp]
      ,[Is_Commissionable]
      ,[Is_Expense]
      ,[Is_Feesable]
      ,[Is_Misc]
      ,[Is_Other_Pay]
      ,[Is_Supplemental_Pay]
      ,[Rev_Mask]
      ,[Rev_Mask_Corp]
      ,[Client_Prod_Job_Num_Id]
      ,[Voucher_Number]
      ,[Work_Zone]
      ,[Work_Status]
      ,[Work_Day_Num]
      ,[Is_On_Prod]
      ,[Work_Start_Date]
      ,[Work_End_Date]
      ,[Pay_Rate]
      ,[Hourly_Pay_Rate]
      ,[Hourly_Ot_Rate]
      ,[Geocode]
      ,[Project_Employee_Id]
      ,[Contract_Id]
      ,[Union_Local_Id]
      ,[Union_Id]
      ,[Project_Location_Id]
      ,[Expense_Location]
      ,[Occupation_Id]
      ,[Location_Id]
      ,[Is_Split]
      ,[Is_Pay_Type_Sick_Time_Accrual]
      ,[is_worked_hours]
      ,[G_Pension_Gross]
      ,[G_Pension_Units]
      ,[Is_Cfwt_Exempt]
	  ,[updated_on] as [created_on]
  FROM [CapsPay].[Tc_Timecard_Gross] with(nolock)
  order by [updated_on]
          ,[Timecard_Gross_Id];

  SET IDENTITY_INSERT [CapsPay].[Tc_Timecard_Gross_new] Off; 

---
---
---

SET ANSI_PADDING OFF
GO

SET ANSI_PADDING ON
GO

--Part2-------------------
CREATE UNIQUE CLUSTERED INDEX [ClusteredIndex_on_Partition_By_Year_PS_Tc_Timecard_Gross_Created_On] ON [CapsPay].[Tc_Timecard_Gross_new] ([Created_On] ASC, [Timecard_Gross_Id] ASC )WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [Partition_By_Year_PS]([Created_On])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Compable_Is_Deleted] ON [CapsPay].[Tc_Timecard_Gross_new] ([Is_Compable], [Is_Deleted]) INCLUDE ([Client_Prod_Job_Num_Id], [G_Mult], [Geocode], [Tk7_Val], [Tk8_Val], [Tk9_Val], [Work_Start_Date], [Work_State], [Tk10_Val], [Tk2_Val], [Tk3_Val], [Tk4_Val], [Tk5_Val], [Tk6_Val], [Pay_Type], [Project_Location_Id], [Schedule_Occupation_Id], [Timecard_Day_Id], [Timecard_Header_Id], [Tk1_Val]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [Ix_tc_timecard_gross_is_deleted] ON [CapsPay].[Tc_Timecard_Gross_new] ([Is_Deleted]) INCLUDE ([Client_Prod_Job_Num_Id], [Contract_Id], [Exp_Mask], [G_Calc_Pay_Rate], [Actual_Work_Hours], [Sick_Time_Hours], [Location_Id], [Tk1_Val], [Union_Local_Id], [Work_End_Date], [Work_Start_Date], [Work_State], [Pay_Type_Code], [Rev_Mask], [Schedule_Occupation_Id], [Tc_Timecard_Day_Hnw_Payout_Id], [Timecard_Day_Id], [Timecard_Gross_Id], [Timecard_Header_Id], [Occupation_Id], [Pay_Rate], [Pay_Type], [Pay_Type_Id], [Project_Employee_Id], [Project_Location_Id], [G_Gross], [G_Hours], [G_Pension_Hours], [Hourly_Scale_Rate], [Is_Expense], [Is_Taxable]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Deleted_Pay_Type_Code_G_Gross] ON [CapsPay].[Tc_Timecard_Gross_new] ([Is_Deleted], [Pay_Type_Code], [G_Gross]) INCLUDE ([Timecard_Day_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [Ix_Tc_Timecard_Gross_Is_Deleted_Pay_Type_Id] ON [CapsPay].[Tc_Timecard_Gross_new] ([Is_Deleted], [Pay_Type_Id]) INCLUDE ([Timecard_Header_Id], [Work_End_Date], [Union_Local_Id], [Project_Location_Id], [Location_Id], [Pay_Type_Code], [Schedule_Occupation_Id], [Sick_Time_Hours], [Work_State], [Actual_Work_Hours], [Work_Start_Date]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Deleted_Project_Location_Id] ON [CapsPay].[Tc_Timecard_Gross_new] ([Is_Deleted], [Project_Location_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Deleted_Work_Start_Date] ON [CapsPay].[Tc_Timecard_Gross_new] ([Is_Deleted], [Work_Start_Date]) INCLUDE ([Client_Prod_Job_Num_Id], [G_Calc_Pay_Rate], [G_Gross], [Timecard_Header_Id], [Tk1_Val], [G_Hours], [Pay_Type], [Pay_Type_Id], [Schedule_Occupation_Id], [Timecard_Day_Id], [Timecard_Gross_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Pensionable_Is_Deleted] ON [CapsPay].[Tc_Timecard_Gross_new] ([Is_Pensionable], [Is_Deleted]) INCLUDE ([Timecard_Day_Id], [Timecard_Header_Id], [Union_Local_Id], [Work_End_Date], [Work_Start_Date], [Work_State], [G_Gross], [G_Hours], [G_Pension_Hours], [Occupation_Id], [Pay_Type_Id], [Schedule_Occupation_Id], [Contract_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Taxable_Is_Deleted] ON [CapsPay].[Tc_Timecard_Gross_new] ([Is_Taxable], [Is_Deleted]) INCLUDE ([Actual_Work_Hours], [Project_Employee_Id], [Project_Location_Id], [Schedule_Occupation_Id], [Timecard_Header_Id], [Work_End_Date], [Work_Start_Date], [G_Gross], [G_Hours], [Geocode], [Is_Supplemental_Pay], [is_worked_hours], [Location_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Taxable_Is_Deleted_Is_Misc] ON [CapsPay].[Tc_Timecard_Gross_new] ([Is_Taxable], [Is_Deleted], [Is_Misc]) INCLUDE ([G_Gross], [Pay_Type_Id], [Timecard_Header_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Pay_Type] ON [CapsPay].[Tc_Timecard_Gross_new] ([Pay_Type]) INCLUDE ([Actual_Work_Hours], [Benefit_Hourly_Scale_Rate], [Client_Prod_Job_Num_Id], [Contract_Id], [Work_State], [Work_Status], [Work_Zone], [Voucher_Number], [Work_Day_Num], [Work_Dept], [Work_Div], [Work_End_Date], [Work_Start_Date], [Tk9_Val], [Union_Id], [Union_Local_Id], [Update_Count], [Updated_By], [Updated_On], [Tk3_Val], [Tk4_Val], [Tk5_Val], [Tk6_Val], [Tk7_Val], [Tk8_Val], [Timecard_Day_Id], [Timecard_Gross_Id], [Timecard_Header_Id], [Tk1_Val], [Tk10_Val], [Tk2_Val], [Schedule_Occupation_Id], [Sick_Time_Hours], [Sort_Order], [Tc_Fringe_Payout_Id], [Tc_Timecard_Day_Hnw_Payout_Id], [Temp_Id], [Proj_Gl], [Project_Employee_Id], [Project_Location_Id], [Rev_Mask], [Rev_Mask_Corp], [Scale], [Job_Gl], [Location_Id], [Occupation_Id], [Pay_Rate], [Pay_Type_Code], [Pay_Type_Id], [Is_Override_Sick_Time_Hours], [Is_Pensionable], [Is_Supplemental_Pay], [Is_Taxable], [Is_Usage], [Is_Vacationable], [Is_Holidayable], [Is_Misc], [Is_Multiple], [Is_On_Prod], [Is_Other_Pay], [Is_Override_Pay_Amount], [Is_Compable], [Is_Deleted], [Is_Expense], [Is_Feesable], [Is_From_Calc], [Is_Hide_Rate], [Hourly_Ot_Rate], [Hourly_Pay_Rate], [Hourly_Scale_Rate], [Is_Actual_Work], [Is_Billable], [Is_Commissionable], [G_Is_Force], [G_Mp1units], [G_Mp2units], [G_Mult], [G_Pension_Hours], [Geocode], [Exp_Mask], [Exp_Mask_Corp], [Expense_Location], [G_Calc_Pay_Rate], [G_Gross], [G_Hours]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Pay_Type_Location_Id] ON [CapsPay].[Tc_Timecard_Gross_new] ([Pay_Type], [Location_Id]) INCLUDE ([Actual_Work_Hours], [Benefit_Hourly_Scale_Rate], [Client_Prod_Job_Num_Id], [Contract_Id], [Work_Status], [Work_Zone], [Work_Day_Num], [Work_Dept], [Work_Div], [Work_End_Date], [Work_Start_Date], [Work_State], [Union_Id], [Union_Local_Id], [Update_Count], [Updated_By], [Updated_On], [Voucher_Number], [Tk4_Val], [Tk5_Val], [Tk6_Val], [Tk7_Val], [Tk8_Val], [Tk9_Val], [Timecard_Gross_Id], [Timecard_Header_Id], [Tk1_Val], [Tk10_Val], [Tk2_Val], [Tk3_Val], [Sick_Time_Hours], [Sort_Order], [Tc_Fringe_Payout_Id], [Tc_Timecard_Day_Hnw_Payout_Id], [Temp_Id], [Timecard_Day_Id], [Project_Employee_Id], [Project_Location_Id], [Rev_Mask], [Rev_Mask_Corp], [Scale], [Schedule_Occupation_Id], [Job_Gl], [Occupation_Id], [Pay_Rate], [Pay_Type_Code], [Pay_Type_Id], [Proj_Gl], [Is_Override_Sick_Time_Hours], [Is_Pensionable], [Is_Supplemental_Pay], [Is_Taxable], [Is_Usage], [Is_Vacationable], [Is_Holidayable], [Is_Misc], [Is_Multiple], [Is_On_Prod], [Is_Other_Pay], [Is_Override_Pay_Amount], [Is_Compable], [Is_Deleted], [Is_Expense], [Is_Feesable], [Is_From_Calc], [Is_Hide_Rate], [Hourly_Ot_Rate], [Hourly_Pay_Rate], [Hourly_Scale_Rate], [Is_Actual_Work], [Is_Billable], [Is_Commissionable], [G_Is_Force], [G_Mp1units], [G_Mp2units], [G_Mult], [G_Pension_Hours], [Geocode], [Exp_Mask], [Exp_Mask_Corp], [Expense_Location], [G_Calc_Pay_Rate], [G_Gross], [G_Hours]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Pay_Type_Id] ON [CapsPay].[Tc_Timecard_Gross_new] ([Pay_Type_Id]) INCLUDE ([Timecard_Header_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Schedule_Occupation_Id_Is_Deleted] ON [CapsPay].[Tc_Timecard_Gross_new] ([Schedule_Occupation_Id], [Is_Deleted]) INCLUDE ([Timecard_Header_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Timecard_Day_Id_Is_Deleted] ON [CapsPay].[Tc_Timecard_Gross_new] ([Timecard_Day_Id], [Is_Deleted]) INCLUDE ([Actual_Work_Hours], [Benefit_Hourly_Scale_Rate], [Client_Prod_Job_Num_Id], [Work_End_Date], [Work_Start_Date], [Work_State], [Tk8_Val], [Tk9_Val], [Union_Local_Id], [Voucher_Number], [Work_Dept], [Work_Div], [Tk2_Val], [Tk3_Val], [Tk4_Val], [Tk5_Val], [Tk6_Val], [Tk7_Val], [Sort_Order], [Tc_Timecard_Day_Hnw_Payout_Id], [Timecard_Gross_Id], [Timecard_Header_Id], [Tk1_Val], [Tk10_Val], [Project_Location_Id], [Rev_Mask], [Rev_Mask_Corp], [Scale], [Schedule_Occupation_Id], [Sick_Time_Hours], [Pay_Rate], [Pay_Type], [Pay_Type_Code], [Pay_Type_Id], [Proj_Gl], [Project_Employee_Id], [Is_Supplemental_Pay], [Is_Taxable], [Is_Usage], [Is_Vacationable], [Job_Gl], [Occupation_Id], [Is_Misc], [Is_Multiple], [Is_Other_Pay], [Is_Override_Pay_Amount], [Is_Override_Sick_Time_Hours], [Is_Pensionable], [Is_Commissionable], [Is_Compable], [Is_Expense], [Is_Feesable], [Is_Hide_Rate], [Is_Holidayable], [G_Mult], [G_Pension_Hours], [Geocode], [Hourly_Ot_Rate], [Hourly_Pay_Rate], [Hourly_Scale_Rate], [Contract_Id], [Exp_Mask], [Exp_Mask_Corp], [G_Calc_Pay_Rate], [G_Gross], [G_Hours], [Updated_On], [Updated_By], [Expense_Location], [Union_Id],[G_Mp1units],[G_Mp2units]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [Ix_tc_timecard_gross_timecard_header_id] ON [CapsPay].[Tc_Timecard_Gross_new] ([Timecard_Header_Id]) INCLUDE ([Exp_Mask], [Exp_Mask_Corp], [Is_Commissionable], [Is_Compable], [Timecard_Gross_Id], [Updated_By], [Updated_On], [Is_Vacationable], [Pay_Type], [Pay_Type_Code], [Pay_Type_Id], [Rev_Mask], [Rev_Mask_Corp], [Is_Multiple], [Is_Other_Pay], [Is_Pensionable], [Is_Supplemental_Pay], [Is_Taxable], [Is_Usage], [Is_Deleted], [Is_Expense], [Is_Feesable], [Is_From_Calc], [Is_Holidayable], [Is_Misc]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [Ix_tc_timecard_gross_timecard_header_id_is_deleted] ON [CapsPay].[Tc_Timecard_Gross_new] ([Timecard_Header_Id], [Is_Deleted]) INCLUDE ([Actual_Work_Hours], [Benefit_Hourly_Scale_Rate], [Client_Prod_Job_Num_Id], [Work_End_Date], [Work_Start_Date], [Work_State], [Work_Status], [Update_Count], [Updated_By], [Updated_On], [Voucher_Number], [Work_Dept], [Work_Div], [Tk6_Val], [Tk7_Val], [Tk8_Val], [Tk9_Val], [Union_Id], [Union_Local_Id], [Tk1_Val], [Tk10_Val], [Tk2_Val], [Tk3_Val], [Tk4_Val], [Tk5_Val], [Schedule_Occupation_Id], [Sick_Time_Hours], [Sort_Order], [Tc_Fringe_Payout_Id], [Timecard_Day_Id], [Timecard_Gross_Id], [Proj_Gl], [Project_Employee_Id], [Project_Location_Id], [Rev_Mask], [Rev_Mask_Corp], [Scale], [Location_Id], [Occupation_Id], [Pay_Rate], [Pay_Type], [Pay_Type_Code], [Pay_Type_Id], [Is_Pensionable], [Is_Supplemental_Pay], [Is_Taxable], [Is_Usage], [Is_Vacationable], [Job_Gl], [Is_Holidayable], [Is_Misc], [Is_Multiple], [Is_Other_Pay], [Is_Override_Pay_Amount], [Is_Override_Sick_Time_Hours], [Hourly_Scale_Rate], [Is_Commissionable], [Is_Compable], [Is_Expense], [Is_Feesable], [Is_Hide_Rate], [G_Hours], [G_Mult], [G_Pension_Hours], [Geocode], [Hourly_Ot_Rate], [Hourly_Pay_Rate], [Contract_Id], [Exp_Mask], [Exp_Mask_Corp], [Expense_Location], [G_Calc_Pay_Rate], [G_Gross]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Timecard_Header_Id_Is_Taxable_Is_Deleted] ON [CapsPay].[Tc_Timecard_Gross_new] ([Timecard_Header_Id], [Is_Taxable], [Is_Deleted]) INCLUDE ([Location_Id], [Project_Employee_Id], [Project_Location_Id], [Schedule_Occupation_Id], [Work_End_Date], [Work_Start_Date], [Actual_Work_Hours], [G_Gross], [G_Hours], [Geocode], [Is_Supplemental_Pay], [is_worked_hours]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Gross_Tc_Fringe_Payout_Id ON [CapsPay].[Tc_Timecard_Gross_new] ([Tc_Fringe_Payout_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX ix_Tc_Timecard_Gross_Is_Deleted_Project_Employee_Id ON [CapsPay].[Tc_Timecard_Gross_new] ( Is_Deleted ASC  , Project_Employee_Id ASC ) INCLUDE ( Occupation_Id , Timecard_Header_Id)  ON [PRIMARY ] 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Gross_Tc_Timecard_Day_Hnw_Payout_Id ON [CapsPay].[Tc_Timecard_Gross_new] ([Tc_Timecard_Day_Hnw_Payout_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX ix_Tc_Timecard_Gross_Timecard_Header_Id_Timecard_Day_Id_Is_Deleted ON [CapsPay].[Tc_Timecard_Gross_new] ( Timecard_Header_Id ASC  , Timecard_Day_Id ASC  , Is_Deleted ASC )   ON [PRIMARY ] 
GO


ALTER TABLE CapsPay.Tc_Timecard_Gross_new ADD CONSTRAINT PK_Tc_Timecard_Gross_new PRIMARY KEY NONCLUSTERED (Timecard_Gross_Id,Created_On) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, SORT_IN_TEMPDB=ON) ON [PRIMARY]
GO


--Part3-------------------
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_new] ADD  CONSTRAINT [DF_Tc_Timecard_Gross_new_Updated_On]  DEFAULT (((1990)-(1))-(1)) FOR [Updated_On]
GO

ALTER TABLE [CapsPay].[Tc_Timecard_Gross_new] ADD  CONSTRAINT [DF_Tc_Timecard_Gross_new_Hourly_Scale_Rate]  DEFAULT ((0)) FOR [Hourly_Scale_Rate]
GO

ALTER TABLE [CapsPay].[Tc_Timecard_Gross_new] ADD  CONSTRAINT [DF_Tc_Timecard_Gross_new_Benef_Benefit_Hourly_Scale_Rate]  DEFAULT ((0)) FOR [Benefit_Hourly_Scale_Rate]
GO

ALTER TABLE [CapsPay].[Tc_Timecard_Gross_new] ADD  CONSTRAINT [DF_Tc_Timecard_Gross_new_Is_Hide_Rate]  DEFAULT ((0)) FOR [Is_Hide_Rate]
GO

ALTER TABLE [CapsPay].[Tc_Timecard_Gross_new] ADD  CONSTRAINT [DF_Tc_Timecard_Gross_new_Is_Override_Sick_Time_Hours]  DEFAULT ((0)) FOR [Is_Override_Sick_Time_Hours]
GO

ALTER TABLE [CapsPay].[Tc_Timecard_Gross_new] ADD  CONSTRAINT [DF_Tc_Timecard_Gross_new_Sick_Time_Hours]  DEFAULT ((0)) FOR [Sick_Time_Hours]
GO

ALTER TABLE [CapsPay].[Tc_Timecard_Gross_new] ADD  CONSTRAINT [DF_Tc_Timecard_Gross_new_Actual_Work_Hours]  DEFAULT ((0)) FOR [Actual_Work_Hours]
GO

ALTER TABLE [CapsPay].[Tc_Timecard_Gross_new] ADD  CONSTRAINT [DF_Tc_Timecard_Gross_new_Sort_Order]  DEFAULT ((0)) FOR [Sort_Order]
GO

ALTER TABLE [CapsPay].[Tc_Timecard_Gross_new] ADD  CONSTRAINT [DF_Tc_Timecard_Gross_new_Is_Multiple]  DEFAULT ((0)) FOR [Is_Multiple]
GO

ALTER TABLE [CapsPay].[Tc_Timecard_Gross_new] ADD  CONSTRAINT [DF_Tc_Timecard_Gross_new_Is_Usage]  DEFAULT ((0)) FOR [Is_Usage]
GO

ALTER TABLE [CapsPay].[Tc_Timecard_Gross_new] ADD  CONSTRAINT [DF_Tc_Timecard_Gross_new_Is_Split]  DEFAULT ((0)) FOR [Is_Split]
GO

ALTER TABLE [CapsPay].[Tc_Timecard_Gross_new] ADD  CONSTRAINT [DF_Tc_Timecard_Gross_new_Is_Pay_Type_Sick_Time_Accrual]  DEFAULT ((0)) FOR [Is_Pay_Type_Sick_Time_Accrual]
GO

ALTER TABLE [CapsPay].[Tc_Timecard_Gross_new] ADD  CONSTRAINT [DF_Tc_Timecard_Gross_new_is_worked_hours]  DEFAULT ((0)) FOR [is_worked_hours]
GO

ALTER TABLE [CapsPay].[Tc_Timecard_Gross_new] ADD  CONSTRAINT [DF_Tc_Timecard_Gross_new_Is_Cfwt_Exempt]  DEFAULT (NULL) FOR [Is_Cfwt_Exempt]
GO

ALTER TABLE [CapsPay].[Tc_Timecard_Gross_new]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Timecard_Gross_new_Contract_Id_Hg_Contract] FOREIGN KEY([Contract_Id])
REFERENCES [CapsPay].[Hg_Contract] ([Contract_Id])
GO

ALTER TABLE [CapsPay].[Tc_Timecard_Gross_new] CHECK CONSTRAINT [FK_Tc_Timecard_Gross_new_Contract_Id_Hg_Contract]
GO

ALTER TABLE [CapsPay].[Tc_Timecard_Gross_new]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Timecard_Gross_new_Location_Id_Su_Location] FOREIGN KEY([Location_Id])
REFERENCES [CapsPay].[Su_Location] ([Location_Id])
GO

ALTER TABLE [CapsPay].[Tc_Timecard_Gross_new] CHECK CONSTRAINT [FK_Tc_Timecard_Gross_new_Location_Id_Su_Location]
GO

ALTER TABLE [CapsPay].[Tc_Timecard_Gross_new]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Timecard_Gross_new_Occupation_Id_Em_Occupation] FOREIGN KEY([Occupation_Id])
REFERENCES [CapsPay].[Em_Occupation] ([Occupation_Id])
GO

ALTER TABLE [CapsPay].[Tc_Timecard_Gross_new] CHECK CONSTRAINT [FK_Tc_Timecard_Gross_new_Occupation_Id_Em_Occupation]
GO

ALTER TABLE [CapsPay].[Tc_Timecard_Gross_new]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Timecard_Gross_new_Pay_Type_Id_Pr_Pay_Type] FOREIGN KEY([Pay_Type_Id])
REFERENCES [CapsPay].[Pr_Pay_Type] ([Pay_Type_Id])
GO

ALTER TABLE [CapsPay].[Tc_Timecard_Gross_new] CHECK CONSTRAINT [FK_Tc_Timecard_Gross_new_Pay_Type_Id_Pr_Pay_Type]
GO

ALTER TABLE [CapsPay].[Tc_Timecard_Gross_new]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Timecard_Gross_new_Project_Employee_Id_Em_Project_Employee] FOREIGN KEY([Project_Employee_Id])
REFERENCES [CapsPay].[Em_Project_Employee] ([Project_Employee_Id])
GO

ALTER TABLE [CapsPay].[Tc_Timecard_Gross_new] CHECK CONSTRAINT [FK_Tc_Timecard_Gross_new_Project_Employee_Id_Em_Project_Employee]
GO

ALTER TABLE [CapsPay].[Tc_Timecard_Gross_new]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Timecard_Gross_new_Project_Location_Id_Cl_Project_Location] FOREIGN KEY([Project_Location_Id])
REFERENCES [CapsPay].[Cl_Project_Location] ([Project_Location_Id])
GO

ALTER TABLE [CapsPay].[Tc_Timecard_Gross_new] CHECK CONSTRAINT [FK_Tc_Timecard_Gross_new_Project_Location_Id_Cl_Project_Location]
GO

ALTER TABLE [CapsPay].[Tc_Timecard_Gross_new]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Timecard_Gross_new_Schedule_Occupation_Id_Hg_Schedule_Occupation] FOREIGN KEY([Schedule_Occupation_Id])
REFERENCES [CapsPay].[Hg_Schedule_Occupation] ([Schedule_Occupation_Id])
GO

ALTER TABLE [CapsPay].[Tc_Timecard_Gross_new] CHECK CONSTRAINT [FK_Tc_Timecard_Gross_new_Schedule_Occupation_Id_Hg_Schedule_Occupation]
GO

--ALTER TABLE [CapsPay].[Tc_Timecard_Gross_new]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Timecard_Gross_new_Tc_Timecard_Day_Hnw_Payout_Id] FOREIGN KEY([Tc_Timecard_Day_Hnw_Payout_Id])
--REFERENCES [CapsPay].[Tc_Timecard_Day] ([Tc_Timecard_Day_Hnw_Payout_Id])
--GO

--ALTER TABLE [CapsPay].[Tc_Timecard_Gross_new] CHECK CONSTRAINT [FK_Tc_Timecard_Gross_new_Tc_Timecard_Day_Hnw_Payout_Id]
--GO

ALTER TABLE [CapsPay].[Tc_Timecard_Gross_new]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Timecard_Gross_new_Timecard_Day_Id_Tc_Timecard_Day] FOREIGN KEY([Timecard_Day_Id])
REFERENCES [CapsPay].[Tc_Timecard_Day] ([Timecard_Day_Id])
GO

ALTER TABLE [CapsPay].[Tc_Timecard_Gross_new] CHECK CONSTRAINT [FK_Tc_Timecard_Gross_new_Timecard_Day_Id_Tc_Timecard_Day]
GO

ALTER TABLE [CapsPay].[Tc_Timecard_Gross_new]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Timecard_Gross_new_Timecard_Header_Id_Tc_Timecard_Header] FOREIGN KEY([Timecard_Header_Id])
REFERENCES [CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Id])
GO

ALTER TABLE [CapsPay].[Tc_Timecard_Gross_new] CHECK CONSTRAINT [FK_Tc_Timecard_Gross_new_Timecard_Header_Id_Tc_Timecard_Header]
GO

ALTER TABLE [CapsPay].[Tc_Timecard_Gross_new]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Timecard_Gross_new_Union_Local_Id_Ax_Union_Local] FOREIGN KEY([Union_Local_Id])
REFERENCES [CapsPay].[Ax_Union_Local] ([Union_Local_Id])
GO

ALTER TABLE [CapsPay].[Tc_Timecard_Gross_new] CHECK CONSTRAINT [FK_Tc_Timecard_Gross_new_Union_Local_Id_Ax_Union_Local]
GO

/*

--/*check the table count before switching to the new table*/


----Part4-------------------
----/*
--------------table rename------------------------------------------
sp_rename 'Capspay.Tc_Timecard_Gross','Tc_Timecard_Gross_oldpt';
GO
sp_rename 'Capspay.Tc_Timecard_Gross_new','Tc_Timecard_Gross';
GO

----Part5-------------------
------------------------primary key rename-------------
sp_rename 'capspay.Tc_Timecard_Gross_oldpt.PK_Tc_Timecard_Gross','PK_Tc_Timecard_Gross_oldpt'
GO

------------foreign keys rename------------
sp_rename 'capspay.FK_Tc_Timecard_Gross_Contract_Id_Hg_Contract','FK_Tc_Timecard_Gross_Contract_Id_Hg_Contract_Oldpt';
GO
sp_rename 'capspay.FK_Tc_Timecard_Gross_Location_Id_Su_Location','FK_Tc_Timecard_Gross_Location_Id_Su_Location_Oldpt';
GO
sp_rename 'capspay.FK_Tc_Timecard_Gross_Occupation_Id_Em_Occupation','FK_Tc_Timecard_Gross_Occupation_Id_Em_Occupation_Oldpt';
GO
sp_rename 'capspay.FK_Tc_Timecard_Gross_Pay_Type_Id_Pr_Pay_Type','FK_Tc_Timecard_Gross_Pay_Type_Id_Pr_Pay_Type_Oldpt';
GO
sp_rename 'capspay.FK_Tc_Timecard_Gross_Project_Employee_Id_Em_Project_Employee','FK_Tc_Timecard_Gross_Project_Employee_Id_Em_Project_Employee_Oldpt';
GO
sp_rename 'capspay.FK_Tc_Timecard_Gross_Project_Location_Id_Cl_Project_Location','FK_Tc_Timecard_Gross_Project_Location_Id_Cl_Project_Location_Oldpt';
GO
sp_rename 'capspay.FK_Tc_Timecard_Gross_Schedule_Occupation_Id_Hg_Schedule_Occupation','FK_Tc_Timecard_Gross_Schedule_Occupation_Id_Hg_Schedule_Occupation_Oldpt';
GO
--sp_rename 'capspay.FK_Tc_Timecard_Gross_Tc_Timecard_Day_Hnw_Payout_Id_Tc_Timecard_Day','FK_Tc_Timecard_Gross_Tc_Timecard_Day_Hnw_Payout_Id_Tc_Timecard_Day_Oldpt';
--GO
sp_rename 'capspay.FK_Tc_Timecard_Gross_Timecard_Day_Id_Tc_Timecard_Day','FK_Tc_Timecard_Gross_Timecard_Day_Id_Tc_Timecard_Day_Oldpt';
GO
sp_rename 'capspay.FK_Tc_Timecard_Gross_Timecard_Header_Id_Tc_Timecard_Header','FK_Tc_Timecard_Gross_Timecard_Header_Id_Tc_Timecard_Header_Oldpt';
GO
sp_rename 'capspay.FK_Tc_Timecard_Gross_Union_Local_Id_Ax_Union_Local','FK_Tc_Timecard_Gross_Union_Local_Id_Ax_Union_Local_Oldpt';
GO

----------------default constraints----------------

-----not required rename for old gross table default constraints



----Part5-------------------
------------------------primary key rename-------------
sp_rename 'capspay.tc_timecard_gross.PK_Tc_Timecard_Gross_new','PK_Tc_Timecard_Gross'
GO

------------foreign keys rename------------
sp_rename 'capspay.FK_Tc_Timecard_Gross_new_Contract_Id_Hg_Contract','FK_Tc_Timecard_Gross_Contract_Id_Hg_Contract';
GO
sp_rename 'capspay.FK_Tc_Timecard_Gross_new_Location_Id_Su_Location','FK_Tc_Timecard_Gross_Location_Id_Su_Location';
GO
sp_rename 'capspay.FK_Tc_Timecard_Gross_new_Occupation_Id_Em_Occupation','FK_Tc_Timecard_Gross_Occupation_Id_Em_Occupation';
GO
sp_rename 'capspay.FK_Tc_Timecard_Gross_new_Pay_Type_Id_Pr_Pay_Type','FK_Tc_Timecard_Gross_Pay_Type_Id_Pr_Pay_Type';
GO
sp_rename 'capspay.FK_Tc_Timecard_Gross_new_Project_Employee_Id_Em_Project_Employee','FK_Tc_Timecard_Gross_Project_Employee_Id_Em_Project_Employee';
GO
sp_rename 'capspay.FK_Tc_Timecard_Gross_new_Project_Location_Id_Cl_Project_Location','FK_Tc_Timecard_Gross_Project_Location_Id_Cl_Project_Location';
GO
sp_rename 'capspay.FK_Tc_Timecard_Gross_new_Schedule_Occupation_Id_Hg_Schedule_Occupation','FK_Tc_Timecard_Gross_Schedule_Occupation_Id_Hg_Schedule_Occupation';
GO
sp_rename 'capspay.FK_Tc_Timecard_Gross_new_Timecard_Day_Id_Tc_Timecard_Day','FK_Tc_Timecard_Gross_Timecard_Day_Id_Tc_Timecard_Day';
GO
sp_rename 'capspay.FK_Tc_Timecard_Gross_new_Timecard_Header_Id_Tc_Timecard_Header','FK_Tc_Timecard_Gross_Timecard_Header_Id_Tc_Timecard_Header';
GO
sp_rename 'capspay.FK_Tc_Timecard_Gross_new_Union_Local_Id_Ax_Union_Local','FK_Tc_Timecard_Gross_Union_Local_Id_Ax_Union_Local';
GO

----------------default constraints----------------
sp_rename 'capspay.DF_Tc_Timecard_Gross_new_Created_On','DF_Tc_Timecard_Gross_Created_On'
GO
sp_rename 'capspay.DF_Tc_Timecard_Gross_new_Updated_On','DF_Tc_Timecard_Gross_Updated_On'
GO
sp_rename 'capspay.DF_Tc_Timecard_Gross_new_Hourly_Scale_Rate','DF_Tc_Timecard_Gross_Hourly_Scale_Rate'
GO
sp_rename 'capspay.DF_Tc_Timecard_Gross_new_Benef_Benefit_Hourly_Scale_Rate','DF_Tc_Timecard_Gross_Benef_Benefit_Hourly_Scale_Rate'
GO
sp_rename 'capspay.DF_Tc_Timecard_Gross_new_Is_Hide_Rate','DF_Tc_Timecard_Gross_Is_Hide_Rate'
GO
sp_rename 'capspay.DF_Tc_Timecard_Gross_new_Is_Override_Sick_Time_Hours','DF_Tc_Timecard_Gross_Is_Override_Sick_Time_Hours'
GO
sp_rename 'capspay.DF_Tc_Timecard_Gross_new_Sick_Time_Hours','DF_Tc_Timecard_Gross_Sick_Time_Hours'
GO
sp_rename 'capspay.DF_Tc_Timecard_Gross_new_Actual_Work_Hours','DF_Tc_Timecard_Gross_Actual_Work_Hours'
GO
sp_rename 'capspay.DF_Tc_Timecard_Gross_new_Sort_Order','DF_Tc_Timecard_Gross_Sort_Order'
GO
sp_rename 'capspay.DF_Tc_Timecard_Gross_new_Is_Multiple','DF_Tc_Timecard_Gross_Is_Multiple'
GO
sp_rename 'capspay.DF_Tc_Timecard_Gross_new_Is_Usage','DF_Tc_Timecard_Gross_Is_Usage'
GO
sp_rename 'capspay.DF_Tc_Timecard_Gross_new_Is_Split','DF_Tc_Timecard_Gross_Is_Split'
GO
sp_rename 'capspay.DF_Tc_Timecard_Gross_new_Is_Pay_Type_Sick_Time_Accrual','DF_Tc_Timecard_Gross_Is_Pay_Type_Sick_Time_Accrual'
GO
sp_rename 'capspay.DF_Tc_Timecard_Gross_new_is_worked_hours','DF_Tc_Timecard_Gross_is_worked_hours'
GO
sp_rename 'capspay.DF_Tc_Timecard_Gross_new_Is_Cfwt_Exempt','DF_Tc_Timecard_Gross_Is_Cfwt_Exempt'
GO
--*/