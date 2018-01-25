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
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cf_Wc_Group] ADD CONSTRAINT [PK_Cf_Wc_Group] PRIMARY KEY CLUSTERED  ([Wc_Group_Id]) ON [PRIMARY]
GO
