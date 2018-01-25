CREATE TABLE [CapsPay].[Cl_Client_Type]
(
[Client_Type_Id] [tinyint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Client_Type] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Client_Type_Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Value_Number] [decimal] (12, 6) NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cl_Client_Type] ADD CONSTRAINT [PK__Cl_Clien__4D9E1E0FE6803232] PRIMARY KEY CLUSTERED  ([Client_Type_Id]) ON [PRIMARY]
GO
