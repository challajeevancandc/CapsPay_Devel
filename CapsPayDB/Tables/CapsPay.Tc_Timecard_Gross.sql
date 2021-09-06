CREATE TABLE [CapsPay].[Tc_Timecard_Gross](
	[Timecard_Gross_Id] [bigint] IDENTITY(28805475,1) NOT FOR REPLICATION NOT NULL,
	[Timecard_Header_Id] [bigint] NULL,
	[Timecard_Day_Id] [bigint] NULL,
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
	[Pay_Type_Code] [varchar](50) NULL,
	[Pay_Type] [varchar](20) NULL,
	[G_Mp1units] [int] NULL,
	[G_Mp2units] [int] NULL,
	[G_Is_Force] [bit] NULL,
	[G_Calc_Pay_Rate] [decimal](16, 6) NULL,
	[G_Mult] [decimal](16, 6) NULL,
	[G_Hours] [decimal](9, 2) NULL,
	[G_Gross] [decimal](20, 6) NULL,
	[Is_Actual_Work] [bit] NULL,
	[Is_Pensionable] [bit] NULL,
	[Is_Compable] [bit] NULL,
	[Is_Billable] [bit] NULL,
	[Is_Holidayable] [bit] NULL,
	[Is_Vacationable] [bit] NULL,
	[Is_Taxable] [bit] NULL,
	[G_Pension_Hours] [decimal](9, 2) NULL,
	[Is_From_Calc] [bit] NULL,
	[Schedule_Occupation_Id] [int] NULL,
	[Tc_Fringe_Payout_Id] [bigint] NULL,
	[Tc_Timecard_Day_Hnw_Payout_Id] [bigint] NULL,
	[Is_Deleted] [smallint] NULL,
	[Update_Count] [int] NULL,
	[Updated_On] [datetime] NOT NULL,
	[Updated_By] [int] NULL,
	[Temp_Id] [bigint] NULL,
	[Hourly_Scale_Rate] [decimal](20, 6) NOT NULL,
	[Benefit_Hourly_Scale_Rate] [decimal](20, 6) NOT NULL,
	[Pay_Type_Id] [int] NULL,
	[Scale] [decimal](16, 4) NULL,
	[Job_Gl] [varchar](15) NULL,
	[Proj_Gl] [varchar](15) NULL,
	[Work_Div] [varchar](15) NULL,
	[Work_Dept] [varchar](15) NULL,
	[Is_Hide_Rate] [bit] NOT NULL,
	[Is_Override_Sick_Time_Hours] [bit] NOT NULL,
	[Sick_Time_Hours] [decimal](8, 2) NOT NULL,
	[Is_Override_Pay_Amount] [bit] NULL,
	[Work_State] [varchar](20) NULL,
	[Actual_Work_Hours] [decimal](9, 2) NOT NULL,
	[Sort_Order] [int] NOT NULL,
	[Is_Multiple] [bit] NOT NULL,
	[Is_Usage] [bit] NOT NULL,
	[Exp_Mask] [varchar](30) NULL,
	[Exp_Mask_Corp] [varchar](30) NULL,
	[Is_Commissionable] [bit] NULL,
	[Is_Expense] [bit] NULL,
	[Is_Feesable] [bit] NULL,
	[Is_Misc] [bit] NULL,
	[Is_Other_Pay] [bit] NULL,
	[Is_Supplemental_Pay] [bit] NULL,
	[Rev_Mask] [varchar](30) NULL,
	[Rev_Mask_Corp] [varchar](30) NULL,
	[Client_Prod_Job_Num_Id] [int] NULL,
	[Voucher_Number] [varchar](15) NULL,
	[Work_Zone] [varchar](20) NULL,
	[Work_Status] [varchar](30) NULL,
	[Work_Day_Num] [int] NULL,
	[Is_On_Prod] [bit] NULL,
	[Work_Start_Date] [date] NULL,
	[Work_End_Date] [date] NULL,
	[Pay_Rate] [decimal](20, 6) NULL,
	[Hourly_Pay_Rate] [decimal](20, 6) NULL,
	[Hourly_Ot_Rate] [decimal](20, 6) NULL,
	[Geocode] [varchar](40) NULL,
	[Project_Employee_Id] [int] NULL,
	[Contract_Id] [int] NULL,
	[Union_Local_Id] [int] NULL,
	[Union_Id] [varchar](20) NULL,
	[Project_Location_Id] [int] NULL,
	[Expense_Location] [varchar](50) NULL,
	[Occupation_Id] [int] NULL,
	[Location_Id] [smallint] NULL,
	[Is_Split] [bit] NULL,
	[Is_Pay_Type_Sick_Time_Accrual] [bit] NOT NULL,
	[is_worked_hours] [bit] NOT NULL,
	[G_Pension_Gross] [decimal](9, 2) NULL,
	[G_Pension_Units] [decimal](9, 2) NULL,
	[Is_Cfwt_Exempt] [bit] NULL,
	[Created_On] [datetime] NOT NULL,
 CONSTRAINT [PK_Tc_Timecard_Gross] PRIMARY KEY NONCLUSTERED 
(
	[Timecard_Gross_Id] ASC,
	[Created_On] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
) ON [PS_DataDate_Yearly]([Created_On])
WITH
(
DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8),
DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)
)
GO

CREATE CLUSTERED INDEX [ClusteredIndex_on_Partition_By_Year_PS_Tc_Timecard_Gross_Id] ON [CapsPay].[Tc_Timecard_Gross]
(
	[Timecard_Gross_Id] ASC,
	[Created_On] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO

CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Compable_Is_Deleted] ON [CapsPay].[Tc_Timecard_Gross]
(
	[Is_Compable] ASC,
	[Is_Deleted] ASC
)
INCLUDE([Client_Prod_Job_Num_Id],[G_Mult],[Geocode],[Pay_Type],[Project_Location_Id],[Schedule_Occupation_Id],[Timecard_Day_Id],[Timecard_Header_Id],[Tk1_Val],[Tk10_Val],[Tk2_Val],[Tk3_Val],[Tk4_Val],[Tk5_Val],[Tk6_Val],[Tk7_Val],[Tk8_Val],[Tk9_Val],[Work_Start_Date],[Work_State]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO

CREATE NONCLUSTERED INDEX [Ix_tc_timecard_gross_is_deleted] ON [CapsPay].[Tc_Timecard_Gross]
(
	[Is_Deleted] ASC
)
INCLUDE([Client_Prod_Job_Num_Id],[Contract_Id],[Exp_Mask],[G_Calc_Pay_Rate],[G_Gross],[G_Hours],[G_Pension_Hours],[Hourly_Scale_Rate],[Is_Expense],[Is_Taxable],[Occupation_Id],[Pay_Rate],[Pay_Type],[Pay_Type_Id],[Project_Employee_Id],[Project_Location_Id],[Rev_Mask],[Schedule_Occupation_Id],[Tc_Timecard_Day_Hnw_Payout_Id],[Timecard_Day_Id],[Timecard_Gross_Id],[Timecard_Header_Id],[Tk1_Val],[Union_Local_Id],[Work_End_Date],[Work_Start_Date],[Work_State],[Pay_Type_Code],[Actual_Work_Hours],[Sick_Time_Hours],[Location_Id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO

CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Deleted_Pay_Type_Code_G_Gross] ON [CapsPay].[Tc_Timecard_Gross]
(
	[Is_Deleted] ASC,
	[Pay_Type_Code] ASC,
	[G_Gross] ASC
)
INCLUDE([Timecard_Day_Id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO

CREATE NONCLUSTERED INDEX [Ix_Tc_Timecard_Gross_Is_Deleted_Pay_Type_Id] ON [CapsPay].[Tc_Timecard_Gross]
(
	[Is_Deleted] ASC,
	[Pay_Type_Id] ASC
)
INCLUDE([Timecard_Header_Id],[Pay_Type_Code],[Schedule_Occupation_Id],[Sick_Time_Hours],[Work_State],[Actual_Work_Hours],[Work_Start_Date],[Work_End_Date],[Union_Local_Id],[Project_Location_Id],[Location_Id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8)) ON [PS_DataDate_Yearly]([Created_On])
GO

CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Deleted_Project_Location_Id] ON [CapsPay].[Tc_Timecard_Gross]
(
	[Is_Deleted] ASC,
	[Project_Location_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO

CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Deleted_Work_Start_Date] ON [CapsPay].[Tc_Timecard_Gross]
(
	[Is_Deleted] ASC,
	[Work_Start_Date] ASC
)
INCLUDE([Client_Prod_Job_Num_Id],[G_Calc_Pay_Rate],[G_Gross],[G_Hours],[Pay_Type],[Pay_Type_Id],[Schedule_Occupation_Id],[Timecard_Day_Id],[Timecard_Gross_Id],[Timecard_Header_Id],[Tk1_Val]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO

CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Pensionable_Is_Deleted] ON [CapsPay].[Tc_Timecard_Gross]
(
	[Is_Pensionable] ASC,
	[Is_Deleted] ASC
)
INCLUDE([Contract_Id],[G_Gross],[G_Hours],[G_Pension_Hours],[Occupation_Id],[Pay_Type_Id],[Schedule_Occupation_Id],[Timecard_Day_Id],[Timecard_Header_Id],[Union_Local_Id],[Work_End_Date],[Work_Start_Date],[Work_State]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO

CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Taxable_Is_Deleted] ON [CapsPay].[Tc_Timecard_Gross]
(
	[Is_Taxable] ASC,
	[Is_Deleted] ASC
)
INCLUDE([Actual_Work_Hours],[G_Gross],[G_Hours],[Geocode],[Is_Supplemental_Pay],[is_worked_hours],[Location_Id],[Project_Employee_Id],[Project_Location_Id],[Schedule_Occupation_Id],[Timecard_Header_Id],[Work_End_Date],[Work_Start_Date]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO

CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Taxable_Is_Deleted_Is_Misc] ON [CapsPay].[Tc_Timecard_Gross]
(
	[Is_Taxable] ASC,
	[Is_Deleted] ASC,
	[Is_Misc] ASC
)
INCLUDE([G_Gross],[Pay_Type_Id],[Timecard_Header_Id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO
SET ANSI_PADDING ON
GO

CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Pay_Type] ON [CapsPay].[Tc_Timecard_Gross]
(
	[Pay_Type] ASC
)
INCLUDE([Actual_Work_Hours],[Benefit_Hourly_Scale_Rate],[Client_Prod_Job_Num_Id],[Contract_Id],[Exp_Mask],[Exp_Mask_Corp],[Expense_Location],[G_Calc_Pay_Rate],[G_Gross],[G_Hours],[G_Is_Force],[G_Mp1units],[G_Mp2units],[G_Mult],[G_Pension_Hours],[Geocode],[Hourly_Ot_Rate],[Hourly_Pay_Rate],[Hourly_Scale_Rate],[Is_Actual_Work],[Is_Billable],[Is_Commissionable],[Is_Compable],[Is_Deleted],[Is_Expense],[Is_Feesable],[Is_From_Calc],[Is_Hide_Rate],[Is_Holidayable],[Is_Misc],[Is_Multiple],[Is_On_Prod],[Is_Other_Pay],[Is_Override_Pay_Amount],[Is_Override_Sick_Time_Hours],[Is_Pensionable],[Is_Supplemental_Pay],[Is_Taxable],[Is_Usage],[Is_Vacationable],[Job_Gl],[Location_Id],[Occupation_Id],[Pay_Rate],[Pay_Type_Code],[Pay_Type_Id],[Proj_Gl],[Project_Employee_Id],[Project_Location_Id],[Rev_Mask],[Rev_Mask_Corp],[Scale],[Schedule_Occupation_Id],[Sick_Time_Hours],[Sort_Order],[Tc_Fringe_Payout_Id],[Tc_Timecard_Day_Hnw_Payout_Id],[Temp_Id],[Timecard_Day_Id],[Timecard_Gross_Id],[Timecard_Header_Id],[Tk1_Val],[Tk10_Val],[Tk2_Val],[Tk3_Val],[Tk4_Val],[Tk5_Val],[Tk6_Val],[Tk7_Val],[Tk8_Val],[Tk9_Val],[Union_Id],[Union_Local_Id],[Update_Count],[Updated_By],[Updated_On],[Voucher_Number],[Work_Day_Num],[Work_Dept],[Work_Div],[Work_End_Date],[Work_Start_Date],[Work_State],[Work_Status],[Work_Zone]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO

CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Pay_Type_Id] ON [CapsPay].[Tc_Timecard_Gross]
(
	[Pay_Type_Id] ASC
)
INCLUDE([Timecard_Header_Id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO
SET ANSI_PADDING ON
GO

CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Pay_Type_Location_Id] ON [CapsPay].[Tc_Timecard_Gross]
(
	[Pay_Type] ASC,
	[Location_Id] ASC
)
INCLUDE([Actual_Work_Hours],[Benefit_Hourly_Scale_Rate],[Client_Prod_Job_Num_Id],[Contract_Id],[Exp_Mask],[Exp_Mask_Corp],[Expense_Location],[G_Calc_Pay_Rate],[G_Gross],[G_Hours],[G_Is_Force],[G_Mp1units],[G_Mp2units],[G_Mult],[G_Pension_Hours],[Geocode],[Hourly_Ot_Rate],[Hourly_Pay_Rate],[Hourly_Scale_Rate],[Is_Actual_Work],[Is_Billable],[Is_Commissionable],[Is_Compable],[Is_Deleted],[Is_Expense],[Is_Feesable],[Is_From_Calc],[Is_Hide_Rate],[Is_Holidayable],[Is_Misc],[Is_Multiple],[Is_On_Prod],[Is_Other_Pay],[Is_Override_Pay_Amount],[Is_Override_Sick_Time_Hours],[Is_Pensionable],[Is_Supplemental_Pay],[Is_Taxable],[Is_Usage],[Is_Vacationable],[Job_Gl],[Occupation_Id],[Pay_Rate],[Pay_Type_Code],[Pay_Type_Id],[Proj_Gl],[Project_Employee_Id],[Project_Location_Id],[Rev_Mask],[Rev_Mask_Corp],[Scale],[Schedule_Occupation_Id],[Sick_Time_Hours],[Sort_Order],[Tc_Fringe_Payout_Id],[Tc_Timecard_Day_Hnw_Payout_Id],[Temp_Id],[Timecard_Day_Id],[Timecard_Gross_Id],[Timecard_Header_Id],[Tk1_Val],[Tk10_Val],[Tk2_Val],[Tk3_Val],[Tk4_Val],[Tk5_Val],[Tk6_Val],[Tk7_Val],[Tk8_Val],[Tk9_Val],[Union_Id],[Union_Local_Id],[Update_Count],[Updated_By],[Updated_On],[Voucher_Number],[Work_Day_Num],[Work_Dept],[Work_Div],[Work_End_Date],[Work_Start_Date],[Work_State],[Work_Status],[Work_Zone]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO

CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Schedule_Occupation_Id_Is_Deleted] ON [CapsPay].[Tc_Timecard_Gross]
(
	[Schedule_Occupation_Id] ASC,
	[Is_Deleted] ASC
)
INCLUDE([Timecard_Header_Id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO

CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Tc_Fringe_Payout_Id] ON [CapsPay].[Tc_Timecard_Gross]
(
	[Tc_Fringe_Payout_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO

CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Tc_Timecard_Day_Hnw_Payout_Id] ON [CapsPay].[Tc_Timecard_Gross]
(
	[Tc_Timecard_Day_Hnw_Payout_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO

CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Timecard_Day_Id_Is_Deleted] ON [CapsPay].[Tc_Timecard_Gross]
(
	[Timecard_Day_Id] ASC,
	[Is_Deleted] ASC
)
INCLUDE([Actual_Work_Hours],[Benefit_Hourly_Scale_Rate],[Client_Prod_Job_Num_Id],[Contract_Id],[Exp_Mask],[Exp_Mask_Corp],[Expense_Location],[G_Calc_Pay_Rate],[G_Gross],[G_Hours],[G_Mult],[G_Pension_Hours],[Geocode],[Hourly_Ot_Rate],[Hourly_Pay_Rate],[Hourly_Scale_Rate],[Is_Commissionable],[Is_Compable],[Is_Expense],[Is_Feesable],[Is_Hide_Rate],[Is_Holidayable],[Is_Misc],[Is_Multiple],[Is_Other_Pay],[Is_Override_Pay_Amount],[Is_Override_Sick_Time_Hours],[Is_Pensionable],[Is_Supplemental_Pay],[Is_Taxable],[Is_Usage],[Is_Vacationable],[Job_Gl],[Occupation_Id],[Pay_Rate],[Pay_Type],[Pay_Type_Code],[Pay_Type_Id],[Proj_Gl],[Project_Employee_Id],[Project_Location_Id],[Rev_Mask],[Rev_Mask_Corp],[Scale],[Schedule_Occupation_Id],[Sick_Time_Hours],[Sort_Order],[Tc_Timecard_Day_Hnw_Payout_Id],[Timecard_Gross_Id],[Timecard_Header_Id],[Tk1_Val],[Tk10_Val],[Tk2_Val],[Tk3_Val],[Tk4_Val],[Tk5_Val],[Tk6_Val],[Tk7_Val],[Tk8_Val],[Tk9_Val],[Union_Id],[Union_Local_Id],[Updated_By],[Updated_On],[Voucher_Number],[Work_Dept],[Work_Div],[Work_End_Date],[Work_Start_Date],[Work_State]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO

CREATE NONCLUSTERED INDEX [Ix_tc_timecard_gross_timecard_header_id] ON [CapsPay].[Tc_Timecard_Gross]
(
	[Timecard_Header_Id] ASC
)
INCLUDE([Exp_Mask],[Exp_Mask_Corp],[Is_Commissionable],[Is_Compable],[Is_Deleted],[Is_Expense],[Is_Feesable],[Is_From_Calc],[Is_Holidayable],[Is_Misc],[Is_Multiple],[Is_Other_Pay],[Is_Pensionable],[Is_Supplemental_Pay],[Is_Taxable],[Is_Usage],[Is_Vacationable],[Pay_Type],[Pay_Type_Code],[Pay_Type_Id],[Rev_Mask],[Rev_Mask_Corp],[Timecard_Gross_Id],[Updated_By],[Updated_On]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO

CREATE NONCLUSTERED INDEX [Ix_tc_timecard_gross_timecard_header_id_is_deleted] ON [CapsPay].[Tc_Timecard_Gross]
(
	[Timecard_Header_Id] ASC,
	[Is_Deleted] ASC
)
INCLUDE([Actual_Work_Hours],[Benefit_Hourly_Scale_Rate],[Client_Prod_Job_Num_Id],[Contract_Id],[Exp_Mask],[Exp_Mask_Corp],[Expense_Location],[G_Calc_Pay_Rate],[G_Gross],[G_Hours],[G_Mult],[G_Pension_Hours],[Geocode],[Hourly_Ot_Rate],[Hourly_Pay_Rate],[Hourly_Scale_Rate],[Is_Commissionable],[Is_Compable],[Is_Expense],[Is_Feesable],[Is_Hide_Rate],[Is_Holidayable],[Is_Misc],[Is_Multiple],[Is_Other_Pay],[Is_Override_Pay_Amount],[Is_Override_Sick_Time_Hours],[Is_Pensionable],[Is_Supplemental_Pay],[Is_Taxable],[Is_Usage],[Is_Vacationable],[Job_Gl],[Location_Id],[Occupation_Id],[Pay_Rate],[Pay_Type],[Pay_Type_Code],[Pay_Type_Id],[Proj_Gl],[Project_Employee_Id],[Project_Location_Id],[Rev_Mask],[Rev_Mask_Corp],[Scale],[Schedule_Occupation_Id],[Sick_Time_Hours],[Sort_Order],[Tc_Fringe_Payout_Id],[Timecard_Day_Id],[Timecard_Gross_Id],[Tk1_Val],[Tk10_Val],[Tk2_Val],[Tk3_Val],[Tk4_Val],[Tk5_Val],[Tk6_Val],[Tk7_Val],[Tk8_Val],[Tk9_Val],[Union_Id],[Union_Local_Id],[Update_Count],[Updated_By],[Updated_On],[Voucher_Number],[Work_Dept],[Work_Div],[Work_End_Date],[Work_Start_Date],[Work_State],[Work_Status]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO

CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Timecard_Header_Id_Is_Taxable_Is_Deleted] ON [CapsPay].[Tc_Timecard_Gross]
(
	[Timecard_Header_Id] ASC,
	[Is_Taxable] ASC,
	[Is_Deleted] ASC
)
INCLUDE([Actual_Work_Hours],[G_Gross],[G_Hours],[Geocode],[Is_Supplemental_Pay],[is_worked_hours],[Location_Id],[Project_Employee_Id],[Project_Location_Id],[Schedule_Occupation_Id],[Work_End_Date],[Work_Start_Date]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF, DATA_COMPRESSION = PAGE ON PARTITIONS (1 TO 8), DATA_COMPRESSION = NONE ON PARTITIONS (9 TO 18)) ON [PS_DataDate_Yearly]([Created_On])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross] ADD  CONSTRAINT [DF_Tc_Timecard_Gross_Updated_On]  DEFAULT (((1990)-(1))-(1)) FOR [Updated_On]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross] ADD  CONSTRAINT [DF_Tc_Timecard_Gross_Hourly_Scale_Rate]  DEFAULT ((0)) FOR [Hourly_Scale_Rate]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross] ADD  CONSTRAINT [DF_Tc_Timecard_Gross_Benefit_Hourly_Scale_Rate]  DEFAULT ((0)) FOR [Benefit_Hourly_Scale_Rate]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross] ADD  CONSTRAINT [DF_Tc_Timecard_Gross_Hourly_Scale_Rate]  DEFAULT ((0)) FOR [Is_Hide_Rate]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross] ADD  CONSTRAINT [DF_Tc_Timecard_Gross_Is_Override_Sick_Time_Hours]  DEFAULT ((0)) FOR [Is_Override_Sick_Time_Hours]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross] ADD  CONSTRAINT [DF_Tc_Timecard_Gross_Sick_Time_Hours]  DEFAULT ((0)) FOR [Sick_Time_Hours]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross] ADD  CONSTRAINT [DF_Tc_Timecard_Gross_Actual_Work_Hours]  DEFAULT ((0)) FOR [Actual_Work_Hours]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross] ADD  CONSTRAINT [DF_Tc_Timecard_Gross_Sort_Order]  DEFAULT ((0)) FOR [Sort_Order]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross] ADD  CONSTRAINT [DF_Tc_Timecard_Gross_Is_Multiple]  DEFAULT ((0)) FOR [Is_Multiple]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross] ADD  CONSTRAINT [DF_Tc_Timecard_Gross_Is_Usage]  DEFAULT ((0)) FOR [Is_Usage]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross] ADD  CONSTRAINT [DF_Tc_Timecard_Gross_Is_Split]  DEFAULT ((0)) FOR [Is_Split]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross] ADD  CONSTRAINT [DF_Tc_Timecard_Gross_Is_Pay_Type_Sick_Time_Accrual]  DEFAULT ((0)) FOR [Is_Pay_Type_Sick_Time_Accrual]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross] ADD  CONSTRAINT [DF_Tc_Timecard_Gross_Is_Worked_Hours]  DEFAULT ((0)) FOR [is_worked_hours]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross] ADD  CONSTRAINT [DF_Tc_Timecard_Gross_Is_Cfwt_Exempt]  DEFAULT (NULL) FOR [Is_Cfwt_Exempt]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross] ADD  CONSTRAINT [DF_Tc_Timecard_Gross_Created_On]  DEFAULT (getdate()) FOR [Created_On]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Timecard_Gross_Contract_Id_Hg_Contract] FOREIGN KEY([Contract_Id])
REFERENCES [CapsPay].[Hg_Contract] ([Contract_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross] CHECK CONSTRAINT [FK_Tc_Timecard_Gross_Contract_Id_Hg_Contract]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Timecard_Gross_Location_Id_Su_Location] FOREIGN KEY([Location_Id])
REFERENCES [CapsPay].[Su_Location] ([Location_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross] CHECK CONSTRAINT [FK_Tc_Timecard_Gross_Location_Id_Su_Location]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Timecard_Gross_Occupation_Id_Em_Occupation] FOREIGN KEY([Occupation_Id])
REFERENCES [CapsPay].[Em_Occupation] ([Occupation_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross] CHECK CONSTRAINT [FK_Tc_Timecard_Gross_Occupation_Id_Em_Occupation]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Timecard_Gross_Pay_Type_Id_Pr_Pay_Type] FOREIGN KEY([Pay_Type_Id])
REFERENCES [CapsPay].[Pr_Pay_Type] ([Pay_Type_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross] CHECK CONSTRAINT [FK_Tc_Timecard_Gross_Pay_Type_Id_Pr_Pay_Type]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Timecard_Gross_Project_Employee_Id_Em_Project_Employee] FOREIGN KEY([Project_Employee_Id])
REFERENCES [CapsPay].[Em_Project_Employee] ([Project_Employee_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross] CHECK CONSTRAINT [FK_Tc_Timecard_Gross_Project_Employee_Id_Em_Project_Employee]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Timecard_Gross_Project_Location_Id_Cl_Project_Location] FOREIGN KEY([Project_Location_Id])
REFERENCES [CapsPay].[Cl_Project_Location] ([Project_Location_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross] CHECK CONSTRAINT [FK_Tc_Timecard_Gross_Project_Location_Id_Cl_Project_Location]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Timecard_Gross_Schedule_Occupation_Id_Hg_Schedule_Occupation] FOREIGN KEY([Schedule_Occupation_Id])
REFERENCES [CapsPay].[Hg_Schedule_Occupation] ([Schedule_Occupation_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross] CHECK CONSTRAINT [FK_Tc_Timecard_Gross_Schedule_Occupation_Id_Hg_Schedule_Occupation]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Timecard_Gross_Tc_Timecard_Day_Hnw_Payout_Id_Tc_Timecard_Day] FOREIGN KEY([Tc_Timecard_Day_Hnw_Payout_Id])
REFERENCES [CapsPay].[Tc_Timecard_Day] ([Timecard_Day_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross] CHECK CONSTRAINT [FK_Tc_Timecard_Gross_Tc_Timecard_Day_Hnw_Payout_Id_Tc_Timecard_Day]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Timecard_Gross_Timecard_Day_Id_Tc_Timecard_Day] FOREIGN KEY([Timecard_Day_Id])
REFERENCES [CapsPay].[Tc_Timecard_Day] ([Timecard_Day_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross] CHECK CONSTRAINT [FK_Tc_Timecard_Gross_Timecard_Day_Id_Tc_Timecard_Day]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Timecard_Gross_Timecard_Header_Id_Tc_Timecard_Header] FOREIGN KEY([Timecard_Header_Id])
REFERENCES [CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross] CHECK CONSTRAINT [FK_Tc_Timecard_Gross_Timecard_Header_Id_Tc_Timecard_Header]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Timecard_Gross_Union_Local_Id_Ax_Union_Local] FOREIGN KEY([Union_Local_Id])
REFERENCES [CapsPay].[Ax_Union_Local] ([Union_Local_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross] CHECK CONSTRAINT [FK_Tc_Timecard_Gross_Union_Local_Id_Ax_Union_Local]
GO
