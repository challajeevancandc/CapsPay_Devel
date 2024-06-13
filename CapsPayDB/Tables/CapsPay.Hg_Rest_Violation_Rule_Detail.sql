CREATE TABLE [CapsPay].[Hg_Rest_Violation_Rule_Detail]
(
[Hg_Rest_Violation_Rule_Detail_Id] [int] NOT NULL IDENTITY(117, 1) NOT FOR REPLICATION,
[Hg_Rest_Violation_Rule_Id] [int] NULL,
[Band_1_Daily] [decimal] (4, 2) NULL,
[Interval] [int] NULL,
[Band_2_Daily] [decimal] (4, 2) NULL,
[Band_3_Daily] [decimal] (4, 2) NULL,
[Rule_1_Payment_Daily] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Rule_1_Duration_Daily] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Rule_2_Payment_Daily] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Rule_2_Duration_Daily] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Rule_3_Payment_Daily] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Rule_3_Duration_Daily] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Weekly_Day1_Start_Time] [decimal] (4, 2) NULL,
[Weekly_5Day_Payment_Band1] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Weekly_5Day_Duration_Band1] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Weekly_5Day_Weekend_Len_Band1] [decimal] (4, 2) NULL,
[Weekly_5Day_Payment_Band2] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Weekly_5Day_Duration_Band2] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Weekly_5Day_Weekend_Len_Band2] [decimal] (4, 2) NULL,
[Weekly_6Day_Payment] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Weekly_6Day_Duration] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Weekly_6Day_Weekend_Len] [decimal] (4, 2) NULL,
[Weekly_7Day_Payment] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Weekly_7Day_Duration] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Weekly_7Day_Weekend_Len] [decimal] (4, 2) NULL,
[Rv_Total_Cap] [decimal] (9, 2) NULL,
[Rv_Multiplier_Cap] [int] NULL,
[Am_Adjustment_Hrs] [decimal] (9, 2) NULL CONSTRAINT [DF_Hg_Rest_Violation_Rule_Detail_Am_Adjustment_Hrs] DEFAULT ((0.00)),
[Pm_Adjustment_Hrs] [decimal] (9, 2) NULL CONSTRAINT [DF_Hg_Rest_Violation_Rule_Detail_Pm_Adjustment_Hrs] DEFAULT ((0.00)),
[Is_Portal_To_Portal] [bit] NULL,
[Is_Multi_Band] [bit] NULL CONSTRAINT [DF_Hg_Rest_Violation_Rule_Detail_Is_Multi_Band] DEFAULT ((0)),
[Is_Incl_Travel_Am] [bit] NULL CONSTRAINT [DF_Hg_Rest_Violation_Rule_Detail_Is_Incl_Travel_Am] DEFAULT ((0)),
[Is_Incl_Travel_Pm] [bit] NULL CONSTRAINT [DF_Hg_Rest_Violation_Rule_Detail_Is_Incl_Travel_Pm] DEFAULT ((0)),
[Is_Incl_Mkup_Am] [bit] NULL CONSTRAINT [DF_Hg_Rest_Violation_Rule_Detail_Incl_Mkup_Am] DEFAULT ((0)),
[Is_Incl_Mkup_Pm] [bit] NULL CONSTRAINT [DF_Hg_Rest_Violation_Rule_Detail_Incl_Mkup_Pm] DEFAULT ((0)),
[Is_Allow_Overrides] [bit] NULL CONSTRAINT [DF_Hg_Rest_Violation_Rule_Detail_Is_Allow_Overrides] DEFAULT ((0)),
[Is_Calc_On_Elapsed] [bit] NULL CONSTRAINT [DF_Hg_Rest_Violation_Rule_Detail_Is_Calc_On_Elapsed] DEFAULT ((0)),
[Effective_Date] [date] NULL,
[Is_Deleted] [bit] NULL,
[Flat1] [DECIMAL](9, 2) NULL,
[Flat2] [DECIMAL](9, 2) NULL,
[Flat3] [DECIMAL](9, 2) NULL,
[Weekly_Flat1] [DECIMAL](9, 2) NULL,
[Weekly_Flat2] [DECIMAL](9, 2) NULL,
[Weekly_Flat3] [DECIMAL](9, 2) NULL,
[Weekly_Flat4] [DECIMAL](9, 2) NULL,
[Is_Interval1] [BIT] NOT NULL DEFAULT ((0)), 
[Is_Interval2] [BIT] NOT NULL DEFAULT ((0)),
[Is_Interval3] [BIT] NOT NULL DEFAULT ((0)),
[Interval1] [INT] NULL,
[Interval2] [INT] NULL,
[Interval3] [INT] NULL,
[RestPeriod1] [DECIMAL](9, 2) NULL,
[RestPeriod2] [DECIMAL](9, 2) NULL,
[RestPeriod3] [DECIMAL](9, 2) NULL,
[Weekly_5Day1_Penalty_Duration] [varchar] (10) NULL,
[Weekly_5Day2_Penalty_Duration] [varchar] (10) NULL,
[Weekly_6Day_Penalty_Duration] [varchar] (10) NULL,
[Weekly_7Day_Penalty_Duration] [varchar] (10) NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Hg_Rest_Violation_Rule_Detail] PRIMARY KEY CLUSTERED
(
	[Hg_Rest_Violation_Rule_Detail_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Hg_Rest_Violation_Rule_Detail]
ON [CapsPay].[Hg_Rest_Violation_Rule_Detail]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Hg_Rest_Violation_Rule_Detail
    (
        Hg_Rest_Violation_Rule_Detail_Id,
        Hg_Rest_Violation_Rule_Id,
        Band_1_Daily,
        Interval,
        Band_2_Daily,
        Band_3_Daily,
        Rule_1_Payment_Daily,
        Rule_1_Duration_Daily,
        Rule_2_Payment_Daily,
        Rule_2_Duration_Daily,
        Rule_3_Payment_Daily,
        Rule_3_Duration_Daily,
        Weekly_Day1_Start_Time,
        Weekly_5Day_Payment_Band1,
        Weekly_5Day_Duration_Band1,
        Weekly_5Day_Weekend_Len_Band1,
        Weekly_5Day_Payment_Band2,
        Weekly_5Day_Duration_Band2,
        Weekly_5Day_Weekend_Len_Band2,
        Weekly_6Day_Payment,
        Weekly_6Day_Duration,
        Weekly_6Day_Weekend_Len,
        Weekly_7Day_Payment,
        Weekly_7Day_Duration,
        Weekly_7Day_Weekend_Len,
        Rv_Total_Cap,
        Rv_Multiplier_Cap,
        Am_Adjustment_Hrs,
        Pm_Adjustment_Hrs,
        Is_Portal_To_Portal,
        Is_Multi_Band,
        Is_Incl_Travel_Am,
        Is_Incl_Travel_Pm,
        Is_Incl_Mkup_Am,
        Is_Incl_Mkup_Pm,
        Is_Allow_Overrides,
        Is_Calc_On_Elapsed,
        Effective_Date,
        Is_Deleted,
        Flat1,
        Flat2,
        Flat3,
        Weekly_Flat1,
        Weekly_Flat2,
        Weekly_Flat3,
        Weekly_Flat4,
        Is_Interval1,
        Is_Interval2,
        Is_Interval3,
        Interval1,
        Interval2,
        Interval3,
        RestPeriod1,
        RestPeriod2,
        RestPeriod3,
        Weekly_5Day1_Penalty_Duration,
        Weekly_5Day2_Penalty_Duration,
        Weekly_6Day_Penalty_Duration,
        Weekly_7Day_Penalty_Duration
    )
    SELECT dd.Hg_Rest_Violation_Rule_Detail_Id,
           dd.Hg_Rest_Violation_Rule_Id,
           dd.Band_1_Daily,
           dd.Interval,
           dd.Band_2_Daily,
           dd.Band_3_Daily,
           dd.Rule_1_Payment_Daily,
           dd.Rule_1_Duration_Daily,
           dd.Rule_2_Payment_Daily,
           dd.Rule_2_Duration_Daily,
           dd.Rule_3_Payment_Daily,
           dd.Rule_3_Duration_Daily,
           dd.Weekly_Day1_Start_Time,
           dd.Weekly_5Day_Payment_Band1,
           dd.Weekly_5Day_Duration_Band1,
           dd.Weekly_5Day_Weekend_Len_Band1,
           dd.Weekly_5Day_Payment_Band2,
           dd.Weekly_5Day_Duration_Band2,
           dd.Weekly_5Day_Weekend_Len_Band2,
           dd.Weekly_6Day_Payment,
           dd.Weekly_6Day_Duration,
           dd.Weekly_6Day_Weekend_Len,
           dd.Weekly_7Day_Payment,
           dd.Weekly_7Day_Duration,
           dd.Weekly_7Day_Weekend_Len,
           dd.Rv_Total_Cap,
           dd.Rv_Multiplier_Cap,
           dd.Am_Adjustment_Hrs,
           dd.Pm_Adjustment_Hrs,
           dd.Is_Portal_To_Portal,
           dd.Is_Multi_Band,
           dd.Is_Incl_Travel_Am,
           dd.Is_Incl_Travel_Pm,
           dd.Is_Incl_Mkup_Am,
           dd.Is_Incl_Mkup_Pm,
           dd.Is_Allow_Overrides,
           dd.Is_Calc_On_Elapsed,
           dd.Effective_Date,
           dd.Is_Deleted,
           dd.Flat1,
           dd.Flat2,
           dd.Flat3,
           dd.Weekly_Flat1,
           dd.Weekly_Flat2,
           dd.Weekly_Flat3,
           dd.Weekly_Flat4,
           dd.Is_Interval1,
           dd.Is_Interval2,
           dd.Is_Interval3,
           dd.Interval1,
           dd.Interval2,
           dd.Interval3,
           dd.RestPeriod1,
           dd.RestPeriod2,
           dd.RestPeriod3,
           dd.Weekly_5Day1_Penalty_Duration,
           dd.Weekly_5Day2_Penalty_Duration,
           dd.Weekly_6Day_Penalty_Duration,
           dd.Weekly_7Day_Penalty_Duration
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Hg_Rest_Violation_Rule_Detail_Id = dd.Hg_Rest_Violation_Rule_Detail_Id
    WHERE (
              ISNULL(id.Hg_Rest_Violation_Rule_Id, 0) != ISNULL(dd.Hg_Rest_Violation_Rule_Id, 0)
              OR ISNULL(id.Band_1_Daily, 0) != ISNULL(dd.Band_1_Daily, 0)
              OR ISNULL(id.Interval, 0) != ISNULL(dd.Interval, 0)
              OR ISNULL(id.Band_2_Daily, 0) != ISNULL(dd.Band_2_Daily, 0)
              OR ISNULL(id.Band_3_Daily, 0) != ISNULL(dd.Band_3_Daily, 0)
              OR ISNULL(id.Rule_1_Payment_Daily, '') != ISNULL(dd.Rule_1_Payment_Daily, '')
              OR ISNULL(id.Rule_1_Duration_Daily, '') != ISNULL(dd.Rule_1_Duration_Daily, '')
              OR ISNULL(id.Rule_2_Payment_Daily, '') != ISNULL(dd.Rule_2_Payment_Daily, '')
              OR ISNULL(id.Rule_2_Duration_Daily, '') != ISNULL(dd.Rule_2_Duration_Daily, '')
              OR ISNULL(id.Rule_3_Payment_Daily, '') != ISNULL(dd.Rule_3_Payment_Daily, '')
              OR ISNULL(id.Rule_3_Duration_Daily, '') != ISNULL(dd.Rule_3_Duration_Daily, '')
              OR ISNULL(id.Weekly_Day1_Start_Time, 0) != ISNULL(dd.Weekly_Day1_Start_Time, 0)
              OR ISNULL(id.Weekly_5Day_Payment_Band1, '') != ISNULL(dd.Weekly_5Day_Payment_Band1, '')
              OR ISNULL(id.Weekly_5Day_Duration_Band1, '') != ISNULL(dd.Weekly_5Day_Duration_Band1, '')
              OR ISNULL(id.Weekly_5Day_Weekend_Len_Band1, 0) != ISNULL(dd.Weekly_5Day_Weekend_Len_Band1, 0)
              OR ISNULL(id.Weekly_5Day_Payment_Band2, '') != ISNULL(dd.Weekly_5Day_Payment_Band2, '')
              OR ISNULL(id.Weekly_5Day_Duration_Band2, '') != ISNULL(dd.Weekly_5Day_Duration_Band2, '')
              OR ISNULL(id.Weekly_5Day_Weekend_Len_Band2, 0) != ISNULL(dd.Weekly_5Day_Weekend_Len_Band2, 0)
              OR ISNULL(id.Weekly_6Day_Payment, '') != ISNULL(dd.Weekly_6Day_Payment, '')
              OR ISNULL(id.Weekly_6Day_Duration, '') != ISNULL(dd.Weekly_6Day_Duration, '')
              OR ISNULL(id.Weekly_6Day_Weekend_Len, 0) != ISNULL(dd.Weekly_6Day_Weekend_Len, 0)
              OR ISNULL(id.Weekly_7Day_Payment, '') != ISNULL(dd.Weekly_7Day_Payment, '')
              OR ISNULL(id.Weekly_7Day_Duration, '') != ISNULL(dd.Weekly_7Day_Duration, '')
              OR ISNULL(id.Weekly_7Day_Weekend_Len, 0) != ISNULL(dd.Weekly_7Day_Weekend_Len, 0)
              OR ISNULL(id.Rv_Total_Cap, 0) != ISNULL(dd.Rv_Total_Cap, 0)
              OR ISNULL(id.Rv_Multiplier_Cap, 0) != ISNULL(dd.Rv_Multiplier_Cap, 0)
              OR ISNULL(id.Am_Adjustment_Hrs, 0) != ISNULL(dd.Am_Adjustment_Hrs, 0)
              OR ISNULL(id.Pm_Adjustment_Hrs, 0) != ISNULL(dd.Pm_Adjustment_Hrs, 0)
              OR ISNULL(id.Is_Portal_To_Portal, 0) != ISNULL(dd.Is_Portal_To_Portal, 0)
              OR ISNULL(id.Is_Multi_Band, 0) != ISNULL(dd.Is_Multi_Band, 0)
              OR ISNULL(id.Is_Incl_Travel_Am, 0) != ISNULL(dd.Is_Incl_Travel_Am, 0)
              OR ISNULL(id.Is_Incl_Travel_Pm, 0) != ISNULL(dd.Is_Incl_Travel_Pm, 0)
              OR ISNULL(id.Is_Incl_Mkup_Am, 0) != ISNULL(dd.Is_Incl_Mkup_Am, 0)
              OR ISNULL(id.Is_Incl_Mkup_Pm, 0) != ISNULL(dd.Is_Incl_Mkup_Pm, 0)
              OR ISNULL(id.Is_Allow_Overrides, 0) != ISNULL(dd.Is_Allow_Overrides, 0)
              OR ISNULL(id.Is_Calc_On_Elapsed, 0) != ISNULL(dd.Is_Calc_On_Elapsed, 0)
              OR ISNULL(id.Effective_Date, '') != ISNULL(dd.Effective_Date, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Flat1, 0) != ISNULL(dd.Flat1, 0)
              OR ISNULL(id.Flat2, 0) != ISNULL(dd.Flat2, 0)
              OR ISNULL(id.Flat3, 0) != ISNULL(dd.Flat3, 0)
              OR ISNULL(id.Weekly_Flat1, 0) != ISNULL(dd.Weekly_Flat1, 0)
              OR ISNULL(id.Weekly_Flat2, 0) != ISNULL(dd.Weekly_Flat2, 0)
              OR ISNULL(id.Weekly_Flat3, 0) != ISNULL(dd.Weekly_Flat3, 0)
              OR ISNULL(id.Weekly_Flat4, 0) != ISNULL(dd.Weekly_Flat4, 0)
              OR ISNULL(id.Is_Interval1, 0) != ISNULL(dd.Is_Interval1, 0)
              OR ISNULL(id.Is_Interval2, 0) != ISNULL(dd.Is_Interval2, 0)
              OR ISNULL(id.Is_Interval3, 0) != ISNULL(dd.Is_Interval3, 0)
              OR ISNULL(id.Interval1, 0) != ISNULL(dd.Interval1, 0)
              OR ISNULL(id.Interval2, 0) != ISNULL(dd.Interval2, 0)
              OR ISNULL(id.Interval3, 0) != ISNULL(dd.Interval3, 0)
              OR ISNULL(id.RestPeriod1, 0) != ISNULL(dd.RestPeriod1, 0)
              OR ISNULL(id.RestPeriod2, 0) != ISNULL(dd.RestPeriod2, 0)
              OR ISNULL(id.RestPeriod3, 0) != ISNULL(dd.RestPeriod3, 0)
              OR ISNULL(id.Weekly_5Day1_Penalty_Duration, '') != ISNULL(dd.Weekly_5Day1_Penalty_Duration, '')
              OR ISNULL(id.Weekly_5Day2_Penalty_Duration, '') != ISNULL(dd.Weekly_5Day2_Penalty_Duration, '')
              OR ISNULL(id.Weekly_6Day_Penalty_Duration, '') != ISNULL(dd.Weekly_6Day_Penalty_Duration, '')
              OR ISNULL(id.Weekly_7Day_Penalty_Duration, '') != ISNULL(dd.Weekly_7Day_Penalty_Duration, '')
          );
END;
GO
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Hg_Rest_Violation_Rule_Detail] )
--)
--GO
ALTER TABLE [CapsPay].[Hg_Rest_Violation_Rule_Detail] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Rest_Violation_Rule_Detail_Hg_Rest_Violation_Rule_Id_Hg_Rest_Violation_Rule] FOREIGN KEY ([Hg_Rest_Violation_Rule_Id]) REFERENCES [CapsPay].[Hg_Rest_Violation_Rule] ([Hg_Rest_Violation_Rule_Id])
GO


