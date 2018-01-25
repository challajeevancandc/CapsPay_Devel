CREATE TABLE [CapsPay].[Hg_Rest_Violation_Rule]
(
[Hg_Rest_Violation_Rule_Id] [int] NOT NULL IDENTITY(98, 1) NOT FOR REPLICATION,
[Rule_Name] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Active] [bit] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_Rest_Violation_Rule] ADD CONSTRAINT [PK_Hg_Rest_Violation_Rule] PRIMARY KEY CLUSTERED  ([Hg_Rest_Violation_Rule_Id]) ON [PRIMARY]
GO
