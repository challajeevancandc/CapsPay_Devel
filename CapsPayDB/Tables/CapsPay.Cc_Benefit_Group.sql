CREATE TABLE [CapsPay].[Cc_Benefit_Group]
(
[Benefit_Group_Id] [tinyint] NOT NULL IDENTITY(6, 1) NOT FOR REPLICATION,
[Benefit_Group] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_Line_1] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_Line_2] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[City] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[State] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Zip] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Country] [varchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Phone1] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Email] [varchar] (90) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Cc_Benefit_Group_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Cc_Benefit_Group_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Cc_Benefit_Group] PRIMARY KEY CLUSTERED 
(
	[Benefit_Group_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cc_Benefit_Group] )
--)
--GO
