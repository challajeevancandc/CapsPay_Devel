CREATE TABLE [CapsPay].[Cl_Client_Protocol]
(
[Client_Protocol_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Client_Id] [int] NULL,
[Description] [VARCHAR](1000) NULL,
[Is_Deleted] [BIT] NULL,
[Update_Count] [INT] NULL,
[Updated_On] [DATETIME] NULL,
[Updated_By] [INT] NULL,
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cl_Client_Protocol] ADD CONSTRAINT [PK_Cl_Client_Protocol] PRIMARY KEY CLUSTERED  ([Client_Protocol_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cl_Client_Protocol] ADD CONSTRAINT [FK_Cl_Client_Protocol_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO

