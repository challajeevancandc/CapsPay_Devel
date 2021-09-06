CREATE TABLE [CapsPay].[Ps_Eor_Tax](
	[Ps_Eor_Tax_Id] [bigint] IDENTITY(34956892,1) NOT FOR REPLICATION NOT NULL,
	[Timecard_Header_Id] [bigint] NULL,
	[Tax_Type_Id] [int] NULL,
	[State_W4_Effective_Date] [datetime] NULL,
	[Is_Employee_Tax] [bit] NULL,
	[Is_Supplemental_Pay] [bit] NULL,
	[Is_Pending] [bit] NULL,
	[Country] [varchar](2) NULL,
	[State] [varchar](2) NULL,
	[Amount] [decimal](18, 2) NULL,
	[Amount_Calculated_On] [decimal](18, 2) NULL,
	[Taxable_Amount] [decimal](18, 2) NULL,
	[Tax_Rate] [decimal](16, 6) NULL,
	[Geocode] [varchar](40) NULL,
	[Pay_Year_Month] [int] NULL,
	[Orig_Pay_Year_Month] [int] NULL,
	[Tax_Type] [varchar](50) NULL,
	[Is_Deleted] [bit] NULL,
	[Update_Count] [int] NULL,
	[Created_On] [datetime] NOT NULL,
	[Updated_On] [datetime] NOT NULL,
	[Updated_By] [int] NULL,
	[Timecard_Header_Void_Id] [bigint] NULL,
	[Is_Courtesy_Tax] [bit] NULL,
	[Is_Tax_Relief] [bit] NULL,
 CONSTRAINT [PK_Ps_Eor_Tax] PRIMARY KEY NONCLUSTERED 
(
	[Ps_Eor_Tax_Id] ASC,
	[Created_On] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
) ON [PS_DataDate_Yearly]([Created_On])
WITH
(
 DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8),
 DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)
)
GO
CREATE CLUSTERED INDEX [ClusteredIndex_on_Partition_By_Year_PS_Ps_Eor_Tax_Id] ON [CapsPay].[Ps_Eor_Tax]
(
	[Ps_Eor_Tax_Id] ASC,
	[Created_On] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Eor_Tax_Is_Deleted] ON [CapsPay].[Ps_Eor_Tax]
(
	[Is_Deleted] ASC
)
INCLUDE([Amount],[Amount_Calculated_On],[Orig_Pay_Year_Month],[State],[Tax_Type_Id],[Taxable_Amount]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Eor_Tax_Is_Deleted_Pay_Year_Month] ON [CapsPay].[Ps_Eor_Tax]
(
	[Is_Deleted] ASC,
	[Pay_Year_Month] ASC
)
INCLUDE([Amount],[Amount_Calculated_On],[State],[Tax_Type_Id],[Timecard_Header_Id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO
CREATE NONCLUSTERED INDEX [Ix_ps_eor_tax_is_employee_tax_is_deleted] ON [CapsPay].[Ps_Eor_Tax]
(
	[Is_Employee_Tax] ASC,
	[Is_Deleted] ASC
)
INCLUDE([Amount],[Is_Supplemental_Pay],[State],[Tax_Type_Id],[Timecard_Header_Id],[Timecard_Header_Void_Id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Eor_Tax_Is_Employee_Tax_Is_Deleted_Timecard_Header_Void_Id] ON [CapsPay].[Ps_Eor_Tax]
(
	[Is_Employee_Tax] ASC,
	[Is_Deleted] ASC,
	[Timecard_Header_Void_Id] ASC
)
INCLUDE([Amount],[Tax_Type_Id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Eor_Tax_State] ON [CapsPay].[Ps_Eor_Tax]
(
	[State] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Eor_Tax_Tax_Rate_Is_Deleted_Tax_Type_Id] ON [CapsPay].[Ps_Eor_Tax]
(
	[Tax_Rate] ASC,
	[Is_Deleted] ASC,
	[Tax_Type_Id] ASC
)
INCLUDE([Ps_Eor_Tax_Id],[Timecard_Header_Id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Eor_Tax_Tax_Type_Id] ON [CapsPay].[Ps_Eor_Tax]
(
	[Tax_Type_Id] ASC
)
INCLUDE([Amount],[Amount_Calculated_On],[Country],[Created_On],[Geocode],[Is_Deleted],[Is_Employee_Tax],[Is_Pending],[Is_Supplemental_Pay],[Orig_Pay_Year_Month],[Pay_Year_Month],[Ps_Eor_Tax_Id],[State],[State_W4_Effective_Date],[Tax_Rate],[Tax_Type],[Taxable_Amount],[Timecard_Header_Id],[Timecard_Header_Void_Id],[Update_Count],[Updated_By],[Updated_On]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Eor_Tax_Tax_Type_Id_Is_Employee_Tax_Is_Deleted] ON [CapsPay].[Ps_Eor_Tax]
(
	[Tax_Type_Id] ASC,
	[Is_Employee_Tax] ASC,
	[Is_Deleted] ASC
)
INCLUDE([Amount],[Timecard_Header_Id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Eor_Tax_Timecard_Header_Id_Is_Deleted] ON [CapsPay].[Ps_Eor_Tax]
(
	[Timecard_Header_Id] ASC,
	[Is_Deleted] ASC
)
INCLUDE([Amount],[Amount_Calculated_On],[Country],[Geocode],[Is_Employee_Tax],[Is_Supplemental_Pay],[State],[Tax_Type_Id],[Taxable_Amount],[Tax_Type]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Eor_Tax_Timecard_Header_Id_Is_Deleted_Pay_Year_Month] ON [CapsPay].[Ps_Eor_Tax]
(
	[Timecard_Header_Id] ASC,
	[Is_Deleted] ASC,
	[Pay_Year_Month] ASC
)
INCLUDE([Amount],[Amount_Calculated_On],[Is_Employee_Tax],[Orig_Pay_Year_Month],[State],[Tax_Type_Id],[Taxable_Amount]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Eor_Tax_Timecard_Header_Id_Tax_Rate_Is_Deleted_Tax_Type_Id] ON [CapsPay].[Ps_Eor_Tax]
(
	[Timecard_Header_Id] ASC,
	[Tax_Rate] ASC,
	[Is_Deleted] ASC,
	[Tax_Type_Id] ASC
)
INCLUDE([Ps_Eor_Tax_Id],[Tax_Type]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Eor_Tax_Timecard_Header_Void_Id] ON [CapsPay].[Ps_Eor_Tax]
(
	[Timecard_Header_Void_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO
ALTER TABLE [CapsPay].[Ps_Eor_Tax] ADD  CONSTRAINT [DF_Ps_Eor_Tax_Is_Supplemental_Pay]  DEFAULT ((0)) FOR [Is_Supplemental_Pay]
GO
ALTER TABLE [CapsPay].[Ps_Eor_Tax] ADD  CONSTRAINT [DF_Ps_Eor_Tax_Is_Pending]  DEFAULT ((0)) FOR [Is_Pending]
GO
ALTER TABLE [CapsPay].[Ps_Eor_Tax] ADD  CONSTRAINT [DF_Ps_Eor_Tax_Country]  DEFAULT ('US') FOR [Country]
GO
ALTER TABLE [CapsPay].[Ps_Eor_Tax] ADD  CONSTRAINT [DF_Ps_Eor_Tax_Taxable_Amount]  DEFAULT ((0.00)) FOR [Taxable_Amount]
GO
ALTER TABLE [CapsPay].[Ps_Eor_Tax] ADD  CONSTRAINT [DF_Ps_Eor_Tax_Is_Deleted]  DEFAULT ((0)) FOR [Is_Deleted]
GO
ALTER TABLE [CapsPay].[Ps_Eor_Tax] ADD  CONSTRAINT [DF_Ps_Eor_Tax_Update_Count]  DEFAULT ((0)) FOR [Update_Count]
GO
ALTER TABLE [CapsPay].[Ps_Eor_Tax] ADD  CONSTRAINT [DF_Ps_Eor_Tax_Created_On]  DEFAULT (getdate()) FOR [Created_On]
GO
ALTER TABLE [CapsPay].[Ps_Eor_Tax] ADD  CONSTRAINT [DF_Ps_Eor_Tax_Updated_On]  DEFAULT (((1990)-(1))-(1)) FOR [Updated_On]
GO
ALTER TABLE [CapsPay].[Ps_Eor_Tax] ADD  CONSTRAINT [DF_Ps_Eor_Tax_Is_Courtesy_Tax]  DEFAULT ((0)) FOR [Is_Courtesy_Tax]
GO
ALTER TABLE [CapsPay].[Ps_Eor_Tax] ADD  CONSTRAINT [DF_Ps_Eor_Tax_Is_Tax_Relief]  DEFAULT ((0)) FOR [Is_Tax_Relief]
GO
ALTER TABLE [CapsPay].[Ps_Eor_Tax]  WITH NOCHECK ADD  CONSTRAINT [FK_Ps_Eor_Tax_Tax_Type_Id_Pr_Tax_Type] FOREIGN KEY([Tax_Type_Id])
REFERENCES [CapsPay].[Pr_Tax_Type] ([Tax_Type_Id])
GO
ALTER TABLE [CapsPay].[Ps_Eor_Tax] CHECK CONSTRAINT [FK_Ps_Eor_Tax_Tax_Type_Id_Pr_Tax_Type]
GO
ALTER TABLE [CapsPay].[Ps_Eor_Tax]  WITH NOCHECK ADD  CONSTRAINT [FK_Ps_Eor_Tax_Timecard_Header_Id_Tc_Timecard_Header] FOREIGN KEY([Timecard_Header_Id])
REFERENCES [CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Id])
GO
ALTER TABLE [CapsPay].[Ps_Eor_Tax] CHECK CONSTRAINT [FK_Ps_Eor_Tax_Timecard_Header_Id_Tc_Timecard_Header]
GO
ALTER TABLE [CapsPay].[Ps_Eor_Tax]  WITH NOCHECK ADD  CONSTRAINT [FK_Ps_Eor_Tax_Timecard_Header_Void_Id_Tc_Timecard_Header] FOREIGN KEY([Timecard_Header_Void_Id])
REFERENCES [CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Id])
GO
ALTER TABLE [CapsPay].[Ps_Eor_Tax] CHECK CONSTRAINT [FK_Ps_Eor_Tax_Timecard_Header_Void_Id_Tc_Timecard_Header]
GO
