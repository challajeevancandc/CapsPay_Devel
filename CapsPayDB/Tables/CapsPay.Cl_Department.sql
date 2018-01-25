CREATE TABLE [CapsPay].[Cl_Department]
(
[Department_Id] [tinyint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Department_Name] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Department_Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Value_Number] [decimal] (12, 6) NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cl_Department] ADD CONSTRAINT [PK__Cl_Depar__151675F1A5BC20B0] PRIMARY KEY CLUSTERED  ([Department_Id]) ON [PRIMARY]
GO
