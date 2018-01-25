CREATE TABLE [CapsPay].[Hg_Ot_Rule_Multiplier]
(
[Ot_Rule_Multiplier_Id] [int] NOT NULL IDENTITY(1735, 1) NOT FOR REPLICATION,
[Rule_Sort_Index] [int] NULL,
[Rule_Multiplier_Name] [varchar] (128) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_Ot_Rule_Multiplier] ADD CONSTRAINT [PK_Hg_Ot_Rule_Multiplier] PRIMARY KEY CLUSTERED  ([Ot_Rule_Multiplier_Id]) ON [PRIMARY]
GO
