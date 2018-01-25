CREATE TABLE [CapsPay].[Ax_Work_Comp_Def]
(
[Ax_Work_Comp_Def_Id] [smallint] NOT NULL IDENTITY(154, 1) NOT FOR REPLICATION,
[Work_Comp_Type] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Contract_Type_Id] [smallint] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Ax_Work_Comp_Def] ADD CONSTRAINT [PK_Ax_Work_Comp_Def] PRIMARY KEY CLUSTERED  ([Ax_Work_Comp_Def_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Ax_Work_Comp_Def] WITH NOCHECK ADD CONSTRAINT [FK_Ax_Work_Comp_Def_Contract_Type_Id_Hg_Contract_Type] FOREIGN KEY ([Contract_Type_Id]) REFERENCES [CapsPay].[Hg_Contract_Type] ([Contract_Type_Id])
GO
