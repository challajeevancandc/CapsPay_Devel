CREATE TABLE [CapsPay].[Cl_Project_Category]
(
[Project_Category_Id] [tinyint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Project_Category] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Project_Category_Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Value_Number] [decimal] (12, 6) NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cl_Project_Category] ADD CONSTRAINT [PK__Cl_Proje__17A1F7A606A21029] PRIMARY KEY CLUSTERED  ([Project_Category_Id]) ON [PRIMARY]
GO
