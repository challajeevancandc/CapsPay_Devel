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
