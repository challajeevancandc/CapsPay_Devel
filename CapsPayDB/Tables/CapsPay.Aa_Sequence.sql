CREATE TABLE [CapsPay].[Aa_Sequence]
(
[Sequence] [int] NOT NULL,
[Word] [varchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Aa_Sequence] PRIMARY KEY CLUSTERED 
(
	[Sequence] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Aa_Sequence] )
--)
--GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Aa_Sequence]
ON [CapsPay].[Aa_Sequence]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Caps_Pay_Payroll_History.HIST.Aa_Sequence
    (
        Sequence,
        Word
    )
    SELECT dd.Sequence,
           dd.Word
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Sequence = dd.Sequence
    WHERE (ISNULL(id.Word, '') != ISNULL(dd.Word, ''));
END;
GO