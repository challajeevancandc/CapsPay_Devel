CREATE TABLE [CapsPay].[Hg_Consec_Day_Rule]
(
[Hg_Consec_Day_Rule_Id] [int] NOT NULL IDENTITY(252, 1) NOT FOR REPLICATION,
[Rule_Name] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Any_2_Idle_Days_Break_Wk] [bit] NULL,
[Must_Work_Before] [smallint] NULL CONSTRAINT [DF_Hg_Consec_Day_Rule_Must_Work_Before] DEFAULT ((0)),
[Must_Work_After] [smallint] NULL CONSTRAINT [DF_Hg_Consec_Day_Rule_Must_Work_After] DEFAULT ((0)),
[Is_Idle_Before_After_Ok] [bit] NULL,
[Is_Must_Be_Day_1_5] [bit] NULL CONSTRAINT [DF_Hg_Consec_Day_Rule_Is_Must_Be_Day_1_5] DEFAULT ((0)),
[Rounding_Mins] [int] NULL CONSTRAINT [DF_Hg_Consec_Day_Rule_Rounding_Mins] DEFAULT ((0)),
[Is_Work] [bit] NULL CONSTRAINT [DF_Hg_Consec_Day_Rule_Is_Work] DEFAULT ((0)),
[Is_Active] [bit] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Hg_Consec_Day_Rule] PRIMARY KEY CLUSTERED 
(
	[Hg_Consec_Day_Rule_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Hg_Consec_Day_Rule] )
--)
--GO
