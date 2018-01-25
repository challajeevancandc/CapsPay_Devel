CREATE TABLE [CapsPay].[Pr_Tax_Non_Symmetry_Location]
(
[Tax_Non_Symmetry_Location_Id] [smallint] NOT NULL IDENTITY(14, 1) NOT FOR REPLICATION,
[Tax_Non_Symmetry_Id] [smallint] NULL,
[Location_Id] [smallint] NULL,
[Location_Level] [int] NULL CONSTRAINT [DF_Pr_Tax_Non_Symmetry_Location_Location_Level] DEFAULT ((0)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Pr_Tax_Non_Symmetry_Location_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Pr_Tax_Non_Symmetry_Location_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pr_Tax_Non_Symmetry_Location] ADD CONSTRAINT [PK_Pr_Tax_Non_Symmetry_Location] PRIMARY KEY CLUSTERED  ([Tax_Non_Symmetry_Location_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pr_Tax_Non_Symmetry_Location] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Tax_Non_Symmetry_Location_Location_Id_Su_Location] FOREIGN KEY ([Location_Id]) REFERENCES [CapsPay].[Su_Location] ([Location_Id])
GO
ALTER TABLE [CapsPay].[Pr_Tax_Non_Symmetry_Location] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Tax_Non_Symmetry_Location_Tax_Non_Symmetry_Id_Pr_Tax_Non_Symmetry] FOREIGN KEY ([Tax_Non_Symmetry_Id]) REFERENCES [CapsPay].[Pr_Tax_Non_Symmetry] ([Tax_Non_Symmetry_Id])
GO
