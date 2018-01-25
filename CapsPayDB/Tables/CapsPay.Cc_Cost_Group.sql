CREATE TABLE [CapsPay].[Cc_Cost_Group]
(
[Cost_Group_Id] [int] NOT NULL IDENTITY(3255, 1) NOT FOR REPLICATION,
[Eor_Id] [tinyint] NULL,
[Cost_Group] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (60) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Acct_Type] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Cc_Cost_Group_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Cc_Cost_Group_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cc_Cost_Group] ADD CONSTRAINT [PK_Cc_Cost_Group] PRIMARY KEY CLUSTERED  ([Cost_Group_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cc_Cost_Group] WITH NOCHECK ADD CONSTRAINT [FK_Cc_Cost_Group_Eor_Id_Aa_Eor] FOREIGN KEY ([Eor_Id]) REFERENCES [CapsPay].[Aa_Eor] ([Eor_Id])
GO
