CREATE TABLE [CapsPay].[Su_Holiday_Def]
(
[Holiday_Def_Id] [smallint] NOT NULL IDENTITY(20, 1) NOT FOR REPLICATION,
[Holiday_Code] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Holiday_Name] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Holiday_Order] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Holiday_Group] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Su_Holiday_Def] PRIMARY KEY CLUSTERED
(
	[Holiday_Def_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Su_Holiday_Def])
--)
--GO
GO