CREATE TABLE [CapsPay].[Rp_Report_Audit_Error]
(
[Report_Audit_Error_Id] [int] NOT NULL IDENTITY(10588, 1) NOT FOR REPLICATION,
[Report_Audit_Id] [int] NULL,
[Err_Msg] [varchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
)
GO
ALTER TABLE [CapsPay].[Rp_Report_Audit_Error] ADD CONSTRAINT [PK_Rp_Report_Audit_Error] PRIMARY KEY CLUSTERED  ([Report_Audit_Error_Id])
GO
ALTER TABLE [CapsPay].[Rp_Report_Audit_Error] WITH NOCHECK ADD CONSTRAINT [FK_Rp_Report_Audit_Error_Report_Audit_Id_Rp_Report_Audit] FOREIGN KEY ([Report_Audit_Id]) REFERENCES [CapsPay].[Rp_Report_Audit] ([Report_Audit_Id])
GO
