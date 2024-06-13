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
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Hg_Meal_Penalty_Meal]
ON [CapsPay].[Hg_Meal_Penalty_Meal]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Hg_Meal_Penalty_Meal
    (
        Meal_Penalty_Meal_Id,
        Meal_Penalty_Detail_Id,
        Meal_Number,
        Meal_Intervals,
        Meal_Interval_1_Code,
        Meal_Interval_1_Amt,
        Is_Meal_Interval_1_Pay_Hour,
        Meal_Interval_2_Code,
        Meal_Interval_2_Amt,
        Is_Meal_Interval_2_Pay_Hour,
        Meal_Interval_3_Code,
        Meal_Interval_3_Amt,
        Is_Meal_Interval_3_Pay_Hour,
        Meal_Interval_4_Code,
        Meal_Interval_4_Amt,
        Is_Meal_Interval_4_Pay_Hour,
        Meal_Interval_5_Code,
        Meal_Interval_5_Amt,
        Is_Meal_Interval_5_Pay_Hour,
        Meal_Interval_X_Max,
        Meal_Elapsed_Min,
        Meal_Elapsed_Max,
        Meal_Late_Flat,
        Meal_Missed_Flat,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By,
        Is_Weekly_Meal,
        MP_Elapsed_Min,
        MP_Elapsed_Max
    )
    SELECT dd.Meal_Penalty_Meal_Id,
           dd.Meal_Penalty_Detail_Id,
           dd.Meal_Number,
           dd.Meal_Intervals,
           dd.Meal_Interval_1_Code,
           dd.Meal_Interval_1_Amt,
           dd.Is_Meal_Interval_1_Pay_Hour,
           dd.Meal_Interval_2_Code,
           dd.Meal_Interval_2_Amt,
           dd.Is_Meal_Interval_2_Pay_Hour,
           dd.Meal_Interval_3_Code,
           dd.Meal_Interval_3_Amt,
           dd.Is_Meal_Interval_3_Pay_Hour,
           dd.Meal_Interval_4_Code,
           dd.Meal_Interval_4_Amt,
           dd.Is_Meal_Interval_4_Pay_Hour,
           dd.Meal_Interval_5_Code,
           dd.Meal_Interval_5_Amt,
           dd.Is_Meal_Interval_5_Pay_Hour,
           dd.Meal_Interval_X_Max,
           dd.Meal_Elapsed_Min,
           dd.Meal_Elapsed_Max,
           dd.Meal_Late_Flat,
           dd.Meal_Missed_Flat,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By,
           dd.Is_Weekly_Meal,
           dd.MP_Elapsed_Min,
           dd.MP_Elapsed_Max
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Meal_Penalty_Meal_Id = dd.Meal_Penalty_Meal_Id
    WHERE (
              ISNULL(id.Meal_Penalty_Detail_Id, 0) != ISNULL(dd.Meal_Penalty_Detail_Id, 0)
              OR ISNULL(id.Meal_Number, 0) != ISNULL(dd.Meal_Number, 0)
              OR ISNULL(id.Meal_Intervals, 0) != ISNULL(dd.Meal_Intervals, 0)
              OR ISNULL(id.Meal_Interval_1_Code, '') != ISNULL(dd.Meal_Interval_1_Code, '')
              OR ISNULL(id.Meal_Interval_1_Amt, 0) != ISNULL(dd.Meal_Interval_1_Amt, 0)
              OR ISNULL(id.Is_Meal_Interval_1_Pay_Hour, 0) != ISNULL(dd.Is_Meal_Interval_1_Pay_Hour, 0)
              OR ISNULL(id.Meal_Interval_2_Code, '') != ISNULL(dd.Meal_Interval_2_Code, '')
              OR ISNULL(id.Meal_Interval_2_Amt, 0) != ISNULL(dd.Meal_Interval_2_Amt, 0)
              OR ISNULL(id.Is_Meal_Interval_2_Pay_Hour, 0) != ISNULL(dd.Is_Meal_Interval_2_Pay_Hour, 0)
              OR ISNULL(id.Meal_Interval_3_Code, '') != ISNULL(dd.Meal_Interval_3_Code, '')
              OR ISNULL(id.Meal_Interval_3_Amt, 0) != ISNULL(dd.Meal_Interval_3_Amt, 0)
              OR ISNULL(id.Is_Meal_Interval_3_Pay_Hour, 0) != ISNULL(dd.Is_Meal_Interval_3_Pay_Hour, 0)
              OR ISNULL(id.Meal_Interval_4_Code, '') != ISNULL(dd.Meal_Interval_4_Code, '')
              OR ISNULL(id.Meal_Interval_4_Amt, 0) != ISNULL(dd.Meal_Interval_4_Amt, 0)
              OR ISNULL(id.Is_Meal_Interval_4_Pay_Hour, 0) != ISNULL(dd.Is_Meal_Interval_4_Pay_Hour, 0)
              OR ISNULL(id.Meal_Interval_5_Code, '') != ISNULL(dd.Meal_Interval_5_Code, '')
              OR ISNULL(id.Meal_Interval_5_Amt, 0) != ISNULL(dd.Meal_Interval_5_Amt, 0)
              OR ISNULL(id.Is_Meal_Interval_5_Pay_Hour, 0) != ISNULL(dd.Is_Meal_Interval_5_Pay_Hour, 0)
              OR ISNULL(id.Meal_Interval_X_Max, 0) != ISNULL(dd.Meal_Interval_X_Max, 0)
              OR ISNULL(id.Meal_Elapsed_Min, 0) != ISNULL(dd.Meal_Elapsed_Min, 0)
              OR ISNULL(id.Meal_Elapsed_Max, 0) != ISNULL(dd.Meal_Elapsed_Max, 0)
              OR ISNULL(id.Meal_Late_Flat, 0) != ISNULL(dd.Meal_Late_Flat, 0)
              OR ISNULL(id.Meal_Missed_Flat, 0) != ISNULL(dd.Meal_Missed_Flat, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Is_Weekly_Meal, 0) != ISNULL(dd.Is_Weekly_Meal, 0)
              OR ISNULL(id.MP_Elapsed_Min, 0) != ISNULL(dd.MP_Elapsed_Min, 0)
              OR ISNULL(id.MP_Elapsed_Max, 0) != ISNULL(dd.MP_Elapsed_Max, 0)
          );
END;

GO