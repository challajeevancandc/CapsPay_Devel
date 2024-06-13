CREATE TABLE [CapsPay].[Hg_Ot_Rule_Header]
(
[Ot_Rule_Header_Id] [bigint] NOT NULL IDENTITY(414, 1) NOT FOR REPLICATION,
[Ot_Rule_Id] [smallint] NULL,
[Rule_Long_Day_Id] [int] NULL,
[Effective_Date] [date] NULL,
[Wk_Tot_1X] [decimal] (9, 2) NULL,
[Wk_Tot_Calc_Method] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Rule_Calc_Method] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Ot_Calc_Elapsed] [bit] NULL,
[Is_Gold_Calc_Elapsed] [bit] NULL,
[Is_Prev_Wk_Consec_Days] [bit] NULL CONSTRAINT [DF_hg_ot_rule_header_Is_Prev_Wk_Consec_Days] DEFAULT ((0)),
[Is_Sunday_Is_Day_7] [bit] NULL CONSTRAINT [DF_hg_ot_rule_header_Is_Sunday_Is_Day_7] DEFAULT ((0)),
[Wk_Tot_Days_To_Count] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Wk_Tot_Include_Travel] [bit] NULL CONSTRAINT [DF_hg_ot_rule_header_Is_Wk_Tot_Include_Travel] DEFAULT ((0)),
[Daily_Unpaid_Travel] [decimal] (9, 2) NULL,
[Default_100X] [decimal] (5, 2) NULL,
[Default_150X] [decimal] (5, 2) NULL,
[Default_200X] [decimal] (5, 2) NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Is_Drive_Time_In_Ot_Calculation] [BIT] NULL,
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
[Split_Weekly_Ot] [BIT] NULL
 CONSTRAINT [PK_Hg_Ot_Rule_Header] PRIMARY KEY CLUSTERED 
(
	[Ot_Rule_Header_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Hg_Ot_Rule_Header] )
--)
--GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Hg_Ot_Rule_Header]
ON [CapsPay].[Hg_Ot_Rule_Header]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Hg_Ot_Rule_Header
    (
        Ot_Rule_Header_Id,
        Ot_Rule_Id,
        Rule_Long_Day_Id,
        Effective_Date,
        Wk_Tot_1X,
        Wk_Tot_Calc_Method,
        Rule_Calc_Method,
        Is_Ot_Calc_Elapsed,
        Is_Gold_Calc_Elapsed,
        Is_Prev_Wk_Consec_Days,
        Is_Sunday_Is_Day_7,
        Wk_Tot_Days_To_Count,
        Is_Wk_Tot_Include_Travel,
        Daily_Unpaid_Travel,
        Default_100X,
        Default_150X,
        Default_200X,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By,
        Is_Drive_Time_In_Ot_Calculation,
        Split_Weekly_Ot
    )
    SELECT dd.Ot_Rule_Header_Id,
           dd.Ot_Rule_Id,
           dd.Rule_Long_Day_Id,
           dd.Effective_Date,
           dd.Wk_Tot_1X,
           dd.Wk_Tot_Calc_Method,
           dd.Rule_Calc_Method,
           dd.Is_Ot_Calc_Elapsed,
           dd.Is_Gold_Calc_Elapsed,
           dd.Is_Prev_Wk_Consec_Days,
           dd.Is_Sunday_Is_Day_7,
           dd.Wk_Tot_Days_To_Count,
           dd.Is_Wk_Tot_Include_Travel,
           dd.Daily_Unpaid_Travel,
           dd.Default_100X,
           dd.Default_150X,
           dd.Default_200X,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By,
           dd.Is_Drive_Time_In_Ot_Calculation,
           dd.Split_Weekly_Ot
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Ot_Rule_Header_Id = dd.Ot_Rule_Header_Id
    WHERE (
              ISNULL(id.Ot_Rule_Id, 0) != ISNULL(dd.Ot_Rule_Id, 0)
              OR ISNULL(id.Rule_Long_Day_Id, 0) != ISNULL(dd.Rule_Long_Day_Id, 0)
              OR ISNULL(id.Effective_Date, '') != ISNULL(dd.Effective_Date, '')
              OR ISNULL(id.Wk_Tot_1X, 0) != ISNULL(dd.Wk_Tot_1X, 0)
              OR ISNULL(id.Wk_Tot_Calc_Method, '') != ISNULL(dd.Wk_Tot_Calc_Method, '')
              OR ISNULL(id.Rule_Calc_Method, '') != ISNULL(dd.Rule_Calc_Method, '')
              OR ISNULL(id.Is_Ot_Calc_Elapsed, 0) != ISNULL(dd.Is_Ot_Calc_Elapsed, 0)
              OR ISNULL(id.Is_Gold_Calc_Elapsed, 0) != ISNULL(dd.Is_Gold_Calc_Elapsed, 0)
              OR ISNULL(id.Is_Prev_Wk_Consec_Days, 0) != ISNULL(dd.Is_Prev_Wk_Consec_Days, 0)
              OR ISNULL(id.Is_Sunday_Is_Day_7, 0) != ISNULL(dd.Is_Sunday_Is_Day_7, 0)
              OR ISNULL(id.Wk_Tot_Days_To_Count, '') != ISNULL(dd.Wk_Tot_Days_To_Count, '')
              OR ISNULL(id.Is_Wk_Tot_Include_Travel, 0) != ISNULL(dd.Is_Wk_Tot_Include_Travel, 0)
              OR ISNULL(id.Daily_Unpaid_Travel, 0) != ISNULL(dd.Daily_Unpaid_Travel, 0)
              OR ISNULL(id.Default_100X, 0) != ISNULL(dd.Default_100X, 0)
              OR ISNULL(id.Default_150X, 0) != ISNULL(dd.Default_150X, 0)
              OR ISNULL(id.Default_200X, 0) != ISNULL(dd.Default_200X, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Is_Drive_Time_In_Ot_Calculation, 0) != ISNULL(dd.Is_Drive_Time_In_Ot_Calculation, 0)
              OR ISNULL(id.Split_Weekly_Ot, 0) != ISNULL(dd.Split_Weekly_Ot, 0)
          );
END;
GO
ALTER TABLE [CapsPay].[Hg_Ot_Rule_Header] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Ot_Rule_Header_Ot_Rule_Id_Hg_Ot_Rule] FOREIGN KEY ([Ot_Rule_Id]) REFERENCES [CapsPay].[Hg_Ot_Rule] ([Ot_Rule_Id])
GO
ALTER TABLE [CapsPay].[Hg_Ot_Rule_Header] WITH NOCHECK ADD CONSTRAINT [FK_hg_ot_rule_header_Rule_Long_Day_Id_Hg_Rule_Long_Day] FOREIGN KEY ([Rule_Long_Day_Id]) REFERENCES [CapsPay].[Hg_Rule_Long_Day] ([Rule_Long_Day_Id])
GO
EXEC sp_addextendedproperty N'MS_Description', 'calc OT hours by elapsed time Y/N.  if N, then use worked time', 'SCHEMA', N'CapsPay', 'TABLE', N'Hg_Ot_Rule_Header', 'COLUMN', N'Is_Ot_Calc_Elapsed'
GO
EXEC sp_addextendedproperty N'MS_Description', 'look back at prev week to see if the first day of this week is not the first day worked after a two-day break', 'SCHEMA', N'CapsPay', 'TABLE', N'Hg_Ot_Rule_Header', 'COLUMN', N'Is_Prev_Wk_Consec_Days'
GO
EXEC sp_addextendedproperty N'MS_Description', 'if Y, then day 7 rule is for Sunday', 'SCHEMA', N'CapsPay', 'TABLE', N'Hg_Ot_Rule_Header', 'COLUMN', N'Is_Sunday_Is_Day_7'
GO
EXEC sp_addextendedproperty N'MS_Description', 'overall OT rule calc - only one now known, but room to expand', 'SCHEMA', N'CapsPay', 'TABLE', N'Hg_Ot_Rule_Header', 'COLUMN', N'Rule_Calc_Method'
GO
EXEC sp_addextendedproperty N'MS_Description', 'total hours at 1x', 'SCHEMA', N'CapsPay', 'TABLE', N'Hg_Ot_Rule_Header', 'COLUMN', N'Wk_Tot_1X'
GO
EXEC sp_addextendedproperty N'MS_Description', 'calc over 40 based on 1x time, or total worked hours', 'SCHEMA', N'CapsPay', 'TABLE', N'Hg_Ot_Rule_Header', 'COLUMN', N'Wk_Tot_Calc_Method'
GO
 