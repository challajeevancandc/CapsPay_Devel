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

