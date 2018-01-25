CREATE TABLE [CapsPay].[Hg_Change_Of_Day_Rule]
(
[Hg_Change_Of_Day_Rule_Id] [int] NOT NULL IDENTITY(29, 1) NOT FOR REPLICATION,
[Rule_Name] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Active] [bit] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_Change_Of_Day_Rule] ADD CONSTRAINT [PK_Hg_Change_Of_Day_Rule] PRIMARY KEY CLUSTERED  ([Hg_Change_Of_Day_Rule_Id]) ON [PRIMARY]
GO
