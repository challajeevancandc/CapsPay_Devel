
CREATE NONCLUSTERED INDEX [IX_Rp_Report_Audit_Batch_Id_Is_Error] ON [CapsPay].[Rp_Report_Audit_Pt]
(
	[Batch_Id] ASC,
	[Is_Error] ASC
)
INCLUDE([File_Name],[Report_Audit_Id],[Report_Complete_Datetime],[Report_Name_Id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [IX_Rp_Report_Audit_Created_On] ON [CapsPay].[Rp_Report_Audit_Pt]
(
	[Created_On] ASC
)
INCLUDE([Report_Id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [IX_Rp_Report_Audit_File_Ext_Remove_Datetime] ON [CapsPay].[Rp_Report_Audit_Pt]
(
	[File_Ext] ASC,
	[Remove_Datetime] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [IX_Rp_Report_Audit_Invoice_Group_Id_Is_User_Viewable_Remove_Datetime] ON [CapsPay].[Rp_Report_Audit_Pt]
(
	[Invoice_Group_Id] ASC,
	[Is_User_Viewable] ASC,
	[Remove_Datetime] ASC
)
INCLUDE([Report_Audit_Id],[Viewer_Id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [IX_Rp_Report_Audit_Remove_Datetime] ON [CapsPay].[Rp_Report_Audit_Pt]
(
	[Remove_Datetime] ASC
)
INCLUDE([Batch_Id],[Build_Elap_Time],[Created_On],[Eor_Id],[File_Ext],[File_Name],[Invoice_Group_Id],[Is_Crystal],[Is_Error],[Is_Pdf_Only],[Is_User_Viewable],[Project_Id],[Report_Audit_Id],[Report_Complete_Datetime],[Report_Group_Id],[Report_Id],[Report_Name_Id],[Report_Params],[Report_Submit_Type],[Security_User_Id],[Viewed_Count],[Viewed_Datetime],[Viewer_Id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [IX_Rp_Report_Audit_Remove_Datetime_File_Name] ON [CapsPay].[Rp_Report_Audit_Pt]
(
	[Remove_Datetime] ASC,
	[File_Name] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [IX_Rp_Report_Audit_Remove_Datetime_Report_Name_Id] ON [CapsPay].[Rp_Report_Audit_Pt]
(
	[Remove_Datetime] ASC,
	[Report_Name_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [IX_Rp_Report_Audit_Security_User_Id_Is_User_Viewable_Remove_Datetime] ON [CapsPay].[Rp_Report_Audit_Pt]
(
	[Security_User_Id] ASC,
	[Is_User_Viewable] ASC,
	[Remove_Datetime] ASC
)
INCLUDE([Batch_Id],[Build_Elap_Time],[Created_On],[Eor_Id],[File_Ext],[File_Name],[Invoice_Group_Id],[Is_Crystal],[Is_Error],[Is_Pdf_Only],[Project_Id],[Report_Audit_Id],[Report_Complete_Datetime],[Report_Group_Id],[Report_Id],[Report_Name_Id],[Report_Params],[Report_Submit_Type],[Viewed_Count],[Viewed_Datetime],[Viewer_Id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO







