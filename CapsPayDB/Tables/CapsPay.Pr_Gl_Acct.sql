CREATE TABLE [CapsPay].[Pr_Gl_Acct]
(
[Glacct_Id] [int] NOT NULL IDENTITY(4741, 1) NOT FOR REPLICATION,
[Eor_Id] [tinyint] NULL CONSTRAINT [DF_Pr_Gl_Acct_Eor_Id] DEFAULT ((1)),
[Gl_Acct] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (80) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Overhead_Type_Id] [smallint] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Pr_Gl_Acct_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Pr_Gl_Acct_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Oracle_Gl_Acct] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Oracle_Extras_Gl_Acct] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Pr_Gl_Acct] PRIMARY KEY CLUSTERED
(
	[Glacct_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Pr_Gl_Acct] )
--)
ALTER TABLE [CapsPay].[Pr_Gl_Acct] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Gl_Acct_Eor_Id_Aa_Eor] FOREIGN KEY ([Eor_Id]) REFERENCES [CapsPay].[Aa_Eor] ([Eor_Id])
GO
ALTER TABLE [CapsPay].[Pr_Gl_Acct] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Gl_Acct_Overhead_Type_Id_Cc_Overhead_Type] FOREIGN KEY ([Overhead_Type_Id]) REFERENCES [CapsPay].[Cc_Overhead_Type] ([Overhead_Type_Id])
GO
