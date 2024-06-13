CREATE TABLE [CapsPay].[Ax_Union_Holiday]
(
[Union_Holiday_Id] [int] NOT NULL IDENTITY(7850, 1) NOT FOR REPLICATION,
[Holiday_Def_Id] [smallint] NULL,
[Contract_Id] [int] NULL,
[Union_Local_Id] [int] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Ax_Union_Holiday] PRIMARY KEY CLUSTERED 
(
	[Union_Holiday_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Ax_Union_Holiday] )
--)
--GO
CREATE NONCLUSTERED INDEX [IX_Ax_Union_Holiday_Contract_Id_Is_Deleted] ON [CapsPay].[Ax_Union_Holiday] ([Contract_Id], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ax_Union_Holiday_Contract_Id_Union_Local_Id_Is_Deleted] ON [CapsPay].[Ax_Union_Holiday] ([Contract_Id], [Union_Local_Id], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ax_Union_Holiday_Holiday_Def_Id_Is_Deleted] ON [CapsPay].[Ax_Union_Holiday] ([Holiday_Def_Id], [Is_Deleted]) INCLUDE ([Contract_Id], [Union_Holiday_Id], [Union_Local_Id], [Update_Count], [Updated_By], [Updated_On]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ax_Union_Holiday_Is_Deleted] ON [CapsPay].[Ax_Union_Holiday] ([Is_Deleted]) INCLUDE ([Holiday_Def_Id], [Union_Local_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ax_Union_Holiday_Union_Local_Id_Is_Deleted] ON [CapsPay].[Ax_Union_Holiday] ([Union_Local_Id], [Is_Deleted]) INCLUDE ([Holiday_Def_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Ax_Union_Holiday] WITH NOCHECK ADD CONSTRAINT [FK_Ax_Union_Holiday_Contract_Id_Hg_Contract] FOREIGN KEY ([Contract_Id]) REFERENCES [CapsPay].[Hg_Contract] ([Contract_Id])
GO
ALTER TABLE [CapsPay].[Ax_Union_Holiday] WITH NOCHECK ADD CONSTRAINT [FK_Ax_Union_Holiday_Holiday_Def_Id_Su_Holiday_Def] FOREIGN KEY ([Holiday_Def_Id]) REFERENCES [CapsPay].[Su_Holiday_Def] ([Holiday_Def_Id])
GO
ALTER TABLE [CapsPay].[Ax_Union_Holiday] WITH NOCHECK ADD CONSTRAINT [FK_Ax_Union_Holiday_Union_Local_Id_Ax_Union_Local] FOREIGN KEY ([Union_Local_Id]) REFERENCES [CapsPay].[Ax_Union_Local] ([Union_Local_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Ax_Union_Holiday]
ON [CapsPay].[Ax_Union_Holiday]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Ax_Union_Holiday
    (
        Union_Holiday_Id,
        Holiday_Def_Id,
        Contract_Id,
        Union_Local_Id,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By
    )
    SELECT dd.Union_Holiday_Id,
           dd.Holiday_Def_Id,
           dd.Contract_Id,
           dd.Union_Local_Id,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Union_Holiday_Id = dd.Union_Holiday_Id
    WHERE (
              ISNULL(id.Holiday_Def_Id, 0) != ISNULL(dd.Holiday_Def_Id, 0)
              OR ISNULL(id.Contract_Id, 0) != ISNULL(dd.Contract_Id, 0)
              OR ISNULL(id.Union_Local_Id, 0) != ISNULL(dd.Union_Local_Id, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              
          );
END;
GO