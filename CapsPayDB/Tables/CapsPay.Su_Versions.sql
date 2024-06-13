CREATE TABLE [CapsPay].[Su_Versions]
(
[Version_Id] [tinyint] NOT NULL IDENTITY(2, 1) NOT FOR REPLICATION,
[Main_War] [varchar] (80) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Admin_War] [varchar] (80) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Timecard_War] [varchar] (80) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Gtn_War] [varchar] (80) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Su_Versions] ADD CONSTRAINT [PK_Su_Versions] PRIMARY KEY CLUSTERED  ([Version_Id]) ON [PRIMARY]
GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Su_Versions]
ON [CapsPay].[Su_Versions]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Su_Versions (Version_Id,
                                                           Main_War,
                                                           Admin_War,
                                                           Timecard_War,
                                                           Gtn_War,
                                                           Is_Deleted)
    SELECT      dd.Version_Id,
                dd.Main_War,
                dd.Admin_War,
                dd.Timecard_War,
                dd.Gtn_War,
                dd.Is_Deleted
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Version_Id = dd.Version_Id
     WHERE      (   ISNULL(id.Main_War, '') != ISNULL(dd.Main_War, '')
               OR   ISNULL(id.Admin_War, '') != ISNULL(dd.Admin_War, '')
               OR   ISNULL(id.Timecard_War, '') != ISNULL(dd.Timecard_War, '')
               OR   ISNULL(id.Gtn_War, '') != ISNULL(dd.Gtn_War, '')
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0));
END;

GO
