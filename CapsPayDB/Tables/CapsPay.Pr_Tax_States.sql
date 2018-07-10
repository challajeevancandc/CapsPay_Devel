CREATE TABLE [CapsPay].[Pr_Tax_States]
(
[Pr_Tax_States_Id] [smallint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[State_Num] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[State_Code] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Default_Fed_W4] [bit] NULL CONSTRAINT [DF_Pr_Tax_States_Is_Default_Fed_W4] DEFAULT ((0)),
[State_Name] [varchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF__Pr_Tax_St__Is_De__5F6D17C6] DEFAULT ((0)),
[Created_On] [datetime] NULL CONSTRAINT [DF__Pr_Tax_St__Creat__60613BFF] DEFAULT (getdate()),
[Updated_On] [datetime] NULL CONSTRAINT [DF__Pr_Tax_St__Updat__61556038] DEFAULT (getdate()),
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pr_Tax_States] ADD CONSTRAINT [PK__Pr_Tax_S__1E472F79DF421DE4] PRIMARY KEY CLUSTERED  ([Pr_Tax_States_Id]) ON [PRIMARY]
GO
