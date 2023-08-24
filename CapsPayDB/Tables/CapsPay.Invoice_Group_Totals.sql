CREATE TABLE [CapsPay].[Invoice_Group_Totals]
([Invoice_Group_Totals_Id] INT IDENTITY(1,1) PRIMARY KEY,
[Invoice_Group_Id] BIGINT NOT NULL,
[Report_Id] INT,
[SP_Name] VARCHAR(200),
[Invoice_Total] DECIMAL(18,2),
[Is_Deleted] BIT NOT NULL DEFAULT((0)),
[Created_On] DATETIME NOT NULL DEFAULT GETDATE(),
[Created_By] INT NULL,
[Sub_Report_Id] INT,
[Updated_On] DATETIME)

