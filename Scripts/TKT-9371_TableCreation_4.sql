
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [CapsPay].[Ps_Eor_Tax_Pt](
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
	[Created_On] [datetime] NULL,
	[Updated_On] [datetime] NOT NULL,
	[Updated_By] [int] NULL,
	[Timecard_Header_Void_Id] [bigint] NULL,
	[Is_Courtesy_Tax] [bit] NULL,
	[Is_Tax_Relief] [bit] NULL,
 CONSTRAINT [PK_Ps_Eor_Tax_Pt] PRIMARY KEY NONCLUSTERED 
(
	[Ps_Eor_Tax_Id] ASC,[Updated_On] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [Partition_By_Year_PS]([Updated_On])
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [CapsPay].[Tc_Fringe_Pt](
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
 CONSTRAINT [PK_Tc_Fringe_Pt] PRIMARY KEY NONCLUSTERED 
(
	[Tc_Fringe_Id] ASC,[Updated_On] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [Partition_By_Year_PS]([Updated_On])
GO
/****** Object:  Table [CapsPay].[Tc_Timecard_Billing_Fee]    Script Date: 7/10/2020 2:28:29 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [CapsPay].[Tc_Timecard_Billing_Fee_Pt](
	[Timecard_Billing_Fee_Id] [bigint] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[Timecard_Header_Id] [bigint] NULL,
	[Fee_Type_Id] [int] SPARSE  NULL,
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
	[Client_Prod_Job_Num_Id] [int] SPARSE  NULL,
	[Tk1_Val_Fringe] [varchar](20) NULL,
	[Tk1_Val] [varchar](20) SPARSE  NULL,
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
	[Created_On] [datetime] NULL,
	[Updated_On] [datetime] NOT NULL,
	[Updated_By] [int] NULL,
	[Temp_Id] [bigint] NULL,
CONSTRAINT [PK_Tc_Timecard_Billing_Fee_Pt] PRIMARY KEY NONCLUSTERED 
(
	[Timecard_Billing_Fee_Id] ASC,[Updated_On] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [Partition_By_Year_PS]([Updated_On])
GO
/****** Object:  Table [CapsPay].[Tc_Timecard_Billing_Tax]    Script Date: 7/10/2020 2:28:29 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [CapsPay].[Tc_Timecard_Billing_Tax_Pt](
	[Timecard_Billing_Tax_Id] [bigint] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[Timecard_Header_Id] [bigint] NULL,
	[Tax_Type_Id] [int] SPARSE  NULL,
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
	[Client_Prod_Job_Num_Id] [int] SPARSE  NULL,
	[Tk1_Val_Fringe] [varchar](20) NULL,
	[Tk1_Val] [varchar](20) SPARSE  NULL,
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
	[Tax_Type] [varchar](50) NULL,
	[Is_Deleted] [smallint] NULL,
	[Update_Count] [int] NULL,
	[Created_On] [datetime] NULL,
	[Updated_On] [datetime] NOT NULL,
	[Updated_By] [int] NULL,
	[Temp_Id] [bigint] NULL,
	[Is_Tax_Relief] [bit] NULL,
CONSTRAINT [PK_Tc_Timecard_Billing_Tax_Pt] PRIMARY KEY NONCLUSTERED 
(
	[Timecard_Billing_Tax_Id] ASC,[Updated_On] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [Partition_By_Year_PS]([Updated_On])
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [CapsPay].[Tc_Timecard_Gross_Pt](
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
	[Schedule_Occupation_Id] [int] SPARSE  NULL,
	[Tc_Fringe_Payout_Id] [bigint] SPARSE  NULL,
	[Tc_Timecard_Day_Hnw_Payout_Id] [bigint] SPARSE  NULL,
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
 CONSTRAINT [PK_Tc_Timecard_Gross_Pt] PRIMARY KEY NONCLUSTERED 
(
	[Timecard_Gross_Id] ASC,[Updated_On] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [Partition_By_Year_PS]([Updated_On])
GO

/* Defaults */

ALTER TABLE [CapsPay].[Ps_Eor_Tax_Pt] ADD  CONSTRAINT [DF_Ps_Eor_Tax_Is_Supplemental_Pay_Pt]  DEFAULT ((0)) FOR [Is_Supplemental_Pay]
GO
ALTER TABLE [CapsPay].[Ps_Eor_Tax_Pt] ADD  CONSTRAINT [DF_Ps_Eor_Tax_Is_Pending_Pt]  DEFAULT ((0)) FOR [Is_Pending]
GO
ALTER TABLE [CapsPay].[Ps_Eor_Tax_Pt] ADD  CONSTRAINT [DF_Ps_Eor_Tax_Country_Pt]  DEFAULT ('US') FOR [Country]
GO
ALTER TABLE [CapsPay].[Ps_Eor_Tax_Pt] ADD  CONSTRAINT [DF_Ps_Eor_Tax_Taxable_Amount_Pt]  DEFAULT ((0.00)) FOR [Taxable_Amount]
GO
ALTER TABLE [CapsPay].[Ps_Eor_Tax_Pt] ADD  CONSTRAINT [DF_Ps_Eor_Tax_Is_Deleted_Pt]  DEFAULT ((0)) FOR [Is_Deleted]
GO
ALTER TABLE [CapsPay].[Ps_Eor_Tax_Pt] ADD  CONSTRAINT [DF_Ps_Eor_Tax_Update_Count_Pt]  DEFAULT ((0)) FOR [Update_Count]
GO
ALTER TABLE [CapsPay].[Ps_Eor_Tax_Pt] ADD  CONSTRAINT [DF_Ps_Eor_Tax_Is_Courtesy_Tax_Pt]  DEFAULT ((0)) FOR [Is_Courtesy_Tax]
GO
ALTER TABLE [CapsPay].[Ps_Eor_Tax_Pt] ADD  CONSTRAINT [DF_Ps_Eor_Tax_Is_Tax_Relief_Pt]  DEFAULT ((0)) FOR [Is_Tax_Relief]
GO
ALTER TABLE [CapsPay].[Ps_Eor_Tax_pt] ADD CONSTRAINT [DF_Ps_Eor_Tax_Updated_On_Pt] DEFAULT ((1990-01-01)) FOR Updated_On;
GO

ALTER TABLE [CapsPay].[Tc_Fringe_Pt] ADD  CONSTRAINT [DF_Tc_Fringe_Fringe_Rate_Pt]  DEFAULT ((0.000000)) FOR [Fringe_Rate]
GO
ALTER TABLE [CapsPay].[Tc_Fringe_Pt] ADD  CONSTRAINT [DF_Tc_Fringe_Payout_Pending_Pt]  DEFAULT ((0)) FOR [Is_Payout_Pending]
GO
ALTER TABLE [CapsPay].[Tc_Fringe_Pt] ADD  CONSTRAINT [DF_Tc_Fringe_Updated_On_Pt] DEFAULT ((1990-01-01)) FOR Updated_On;
GO

ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Fee_Pt] ADD  CONSTRAINT [DF_Tc_Timecard_Billing_Fee_Is_Flat_Pt]  DEFAULT ((0)) FOR [Is_Flat]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Fee_Pt] ADD  CONSTRAINT [DF_Tc_Timecard_Billing_Fee_Country_Pt]  DEFAULT ('US') FOR [Country]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Fee_Pt] ADD  CONSTRAINT [DF_Tc_Timecard_Billing_Fee_Is_Deleted_Pt]  DEFAULT ((0)) FOR [Is_Deleted]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Fee_Pt] ADD  CONSTRAINT [DF_Tc_Timecard_Billing_Fee_Update_Count_Pt]  DEFAULT ((0)) FOR [Update_Count]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Fee_Pt] ADD  CONSTRAINT [DF_Tc_Timecard_Billing_Fee_Updated_On_Pt] DEFAULT ((1990-01-01)) FOR Updated_On;
GO

ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Tax_Pt] ADD  CONSTRAINT [DF_Tc_Timecard_Billing_Tax_Is_Flat_Pt]  DEFAULT ((0)) FOR [Is_Flat]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Tax_Pt] ADD  CONSTRAINT [DF_Tc_Timecard_Billing_Tax_Country_Pt]  DEFAULT ('US') FOR [Country]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Tax_Pt] ADD  CONSTRAINT [DF_Tc_Timecard_Billing_Tax_Is_Deleted_Pt]  DEFAULT ((0)) FOR [Is_Deleted]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Tax_Pt] ADD  CONSTRAINT [DF_Tc_Timecard_Billing_Tax_Update_Count_Pt]  DEFAULT ((0)) FOR [Update_Count]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Tax_Pt] ADD  CONSTRAINT [DF_Tc_Timecard_Billing_Tax_Is_Tax_Relief_Pt]  DEFAULT ((0)) FOR [Is_Tax_Relief]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Tax_Pt] ADD  CONSTRAINT [DF_Tc_Timecard_Billing_Tax_Updated_On_Pt] DEFAULT ((1990-01-01)) FOR Updated_On;
GO

ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Pt] ADD  DEFAULT ((0)) FOR [Hourly_Scale_Rate]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Pt] ADD  DEFAULT ((0)) FOR [Benefit_Hourly_Scale_Rate]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Pt] ADD  DEFAULT ((0)) FOR [Is_Hide_Rate]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Pt] ADD  DEFAULT ((0)) FOR [Is_Override_Sick_Time_Hours]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Pt] ADD  DEFAULT ((0)) FOR [Sick_Time_Hours]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Pt] ADD  DEFAULT ((0)) FOR [Actual_Work_Hours]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Pt] ADD  DEFAULT ((0)) FOR [Sort_Order]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Pt] ADD  DEFAULT ((0)) FOR [Is_Multiple]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Pt] ADD  DEFAULT ((0)) FOR [Is_Usage]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Pt] ADD  DEFAULT ((0)) FOR [Is_Split]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Pt] ADD  DEFAULT ((0)) FOR [Is_Pay_Type_Sick_Time_Accrual]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Pt] ADD  DEFAULT ((0)) FOR [is_worked_hours]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Pt] ADD  CONSTRAINT [DF__tc_timecard_gross_Is_Cfwt_Exempt_Pt]  DEFAULT (NULL) FOR [Is_Cfwt_Exempt]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Pt] ADD  CONSTRAINT [DF_Tc_Timecard_Gross_Updated_On_Pt] DEFAULT ((1990-01-01)) FOR Updated_On;
GO

--- FK Creation--

ALTER TABLE [CapsPay].[Ps_Eor_Tax_Pt]  WITH NOCHECK ADD  CONSTRAINT [FK_Ps_Eor_Tax_Tax_Type_Id_Pr_Tax_Type_Pt] FOREIGN KEY([Tax_Type_Id])
REFERENCES [CapsPay].[Pr_Tax_Type] ([Tax_Type_Id])
GO
ALTER TABLE [CapsPay].[Ps_Eor_Tax_Pt] CHECK CONSTRAINT [FK_Ps_Eor_Tax_Tax_Type_Id_Pr_Tax_Type_Pt]
GO
ALTER TABLE [CapsPay].[Ps_Eor_Tax_Pt]  WITH NOCHECK ADD  CONSTRAINT [FK_Ps_Eor_Tax_Timecard_Header_Id_Tc_Timecard_Header_Pt] FOREIGN KEY([Timecard_Header_Id])
REFERENCES [CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Id])
GO
ALTER TABLE [CapsPay].[Ps_Eor_Tax_Pt] CHECK CONSTRAINT [FK_Ps_Eor_Tax_Timecard_Header_Id_Tc_Timecard_Header_Pt]
GO
ALTER TABLE [CapsPay].[Ps_Eor_Tax_Pt]  WITH NOCHECK ADD  CONSTRAINT [FK_Ps_Eor_Tax_Timecard_Header_Void_Id_Tc_Timecard_Header_Pt] FOREIGN KEY([Timecard_Header_Void_Id])
REFERENCES [CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Id])
GO
ALTER TABLE [CapsPay].[Ps_Eor_Tax_Pt] CHECK CONSTRAINT [FK_Ps_Eor_Tax_Timecard_Header_Void_Id_Tc_Timecard_Header_Pt]
GO


ALTER TABLE [CapsPay].[Tc_Fringe_Pt]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Fringe_Client_Prod_Job_Num_Id_Cl_Client_Prod_Job_Num_Pt] FOREIGN KEY([Client_Prod_Job_Num_Id])
REFERENCES [CapsPay].[Cl_Client_Prod_Job_Num] ([Client_Prod_Job_Num_Id])
GO
ALTER TABLE [CapsPay].[Tc_Fringe_Pt] CHECK CONSTRAINT [FK_Tc_Fringe_Client_Prod_Job_Num_Id_Cl_Client_Prod_Job_Num_Pt]
GO
ALTER TABLE [CapsPay].[Tc_Fringe_Pt]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Fringe_Fr_Fringe_Line_Id_Fr_Fringe_Line_Pt] FOREIGN KEY([Fr_Fringe_Line_Id])
REFERENCES [CapsPay].[Fr_Fringe_Line] ([Fr_Fringe_Line_Id])
GO
ALTER TABLE [CapsPay].[Tc_Fringe_Pt] CHECK CONSTRAINT [FK_Tc_Fringe_Fr_Fringe_Line_Id_Fr_Fringe_Line_Pt]
GO
ALTER TABLE [CapsPay].[Tc_Fringe_Pt]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Fringe_Schedule_Occupation_Id_Hg_Schedule_Occupation_Pt] FOREIGN KEY([Schedule_Occupation_Id])
REFERENCES [CapsPay].[Hg_Schedule_Occupation] ([Schedule_Occupation_Id])
GO
ALTER TABLE [CapsPay].[Tc_Fringe_Pt] CHECK CONSTRAINT [FK_Tc_Fringe_Schedule_Occupation_Id_Hg_Schedule_Occupation_Pt]
GO
ALTER TABLE [CapsPay].[Tc_Fringe_Pt]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Fringe_Timecard_Day_Id_Tc_Timecard_Day_Pt] FOREIGN KEY([Timecard_Day_Id])
REFERENCES [CapsPay].[Tc_Timecard_Day] ([Timecard_Day_Id])
GO
ALTER TABLE [CapsPay].[Tc_Fringe_Pt] CHECK CONSTRAINT [FK_Tc_Fringe_Timecard_Day_Id_Tc_Timecard_Day_Pt]
GO
ALTER TABLE [CapsPay].[Tc_Fringe_Pt]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Fringe_Timecard_Header_Id_Tc_Timecard_Header_Pt] FOREIGN KEY([Timecard_Header_Id])
REFERENCES [CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Id])
GO
ALTER TABLE [CapsPay].[Tc_Fringe_Pt] CHECK CONSTRAINT [FK_Tc_Fringe_Timecard_Header_Id_Tc_Timecard_Header_Pt]
GO


ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Pt]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Timecard_Gross_Contract_Id_Hg_Contract_Pt] FOREIGN KEY([Contract_Id])
REFERENCES [CapsPay].[Hg_Contract] ([Contract_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Pt] CHECK CONSTRAINT [FK_Tc_Timecard_Gross_Contract_Id_Hg_Contract_Pt]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Pt]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Timecard_Gross_Location_Id_Su_Location_Pt] FOREIGN KEY([Location_Id])
REFERENCES [CapsPay].[Su_Location] ([Location_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Pt] CHECK CONSTRAINT [FK_Tc_Timecard_Gross_Location_Id_Su_Location_Pt]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Pt]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Timecard_Gross_Occupation_Id_Em_Occupation_Pt] FOREIGN KEY([Occupation_Id])
REFERENCES [CapsPay].[Em_Occupation] ([Occupation_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Pt] CHECK CONSTRAINT [FK_Tc_Timecard_Gross_Occupation_Id_Em_Occupation_Pt]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Pt]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Timecard_Gross_Pay_Type_Id_Pr_Pay_Type_Pt] FOREIGN KEY([Pay_Type_Id])
REFERENCES [CapsPay].[Pr_Pay_Type] ([Pay_Type_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Pt] CHECK CONSTRAINT [FK_Tc_Timecard_Gross_Pay_Type_Id_Pr_Pay_Type_Pt]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Pt]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Timecard_Gross_Project_Employee_Id_Em_Project_Employee_Pt] FOREIGN KEY([Project_Employee_Id])
REFERENCES [CapsPay].[Em_Project_Employee] ([Project_Employee_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Pt] CHECK CONSTRAINT [FK_Tc_Timecard_Gross_Project_Employee_Id_Em_Project_Employee_Pt]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Pt]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Timecard_Gross_Project_Location_Id_Cl_Project_Location_Pt] FOREIGN KEY([Project_Location_Id])
REFERENCES [CapsPay].[Cl_Project_Location] ([Project_Location_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Pt] CHECK CONSTRAINT [FK_Tc_Timecard_Gross_Project_Location_Id_Cl_Project_Location_Pt]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Pt]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Timecard_Gross_Schedule_Occupation_Id_Hg_Schedule_Occupation_Pt] FOREIGN KEY([Schedule_Occupation_Id])
REFERENCES [CapsPay].[Hg_Schedule_Occupation] ([Schedule_Occupation_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Pt] CHECK CONSTRAINT [FK_Tc_Timecard_Gross_Schedule_Occupation_Id_Hg_Schedule_Occupation_Pt]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Pt]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Timecard_Gross_Tc_Timecard_Day_Hnw_Payout_Id_Tc_Timecard_Day_Pt] FOREIGN KEY([Tc_Timecard_Day_Hnw_Payout_Id])
REFERENCES [CapsPay].[Tc_Timecard_Day] ([Timecard_Day_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Pt] CHECK CONSTRAINT [FK_Tc_Timecard_Gross_Tc_Timecard_Day_Hnw_Payout_Id_Tc_Timecard_Day_Pt]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Pt]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Timecard_Gross_Timecard_Day_Id_Tc_Timecard_Day_Pt] FOREIGN KEY([Timecard_Day_Id])
REFERENCES [CapsPay].[Tc_Timecard_Day] ([Timecard_Day_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Pt] CHECK CONSTRAINT [FK_Tc_Timecard_Gross_Timecard_Day_Id_Tc_Timecard_Day_Pt]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Pt]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Timecard_Gross_Timecard_Header_Id_Tc_Timecard_Header_Pt] FOREIGN KEY([Timecard_Header_Id])
REFERENCES [CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Pt] CHECK CONSTRAINT [FK_Tc_Timecard_Gross_Timecard_Header_Id_Tc_Timecard_Header_Pt]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Pt]  WITH NOCHECK ADD  CONSTRAINT [FK_Tc_Timecard_Gross_Union_Local_Id_Ax_Union_Local_Pt] FOREIGN KEY([Union_Local_Id])
REFERENCES [CapsPay].[Ax_Union_Local] ([Union_Local_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Pt] CHECK CONSTRAINT [FK_Tc_Timecard_Gross_Union_Local_Id_Ax_Union_Local_Pt]
GO
----