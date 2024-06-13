CREATE TABLE [CapsPay].[Sys_Security_Question]
(
[Security_Question_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Security_Question_Text] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Sys_Security_Question] PRIMARY KEY CLUSTERED
(
	[Security_Question_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Sys_Security_Question])
--)
--GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Sys_Security_Question]
ON [CapsPay].[Sys_Security_Question]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Sys_Security_Question (Security_Question_Id,
                                                                     Security_Question_Text)
    SELECT      dd.Security_Question_Id,
                dd.Security_Question_Text
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Security_Question_Id = dd.Security_Question_Id
     WHERE      (ISNULL(id.Security_Question_Text, '') != ISNULL(dd.Security_Question_Text, ''));
END;

GO