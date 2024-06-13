SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE CapsPay.Upload_Reports_File_Reference
(
Upload_Reports_File_Reference_Id BIGINT NOT NULL IDENTITY(1,1) NOT FOR REPLICATION,
Invoice_Group_Id BIGINT NOT NULL CONSTRAINT [DF_Upload_Reports_File_Reference_Invoice_Group_Id] DEFAULT ((0)),
Report_Id INT NOT NULL CONSTRAINT [DF_Upload_Reports_File_Reference_Report_Id] DEFAULT ((0)),
Report_File_Name VARCHAR(255),
File_Reference_Id VARCHAR(200),
Is_Deleted BIT NOT NULL CONSTRAINT [DF_Upload_Reports_File_Reference_Is_Deleted] DEFAULT ((0)),
Created_On DATETIME NULL,
Created_By INT NULL
) 
GO

ALTER TABLE [CapsPay].[Upload_Reports_File_Reference] ADD CONSTRAINT [PK_Upload_Reports_File_Reference] PRIMARY KEY CLUSTERED  ([Upload_Reports_File_Reference_Id]) ON [PRIMARY]
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Upload_Reports_File_Reference]
ON [CapsPay].[Upload_Reports_File_Reference]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Upload_Reports_File_Reference (Upload_Reports_File_Reference_Id,
                                                                             Invoice_Group_Id,
                                                                             Report_Id,
                                                                             Report_File_Name,
                                                                             File_Reference_Id,
                                                                             Is_Deleted,
                                                                             Created_On,
                                                                             Created_By)
    SELECT      dd.Upload_Reports_File_Reference_Id,
                dd.Invoice_Group_Id,
                dd.Report_Id,
                dd.Report_File_Name,
                dd.File_Reference_Id,
                dd.Is_Deleted,
                dd.Created_On,
                dd.Created_By
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Upload_Reports_File_Reference_Id = dd.Upload_Reports_File_Reference_Id
     WHERE      (   ISNULL(id.Invoice_Group_Id, 0) != ISNULL(dd.Invoice_Group_Id, 0)
               OR   ISNULL(id.Report_Id, 0) != ISNULL(dd.Report_Id, 0)
               OR   ISNULL(id.Report_File_Name, '') != ISNULL(dd.Report_File_Name, '')
               OR   ISNULL(id.File_Reference_Id, '') != ISNULL(dd.File_Reference_Id, '')
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
               OR   ISNULL(id.Created_By, 0) != ISNULL(dd.Created_By, 0));
END;

GO

