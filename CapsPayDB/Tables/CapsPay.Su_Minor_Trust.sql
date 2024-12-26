CREATE TABLE [CapsPay].[Su_Minor_Trust]
(
[Minor_Trust_Id] [tinyint] NOT NULL IDENTITY(7, 1) NOT FOR REPLICATION,
[State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Percentage] [decimal] (5, 2) NULL,
[Minimum_Contract_Amount] [decimal] (9, 2) NULL CONSTRAINT [DF_Su_Minor_Trust_Minimum_Contract_Amount] DEFAULT ((0.00)),
[Cutoff_Age] [int] NULL,
[Is_Talent_Only] [bit] NULL CONSTRAINT [DF_Su_Minor_Trust_Is_Talent_Only] DEFAULT ((0)),
[Gl_Acct] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Su_Minor_Trust] PRIMARY KEY CLUSTERED
(
	[Minor_Trust_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Su_Minor_Trust])
--)
--GO


GO
