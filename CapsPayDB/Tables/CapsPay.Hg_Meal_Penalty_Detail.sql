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
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Hg_Meal_Penalty_Detail]
ON [CapsPay].[Hg_Meal_Penalty_Detail]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Hg_Meal_Penalty_Detail
    (
        Meal_Penalty_Detail_Id,
        Meal_Penalty_Id,
        Effective_Date,
        Meal_Len_Min,
        Meal_Len_Max,
        Only_1_Meal_Within_Code,
        Only_1_Meal_Within_Amt,
        Max_Meals_With_Penalty,
        Last_Meal_Min_Hrs_Code,
        Last_Meal_Min_Hrs_Amt,
        Last_Meal_Total_Work_Min,
        Grace_Period,
        Is_Grace_Period_2_Diff,
        Grace_Period_2,
        Wrap_Grace_Period,
        Interval_Mins,
        Interval_Mins_2,
        Is_Meal_2_Same_As_Meal_1,
        Is_Allow_French_Hours,
        Is_Last_Meal_Walking_Allowed,
        Last_Meal_Walking_Grace_Period,
        Pay_Last_Meal_Time_Code,
        Is_Meals_Nd,
        Is_Meal_Nd_In_Gold_Time,
        Is_Subtract_Meal_In_Gold_Time,
        Mp_Buyout_Amt,
        Penalty_Time_Min,
        Penalty_Time_Max,
        Penalty_Increment_Mins,
        Penalty_Meal_1_Rate,
        Penalty_Meal_1_Code,
        Ndb_Cutoff_Interval,
        Is_Portal_To_Portal,
        Is_Incl_Travel_Am,
        Is_Incl_Travel_Pm,
        Is_Incl_Mkup_Am,
        Is_Incl_Mkup_Pm,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By
    )
    SELECT dd.Meal_Penalty_Detail_Id,
           dd.Meal_Penalty_Id,
           dd.Effective_Date,
           dd.Meal_Len_Min,
           dd.Meal_Len_Max,
           dd.Only_1_Meal_Within_Code,
           dd.Only_1_Meal_Within_Amt,
           dd.Max_Meals_With_Penalty,
           dd.Last_Meal_Min_Hrs_Code,
           dd.Last_Meal_Min_Hrs_Amt,
           dd.Last_Meal_Total_Work_Min,
           dd.Grace_Period,
           dd.Is_Grace_Period_2_Diff,
           dd.Grace_Period_2,
           dd.Wrap_Grace_Period,
           dd.Interval_Mins,
           dd.Interval_Mins_2,
           dd.Is_Meal_2_Same_As_Meal_1,
           dd.Is_Allow_French_Hours,
           dd.Is_Last_Meal_Walking_Allowed,
           dd.Last_Meal_Walking_Grace_Period,
           dd.Pay_Last_Meal_Time_Code,
           dd.Is_Meals_Nd,
           dd.Is_Meal_Nd_In_Gold_Time,
           dd.Is_Subtract_Meal_In_Gold_Time,
           dd.Mp_Buyout_Amt,
           dd.Penalty_Time_Min,
           dd.Penalty_Time_Max,
           dd.Penalty_Increment_Mins,
           dd.Penalty_Meal_1_Rate,
           dd.Penalty_Meal_1_Code,
           dd.Ndb_Cutoff_Interval,
           dd.Is_Portal_To_Portal,
           dd.Is_Incl_Travel_Am,
           dd.Is_Incl_Travel_Pm,
           dd.Is_Incl_Mkup_Am,
           dd.Is_Incl_Mkup_Pm,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Meal_Penalty_Detail_Id = dd.Meal_Penalty_Detail_Id
    WHERE (
              ISNULL(id.Meal_Penalty_Id, 0) != ISNULL(dd.Meal_Penalty_Id, 0)
              OR ISNULL(id.Effective_Date, '') != ISNULL(dd.Effective_Date, '')
              OR ISNULL(id.Meal_Len_Min, 0) != ISNULL(dd.Meal_Len_Min, 0)
              OR ISNULL(id.Meal_Len_Max, 0) != ISNULL(dd.Meal_Len_Max, 0)
              OR ISNULL(id.Only_1_Meal_Within_Code, '') != ISNULL(dd.Only_1_Meal_Within_Code, '')
              OR ISNULL(id.Only_1_Meal_Within_Amt, 0) != ISNULL(dd.Only_1_Meal_Within_Amt, 0)
              OR ISNULL(id.Max_Meals_With_Penalty, 0) != ISNULL(dd.Max_Meals_With_Penalty, 0)
              OR ISNULL(id.Last_Meal_Min_Hrs_Code, '') != ISNULL(dd.Last_Meal_Min_Hrs_Code, '')
              OR ISNULL(id.Last_Meal_Min_Hrs_Amt, 0) != ISNULL(dd.Last_Meal_Min_Hrs_Amt, 0)
              OR ISNULL(id.Last_Meal_Total_Work_Min, 0) != ISNULL(dd.Last_Meal_Total_Work_Min, 0)
              OR ISNULL(id.Grace_Period, 0) != ISNULL(dd.Grace_Period, 0)
              OR ISNULL(id.Is_Grace_Period_2_Diff, 0) != ISNULL(dd.Is_Grace_Period_2_Diff, 0)
              OR ISNULL(id.Grace_Period_2, 0) != ISNULL(dd.Grace_Period_2, 0)
              OR ISNULL(id.Wrap_Grace_Period, 0) != ISNULL(dd.Wrap_Grace_Period, 0)
              OR ISNULL(id.Interval_Mins, 0) != ISNULL(dd.Interval_Mins, 0)
              OR ISNULL(id.Interval_Mins_2, 0) != ISNULL(dd.Interval_Mins_2, 0)
              OR ISNULL(id.Is_Meal_2_Same_As_Meal_1, 0) != ISNULL(dd.Is_Meal_2_Same_As_Meal_1, 0)
              OR ISNULL(id.Is_Allow_French_Hours, 0) != ISNULL(dd.Is_Allow_French_Hours, 0)
              OR ISNULL(id.Is_Last_Meal_Walking_Allowed, 0) != ISNULL(dd.Is_Last_Meal_Walking_Allowed, 0)
              OR ISNULL(id.Last_Meal_Walking_Grace_Period, 0) != ISNULL(dd.Last_Meal_Walking_Grace_Period, 0)
              OR ISNULL(id.Pay_Last_Meal_Time_Code, '') != ISNULL(dd.Pay_Last_Meal_Time_Code, '')
              OR ISNULL(id.Is_Meals_Nd, 0) != ISNULL(dd.Is_Meals_Nd, 0)
              OR ISNULL(id.Is_Meal_Nd_In_Gold_Time, 0) != ISNULL(dd.Is_Meal_Nd_In_Gold_Time, 0)
              OR ISNULL(id.Is_Subtract_Meal_In_Gold_Time, 0) != ISNULL(dd.Is_Subtract_Meal_In_Gold_Time, 0)
              OR ISNULL(id.Mp_Buyout_Amt, 0) != ISNULL(dd.Mp_Buyout_Amt, 0)
              OR ISNULL(id.Penalty_Time_Min, 0) != ISNULL(dd.Penalty_Time_Min, 0)
              OR ISNULL(id.Penalty_Time_Max, 0) != ISNULL(dd.Penalty_Time_Max, 0)
              OR ISNULL(id.Penalty_Increment_Mins, 0) != ISNULL(dd.Penalty_Increment_Mins, 0)
              OR ISNULL(id.Penalty_Meal_1_Rate, 0) != ISNULL(dd.Penalty_Meal_1_Rate, 0)
              OR ISNULL(id.Penalty_Meal_1_Code, '') != ISNULL(dd.Penalty_Meal_1_Code, '')
              OR ISNULL(id.Ndb_Cutoff_Interval, 0) != ISNULL(dd.Ndb_Cutoff_Interval, 0)
              OR ISNULL(id.Is_Portal_To_Portal, 0) != ISNULL(dd.Is_Portal_To_Portal, 0)
              OR ISNULL(id.Is_Incl_Travel_Am, 0) != ISNULL(dd.Is_Incl_Travel_Am, 0)
              OR ISNULL(id.Is_Incl_Travel_Pm, 0) != ISNULL(dd.Is_Incl_Travel_Pm, 0)
              OR ISNULL(id.Is_Incl_Mkup_Am, 0) != ISNULL(dd.Is_Incl_Mkup_Am, 0)
              OR ISNULL(id.Is_Incl_Mkup_Pm, 0) != ISNULL(dd.Is_Incl_Mkup_Pm, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;

GO