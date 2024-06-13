CREATE TABLE [CapsPay].[Tc_Timecard_Day]
(
[Timecard_Day_Id] [bigint] NOT NULL IDENTITY(5960656, 1) NOT FOR REPLICATION,
[Timecard_Header_Id] [bigint] NULL,
[G_Grid_Index] [int] NULL,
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
[Location_Id] [smallint] NULL,
[Project_Location_Id] [int] NULL,
[Client_Prod_Job_Num_Id] [int] NULL,
[Occupation_Id] [int] NULL,
[Schedule_Occupation_Id] [int] NULL,
[G_Date] [date] NULL,
[G_Day_Of_Week] [int] NULL,
[G_Work_Day_Num] [int] NULL,
[Work_Status] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Pay_Rate] [decimal] (16, 6) NULL,
[Hourly_Pay_Rate] [decimal] (16, 6) NULL,
[Ot_Premium_Based_On] [decimal] (6, 4) NULL CONSTRAINT [DF_Tc_Timecard_Day_Ot_Premium_Based_On] DEFAULT ((0.0000)),
[Hourly_Ot_Rate] [decimal] (16, 6) NULL,
[G_Guarantee_Hours] [decimal] (9, 2) NULL,
[G_Is_Waive_Mp1] [bit] NULL,
[G_Is_Waive_Mp2] [bit] NULL,
[G_Is_Apply_Grace_Period_1] [bit] NULL CONSTRAINT [DF_Tc_Timecard_Day_G_Is_Apply_Grace_Period_1] DEFAULT ((0)),
[G_Is_Apply_Grace_Period_2] [bit] NULL CONSTRAINT [DF_Tc_Timecard_Day_G_Is_Apply_Grace_Period_2] DEFAULT ((0)),
[G_Is_Apply_Wrap_Period] [bit] NULL CONSTRAINT [DF_Tc_Timecard_Day_G_Is_Apply_Wrap_Period] DEFAULT ((0)),
[G_Is_Work] [bit] NULL,
[G_Is_On_Prod] [bit] NULL,
[G_Is_Idle] [bit] NULL,
[G_Is_Holiday] [bit] NULL,
[G_Is_Travel] [bit] NULL,
[G_Work_Zone] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Travel_To_Leave] [decimal] (9, 2) NULL,
[Travel_To_Arrive] [decimal] (9, 2) NULL,
[G_Unpaid_Travel_Hours_To] [decimal] (9, 2) NULL,
[Sag_Makeup_Ward_To_In] [decimal] (9, 2) NULL,
[Sag_Makeup_Ward_To_Out] [decimal] (9, 2) NULL,
[G_Time_In] [decimal] (9, 2) NULL,
[G_Is_Ndb] [bit] NULL,
[G_Is_Half_Day] [bit] NULL,
[G_Time_Ndb_In] [decimal] (9, 2) NULL,
[G_Time_Ndb_Out] [decimal] (9, 2) NULL,
[G_Time_M1_Out] [decimal] (9, 2) NULL,
[G_Time_M1_In] [decimal] (9, 2) NULL,
[G_Is_Walking_M1] [bit] NULL,
[G_Time_M2_Out] [decimal] (9, 2) NULL,
[G_Time_M2_In] [decimal] (9, 2) NULL,
[G_Is_Walking_M2] [bit] NULL,
[G_Time_Set_Dismissal] [decimal] (9, 2) NULL,
[G_Time_Out] [decimal] (9, 2) NULL,
[G_Travel_Hours] [decimal] (9, 2) NULL,
[G_Unpaid_Travel_Hours_From] [decimal] (9, 2) NULL,
[Sag_Makeup_Ward_From_In] [decimal] (9, 2) NULL,
[Sag_Makeup_Ward_From_Out] [decimal] (9, 2) NULL,
[Travel_From_Leave] [decimal] (9, 2) NULL,
[Travel_From_Arrive] [decimal] (9, 2) NULL,
[Sag_Wardrobe] [decimal] (9, 2) NULL,
[Sag_Stunt_Adj] [decimal] (9, 2) NULL,
[Sag_Smoke_Pay] [decimal] (9, 2) NULL,
[Sag_Wet_Pay] [decimal] (9, 2) NULL,
[Sag_Nude_Pay] [decimal] (9, 2) NULL,
[OT_rule_name] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[MP_rule_name] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[CD_rule_name] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[RV_rule_name] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[COD_rule_name] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Rv_Hours] [decimal] (4, 2) NULL CONSTRAINT [DF_Tc_Timecard_Day_Rv_Hours] DEFAULT ((0.00)),
[Rv_Hours_Override] [decimal] (4, 2) NULL CONSTRAINT [DF_Tc_Timecard_Day_Rv_Hours_Override] DEFAULT ((0.00)),
[NP_rule_name] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[G_Is_Wet] [bit] NULL,
[G_Is_Smoke] [bit] NULL,
[G_Is_Dust] [bit] NULL,
[G_Is_Snow] [bit] NULL,
[G_Is_Wig] [bit] NULL,
[G_Is_Makeup] [bit] NULL CONSTRAINT [DF_Tc_Timecard_Day_G_Is_Makeup] DEFAULT ((0)),
[G_Is_Additional_Spot] [bit] NULL CONSTRAINT [DF_Tc_Timecard_Day_G_Is_Additional_Spot] DEFAULT ((0)),
[G_Is_Photodouble] [bit] NULL CONSTRAINT [DF_Tc_Timecard_Day_G_Is_Photodouble] DEFAULT ((0)),
[G_Is_Integration] [bit] NULL CONSTRAINT [DF_Tc_Timecard_Day_G_Is_Integration] DEFAULT ((0)),
[G_Is_Foreign_Use] [bit] NULL CONSTRAINT [DF_Tc_Timecard_Day_G_Is_Foreign_Use] DEFAULT ((0)),
[G_Bump] [decimal] (9, 2) NULL,
[G_Allowance] [decimal] (9, 2) NULL,
[G_Other_Adjustment] [decimal] (9, 2) NULL,
[G_Stunt_Adjustment] [decimal] (9, 2) NULL,
[Is_Day_Ended_In_Gold] [bit] NULL,
[G_Pension_Hours] [decimal] (9, 2) NULL,
[Actual_Unpaid_Travel_Hours] [decimal] (9, 2) NULL,
[G_Is_Calc_Prod_Fee] [bit] NULL CONSTRAINT [DF_Tc_Timecard_Day_G_Is_Calc_Prod_Fee] DEFAULT ((0)),
[Unworked_Paid_Hrs] [decimal] (9, 2) NULL CONSTRAINT [DF_Tc_Timecard_Day_Unworked_Paid_Hrs] DEFAULT ((0.00)),
[Is_Wk_Tot_Include_Travel] [bit] NULL,
[Venue_High_Hours] [decimal] (5, 2) NULL,
[Venue_High_Maint] [decimal] (5, 2) NULL,
[Venue_Construct_Hours] [decimal] (5, 2) NULL,
[Venue_Construct_Maint] [decimal] (5, 2) NULL,
[Venue_Rigging_Hours] [decimal] (5, 2) NULL,
[Venue_Rigging_Maint] [decimal] (5, 2) NULL,
[Venue_Loading_100] [decimal] (5, 2) NULL,
[Venue_Loading_150] [decimal] (5, 2) NULL,
[Venue_Loading_200] [decimal] (5, 2) NULL,
[Is_Truck_Loading_Bump] [bit] NULL,
[Job_100] [decimal] (5, 2) NULL,
[Job_150] [decimal] (5, 2) NULL,
[Job_200] [decimal] (5, 2) NULL,
[G_Punch_Time_In] [decimal] (9, 2) NULL,
[G_Punch_Time_M1_Out] [decimal] (9, 2) NULL,
[G_Punch_Time_M1_In] [decimal] (9, 2) NULL,
[G_Punch_Time_Out] [decimal] (9, 2) NULL,
[Is_Venue_Meal_Paid] [bit] NULL,
[Venue_Base_Maint_100] [decimal] (5, 2) NULL,
[Venue_Base_Maint_150] [decimal] (5, 2) NULL,
[Venue_Base_Maint_200] [decimal] (5, 2) NULL,
[Worked_1X_Hours] [decimal] (5, 2) NULL,
[Worked_All_Hours] [decimal] (5, 2) NULL,
[Paid_1X_Hours] [decimal] (5, 2) NULL,
[Paid_All_Hours] [decimal] (5, 2) NULL,
[Is_Hourcard_Day] [bit] NULL CONSTRAINT [DF_Tc_Timecard_Day_Is_Hourcard_Day] DEFAULT ((0)),
[Is_Deleted] [smallint] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Temp_Id] [bigint] NULL,
[Sick_Or_Vacation] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Sick_Or_Vacation_Hrs] [decimal] (9, 2) NULL CONSTRAINT [DF_Tc_Timecard_Day_Sick_Or_Vacation_Hrs] DEFAULT ('0.00'),
[Ot_Rule_Id] [smallint] NULL,
[Meal_Penalty_Id] [int] NULL,
[Hg_Consec_Day_Rule_Id] [int] NULL,
[Hg_Change_Of_Day_Rule_Id] [int] NULL,
[Hg_Rest_Violation_Rule_Id] [int] NULL,
[Night_Premium_Id] [int] NULL,
[G_Pension_Gross] [decimal] (9, 2) NULL,
[G_Pension_Units] [decimal] (9, 2) NULL,
[Is_Disallow_InOut_Times] [bit] NULL CONSTRAINT [DF__Tc_Timeca__Is_Di__61DC2DC5] DEFAULT ((0)),
[Spread_Of_Hours_Rule_Id] [int] NULL,
[SOH_Rule_Name] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Day] ADD CONSTRAINT [PK_Tc_Timecard_Day] PRIMARY KEY CLUSTERED  ([Timecard_Day_Id]) ON [PRIMARY]
GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Tc_Timecard_Day]
ON [CapsPay].[Tc_Timecard_Day]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Tc_Timecard_Day (Timecard_Day_Id,
                                                               Timecard_Header_Id,
                                                               G_Grid_Index,
                                                               Tk1_Val,
                                                               Tk2_Val,
                                                               Tk3_Val,
                                                               Tk4_Val,
                                                               Tk5_Val,
                                                               Tk6_Val,
                                                               Tk7_Val,
                                                               Tk8_Val,
                                                               Tk9_Val,
                                                               Tk10_Val,
                                                               Location_Id,
                                                               Project_Location_Id,
                                                               Client_Prod_Job_Num_Id,
                                                               Occupation_Id,
                                                               Schedule_Occupation_Id,
                                                               G_Date,
                                                               G_Day_Of_Week,
                                                               G_Work_Day_Num,
                                                               Work_Status,
                                                               Pay_Rate,
                                                               Hourly_Pay_Rate,
                                                               Ot_Premium_Based_On,
                                                               Hourly_Ot_Rate,
                                                               G_Guarantee_Hours,
                                                               G_Is_Waive_Mp1,
                                                               G_Is_Waive_Mp2,
                                                               G_Is_Apply_Grace_Period_1,
                                                               G_Is_Apply_Grace_Period_2,
                                                               G_Is_Apply_Wrap_Period,
                                                               G_Is_Work,
                                                               G_Is_On_Prod,
                                                               G_Is_Idle,
                                                               G_Is_Holiday,
                                                               G_Is_Travel,
                                                               G_Work_Zone,
                                                               Travel_To_Leave,
                                                               Travel_To_Arrive,
                                                               G_Unpaid_Travel_Hours_To,
                                                               Sag_Makeup_Ward_To_In,
                                                               Sag_Makeup_Ward_To_Out,
                                                               G_Time_In,
                                                               G_Is_Ndb,
                                                               G_Is_Half_Day,
                                                               G_Time_Ndb_In,
                                                               G_Time_Ndb_Out,
                                                               G_Time_M1_Out,
                                                               G_Time_M1_In,
                                                               G_Is_Walking_M1,
                                                               G_Time_M2_Out,
                                                               G_Time_M2_In,
                                                               G_Is_Walking_M2,
                                                               G_Time_Set_Dismissal,
                                                               G_Time_Out,
                                                               G_Travel_Hours,
                                                               G_Unpaid_Travel_Hours_From,
                                                               Sag_Makeup_Ward_From_In,
                                                               Sag_Makeup_Ward_From_Out,
                                                               Travel_From_Leave,
                                                               Travel_From_Arrive,
                                                               Sag_Wardrobe,
                                                               Sag_Stunt_Adj,
                                                               Sag_Smoke_Pay,
                                                               Sag_Wet_Pay,
                                                               Sag_Nude_Pay,
                                                               OT_rule_name,
                                                               MP_rule_name,
                                                               CD_rule_name,
                                                               RV_rule_name,
                                                               COD_rule_name,
                                                               Rv_Hours,
                                                               Rv_Hours_Override,
                                                               NP_rule_name,
                                                               G_Is_Wet,
                                                               G_Is_Smoke,
                                                               G_Is_Dust,
                                                               G_Is_Snow,
                                                               G_Is_Wig,
                                                               G_Is_Makeup,
                                                               G_Is_Additional_Spot,
                                                               G_Is_Photodouble,
                                                               G_Is_Integration,
                                                               G_Is_Foreign_Use,
                                                               G_Bump,
                                                               G_Allowance,
                                                               G_Other_Adjustment,
                                                               G_Stunt_Adjustment,
                                                               Is_Day_Ended_In_Gold,
                                                               G_Pension_Hours,
                                                               Actual_Unpaid_Travel_Hours,
                                                               G_Is_Calc_Prod_Fee,
                                                               Unworked_Paid_Hrs,
                                                               Is_Wk_Tot_Include_Travel,
                                                               Venue_High_Hours,
                                                               Venue_High_Maint,
                                                               Venue_Construct_Hours,
                                                               Venue_Construct_Maint,
                                                               Venue_Rigging_Hours,
                                                               Venue_Rigging_Maint,
                                                               Venue_Loading_100,
                                                               Venue_Loading_150,
                                                               Venue_Loading_200,
                                                               Is_Truck_Loading_Bump,
                                                               Job_100,
                                                               Job_150,
                                                               Job_200,
                                                               G_Punch_Time_In,
                                                               G_Punch_Time_M1_Out,
                                                               G_Punch_Time_M1_In,
                                                               G_Punch_Time_Out,
                                                               Is_Venue_Meal_Paid,
                                                               Venue_Base_Maint_100,
                                                               Venue_Base_Maint_150,
                                                               Venue_Base_Maint_200,
                                                               Worked_1X_Hours,
                                                               Worked_All_Hours,
                                                               Paid_1X_Hours,
                                                               Paid_All_Hours,
                                                               Is_Hourcard_Day,
                                                               Is_Deleted,
                                                               Update_Count,
                                                               Updated_On,
                                                               Updated_By,
                                                               Temp_Id,
                                                               Sick_Or_Vacation,
                                                               Sick_Or_Vacation_Hrs,
                                                               Ot_Rule_Id,
                                                               Meal_Penalty_Id,
                                                               Hg_Consec_Day_Rule_Id,
                                                               Hg_Change_Of_Day_Rule_Id,
                                                               Hg_Rest_Violation_Rule_Id,
                                                               Night_Premium_Id,
                                                               G_Pension_Gross,
                                                               G_Pension_Units,
                                                               Is_Disallow_InOut_Times,
                                                               Spread_Of_Hours_Rule_Id,
                                                               SOH_Rule_Name)
    SELECT      dd.Timecard_Day_Id,
                dd.Timecard_Header_Id,
                dd.G_Grid_Index,
                dd.Tk1_Val,
                dd.Tk2_Val,
                dd.Tk3_Val,
                dd.Tk4_Val,
                dd.Tk5_Val,
                dd.Tk6_Val,
                dd.Tk7_Val,
                dd.Tk8_Val,
                dd.Tk9_Val,
                dd.Tk10_Val,
                dd.Location_Id,
                dd.Project_Location_Id,
                dd.Client_Prod_Job_Num_Id,
                dd.Occupation_Id,
                dd.Schedule_Occupation_Id,
                dd.G_Date,
                dd.G_Day_Of_Week,
                dd.G_Work_Day_Num,
                dd.Work_Status,
                dd.Pay_Rate,
                dd.Hourly_Pay_Rate,
                dd.Ot_Premium_Based_On,
                dd.Hourly_Ot_Rate,
                dd.G_Guarantee_Hours,
                dd.G_Is_Waive_Mp1,
                dd.G_Is_Waive_Mp2,
                dd.G_Is_Apply_Grace_Period_1,
                dd.G_Is_Apply_Grace_Period_2,
                dd.G_Is_Apply_Wrap_Period,
                dd.G_Is_Work,
                dd.G_Is_On_Prod,
                dd.G_Is_Idle,
                dd.G_Is_Holiday,
                dd.G_Is_Travel,
                dd.G_Work_Zone,
                dd.Travel_To_Leave,
                dd.Travel_To_Arrive,
                dd.G_Unpaid_Travel_Hours_To,
                dd.Sag_Makeup_Ward_To_In,
                dd.Sag_Makeup_Ward_To_Out,
                dd.G_Time_In,
                dd.G_Is_Ndb,
                dd.G_Is_Half_Day,
                dd.G_Time_Ndb_In,
                dd.G_Time_Ndb_Out,
                dd.G_Time_M1_Out,
                dd.G_Time_M1_In,
                dd.G_Is_Walking_M1,
                dd.G_Time_M2_Out,
                dd.G_Time_M2_In,
                dd.G_Is_Walking_M2,
                dd.G_Time_Set_Dismissal,
                dd.G_Time_Out,
                dd.G_Travel_Hours,
                dd.G_Unpaid_Travel_Hours_From,
                dd.Sag_Makeup_Ward_From_In,
                dd.Sag_Makeup_Ward_From_Out,
                dd.Travel_From_Leave,
                dd.Travel_From_Arrive,
                dd.Sag_Wardrobe,
                dd.Sag_Stunt_Adj,
                dd.Sag_Smoke_Pay,
                dd.Sag_Wet_Pay,
                dd.Sag_Nude_Pay,
                dd.OT_rule_name,
                dd.MP_rule_name,
                dd.CD_rule_name,
                dd.RV_rule_name,
                dd.COD_rule_name,
                dd.Rv_Hours,
                dd.Rv_Hours_Override,
                dd.NP_rule_name,
                dd.G_Is_Wet,
                dd.G_Is_Smoke,
                dd.G_Is_Dust,
                dd.G_Is_Snow,
                dd.G_Is_Wig,
                dd.G_Is_Makeup,
                dd.G_Is_Additional_Spot,
                dd.G_Is_Photodouble,
                dd.G_Is_Integration,
                dd.G_Is_Foreign_Use,
                dd.G_Bump,
                dd.G_Allowance,
                dd.G_Other_Adjustment,
                dd.G_Stunt_Adjustment,
                dd.Is_Day_Ended_In_Gold,
                dd.G_Pension_Hours,
                dd.Actual_Unpaid_Travel_Hours,
                dd.G_Is_Calc_Prod_Fee,
                dd.Unworked_Paid_Hrs,
                dd.Is_Wk_Tot_Include_Travel,
                dd.Venue_High_Hours,
                dd.Venue_High_Maint,
                dd.Venue_Construct_Hours,
                dd.Venue_Construct_Maint,
                dd.Venue_Rigging_Hours,
                dd.Venue_Rigging_Maint,
                dd.Venue_Loading_100,
                dd.Venue_Loading_150,
                dd.Venue_Loading_200,
                dd.Is_Truck_Loading_Bump,
                dd.Job_100,
                dd.Job_150,
                dd.Job_200,
                dd.G_Punch_Time_In,
                dd.G_Punch_Time_M1_Out,
                dd.G_Punch_Time_M1_In,
                dd.G_Punch_Time_Out,
                dd.Is_Venue_Meal_Paid,
                dd.Venue_Base_Maint_100,
                dd.Venue_Base_Maint_150,
                dd.Venue_Base_Maint_200,
                dd.Worked_1X_Hours,
                dd.Worked_All_Hours,
                dd.Paid_1X_Hours,
                dd.Paid_All_Hours,
                dd.Is_Hourcard_Day,
                dd.Is_Deleted,
                dd.Update_Count,
                dd.Updated_On,
                dd.Updated_By,
                dd.Temp_Id,
                dd.Sick_Or_Vacation,
                dd.Sick_Or_Vacation_Hrs,
                dd.Ot_Rule_Id,
                dd.Meal_Penalty_Id,
                dd.Hg_Consec_Day_Rule_Id,
                dd.Hg_Change_Of_Day_Rule_Id,
                dd.Hg_Rest_Violation_Rule_Id,
                dd.Night_Premium_Id,
                dd.G_Pension_Gross,
                dd.G_Pension_Units,
                dd.Is_Disallow_InOut_Times,
                dd.Spread_Of_Hours_Rule_Id,
                dd.SOH_Rule_Name
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Timecard_Day_Id = dd.Timecard_Day_Id
     WHERE      (   ISNULL(id.Timecard_Header_Id, 0) != ISNULL(dd.Timecard_Header_Id, 0)
               OR   ISNULL(id.G_Grid_Index, 0) != ISNULL(dd.G_Grid_Index, 0)
               OR   ISNULL(id.Tk1_Val, '') != ISNULL(dd.Tk1_Val, '')
               OR   ISNULL(id.Tk2_Val, '') != ISNULL(dd.Tk2_Val, '')
               OR   ISNULL(id.Tk3_Val, '') != ISNULL(dd.Tk3_Val, '')
               OR   ISNULL(id.Tk4_Val, '') != ISNULL(dd.Tk4_Val, '')
               OR   ISNULL(id.Tk5_Val, '') != ISNULL(dd.Tk5_Val, '')
               OR   ISNULL(id.Tk6_Val, '') != ISNULL(dd.Tk6_Val, '')
               OR   ISNULL(id.Tk7_Val, '') != ISNULL(dd.Tk7_Val, '')
               OR   ISNULL(id.Tk8_Val, '') != ISNULL(dd.Tk8_Val, '')
               OR   ISNULL(id.Tk9_Val, '') != ISNULL(dd.Tk9_Val, '')
               OR   ISNULL(id.Tk10_Val, '') != ISNULL(dd.Tk10_Val, '')
               OR   ISNULL(id.Location_Id, 0) != ISNULL(dd.Location_Id, 0)
               OR   ISNULL(id.Project_Location_Id, 0) != ISNULL(dd.Project_Location_Id, 0)
               OR   ISNULL(id.Client_Prod_Job_Num_Id, 0) != ISNULL(dd.Client_Prod_Job_Num_Id, 0)
               OR   ISNULL(id.Occupation_Id, 0) != ISNULL(dd.Occupation_Id, 0)
               OR   ISNULL(id.Schedule_Occupation_Id, 0) != ISNULL(dd.Schedule_Occupation_Id, 0)
               OR   ISNULL(id.G_Date, '') != ISNULL(dd.G_Date, '')
               OR   ISNULL(id.G_Day_Of_Week, 0) != ISNULL(dd.G_Day_Of_Week, 0)
               OR   ISNULL(id.G_Work_Day_Num, 0) != ISNULL(dd.G_Work_Day_Num, 0)
               OR   ISNULL(id.Work_Status, '') != ISNULL(dd.Work_Status, '')
               OR   ISNULL(id.Pay_Rate, 0) != ISNULL(dd.Pay_Rate, 0)
               OR   ISNULL(id.Hourly_Pay_Rate, 0) != ISNULL(dd.Hourly_Pay_Rate, 0)
               OR   ISNULL(id.Ot_Premium_Based_On, 0) != ISNULL(dd.Ot_Premium_Based_On, 0)
               OR   ISNULL(id.Hourly_Ot_Rate, 0) != ISNULL(dd.Hourly_Ot_Rate, 0)
               OR   ISNULL(id.G_Guarantee_Hours, 0) != ISNULL(dd.G_Guarantee_Hours, 0)
               OR   ISNULL(id.G_Is_Waive_Mp1, 0) != ISNULL(dd.G_Is_Waive_Mp1, 0)
               OR   ISNULL(id.G_Is_Waive_Mp2, 0) != ISNULL(dd.G_Is_Waive_Mp2, 0)
               OR   ISNULL(id.G_Is_Apply_Grace_Period_1, 0) != ISNULL(dd.G_Is_Apply_Grace_Period_1, 0)
               OR   ISNULL(id.G_Is_Apply_Grace_Period_2, 0) != ISNULL(dd.G_Is_Apply_Grace_Period_2, 0)
               OR   ISNULL(id.G_Is_Apply_Wrap_Period, 0) != ISNULL(dd.G_Is_Apply_Wrap_Period, 0)
               OR   ISNULL(id.G_Is_Work, 0) != ISNULL(dd.G_Is_Work, 0)
               OR   ISNULL(id.G_Is_On_Prod, 0) != ISNULL(dd.G_Is_On_Prod, 0)
               OR   ISNULL(id.G_Is_Idle, 0) != ISNULL(dd.G_Is_Idle, 0)
               OR   ISNULL(id.G_Is_Holiday, 0) != ISNULL(dd.G_Is_Holiday, 0)
               OR   ISNULL(id.G_Is_Travel, 0) != ISNULL(dd.G_Is_Travel, 0)
               OR   ISNULL(id.G_Work_Zone, '') != ISNULL(dd.G_Work_Zone, '')
               OR   ISNULL(id.Travel_To_Leave, 0) != ISNULL(dd.Travel_To_Leave, 0)
               OR   ISNULL(id.Travel_To_Arrive, 0) != ISNULL(dd.Travel_To_Arrive, 0)
               OR   ISNULL(id.G_Unpaid_Travel_Hours_To, 0) != ISNULL(dd.G_Unpaid_Travel_Hours_To, 0)
               OR   ISNULL(id.Sag_Makeup_Ward_To_In, 0) != ISNULL(dd.Sag_Makeup_Ward_To_In, 0)
               OR   ISNULL(id.Sag_Makeup_Ward_To_Out, 0) != ISNULL(dd.Sag_Makeup_Ward_To_Out, 0)
               OR   ISNULL(id.G_Time_In, 0) != ISNULL(dd.G_Time_In, 0)
               OR   ISNULL(id.G_Is_Ndb, 0) != ISNULL(dd.G_Is_Ndb, 0)
               OR   ISNULL(id.G_Is_Half_Day, 0) != ISNULL(dd.G_Is_Half_Day, 0)
               OR   ISNULL(id.G_Time_Ndb_In, 0) != ISNULL(dd.G_Time_Ndb_In, 0)
               OR   ISNULL(id.G_Time_Ndb_Out, 0) != ISNULL(dd.G_Time_Ndb_Out, 0)
               OR   ISNULL(id.G_Time_M1_Out, 0) != ISNULL(dd.G_Time_M1_Out, 0)
               OR   ISNULL(id.G_Time_M1_In, 0) != ISNULL(dd.G_Time_M1_In, 0)
               OR   ISNULL(id.G_Is_Walking_M1, 0) != ISNULL(dd.G_Is_Walking_M1, 0)
               OR   ISNULL(id.G_Time_M2_Out, 0) != ISNULL(dd.G_Time_M2_Out, 0)
               OR   ISNULL(id.G_Time_M2_In, 0) != ISNULL(dd.G_Time_M2_In, 0)
               OR   ISNULL(id.G_Is_Walking_M2, 0) != ISNULL(dd.G_Is_Walking_M2, 0)
               OR   ISNULL(id.G_Time_Set_Dismissal, 0) != ISNULL(dd.G_Time_Set_Dismissal, 0)
               OR   ISNULL(id.G_Time_Out, 0) != ISNULL(dd.G_Time_Out, 0)
               OR   ISNULL(id.G_Travel_Hours, 0) != ISNULL(dd.G_Travel_Hours, 0)
               OR   ISNULL(id.G_Unpaid_Travel_Hours_From, 0) != ISNULL(dd.G_Unpaid_Travel_Hours_From, 0)
               OR   ISNULL(id.Sag_Makeup_Ward_From_In, 0) != ISNULL(dd.Sag_Makeup_Ward_From_In, 0)
               OR   ISNULL(id.Sag_Makeup_Ward_From_Out, 0) != ISNULL(dd.Sag_Makeup_Ward_From_Out, 0)
               OR   ISNULL(id.Travel_From_Leave, 0) != ISNULL(dd.Travel_From_Leave, 0)
               OR   ISNULL(id.Travel_From_Arrive, 0) != ISNULL(dd.Travel_From_Arrive, 0)
               OR   ISNULL(id.Sag_Wardrobe, 0) != ISNULL(dd.Sag_Wardrobe, 0)
               OR   ISNULL(id.Sag_Stunt_Adj, 0) != ISNULL(dd.Sag_Stunt_Adj, 0)
               OR   ISNULL(id.Sag_Smoke_Pay, 0) != ISNULL(dd.Sag_Smoke_Pay, 0)
               OR   ISNULL(id.Sag_Wet_Pay, 0) != ISNULL(dd.Sag_Wet_Pay, 0)
               OR   ISNULL(id.Sag_Nude_Pay, 0) != ISNULL(dd.Sag_Nude_Pay, 0)
               OR   ISNULL(id.OT_rule_name, '') != ISNULL(dd.OT_rule_name, '')
               OR   ISNULL(id.MP_rule_name, '') != ISNULL(dd.MP_rule_name, '')
               OR   ISNULL(id.CD_rule_name, '') != ISNULL(dd.CD_rule_name, '')
               OR   ISNULL(id.RV_rule_name, '') != ISNULL(dd.RV_rule_name, '')
               OR   ISNULL(id.COD_rule_name, '') != ISNULL(dd.COD_rule_name, '')
               OR   ISNULL(id.Rv_Hours, 0) != ISNULL(dd.Rv_Hours, 0)
               OR   ISNULL(id.Rv_Hours_Override, 0) != ISNULL(dd.Rv_Hours_Override, 0)
               OR   ISNULL(id.NP_rule_name, '') != ISNULL(dd.NP_rule_name, '')
               OR   ISNULL(id.G_Is_Wet, 0) != ISNULL(dd.G_Is_Wet, 0)
               OR   ISNULL(id.G_Is_Smoke, 0) != ISNULL(dd.G_Is_Smoke, 0)
               OR   ISNULL(id.G_Is_Dust, 0) != ISNULL(dd.G_Is_Dust, 0)
               OR   ISNULL(id.G_Is_Snow, 0) != ISNULL(dd.G_Is_Snow, 0)
               OR   ISNULL(id.G_Is_Wig, 0) != ISNULL(dd.G_Is_Wig, 0)
               OR   ISNULL(id.G_Is_Makeup, 0) != ISNULL(dd.G_Is_Makeup, 0)
               OR   ISNULL(id.G_Is_Additional_Spot, 0) != ISNULL(dd.G_Is_Additional_Spot, 0)
               OR   ISNULL(id.G_Is_Photodouble, 0) != ISNULL(dd.G_Is_Photodouble, 0)
               OR   ISNULL(id.G_Is_Integration, 0) != ISNULL(dd.G_Is_Integration, 0)
               OR   ISNULL(id.G_Is_Foreign_Use, 0) != ISNULL(dd.G_Is_Foreign_Use, 0)
               OR   ISNULL(id.G_Bump, 0) != ISNULL(dd.G_Bump, 0)
               OR   ISNULL(id.G_Allowance, 0) != ISNULL(dd.G_Allowance, 0)
               OR   ISNULL(id.G_Other_Adjustment, 0) != ISNULL(dd.G_Other_Adjustment, 0)
               OR   ISNULL(id.G_Stunt_Adjustment, 0) != ISNULL(dd.G_Stunt_Adjustment, 0)
               OR   ISNULL(id.Is_Day_Ended_In_Gold, 0) != ISNULL(dd.Is_Day_Ended_In_Gold, 0)
               OR   ISNULL(id.G_Pension_Hours, 0) != ISNULL(dd.G_Pension_Hours, 0)
               OR   ISNULL(id.Actual_Unpaid_Travel_Hours, 0) != ISNULL(dd.Actual_Unpaid_Travel_Hours, 0)
               OR   ISNULL(id.G_Is_Calc_Prod_Fee, 0) != ISNULL(dd.G_Is_Calc_Prod_Fee, 0)
               OR   ISNULL(id.Unworked_Paid_Hrs, 0) != ISNULL(dd.Unworked_Paid_Hrs, 0)
               OR   ISNULL(id.Is_Wk_Tot_Include_Travel, 0) != ISNULL(dd.Is_Wk_Tot_Include_Travel, 0)
               OR   ISNULL(id.Venue_High_Hours, 0) != ISNULL(dd.Venue_High_Hours, 0)
               OR   ISNULL(id.Venue_High_Maint, 0) != ISNULL(dd.Venue_High_Maint, 0)
               OR   ISNULL(id.Venue_Construct_Hours, 0) != ISNULL(dd.Venue_Construct_Hours, 0)
               OR   ISNULL(id.Venue_Construct_Maint, 0) != ISNULL(dd.Venue_Construct_Maint, 0)
               OR   ISNULL(id.Venue_Rigging_Hours, 0) != ISNULL(dd.Venue_Rigging_Hours, 0)
               OR   ISNULL(id.Venue_Rigging_Maint, 0) != ISNULL(dd.Venue_Rigging_Maint, 0)
               OR   ISNULL(id.Venue_Loading_100, 0) != ISNULL(dd.Venue_Loading_100, 0)
               OR   ISNULL(id.Venue_Loading_150, 0) != ISNULL(dd.Venue_Loading_150, 0)
               OR   ISNULL(id.Venue_Loading_200, 0) != ISNULL(dd.Venue_Loading_200, 0)
               OR   ISNULL(id.Is_Truck_Loading_Bump, 0) != ISNULL(dd.Is_Truck_Loading_Bump, 0)
               OR   ISNULL(id.Job_100, 0) != ISNULL(dd.Job_100, 0)
               OR   ISNULL(id.Job_150, 0) != ISNULL(dd.Job_150, 0)
               OR   ISNULL(id.Job_200, 0) != ISNULL(dd.Job_200, 0)
               OR   ISNULL(id.G_Punch_Time_In, 0) != ISNULL(dd.G_Punch_Time_In, 0)
               OR   ISNULL(id.G_Punch_Time_M1_Out, 0) != ISNULL(dd.G_Punch_Time_M1_Out, 0)
               OR   ISNULL(id.G_Punch_Time_M1_In, 0) != ISNULL(dd.G_Punch_Time_M1_In, 0)
               OR   ISNULL(id.G_Punch_Time_Out, 0) != ISNULL(dd.G_Punch_Time_Out, 0)
               OR   ISNULL(id.Is_Venue_Meal_Paid, 0) != ISNULL(dd.Is_Venue_Meal_Paid, 0)
               OR   ISNULL(id.Venue_Base_Maint_100, 0) != ISNULL(dd.Venue_Base_Maint_100, 0)
               OR   ISNULL(id.Venue_Base_Maint_150, 0) != ISNULL(dd.Venue_Base_Maint_150, 0)
               OR   ISNULL(id.Venue_Base_Maint_200, 0) != ISNULL(dd.Venue_Base_Maint_200, 0)
               OR   ISNULL(id.Worked_1X_Hours, 0) != ISNULL(dd.Worked_1X_Hours, 0)
               OR   ISNULL(id.Worked_All_Hours, 0) != ISNULL(dd.Worked_All_Hours, 0)
               OR   ISNULL(id.Paid_1X_Hours, 0) != ISNULL(dd.Paid_1X_Hours, 0)
               OR   ISNULL(id.Paid_All_Hours, 0) != ISNULL(dd.Paid_All_Hours, 0)
               OR   ISNULL(id.Is_Hourcard_Day, 0) != ISNULL(dd.Is_Hourcard_Day, 0)
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
               OR   ISNULL(id.Temp_Id, 0) != ISNULL(dd.Temp_Id, 0)
               OR   ISNULL(id.Sick_Or_Vacation, '') != ISNULL(dd.Sick_Or_Vacation, '')
               OR   ISNULL(id.Sick_Or_Vacation_Hrs, 0) != ISNULL(dd.Sick_Or_Vacation_Hrs, 0)
               OR   ISNULL(id.Ot_Rule_Id, 0) != ISNULL(dd.Ot_Rule_Id, 0)
               OR   ISNULL(id.Meal_Penalty_Id, 0) != ISNULL(dd.Meal_Penalty_Id, 0)
               OR   ISNULL(id.Hg_Consec_Day_Rule_Id, 0) != ISNULL(dd.Hg_Consec_Day_Rule_Id, 0)
               OR   ISNULL(id.Hg_Change_Of_Day_Rule_Id, 0) != ISNULL(dd.Hg_Change_Of_Day_Rule_Id, 0)
               OR   ISNULL(id.Hg_Rest_Violation_Rule_Id, 0) != ISNULL(dd.Hg_Rest_Violation_Rule_Id, 0)
               OR   ISNULL(id.Night_Premium_Id, 0) != ISNULL(dd.Night_Premium_Id, 0)
               OR   ISNULL(id.G_Pension_Gross, 0) != ISNULL(dd.G_Pension_Gross, 0)
               OR   ISNULL(id.G_Pension_Units, 0) != ISNULL(dd.G_Pension_Units, 0)
               OR   ISNULL(id.Is_Disallow_InOut_Times, 0) != ISNULL(dd.Is_Disallow_InOut_Times, 0)
               OR   ISNULL(id.Spread_Of_Hours_Rule_Id, 0) != ISNULL(dd.Spread_Of_Hours_Rule_Id, 0)
               OR   ISNULL(id.SOH_Rule_Name, '') != ISNULL(dd.SOH_Rule_Name, ''));
END;

GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Day_Is_Deleted] ON [CapsPay].[Tc_Timecard_Day] ([Is_Deleted]) INCLUDE ([Client_Prod_Job_Num_Id], [G_Date], [Hourly_Ot_Rate], [Hourly_Pay_Rate], [Location_Id], [Occupation_Id], [Pay_Rate], [Project_Location_Id], [Schedule_Occupation_Id], [Temp_Id], [Timecard_Day_Id], [Timecard_Header_Id], [Tk1_Val], [Tk10_Val], [Tk2_Val], [Tk3_Val], [Tk4_Val], [Tk5_Val], [Tk6_Val], [Tk7_Val], [Tk8_Val], [Tk9_Val], [Updated_On]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Day_Is_Deleted_Temp_Id] ON [CapsPay].[Tc_Timecard_Day] ([Is_Deleted], [Temp_Id]) INCLUDE ([Timecard_Day_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Day_Is_Deleted_Project_Location_Id] ON [CapsPay].[Tc_Timecard_Day] ([Project_Location_Id], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Day_Schedule_Occupation_Id_Is_Deleted] ON [CapsPay].[Tc_Timecard_Day] ([Schedule_Occupation_Id], [Is_Deleted]) INCLUDE ([Timecard_Header_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Day_Timecard_Header_Id_Is_Deleted] ON [CapsPay].[Tc_Timecard_Day] ([Timecard_Header_Id], [Is_Deleted]) INCLUDE ([Actual_Unpaid_Travel_Hours], [CD_rule_name], [Client_Prod_Job_Num_Id], [COD_rule_name], [G_Allowance], [G_Bump], [G_Date], [G_Day_Of_Week], [G_Grid_Index], [G_Guarantee_Hours], [G_Is_Additional_Spot], [G_Is_Apply_Grace_Period_1], [G_Is_Apply_Grace_Period_2], [G_Is_Apply_Wrap_Period], [G_Is_Dust], [G_Is_Foreign_Use], [G_Is_Half_Day], [G_Is_Holiday], [G_Is_Idle], [G_Is_Integration], [G_Is_Makeup], [G_Is_Ndb], [G_Is_On_Prod], [G_Is_Photodouble], [G_Is_Smoke], [G_Is_Snow], [G_Is_Travel], [G_Is_Waive_Mp1], [G_Is_Waive_Mp2], [G_Is_Walking_M1], [G_Is_Walking_M2], [G_Is_Wet], [G_Is_Wig], [G_Is_Work], [G_Other_Adjustment], [G_Pension_Hours], [G_Punch_Time_In], [G_Punch_Time_M1_In], [G_Punch_Time_M1_Out], [G_Punch_Time_Out], [G_Stunt_Adjustment], [G_Time_In], [G_Time_M1_In], [G_Time_M1_Out], [G_Time_M2_In], [G_Time_M2_Out], [G_Time_Ndb_In], [G_Time_Ndb_Out], [G_Time_Out], [G_Time_Set_Dismissal], [G_Travel_Hours], [G_Unpaid_Travel_Hours_From], [G_Unpaid_Travel_Hours_To], [G_Work_Day_Num], [G_Work_Zone], [Hg_Change_Of_Day_Rule_Id], [Hg_Consec_Day_Rule_Id], [Hg_Rest_Violation_Rule_Id], [Hourly_Ot_Rate], [Hourly_Pay_Rate], [Is_Day_Ended_In_Gold], [Is_Venue_Meal_Paid], [Is_Wk_Tot_Include_Travel], [Job_100], [Job_150], [Job_200], [Location_Id], [Meal_Penalty_Id], [MP_rule_name], [Night_Premium_Id], [NP_rule_name], [Occupation_Id], [Ot_Premium_Based_On], [Ot_Rule_Id], [OT_rule_name], [Paid_1X_Hours], [Paid_All_Hours], [Pay_Rate], [Project_Location_Id], [Rv_Hours], [Rv_Hours_Override], [RV_rule_name], [Sag_Makeup_Ward_From_In], [Sag_Makeup_Ward_From_Out], [Sag_Makeup_Ward_To_In], [Sag_Makeup_Ward_To_Out], [Sag_Nude_Pay], [Sag_Smoke_Pay], [Sag_Stunt_Adj], [Sag_Wardrobe], [Sag_Wet_Pay], [Schedule_Occupation_Id], [Sick_Or_Vacation], [Sick_Or_Vacation_Hrs], [Tk1_Val], [Tk10_Val], [Tk2_Val], [Tk3_Val], [Tk4_Val], [Tk5_Val], [Tk6_Val], [Tk7_Val], [Tk8_Val], [Tk9_Val], [Travel_From_Arrive], [Travel_From_Leave], [Travel_To_Arrive], [Travel_To_Leave], [Unworked_Paid_Hrs], [Update_Count], [Updated_By], [Updated_On], [Venue_Base_Maint_100], [Venue_Base_Maint_150], [Venue_Base_Maint_200], [Venue_Construct_Hours], [Venue_Construct_Maint], [Venue_High_Hours], [Venue_High_Maint], [Venue_Loading_100], [Venue_Loading_150], [Venue_Loading_200], [Venue_Rigging_Hours], [Venue_Rigging_Maint], [Work_Status], [Worked_1X_Hours], [Worked_All_Hours]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Day_Is_Deleted_Work_Status] ON [CapsPay].[Tc_Timecard_Day] ([Is_Deleted]) INCLUDE ([Timecard_Header_Id], [Work_Status]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Day_Is_Deleted_G_Time_In] ON [CapsPay].[Tc_Timecard_Day] ([Is_Deleted]) INCLUDE ([Timecard_Header_Id], [G_Date], [G_Time_In], [G_Time_M1_Out], [G_Time_M1_In], [G_Time_M2_Out], [G_Time_M2_In], [G_Time_Out]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Day_Is_Deleted_G_Date] ON [CapsPay].[Tc_Timecard_Day] ([Is_Deleted],[G_Date]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Day] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Day_Hg_Change_Of_Day_Rule_Id_Hg_Change_Of_Day_Rule] FOREIGN KEY ([Hg_Change_Of_Day_Rule_Id]) REFERENCES [CapsPay].[Hg_Change_Of_Day_Rule] ([Hg_Change_Of_Day_Rule_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Day] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Day_Hg_Consec_Day_Rule_Id_Hg_Consec_Day_Rule] FOREIGN KEY ([Hg_Consec_Day_Rule_Id]) REFERENCES [CapsPay].[Hg_Consec_Day_Rule] ([Hg_Consec_Day_Rule_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Day] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Day_Hg_Rest_Violation_Rule_Id_Hg_Rest_Violation_Rule] FOREIGN KEY ([Hg_Rest_Violation_Rule_Id]) REFERENCES [CapsPay].[Hg_Rest_Violation_Rule] ([Hg_Rest_Violation_Rule_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Day] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Day_Location_Id_Su_Location] FOREIGN KEY ([Location_Id]) REFERENCES [CapsPay].[Su_Location] ([Location_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Day] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Day_Meal_Penalty_Id_Hg_Meal_Penalty] FOREIGN KEY ([Meal_Penalty_Id]) REFERENCES [CapsPay].[Hg_Meal_Penalty] ([Meal_Penalty_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Day] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Day_Night_Premium_Id_Hg_Night_Premium] FOREIGN KEY ([Night_Premium_Id]) REFERENCES [CapsPay].[Hg_Night_Premium] ([Night_Premium_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Day] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Day_Occupation_Id_Em_Occupation] FOREIGN KEY ([Occupation_Id]) REFERENCES [CapsPay].[Em_Occupation] ([Occupation_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Day] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Day_Ot_Rule_Id_Hg_Ot_Rule] FOREIGN KEY ([Ot_Rule_Id]) REFERENCES [CapsPay].[Hg_Ot_Rule] ([Ot_Rule_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Day] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Day_Project_Location_Id_Cl_Project_Location] FOREIGN KEY ([Project_Location_Id]) REFERENCES [CapsPay].[Cl_Project_Location] ([Project_Location_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Day] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Day_Schedule_Occupation_Id_Hg_Schedule_Occupation] FOREIGN KEY ([Schedule_Occupation_Id]) REFERENCES [CapsPay].[Hg_Schedule_Occupation] ([Schedule_Occupation_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Day] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Day_Timecard_Header_Id_Tc_Timecard_Header] FOREIGN KEY ([Timecard_Header_Id]) REFERENCES [CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Day] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Day_Spread_Of_Hours_Rule_Id_Hg_Spread_Of_Hours_Rule] FOREIGN KEY ([Spread_Of_Hours_Rule_Id]) REFERENCES [CapsPay].[Hg_Spread_Of_Hours_Rule] ([Spread_Of_Hours_Rule_Id])
GO