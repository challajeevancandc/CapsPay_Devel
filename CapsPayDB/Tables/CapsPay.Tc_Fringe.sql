CREATE TABLE [CapsPay].[Tc_Fringe](
	[Tc_Fringe_Id] [bigint] IDENTITY(38180620,1) NOT FOR REPLICATION NOT NULL,
	[Fr_Fringe_Line_Id] [int] NULL,
	[Timecard_Header_Id] [bigint] NULL,
	[Timecard_Day_Id] [bigint] NULL,
	[Schedule_Occupation_Id] [int] NULL,
	[Multiplier_Code] [varchar](20) NULL,
	[Fringe_Rate] [decimal](16, 6) NULL,
	[Calc_By] [varchar](5) NULL,
	[Fringe_Quantity] [decimal](13, 4) NULL,
	[Fringe_Amount] [decimal](13, 2) NULL,
	[Client_Prod_Job_Num_Id] [int] NULL,
	[Tk1_Val_Fringe] [varchar](20) NULL,
	[Tk1_Val] [varchar](20) NULL,
	[Tk2_Val] [varchar](20) NULL,
	[Tk3_Val] [varchar](20) NULL,
	[Tk4_Val] [varchar](20) NULL,
	[Tk5_Val] [varchar](20) NULL,
	[Tk6_Val] [varchar](20) NULL,
	[Tk7_Val] [varchar](20) NULL,
	[Tk8_Val] [varchar](20) NULL,
	[Tk9_Val] [varchar](20) NULL,
	[Tk10_Val] [varchar](20) NULL,
	[Is_Payout_Pending] [bit] NULL,
	[Fringe_Effective_Date] [date] NULL,
	[Is_Deleted] [smallint] NULL,
	[Update_Count] [int] NULL,
	[Updated_On] [datetime] NOT NULL,
	[Updated_By] [int] NULL,
	[Temp_Id] [bigint] NULL,
	[Created_On] [datetime] NOT NULL,
 CONSTRAINT [PK_Tc_Fringe] PRIMARY KEY NONCLUSTERED 
(
	[Tc_Fringe_Id] ASC,
	[Created_On] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
) ON [PS_DataDate_Yearly]([Created_On])
WITH
(
DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8),
DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)
)
GO
CREATE CLUSTERED INDEX [ClusteredIndex_on_PS_Datadate_Yearly_Tc_Fringe_Updated_On] ON [CapsPay].[Tc_Fringe]
(
	[Tc_Fringe_Id] ASC,
	[Created_On] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO
CREATE NONCLUSTERED INDEX [IX_Fr_Fringe_Line_Id_Timecard_Header_Id_Is_Deleted] ON [CapsPay].[Tc_Fringe]
(
	[Fr_Fringe_Line_Id] ASC,
	[Timecard_Header_Id] ASC,
	[Is_Deleted] ASC
)
INCLUDE([Fringe_Amount]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Fringe_Fr_Fringe_Line_Id_Is_Deleted] ON [CapsPay].[Tc_Fringe]
(
	[Fr_Fringe_Line_Id] ASC,
	[Is_Deleted] ASC
)
INCLUDE([Fringe_Amount],[Timecard_Day_Id],[Timecard_Header_Id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Fringe_Is_Deleted] ON [CapsPay].[Tc_Fringe]
(
	[Is_Deleted] ASC
)
INCLUDE([Fr_Fringe_Line_Id],[Fringe_Amount],[Timecard_Day_Id],[Timecard_Header_Id],[Schedule_Occupation_Id],[Multiplier_Code],[Fringe_Rate],[Calc_By],[Fringe_Effective_Date]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Fringe_Is_Deleted_Fringe_Amount] ON [CapsPay].[Tc_Fringe]
(
	[Is_Deleted] ASC,
	[Fringe_Amount] ASC
)
INCLUDE([Fr_Fringe_Line_Id],[Tc_Fringe_Id],[Timecard_Day_Id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Fringe_Timecard_Day_Id_Is_Deleted_Fringe_Amount] ON [CapsPay].[Tc_Fringe]
(
	[Timecard_Day_Id] ASC,
	[Is_Deleted] ASC,
	[Fringe_Amount] ASC
)
INCLUDE([Fr_Fringe_Line_Id],[Tc_Fringe_Id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO
CREATE NONCLUSTERED INDEX [Ix_tc_fringe_timecard_header_id_is_deleted] ON [CapsPay].[Tc_Fringe]
(
	[Timecard_Header_Id] ASC,
	[Is_Deleted] ASC
)
INCLUDE([Calc_By],[Client_Prod_Job_Num_Id],[Fr_Fringe_Line_Id],[Fringe_Amount],[Fringe_Effective_Date],[Fringe_Quantity],[Fringe_Rate],[Multiplier_Code],[Schedule_Occupation_Id],[Timecard_Day_Id],[Tk1_Val],[Tk1_Val_Fringe],[Tk10_Val],[Tk2_Val],[Tk3_Val],[Tk4_Val],[Tk5_Val],[Tk6_Val],[Tk7_Val],[Tk8_Val],[Tk9_Val]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Fringe_Timecard_Header_Id_Is_Deleted_Fringe_Amount] ON [CapsPay].[Tc_Fringe]
(
	[Timecard_Header_Id] ASC,
	[Is_Deleted] ASC,
	[Fringe_Amount] ASC
)
INCLUDE([Calc_By],[Fr_Fringe_Line_Id],[Fringe_Effective_Date],[Fringe_Quantity],[Fringe_Rate],[Multiplier_Code],[Schedule_Occupation_Id],[Tc_Fringe_Id],[Timecard_Day_Id],[Tk1_Val],[Tk10_Val],[Tk2_Val],[Tk3_Val],[Tk4_Val],[Tk5_Val],[Tk6_Val],[Tk7_Val],[Tk8_Val],[Tk9_Val],[Update_Count],[Updated_By],[Updated_On]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO
ALTER TABLE [CapsPay].[Tc_Fringe] ADD  CONSTRAINT [DF_Tc_Fringe_Fringe_Rate]  DEFAULT ((0.000000)) FOR [Fringe_Rate]
GO
ALTER TABLE [CapsPay].[Tc_Fringe] ADD  CONSTRAINT [DF_Tc_Fringe_Payout_Pending]  DEFAULT ((0)) FOR [Is_Payout_Pending]
GO
ALTER TABLE [CapsPay].[Tc_Fringe] ADD  CONSTRAINT [DF_Tc_Fringe_Updated_On]  DEFAULT (((1990)-(1))-(1)) FOR [Updated_On]
GO
ALTER TABLE [CapsPay].[Tc_Fringe] ADD  CONSTRAINT [DF_Tc_Fringe_Payout_Created_On]  DEFAULT (getdate()) FOR [Created_On]
GO
ALTER TABLE [CapsPay].[Tc_Fringe]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Fringe_Client_Prod_Job_Num_Id_Cl_Client_Prod_Job_Num] FOREIGN KEY([Client_Prod_Job_Num_Id])
REFERENCES [CapsPay].[Cl_Client_Prod_Job_Num] ([Client_Prod_Job_Num_Id])
GO
ALTER TABLE [CapsPay].[Tc_Fringe] CHECK CONSTRAINT [FK_Tc_Fringe_Client_Prod_Job_Num_Id_Cl_Client_Prod_Job_Num]
GO
ALTER TABLE [CapsPay].[Tc_Fringe]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Fringe_Fr_Fringe_Line_Id_Fr_Fringe_Line] FOREIGN KEY([Fr_Fringe_Line_Id])
REFERENCES [CapsPay].[Fr_Fringe_Line] ([Fr_Fringe_Line_Id])
GO
ALTER TABLE [CapsPay].[Tc_Fringe] CHECK CONSTRAINT [FK_Tc_Fringe_Fr_Fringe_Line_Id_Fr_Fringe_Line]
GO
ALTER TABLE [CapsPay].[Tc_Fringe]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Fringe_Schedule_Occupation_Id_Hg_Schedule_Occupation] FOREIGN KEY([Schedule_Occupation_Id])
REFERENCES [CapsPay].[Hg_Schedule_Occupation] ([Schedule_Occupation_Id])
GO
ALTER TABLE [CapsPay].[Tc_Fringe] CHECK CONSTRAINT [FK_Tc_Fringe_Schedule_Occupation_Id_Hg_Schedule_Occupation]
GO
ALTER TABLE [CapsPay].[Tc_Fringe]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Fringe_Timecard_Day_Id_Tc_Timecard_Day] FOREIGN KEY([Timecard_Day_Id])
REFERENCES [CapsPay].[Tc_Timecard_Day] ([Timecard_Day_Id])
GO
ALTER TABLE [CapsPay].[Tc_Fringe] CHECK CONSTRAINT [FK_Tc_Fringe_Timecard_Day_Id_Tc_Timecard_Day]
GO
ALTER TABLE [CapsPay].[Tc_Fringe]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Fringe_Timecard_Header_Id_Tc_Timecard_Header] FOREIGN KEY([Timecard_Header_Id])
REFERENCES [CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Id])
GO
ALTER TABLE [CapsPay].[Tc_Fringe] CHECK CONSTRAINT [FK_Tc_Fringe_Timecard_Header_Id_Tc_Timecard_Header]
GO
