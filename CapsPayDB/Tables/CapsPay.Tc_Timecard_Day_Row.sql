CREATE TABLE [CapsPay].[Tc_Timecard_Day_Row]
(
[Timecard_Day_Row_Id] [int] NOT NULL IDENTITY(8, 1) NOT FOR REPLICATION,
[Grid_Row] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Day_Row] ADD CONSTRAINT [PK_Tc_Timecard_Day_Row] PRIMARY KEY CLUSTERED  ([Timecard_Day_Row_Id]) ON [PRIMARY]
GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Tc_Timecard_Day_Row]
ON [CapsPay].[Tc_Timecard_Day_Row]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Tc_Timecard_Day_Row (Timecard_Day_Row_Id,
                                                                   Grid_Row)
    SELECT      dd.Timecard_Day_Row_Id,
                dd.Grid_Row
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Timecard_Day_Row_Id = dd.Timecard_Day_Row_Id
     WHERE      (ISNULL(id.Grid_Row, 0) != ISNULL(dd.Grid_Row, 0));
END;

GO