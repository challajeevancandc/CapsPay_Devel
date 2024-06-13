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

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Su_Text]
ON [CapsPay].[Su_Text]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Su_Text (Text_Id,
                                                       Parent_Table,
                                                       Parent_Key,
                                                       Updated_On,
                                                       Comment,
                                                       Is_Show_On_Invoice,
                                                       Is_Deleted,
                                                       Update_Count,
                                                       Updated_By)
    SELECT      dd.Text_Id,
                dd.Parent_Table,
                dd.Parent_Key,
                dd.Updated_On,
                dd.Comment,
                dd.Is_Show_On_Invoice,
                dd.Is_Deleted,
                dd.Update_Count,
                dd.Updated_By
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Text_Id = dd.Text_Id
     WHERE      (   ISNULL(id.Parent_Table, '') != ISNULL(dd.Parent_Table, '')
               OR   ISNULL(id.Parent_Key, 0) != ISNULL(dd.Parent_Key, 0)
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
               OR   ISNULL(id.Comment, '') != ISNULL(dd.Comment, '')
               OR   ISNULL(id.Is_Show_On_Invoice, 0) != ISNULL(dd.Is_Show_On_Invoice, 0)
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0));
END;

GO