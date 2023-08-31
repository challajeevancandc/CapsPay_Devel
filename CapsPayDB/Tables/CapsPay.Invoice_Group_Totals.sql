CREATE TABLE [CapsPay].[Invoice_Group_Totals]
([Invoice_Group_Totals_Id] INT NOT NULL  IDENTITY(1, 1) NOT FOR REPLICATION,
[Invoice_Group_Id] BIGINT NOT NULL,
[Report_Id] INT,
[SP_Name] VARCHAR(200),
[Invoice_Total] DECIMAL(18,2),
[Is_Deleted] BIT NOT NULL DEFAULT((0)),
[Created_On] DATETIME NOT NULL DEFAULT GETDATE(),
[Created_By] INT NULL,
[Sub_Report_Id] INT,
[Updated_On] DATETIME)
 ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Invoice_Group_Totals] ADD CONSTRAINT [PK_Invoice_Group_Totals] PRIMARY KEY CLUSTERED  ([Invoice_Group_Totals_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Invoice_Group_Totals_Invoice_Group_Totals_Id] ON [CapsPay].[Invoice_Group_Totals] ([Invoice_Group_Totals_Id]) INCLUDE ([Invoice_Group_Id], [Invoice_Group_Totals_Id], [Is_Deleted], [Report_Id], [SP_Name]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Invoice_Group_Totals_Is_Deleted] ON [CapsPay].[Invoice_Group_Totals] ([Is_Deleted]) INCLUDE ([Invoice_Group_Totals_Id],[Invoice_Group_Id],[Report_Id], [SP_Name]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Invoice_Group_Totals_Invoice_Group_Id] ON [CapsPay].[Invoice_Group_Totals] ([Invoice_Group_Id]) INCLUDE ([Invoice_Group_Totals_Id],[Invoice_Group_Id],[Report_Id], [SP_Name]) ON [PRIMARY]
GO
