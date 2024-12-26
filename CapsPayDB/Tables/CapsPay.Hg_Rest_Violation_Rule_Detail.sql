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
GO
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Hg_Rest_Violation_Rule_Detail] )
--)
--GO
ALTER TABLE [CapsPay].[Hg_Rest_Violation_Rule_Detail] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Rest_Violation_Rule_Detail_Hg_Rest_Violation_Rule_Id_Hg_Rest_Violation_Rule] FOREIGN KEY ([Hg_Rest_Violation_Rule_Id]) REFERENCES [CapsPay].[Hg_Rest_Violation_Rule] ([Hg_Rest_Violation_Rule_Id])
GO


