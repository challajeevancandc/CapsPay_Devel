CREATE TABLE [CapsPay].[Pr_Garnishment_Type]
(
[Garnishment_Type_Id] [tinyint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Garnishment_Type] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Garnishment_Type_Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Value_Number] [decimal] (12, 6) NULL,
[Gl_Acct] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pr_Garnishment_Type] ADD CONSTRAINT [PK__Pr_Garni__69C1F90DE9BB5263] PRIMARY KEY CLUSTERED  ([Garnishment_Type_Id]) ON [PRIMARY]
GO
