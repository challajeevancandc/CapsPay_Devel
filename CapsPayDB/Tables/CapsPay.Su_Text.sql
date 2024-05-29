CREATE TABLE [CapsPay].[Su_Text]
(
[Text_Id] [int] NOT NULL IDENTITY(498852, 1) NOT FOR REPLICATION,
[Parent_Table] [varchar] (7) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Parent_Key] [bigint] NULL,
[Updated_On] [datetime] NULL,
[Comment] [varchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Show_On_Invoice] [bit] NULL CONSTRAINT [DF_Su_Text_Is_Show_On_Invoice] DEFAULT ((0)),
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Su_Text] ADD CONSTRAINT [PK_Su_Text] PRIMARY KEY CLUSTERED  ([Text_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Su_Text_Parent_Key_Is_Deleted] ON [CapsPay].[Su_Text] ([Parent_Key], [Is_Deleted]) INCLUDE(Updated_On) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Su_Text_Parent_Table_Parent_Key_Is_Deleted] ON [CapsPay].[Su_Text] ([Parent_Table], [Parent_Key], [Is_Deleted]) INCLUDE ([Comment], [Is_Show_On_Invoice]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Su_Text_Parent_Table_Is_Deleted] ON [CapsPay].[Su_Text] ([Parent_Table], [Is_Deleted]) INCLUDE ([Parent_Key], [Comment]) ON [PRIMARY]
GO