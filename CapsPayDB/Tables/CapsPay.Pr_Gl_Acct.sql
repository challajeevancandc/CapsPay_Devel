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
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pr_Gl_Acct] ADD CONSTRAINT [PK_Pr_Gl_Acct] PRIMARY KEY CLUSTERED  ([Glacct_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pr_Gl_Acct] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Gl_Acct_Eor_Id_Aa_Eor] FOREIGN KEY ([Eor_Id]) REFERENCES [CapsPay].[Aa_Eor] ([Eor_Id])
GO
ALTER TABLE [CapsPay].[Pr_Gl_Acct] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Gl_Acct_Overhead_Type_Id_Cc_Overhead_Type] FOREIGN KEY ([Overhead_Type_Id]) REFERENCES [CapsPay].[Cc_Overhead_Type] ([Overhead_Type_Id])
GO
