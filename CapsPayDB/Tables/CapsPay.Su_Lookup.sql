CREATE TABLE [CapsPay].[Su_Lookup]
(
[Lookup_Id] [smallint] NOT NULL IDENTITY(294, 1) NOT FOR REPLICATION,
[Lookup_Name] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Value] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Value_Number] [decimal] (12, 6) NULL,
[Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Su_Lookup] ADD CONSTRAINT [PK_Su_Lookup] PRIMARY KEY CLUSTERED  ([Lookup_Id]) ON [PRIMARY]
GO
