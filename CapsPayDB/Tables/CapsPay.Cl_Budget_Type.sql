CREATE TABLE [CapsPay].[Cl_Budget_Type]
(
[Budget_Type_Id] [tinyint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Budget_Type] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Budget_Type_Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Value_Number] [decimal] (12, 6) NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cl_Budget_Type] ADD CONSTRAINT [PK__Cl_Budge__DADF542D4604C374] PRIMARY KEY CLUSTERED  ([Budget_Type_Id]) ON [PRIMARY]
GO
