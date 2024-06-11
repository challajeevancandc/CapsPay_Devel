CREATE TABLE [CapsPay].[Pr_Tax_States]
(
[Pr_Tax_States_Id] [smallint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[State_Num] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[State_Code] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Default_Fed_W4] [bit] NULL CONSTRAINT [DF_Pr_Tax_States_Is_Default_Fed_W4] DEFAULT ((0)),
[State_Name] [varchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Pr_Tax_States_Is_Deleted] DEFAULT ((0)),
[Created_On] [datetime] NULL CONSTRAINT [DF_Pr_Tax_States_Created_On] DEFAULT (getdate()),
[Updated_On] [datetime] NULL CONSTRAINT [DF_Pr_Tax_States_Updated_On] DEFAULT (getdate()),
[Updated_By] [int] NULL,
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
[Is_Nondiscretionary] [BIT] NOT NULL CONSTRAINT [DF_Pr_Tax_States_Is_Nondiscretionary] DEFAULT((0)),
[Is_Affects_MP_Rule] [BIT] NOT NULL CONSTRAINT [DF_Pr_Tax_States_Is_Affects_MP_Rule] DEFAULT((0)),
[Is_Affects_OT_Rule] [BIT] NOT NULL CONSTRAINT [DF_Pr_Tax_States_Is_Affects_OT_Rule] DEFAULT((0))
CONSTRAINT [PK_Pr_Tax_States] PRIMARY KEY CLUSTERED
(
	[Pr_Tax_States_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Pr_Tax_States])
--)
--GO
