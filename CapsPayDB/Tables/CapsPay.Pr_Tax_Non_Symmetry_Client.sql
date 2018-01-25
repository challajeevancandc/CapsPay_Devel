CREATE TABLE [CapsPay].[Pr_Tax_Non_Symmetry_Client]
(
[Tax_Non_Symmetry_Client_Id] [smallint] NOT NULL IDENTITY(2, 1) NOT FOR REPLICATION,
[Tax_Non_Symmetry_Id] [smallint] NULL,
[Client_Id] [int] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Pr_Tax_Non_Symmetry_Client_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Pr_Tax_Non_Symmetry_Client_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pr_Tax_Non_Symmetry_Client] ADD CONSTRAINT [PK_Pr_Tax_Non_Symmetry_Client] PRIMARY KEY CLUSTERED  ([Tax_Non_Symmetry_Client_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pr_Tax_Non_Symmetry_Client] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Tax_Non_Symmetry_Client_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
ALTER TABLE [CapsPay].[Pr_Tax_Non_Symmetry_Client] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Tax_Non_Symmetry_Client_Tax_Non_Symmetry_Id_Pr_Tax_Non_Symmetry] FOREIGN KEY ([Tax_Non_Symmetry_Id]) REFERENCES [CapsPay].[Pr_Tax_Non_Symmetry] ([Tax_Non_Symmetry_Id])
GO
