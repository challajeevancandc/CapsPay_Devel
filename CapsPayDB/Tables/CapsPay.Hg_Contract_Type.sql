CREATE TABLE [CapsPay].[Hg_Contract_Type]
(
[Contract_Type_Id] [smallint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Contract_Type] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Contract_Type_Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Value_Number] [decimal] (12, 6) NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_Contract_Type] ADD CONSTRAINT [PK__Hg_Contr__460358E3571BA0F2] PRIMARY KEY CLUSTERED  ([Contract_Type_Id]) ON [PRIMARY]
GO
