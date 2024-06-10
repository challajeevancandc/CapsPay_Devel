CREATE TABLE [CapsPay].[Hg_Meal_Penalty_Meal]
(
[Meal_Penalty_Meal_Id] [int] NOT NULL IDENTITY(330, 1) NOT FOR REPLICATION,
[Meal_Penalty_Detail_Id] [int] NULL,
[Meal_Number] [int] NULL,
[Meal_Intervals] [int] NULL,
[Meal_Interval_1_Code] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Meal_Interval_1_Amt] [decimal] (9, 4) NULL,
[Is_Meal_Interval_1_Pay_Hour] [bit] NULL,
[Meal_Interval_2_Code] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Meal_Interval_2_Amt] [decimal] (9, 4) NULL,
[Is_Meal_Interval_2_Pay_Hour] [bit] NULL,
[Meal_Interval_3_Code] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Meal_Interval_3_Amt] [decimal] (9, 4) NULL,
[Is_Meal_Interval_3_Pay_Hour] [bit] NULL,
[Meal_Interval_4_Code] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Meal_Interval_4_Amt] [decimal] (9, 2) NULL,
[Is_Meal_Interval_4_Pay_Hour] [bit] NULL,
[Meal_Interval_5_Code] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Meal_Interval_5_Amt] [decimal] (9, 2) NULL,
[Is_Meal_Interval_5_Pay_Hour] [bit] NULL,
[Meal_Interval_X_Max] [int] NULL,
[Meal_Elapsed_Min] [decimal] (9, 2) NULL,
[Meal_Elapsed_Max] [decimal] (9, 2) NULL,
[Meal_Late_Flat] [decimal] (9, 2) NULL,
[Meal_Missed_Flat] [decimal] (9, 2) NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Is_Weekly_Meal] [BIT] NULL,
[MP_Elapsed_Min] [DECIMAL] (9, 2) NULL,
[MP_Elapsed_Max] [DECIMAL] (9, 2) NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Hg_Meal_Penalty_Meal] PRIMARY KEY CLUSTERED 
(
	[Meal_Penalty_Meal_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Hg_Meal_Penalty_Meal] )
--)
--GO
ALTER TABLE [CapsPay].[Hg_Meal_Penalty_Meal] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Meal_Penalty_Meal_Meal_Penalty_Detail_Id_Hg_Meal_Penalty_Detail] FOREIGN KEY ([Meal_Penalty_Detail_Id]) REFERENCES [CapsPay].[Hg_Meal_Penalty_Detail] ([Meal_Penalty_Detail_Id])
GO
