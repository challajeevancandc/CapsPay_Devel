CREATE TABLE [CapsPay].[Rp_Report_Group_Detail]
(
[Report_Group_Detail_Id] [int] NOT NULL IDENTITY(595, 1) NOT FOR REPLICATION,
[Report_Group_Id] [smallint] NULL,
[Report_Id] [int] NULL,
[Report_Order] [smallint] NULL CONSTRAINT [DF_Rp_Report_Group_Detail_Report_Order] DEFAULT ((0)),
[Is_Break_Cost_Code] [bit] NULL,
[Is_Edit_Copies] [bit] NULL CONSTRAINT [DF_Rp_Report_Group_Detail_Is_Edit_Copies] DEFAULT ((1)),
[Invoice_Copies] [smallint] NULL CONSTRAINT [DF_Rp_Report_Group_Detail_Invoice_Copies] DEFAULT ((1)),
[Is_Batch_Copies] [bit] NULL CONSTRAINT [DF_Rp_Report_Group_Detail_Is_Batch_Copies] DEFAULT ((0)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Rp_Report_Group_Detail_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Rp_Report_Group_Detail_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [DATETIME2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Rp_Report_Group_Detail] PRIMARY KEY CLUSTERED 
([Report_Group_Detail_Id] ASC)

WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Rp_Report_Group_Detail] )
--)
--GO
--ALTER TABLE [CapsPay].[Rp_Report_Group_Detail] ADD CONSTRAINT [PK_Rp_Report_Group_Detail] PRIMARY KEY CLUSTERED  ([Report_Group_Detail_Id]) ON [PRIMARY]
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Rp_Report_Group_Detail]
ON [CapsPay].[Rp_Report_Group_Detail]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON 
    INSERT INTO Caps_Pay_Payroll_History.HIST.Rp_Report_Group_Detail
    (
        Report_Group_Detail_Id,
        Report_Group_Id,
        Report_Id,
        Report_Order,
        Is_Break_Cost_Code,
        Is_Edit_Copies,
        Invoice_Copies,
        Is_Batch_Copies,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By
    )
    SELECT dd.Report_Group_Detail_Id,
           dd.Report_Group_Id,
           dd.Report_Id,
           dd.Report_Order,
           dd.Is_Break_Cost_Code,
           dd.Is_Edit_Copies,
           dd.Invoice_Copies,
           dd.Is_Batch_Copies,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Report_Group_Detail_Id = dd.Report_Group_Detail_Id
    WHERE (
              ISNULL(id.Report_Group_Id, 0) != ISNULL(dd.Report_Group_Id, 0)
              OR ISNULL(id.Report_Id, 0) != ISNULL(dd.Report_Id, 0)
              OR ISNULL(id.Report_Order, 0) != ISNULL(dd.Report_Order, 0)
              OR ISNULL(id.Is_Break_Cost_Code, 0) != ISNULL(dd.Is_Break_Cost_Code, 0)
              OR ISNULL(id.Is_Edit_Copies, 0) != ISNULL(dd.Is_Edit_Copies, 0)
              OR ISNULL(id.Invoice_Copies, 0) != ISNULL(dd.Invoice_Copies, 0)
              OR ISNULL(id.Is_Batch_Copies, 0) != ISNULL(dd.Is_Batch_Copies, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;
GO
CREATE INDEX IX_Rp_Report_Group_Detail_Report_Group_Id_Report_Id_Is_Deleted ON CapsPay.Rp_Report_Group_Detail(Report_Group_Id,Report_Id,Is_Deleted) INCLUDE (Report_Group_Detail_Id, Report_Order, Is_Edit_Copies, Invoice_Copies, Is_Batch_Copies) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Rp_Report_Group_Detail] WITH NOCHECK ADD CONSTRAINT [FK_Rp_Report_Group_Detail_Report_Group_Id_Rp_Report_Group] FOREIGN KEY ([Report_Group_Id]) REFERENCES [CapsPay].[Rp_Report_Group] ([Report_Group_Id])
GO
ALTER TABLE [CapsPay].[Rp_Report_Group_Detail] WITH NOCHECK ADD CONSTRAINT [FK_Rp_Report_Group_Detail_Report_Id_Rp_Report] FOREIGN KEY ([Report_Id]) REFERENCES [CapsPay].[Rp_Report] ([Report_Id])
GO
