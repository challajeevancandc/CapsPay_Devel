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
