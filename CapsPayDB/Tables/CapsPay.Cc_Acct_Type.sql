CREATE TABLE [CapsPay].[Cc_Acct_Type]
(
[Acct_Type_Id] [tinyint] NOT NULL IDENTITY(17, 1) NOT FOR REPLICATION,
[Acct_Type] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Cc_Acct_Type_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Cc_Acct_Type_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cc_Acct_Type] ADD CONSTRAINT [PK_Cc_Acct_Type] PRIMARY KEY CLUSTERED  ([Acct_Type_Id]) ON [PRIMARY]
GO
