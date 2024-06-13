CREATE TABLE [CapsPay].[Hg_Union_Contract]
(
[Union_Contract_Id] [int] NOT NULL IDENTITY(6356, 1) NOT FOR REPLICATION,
[Contract_Id] [int] NULL,
[Union_Local_Id] [int] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Hg_Union_Contract] PRIMARY KEY CLUSTERED
(
	[Union_Contract_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Hg_Union_Contract]
ON [CapsPay].[Hg_Union_Contract]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Hg_Union_Contract
    (
        Union_Contract_Id,
        Contract_Id,
        Union_Local_Id,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By
    )
    SELECT dd.Union_Contract_Id,
           dd.Contract_Id,
           dd.Union_Local_Id,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Union_Contract_Id = dd.Union_Contract_Id
    WHERE (
              ISNULL(id.Contract_Id, 0) != ISNULL(dd.Contract_Id, 0)
              OR ISNULL(id.Union_Local_Id, 0) != ISNULL(dd.Union_Local_Id, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;
GO
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Hg_Union_Contract] )
--)
--GO
CREATE NONCLUSTERED INDEX [ix_hg_union_contract_contract_id_is_deleted] ON [CapsPay].[Hg_Union_Contract] ([Contract_Id], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Union_Contract_Contract_Id_Union_Local_Id_Is_Deleted] ON [CapsPay].[Hg_Union_Contract] ([Contract_Id], [Union_Local_Id], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [ix_hg_union_contract_is_deleted] ON [CapsPay].[Hg_Union_Contract] ([Is_Deleted]) INCLUDE ([Contract_Id], [Union_Local_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [ix_hg_union_contract_union_local_id_is_deleted] ON [CapsPay].[Hg_Union_Contract] ([Union_Local_Id], [Is_Deleted]) INCLUDE ([Contract_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_Union_Contract] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Union_Contract_Contract_Id_Hg_Contract] FOREIGN KEY ([Contract_Id]) REFERENCES [CapsPay].[Hg_Contract] ([Contract_Id])
GO
ALTER TABLE [CapsPay].[Hg_Union_Contract] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Union_Contract_Union_Local_Id_Ax_Union_Local] FOREIGN KEY ([Union_Local_Id]) REFERENCES [CapsPay].[Ax_Union_Local] ([Union_Local_Id])
GO