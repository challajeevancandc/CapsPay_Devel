CREATE TABLE [CapsPay].[Rp_Print_Audit]
(
[Print_Audit_Id] [int] NOT NULL IDENTITY(251685, 1) NOT FOR REPLICATION,
[Report_Audit_Id] [int] NULL,
[Invoice_Group_Id] [bigint] NULL,
[Office_Id] [tinyint] NULL,
[File_Name] [varchar] (128) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Report_Name_Id] [varchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Printer_Name] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Report_Type] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Error] [bit] NULL CONSTRAINT [DF_Rp_Print_Audit_Is_Error] DEFAULT ((0)),
[Err_Msg] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Created_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX IX_Rp_Print_Audit_Invoice_Group_Id ON [CapsPay].[Rp_Print_Audit] ([Invoice_Group_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Rp_Print_Audit] ADD CONSTRAINT [PK_Rp_Print_Audit] PRIMARY KEY CLUSTERED  ([Print_Audit_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Rp_Print_Audit] WITH NOCHECK ADD CONSTRAINT [FK_Rp_Print_Audit_Invoice_Group_Id_Pr_Invoice_Group] FOREIGN KEY ([Invoice_Group_Id]) REFERENCES [CapsPay].[Pr_Invoice_Group] ([Invoice_Group_Id])
GO
ALTER TABLE [CapsPay].[Rp_Print_Audit] WITH NOCHECK ADD CONSTRAINT [FK_Rp_Print_Audit_Office_Id_Ax_Office] FOREIGN KEY ([Office_Id]) REFERENCES [CapsPay].[Ax_Office] ([Office_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Rp_Print_Audit]
ON [CapsPay].[Rp_Print_Audit]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON 
    INSERT INTO Caps_Pay_Payroll_History.HIST.Rp_Print_Audit
    (
        Print_Audit_Id,
        Report_Audit_Id,
        Invoice_Group_Id,
        Office_Id,
        File_Name,
        Report_Name_Id,
        Printer_Name,
        Report_Type,
        Is_Error,
        Err_Msg,
        Created_On,
        Updated_By
    )
    SELECT dd.Print_Audit_Id,
           dd.Report_Audit_Id,
           dd.Invoice_Group_Id,
           dd.Office_Id,
           dd.File_Name,
           dd.Report_Name_Id,
           dd.Printer_Name,
           dd.Report_Type,
           dd.Is_Error,
           dd.Err_Msg,
           dd.Created_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Print_Audit_Id = dd.Print_Audit_Id
    WHERE (
              ISNULL(id.Report_Audit_Id, 0) != ISNULL(dd.Report_Audit_Id, 0)
              OR ISNULL(id.Invoice_Group_Id, 0) != ISNULL(dd.Invoice_Group_Id, 0)
              OR ISNULL(id.Office_Id, 0) != ISNULL(dd.Office_Id, 0)
              OR ISNULL(id.File_Name, '') != ISNULL(dd.File_Name, '')
              OR ISNULL(id.Report_Name_Id, '') != ISNULL(dd.Report_Name_Id, '')
              OR ISNULL(id.Printer_Name, '') != ISNULL(dd.Printer_Name, '')
              OR ISNULL(id.Report_Type, '') != ISNULL(dd.Report_Type, '')
              OR ISNULL(id.Is_Error, 0) != ISNULL(dd.Is_Error, 0)
              OR ISNULL(id.Err_Msg, '') != ISNULL(dd.Err_Msg, '')
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;
GO