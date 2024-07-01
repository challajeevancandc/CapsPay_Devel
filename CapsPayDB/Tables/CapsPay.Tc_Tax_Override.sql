CREATE TABLE CapsPay.Tc_Tax_Override
(
    Tc_Tax_Override_Id BIGINT NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
    Timecard_Header_Id BIGINT NOT NULL,
    Tax_Type_Id INT NOT NULL,
    Tax_Override_Amount DECIMAL(18, 2),
    Is_Deleted BIT NOT NULL CONSTRAINT [DF_Tc_Tax_Override_Is_Deleted]
        DEFAULT ((0)),
    Created_By INT,
    Calculated_Tax DECIMAL(18, 2)
    --[Valid_From] [DATETIME2](7) GENERATED ALWAYS AS ROW START NOT NULL,
    --[Valid_To] [DATETIME2](7) GENERATED ALWAYS AS ROW END NOT NULL
        CONSTRAINT PK_Tc_Tax_Override
        PRIMARY KEY CLUSTERED ([Tc_Tax_Override_id] ASC)
        WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON,
              ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF
             ) ON [PRIMARY],
    --PERIOD FOR SYSTEM_TIME([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH (SYSTEM_VERSIONING = ON (HISTORY_TABLE = [HIST].Tc_Tax_Override));
--GO
---INDEXES---
CREATE NONCLUSTERED INDEX [IX_Tc_Tax_Override_Timecard_Header_Id_Is_Deleted_Tax_Override_Amount] ON [CapsPay].[Tc_Tax_Override] ([Timecard_Header_Id], [Is_Deleted],[Tax_Override_Amount]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Tax_Override_Timecard_Header_Id_Is_Deleted] ON [CapsPay].[Tc_Tax_Override] ([Timecard_Header_Id], [Is_Deleted]) INCLUDE ([Tax_Type_Id], [Tax_Override_Amount]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Tax_Override_Is_Deleted_Tax_Override_Amount] ON [CapsPay].[Tc_Tax_Override] ([Is_Deleted],[Tax_Override_Amount]) INCLUDE ([Timecard_Header_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Tax_Override_Is_Deleted] ON [CapsPay].[Tc_Tax_Override] ([Is_Deleted]) INCLUDE ([Timecard_Header_Id], [Tax_Type_Id], [Tax_Override_Amount]) ON [PRIMARY]
GO

ALTER TABLE [CapsPay].[Tc_Tax_Override] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Tax_Override_Timecard_Header_Id_Tc_Timecard_Header] FOREIGN KEY ([Timecard_Header_Id]) REFERENCES [CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Id])
GO


SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Tc_Tax_Override]
ON [CapsPay].[Tc_Tax_Override]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Tc_Tax_Override (Tc_Tax_Override_Id,
                                                               Timecard_Header_Id,
                                                               Tax_Type_Id,
                                                               Tax_Override_Amount,
                                                               Is_Deleted,
                                                               Created_By,
                                                               Calculated_Tax)
    SELECT      dd.Tc_Tax_Override_Id,
                dd.Timecard_Header_Id,
                dd.Tax_Type_Id,
                dd.Tax_Override_Amount,
                dd.Is_Deleted,
                dd.Created_By,
                dd.Calculated_Tax
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Tc_Tax_Override_Id = dd.Tc_Tax_Override_Id
     WHERE      (   ISNULL(id.Timecard_Header_Id, 0) != ISNULL(dd.Timecard_Header_Id, 0)
               OR   ISNULL(id.Tax_Type_Id, 0) != ISNULL(dd.Tax_Type_Id, 0)
               OR   ISNULL(id.Tax_Override_Amount, 0) != ISNULL(dd.Tax_Override_Amount, 0)
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Created_By, 0) != ISNULL(dd.Created_By, 0)
               OR   ISNULL(id.Calculated_Tax, 0) != ISNULL(dd.Calculated_Tax, 0));
END;

GO