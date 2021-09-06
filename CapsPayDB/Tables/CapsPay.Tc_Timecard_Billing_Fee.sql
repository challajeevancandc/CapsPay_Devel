CREATE TABLE [CapsPay].[Tc_Timecard_Billing_Fee](
	[Timecard_Billing_Fee_Id] [bigint] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[Timecard_Header_Id] [bigint] NULL,
	[Fee_Type_Id] [int] NULL,
	[Wc_Code_Id] [smallint] NULL,
	[Wc_State_Id] [int] NULL,
	[Fr_Fringe_Line_Id] [int] NULL,
	[Line_Type] [varchar](1) NULL,
	[Schedule_Occupation_Id] [int] NULL,
	[Work_Date] [date] NULL,
	[Work_State] [varchar](2) NULL,
	[Is_Flat] [bit] NULL,
	[Amount_Billed_On] [decimal](18, 2) NULL,
	[Taxable_Amount] [decimal](18, 2) NULL,
	[Tax_Rate] [decimal](16, 6) NULL,
	[Calc_By] [varchar](5) NULL,
	[Amount] [decimal](18, 2) NULL,
	[Description] [varchar](50) NULL,
	[Country] [varchar](2) NULL,
	[State] [varchar](2) NULL,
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
	[Tk_Work_State] [varchar](2) NULL,
	[Is_Deleted] [smallint] NULL,
	[Update_Count] [int] NULL,
	[Created_On] [datetime] NOT NULL,
	[Updated_On] [datetime] NOT NULL,
	[Updated_By] [int] NULL,
	[Temp_Id] [bigint] NULL,
 CONSTRAINT [PK_Tc_Timecard_Billing_Fee] PRIMARY KEY NONCLUSTERED 
(
	[Timecard_Billing_Fee_Id] ASC,
	[Created_On] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
) ON [PS_DataDate_Yearly]([Created_On])
WITH
(
DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8),
DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)
)
GO
CREATE CLUSTERED INDEX [ClusteredIndex_on_Partition_By_Year_PS_Tc_Timecard_Billing_Fee_Updated_On] ON [CapsPay].[Tc_Timecard_Billing_Fee]
(
	[Timecard_Billing_Fee_Id] ASC,
	[Created_On] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Billing_Fee_Is_Deleted] ON [CapsPay].[Tc_Timecard_Billing_Fee]
(
	[Is_Deleted] ASC
)
INCLUDE([Amount],[Amount_Billed_On],[Calc_By],[Client_Prod_Job_Num_Id],[Country],[Created_On],[Description],[Fee_Type_Id],[Fr_Fringe_Line_Id],[Is_Flat],[Line_Type],[Schedule_Occupation_Id],[State],[Tax_Rate],[Taxable_Amount],[Temp_Id],[Timecard_Billing_Fee_Id],[Timecard_Header_Id],[Tk_Work_State],[Tk1_Val],[Tk1_Val_Fringe],[Tk10_Val],[Tk2_Val],[Tk3_Val],[Tk4_Val],[Tk5_Val],[Tk6_Val],[Tk7_Val],[Tk8_Val],[Tk9_Val],[Update_Count],[Updated_By],[Updated_On],[Wc_Code_Id],[Wc_State_Id],[Work_Date],[Work_State]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO
CREATE NONCLUSTERED INDEX [Ix_tc_timecard_billing_fee_timecard_header_id_is_deleted] ON [CapsPay].[Tc_Timecard_Billing_Fee]
(
	[Timecard_Header_Id] ASC,
	[Is_Deleted] ASC
)
INCLUDE([Amount],[Amount_Billed_On],[Calc_By],[Client_Prod_Job_Num_Id],[Country],[Created_On],[Description],[Fee_Type_Id],[Fr_Fringe_Line_Id],[Is_Flat],[Line_Type],[Schedule_Occupation_Id],[State],[Tax_Rate],[Taxable_Amount],[Temp_Id],[Timecard_Billing_Fee_Id],[Tk_Work_State],[Tk1_Val],[Tk1_Val_Fringe],[Tk10_Val],[Tk2_Val],[Tk3_Val],[Tk4_Val],[Tk5_Val],[Tk6_Val],[Tk7_Val],[Tk8_Val],[Tk9_Val],[Update_Count],[Updated_By],[Updated_On],[Wc_Code_Id],[Work_Date],[Work_State]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Billing_Fee_Timecard_Header_Id_Is_Deleted_Line_Type] ON [CapsPay].[Tc_Timecard_Billing_Fee]
(
	[Timecard_Header_Id] ASC,
	[Is_Deleted] ASC,
	[Line_Type] ASC
)
INCLUDE([Amount],[Amount_Billed_On],[Calc_By],[Country],[Description],[Fee_Type_Id],[Fr_Fringe_Line_Id],[Is_Flat],[Schedule_Occupation_Id],[State],[Taxable_Amount],[Timecard_Billing_Fee_Id],[Wc_Code_Id],[Work_Date],[Work_State]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Fee] ADD  CONSTRAINT [DF_Tc_Timecard_Billing_Fee_Is_Flat]  DEFAULT ((0)) FOR [Is_Flat]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Fee] ADD  CONSTRAINT [DF_Tc_Timecard_Billing_Fee_Country]  DEFAULT ('US') FOR [Country]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Fee] ADD  CONSTRAINT [DF_Tc_Timecard_Billing_Fee_Is_Deleted]  DEFAULT ((0)) FOR [Is_Deleted]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Fee] ADD  CONSTRAINT [DF_Tc_Timecard_Billing_Fee_Update_Count]  DEFAULT ((0)) FOR [Update_Count]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Fee] ADD  CONSTRAINT [DF_Tc_Timecard_Billing_Fee_Created_On]  DEFAULT (getdate()) FOR [Created_On]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Fee] ADD  CONSTRAINT [DF_Tc_Timecard_Billing_Fee_Updated_On]  DEFAULT (((1990)-(1))-(1)) FOR [Updated_On]
GO
