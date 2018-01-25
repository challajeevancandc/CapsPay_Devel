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
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_Consec_Day_Rule] ADD CONSTRAINT [PK_Hg_Consec_Day_Rule] PRIMARY KEY CLUSTERED  ([Hg_Consec_Day_Rule_Id]) ON [PRIMARY]
GO
