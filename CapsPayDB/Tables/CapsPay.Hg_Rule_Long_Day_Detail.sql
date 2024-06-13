CREATE TABLE [CapsPay].[Hg_Rule_Long_Day_Detail]
(
[Rule_Long_Day_Detail_Id] [int] NOT NULL IDENTITY(58, 1) NOT FOR REPLICATION,
[Rule_Long_Day_Id] [int] NULL,
[Effective_Date] [date] NULL,
[Band_Num] [int] NULL,
[Intervals] [int] NULL,
[Length_Mins] [int] NULL,
[Day_5_Type] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Day_5_Penalty] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Day_6_Type] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Day_6_Penalty] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Day_7_Type] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Day_7_Penalty] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Hol_Type] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Hol_Penalty] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Hg_Rule_Long_Day_Detail] PRIMARY KEY CLUSTERED
(
	[Rule_Long_Day_Detail_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Hg_Rule_Long_Day_Detail]
ON [CapsPay].[Hg_Rule_Long_Day_Detail]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Hg_Rule_Long_Day_Detail
    (
        Rule_Long_Day_Detail_Id,
        Rule_Long_Day_Id,
        Effective_Date,
        Band_Num,
        Intervals,
        Length_Mins,
        Day_5_Type,
        Day_5_Penalty,
        Day_6_Type,
        Day_6_Penalty,
        Day_7_Type,
        Day_7_Penalty,
        Hol_Type,
        Hol_Penalty,
        Is_Deleted
    )
    SELECT dd.Rule_Long_Day_Detail_Id,
           dd.Rule_Long_Day_Id,
           dd.Effective_Date,
           dd.Band_Num,
           dd.Intervals,
           dd.Length_Mins,
           dd.Day_5_Type,
           dd.Day_5_Penalty,
           dd.Day_6_Type,
           dd.Day_6_Penalty,
           dd.Day_7_Type,
           dd.Day_7_Penalty,
           dd.Hol_Type,
           dd.Hol_Penalty,
           dd.Is_Deleted
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Rule_Long_Day_Detail_Id = dd.Rule_Long_Day_Detail_Id
    WHERE (
              ISNULL(id.Rule_Long_Day_Id, 0) != ISNULL(dd.Rule_Long_Day_Id, 0)
              OR ISNULL(id.Effective_Date, '') != ISNULL(dd.Effective_Date, '')
              OR ISNULL(id.Band_Num, 0) != ISNULL(dd.Band_Num, 0)
              OR ISNULL(id.Intervals, 0) != ISNULL(dd.Intervals, 0)
              OR ISNULL(id.Length_Mins, 0) != ISNULL(dd.Length_Mins, 0)
              OR ISNULL(id.Day_5_Type, '') != ISNULL(dd.Day_5_Type, '')
              OR ISNULL(id.Day_5_Penalty, '') != ISNULL(dd.Day_5_Penalty, '')
              OR ISNULL(id.Day_6_Type, '') != ISNULL(dd.Day_6_Type, '')
              OR ISNULL(id.Day_6_Penalty, '') != ISNULL(dd.Day_6_Penalty, '')
              OR ISNULL(id.Day_7_Type, '') != ISNULL(dd.Day_7_Type, '')
              OR ISNULL(id.Day_7_Penalty, '') != ISNULL(dd.Day_7_Penalty, '')
              OR ISNULL(id.Hol_Type, '') != ISNULL(dd.Hol_Type, '')
              OR ISNULL(id.Hol_Penalty, '') != ISNULL(dd.Hol_Penalty, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
          );
END;
GO
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Hg_Rule_Long_Day_Detail] )
--)
ALTER TABLE [CapsPay].[Hg_Rule_Long_Day_Detail] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Rule_Long_Day_Detail_Rule_Long_Day_Id_Hg_Rule_Long_Day] FOREIGN KEY ([Rule_Long_Day_Id]) REFERENCES [CapsPay].[Hg_Rule_Long_Day] ([Rule_Long_Day_Id])
GO
