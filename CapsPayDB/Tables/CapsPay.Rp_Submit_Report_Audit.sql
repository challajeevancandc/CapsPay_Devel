CREATE TABLE [CapsPay].[Rp_Submit_Report_Audit]
(
[Report_Audit_Id] [INT] NOT NULL IDENTITY(7731459, 1) NOT FOR REPLICATION,
[File_Name] [VARCHAR] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[File_Ext] [varchar] (8) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Report_Id] [int] NULL,
[Report_Name_Id] [varchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Security_User_Id] [int] NULL,
[Eor_Id] [tinyint] NULL,
[Invoice_Group_Id] [bigint] NULL,
[Report_Params] [varchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Created_On] [datetime] NULL,
[Report_Complete_Datetime] [datetime] NULL,
[Build_Elap_Time] [time] NULL,
[Report_Submit_Type] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Crystal] [bit] NULL,
[Is_Pdf_Only] [bit] NULL,
[Is_User_Viewable] [bit] NULL,
[Viewed_Datetime] [datetime] NULL,
[Viewer_Id] [int] NULL,
[Viewed_Count] [smallint] NULL,
[Remove_Datetime] [datetime] NULL,
[Report_Group_Id] [smallint] NULL,
[Project_Id] [int] NULL,
[Batch_Id] [bigint] NULL,
[Is_Error] [bit] NULL,
[Exception] VARCHAR(MAX) NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Rp_Submit_Report_Audit] ADD CONSTRAINT [PK__Rp_Submi__CABD3412257B016A] PRIMARY KEY CLUSTERED  ([Report_Audit_Id]) ON [PRIMARY]
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Rp_Submit_Report_Audit]
ON [CapsPay].[Rp_Submit_Report_Audit]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON 
    INSERT INTO Caps_Pay_Payroll_History.HIST.Rp_Submit_Report_Audit
    (
        Report_Audit_Id,
        File_Name,
        File_Ext,
        Report_Id,
        Report_Name_Id,
        Security_User_Id,
        Eor_Id,
        Invoice_Group_Id,
        Report_Params,
        Created_On,
        Report_Complete_Datetime,
        Build_Elap_Time,
        Report_Submit_Type,
        Is_Crystal,
        Is_Pdf_Only,
        Is_User_Viewable,
        Viewed_Datetime,
        Viewer_Id,
        Viewed_Count,
        Remove_Datetime,
        Report_Group_Id,
        Project_Id,
        Batch_Id,
        Is_Error
    )
    SELECT dd.Report_Audit_Id,
           dd.File_Name,
           dd.File_Ext,
           dd.Report_Id,
           dd.Report_Name_Id,
           dd.Security_User_Id,
           dd.Eor_Id,
           dd.Invoice_Group_Id,
           dd.Report_Params,
           dd.Created_On,
           dd.Report_Complete_Datetime,
           dd.Build_Elap_Time,
           dd.Report_Submit_Type,
           dd.Is_Crystal,
           dd.Is_Pdf_Only,
           dd.Is_User_Viewable,
           dd.Viewed_Datetime,
           dd.Viewer_Id,
           dd.Viewed_Count,
           dd.Remove_Datetime,
           dd.Report_Group_Id,
           dd.Project_Id,
           dd.Batch_Id,
           dd.Is_Error
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Report_Audit_Id = dd.Report_Audit_Id
    WHERE (
              ISNULL(id.File_Name, '') != ISNULL(dd.File_Name, '')
              OR ISNULL(id.File_Ext, '') != ISNULL(dd.File_Ext, '')
              OR ISNULL(id.Report_Id, 0) != ISNULL(dd.Report_Id, 0)
              OR ISNULL(id.Report_Name_Id, '') != ISNULL(dd.Report_Name_Id, '')
              OR ISNULL(id.Security_User_Id, 0) != ISNULL(dd.Security_User_Id, 0)
              OR ISNULL(id.Eor_Id, 0) != ISNULL(dd.Eor_Id, 0)
              OR ISNULL(id.Invoice_Group_Id, 0) != ISNULL(dd.Invoice_Group_Id, 0)
              OR ISNULL(id.Report_Params, '') != ISNULL(dd.Report_Params, '')
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Report_Complete_Datetime, '') != ISNULL(dd.Report_Complete_Datetime, '')
              OR ISNULL(id.Build_Elap_Time, '') != ISNULL(dd.Build_Elap_Time, '')
              OR ISNULL(id.Report_Submit_Type, '') != ISNULL(dd.Report_Submit_Type, '')
              OR ISNULL(id.Is_Crystal, 0) != ISNULL(dd.Is_Crystal, 0)
              OR ISNULL(id.Is_Pdf_Only, 0) != ISNULL(dd.Is_Pdf_Only, 0)
              OR ISNULL(id.Is_User_Viewable, 0) != ISNULL(dd.Is_User_Viewable, 0)
              OR ISNULL(id.Viewed_Datetime, '') != ISNULL(dd.Viewed_Datetime, '')
              OR ISNULL(id.Viewer_Id, 0) != ISNULL(dd.Viewer_Id, 0)
              OR ISNULL(id.Viewed_Count, 0) != ISNULL(dd.Viewed_Count, 0)
              OR ISNULL(id.Remove_Datetime, '') != ISNULL(dd.Remove_Datetime, '')
              OR ISNULL(id.Report_Group_Id, 0) != ISNULL(dd.Report_Group_Id, 0)
              OR ISNULL(id.Project_Id, 0) != ISNULL(dd.Project_Id, 0)
              OR ISNULL(id.Batch_Id, 0) != ISNULL(dd.Batch_Id, 0)
              OR ISNULL(id.Is_Error, 0) != ISNULL(dd.Is_Error, 0)
          );
END;
GO
CREATE NONCLUSTERED INDEX [IX_Rp_Submit_Report_Audit_Batch_Id] ON [CapsPay].[Rp_Submit_Report_Audit] ([Batch_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Rp_Submit_Report_Audit_Invoice_Group_Id] ON [CapsPay].[Rp_Submit_Report_Audit] ([Invoice_Group_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Rp_Submit_Report_Audit_Security_User_Id_Is_User_Viewable_Remove_Datetime] ON [CapsPay].[Rp_Submit_Report_Audit] ([Security_User_Id], [Is_User_Viewable], [Remove_Datetime]) INCLUDE ([Batch_Id], [Created_On], [File_Ext], [File_Name], [Invoice_Group_Id], [Is_Crystal], [Report_Complete_Datetime], [Report_Name_Id], [Report_Params], [Report_Submit_Type]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Rp_Submit_Report_Audit_Created_On] ON [CapsPay].[Rp_Submit_Report_Audit] ([Created_On]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Rp_Submit_Report_Audit] WITH NOCHECK ADD CONSTRAINT [FK_Rp_Submit_Report_Audit_Batch_Id_Pa_Batch] FOREIGN KEY ([Batch_Id]) REFERENCES [CapsPay].[Pa_Batch] ([Batch_Id])
GO
ALTER TABLE [CapsPay].[Rp_Submit_Report_Audit] WITH NOCHECK ADD CONSTRAINT [FK_Rp_Submit_Report_Audit_Eor_Id_Aa_Eor] FOREIGN KEY ([Eor_Id]) REFERENCES [CapsPay].[Aa_Eor] ([Eor_Id])
GO
ALTER TABLE [CapsPay].[Rp_Submit_Report_Audit] WITH NOCHECK ADD CONSTRAINT [FK_Rp_Submit_Report_Audit_Invoice_Group_Id_Pr_Invoice_Group] FOREIGN KEY ([Invoice_Group_Id]) REFERENCES [CapsPay].[Pr_Invoice_Group] ([Invoice_Group_Id])
GO
ALTER TABLE [CapsPay].[Rp_Submit_Report_Audit] WITH NOCHECK ADD CONSTRAINT [FK_Rp_Submit_Report_Audit_Project_Id_Cl_Project] FOREIGN KEY ([Project_Id]) REFERENCES [CapsPay].[Cl_Project] ([Project_Id])
GO
ALTER TABLE [CapsPay].[Rp_Submit_Report_Audit] WITH NOCHECK ADD CONSTRAINT [FK_Rp_Submit_Report_Audit_Report_Group_Id_Rp_Report_Group] FOREIGN KEY ([Report_Group_Id]) REFERENCES [CapsPay].[Rp_Report_Group] ([Report_Group_Id])
GO
ALTER TABLE [CapsPay].[Rp_Submit_Report_Audit] WITH NOCHECK ADD CONSTRAINT [FK_Rp_Submit_Report_Audit_Report_Id_Rp_Report] FOREIGN KEY ([Report_Id]) REFERENCES [CapsPay].[Rp_Report] ([Report_Id])
GO
ALTER TABLE [CapsPay].[Rp_Submit_Report_Audit] WITH NOCHECK ADD CONSTRAINT [FK_Rp_Submit_Report_Audit_Security_User_Id_Sys_Security_User] FOREIGN KEY ([Security_User_Id]) REFERENCES [CapsPay].[Sys_Security_User] ([Security_User_Id])
GO
ALTER TABLE [CapsPay].[Rp_Submit_Report_Audit] WITH NOCHECK ADD CONSTRAINT [FK_Rp_Submit_Report_Audit_Viewer_Id_Sys_Security_User] FOREIGN KEY ([Viewer_Id]) REFERENCES [CapsPay].[Sys_Security_User] ([Security_User_Id])
GO
