CREATE TABLE [CapsPay].[Cl_Client_Training_Trust_Limit_Met]
(
[Client_Training_Trust_Limit_Met_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Client_Id] [int] NULL,
[Training_Trust_Limit_Met] [varchar] (4),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Cl_Client_Training_Trust_Limit_Met_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Cl_Client_Training_Trust_Limit_Met_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cl_Client_Training_Trust_Limit_Met] ADD CONSTRAINT [PK_Cl_Client_Training_Trust_Limit_Met] PRIMARY KEY CLUSTERED  ([Client_Training_Trust_Limit_Met_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cl_Client_Training_Trust_Limit_Met] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Client_Training_Trust_Limit_Met_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO