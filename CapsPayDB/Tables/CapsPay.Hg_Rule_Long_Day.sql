CREATE TABLE [CapsPay].[Hg_Rule_Long_Day]
(
[Rule_Long_Day_Id] [int] NOT NULL IDENTITY(20, 1) NOT FOR REPLICATION,
[Long_Day_Name] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Number_Of_Hours] [decimal] (9, 2) NULL,
[Penalty_Start_Hours] [decimal] (9, 2) NULL,
[Is_Elapsed_Hours] [bit] NULL,
[Is_Include_Travel] [bit] NULL,
[Is_Replace_Hours_After_Penalty] [bit] NULL,
[Is_Active] [bit] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_Rule_Long_Day] ADD CONSTRAINT [PK_Hg_Rule_Long_Day] PRIMARY KEY CLUSTERED  ([Rule_Long_Day_Id]) ON [PRIMARY]
GO
