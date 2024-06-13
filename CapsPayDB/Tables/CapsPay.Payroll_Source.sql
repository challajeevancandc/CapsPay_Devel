CREATE TABLE [CapsPay].[Payroll_Source](
	[Payroll_Source_Id] [TINYINT] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[Payroll_Source] [VARCHAR](200) NULL
--	[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Payroll_Source] PRIMARY KEY CLUSTERED
(
	[Payroll_Source_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Payroll_Source] )
--)
--GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Payroll_Source]
ON [CapsPay].[Payroll_Source]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Payroll_Source
    (
        Payroll_Source_Id,
        Payroll_Source
    )
    SELECT dd.Payroll_Source_Id,
           dd.Payroll_Source
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Payroll_Source_Id = dd.Payroll_Source_Id
    WHERE (ISNULL(id.Payroll_Source, '') != ISNULL(dd.Payroll_Source, ''));
END;
GO