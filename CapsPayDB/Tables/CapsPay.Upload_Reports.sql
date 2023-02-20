CREATE TABLE CapsPay.Upload_Reports
(Upload_Reports_Id INT IDENTITY(1,1) PRIMARY KEY,
Report_Id INT NOT NULL,
Is_Upload_To_FMS BIT NOT NULL CONSTRAINT [DF_Upload_Reports_Is_Upload_To_FMS] DEFAULT ((0)),
Is_Deleted BIT NOT NULL CONSTRAINT [DF_Upload_Reports_Is_Deleted] DEFAULT ((0)),
Created_On DATETIME NOT NULL CONSTRAINT [DF_Upload_Reports_Created_On] DEFAULT (GETDATE()),
Created_By INT NOT NULL,
Updated_On DATETIME NULL,
Updated_By INT NULL)