CREATE TABLE [CapsPay].[Cf_Fee_Type_Group]
(
[Fee_Type_Group_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Fee_Type_Id] [int] NULL,
[Created_On] [datetime] NULL,
[Created_By] [int] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Cf_Fee_Type_Group_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Cf_Fee_Type_Group_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cf_Fee_Type_Group] ADD CONSTRAINT [PK_Cf_Fee_Type_Group] PRIMARY KEY CLUSTERED ([Fee_Type_Group_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cf_Fee_Type_Group] WITH NOCHECK ADD CONSTRAINT [FK_Cf_Fee_Type_Group_Fee_Type_Id_Cf_Fee_Type] FOREIGN KEY ([Fee_Type_Id]) REFERENCES [CapsPay].[Cf_Fee_Type] ([Fee_Type_Id])
GO

