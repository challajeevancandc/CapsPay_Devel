CREATE TABLE [CapsPay].[Checkstub_Interval]
(
[Interval_Id] [bigint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Interval] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Enabled] [bit] NULL CONSTRAINT [DF_Checkstub_Interval_Is_Enabled] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[created_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Checkstub_Interval] ADD CONSTRAINT [PK_Checkstub_Interval] PRIMARY KEY CLUSTERED ([Interval_Id]) ON [PRIMARY]
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Checkstub_Interval]
ON [CapsPay].[Checkstub_Interval]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Checkstub_Interval
    (
        Interval_Id,
        Interval,
        Is_Enabled,
        Created_On,
        created_By
    )
    SELECT dd.Interval_Id,
           dd.Interval,
           dd.Is_Enabled,
           dd.Created_On,
           dd.created_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Interval_Id = dd.Interval_Id
    WHERE (
              ISNULL(id.Interval, '') != ISNULL(dd.Interval, '')
              OR ISNULL(id.Is_Enabled, 0) != ISNULL(dd.Is_Enabled, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.created_By, 0) != ISNULL(dd.created_By, 0)
          );
END;
GO
