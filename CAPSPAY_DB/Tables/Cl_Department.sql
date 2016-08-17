CREATE TABLE [CapsPay].[Cl_Department]
(
[Department_Id] [tinyint] NOT NULL IDENTITY(1, 1),
[Department_Name] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Department_Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Value_Number] [decimal] (12, 6) NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
)
GO
ALTER TABLE [CapsPay].[Cl_Department] ADD CONSTRAINT [PK__Cl_Depar__151675F1873F99EB] PRIMARY KEY CLUSTERED  ([Department_Id])
GO
