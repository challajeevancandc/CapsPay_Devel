CREATE TABLE [CapsPay].[Upload_Reports]
(
	[Upload_Reports_Id] [INT] NOT NULL IDENTITY(1,1) NOT FOR REPLICATION,
	[Report_Id] [INT] NOT NULL,
	[Is_Upload_To_FMS] [BIT] NOT NULL,
	[Is_Deleted] [BIT] NOT NULL,
	[Created_On] [DATETIME] NOT NULL,
	[Created_By] [INT] NOT NULL,
	[Updated_On] [DATETIME] NULL,
	[Updated_By] [INT] NULL
	--[Valid_From] [DATETIME2](7) GENERATED ALWAYS AS ROW START NOT NULL,
	--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
	CONSTRAINT [PK_Upload_Reports] PRIMARY KEY CLUSTERED 
([Upload_Reports_Id] ASC)


WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Upload_Reports] )
--)
--GO

--ALTER TABLE [CapsPay].[Upload_Reports] ADD CONSTRAINT [PK_Upload_Reports_Id] PRIMARY KEY CLUSTERED  ([Upload_Reports_Id]) ON [PRIMARY]
--GO

ALTER TABLE [CapsPay].[Upload_Reports] ADD  CONSTRAINT [DF_Upload_Reports_Is_Upload_To_FMS]  DEFAULT ((0)) FOR [Is_Upload_To_FMS]
GO

ALTER TABLE [CapsPay].[Upload_Reports] ADD  CONSTRAINT [DF_Upload_Reports_Is_Deleted]  DEFAULT ((0)) FOR [Is_Deleted]
GO

ALTER TABLE [CapsPay].[Upload_Reports] ADD  CONSTRAINT [DF_Upload_Reports_Created_On]  DEFAULT (GETDATE()) FOR [Created_On]
GO

ALTER TABLE [CapsPay].[Upload_Reports]  WITH NOCHECK ADD  CONSTRAINT [FK_Upload_Reports_Report_Id_Rp_Report] FOREIGN KEY([Report_Id]) REFERENCES [CapsPay].[Rp_Report] ([Report_Id])
GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Upload_Reports]
ON [CapsPay].[Upload_Reports]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Upload_Reports (Upload_Reports_Id,
                                                              Report_Id,
                                                              Is_Upload_To_FMS,
                                                              Is_Deleted,
                                                              Created_On,
                                                              Created_By,
                                                              Updated_On,
                                                              Updated_By)
    SELECT      dd.Upload_Reports_Id,
                dd.Report_Id,
                dd.Is_Upload_To_FMS,
                dd.Is_Deleted,
                dd.Created_On,
                dd.Created_By,
                dd.Updated_On,
                dd.Updated_By
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Upload_Reports_Id = dd.Upload_Reports_Id
     WHERE      (   ISNULL(id.Report_Id, 0) != ISNULL(dd.Report_Id, 0)
               OR   ISNULL(id.Is_Upload_To_FMS, 0) != ISNULL(dd.Is_Upload_To_FMS, 0)
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
               OR   ISNULL(id.Created_By, 0) != ISNULL(dd.Created_By, 0)
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0));
END;
GO

