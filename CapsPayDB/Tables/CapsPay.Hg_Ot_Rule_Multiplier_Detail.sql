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
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Hg_Ot_Rule_Multiplier_Detail] PRIMARY KEY CLUSTERED 
(
	[Ot_Rule_Multiplier_Detail_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Hg_Ot_Rule_Multiplier_Detail] )
--)
--GO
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
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Hg_Ot_Rule_Multiplier_Detail]
ON [CapsPay].[Hg_Ot_Rule_Multiplier_Detail]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Hg_Ot_Rule_Multiplier_Detail
    (
        Ot_Rule_Multiplier_Detail_Id,
        Rule_Multiplier,
        Rule_Hours,
        Ot_Rule_Detail_Id,
        Ot_Rule_Multiplier_Id,
        Is_Deleted,
        Created_On,
        Updated_On,
        Updated_By
    )
    SELECT dd.Ot_Rule_Multiplier_Detail_Id,
           dd.Rule_Multiplier,
           dd.Rule_Hours,
           dd.Ot_Rule_Detail_Id,
           dd.Ot_Rule_Multiplier_Id,
           dd.Is_Deleted,
           dd.Created_On,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Ot_Rule_Multiplier_Detail_Id = dd.Ot_Rule_Multiplier_Detail_Id
    WHERE (
              ISNULL(id.Rule_Multiplier, 0) != ISNULL(dd.Rule_Multiplier, 0)
              OR ISNULL(id.Rule_Hours, 0) != ISNULL(dd.Rule_Hours, 0)
              OR ISNULL(id.Ot_Rule_Detail_Id, 0) != ISNULL(dd.Ot_Rule_Detail_Id, 0)
              OR ISNULL(id.Ot_Rule_Multiplier_Id, 0) != ISNULL(dd.Ot_Rule_Multiplier_Id, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;
GO