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
 