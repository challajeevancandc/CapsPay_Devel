CREATE TABLE [CapsPay].[Su_Holiday_Def]
(
[Holiday_Def_Id] [smallint] NOT NULL IDENTITY(20, 1) NOT FOR REPLICATION,
[Holiday_Code] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Holiday_Name] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Holiday_Order] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Holiday_Group] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Su_Holiday_Def] ADD CONSTRAINT [PK_Su_Holiday_Def] PRIMARY KEY CLUSTERED  ([Holiday_Def_Id]) ON [PRIMARY]
GO
