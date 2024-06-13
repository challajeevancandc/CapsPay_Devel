CREATE TABLE [CapsPay].[Hg_Consec_Day_Pay_Band_Detail]
(
[Consec_Day_Pay_Band_Detail_Id] [int] NOT NULL IDENTITY(57, 1) NOT FOR REPLICATION,
[Consec_Day_Pay_Band_Id] [int] NULL,
[Effective_Date] [date] NULL,
[Band_Num] [int] NULL,
[Band_Repeat_Count] [int] NULL CONSTRAINT [DF_Hg_Consec_Day_Pay_Band_Detail_Band_Repeat_Count] DEFAULT ((0)),
[Elapsed_Hrs] [decimal] (9, 2) NULL CONSTRAINT [DF_Hg_Consec_Day_Pay_Band_Detail_Elapsed_Hrs] DEFAULT ((0.00)),
[From_Time] [decimal] (9, 2) NULL,
[To_Time] [decimal] (9, 2) NULL,
[Pay_Code] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Pay_Rate_Src] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Pay_Hours] [decimal] (9, 2) NULL,
[Pension_Code] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Pension_Hours] [decimal] (9, 2) NULL,
[Is_Deleted] [bit] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Hg_Consec_Day_Pay_Band_Detail] PRIMARY KEY CLUSTERED 
(
	[Consec_Day_Pay_Band_Detail_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Hg_Consec_Day_Pay_Band_Detail] )
--)
--GO
ALTER TABLE [CapsPay].[Hg_Consec_Day_Pay_Band_Detail] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Consec_Day_Pay_Band_Detail_Consec_Day_Pay_Band_Id_Hg_Consec_Day_Pay_Band] FOREIGN KEY ([Consec_Day_Pay_Band_Id]) REFERENCES [CapsPay].[Hg_Consec_Day_Pay_Band] ([Consec_Day_Pay_Band_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Hg_Consec_Day_Pay_Band_Detail]
ON [CapsPay].[Hg_Consec_Day_Pay_Band_Detail]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Hg_Consec_Day_Pay_Band_Detail
    (
        Consec_Day_Pay_Band_Detail_Id,
        Consec_Day_Pay_Band_Id,
        Effective_Date,
        Band_Num,
        Band_Repeat_Count,
        Elapsed_Hrs,
        From_Time,
        To_Time,
        Pay_Code,
        Pay_Rate_Src,
        Pay_Hours,
        Pension_Code,
        Pension_Hours,
        Is_Deleted
    )
    SELECT dd.Consec_Day_Pay_Band_Detail_Id,
           dd.Consec_Day_Pay_Band_Id,
           dd.Effective_Date,
           dd.Band_Num,
           dd.Band_Repeat_Count,
           dd.Elapsed_Hrs,
           dd.From_Time,
           dd.To_Time,
           dd.Pay_Code,
           dd.Pay_Rate_Src,
           dd.Pay_Hours,
           dd.Pension_Code,
           dd.Pension_Hours,
           dd.Is_Deleted
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Consec_Day_Pay_Band_Detail_Id = dd.Consec_Day_Pay_Band_Detail_Id
    WHERE (
              ISNULL(id.Consec_Day_Pay_Band_Id, 0) != ISNULL(dd.Consec_Day_Pay_Band_Id, 0)
              OR ISNULL(id.Effective_Date, '') != ISNULL(dd.Effective_Date, '')
              OR ISNULL(id.Band_Num, 0) != ISNULL(dd.Band_Num, 0)
              OR ISNULL(id.Band_Repeat_Count, 0) != ISNULL(dd.Band_Repeat_Count, 0)
              OR ISNULL(id.Elapsed_Hrs, 0) != ISNULL(dd.Elapsed_Hrs, 0)
              OR ISNULL(id.From_Time, 0) != ISNULL(dd.From_Time, 0)
              OR ISNULL(id.To_Time, 0) != ISNULL(dd.To_Time, 0)
              OR ISNULL(id.Pay_Code, '') != ISNULL(dd.Pay_Code, '')
              OR ISNULL(id.Pay_Rate_Src, '') != ISNULL(dd.Pay_Rate_Src, '')
              OR ISNULL(id.Pay_Hours, 0) != ISNULL(dd.Pay_Hours, 0)
              OR ISNULL(id.Pension_Code, '') != ISNULL(dd.Pension_Code, '')
              OR ISNULL(id.Pension_Hours, 0) != ISNULL(dd.Pension_Hours, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
          );
END;

GO