CREATE TABLE [CapsPay].[Hg_Consec_Day_Rule_Detail]
(
[Hg_Consec_Day_Rule_Detail_Id] [int] NOT NULL IDENTITY(1069, 1) NOT FOR REPLICATION,
[Hg_Consec_Day_Rule_Id] [int] NULL,
[Consec_Day_Pay_Band_Id] [int] NULL,
[Effective_Date] [date] NULL,
[Day_Type] [int] NULL,
[Is_Counts_To_Consec] [bit] NULL,
[Is_Counts_To_Workweek] [bit] NULL,
[Is_Counts_To_2_Consec_Idle] [bit] NULL,
[Is_Include_In_Wkly_Ot_Total] [bit] NULL,
[Is_Include_Day_In_Wkly_Guar] [bit] NULL CONSTRAINT [DF_Hg_Consec_Day_Rule_Detail_Is_Include_Day_In_Wkly_Guar] DEFAULT ((0)),
[Pay_Code] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Pay_Rate_Src] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Pay_Hours] [decimal] (9, 2) NULL,
[Ot_Premium] [decimal] (8, 6) NULL CONSTRAINT [DF_Hg_Consec_Day_Rule_Detail_Ot_Premium] DEFAULT ((0.000000)),
[Pension_Code] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Pension_Hours] [decimal] (9, 2) NULL,
[Is_Deleted] [bit] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Hg_Consec_Day_Rule_Detail] PRIMARY KEY CLUSTERED 
(
	[Hg_Consec_Day_Rule_Detail_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Hg_Consec_Day_Rule_Detail] )
--)
--GO
ALTER TABLE [CapsPay].[Hg_Consec_Day_Rule_Detail] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Consec_Day_Rule_Detail_Consec_Day_Pay_Band_Id_Hg_Consec_Day_Pay_Band] FOREIGN KEY ([Consec_Day_Pay_Band_Id]) REFERENCES [CapsPay].[Hg_Consec_Day_Pay_Band] ([Consec_Day_Pay_Band_Id])
GO
ALTER TABLE [CapsPay].[Hg_Consec_Day_Rule_Detail] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Consec_Day_Rule_Detail_Hg_Consec_Day_Rule_Id_Hg_Consec_Day_Rule] FOREIGN KEY ([Hg_Consec_Day_Rule_Id]) REFERENCES [CapsPay].[Hg_Consec_Day_Rule] ([Hg_Consec_Day_Rule_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Hg_Consec_Day_Rule_Detail]
ON [CapsPay].[Hg_Consec_Day_Rule_Detail]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Hg_Consec_Day_Rule_Detail
    (
        Hg_Consec_Day_Rule_Detail_Id,
        Hg_Consec_Day_Rule_Id,
        Consec_Day_Pay_Band_Id,
        Effective_Date,
        Day_Type,
        Is_Counts_To_Consec,
        Is_Counts_To_Workweek,
        Is_Counts_To_2_Consec_Idle,
        Is_Include_In_Wkly_Ot_Total,
        Is_Include_Day_In_Wkly_Guar,
        Pay_Code,
        Pay_Rate_Src,
        Pay_Hours,
        Ot_Premium,
        Pension_Code,
        Pension_Hours,
        Is_Deleted
    )
    SELECT dd.Hg_Consec_Day_Rule_Detail_Id,
           dd.Hg_Consec_Day_Rule_Id,
           dd.Consec_Day_Pay_Band_Id,
           dd.Effective_Date,
           dd.Day_Type,
           dd.Is_Counts_To_Consec,
           dd.Is_Counts_To_Workweek,
           dd.Is_Counts_To_2_Consec_Idle,
           dd.Is_Include_In_Wkly_Ot_Total,
           dd.Is_Include_Day_In_Wkly_Guar,
           dd.Pay_Code,
           dd.Pay_Rate_Src,
           dd.Pay_Hours,
           dd.Ot_Premium,
           dd.Pension_Code,
           dd.Pension_Hours,
           dd.Is_Deleted
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Hg_Consec_Day_Rule_Detail_Id = dd.Hg_Consec_Day_Rule_Detail_Id
    WHERE (
              ISNULL(id.Hg_Consec_Day_Rule_Id, 0) != ISNULL(dd.Hg_Consec_Day_Rule_Id, 0)
              OR ISNULL(id.Consec_Day_Pay_Band_Id, 0) != ISNULL(dd.Consec_Day_Pay_Band_Id, 0)
              OR ISNULL(id.Effective_Date, '') != ISNULL(dd.Effective_Date, '')
              OR ISNULL(id.Day_Type, 0) != ISNULL(dd.Day_Type, 0)
              OR ISNULL(id.Is_Counts_To_Consec, 0) != ISNULL(dd.Is_Counts_To_Consec, 0)
              OR ISNULL(id.Is_Counts_To_Workweek, 0) != ISNULL(dd.Is_Counts_To_Workweek, 0)
              OR ISNULL(id.Is_Counts_To_2_Consec_Idle, 0) != ISNULL(dd.Is_Counts_To_2_Consec_Idle, 0)
              OR ISNULL(id.Is_Include_In_Wkly_Ot_Total, 0) != ISNULL(dd.Is_Include_In_Wkly_Ot_Total, 0)
              OR ISNULL(id.Is_Include_Day_In_Wkly_Guar, 0) != ISNULL(dd.Is_Include_Day_In_Wkly_Guar, 0)
              OR ISNULL(id.Pay_Code, '') != ISNULL(dd.Pay_Code, '')
              OR ISNULL(id.Pay_Rate_Src, '') != ISNULL(dd.Pay_Rate_Src, '')
              OR ISNULL(id.Pay_Hours, 0) != ISNULL(dd.Pay_Hours, 0)
              OR ISNULL(id.Ot_Premium, 0) != ISNULL(dd.Ot_Premium, 0)
              OR ISNULL(id.Pension_Code, '') != ISNULL(dd.Pension_Code, '')
              OR ISNULL(id.Pension_Hours, 0) != ISNULL(dd.Pension_Hours, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
          );
END;

GO