CREATE TABLE [CapsPay].[Su_Holiday_Date]
(
[Holiday_Date_Id] [smallint] NOT NULL IDENTITY(107, 1) NOT FOR REPLICATION,
[Holiday_Def_Id] [smallint] NULL,
[Holiday_Date] [date] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Su_Holiday_Date] PRIMARY KEY CLUSTERED
(
	[Holiday_Date_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Su_Holiday_Date])
--)
--GO
ALTER TABLE [CapsPay].[Su_Holiday_Date] WITH NOCHECK ADD CONSTRAINT [FK_Su_Holiday_Date_Holiday_Def_Id_Su_Holiday_Def] FOREIGN KEY ([Holiday_Def_Id]) REFERENCES [CapsPay].[Su_Holiday_Def] ([Holiday_Def_Id])
GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Su_Holiday_Date]
ON [CapsPay].[Su_Holiday_Date]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Su_Holiday_Date (Holiday_Date_Id,
                                                               Holiday_Def_Id,
                                                               Holiday_Date,
                                                               Is_Deleted,
                                                               Update_Count,
                                                               Updated_On,
                                                               Updated_By)
    SELECT      dd.Holiday_Date_Id,
                dd.Holiday_Def_Id,
                dd.Holiday_Date,
                dd.Is_Deleted,
                dd.Update_Count,
                dd.Updated_On,
                dd.Updated_By
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Holiday_Date_Id = dd.Holiday_Date_Id
     WHERE      (   ISNULL(id.Holiday_Def_Id, 0) != ISNULL(dd.Holiday_Def_Id, 0)
               OR   ISNULL(id.Holiday_Date, '') != ISNULL(dd.Holiday_Date, '')
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0));
END;

GO
