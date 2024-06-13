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
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Hg_Schedule]
ON [CapsPay].[Hg_Schedule]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Hg_Schedule
    (
        Schedule_Id,
        Union_Contract_Id,
        Schedule_Code,
        Schedule_Name,
        Description,
        Min_Call_Hrs,
        Guarantee_Hrs,
        Guarantee_Days,
        Distant_Guarantee_Hrs,
        Distant_Guarantee_Days,
        Is_Exempt_Ind,
        Is_On_Call_Ind,
        Is_Weekly_Ot,
        Is_Pay_Prod_Fee,
        Is_Pay_Short_Week_Studio,
        Is_On_Call_Pay_Same_As_Non_Exempt,
        Is_On_Call_Pay_Gold_Ot_Only,
        Is_On_Call_Pay_Mp,
        Is_On_Call_Pay_Np,
        Is_On_Call_Pay_Rv,
        Is_On_Call_Pay_Ld,
        Is_Waive_2_Of_150,
        Ot_Hourly_Cap,
        Max_Mult_When_Ot_Cap_Reached,
        Prem_Cap_Day_6,
        Prem_Cap_Day_7,
        Weekly_Cap,
        Max_Basic_Hourly_Rate,
        Sum_To_Total,
        Gold_Time_Paid_Gap_Interval,
        Gold_Time_Unpaid_Gap_Interval,
        Is_Scale_Ot_Ind,
        Is_Hide_Guarantee_Hrs,
        Is_Pay_At_Scale_Rate,
        Is_Venue_High_Time,
        Is_Venue_Rigging_Time,
        Is_Venue_Const_Time,
        Is_Venue_Loading_Time,
        Is_Venue_Maint_Costcode_Time,
        Venue_Maint_Costcode_Value,
        Is_2X_After_8Hrs_1_Pnt_5X,
        Is_Pay_2Nd_Meal,
        Is_Pay_Wkly_Unworked_Hrs_At_1X,
        Is_Auto_Apply_Wrap_Grace,
        Is_Suppress_Daily_Guar_For_Wkly,
        Is_Display_Mp_Msg,
        Is_Suppress_Mp_Waived_Msg,
        Is_Stay_On_Day7_Until_Break,
        Is_One_Idle_Breaks_Wk,
        Is_Venue_Job_Title_Day_Split,
        Is_Disallow_Pay_Hourly,
        Is_Disallow_Pay_Daily,
        Is_Disallow_Pay_Weekly,
        Is_Disallow_Hourly_Guarantee,
        Is_Hide_Drive_Time,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By,
        Timecard_Type_Id,
        is_show_daily_rate,
        Is_Hide_Unpaid_Travel
    )
    SELECT dd.Schedule_Id,
           dd.Union_Contract_Id,
           dd.Schedule_Code,
           dd.Schedule_Name,
           dd.Description,
           dd.Min_Call_Hrs,
           dd.Guarantee_Hrs,
           dd.Guarantee_Days,
           dd.Distant_Guarantee_Hrs,
           dd.Distant_Guarantee_Days,
           dd.Is_Exempt_Ind,
           dd.Is_On_Call_Ind,
           dd.Is_Weekly_Ot,
           dd.Is_Pay_Prod_Fee,
           dd.Is_Pay_Short_Week_Studio,
           dd.Is_On_Call_Pay_Same_As_Non_Exempt,
           dd.Is_On_Call_Pay_Gold_Ot_Only,
           dd.Is_On_Call_Pay_Mp,
           dd.Is_On_Call_Pay_Np,
           dd.Is_On_Call_Pay_Rv,
           dd.Is_On_Call_Pay_Ld,
           dd.Is_Waive_2_Of_150,
           dd.Ot_Hourly_Cap,
           dd.Max_Mult_When_Ot_Cap_Reached,
           dd.Prem_Cap_Day_6,
           dd.Prem_Cap_Day_7,
           dd.Weekly_Cap,
           dd.Max_Basic_Hourly_Rate,
           dd.Sum_To_Total,
           dd.Gold_Time_Paid_Gap_Interval,
           dd.Gold_Time_Unpaid_Gap_Interval,
           dd.Is_Scale_Ot_Ind,
           dd.Is_Hide_Guarantee_Hrs,
           dd.Is_Pay_At_Scale_Rate,
           dd.Is_Venue_High_Time,
           dd.Is_Venue_Rigging_Time,
           dd.Is_Venue_Const_Time,
           dd.Is_Venue_Loading_Time,
           dd.Is_Venue_Maint_Costcode_Time,
           dd.Venue_Maint_Costcode_Value,
           dd.Is_2X_After_8Hrs_1_Pnt_5X,
           dd.Is_Pay_2Nd_Meal,
           dd.Is_Pay_Wkly_Unworked_Hrs_At_1X,
           dd.Is_Auto_Apply_Wrap_Grace,
           dd.Is_Suppress_Daily_Guar_For_Wkly,
           dd.Is_Display_Mp_Msg,
           dd.Is_Suppress_Mp_Waived_Msg,
           dd.Is_Stay_On_Day7_Until_Break,
           dd.Is_One_Idle_Breaks_Wk,
           dd.Is_Venue_Job_Title_Day_Split,
           dd.Is_Disallow_Pay_Hourly,
           dd.Is_Disallow_Pay_Daily,
           dd.Is_Disallow_Pay_Weekly,
           dd.Is_Disallow_Hourly_Guarantee,
           dd.Is_Hide_Drive_Time,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By,
           dd.Timecard_Type_Id,
           dd.is_show_daily_rate,
           dd.Is_Hide_Unpaid_Travel
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Schedule_Id = dd.Schedule_Id
    WHERE (
              ISNULL(id.Union_Contract_Id, 0) != ISNULL(dd.Union_Contract_Id, 0)
              OR ISNULL(id.Schedule_Code, '') != ISNULL(dd.Schedule_Code, '')
              OR ISNULL(id.Schedule_Name, '') != ISNULL(dd.Schedule_Name, '')
              OR ISNULL(id.Description, '') != ISNULL(dd.Description, '')
              OR ISNULL(id.Min_Call_Hrs, 0) != ISNULL(dd.Min_Call_Hrs, 0)
              OR ISNULL(id.Guarantee_Hrs, 0) != ISNULL(dd.Guarantee_Hrs, 0)
              OR ISNULL(id.Guarantee_Days, 0) != ISNULL(dd.Guarantee_Days, 0)
              OR ISNULL(id.Distant_Guarantee_Hrs, 0) != ISNULL(dd.Distant_Guarantee_Hrs, 0)
              OR ISNULL(id.Distant_Guarantee_Days, 0) != ISNULL(dd.Distant_Guarantee_Days, 0)
              OR ISNULL(id.Is_Exempt_Ind, 0) != ISNULL(dd.Is_Exempt_Ind, 0)
              OR ISNULL(id.Is_On_Call_Ind, 0) != ISNULL(dd.Is_On_Call_Ind, 0)
              OR ISNULL(id.Is_Weekly_Ot, 0) != ISNULL(dd.Is_Weekly_Ot, 0)
              OR ISNULL(id.Is_Pay_Prod_Fee, 0) != ISNULL(dd.Is_Pay_Prod_Fee, 0)
              OR ISNULL(id.Is_Pay_Short_Week_Studio, 0) != ISNULL(dd.Is_Pay_Short_Week_Studio, 0)
              OR ISNULL(id.Is_On_Call_Pay_Same_As_Non_Exempt, 0) != ISNULL(dd.Is_On_Call_Pay_Same_As_Non_Exempt, 0)
              OR ISNULL(id.Is_On_Call_Pay_Gold_Ot_Only, 0) != ISNULL(dd.Is_On_Call_Pay_Gold_Ot_Only, 0)
              OR ISNULL(id.Is_On_Call_Pay_Mp, 0) != ISNULL(dd.Is_On_Call_Pay_Mp, 0)
              OR ISNULL(id.Is_On_Call_Pay_Np, 0) != ISNULL(dd.Is_On_Call_Pay_Np, 0)
              OR ISNULL(id.Is_On_Call_Pay_Rv, 0) != ISNULL(dd.Is_On_Call_Pay_Rv, 0)
              OR ISNULL(id.Is_On_Call_Pay_Ld, 0) != ISNULL(dd.Is_On_Call_Pay_Ld, 0)
              OR ISNULL(id.Is_Waive_2_Of_150, 0) != ISNULL(dd.Is_Waive_2_Of_150, 0)
              OR ISNULL(id.Ot_Hourly_Cap, 0) != ISNULL(dd.Ot_Hourly_Cap, 0)
              OR ISNULL(id.Max_Mult_When_Ot_Cap_Reached, 0) != ISNULL(dd.Max_Mult_When_Ot_Cap_Reached, 0)
              OR ISNULL(id.Prem_Cap_Day_6, 0) != ISNULL(dd.Prem_Cap_Day_6, 0)
              OR ISNULL(id.Prem_Cap_Day_7, 0) != ISNULL(dd.Prem_Cap_Day_7, 0)
              OR ISNULL(id.Weekly_Cap, 0) != ISNULL(dd.Weekly_Cap, 0)
              OR ISNULL(id.Max_Basic_Hourly_Rate, 0) != ISNULL(dd.Max_Basic_Hourly_Rate, 0)
              OR ISNULL(id.Sum_To_Total, '') != ISNULL(dd.Sum_To_Total, '')
              OR ISNULL(id.Gold_Time_Paid_Gap_Interval, 0) != ISNULL(dd.Gold_Time_Paid_Gap_Interval, 0)
              OR ISNULL(id.Gold_Time_Unpaid_Gap_Interval, 0) != ISNULL(dd.Gold_Time_Unpaid_Gap_Interval, 0)
              OR ISNULL(id.Is_Scale_Ot_Ind, 0) != ISNULL(dd.Is_Scale_Ot_Ind, 0)
              OR ISNULL(id.Is_Hide_Guarantee_Hrs, 0) != ISNULL(dd.Is_Hide_Guarantee_Hrs, 0)
              OR ISNULL(id.Is_Pay_At_Scale_Rate, 0) != ISNULL(dd.Is_Pay_At_Scale_Rate, 0)
              OR ISNULL(id.Is_Venue_High_Time, 0) != ISNULL(dd.Is_Venue_High_Time, 0)
              OR ISNULL(id.Is_Venue_Rigging_Time, 0) != ISNULL(dd.Is_Venue_Rigging_Time, 0)
              OR ISNULL(id.Is_Venue_Const_Time, 0) != ISNULL(dd.Is_Venue_Const_Time, 0)
              OR ISNULL(id.Is_Venue_Loading_Time, 0) != ISNULL(dd.Is_Venue_Loading_Time, 0)
              OR ISNULL(id.Is_Venue_Maint_Costcode_Time, 0) != ISNULL(dd.Is_Venue_Maint_Costcode_Time, 0)
              OR ISNULL(id.Venue_Maint_Costcode_Value, '') != ISNULL(dd.Venue_Maint_Costcode_Value, '')
              OR ISNULL(id.Is_2X_After_8Hrs_1_Pnt_5X, 0) != ISNULL(dd.Is_2X_After_8Hrs_1_Pnt_5X, 0)
              OR ISNULL(id.Is_Pay_2Nd_Meal, 0) != ISNULL(dd.Is_Pay_2Nd_Meal, 0)
              OR ISNULL(id.Is_Pay_Wkly_Unworked_Hrs_At_1X, 0) != ISNULL(dd.Is_Pay_Wkly_Unworked_Hrs_At_1X, 0)
              OR ISNULL(id.Is_Auto_Apply_Wrap_Grace, 0) != ISNULL(dd.Is_Auto_Apply_Wrap_Grace, 0)
              OR ISNULL(id.Is_Suppress_Daily_Guar_For_Wkly, 0) != ISNULL(dd.Is_Suppress_Daily_Guar_For_Wkly, 0)
              OR ISNULL(id.Is_Display_Mp_Msg, 0) != ISNULL(dd.Is_Display_Mp_Msg, 0)
              OR ISNULL(id.Is_Suppress_Mp_Waived_Msg, 0) != ISNULL(dd.Is_Suppress_Mp_Waived_Msg, 0)
              OR ISNULL(id.Is_Stay_On_Day7_Until_Break, 0) != ISNULL(dd.Is_Stay_On_Day7_Until_Break, 0)
              OR ISNULL(id.Is_One_Idle_Breaks_Wk, 0) != ISNULL(dd.Is_One_Idle_Breaks_Wk, 0)
              OR ISNULL(id.Is_Venue_Job_Title_Day_Split, 0) != ISNULL(dd.Is_Venue_Job_Title_Day_Split, 0)
              OR ISNULL(id.Is_Disallow_Pay_Hourly, 0) != ISNULL(dd.Is_Disallow_Pay_Hourly, 0)
              OR ISNULL(id.Is_Disallow_Pay_Daily, 0) != ISNULL(dd.Is_Disallow_Pay_Daily, 0)
              OR ISNULL(id.Is_Disallow_Pay_Weekly, 0) != ISNULL(dd.Is_Disallow_Pay_Weekly, 0)
              OR ISNULL(id.Is_Disallow_Hourly_Guarantee, 0) != ISNULL(dd.Is_Disallow_Hourly_Guarantee, 0)
              OR ISNULL(id.Is_Hide_Drive_Time, 0) != ISNULL(dd.Is_Hide_Drive_Time, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Timecard_Type_Id, 0) != ISNULL(dd.Timecard_Type_Id, 0)
              OR ISNULL(id.is_show_daily_rate, 0) != ISNULL(dd.is_show_daily_rate, 0)
              OR ISNULL(id.Is_Hide_Unpaid_Travel, 0) != ISNULL(dd.Is_Hide_Unpaid_Travel, 0)
          );
END;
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
