CREATE TABLE [CapsPay].[Hg_Schedule]
(
[Schedule_Id] [int] NOT NULL IDENTITY(12715, 1) NOT FOR REPLICATION,
[Union_Contract_Id] [int] NULL,
[Schedule_Code] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Schedule_Name] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Min_Call_Hrs] [decimal] (9, 2) NULL,
[Guarantee_Hrs] [decimal] (9, 2) NULL,
[Guarantee_Days] [int] NULL,
[Distant_Guarantee_Hrs] [decimal] (9, 2) NULL CONSTRAINT [DF_Hg_Schedule_Distant_Guarantee_Hrs] DEFAULT ((0.00)),
[Distant_Guarantee_Days] [int] NULL CONSTRAINT [DF_Hg_Schedule_Distant_Guarantee_Days] DEFAULT ((0)),
[Is_Exempt_Ind] [bit] NULL,
[Is_On_Call_Ind] [bit] NULL,
[Is_Weekly_Ot] [bit] NULL CONSTRAINT [DF_Hg_Schedule_Is_Weekly_Ot] DEFAULT ((0)),
[Is_Pay_Prod_Fee] [bit] NULL CONSTRAINT [DF_Hg_Schedule_Is_Pay_Prod_Fee] DEFAULT ((0)),
[Is_Pay_Short_Week_Studio] [bit] NULL CONSTRAINT [DF_Hg_Schedule_Is_Pay_Short_Week_Studio] DEFAULT ((0)),
[Is_On_Call_Pay_Same_As_Non_Exempt] [bit] NULL CONSTRAINT [DF_Hg_Schedule_Is_On_Call_Pay_Same_As_Non_Exempt] DEFAULT ((0)),
[Is_On_Call_Pay_Gold_Ot_Only] [bit] NULL CONSTRAINT [DF_Hg_Schedule_Is_On_Call_Pay_Gold_Ot_Only] DEFAULT ((0)),
[Is_On_Call_Pay_Mp] [bit] NULL CONSTRAINT [DF_Hg_Schedule_Is_On_Call_Pay_Mp] DEFAULT ((0)),
[Is_On_Call_Pay_Np] [bit] NULL CONSTRAINT [DF_Hg_Schedule_On_Call_Pay_Np] DEFAULT ((0)),
[Is_On_Call_Pay_Rv] [bit] NULL CONSTRAINT [DF_Hg_Schedule_Is_On_Call_Pay_Rv] DEFAULT ((0)),
[Is_On_Call_Pay_Ld] [bit] NULL CONSTRAINT [DF_Hg_Schedule_Is_On_Call_Pay_Ld] DEFAULT ((0)),
[Is_Waive_2_Of_150] [bit] NULL,
[Ot_Hourly_Cap] [decimal] (20, 6) NULL,
[Max_Mult_When_Ot_Cap_Reached] [decimal] (4, 2) NULL CONSTRAINT [DF_Hg_Schedule_Max_Mult_When_Ot_Cap_Reached] DEFAULT ((0.00)),
[Prem_Cap_Day_6] [decimal] (9, 2) NULL,
[Prem_Cap_Day_7] [decimal] (9, 2) NULL,
[Weekly_Cap] [decimal] (9, 2) NULL,
[Max_Basic_Hourly_Rate] [decimal] (16, 6) NULL,
[Sum_To_Total] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Gold_Time_Paid_Gap_Interval] [decimal] (9, 2) NULL,
[Gold_Time_Unpaid_Gap_Interval] [decimal] (9, 2) NULL,
[Is_Scale_Ot_Ind] [bit] NULL CONSTRAINT [DF_Hg_Schedule_Is_Scale_Ot_Ind] DEFAULT ((0)),
[Is_Hide_Guarantee_Hrs] [bit] NULL CONSTRAINT [DF_Hg_Schedule_Is_Hide_Guarantee_Hrs] DEFAULT ((0)),
[Is_Pay_At_Scale_Rate] [bit] NULL,
[Is_Venue_High_Time] [bit] NULL,
[Is_Venue_Rigging_Time] [bit] NULL,
[Is_Venue_Const_Time] [bit] NULL,
[Is_Venue_Loading_Time] [bit] NULL,
[Is_Venue_Maint_Costcode_Time] [bit] NULL,
[Venue_Maint_Costcode_Value] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_2X_After_8Hrs_1_Pnt_5X] [bit] NULL,
[Is_Pay_2Nd_Meal] [bit] NULL,
[Is_Pay_Wkly_Unworked_Hrs_At_1X] [bit] NULL,
[Is_Auto_Apply_Wrap_Grace] [bit] NULL,
[Is_Suppress_Daily_Guar_For_Wkly] [bit] NULL,
[Is_Display_Mp_Msg] [bit] NULL,
[Is_Suppress_Mp_Waived_Msg] [bit] NULL,
[Is_Stay_On_Day7_Until_Break] [bit] NULL,
[Is_One_Idle_Breaks_Wk] [bit] NULL,
[Is_Venue_Job_Title_Day_Split] [bit] NULL,
[Is_Disallow_Pay_Hourly] [bit] NULL CONSTRAINT [DF_Hg_Schedule_Is_Disallow_Pay_Hourly] DEFAULT ((0)),
[Is_Disallow_Pay_Daily] [bit] NULL CONSTRAINT [DF_Hg_Schedule_Is_Disallow_Pay_Daily] DEFAULT ((0)),
[Is_Disallow_Pay_Weekly] [bit] NULL CONSTRAINT [DF_Hg_Schedule_Is_Disallow_Pay_Weekly] DEFAULT ((0)),
[Is_Disallow_Hourly_Guarantee] [bit] NULL CONSTRAINT [DF_Hg_Schedule_Is_Disallow_Hourly_Guarantee] DEFAULT ((0)),
[Is_Hide_Drive_Time] [bit] NULL CONSTRAINT [DF_Hg_Schedule_Is_Hide_Drive_Time] DEFAULT ((0)),
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Timecard_Type_Id] [tinyint] NULL,
[is_show_daily_rate] [bit] NOT NULL CONSTRAINT [DF__Hg_Schedu__is_sh__360BDAD7] DEFAULT ((0)),
[Is_Hide_Unpaid_Travel] [bit] NOT NULL CONSTRAINT [DF__Hg_Schedu__Is_Hi__7D8855E9] DEFAULT ((0))
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Hg_Schedule] PRIMARY KEY CLUSTERED
(
	[Schedule_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
GO
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Hg_Schedule] )
--)
--GO
CREATE NONCLUSTERED INDEX [IX_Hg_Schedule_Is_Deleted] ON [CapsPay].[Hg_Schedule] ([Is_Deleted]) INCLUDE ([Union_Contract_Id], [Schedule_Id], [Schedule_Code], [Timecard_Type_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Schedule_Schedule_Code] ON [CapsPay].[Hg_Schedule] ([Schedule_Code]) INCLUDE ([Schedule_Id], [Union_Contract_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Schedule_Timecard_Type_Id] ON [CapsPay].[Hg_Schedule] ([Timecard_Type_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Schedule_Union_Contract_Id_Is_Deleted] ON [CapsPay].[Hg_Schedule] ([Union_Contract_Id], [Is_Deleted]) INCLUDE ([Max_Basic_Hourly_Rate]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_Schedule] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Schedule_Timecard_Type_Id_Tc_Timecard_Type] FOREIGN KEY ([Timecard_Type_Id]) REFERENCES [CapsPay].[Tc_Timecard_Type] ([Timecard_Type_Id])
GO
ALTER TABLE [CapsPay].[Hg_Schedule] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Schedule_Union_Contract_Id_Hg_Union_Contract] FOREIGN KEY ([Union_Contract_Id]) REFERENCES [CapsPay].[Hg_Union_Contract] ([Union_Contract_Id])
GO
