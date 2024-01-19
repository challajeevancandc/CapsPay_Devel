CREATE TABLE [CapsPay].[Pr_Tax_States]
(
[Pr_Tax_States_Id] [smallint] NOT NULL IDENTITY(1, 1),
[State_Num] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[State_Code] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Default_Fed_W4] [bit] NULL CONSTRAINT [DF_Pr_Tax_States_Is_Default_Fed_W4] DEFAULT ((0)),
[State_Name] [varchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF__Pr_Tax_St__Is_De__267EB32D] DEFAULT ((0)),
[Created_On] [datetime] NULL CONSTRAINT [DF__Pr_Tax_St__Creat__2772D766] DEFAULT (getdate()),
[Updated_On] [datetime] NULL CONSTRAINT [DF__Pr_Tax_St__Updat__2866FB9F] DEFAULT (getdate()),
[Updated_By] [int] NULL,
[Is_Nondiscretionary] [BIT] NOT NULL DEFAULT((0)),
[Is_Affects_MP_Rule] [BIT] NOT NULL DEFAULT((0)),
[Is_Affects_OT_Rule] [BIT] NOT NULL DEFAULT((0))
)
GO
ALTER TABLE [CapsPay].[Pr_Tax_States] ADD CONSTRAINT [PK__Pr_Tax_S__1E472F7970EBEBBD] PRIMARY KEY CLUSTERED  ([Pr_Tax_States_Id])
GO
