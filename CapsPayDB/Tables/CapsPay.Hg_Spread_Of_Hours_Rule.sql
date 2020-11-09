CREATE TABLE [CapsPay].[Hg_Spread_Of_Hours_Rule]
(
[Spread_Of_Hours_Rule_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Soh_Rule_Name] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Active] [bit] NULL CONSTRAINT [DF_Hg_Spread_Of_Hours_Rule_Is_Active] DEFAULT ((0)),
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Created_On] [datetime] NULL,
[Created_By] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_Spread_Of_Hours_Rule] ADD CONSTRAINT [PK_Hg_Spread_Of_Hours_Rule] PRIMARY KEY CLUSTERED  ([Spread_Of_Hours_Rule_Id]) ON [PRIMARY]
GO