CREATE TABLE [CapsPay].[Hg_Meal_Penalty]
(
[Meal_Penalty_Id] [int] NOT NULL IDENTITY(107, 1) NOT FOR REPLICATION,
[Mp_Rule_Num] [int] NULL,
[Mp_Name] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_Meal_Penalty] ADD CONSTRAINT [PK_Hg_Meal_Penalty] PRIMARY KEY CLUSTERED  ([Meal_Penalty_Id]) ON [PRIMARY]
GO
