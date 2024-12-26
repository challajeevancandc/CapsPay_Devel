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
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Hg_Rule_Long_Day] PRIMARY KEY CLUSTERED
(
	[Rule_Long_Day_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Hg_Rule_Long_Day] )
--)
--GO
GO