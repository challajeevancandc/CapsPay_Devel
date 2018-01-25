CREATE TABLE [CapsPay].[Cl_Client_Fee_Loc]
(
[Client_Fee_Loc_Id] [int] NOT NULL IDENTITY(2426, 1) NOT FOR REPLICATION,
[Fee_Type_Id] [int] NULL,
[Client_Id] [int] NULL,
[Location_Id] [smallint] NULL,
[Rate] [decimal] (16, 6) NULL,
[Limit] [decimal] (16, 2) NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Cl_Client_Fee_Loc_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Cl_Client_Fee_Loc_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cl_Client_Fee_Loc] ADD CONSTRAINT [PK_Cl_Client_Fee_Loc] PRIMARY KEY CLUSTERED  ([Client_Fee_Loc_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cl_Client_Fee_Loc] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Client_Fee_Loc_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
ALTER TABLE [CapsPay].[Cl_Client_Fee_Loc] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Client_Fee_Loc_Fee_Type_Id_Cf_Fee_Type] FOREIGN KEY ([Fee_Type_Id]) REFERENCES [CapsPay].[Cf_Fee_Type] ([Fee_Type_Id])
GO
ALTER TABLE [CapsPay].[Cl_Client_Fee_Loc] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Client_Fee_Loc_Location_Id_Su_Location] FOREIGN KEY ([Location_Id]) REFERENCES [CapsPay].[Su_Location] ([Location_Id])
GO
