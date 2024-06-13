CREATE TABLE [CapsPay].[Schedule_Intervals]
(
[Schedule_Interval_Id] [bigint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Schedule_Interval] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Created_On] [datetime] NULL,
[Created_By] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Schedule_Intervals_Is_Deleted] DEFAULT ((0))
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Schedule_Intervals] PRIMARY KEY CLUSTERED
(
	[Schedule_Interval_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Schedule_Intervals])
--)
--GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Schedule_Intervals]
ON [CapsPay].[Schedule_Intervals]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Schedule_Intervals (Schedule_Interval_Id,
                                                                  Schedule_Interval,
                                                                  Created_On,
                                                                  Created_By,
                                                                  Updated_On,
                                                                  Updated_By,
                                                                  Is_Deleted)
    SELECT      dd.Schedule_Interval_Id,
                dd.Schedule_Interval,
                dd.Created_On,
                dd.Created_By,
                dd.Updated_On,
                dd.Updated_By,
                dd.Is_Deleted
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Schedule_Interval_Id = dd.Schedule_Interval_Id
     WHERE      (   ISNULL(id.Schedule_Interval, '') != ISNULL(dd.Schedule_Interval, '')
               OR   ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
               OR   ISNULL(id.Created_By, 0) != ISNULL(dd.Created_By, 0)
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0));
END;

GO