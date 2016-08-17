CREATE TABLE [CapsPay].[Rp_Print_Audit]
(
[Print_Audit_Id] [int] NOT NULL IDENTITY(251685, 1) NOT FOR REPLICATION,
[Report_Audit_Id] [int] NULL,
[Invoice_Group_Id] [bigint] NULL,
[Office_Id] [tinyint] NULL,
[File_Name] [varchar] (128) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Report_Name_Id] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Printer_Name] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Report_Type] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Error] [bit] NULL CONSTRAINT [DF_Rp_Print_Audit_Is_Error] DEFAULT ((0)),
[Err_Msg] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Created_On] [datetime] NULL,
[Updated_By] [int] NULL
)
GO
ALTER TABLE [CapsPay].[Rp_Print_Audit] ADD CONSTRAINT [PK_Rp_Print_Audit] PRIMARY KEY CLUSTERED  ([Print_Audit_Id])
GO
ALTER TABLE [CapsPay].[Rp_Print_Audit] WITH NOCHECK ADD CONSTRAINT [FK_Rp_Print_Audit_Invoice_Group_Id_Pr_Invoice_Group] FOREIGN KEY ([Invoice_Group_Id]) REFERENCES [CapsPay].[Pr_Invoice_Group] ([Invoice_Group_Id])
GO
ALTER TABLE [CapsPay].[Rp_Print_Audit] WITH NOCHECK ADD CONSTRAINT [FK_Rp_Print_Audit_Office_Id_Ax_Office] FOREIGN KEY ([Office_Id]) REFERENCES [CapsPay].[Ax_Office] ([Office_Id])
GO
ALTER TABLE [CapsPay].[Rp_Print_Audit] WITH NOCHECK ADD CONSTRAINT [FK_Rp_Print_Audit_Report_Audit_Id_Rp_Report_Audit] FOREIGN KEY ([Report_Audit_Id]) REFERENCES [CapsPay].[Rp_Report_Audit] ([Report_Audit_Id])
GO
