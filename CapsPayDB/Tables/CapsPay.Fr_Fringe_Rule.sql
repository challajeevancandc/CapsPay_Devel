CREATE TABLE [CapsPay].[Fr_Fringe_Rule]
(
[Fr_Fringe_Rule_Id] [int] NOT NULL IDENTITY(752, 1) NOT FOR REPLICATION,
[Fringe_Code] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Fringe_Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Fr_Fringe_Rule] ADD CONSTRAINT [PK_Fr_Fringe_Rule] PRIMARY KEY CLUSTERED  ([Fr_Fringe_Rule_Id]) ON [PRIMARY]
GO
