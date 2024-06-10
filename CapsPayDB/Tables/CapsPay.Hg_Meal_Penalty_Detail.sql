CREATE TABLE [CapsPay].[Hg_Meal_Penalty_Detail]
(
[Meal_Penalty_Detail_Id] [int] NOT NULL IDENTITY(111, 1) NOT FOR REPLICATION,
[Meal_Penalty_Id] [int] NULL,
[Effective_Date] [date] NULL,
[Meal_Len_Min] [decimal] (9, 2) NULL,
[Meal_Len_Max] [decimal] (9, 2) NULL,
[Only_1_Meal_Within_Code] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Only_1_Meal_Within_Amt] [decimal] (9, 4) NULL,
[Max_Meals_With_Penalty] [int] NULL CONSTRAINT [DF_Hg_Meal_Penalty_Detail_Max_Meals_With_Penalty] DEFAULT ((0)),
[Last_Meal_Min_Hrs_Code] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Last_Meal_Min_Hrs_Amt] [decimal] (9, 2) NULL,
[Last_Meal_Total_Work_Min] [decimal] (9, 2) NULL,
[Grace_Period] [int] NULL,
[Is_Grace_Period_2_Diff] [bit] NULL,
[Grace_Period_2] [int] NULL,
[Wrap_Grace_Period] [int] NULL,
[Interval_Mins] [int] NULL,
[Interval_Mins_2] [int] NULL,
[Is_Meal_2_Same_As_Meal_1] [bit] NULL,
[Is_Allow_French_Hours] [bit] NULL,
[Is_Last_Meal_Walking_Allowed] [bit] NULL,
[Last_Meal_Walking_Grace_Period] [decimal] (9, 4) NULL,
[Pay_Last_Meal_Time_Code] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Meals_Nd] [bit] NULL CONSTRAINT [DF_Hg_Meal_Penalty_Detail_Is_Meals_Nd] DEFAULT ((0)),
[Is_Meal_Nd_In_Gold_Time] [bit] NULL,
[Is_Subtract_Meal_In_Gold_Time] [bit] NULL CONSTRAINT [DF_Hg_Meal_Penalty_Detail_Is_Subtract_Meal_In_Gold_Time] DEFAULT ((1)),
[Mp_Buyout_Amt] [decimal] (9, 2) NULL,
[Penalty_Time_Min] [decimal] (9, 2) NULL,
[Penalty_Time_Max] [decimal] (9, 2) NULL,
[Penalty_Increment_Mins] [int] NULL,
[Penalty_Meal_1_Rate] [decimal] (16, 6) NULL,
[Penalty_Meal_1_Code] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Ndb_Cutoff_Interval] [decimal] (4, 2) NULL,
[Is_Portal_To_Portal] [bit] NULL,
[Is_Incl_Travel_Am] [bit] NULL CONSTRAINT [DF_Hg_Meal_Penalty_Detail_Is_Incl_Travel_Am] DEFAULT ((0)),
[Is_Incl_Travel_Pm] [bit] NULL CONSTRAINT [DF_Hg_Meal_Penalty_Detail_Is_Incl_Travel_Pm] DEFAULT ((0)),
[Is_Incl_Mkup_Am] [bit] NULL CONSTRAINT [DF_Hg_Meal_Penalty_Detail_Incl_Mkup_Am] DEFAULT ((0)),
[Is_Incl_Mkup_Pm] [bit] NULL CONSTRAINT [DF_Hg_Meal_Penalty_Detail_Incl_Mkup_Pm] DEFAULT ((0)),
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Hg_Meal_Penalty_Detail] PRIMARY KEY CLUSTERED 
(
	[Meal_Penalty_Detail_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Hg_Meal_Penalty_Detail] )
--)
--GO
ALTER TABLE [CapsPay].[Hg_Meal_Penalty_Detail] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Meal_Penalty_Detail_Meal_Penalty_Id_Hg_Meal_Penalty] FOREIGN KEY ([Meal_Penalty_Id]) REFERENCES [CapsPay].[Hg_Meal_Penalty] ([Meal_Penalty_Id])
GO
