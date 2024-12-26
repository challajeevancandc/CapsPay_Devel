CREATE TABLE [CapsPay].[Cf_Wc_Group]
(
[Wc_Group_Id] [int] NOT NULL IDENTITY(659, 1) NOT FOR REPLICATION,
[Wc_Group] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Ot_Premium] [bit] NULL CONSTRAINT [DF_Cf_Wc_Group_Is_Ot_Premium] DEFAULT ((0)),
[Is_Exclude_Corp] [bit] NULL CONSTRAINT [DF_Cf_Wc_Group_Is_Exclude_Corp] DEFAULT ((0)),
[Exp_Ratio] [decimal] (16, 4) NULL CONSTRAINT [DF_Cf_Wc_Group_Exp_Ratio] DEFAULT ((0.0000)),
[Exp_Gl_Acct] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Lia_Gl_Acct] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Rev_Gl_Acct] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Active] [bit] NULL CONSTRAINT [DF_Cf_Wc_Group_Is_Active] DEFAULT ((1)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Cf_Wc_Group_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Cf_Wc_Group_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Cf_Wc_Group] PRIMARY KEY CLUSTERED 
(
	[Wc_Group_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cf_Wc_Group] )
--)
--GO
