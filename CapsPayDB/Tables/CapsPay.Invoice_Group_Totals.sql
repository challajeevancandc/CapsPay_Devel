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
[Updated_On] DATETIME,
[Updated_By] INT NULL)
 ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Invoice_Group_Totals] ADD CONSTRAINT [PK_Invoice_Group_Totals] PRIMARY KEY CLUSTERED  ([Invoice_Group_Totals_Id]) ON [PRIMARY]
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Invoice_Group_Totals]
ON [CapsPay].[Invoice_Group_Totals]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Invoice_Group_Totals
    (
        Invoice_Group_Totals_Id,
        Invoice_Group_Id,
        Report_Id,
        SP_Name,
        Invoice_Total,
        Is_Deleted,
        Created_On,
        Created_By,
        Sub_Report_Id,
        Updated_On,
        Updated_By
    )
    SELECT dd.Invoice_Group_Totals_Id,
           dd.Invoice_Group_Id,
           dd.Report_Id,
           dd.SP_Name,
           dd.Invoice_Total,
           dd.Is_Deleted,
           dd.Created_On,
           dd.Created_By,
           dd.Sub_Report_Id,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Invoice_Group_Totals_Id = dd.Invoice_Group_Totals_Id
    WHERE (
              ISNULL(id.Invoice_Group_Id, 0) != ISNULL(dd.Invoice_Group_Id, 0)
              OR ISNULL(id.Report_Id, 0) != ISNULL(dd.Report_Id, 0)
              OR ISNULL(id.SP_Name, '') != ISNULL(dd.SP_Name, '')
              OR ISNULL(id.Invoice_Total, 0) != ISNULL(dd.Invoice_Total, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Created_By, 0) != ISNULL(dd.Created_By, 0)
              OR ISNULL(id.Sub_Report_Id, 0) != ISNULL(dd.Sub_Report_Id, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;
GO
CREATE NONCLUSTERED INDEX [IX_Invoice_Group_Totals_Is_Deleted] ON [CapsPay].[Invoice_Group_Totals] ([Is_Deleted]) INCLUDE ([Invoice_Group_Totals_Id],[Invoice_Group_Id],[Report_Id], [SP_Name]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Invoice_Group_Totals_Invoice_Group_Id] ON [CapsPay].[Invoice_Group_Totals] ([Invoice_Group_Id]) INCLUDE ([Invoice_Group_Totals_Id],[Report_Id], [SP_Name]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Invoice_Group_Totals_Is_Deleted_Report_Id] ON [CapsPay].[Invoice_Group_Totals] ([Is_Deleted] , [Report_Id]) INCLUDE ([Invoice_Group_Id], [SP_Name]) ON [PRIMARY]
GO

