CREATE TABLE [CapsPay].[Eo_Eor_Employee_I9_Document_Check_List]
(
[Eor_Employee_I9_Document_Check_List_Id] [smallint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Document_Id] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Document_Description] [varchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Mandatory] [bit] NULL,
[List_Type] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Updated_By] [int] NULL,
[Updated_ON] [datetime] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_I9_Document_Check_List] ADD CONSTRAINT [PK__Eo_Eor_E__0D7BA485B271DCDA] PRIMARY KEY CLUSTERED  ([Eor_Employee_I9_Document_Check_List_Id]) ON [PRIMARY]
GO
