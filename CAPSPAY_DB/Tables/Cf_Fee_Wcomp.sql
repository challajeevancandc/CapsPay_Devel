CREATE TABLE [CapsPay].[Cf_Fee_Wcomp]
(
[Fee_Wcomp_Id] [int] NOT NULL IDENTITY(545, 1) NOT FOR REPLICATION,
[Eor_Id] [tinyint] NULL,
[Fee_Type_Id] [int] NULL,
[Client_Id] [int] NULL,
[Work_Comp_Type] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Cf_Fee_Wcomp_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Cf_Fee_Wcomp_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
)
GO
ALTER TABLE [CapsPay].[Cf_Fee_Wcomp] ADD CONSTRAINT [PK_Cf_Fee_Wcomp] PRIMARY KEY CLUSTERED  ([Fee_Wcomp_Id])
GO
ALTER TABLE [CapsPay].[Cf_Fee_Wcomp] WITH NOCHECK ADD CONSTRAINT [FK_Cf_Fee_Wcomp_Fee_Type_Id_Cf_Fee_Type] FOREIGN KEY ([Fee_Type_Id]) REFERENCES [CapsPay].[Cf_Fee_Type] ([Fee_Type_Id])
GO
