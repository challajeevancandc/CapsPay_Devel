CREATE TABLE [CapsPay].[Su_Minor_Trust]
(
[Minor_Trust_Id] [tinyint] NOT NULL IDENTITY(7, 1) NOT FOR REPLICATION,
[State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Percentage] [decimal] (5, 2) NULL,
[Minimum_Contract_Amount] [decimal] (9, 2) NULL CONSTRAINT [DF_Su_Minor_Trust_Minimum_Contract_Amount] DEFAULT ((0.00)),
[Cutoff_Age] [int] NULL,
[Is_Talent_Only] [bit] NULL CONSTRAINT [DF_Su_Minor_Trust_Is_Talent_Only] DEFAULT ((0)),
[Gl_Acct] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Su_Minor_Trust] ADD CONSTRAINT [PK_Su_Minor_Trust] PRIMARY KEY CLUSTERED  ([Minor_Trust_Id]) ON [PRIMARY]
GO
