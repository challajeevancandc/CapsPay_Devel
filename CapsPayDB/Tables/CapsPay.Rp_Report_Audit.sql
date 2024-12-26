CREATE TABLE [CapsPay].[Rp_Report_Audit]
(
[Report_Audit_Id] [int] NOT NULL IDENTITY(7731459, 1) NOT FOR REPLICATION,
[File_Name] [varchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[File_Ext] [varchar] (8) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Report_Id] [int] NULL,
[Report_Name_Id] [varchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Security_User_Id] [int] NULL,
[Eor_Id] [tinyint] NULL,
[Invoice_Group_Id] [bigint] NULL,
[Report_Params] [varchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Created_On] [datetime] NOT NULL CONSTRAINT [DF_Rp_Report_Audit_Created_On] DEFAULT (((1990)-(1))-(1)),
[Report_Complete_Datetime] [datetime] NULL,
[Build_Elap_Time] [time] NULL,
[Report_Submit_Type] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Crystal] [bit] NULL,
[Is_Pdf_Only] [bit] NULL,
[Is_User_Viewable] [bit] NULL,
[Viewed_Datetime] [datetime] NULL,
[Viewer_Id] [int] NULL,
[Viewed_Count] [smallint] NULL CONSTRAINT [DF_Rp_Report_Audit_Viewed_Count] DEFAULT ((0)),
[Remove_Datetime] [datetime] NULL,
[Report_Group_Id] [smallint] NULL,
[Project_Id] [int] NULL,
[Batch_Id] [bigint] NULL,
[Is_Error] [bit] NULL CONSTRAINT [DF_Rp_Report_Audit_Is_Error] DEFAULT ((0)),
[Exception] [VARCHAR](MAX) NULL
) ON [PRIMARY]
GO

ALTER TABLE [CapsPay].[Rp_Report_Audit] ADD CONSTRAINT [PK_Rp_Report_Audit] PRIMARY KEY NONCLUSTERED  ([Report_Audit_Id], [Created_On]) ON [PRIMARY]
GO
GO
CREATE NONCLUSTERED INDEX [IX_Rp_Report_Audit_Batch_Id_Is_Error] ON [CapsPay].[Rp_Report_Audit] ([Batch_Id], [Is_Error]) INCLUDE ([File_Name], [Report_Audit_Id], [Report_Complete_Datetime], [Report_Name_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Rp_Report_Audit_Created_On] ON [CapsPay].[Rp_Report_Audit] ([Created_On]) INCLUDE ([Report_Id]) ON [PRIMARY]
GO
CREATE UNIQUE CLUSTERED INDEX [ClusteredIndex_on_Partition_By_Year_Rp_Report_Audit_Created_On] ON [CapsPay].[Rp_Report_Audit] ([Created_On], [Report_Audit_Id]) ON [Partition_By_Year_PS] ([Created_On])
GO
CREATE NONCLUSTERED INDEX [IX_Rp_Report_Audit_File_Ext_Remove_Datetime] ON [CapsPay].[Rp_Report_Audit] ([File_Ext], [Remove_Datetime]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX IX_Rp_Report_Audit_File_Ext_Remove_Datetime_File_Name ON [CapsPay].[Rp_Report_Audit] ([File_Ext],[Remove_Datetime],[File_Name]) INCLUDE(Report_Audit_Id, Report_Complete_Datetime)
GO
CREATE NONCLUSTERED INDEX [IX_Rp_Report_Audit_Invoice_Group_Id_Is_User_Viewable_Remove_Datetime] ON [CapsPay].[Rp_Report_Audit] ([Invoice_Group_Id], [Is_User_Viewable], [Remove_Datetime]) INCLUDE ([Report_Audit_Id], [Viewer_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Rp_Report_Audit_Remove_Datetime] ON [CapsPay].[Rp_Report_Audit] ([Remove_Datetime]) INCLUDE ([Batch_Id], [Build_Elap_Time], [Created_On], [Eor_Id], [File_Ext], [File_Name], [Invoice_Group_Id], [Is_Crystal], [Is_Error], [Is_Pdf_Only], [Is_User_Viewable], [Project_Id], [Report_Audit_Id], [Report_Complete_Datetime], [Report_Group_Id], [Report_Id], [Report_Name_Id], [Report_Params], [Report_Submit_Type], [Security_User_Id], [Viewed_Count], [Viewed_Datetime], [Viewer_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Rp_Report_Audit_Remove_Datetime_File_Name] ON [CapsPay].[Rp_Report_Audit] ([Remove_Datetime], [File_Name]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Rp_Report_Audit_Security_User_Id_Is_User_Viewable_Remove_Datetime] ON [CapsPay].[Rp_Report_Audit] ([Security_User_Id], [Is_User_Viewable], [Remove_Datetime]) INCLUDE ([Batch_Id], [Build_Elap_Time], [Created_On], [Eor_Id], [File_Ext], [File_Name], [Invoice_Group_Id], [Is_Crystal], [Is_Error], [Is_Pdf_Only], [Project_Id], [Report_Audit_Id], [Report_Complete_Datetime], [Report_Group_Id], [Report_Id], [Report_Name_Id], [Report_Params], [Report_Submit_Type], [Viewed_Count], [Viewed_Datetime], [Viewer_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Rp_Report_Audit_Remove_Datetime_Report_Name_Id] ON [CapsPay].[Rp_Report_Audit] ([Remove_Datetime],[Report_Name_Id]) INCLUDE([File_Name])
GO
CREATE NONCLUSTERED INDEX [IX_Rp_Report_Audit_Invoice_Group_Id] ON [CapsPay].[Rp_Report_Audit] ([Invoice_Group_Id]) INCLUDE ([File_Name], [File_Ext], [Report_Id], [Report_Name_Id], [Security_User_Id], [Eor_Id], [Report_Params], [Report_Complete_Datetime], [Build_Elap_Time], [Report_Submit_Type], [Is_Crystal], [Is_Pdf_Only], [Is_User_Viewable], [Viewed_Datetime], [Viewer_Id], [Viewed_Count], [Remove_Datetime], [Report_Group_Id], [Project_Id], [Batch_Id], [Is_Error]) ON [PRIMARY]
GO

