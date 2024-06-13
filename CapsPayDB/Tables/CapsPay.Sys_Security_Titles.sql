CREATE TABLE [CapsPay].[Sys_Security_Titles]
(
[Title_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Title_Name] [varchar] (300) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Sys_Security_Titles] PRIMARY KEY CLUSTERED
(
	[Title_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Sys_Security_Titles])
--)
--GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Sys_Security_Titles]
ON [CapsPay].[Sys_Security_Titles]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Sys_Security_Titles (Title_Id,
                                                                   Title_Name)
    SELECT      dd.Title_Id,
                dd.Title_Name
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Title_Id = dd.Title_Id
     WHERE      (ISNULL(id.Title_Name, '') != ISNULL(dd.Title_Name, ''));
END;

GO