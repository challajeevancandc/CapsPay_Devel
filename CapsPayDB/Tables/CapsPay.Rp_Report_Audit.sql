CREATE TABLE [CapsPay].[Rp_Report_Audit](
	[Report_Audit_Id] [int] IDENTITY(7731459,1) NOT FOR REPLICATION NOT NULL,
	[File_Name] [varchar](500) NULL,
	[File_Ext] [varchar](8) NULL,
	[Report_Id] [int] NULL,
	[Report_Name_Id] [varchar](500) NULL,
	[Security_User_Id] [int] NULL,
	[Eor_Id] [tinyint] NULL,
	[Invoice_Group_Id] [bigint] NULL,
	[Report_Params] [varchar](4000) NULL,
	[Created_On] [datetime] NOT NULL,
	[Report_Complete_Datetime] [datetime] NULL,
	[Build_Elap_Time] [time](7) NULL,
	[Report_Submit_Type] [varchar](45) NULL,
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
 CONSTRAINT [PK_Rp_Report_Audit] PRIMARY KEY NONCLUSTERED 
(
	[Report_Audit_Id] ASC,
	[Created_On] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
) ON [PS_DataDate_Yearly]([Created_On])
WITH
(
DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8),
DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)
)
GO
CREATE CLUSTERED INDEX [ClusteredIndex_on_Partition_By_Year_Rp_Report_Audit_Created_On] ON [CapsPay].[Rp_Report_Audit]
(
	[Report_Audit_Id] ASC,
	[Created_On] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO
CREATE NONCLUSTERED INDEX [IX_Rp_Report_Audit_Batch_Id_Is_Error] ON [CapsPay].[Rp_Report_Audit]
(
	[Batch_Id] ASC,
	[Is_Error] ASC
)
INCLUDE([File_Name],[Report_Audit_Id],[Report_Complete_Datetime],[Report_Name_Id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO
CREATE NONCLUSTERED INDEX [IX_Rp_Report_Audit_Created_On] ON [CapsPay].[Rp_Report_Audit]
(
	[Created_On] ASC
)
INCLUDE([Report_Id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO
CREATE NONCLUSTERED INDEX [IX_Rp_Report_Audit_File_Ext_Remove_Datetime] ON [CapsPay].[Rp_Report_Audit]
(
	[File_Ext] ASC,
	[Remove_Datetime] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO
CREATE NONCLUSTERED INDEX [IX_Rp_Report_Audit_File_Ext_Remove_Datetime_File_Name] ON [CapsPay].[Rp_Report_Audit]
(
	[File_Ext] ASC,
	[Remove_Datetime] ASC,
	[File_Name] ASC
)
INCLUDE([Report_Audit_Id],[Report_Complete_Datetime]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO
CREATE NONCLUSTERED INDEX [IX_Rp_Report_Audit_Invoice_Group_Id_Is_User_Viewable_Remove_Datetime] ON [CapsPay].[Rp_Report_Audit]
(
	[Invoice_Group_Id] ASC,
	[Is_User_Viewable] ASC,
	[Remove_Datetime] ASC
)
INCLUDE([Report_Audit_Id],[Viewer_Id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO
CREATE NONCLUSTERED INDEX [IX_Rp_Report_Audit_Remove_Datetime] ON [CapsPay].[Rp_Report_Audit]
(
	[Remove_Datetime] ASC
)
INCLUDE([Batch_Id],[Build_Elap_Time],[Created_On],[Eor_Id],[File_Ext],[File_Name],[Invoice_Group_Id],[Is_Crystal],[Is_Error],[Is_Pdf_Only],[Is_User_Viewable],[Project_Id],[Report_Audit_Id],[Report_Complete_Datetime],[Report_Group_Id],[Report_Id],[Report_Name_Id],[Report_Params],[Report_Submit_Type],[Security_User_Id],[Viewed_Count],[Viewed_Datetime],[Viewer_Id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO
CREATE NONCLUSTERED INDEX [IX_Rp_Report_Audit_Remove_Datetime_File_Name] ON [CapsPay].[Rp_Report_Audit]
(
	[Remove_Datetime] ASC,
	[File_Name] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO
CREATE NONCLUSTERED INDEX [IX_Rp_Report_Audit_Remove_Datetime_Report_Name_Id] ON [CapsPay].[Rp_Report_Audit]
(
	[Remove_Datetime] ASC,
	[Report_Name_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO
CREATE NONCLUSTERED INDEX [IX_Rp_Report_Audit_Security_User_Id_Is_User_Viewable_Remove_Datetime] ON [CapsPay].[Rp_Report_Audit]
(
	[Security_User_Id] ASC,
	[Is_User_Viewable] ASC,
	[Remove_Datetime] ASC
)
INCLUDE([Batch_Id],[Build_Elap_Time],[Created_On],[Eor_Id],[File_Ext],[File_Name],[Invoice_Group_Id],[Is_Crystal],[Is_Error],[Is_Pdf_Only],[Project_Id],[Report_Audit_Id],[Report_Complete_Datetime],[Report_Group_Id],[Report_Id],[Report_Name_Id],[Report_Params],[Report_Submit_Type],[Viewed_Count],[Viewed_Datetime],[Viewer_Id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO
ALTER TABLE [CapsPay].[Rp_Report_Audit] ADD  CONSTRAINT [DF_Rp_Report_Audit_Created_On]  DEFAULT (((1990)-(1))-(1)) FOR [Created_On]
GO
ALTER TABLE [CapsPay].[Rp_Report_Audit] ADD  CONSTRAINT [DF_Rp_Report_Audit_Viewed_Count]  DEFAULT ((0)) FOR [Viewed_Count]
GO
ALTER TABLE [CapsPay].[Rp_Report_Audit] ADD  CONSTRAINT [DF_Rp_Report_Audit_Is_Error]  DEFAULT ((0)) FOR [Is_Error]
GO
