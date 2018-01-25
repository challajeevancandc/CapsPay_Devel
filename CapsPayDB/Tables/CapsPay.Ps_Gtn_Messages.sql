CREATE TABLE [CapsPay].[Ps_Gtn_Messages]
(
[Gtn_Messages_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Invoice_Group_Id] [bigint] NULL,
[Pay_Sheet_Id] [bigint] NULL,
[Message_Type] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Message] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Ps_Gtn_Messages_Is_Deleted] DEFAULT ((0)),
[Created_On] [datetime] NULL CONSTRAINT [DF_Ps_Gtn_Messages_Created_On] DEFAULT ((0)),
[Created_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Ps_Gtn_Messages] ADD CONSTRAINT [PK_Ps_Gtn_Messages] PRIMARY KEY CLUSTERED  ([Gtn_Messages_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Ps_Gtn_Messages] WITH NOCHECK ADD CONSTRAINT [FK_Ps_Gtn_Messages_Invoice_Group_Id_Pr_Invoice_Group] FOREIGN KEY ([Invoice_Group_Id]) REFERENCES [CapsPay].[Pr_Invoice_Group] ([Invoice_Group_Id])
GO
ALTER TABLE [CapsPay].[Ps_Gtn_Messages] WITH NOCHECK ADD CONSTRAINT [FK_Ps_Gtn_Messages_Pay_Sheet_Id_Ps_Pay_Sheet] FOREIGN KEY ([Pay_Sheet_Id]) REFERENCES [CapsPay].[Ps_Pay_Sheet] ([Pay_Sheet_Id])
GO
