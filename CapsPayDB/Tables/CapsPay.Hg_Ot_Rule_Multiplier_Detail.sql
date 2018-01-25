CREATE TABLE [CapsPay].[Hg_Ot_Rule_Multiplier_Detail]
(
[Ot_Rule_Multiplier_Detail_Id] [bigint] NOT NULL IDENTITY(1735, 1) NOT FOR REPLICATION,
[Rule_Multiplier] [decimal] (12, 6) NULL,
[Rule_Hours] [decimal] (5, 2) NULL,
[Ot_Rule_Detail_Id] [bigint] NULL,
[Ot_Rule_Multiplier_Id] [int] NULL,
[Is_Deleted] [bit] NULL,
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_Ot_Rule_Multiplier_Detail] ADD CONSTRAINT [PK_Hg_Ot_Rule_Multiplier_Detail] PRIMARY KEY CLUSTERED  ([Ot_Rule_Multiplier_Detail_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Ot_Rule_Multiplier_Detail_Ot_Rule_Detail_Id] ON [CapsPay].[Hg_Ot_Rule_Multiplier_Detail] ([Ot_Rule_Detail_Id]) INCLUDE ([Ot_Rule_Multiplier_Detail_Id], [Ot_Rule_Multiplier_Id], [Rule_Hours], [Rule_Multiplier]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Ot_Rule_Multiplier_Detail_Ot_Rule_Multiplier_Detail_Id] ON [CapsPay].[Hg_Ot_Rule_Multiplier_Detail] ([Ot_Rule_Multiplier_Detail_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Ot_Rule_Multiplier_Detail_Rule_Hours] ON [CapsPay].[Hg_Ot_Rule_Multiplier_Detail] ([Rule_Hours]) INCLUDE ([Ot_Rule_Detail_Id], [Ot_Rule_Multiplier_Detail_Id], [Ot_Rule_Multiplier_Id], [Rule_Multiplier]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_Ot_Rule_Multiplier_Detail] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Ot_Rule_Multiplier_Detail_Ot_Rule_Detail_Id_Hg_Ot_Rule_Detail] FOREIGN KEY ([Ot_Rule_Detail_Id]) REFERENCES [CapsPay].[Hg_Ot_Rule_Detail] ([Ot_Rule_Detail_Id])
GO
ALTER TABLE [CapsPay].[Hg_Ot_Rule_Multiplier_Detail] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Ot_Rule_Multiplier_Detail_Ot_Rule_Multiplier_Id_Hg_Ot_Rule_Multiplier] FOREIGN KEY ([Ot_Rule_Multiplier_Id]) REFERENCES [CapsPay].[Hg_Ot_Rule_Multiplier] ([Ot_Rule_Multiplier_Id])
GO
