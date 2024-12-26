CREATE TABLE [CapsPay].[Hg_Ot_Rule]
(
[Ot_Rule_Id] [smallint] NOT NULL IDENTITY(399, 1) NOT FOR REPLICATION,
[Rule_Name] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Standard_Rule] [bit] NULL,
[Is_Active] [bit] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Hg_Ot_Rule] PRIMARY KEY CLUSTERED 
(
	[Ot_Rule_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Hg_Ot_Rule] )
--)
--GO
GO
EXEC sp_addextendedproperty N'MS_Description', 'if Y, then day 7 rule is for Sunday', 'SCHEMA', N'CapsPay', 'TABLE', N'Hg_Ot_Rule', 'COLUMN', N'Is_Active'
GO
EXEC sp_addextendedproperty N'MS_Description', 'look back at prev week to see if the first day of this week is not the first day worked after a two-day break', 'SCHEMA', N'CapsPay', 'TABLE', N'Hg_Ot_Rule', 'COLUMN', N'Is_Standard_Rule'
GO
