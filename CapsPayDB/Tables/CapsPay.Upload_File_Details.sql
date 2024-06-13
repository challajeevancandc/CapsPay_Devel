CREATE TABLE [CapsPay].[Upload_File_Details]
(
[Upload_File_Id] [bigint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Invoice_Group_Id] [bigint] NULL,
[Upload_File_Name] [varchar] (300) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__Upload_Fi__Uploa__4C7CA0E8] DEFAULT (NULL),
[File_Reference_Id] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__Upload_Fi__File___4D70C521] DEFAULT (NULL),
[File_Scan_Status] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF__Upload_Fi__Is_De__4E64E95A] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Created_By] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL CONSTRAINT [DF__Upload_Fi__Updat__4F590D93] DEFAULT ((0)),
[Blocked_Reason] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__Upload_Fi__Block__504D31CC] DEFAULT (NULL),
[Blocked_Code] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__Upload_Fi__Bolck__51415605] DEFAULT (NULL),
[Meta_Defender] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__Upload_Fi__MetaD__52357A3E] DEFAULT (NULL)
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Upload_File_Details] ADD CONSTRAINT [PK_Upload_File_Details] PRIMARY KEY CLUSTERED ([Upload_File_Id]) WITH (FILLFACTOR=70) ON [PRIMARY]
GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Upload_File_Details]
ON [CapsPay].[Upload_File_Details]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Upload_File_Details (Upload_File_Id,
                                                                   Invoice_Group_Id,
                                                                   Upload_File_Name,
                                                                   File_Reference_Id,
                                                                   File_Scan_Status,
                                                                   Is_Deleted,
                                                                   Created_On,
                                                                   Created_By,
                                                                   Updated_On,
                                                                   Updated_By,
                                                                   Blocked_Reason,
                                                                   Blocked_Code,
                                                                   Meta_Defender)
    SELECT      dd.Upload_File_Id,
                dd.Invoice_Group_Id,
                dd.Upload_File_Name,
                dd.File_Reference_Id,
                dd.File_Scan_Status,
                dd.Is_Deleted,
                dd.Created_On,
                dd.Created_By,
                dd.Updated_On,
                dd.Updated_By,
                dd.Blocked_Reason,
                dd.Blocked_Code,
                dd.Meta_Defender
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Upload_File_Id = dd.Upload_File_Id
     WHERE      (   ISNULL(id.Invoice_Group_Id, 0) != ISNULL(dd.Invoice_Group_Id, 0)
               OR   ISNULL(id.Upload_File_Name, '') != ISNULL(dd.Upload_File_Name, '')
               OR   ISNULL(id.File_Reference_Id, '') != ISNULL(dd.File_Reference_Id, '')
               OR   ISNULL(id.File_Scan_Status, '') != ISNULL(dd.File_Scan_Status, '')
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
               OR   ISNULL(id.Created_By, 0) != ISNULL(dd.Created_By, 0)
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
               OR   ISNULL(id.Blocked_Reason, '') != ISNULL(dd.Blocked_Reason, '')
               OR   ISNULL(id.Blocked_Code, '') != ISNULL(dd.Blocked_Code, '')
               OR   ISNULL(id.Meta_Defender, '') != ISNULL(dd.Meta_Defender, ''));
END;

GO

