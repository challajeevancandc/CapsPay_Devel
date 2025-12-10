/*
1) rename default constraints
2) rename primary key constaint
3) rename table
4) create table with primary key constaint and default constaint(no indexes)
5) insert data from backup table joined with temp table on id column
6) verify records count
7) create remaining indexes on the table
8) perform smoke testing
*/

-- 1.) provide a screen shot of below query results before running the script in reespetive instance (Line no 23 to 31)
-- 2.) Run step 1 to 5 in one go (Line no 37 to 807 )
-- 3.) if step 2 is sucess , please run 6 and 7 steps (Line no 815 to 1077 )

/*
1.) provide a screen shot of below query results before running the script in reespetive instance.
*/

SELECT
    YEAR(Updated_On) AS Created_Year,
    Is_Deleted,
    COUNT(*)         AS Record_Counts
FROM
    CapsPay.Tc_Timecard_Day WITH (NOLOCK)
GROUP BY
    YEAR(Updated_On),
    Is_Deleted;

/*
2.) Run step 1 to 5 in one go.
*/

BEGIN TRY

    BEGIN TRAN movetablerecords;

    --1) rename default constraints
    /*
    
    SELECT name, SCHEMA_NAME(schema_id) AS schema_name, type_desc
    FROM sys.objects
    WHERE parent_object_id = (OBJECT_ID('capspay.Tc_Timecard_Day'))
    AND type IN ('TR','SQ','FN','TT','S', 'D', 'IT','SO','F', 'PK','P', 'U', 'TF','UQ','V')
    
    */

    --DF_Tc_Timecard_Day_Rv_Hours
    EXEC sp_rename
        'CapsPay.DF_Tc_Timecard_Day_Rv_Hours',
        'DF_Tc_Timecard_Day_Bkp_Rv_Hours';

    --DF_Tc_Timecard_Day_Rv_Hours_Override
    EXEC sp_rename
        'CapsPay.DF_Tc_Timecard_Day_Rv_Hours_Override',
        'DF_Tc_Timecard_Day_Bkp_Rv_Hours_Override';

    --DF_Tc_Timecard_Day_Sick_Or_Vacation_Hrs
    EXEC sp_rename
        'CapsPay.DF_Tc_Timecard_Day_Sick_Or_Vacation_Hrs',
        'DF_Tc_Timecard_Day_Bkp_Sick_Or_Vacation_Hrs';

    --DF_Tc_Timecard_Day_Unworked_Paid_Hrs
    EXEC sp_rename
        'CapsPay.DF_Tc_Timecard_Day_Unworked_Paid_Hrs',
        'DF_Tc_Timecard_Day_Bkp_Unworked_Paid_Hrs';

    --DF__Tc_Timeca__Is_Di__61DC2DC5
    EXEC sp_rename
        'CapsPay.DF__Tc_Timeca__Is_Di__61DC2DC5',
        'DF__Tc_Timeca__Bkp_Is_Di__61DC2DC5';

    --DF_Tc_Timecard_Day_G_Is_Additional_Spot
    EXEC sp_rename
        'CapsPay.DF_Tc_Timecard_Day_G_Is_Additional_Spot',
        'DF_Tc_Timecard_Day_Bkp_G_Is_Additional_Spot';


    --DF_Tc_Timecard_Day_G_Is_Apply_Grace_Period_1
    EXEC sp_rename
        'CapsPay.DF_Tc_Timecard_Day_G_Is_Apply_Grace_Period_1',
        'DF_Tc_Timecard_Day_Bkp_G_Is_Apply_Grace_Period_1';

    --DF_Tc_Timecard_Day_G_Is_Apply_Grace_Period_2
    EXEC sp_rename
        'CapsPay.DF_Tc_Timecard_Day_G_Is_Apply_Grace_Period_2',
        'DF_Tc_Timecard_Day_Bkp_G_Is_Apply_Grace_Period_2';

    --DF_Tc_Timecard_Day_G_Is_Apply_Wrap_Period
    EXEC sp_rename
        'CapsPay.DF_Tc_Timecard_Day_G_Is_Apply_Wrap_Period',
        'DF_Tc_Timecard_Day_Bkp_G_Is_Apply_Wrap_Period';

    --DF_Tc_Timecard_Day_G_Is_Calc_Prod_Fee
    EXEC sp_rename
        'CapsPay.DF_Tc_Timecard_Day_G_Is_Calc_Prod_Fee',
        'DF_Tc_Timecard_Day_Bkp_G_Is_Calc_Prod_Fee';

    --DF_Tc_Timecard_Day_G_Is_Foreign_Use
    EXEC sp_rename
        'CapsPay.DF_Tc_Timecard_Day_G_Is_Foreign_Use',
        'DF_Tc_Timecard_Day_Bkp_G_Is_Foreign_Use';

    --DF_Tc_Timecard_Day_G_Is_Integration
    EXEC sp_rename
        'CapsPay.DF_Tc_Timecard_Day_G_Is_Integration',
        'DF_Tc_Timecard_Day_Bkp_G_Is_Integration';

    --DF_Tc_Timecard_Day_G_Is_Makeup
    EXEC sp_rename
        'CapsPay.DF_Tc_Timecard_Day_G_Is_Makeup',
        'DF_Tc_Timecard_Day_Bkp_G_Is_Makeup';

    --DF_Tc_Timecard_Day_G_Is_Photodouble
    EXEC sp_rename
        'CapsPay.DF_Tc_Timecard_Day_G_Is_Photodouble',
        'DF_Tc_Timecard_Day_Bkp_G_Is_Photodouble';

    --DF_Tc_Timecard_Day_Is_Hourcard_Day

    EXEC sp_rename
        'CapsPay.DF_Tc_Timecard_Day_Is_Hourcard_Day',
        'DF_Tc_Timecard_Day_Bkp_Is_Hourcard_Day';

    --DF_Tc_Timecard_Day_Ot_Premium_Based_On
    EXEC sp_rename
        'CapsPay.DF_Tc_Timecard_Day_Ot_Premium_Based_On',
        'DF_Tc_Timecard_Day_Bkp_Ot_Premium_Based_On';


    --2) rename primary and Fk key constaint

    /*
    
    SELECT name, SCHEMA_NAME(schema_id) AS schema_name, type_desc,OBJECT_ID
    FROM sys.objects
    WHERE parent_object_id = (OBJECT_ID('capspay.Tc_Timecard_Billing_Fee'))
    AND type IN ('PK');
    
    */

    --FK_Tc_Timecard_Day_Location_Id_Su_Location

    EXEC sp_rename
        'CapsPay.FK_Tc_Timecard_Day_Location_Id_Su_Location',
        'FK_Tc_Timecard_Day_Bkp_Location_Id_Su_Location';

    --FK_Tc_Timecard_Day_Occupation_Id_Em_Occupation

    EXEC sp_rename
        'CapsPay.FK_Tc_Timecard_Day_Occupation_Id_Em_Occupation',
        'FK_Tc_Timecard_Day_Bkp_Occupation_Id_Em_Occupation';

    --FK_Tc_Timecard_Day_Timecard_Header_Id_Tc_Timecard_Header

    EXEC sp_rename
        'CapsPay.FK_Tc_Timecard_Day_Timecard_Header_Id_Tc_Timecard_Header',
        'FK_Tc_Timecard_Day_Bkp_Timecard_Header_Id_Tc_Timecard_Header';

    --FK_Tc_Timecard_Day_Hg_Change_Of_Day_Rule_Id_Hg_Change_Of_Day_Rule

    EXEC sp_rename
        'CapsPay.FK_Tc_Timecard_Day_Hg_Change_Of_Day_Rule_Id_Hg_Change_Of_Day_Rule',
        'FK_Tc_Timecard_Day_Bkp_Hg_Change_Of_Day_Rule_Id_Hg_Change_Of_Day_Rule';

    --FK_Tc_Timecard_Day_Hg_Consec_Day_Rule_Id_Hg_Consec_Day_Rule

    EXEC sp_rename
        'CapsPay.FK_Tc_Timecard_Day_Hg_Consec_Day_Rule_Id_Hg_Consec_Day_Rule',
        'FK_Tc_Timecard_Day_Bkp_Hg_Consec_Day_Rule_Id_Hg_Consec_Day_Rule';

    --FK_Tc_Timecard_Day_Hg_Rest_Violation_Rule_Id_Hg_Rest_Violation_Rule

    EXEC sp_rename
        'CapsPay.FK_Tc_Timecard_Day_Hg_Rest_Violation_Rule_Id_Hg_Rest_Violation_Rule',
        'FK_Tc_Timecard_Day_Bkp_Hg_Rest_Violation_Rule_Id_Hg_Rest_Violation_Rule';

    --FK_Tc_Timecard_Day_Meal_Penalty_Id_Hg_Meal_Penalty

    EXEC sp_rename
        'CapsPay.FK_Tc_Timecard_Day_Meal_Penalty_Id_Hg_Meal_Penalty',
        'FK_Tc_Timecard_Day_Bkp_Meal_Penalty_Id_Hg_Meal_Penalty';

    --FK_Tc_Timecard_Day_Night_Premium_Id_Hg_Night_Premium

    EXEC sp_rename
        'CapsPay.FK_Tc_Timecard_Day_Night_Premium_Id_Hg_Night_Premium',
        'FK_Tc_Timecard_Day_Bkp_Night_Premium_Id_Hg_Night_Premium';

    --FK_Tc_Timecard_Day_Project_Location_Id_Cl_Project_Location

    EXEC sp_rename
        'CapsPay.FK_Tc_Timecard_Day_Project_Location_Id_Cl_Project_Location',
        'FK_Tc_Timecard_Day_Bkp_Project_Location_Id_Cl_Project_Location';

    --FK_Tc_Timecard_Day_Schedule_Occupation_Id_Hg_Schedule_Occupation

    EXEC sp_rename
        'CapsPay.FK_Tc_Timecard_Day_Schedule_Occupation_Id_Hg_Schedule_Occupation',
        'FK_Tc_Timecard_Day_Bkp_Schedule_Occupation_Id_Hg_Schedule_Occupation';

    --FK_Tc_Timecard_Day_Ot_Rule_Id_Hg_Ot_Rule


    EXEC sp_rename
        'CapsPay.FK_Tc_Timecard_Day_Ot_Rule_Id_Hg_Ot_Rule',
        'FK_Tc_Timecard_Day_Bkp_Ot_Rule_Id_Hg_Ot_Rule';

    --FK_Tc_Timecard_Day_Spread_Of_Hours_Rule_Id_Hg_Spread_Of_Hours_Rule

    EXEC sp_rename
        'CapsPay.FK_Tc_Timecard_Day_Spread_Of_Hours_Rule_Id_Hg_Spread_Of_Hours_Rule',
        'FK_Tc_Timecard_Day_Bkp_Spread_Of_Hours_Rule_Id_Hg_Spread_Of_Hours_Rule';


    EXEC sp_rename
        'CapsPay.PK_Tc_Timecard_Day',
        'PK_Tc_Timecard_Day_Bkp';


    --3) rename table

    EXEC sp_rename
        'CapsPay.Tc_Timecard_Day',
        'Tc_Timecard_Day_Bkp';


    --4) create table with primary key constaint and default constaint(no indexes)
    --use schema script from capspay branch( do not create any indexes)

    CREATE TABLE [CapsPay].[Tc_Timecard_Day]
        (
            [Timecard_Day_Id]            [BIGINT]         NOT NULL IDENTITY(5960656, 1)NOT FOR REPLICATION,
            [Timecard_Header_Id]         [BIGINT]         NULL,
            [G_Grid_Index]               [INT]            NULL,
            [Tk1_Val]                    [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk2_Val]                    [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk3_Val]                    [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk4_Val]                    [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk5_Val]                    [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk6_Val]                    [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk7_Val]                    [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk8_Val]                    [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk9_Val]                    [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Tk10_Val]                   [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Location_Id]                [SMALLINT]       NULL,
            [Project_Location_Id]        [INT]            NULL,
            [Client_Prod_Job_Num_Id]     [INT]            NULL,
            [Occupation_Id]              [INT]            NULL,
            [Schedule_Occupation_Id]     [INT]            NULL,
            [G_Date]                     [DATE]           NULL,
            [G_Day_Of_Week]              [INT]            NULL,
            [G_Work_Day_Num]             [INT]            NULL,
            [Work_Status]                [VARCHAR](30)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Pay_Rate]                   [DECIMAL](16, 6) NULL,
            [Hourly_Pay_Rate]            [DECIMAL](16, 6) NULL,
            [Ot_Premium_Based_On]        [DECIMAL](6, 4)  NULL
                CONSTRAINT [DF_Tc_Timecard_Day_Ot_Premium_Based_On]
                    DEFAULT ((0.0000)),
            [Hourly_Ot_Rate]             [DECIMAL](16, 6) NULL,
            [G_Guarantee_Hours]          [DECIMAL](9, 2)  NULL,
            [G_Is_Waive_Mp1]             [BIT]            NULL,
            [G_Is_Waive_Mp2]             [BIT]            NULL,
            [G_Is_Apply_Grace_Period_1]  [BIT]            NULL
                CONSTRAINT [DF_Tc_Timecard_Day_G_Is_Apply_Grace_Period_1]
                    DEFAULT ((0)),
            [G_Is_Apply_Grace_Period_2]  [BIT]            NULL
                CONSTRAINT [DF_Tc_Timecard_Day_G_Is_Apply_Grace_Period_2]
                    DEFAULT ((0)),
            [G_Is_Apply_Wrap_Period]     [BIT]            NULL
                CONSTRAINT [DF_Tc_Timecard_Day_G_Is_Apply_Wrap_Period]
                    DEFAULT ((0)),
            [G_Is_Work]                  [BIT]            NULL,
            [G_Is_On_Prod]               [BIT]            NULL,
            [G_Is_Idle]                  [BIT]            NULL,
            [G_Is_Holiday]               [BIT]            NULL,
            [G_Is_Travel]                [BIT]            NULL,
            [G_Work_Zone]                [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Travel_To_Leave]            [DECIMAL](9, 2)  NULL,
            [Travel_To_Arrive]           [DECIMAL](9, 2)  NULL,
            [G_Unpaid_Travel_Hours_To]   [DECIMAL](9, 2)  NULL,
            [Sag_Makeup_Ward_To_In]      [DECIMAL](9, 2)  NULL,
            [Sag_Makeup_Ward_To_Out]     [DECIMAL](9, 2)  NULL,
            [G_Time_In]                  [DECIMAL](9, 2)  NULL,
            [G_Is_Ndb]                   [BIT]            NULL,
            [G_Is_Half_Day]              [BIT]            NULL,
            [G_Time_Ndb_In]              [DECIMAL](9, 2)  NULL,
            [G_Time_Ndb_Out]             [DECIMAL](9, 2)  NULL,
            [G_Time_M1_Out]              [DECIMAL](9, 2)  NULL,
            [G_Time_M1_In]               [DECIMAL](9, 2)  NULL,
            [G_Is_Walking_M1]            [BIT]            NULL,
            [G_Time_M2_Out]              [DECIMAL](9, 2)  NULL,
            [G_Time_M2_In]               [DECIMAL](9, 2)  NULL,
            [G_Is_Walking_M2]            [BIT]            NULL,
            [G_Time_Set_Dismissal]       [DECIMAL](9, 2)  NULL,
            [G_Time_Out]                 [DECIMAL](9, 2)  NULL,
            [G_Travel_Hours]             [DECIMAL](9, 2)  NULL,
            [G_Unpaid_Travel_Hours_From] [DECIMAL](9, 2)  NULL,
            [Sag_Makeup_Ward_From_In]    [DECIMAL](9, 2)  NULL,
            [Sag_Makeup_Ward_From_Out]   [DECIMAL](9, 2)  NULL,
            [Travel_From_Leave]          [DECIMAL](9, 2)  NULL,
            [Travel_From_Arrive]         [DECIMAL](9, 2)  NULL,
            [Sag_Wardrobe]               [DECIMAL](9, 2)  NULL,
            [Sag_Stunt_Adj]              [DECIMAL](9, 2)  NULL,
            [Sag_Smoke_Pay]              [DECIMAL](9, 2)  NULL,
            [Sag_Wet_Pay]                [DECIMAL](9, 2)  NULL,
            [Sag_Nude_Pay]               [DECIMAL](9, 2)  NULL,
            [OT_rule_name]               [VARCHAR](100)   COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [MP_rule_name]               [VARCHAR](100)   COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [CD_rule_name]               [VARCHAR](100)   COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [RV_rule_name]               [VARCHAR](100)   COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [COD_rule_name]              [VARCHAR](100)   COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Rv_Hours]                   [DECIMAL](4, 2)  NULL
                CONSTRAINT [DF_Tc_Timecard_Day_Rv_Hours]
                    DEFAULT ((0.00)),
            [Rv_Hours_Override]          [DECIMAL](4, 2)  NULL
                CONSTRAINT [DF_Tc_Timecard_Day_Rv_Hours_Override]
                    DEFAULT ((0.00)),
            [NP_rule_name]               [VARCHAR](100)   COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [G_Is_Wet]                   [BIT]            NULL,
            [G_Is_Smoke]                 [BIT]            NULL,
            [G_Is_Dust]                  [BIT]            NULL,
            [G_Is_Snow]                  [BIT]            NULL,
            [G_Is_Wig]                   [BIT]            NULL,
            [G_Is_Makeup]                [BIT]            NULL
                CONSTRAINT [DF_Tc_Timecard_Day_G_Is_Makeup]
                    DEFAULT ((0)),
            [G_Is_Additional_Spot]       [BIT]            NULL
                CONSTRAINT [DF_Tc_Timecard_Day_G_Is_Additional_Spot]
                    DEFAULT ((0)),
            [G_Is_Photodouble]           [BIT]            NULL
                CONSTRAINT [DF_Tc_Timecard_Day_G_Is_Photodouble]
                    DEFAULT ((0)),
            [G_Is_Integration]           [BIT]            NULL
                CONSTRAINT [DF_Tc_Timecard_Day_G_Is_Integration]
                    DEFAULT ((0)),
            [G_Is_Foreign_Use]           [BIT]            NULL
                CONSTRAINT [DF_Tc_Timecard_Day_G_Is_Foreign_Use]
                    DEFAULT ((0)),
            [G_Bump]                     [DECIMAL](9, 2)  NULL,
            [G_Allowance]                [DECIMAL](9, 2)  NULL,
            [G_Other_Adjustment]         [DECIMAL](9, 2)  NULL,
            [G_Stunt_Adjustment]         [DECIMAL](9, 2)  NULL,
            [Is_Day_Ended_In_Gold]       [BIT]            NULL,
            [G_Pension_Hours]            [DECIMAL](9, 2)  NULL,
            [Actual_Unpaid_Travel_Hours] [DECIMAL](9, 2)  NULL,
            [G_Is_Calc_Prod_Fee]         [BIT]            NULL
                CONSTRAINT [DF_Tc_Timecard_Day_G_Is_Calc_Prod_Fee]
                    DEFAULT ((0)),
            [Unworked_Paid_Hrs]          [DECIMAL](9, 2)  NULL
                CONSTRAINT [DF_Tc_Timecard_Day_Unworked_Paid_Hrs]
                    DEFAULT ((0.00)),
            [Is_Wk_Tot_Include_Travel]   [BIT]            NULL,
            [Venue_High_Hours]           [DECIMAL](5, 2)  NULL,
            [Venue_High_Maint]           [DECIMAL](5, 2)  NULL,
            [Venue_Construct_Hours]      [DECIMAL](5, 2)  NULL,
            [Venue_Construct_Maint]      [DECIMAL](5, 2)  NULL,
            [Venue_Rigging_Hours]        [DECIMAL](5, 2)  NULL,
            [Venue_Rigging_Maint]        [DECIMAL](5, 2)  NULL,
            [Venue_Loading_100]          [DECIMAL](5, 2)  NULL,
            [Venue_Loading_150]          [DECIMAL](5, 2)  NULL,
            [Venue_Loading_200]          [DECIMAL](5, 2)  NULL,
            [Is_Truck_Loading_Bump]      [BIT]            NULL,
            [Job_100]                    [DECIMAL](5, 2)  NULL,
            [Job_150]                    [DECIMAL](5, 2)  NULL,
            [Job_200]                    [DECIMAL](5, 2)  NULL,
            [G_Punch_Time_In]            [DECIMAL](9, 2)  NULL,
            [G_Punch_Time_M1_Out]        [DECIMAL](9, 2)  NULL,
            [G_Punch_Time_M1_In]         [DECIMAL](9, 2)  NULL,
            [G_Punch_Time_Out]           [DECIMAL](9, 2)  NULL,
            [Is_Venue_Meal_Paid]         [BIT]            NULL,
            [Venue_Base_Maint_100]       [DECIMAL](5, 2)  NULL,
            [Venue_Base_Maint_150]       [DECIMAL](5, 2)  NULL,
            [Venue_Base_Maint_200]       [DECIMAL](5, 2)  NULL,
            [Worked_1X_Hours]            [DECIMAL](5, 2)  NULL,
            [Worked_All_Hours]           [DECIMAL](5, 2)  NULL,
            [Paid_1X_Hours]              [DECIMAL](5, 2)  NULL,
            [Paid_All_Hours]             [DECIMAL](5, 2)  NULL,
            [Is_Hourcard_Day]            [BIT]            NULL
                CONSTRAINT [DF_Tc_Timecard_Day_Is_Hourcard_Day]
                    DEFAULT ((0)),
            [Is_Deleted]                 [SMALLINT]       NULL,
            [Update_Count]               [INT]            NULL,
            [Updated_On]                 [DATETIME]       NULL,
            [Updated_By]                 [INT]            NULL,
            [Temp_Id]                    [BIGINT]         NULL,
            [Sick_Or_Vacation]           [VARCHAR](20)    COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
            [Sick_Or_Vacation_Hrs]       [DECIMAL](9, 2)  NULL
                CONSTRAINT [DF_Tc_Timecard_Day_Sick_Or_Vacation_Hrs]
                    DEFAULT ('0.00'),
            [Ot_Rule_Id]                 [SMALLINT]       NULL,
            [Meal_Penalty_Id]            [INT]            NULL,
            [Hg_Consec_Day_Rule_Id]      [INT]            NULL,
            [Hg_Change_Of_Day_Rule_Id]   [INT]            NULL,
            [Hg_Rest_Violation_Rule_Id]  [INT]            NULL,
            [Night_Premium_Id]           [INT]            NULL,
            [G_Pension_Gross]            [DECIMAL](9, 2)  NULL,
            [G_Pension_Units]            [DECIMAL](9, 2)  NULL,
            [Is_Disallow_InOut_Times]    [BIT]            NULL
                CONSTRAINT [DF__Tc_Timeca__Is_Di__61DC2DC5]
                    DEFAULT ((0)),
            [Spread_Of_Hours_Rule_Id]    [INT]            NULL,
            [SOH_Rule_Name]              [VARCHAR](100)   COLLATE SQL_Latin1_General_CP1_CI_AS NULL
        ) ON [PRIMARY];


    --5) insert data from backup table joined with temp table on id column
    SET IDENTITY_INSERT CapsPay.Tc_Timecard_Day ON;
    INSERT INTO CapsPay.Tc_Timecard_Day
        (
            Timecard_Day_Id,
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
            SOH_Rule_Name
        )
                SELECT
                    tcd.Timecard_Day_Id,
                    tcd.Timecard_Header_Id,
                    tcd.G_Grid_Index,
                    tcd.Tk1_Val,
                    tcd.Tk2_Val,
                    tcd.Tk3_Val,
                    tcd.Tk4_Val,
                    tcd.Tk5_Val,
                    tcd.Tk6_Val,
                    tcd.Tk7_Val,
                    tcd.Tk8_Val,
                    tcd.Tk9_Val,
                    tcd.Tk10_Val,
                    tcd.Location_Id,
                    tcd.Project_Location_Id,
                    tcd.Client_Prod_Job_Num_Id,
                    tcd.Occupation_Id,
                    tcd.Schedule_Occupation_Id,
                    tcd.G_Date,
                    tcd.G_Day_Of_Week,
                    tcd.G_Work_Day_Num,
                    tcd.Work_Status,
                    tcd.Pay_Rate,
                    tcd.Hourly_Pay_Rate,
                    tcd.Ot_Premium_Based_On,
                    tcd.Hourly_Ot_Rate,
                    tcd.G_Guarantee_Hours,
                    tcd.G_Is_Waive_Mp1,
                    tcd.G_Is_Waive_Mp2,
                    tcd.G_Is_Apply_Grace_Period_1,
                    tcd.G_Is_Apply_Grace_Period_2,
                    tcd.G_Is_Apply_Wrap_Period,
                    tcd.G_Is_Work,
                    tcd.G_Is_On_Prod,
                    tcd.G_Is_Idle,
                    tcd.G_Is_Holiday,
                    tcd.G_Is_Travel,
                    tcd.G_Work_Zone,
                    tcd.Travel_To_Leave,
                    tcd.Travel_To_Arrive,
                    tcd.G_Unpaid_Travel_Hours_To,
                    tcd.Sag_Makeup_Ward_To_In,
                    tcd.Sag_Makeup_Ward_To_Out,
                    tcd.G_Time_In,
                    tcd.G_Is_Ndb,
                    tcd.G_Is_Half_Day,
                    tcd.G_Time_Ndb_In,
                    tcd.G_Time_Ndb_Out,
                    tcd.G_Time_M1_Out,
                    tcd.G_Time_M1_In,
                    tcd.G_Is_Walking_M1,
                    tcd.G_Time_M2_Out,
                    tcd.G_Time_M2_In,
                    tcd.G_Is_Walking_M2,
                    tcd.G_Time_Set_Dismissal,
                    tcd.G_Time_Out,
                    tcd.G_Travel_Hours,
                    tcd.G_Unpaid_Travel_Hours_From,
                    tcd.Sag_Makeup_Ward_From_In,
                    tcd.Sag_Makeup_Ward_From_Out,
                    tcd.Travel_From_Leave,
                    tcd.Travel_From_Arrive,
                    tcd.Sag_Wardrobe,
                    tcd.Sag_Stunt_Adj,
                    tcd.Sag_Smoke_Pay,
                    tcd.Sag_Wet_Pay,
                    tcd.Sag_Nude_Pay,
                    tcd.OT_rule_name,
                    tcd.MP_rule_name,
                    tcd.CD_rule_name,
                    tcd.RV_rule_name,
                    tcd.COD_rule_name,
                    tcd.Rv_Hours,
                    tcd.Rv_Hours_Override,
                    tcd.NP_rule_name,
                    tcd.G_Is_Wet,
                    tcd.G_Is_Smoke,
                    tcd.G_Is_Dust,
                    tcd.G_Is_Snow,
                    tcd.G_Is_Wig,
                    tcd.G_Is_Makeup,
                    tcd.G_Is_Additional_Spot,
                    tcd.G_Is_Photodouble,
                    tcd.G_Is_Integration,
                    tcd.G_Is_Foreign_Use,
                    tcd.G_Bump,
                    tcd.G_Allowance,
                    tcd.G_Other_Adjustment,
                    tcd.G_Stunt_Adjustment,
                    tcd.Is_Day_Ended_In_Gold,
                    tcd.G_Pension_Hours,
                    tcd.Actual_Unpaid_Travel_Hours,
                    tcd.G_Is_Calc_Prod_Fee,
                    tcd.Unworked_Paid_Hrs,
                    tcd.Is_Wk_Tot_Include_Travel,
                    tcd.Venue_High_Hours,
                    tcd.Venue_High_Maint,
                    tcd.Venue_Construct_Hours,
                    tcd.Venue_Construct_Maint,
                    tcd.Venue_Rigging_Hours,
                    tcd.Venue_Rigging_Maint,
                    tcd.Venue_Loading_100,
                    tcd.Venue_Loading_150,
                    tcd.Venue_Loading_200,
                    tcd.Is_Truck_Loading_Bump,
                    tcd.Job_100,
                    tcd.Job_150,
                    tcd.Job_200,
                    tcd.G_Punch_Time_In,
                    tcd.G_Punch_Time_M1_Out,
                    tcd.G_Punch_Time_M1_In,
                    tcd.G_Punch_Time_Out,
                    tcd.Is_Venue_Meal_Paid,
                    tcd.Venue_Base_Maint_100,
                    tcd.Venue_Base_Maint_150,
                    tcd.Venue_Base_Maint_200,
                    tcd.Worked_1X_Hours,
                    tcd.Worked_All_Hours,
                    tcd.Paid_1X_Hours,
                    tcd.Paid_All_Hours,
                    tcd.Is_Hourcard_Day,
                    tcd.Is_Deleted,
                    tcd.Update_Count,
                    tcd.Updated_On,
                    tcd.Updated_By,
                    tcd.Temp_Id,
                    tcd.Sick_Or_Vacation,
                    tcd.Sick_Or_Vacation_Hrs,
                    tcd.Ot_Rule_Id,
                    tcd.Meal_Penalty_Id,
                    tcd.Hg_Consec_Day_Rule_Id,
                    tcd.Hg_Change_Of_Day_Rule_Id,
                    tcd.Hg_Rest_Violation_Rule_Id,
                    tcd.Night_Premium_Id,
                    tcd.G_Pension_Gross,
                    tcd.G_Pension_Units,
                    tcd.Is_Disallow_InOut_Times,
                    tcd.Spread_Of_Hours_Rule_Id,
                    tcd.SOH_Rule_Name
                FROM
                    CapsPay.Tc_Timecard_Day_Bkp tcd WITH (NOLOCK)
                WHERE
                    (
                        ISNULL(tcd.Is_Deleted, 0) <> 1
                        OR
                            (
                                ISNULL(tcd.Is_Deleted, 0) = 1
                                AND tcd.Updated_On >= DATEADD(YEAR, -1, GETDATE())
                            )
                    );

    SET IDENTITY_INSERT CapsPay.Tc_Timecard_Day OFF;

    COMMIT TRAN movetablerecords;
END TRY
BEGIN CATCH

    ROLLBACK TRAN movetablerecords;

    DECLARE @ErrorMessage NVARCHAR(4000);
    DECLARE @ErrorSeverity INT;
    DECLARE @ErrorState INT;

    SET @ErrorMessage
        = CONCAT(
                    'Error occured in procedure ', ISNULL(ERROR_PROCEDURE(), 'no sproc'), ' at line number ',
                    ISNULL(ERROR_LINE(), '0'), ' and error message is ', ERROR_MESSAGE()
                );
    SET @ErrorSeverity = ERROR_SEVERITY();
    SET @ErrorState = ERROR_STATE();

    RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);

END CATCH;

/*
3.) if step 2 is sucess , please run 6 and 7 steps.
*/

--6) verify records count

SELECT
    'query1' AS queryType,
    CASE
        WHEN Is_Deleted = 1
             AND Updated_On < DATEADD(YEAR, -1, GETDATE())
            THEN
            'No'
        ELSE
            'Yes'
    END      AS Records_Qualified_To_Move,
    COUNT(*) AS Records_Count
FROM
    CapsPay.Tc_Timecard_Day_Bkp WITH (NOLOCK)
GROUP BY
    CASE
        WHEN Is_Deleted = 1
             AND Updated_On < DATEADD(YEAR, -1, GETDATE())
            THEN
            'No'
        ELSE
            'Yes'
    END
UNION ALL
SELECT
    'query2' AS queryType,
    'Moved Records',
    COUNT(*)
FROM
    CapsPay.Tc_Timecard_Day WITH (NOLOCK);

--7) creating constraints 

ALTER TABLE [CapsPay].[Tc_Timecard_Day]
    ADD
        CONSTRAINT [PK_Tc_Timecard_Day]
        PRIMARY KEY CLUSTERED ([Timecard_Day_Id]) ON [PRIMARY];

    ALTER TABLE [CapsPay].[Tc_Timecard_Day] WITH NOCHECK
    ADD
        CONSTRAINT [FK_Tc_Timecard_Day_Hg_Change_Of_Day_Rule_Id_Hg_Change_Of_Day_Rule]
        FOREIGN KEY ([Hg_Change_Of_Day_Rule_Id])
        REFERENCES [CapsPay].[Hg_Change_Of_Day_Rule] ([Hg_Change_Of_Day_Rule_Id]);

    ALTER TABLE [CapsPay].[Tc_Timecard_Day] WITH NOCHECK
    ADD
        CONSTRAINT [FK_Tc_Timecard_Day_Hg_Consec_Day_Rule_Id_Hg_Consec_Day_Rule]
        FOREIGN KEY ([Hg_Consec_Day_Rule_Id])
        REFERENCES [CapsPay].[Hg_Consec_Day_Rule] ([Hg_Consec_Day_Rule_Id]);

    ALTER TABLE [CapsPay].[Tc_Timecard_Day] WITH NOCHECK
    ADD
        CONSTRAINT [FK_Tc_Timecard_Day_Hg_Rest_Violation_Rule_Id_Hg_Rest_Violation_Rule]
        FOREIGN KEY ([Hg_Rest_Violation_Rule_Id])
        REFERENCES [CapsPay].[Hg_Rest_Violation_Rule] ([Hg_Rest_Violation_Rule_Id]);

    ALTER TABLE [CapsPay].[Tc_Timecard_Day] WITH NOCHECK
    ADD
        CONSTRAINT [FK_Tc_Timecard_Day_Location_Id_Su_Location]
        FOREIGN KEY ([Location_Id])
        REFERENCES [CapsPay].[Su_Location] ([Location_Id]);

    ALTER TABLE [CapsPay].[Tc_Timecard_Day] WITH NOCHECK
    ADD
        CONSTRAINT [FK_Tc_Timecard_Day_Meal_Penalty_Id_Hg_Meal_Penalty]
        FOREIGN KEY ([Meal_Penalty_Id])
        REFERENCES [CapsPay].[Hg_Meal_Penalty] ([Meal_Penalty_Id]);

    ALTER TABLE [CapsPay].[Tc_Timecard_Day] WITH NOCHECK
    ADD
        CONSTRAINT [FK_Tc_Timecard_Day_Night_Premium_Id_Hg_Night_Premium]
        FOREIGN KEY ([Night_Premium_Id])
        REFERENCES [CapsPay].[Hg_Night_Premium] ([Night_Premium_Id]);

    ALTER TABLE [CapsPay].[Tc_Timecard_Day] WITH NOCHECK
    ADD
        CONSTRAINT [FK_Tc_Timecard_Day_Occupation_Id_Em_Occupation]
        FOREIGN KEY ([Occupation_Id])
        REFERENCES [CapsPay].[Em_Occupation] ([Occupation_Id]);

    ALTER TABLE [CapsPay].[Tc_Timecard_Day] WITH NOCHECK
    ADD
        CONSTRAINT [FK_Tc_Timecard_Day_Ot_Rule_Id_Hg_Ot_Rule]
        FOREIGN KEY ([Ot_Rule_Id])
        REFERENCES [CapsPay].[Hg_Ot_Rule] ([Ot_Rule_Id]);

    ALTER TABLE [CapsPay].[Tc_Timecard_Day] WITH NOCHECK
    ADD
        CONSTRAINT [FK_Tc_Timecard_Day_Project_Location_Id_Cl_Project_Location]
        FOREIGN KEY ([Project_Location_Id])
        REFERENCES [CapsPay].[Cl_Project_Location] ([Project_Location_Id]);

    ALTER TABLE [CapsPay].[Tc_Timecard_Day] WITH NOCHECK
    ADD
        CONSTRAINT [FK_Tc_Timecard_Day_Schedule_Occupation_Id_Hg_Schedule_Occupation]
        FOREIGN KEY ([Schedule_Occupation_Id])
        REFERENCES [CapsPay].[Hg_Schedule_Occupation] ([Schedule_Occupation_Id]);

    ALTER TABLE [CapsPay].[Tc_Timecard_Day] WITH NOCHECK
    ADD
        CONSTRAINT [FK_Tc_Timecard_Day_Timecard_Header_Id_Tc_Timecard_Header]
        FOREIGN KEY ([Timecard_Header_Id])
        REFERENCES [CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Id]);

    ALTER TABLE [CapsPay].[Tc_Timecard_Day] WITH NOCHECK
    ADD
        CONSTRAINT [FK_Tc_Timecard_Day_Spread_Of_Hours_Rule_Id_Hg_Spread_Of_Hours_Rule]
        FOREIGN KEY ([Spread_Of_Hours_Rule_Id])
        REFERENCES [CapsPay].[Hg_Spread_Of_Hours_Rule] ([Spread_Of_Hours_Rule_Id]);


--8) create remaining indexes on the table
--make sure enable SORT_IN_TEMPDB = ON and ONLINE = ON

CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Day_Is_Deleted]
    ON [CapsPay].[Tc_Timecard_Day] ([Is_Deleted])
    INCLUDE
    ([Client_Prod_Job_Num_Id],
     [G_Date],
     [Hourly_Ot_Rate],
     [Hourly_Pay_Rate],
     [Location_Id],
     [Occupation_Id],
     [Pay_Rate],
     [Project_Location_Id],
     [Schedule_Occupation_Id],
     [Temp_Id],
     [Timecard_Day_Id],
     [Timecard_Header_Id],
     [Tk1_Val],
     [Tk10_Val],
     [Tk2_Val],
     [Tk3_Val],
     [Tk4_Val],
     [Tk5_Val],
     [Tk6_Val],
     [Tk7_Val],
     [Tk8_Val],
     [Tk9_Val],
     [Updated_On]
    )
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Day_Is_Deleted_Temp_Id]
    ON [CapsPay].[Tc_Timecard_Day] ([Is_Deleted], [Temp_Id])
    INCLUDE ([Timecard_Day_Id])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Day_Is_Deleted_Project_Location_Id]
    ON [CapsPay].[Tc_Timecard_Day] ([Project_Location_Id], [Is_Deleted])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Day_Schedule_Occupation_Id_Is_Deleted]
    ON [CapsPay].[Tc_Timecard_Day] ([Schedule_Occupation_Id], [Is_Deleted])
    INCLUDE ([Timecard_Header_Id])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Day_Timecard_Header_Id_Is_Deleted]
    ON [CapsPay].[Tc_Timecard_Day] ([Timecard_Header_Id], [Is_Deleted])
    INCLUDE
    ([Actual_Unpaid_Travel_Hours],
     [CD_rule_name],
     [Client_Prod_Job_Num_Id],
     [COD_rule_name],
     [G_Allowance],
     [G_Bump],
     [G_Date],
     [G_Day_Of_Week],
     [G_Grid_Index],
     [G_Guarantee_Hours],
     [G_Is_Additional_Spot],
     [G_Is_Apply_Grace_Period_1],
     [G_Is_Apply_Grace_Period_2],
     [G_Is_Apply_Wrap_Period],
     [G_Is_Dust],
     [G_Is_Foreign_Use],
     [G_Is_Half_Day],
     [G_Is_Holiday],
     [G_Is_Idle],
     [G_Is_Integration],
     [G_Is_Makeup],
     [G_Is_Ndb],
     [G_Is_On_Prod],
     [G_Is_Photodouble],
     [G_Is_Smoke],
     [G_Is_Snow],
     [G_Is_Travel],
     [G_Is_Waive_Mp1],
     [G_Is_Waive_Mp2],
     [G_Is_Walking_M1],
     [G_Is_Walking_M2],
     [G_Is_Wet],
     [G_Is_Wig],
     [G_Is_Work],
     [G_Other_Adjustment],
     [G_Pension_Hours],
     [G_Punch_Time_In],
     [G_Punch_Time_M1_In],
     [G_Punch_Time_M1_Out],
     [G_Punch_Time_Out],
     [G_Stunt_Adjustment],
     [G_Time_In],
     [G_Time_M1_In],
     [G_Time_M1_Out],
     [G_Time_M2_In],
     [G_Time_M2_Out],
     [G_Time_Ndb_In],
     [G_Time_Ndb_Out],
     [G_Time_Out],
     [G_Time_Set_Dismissal],
     [G_Travel_Hours],
     [G_Unpaid_Travel_Hours_From],
     [G_Unpaid_Travel_Hours_To],
     [G_Work_Day_Num],
     [G_Work_Zone],
     [Hg_Change_Of_Day_Rule_Id],
     [Hg_Consec_Day_Rule_Id],
     [Hg_Rest_Violation_Rule_Id],
     [Hourly_Ot_Rate],
     [Hourly_Pay_Rate],
     [Is_Day_Ended_In_Gold],
     [Is_Venue_Meal_Paid],
     [Is_Wk_Tot_Include_Travel],
     [Job_100],
     [Job_150],
     [Job_200],
     [Location_Id],
     [Meal_Penalty_Id],
     [MP_rule_name],
     [Night_Premium_Id],
     [NP_rule_name],
     [Occupation_Id],
     [Ot_Premium_Based_On],
     [Ot_Rule_Id],
     [OT_rule_name],
     [Paid_1X_Hours],
     [Paid_All_Hours],
     [Pay_Rate],
     [Project_Location_Id],
     [Rv_Hours],
     [Rv_Hours_Override],
     [RV_rule_name],
     [Sag_Makeup_Ward_From_In],
     [Sag_Makeup_Ward_From_Out],
     [Sag_Makeup_Ward_To_In],
     [Sag_Makeup_Ward_To_Out],
     [Sag_Nude_Pay],
     [Sag_Smoke_Pay],
     [Sag_Stunt_Adj],
     [Sag_Wardrobe],
     [Sag_Wet_Pay],
     [Schedule_Occupation_Id],
     [Sick_Or_Vacation],
     [Sick_Or_Vacation_Hrs],
     [Tk1_Val],
     [Tk10_Val],
     [Tk2_Val],
     [Tk3_Val],
     [Tk4_Val],
     [Tk5_Val],
     [Tk6_Val],
     [Tk7_Val],
     [Tk8_Val],
     [Tk9_Val],
     [Travel_From_Arrive],
     [Travel_From_Leave],
     [Travel_To_Arrive],
     [Travel_To_Leave],
     [Unworked_Paid_Hrs],
     [Update_Count],
     [Updated_By],
     [Updated_On],
     [Venue_Base_Maint_100],
     [Venue_Base_Maint_150],
     [Venue_Base_Maint_200],
     [Venue_Construct_Hours],
     [Venue_Construct_Maint],
     [Venue_High_Hours],
     [Venue_High_Maint],
     [Venue_Loading_100],
     [Venue_Loading_150],
     [Venue_Loading_200],
     [Venue_Rigging_Hours],
     [Venue_Rigging_Maint],
     [Work_Status],
     [Worked_1X_Hours],
     [Worked_All_Hours]
    )
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Day_Is_Deleted_Work_Status]
    ON [CapsPay].[Tc_Timecard_Day] ([Is_Deleted])
    INCLUDE ([Timecard_Header_Id], [Work_Status])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Day_Is_Deleted_G_Time_In]
    ON [CapsPay].[Tc_Timecard_Day] ([Is_Deleted])
    INCLUDE
    ([Timecard_Header_Id],
     [G_Date],
     [G_Time_In],
     [G_Time_M1_Out],
     [G_Time_M1_In],
     [G_Time_M2_Out],
     [G_Time_M2_In],
     [G_Time_Out]
    )
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Day_Is_Deleted_G_Date]
    ON [CapsPay].[Tc_Timecard_Day] ([Is_Deleted], [G_Date])
    WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF,
          DROP_EXISTING = OFF, ONLINE = ON, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON,
          OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
         )
    ON [PRIMARY];
GO

-- rollback plan

/*
	DROP TABLE [CapsPay].[Tc_Timecard_Day]

    --3) rename table

    EXEC sp_rename       
        'CapsPay.Tc_Timecard_Day_Bkp',
		 'Tc_Timecard_Day';

--DF_Tc_Timecard_Day_Rv_Hours
    EXEC sp_rename        
        'CapsPay.DF_Tc_Timecard_Day_Bkp_Rv_Hours',
		'DF_Tc_Timecard_Day_Rv_Hours';

    --DF_Tc_Timecard_Day_Rv_Hours_Override
    EXEC sp_rename
        'CapsPay.DF_Tc_Timecard_Day_Bkp_Rv_Hours_Override',
		'DF_Tc_Timecard_Day_Rv_Hours_Override';

    --DF_Tc_Timecard_Day_Sick_Or_Vacation_Hrs
    EXEC sp_rename       
        'CapsPay.DF_Tc_Timecard_Day_Bkp_Sick_Or_Vacation_Hrs',
		'DF_Tc_Timecard_Day_Sick_Or_Vacation_Hrs';

    --DF_Tc_Timecard_Day_Unworked_Paid_Hrs
    EXEC sp_rename        
        'CapsPay.DF_Tc_Timecard_Day_Bkp_Unworked_Paid_Hrs',
		'DF_Tc_Timecard_Day_Unworked_Paid_Hrs';

    --DF__Tc_Timeca__Is_Di__61DC2DC5
    EXEC sp_rename        
        'CapsPay.DF__Tc_Timeca__Bkp_Is_Di__61DC2DC5',
		'DF__Tc_Timeca__Is_Di__61DC2DC5';

    --DF_Tc_Timecard_Day_G_Is_Additional_Spot
    EXEC sp_rename
        
        'CapsPay.DF_Tc_Timecard_Day_Bkp_G_Is_Additional_Spot',
		'DF_Tc_Timecard_Day_G_Is_Additional_Spot';


    --DF_Tc_Timecard_Day_G_Is_Apply_Grace_Period_1
    EXEC sp_rename
       
        'CapsPay.DF_Tc_Timecard_Day_Bkp_G_Is_Apply_Grace_Period_1',
		 'DF_Tc_Timecard_Day_G_Is_Apply_Grace_Period_1';

    --DF_Tc_Timecard_Day_G_Is_Apply_Grace_Period_2
    EXEC sp_rename
       
        'CapsPay.DF_Tc_Timecard_Day_Bkp_G_Is_Apply_Grace_Period_2',
		 'DF_Tc_Timecard_Day_G_Is_Apply_Grace_Period_2';

    --DF_Tc_Timecard_Day_G_Is_Apply_Wrap_Period
    EXEC sp_rename
        
        'CapsPay.DF_Tc_Timecard_Day_Bkp_G_Is_Apply_Wrap_Period',
		'DF_Tc_Timecard_Day_G_Is_Apply_Wrap_Period';

    --DF_Tc_Timecard_Day_G_Is_Calc_Prod_Fee
    EXEC sp_rename
        
        'CapsPay.DF_Tc_Timecard_Day_Bkp_G_Is_Calc_Prod_Fee',
		'DF_Tc_Timecard_Day_G_Is_Calc_Prod_Fee';

    --DF_Tc_Timecard_Day_G_Is_Foreign_Use
    EXEC sp_rename
        
        'CapsPay.DF_Tc_Timecard_Day_Bkp_G_Is_Foreign_Use'
		,'DF_Tc_Timecard_Day_G_Is_Foreign_Use';

    --DF_Tc_Timecard_Day_G_Is_Integration
    EXEC sp_rename
        
        'CapsPay.CapsPay.DF_Tc_Timecard_Day_Bkp_G_Is_Integration',
		'DF_Tc_Timecard_Day_G_Is_Integration';

    --DF_Tc_Timecard_Day_G_Is_Makeup
    EXEC sp_rename
        
        'CapsPay.DF_Tc_Timecard_Day_Bkp_G_Is_Makeup',
		'DF_Tc_Timecard_Day_G_Is_Makeup';

    --DF_Tc_Timecard_Day_G_Is_Photodouble
    EXEC sp_rename
        
        'CapsPay.DF_Tc_Timecard_Day_Bkp_G_Is_Photodouble',
		'DF_Tc_Timecard_Day_G_Is_Photodouble';

    --DF_Tc_Timecard_Day_Is_Hourcard_Day

    EXEC sp_rename
        
        'CapsPay.DF_Tc_Timecard_Day_Bkp_Is_Hourcard_Day',
		'DF_Tc_Timecard_Day_Is_Hourcard_Day';

    --DF_Tc_Timecard_Day_Ot_Premium_Based_On
    EXEC sp_rename
        
        'CapsPay.DF_Tc_Timecard_Day_Bkp_Ot_Premium_Based_On',
		'DF_Tc_Timecard_Day_Ot_Premium_Based_On';


    --2) rename primary and Fk key constaint


    --FK_Tc_Timecard_Day_Location_Id_Su_Location

    EXEC sp_rename
        
        'CapsPay.FK_Tc_Timecard_Day_Bkp_Location_Id_Su_Location',
		'FK_Tc_Timecard_Day_Location_Id_Su_Location';

    --FK_Tc_Timecard_Day_Occupation_Id_Em_Occupation

    EXEC sp_rename
        
        'CapsPay.FK_Tc_Timecard_Day_Bkp_Occupation_Id_Em_Occupation',
		'FK_Tc_Timecard_Day_Occupation_Id_Em_Occupation';

    --FK_Tc_Timecard_Day_Timecard_Header_Id_Tc_Timecard_Header

    EXEC sp_rename
       
        'CapsPay.FK_Tc_Timecard_Day_Bkp_Timecard_Header_Id_Tc_Timecard_Header',
		 'FK_Tc_Timecard_Day_Timecard_Header_Id_Tc_Timecard_Header';

    --FK_Tc_Timecard_Day_Hg_Change_Of_Day_Rule_Id_Hg_Change_Of_Day_Rule

    EXEC sp_rename
       
        'CapsPay.FK_Tc_Timecard_Day_Bkp_Hg_Change_Of_Day_Rule_Id_Hg_Change_Of_Day_Rule',
		 'FK_Tc_Timecard_Day_Hg_Change_Of_Day_Rule_Id_Hg_Change_Of_Day_Rule';

    --FK_Tc_Timecard_Day_Hg_Consec_Day_Rule_Id_Hg_Consec_Day_Rule

    EXEC sp_rename
        
        'CapsPay.FK_Tc_Timecard_Day_Bkp_Hg_Consec_Day_Rule_Id_Hg_Consec_Day_Rule',
		'FK_Tc_Timecard_Day_Hg_Consec_Day_Rule_Id_Hg_Consec_Day_Rule';

    --FK_Tc_Timecard_Day_Hg_Rest_Violation_Rule_Id_Hg_Rest_Violation_Rule

    EXEC sp_rename
       
        'CapsPay.FK_Tc_Timecard_Day_Bkp_Hg_Rest_Violation_Rule_Id_Hg_Rest_Violation_Rule',
		 'FK_Tc_Timecard_Day_Hg_Rest_Violation_Rule_Id_Hg_Rest_Violation_Rule';

    --FK_Tc_Timecard_Day_Meal_Penalty_Id_Hg_Meal_Penalty

    EXEC sp_rename
        
        'CapsPay.FK_Tc_Timecard_Day_Bkp_Meal_Penalty_Id_Hg_Meal_Penalty',
		'FK_Tc_Timecard_Day_Meal_Penalty_Id_Hg_Meal_Penalty';

    --FK_Tc_Timecard_Day_Night_Premium_Id_Hg_Night_Premium

    EXEC sp_rename
       
        'CapsPay.FK_Tc_Timecard_Day_Bkp_Night_Premium_Id_Hg_Night_Premium',
		 'FK_Tc_Timecard_Day_Night_Premium_Id_Hg_Night_Premium';

    --FK_Tc_Timecard_Day_Project_Location_Id_Cl_Project_Location

    EXEC sp_rename
        
        'CapsPay.FK_Tc_Timecard_Day_Bkp_Project_Location_Id_Cl_Project_Location',
		'FK_Tc_Timecard_Day_Project_Location_Id_Cl_Project_Location';

    --FK_Tc_Timecard_Day_Schedule_Occupation_Id_Hg_Schedule_Occupation

    EXEC sp_rename
       
        'CapsPay.FK_Tc_Timecard_Day_Bkp_Schedule_Occupation_Id_Hg_Schedule_Occupation',
		 'FK_Tc_Timecard_Day_Schedule_Occupation_Id_Hg_Schedule_Occupation';

    --FK_Tc_Timecard_Day_Ot_Rule_Id_Hg_Ot_Rule


    EXEC sp_rename
        
        'CapsPay.FK_Tc_Timecard_Day_Bkp_Ot_Rule_Id_Hg_Ot_Rule',
		'FK_Tc_Timecard_Day_Ot_Rule_Id_Hg_Ot_Rule';

    --FK_Tc_Timecard_Day_Spread_Of_Hours_Rule_Id_Hg_Spread_Of_Hours_Rule

    EXEC sp_rename
        
        'CapsPay.FK_Tc_Timecard_Day_Bkp_Spread_Of_Hours_Rule_Id_Hg_Spread_Of_Hours_Rule',
		'FK_Tc_Timecard_Day_Spread_Of_Hours_Rule_Id_Hg_Spread_Of_Hours_Rule';


    EXEC sp_rename
       
        'CapsPay.PK_Tc_Timecard_Day_Bkp',
		 'PK_Tc_Timecard_Day';


*/


