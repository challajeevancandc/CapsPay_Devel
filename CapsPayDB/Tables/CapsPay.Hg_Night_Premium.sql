CREATE TABLE [CapsPay].[Hg_Night_Premium]
(
[Night_Premium_Id] [int] NOT NULL IDENTITY(20, 1) NOT FOR REPLICATION,
[Np_Name] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_Night_Premium] ADD CONSTRAINT [PK_Hg_Night_Premium] PRIMARY KEY CLUSTERED  ([Night_Premium_Id]) ON [PRIMARY]
GO
