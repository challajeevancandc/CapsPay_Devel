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
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_Ot_Rule] ADD CONSTRAINT [PK_Hg_Ot_Rule] PRIMARY KEY CLUSTERED  ([Ot_Rule_Id]) ON [PRIMARY]
GO
EXEC sp_addextendedproperty N'MS_Description', 'if Y, then day 7 rule is for Sunday', 'SCHEMA', N'CapsPay', 'TABLE', N'Hg_Ot_Rule', 'COLUMN', N'Is_Active'
GO
EXEC sp_addextendedproperty N'MS_Description', 'look back at prev week to see if the first day of this week is not the first day worked after a two-day break', 'SCHEMA', N'CapsPay', 'TABLE', N'Hg_Ot_Rule', 'COLUMN', N'Is_Standard_Rule'
GO
