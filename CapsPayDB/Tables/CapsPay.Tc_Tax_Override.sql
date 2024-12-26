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

