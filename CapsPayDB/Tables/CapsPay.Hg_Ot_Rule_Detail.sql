CREATE TABLE [CapsPay].[Hg_Ot_Rule_Detail]
(
[Ot_Rule_Detail_Id] [bigint] NOT NULL IDENTITY(1735, 1) NOT FOR REPLICATION,
[Ot_Rule_Header_Id] [bigint] NULL,
[Day_Code] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Gold_Time_After] [decimal] (9, 2) NULL,
[Is_Gold_Time_Round_1St_Hour] [bit] NULL,
[Is_Apply_Ot_Ceiling] [bit] NULL,
[Past_Midnight_Percent] [decimal] (9, 4) NULL,
[Travel_Min_Mult] [int] NULL,
[Travel_Max_Mult] [int] NULL,
[Is_Travel_In_Min_Call] [bit] NULL,
[Ot_Premium] [decimal] (7, 6) NULL CONSTRAINT [DF_hg_ot_rule_detail_Ot_Premium] DEFAULT ((0.000000)),
[Is_Travel_Outside_Mc_Counts_To_Gold] [bit] NULL,
[Short_Week_Proration_Percent] [decimal] (9, 6) NULL CONSTRAINT [DF_hg_ot_rule_detail_Short_Week_Proration_Percent] DEFAULT ((0.000000)),
[Is_Deleted] [bit] NULL,
[Is_Multi_Gold_Time_Rule] [bit] NULL CONSTRAINT [DF_hg_ot_rule_detail_Has_Multi_Gold_Time_Rule] DEFAULT ((0))
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Hg_Ot_Rule_Detail] PRIMARY KEY CLUSTERED 
(
	[Ot_Rule_Detail_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Hg_Ot_Rule_Detail] )
--)
--GO
CREATE NONCLUSTERED INDEX [IX_Hg_Ot_Rule_Detail_Ot_Rule_Detail_Id_Is_Deleted] ON [CapsPay].[Hg_Ot_Rule_Detail] ([Ot_Rule_Detail_Id], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Ot_Rule_Detail_Ot_Rule_Header_Id] ON [CapsPay].[Hg_Ot_Rule_Detail] ([Ot_Rule_Header_Id]) INCLUDE ([Day_Code], [Gold_Time_After], [Is_Apply_Ot_Ceiling], [Is_Gold_Time_Round_1St_Hour], [Is_Multi_Gold_Time_Rule], [Is_Travel_In_Min_Call], [Is_Travel_Outside_Mc_Counts_To_Gold], [Ot_Premium], [Ot_Rule_Detail_Id], [Short_Week_Proration_Percent], [Travel_Max_Mult], [Travel_Min_Mult]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_Ot_Rule_Detail] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Ot_Rule_Detail_Ot_Rule_Header_Id_Hg_Ot_Rule_Header] FOREIGN KEY ([Ot_Rule_Header_Id]) REFERENCES [CapsPay].[Hg_Ot_Rule_Header] ([Ot_Rule_Header_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Hg_Ot_Rule_Detail]
ON [CapsPay].[Hg_Ot_Rule_Detail]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Hg_Ot_Rule_Detail
    (
        Ot_Rule_Detail_Id,
        Ot_Rule_Header_Id,
        Day_Code,
        Gold_Time_After,
        Is_Gold_Time_Round_1St_Hour,
        Is_Apply_Ot_Ceiling,
        Past_Midnight_Percent,
        Travel_Min_Mult,
        Travel_Max_Mult,
        Is_Travel_In_Min_Call,
        Ot_Premium,
        Is_Travel_Outside_Mc_Counts_To_Gold,
        Short_Week_Proration_Percent,
        Is_Deleted,
        Is_Multi_Gold_Time_Rule
    )
    SELECT dd.Ot_Rule_Detail_Id,
           dd.Ot_Rule_Header_Id,
           dd.Day_Code,
           dd.Gold_Time_After,
           dd.Is_Gold_Time_Round_1St_Hour,
           dd.Is_Apply_Ot_Ceiling,
           dd.Past_Midnight_Percent,
           dd.Travel_Min_Mult,
           dd.Travel_Max_Mult,
           dd.Is_Travel_In_Min_Call,
           dd.Ot_Premium,
           dd.Is_Travel_Outside_Mc_Counts_To_Gold,
           dd.Short_Week_Proration_Percent,
           dd.Is_Deleted,
           dd.Is_Multi_Gold_Time_Rule
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Ot_Rule_Detail_Id = dd.Ot_Rule_Detail_Id
    WHERE (
              ISNULL(id.Ot_Rule_Header_Id, 0) != ISNULL(dd.Ot_Rule_Header_Id, 0)
              OR ISNULL(id.Day_Code, '') != ISNULL(dd.Day_Code, '')
              OR ISNULL(id.Gold_Time_After, 0) != ISNULL(dd.Gold_Time_After, 0)
              OR ISNULL(id.Is_Gold_Time_Round_1St_Hour, 0) != ISNULL(dd.Is_Gold_Time_Round_1St_Hour, 0)
              OR ISNULL(id.Is_Apply_Ot_Ceiling, 0) != ISNULL(dd.Is_Apply_Ot_Ceiling, 0)
              OR ISNULL(id.Past_Midnight_Percent, 0) != ISNULL(dd.Past_Midnight_Percent, 0)
              OR ISNULL(id.Travel_Min_Mult, 0) != ISNULL(dd.Travel_Min_Mult, 0)
              OR ISNULL(id.Travel_Max_Mult, 0) != ISNULL(dd.Travel_Max_Mult, 0)
              OR ISNULL(id.Is_Travel_In_Min_Call, 0) != ISNULL(dd.Is_Travel_In_Min_Call, 0)
              OR ISNULL(id.Ot_Premium, 0) != ISNULL(dd.Ot_Premium, 0)
              OR ISNULL(id.Is_Travel_Outside_Mc_Counts_To_Gold, 0) != ISNULL(dd.Is_Travel_Outside_Mc_Counts_To_Gold, 0)
              OR ISNULL(id.Short_Week_Proration_Percent, 0) != ISNULL(dd.Short_Week_Proration_Percent, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Is_Multi_Gold_Time_Rule, 0) != ISNULL(dd.Is_Multi_Gold_Time_Rule, 0)
          );
END;
GO