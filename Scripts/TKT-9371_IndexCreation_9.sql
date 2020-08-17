
/****** Object:  Index [IX_Ps_Eor_Tax_Is_Deleted]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [IX_Ps_Eor_Tax_Is_Deleted] ON [CapsPay].[Ps_Eor_Tax_Pt]
(
	[Is_Deleted] ASC
)
INCLUDE([Amount],[Amount_Calculated_On],[Orig_Pay_Year_Month],[State],[Tax_Type_Id],[Taxable_Amount]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Ps_Eor_Tax_Is_Deleted_Pay_Year_Month]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [IX_Ps_Eor_Tax_Is_Deleted_Pay_Year_Month] ON [CapsPay].[Ps_Eor_Tax_Pt]
(
	[Is_Deleted] ASC,
	[Pay_Year_Month] ASC
)
INCLUDE([Amount],[Amount_Calculated_On],[State],[Tax_Type_Id],[Timecard_Header_Id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [Ix_ps_eor_tax_is_employee_tax_is_deleted]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [Ix_ps_eor_tax_is_employee_tax_is_deleted] ON [CapsPay].[Ps_Eor_Tax_Pt]
(
	[Is_Employee_Tax] ASC,
	[Is_Deleted] ASC
)
INCLUDE([Amount],[Is_Supplemental_Pay],[State],[Tax_Type_Id],[Timecard_Header_Id],[Timecard_Header_Void_Id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Ps_Eor_Tax_Is_Employee_Tax_Is_Deleted_Timecard_Header_Void_Id]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [IX_Ps_Eor_Tax_Is_Employee_Tax_Is_Deleted_Timecard_Header_Void_Id] ON [CapsPay].[Ps_Eor_Tax_Pt]
(
	[Is_Employee_Tax] ASC,
	[Is_Deleted] ASC,
	[Timecard_Header_Void_Id] ASC
)
INCLUDE([Amount],[Tax_Type_Id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_Ps_Eor_Tax_State]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [IX_Ps_Eor_Tax_State] ON [CapsPay].[Ps_Eor_Tax_Pt]
(
	[State] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Ps_Eor_Tax_Tax_Rate_Is_Deleted_Tax_Type_Id]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [IX_Ps_Eor_Tax_Tax_Rate_Is_Deleted_Tax_Type_Id] ON [CapsPay].[Ps_Eor_Tax_Pt]
(
	[Tax_Rate] ASC,
	[Is_Deleted] ASC,
	[Tax_Type_Id] ASC
)
INCLUDE([Ps_Eor_Tax_Id],[Timecard_Header_Id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Ps_Eor_Tax_Tax_Type_Id]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [IX_Ps_Eor_Tax_Tax_Type_Id] ON [CapsPay].[Ps_Eor_Tax_Pt]
(
	[Tax_Type_Id] ASC
)
INCLUDE([Amount],[Amount_Calculated_On],[Country],[Created_On],[Geocode],[Is_Deleted],[Is_Employee_Tax],[Is_Pending],[Is_Supplemental_Pay],[Orig_Pay_Year_Month],[Pay_Year_Month],[Ps_Eor_Tax_Id],[State],[State_W4_Effective_Date],[Tax_Rate],[Tax_Type],[Taxable_Amount],[Timecard_Header_Id],[Timecard_Header_Void_Id],[Update_Count],[Updated_By],[Updated_On]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Ps_Eor_Tax_Tax_Type_Id_Is_Employee_Tax_Is_Deleted]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [IX_Ps_Eor_Tax_Tax_Type_Id_Is_Employee_Tax_Is_Deleted] ON [CapsPay].[Ps_Eor_Tax_Pt]
(
	[Tax_Type_Id] ASC,
	[Is_Employee_Tax] ASC,
	[Is_Deleted] ASC
)
INCLUDE([Amount],[Timecard_Header_Id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Ps_Eor_Tax_Timecard_Header_Id_Is_Deleted]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [IX_Ps_Eor_Tax_Timecard_Header_Id_Is_Deleted] ON [CapsPay].[Ps_Eor_Tax_Pt]
(
	[Timecard_Header_Id] ASC,
	[Is_Deleted] ASC
)
INCLUDE([Amount],[Amount_Calculated_On],[Country],[Geocode],[Is_Employee_Tax],[Is_Supplemental_Pay],[State],[Tax_Type_Id],[Taxable_Amount],[Tax_Type]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Ps_Eor_Tax_Timecard_Header_Id_Is_Deleted_Pay_Year_Month]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [IX_Ps_Eor_Tax_Timecard_Header_Id_Is_Deleted_Pay_Year_Month] ON [CapsPay].[Ps_Eor_Tax_Pt]
(
	[Timecard_Header_Id] ASC,
	[Is_Deleted] ASC,
	[Pay_Year_Month] ASC
)
INCLUDE([Amount],[Amount_Calculated_On],[Is_Employee_Tax],[Orig_Pay_Year_Month],[State],[Tax_Type_Id],[Taxable_Amount]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Ps_Eor_Tax_Timecard_Header_Id_Is_Employee_Tax_Is_Deleted]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [IX_Ps_Eor_Tax_Timecard_Header_Id_Is_Employee_Tax_Is_Deleted] ON [CapsPay].[Ps_Eor_Tax_Pt]
(
	[Timecard_Header_Id] ASC,
	[Is_Employee_Tax] ASC,
	[Is_Deleted] ASC
)
INCLUDE([Amount],[Is_Supplemental_Pay],[State],[Tax_Type_Id],[Timecard_Header_Void_Id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Ps_Eor_Tax_Timecard_Header_Id_Tax_Rate_Is_Deleted_Tax_Type_Id]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [IX_Ps_Eor_Tax_Timecard_Header_Id_Tax_Rate_Is_Deleted_Tax_Type_Id] ON [CapsPay].[Ps_Eor_Tax_Pt]
(
	[Timecard_Header_Id] ASC,
	[Tax_Rate] ASC,
	[Is_Deleted] ASC,
	[Tax_Type_Id] ASC
)
INCLUDE([Ps_Eor_Tax_Id],[Tax_Type]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Ps_Eor_Tax_Timecard_Header_Void_Id]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [IX_Ps_Eor_Tax_Timecard_Header_Void_Id] ON [CapsPay].[Ps_Eor_Tax_Pt]
(
	[Timecard_Header_Void_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

/****** Object:  Index [IX_Fr_Fringe_Line_Id_Timecard_Header_Id_Is_Deleted]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [IX_Fr_Fringe_Line_Id_Timecard_Header_Id_Is_Deleted] ON [CapsPay].[Tc_Fringe_Pt]
(
	[Fr_Fringe_Line_Id] ASC,
	[Timecard_Header_Id] ASC,
	[Is_Deleted] ASC
)
INCLUDE([Fringe_Amount]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Tc_Fringe_Fr_Fringe_Line_Id_Is_Deleted]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [IX_Tc_Fringe_Fr_Fringe_Line_Id_Is_Deleted] ON [CapsPay].[Tc_Fringe_Pt]
(
	[Fr_Fringe_Line_Id] ASC,
	[Is_Deleted] ASC
)
INCLUDE([Fringe_Amount],[Timecard_Day_Id],[Timecard_Header_Id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Tc_Fringe_Is_Deleted]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [IX_Tc_Fringe_Is_Deleted] ON [CapsPay].[Tc_Fringe_Pt]
(
	[Is_Deleted] ASC
)
INCLUDE([Fr_Fringe_Line_Id],[Fringe_Amount],[Timecard_Day_Id],[Timecard_Header_Id],[Schedule_Occupation_Id],[Multiplier_Code],[Fringe_Rate],[Calc_By],[Fringe_Effective_Date]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Tc_Fringe_Is_Deleted_Fringe_Amount]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [IX_Tc_Fringe_Is_Deleted_Fringe_Amount] ON [CapsPay].[Tc_Fringe_Pt]
(
	[Is_Deleted] ASC,
	[Fringe_Amount] ASC
)
INCLUDE([Fr_Fringe_Line_Id],[Tc_Fringe_Id],[Timecard_Day_Id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Tc_Fringe_Timecard_Day_Id_Is_Deleted_Fringe_Amount]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [IX_Tc_Fringe_Timecard_Day_Id_Is_Deleted_Fringe_Amount] ON [CapsPay].[Tc_Fringe_Pt]
(
	[Timecard_Day_Id] ASC,
	[Is_Deleted] ASC,
	[Fringe_Amount] ASC
)
INCLUDE([Fr_Fringe_Line_Id],[Tc_Fringe_Id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [Ix_tc_fringe_timecard_header_id_is_deleted]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [Ix_tc_fringe_timecard_header_id_is_deleted] ON [CapsPay].[Tc_Fringe_Pt]
(
	[Timecard_Header_Id] ASC,
	[Is_Deleted] ASC
)
INCLUDE([Calc_By],[Client_Prod_Job_Num_Id],[Fr_Fringe_Line_Id],[Fringe_Amount],[Fringe_Effective_Date],[Fringe_Quantity],[Fringe_Rate],[Multiplier_Code],[Schedule_Occupation_Id],[Timecard_Day_Id],[Tk1_Val],[Tk1_Val_Fringe],[Tk10_Val],[Tk2_Val],[Tk3_Val],[Tk4_Val],[Tk5_Val],[Tk6_Val],[Tk7_Val],[Tk8_Val],[Tk9_Val]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Tc_Fringe_Timecard_Header_Id_Is_Deleted_Fringe_Amount]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [IX_Tc_Fringe_Timecard_Header_Id_Is_Deleted_Fringe_Amount] ON [CapsPay].[Tc_Fringe_Pt]
(
	[Timecard_Header_Id] ASC,
	[Is_Deleted] ASC,
	[Fringe_Amount] ASC
)
INCLUDE([Calc_By],[Fr_Fringe_Line_Id],[Fringe_Effective_Date],[Fringe_Quantity],[Fringe_Rate],[Multiplier_Code],[Schedule_Occupation_Id],[Tc_Fringe_Id],[Timecard_Day_Id],[Tk1_Val],[Tk10_Val],[Tk2_Val],[Tk3_Val],[Tk4_Val],[Tk5_Val],[Tk6_Val],[Tk7_Val],[Tk8_Val],[Tk9_Val],[Update_Count],[Updated_By],[Updated_On]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO


/****** Object:  Index [IX_Tc_Timecard_Billing_Fee_Is_Deleted]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Billing_Fee_Is_Deleted] ON [CapsPay].[Tc_Timecard_Billing_Fee_Pt]
(
	[Is_Deleted] ASC
)
INCLUDE([Amount],[Amount_Billed_On],[Calc_By],[Client_Prod_Job_Num_Id],[Country],[Created_On],[Description],[Fee_Type_Id],[Fr_Fringe_Line_Id],[Is_Flat],[Line_Type],[Schedule_Occupation_Id],[State],[Tax_Rate],[Taxable_Amount],[Temp_Id],[Timecard_Billing_Fee_Id],[Timecard_Header_Id],[Tk_Work_State],[Tk1_Val],[Tk1_Val_Fringe],[Tk10_Val],[Tk2_Val],[Tk3_Val],[Tk4_Val],[Tk5_Val],[Tk6_Val],[Tk7_Val],[Tk8_Val],[Tk9_Val],[Update_Count],[Updated_By],[Updated_On],[Wc_Code_Id],[Wc_State_Id],[Work_Date],[Work_State]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [Ix_tc_timecard_billing_fee_timecard_header_id_is_deleted]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [Ix_tc_timecard_billing_fee_timecard_header_id_is_deleted] ON [CapsPay].[Tc_Timecard_Billing_Fee_Pt]
(
	[Timecard_Header_Id] ASC,
	[Is_Deleted] ASC
)
INCLUDE([Amount],[Amount_Billed_On],[Calc_By],[Client_Prod_Job_Num_Id],[Country],[Created_On],[Description],[Fee_Type_Id],[Fr_Fringe_Line_Id],[Is_Flat],[Line_Type],[Schedule_Occupation_Id],[State],[Tax_Rate],[Taxable_Amount],[Temp_Id],[Timecard_Billing_Fee_Id],[Tk_Work_State],[Tk1_Val],[Tk1_Val_Fringe],[Tk10_Val],[Tk2_Val],[Tk3_Val],[Tk4_Val],[Tk5_Val],[Tk6_Val],[Tk7_Val],[Tk8_Val],[Tk9_Val],[Update_Count],[Updated_By],[Updated_On],[Wc_Code_Id],[Work_Date],[Work_State]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_Tc_Timecard_Billing_Fee_Timecard_Header_Id_Is_Deleted_Line_Type]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Billing_Fee_Timecard_Header_Id_Is_Deleted_Line_Type] ON [CapsPay].[Tc_Timecard_Billing_Fee_Pt]
(
	[Timecard_Header_Id] ASC,
	[Is_Deleted] ASC,
	[Line_Type] ASC
)
INCLUDE([Amount],[Amount_Billed_On],[Calc_By],[Country],[Description],[Fee_Type_Id],[Fr_Fringe_Line_Id],[Is_Flat],[Schedule_Occupation_Id],[State],[Taxable_Amount],[Timecard_Billing_Fee_Id],[Wc_Code_Id],[Work_Date],[Work_State]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

/****** Object:  Index [IX_Tc_Timecard_Billing_Tax_Is_Deleted]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Billing_Tax_Is_Deleted] ON [CapsPay].[Tc_Timecard_Billing_Tax_Pt]
(
	[Is_Deleted] ASC
)
INCLUDE([Amount],[Amount_Billed_On],[Tax_Type_Id],[Taxable_Amount],[Timecard_Header_Id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Tc_Timecard_Billing_Tax_Timecard_Header_Id_Is_Deleted]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Billing_Tax_Timecard_Header_Id_Is_Deleted] ON [CapsPay].[Tc_Timecard_Billing_Tax_Pt]
(
	[Timecard_Header_Id] ASC,
	[Is_Deleted] ASC
)
INCLUDE([Amount],[Amount_Billed_On],[Calc_By],[Client_Prod_Job_Num_Id],[Country],[Created_On],[Description],[Is_Flat],[Schedule_Occupation_Id],[State],[Tax_Rate],[Tax_Type_Id],[Taxable_Amount],[Temp_Id],[Timecard_Billing_Tax_Id],[Tk_Work_State],[Tk1_Val],[Tk1_Val_Fringe],[Tk10_Val],[Tk2_Val],[Tk3_Val],[Tk4_Val],[Tk5_Val],[Tk6_Val],[Tk7_Val],[Tk8_Val],[Tk9_Val],[Update_Count],[Updated_By],[Updated_On],[Work_Date],[Work_State]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_Tc_Timecard_Billing_Tax_Timecard_Header_Id_Tk1_Val_Is_Deleted]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Billing_Tax_Timecard_Header_Id_Tk1_Val_Is_Deleted] ON [CapsPay].[Tc_Timecard_Billing_Tax_Pt]
(
	[Timecard_Header_Id] ASC,
	[Tk1_Val] ASC,
	[Is_Deleted] ASC
)
INCLUDE([Description],[Schedule_Occupation_Id],[Tax_Type],[Tax_Type_Id],[Timecard_Billing_Tax_Id],[Work_Date],[Work_State]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

/****** Object:  Index [IX_Tc_Timecard_Gross_Is_Compable_Is_Deleted]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Compable_Is_Deleted] ON [CapsPay].[Tc_Timecard_Gross_Pt]
(
	[Is_Compable] ASC,
	[Is_Deleted] ASC
)
INCLUDE([Client_Prod_Job_Num_Id],[G_Mult],[Geocode],[Pay_Type],[Project_Location_Id],[Schedule_Occupation_Id],[Timecard_Day_Id],[Timecard_Header_Id],[Tk1_Val],[Tk10_Val],[Tk2_Val],[Tk3_Val],[Tk4_Val],[Tk5_Val],[Tk6_Val],[Tk7_Val],[Tk8_Val],[Tk9_Val],[Work_Start_Date],[Work_State]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [Ix_tc_timecard_gross_is_deleted]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [Ix_tc_timecard_gross_is_deleted] ON [CapsPay].[Tc_Timecard_Gross_Pt]
(
	[Is_Deleted] ASC
)
INCLUDE([Client_Prod_Job_Num_Id],[Contract_Id],[Exp_Mask],[G_Calc_Pay_Rate],[G_Gross],[G_Hours],[G_Pension_Hours],[Hourly_Scale_Rate],[Is_Expense],[Is_Taxable],[Occupation_Id],[Pay_Rate],[Pay_Type],[Pay_Type_Id],[Project_Employee_Id],[Project_Location_Id],[Rev_Mask],[Schedule_Occupation_Id],[Tc_Timecard_Day_Hnw_Payout_Id],[Timecard_Day_Id],[Timecard_Gross_Id],[Timecard_Header_Id],[Tk1_Val],[Union_Local_Id],[Work_End_Date],[Work_Start_Date],[Work_State],[Pay_Type_Code],[Actual_Work_Hours],[Sick_Time_Hours],[Location_Id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_Tc_Timecard_Gross_Is_Deleted_Pay_Type_Code_G_Gross]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Deleted_Pay_Type_Code_G_Gross] ON [CapsPay].[Tc_Timecard_Gross_Pt]
(
	[Is_Deleted] ASC,
	[Pay_Type_Code] ASC,
	[G_Gross] ASC
)
INCLUDE([Timecard_Day_Id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [Ix_Tc_Timecard_Gross_Is_Deleted_Pay_Type_Id]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [Ix_Tc_Timecard_Gross_Is_Deleted_Pay_Type_Id] ON [CapsPay].[Tc_Timecard_Gross_Pt]
(
	[Is_Deleted] ASC,
	[Pay_Type_Id] ASC
)
INCLUDE([Timecard_Header_Id],[Pay_Type_Code],[Schedule_Occupation_Id],[Sick_Time_Hours],[Work_State],[Actual_Work_Hours],[Work_Start_Date],[Work_End_Date],[Union_Local_Id],[Project_Location_Id],[Location_Id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Tc_Timecard_Gross_Is_Deleted_Project_Location_Id]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Deleted_Project_Location_Id] ON [CapsPay].[Tc_Timecard_Gross_Pt]
(
	[Is_Deleted] ASC,
	[Project_Location_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Tc_Timecard_Gross_Is_Deleted_Work_Start_Date]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Deleted_Work_Start_Date] ON [CapsPay].[Tc_Timecard_Gross_Pt]
(
	[Is_Deleted] ASC,
	[Work_Start_Date] ASC
)
INCLUDE([Client_Prod_Job_Num_Id],[G_Calc_Pay_Rate],[G_Gross],[G_Hours],[Pay_Type],[Pay_Type_Id],[Schedule_Occupation_Id],[Timecard_Day_Id],[Timecard_Gross_Id],[Timecard_Header_Id],[Tk1_Val]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Tc_Timecard_Gross_Is_Pensionable_Is_Deleted]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Pensionable_Is_Deleted] ON [CapsPay].[Tc_Timecard_Gross_Pt]
(
	[Is_Pensionable] ASC,
	[Is_Deleted] ASC
)
INCLUDE([Contract_Id],[G_Gross],[G_Hours],[G_Pension_Hours],[Occupation_Id],[Pay_Type_Id],[Schedule_Occupation_Id],[Timecard_Day_Id],[Timecard_Header_Id],[Union_Local_Id],[Work_End_Date],[Work_Start_Date],[Work_State]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Tc_Timecard_Gross_Is_Taxable_Is_Deleted]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Taxable_Is_Deleted] ON [CapsPay].[Tc_Timecard_Gross_Pt]
(
	[Is_Taxable] ASC,
	[Is_Deleted] ASC
)
INCLUDE([Actual_Work_Hours],[G_Gross],[G_Hours],[Geocode],[Is_Supplemental_Pay],[is_worked_hours],[Location_Id],[Project_Employee_Id],[Project_Location_Id],[Schedule_Occupation_Id],[Timecard_Header_Id],[Work_End_Date],[Work_Start_Date]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Tc_Timecard_Gross_Is_Taxable_Is_Deleted_Is_Misc]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Taxable_Is_Deleted_Is_Misc] ON [CapsPay].[Tc_Timecard_Gross_Pt]
(
	[Is_Taxable] ASC,
	[Is_Deleted] ASC,
	[Is_Misc] ASC
)
INCLUDE([G_Gross],[Pay_Type_Id],[Timecard_Header_Id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_Tc_Timecard_Gross_Pay_Type]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Pay_Type] ON [CapsPay].[Tc_Timecard_Gross_Pt]
(
	[Pay_Type] ASC
)
INCLUDE([Actual_Work_Hours],[Benefit_Hourly_Scale_Rate],[Client_Prod_Job_Num_Id],[Contract_Id],[Exp_Mask],[Exp_Mask_Corp],[Expense_Location],[G_Calc_Pay_Rate],[G_Gross],[G_Hours],[G_Is_Force],[G_Mp1units],[G_Mp2units],[G_Mult],[G_Pension_Hours],[Geocode],[Hourly_Ot_Rate],[Hourly_Pay_Rate],[Hourly_Scale_Rate],[Is_Actual_Work],[Is_Billable],[Is_Commissionable],[Is_Compable],[Is_Deleted],[Is_Expense],[Is_Feesable],[Is_From_Calc],[Is_Hide_Rate],[Is_Holidayable],[Is_Misc],[Is_Multiple],[Is_On_Prod],[Is_Other_Pay],[Is_Override_Pay_Amount],[Is_Override_Sick_Time_Hours],[Is_Pensionable],[Is_Supplemental_Pay],[Is_Taxable],[Is_Usage],[Is_Vacationable],[Job_Gl],[Location_Id],[Occupation_Id],[Pay_Rate],[Pay_Type_Code],[Pay_Type_Id],[Proj_Gl],[Project_Employee_Id],[Project_Location_Id],[Rev_Mask],[Rev_Mask_Corp],[Scale],[Schedule_Occupation_Id],[Sick_Time_Hours],[Sort_Order],[Tc_Fringe_Payout_Id],[Tc_Timecard_Day_Hnw_Payout_Id],[Temp_Id],[Timecard_Day_Id],[Timecard_Gross_Id],[Timecard_Header_Id],[Tk1_Val],[Tk10_Val],[Tk2_Val],[Tk3_Val],[Tk4_Val],[Tk5_Val],[Tk6_Val],[Tk7_Val],[Tk8_Val],[Tk9_Val],[Union_Id],[Union_Local_Id],[Update_Count],[Updated_By],[Updated_On],[Voucher_Number],[Work_Day_Num],[Work_Dept],[Work_Div],[Work_End_Date],[Work_Start_Date],[Work_State],[Work_Status],[Work_Zone]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Tc_Timecard_Gross_Pay_Type_Id]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Pay_Type_Id] ON [CapsPay].[Tc_Timecard_Gross_Pt]
(
	[Pay_Type_Id] ASC
)
INCLUDE([Timecard_Header_Id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_Tc_Timecard_Gross_Pay_Type_Location_Id]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Pay_Type_Location_Id] ON [CapsPay].[Tc_Timecard_Gross_Pt]
(
	[Pay_Type] ASC,
	[Location_Id] ASC
)
INCLUDE([Actual_Work_Hours],[Benefit_Hourly_Scale_Rate],[Client_Prod_Job_Num_Id],[Contract_Id],[Exp_Mask],[Exp_Mask_Corp],[Expense_Location],[G_Calc_Pay_Rate],[G_Gross],[G_Hours],[G_Is_Force],[G_Mp1units],[G_Mp2units],[G_Mult],[G_Pension_Hours],[Geocode],[Hourly_Ot_Rate],[Hourly_Pay_Rate],[Hourly_Scale_Rate],[Is_Actual_Work],[Is_Billable],[Is_Commissionable],[Is_Compable],[Is_Deleted],[Is_Expense],[Is_Feesable],[Is_From_Calc],[Is_Hide_Rate],[Is_Holidayable],[Is_Misc],[Is_Multiple],[Is_On_Prod],[Is_Other_Pay],[Is_Override_Pay_Amount],[Is_Override_Sick_Time_Hours],[Is_Pensionable],[Is_Supplemental_Pay],[Is_Taxable],[Is_Usage],[Is_Vacationable],[Job_Gl],[Occupation_Id],[Pay_Rate],[Pay_Type_Code],[Pay_Type_Id],[Proj_Gl],[Project_Employee_Id],[Project_Location_Id],[Rev_Mask],[Rev_Mask_Corp],[Scale],[Schedule_Occupation_Id],[Sick_Time_Hours],[Sort_Order],[Tc_Fringe_Payout_Id],[Tc_Timecard_Day_Hnw_Payout_Id],[Temp_Id],[Timecard_Day_Id],[Timecard_Gross_Id],[Timecard_Header_Id],[Tk1_Val],[Tk10_Val],[Tk2_Val],[Tk3_Val],[Tk4_Val],[Tk5_Val],[Tk6_Val],[Tk7_Val],[Tk8_Val],[Tk9_Val],[Union_Id],[Union_Local_Id],[Update_Count],[Updated_By],[Updated_On],[Voucher_Number],[Work_Day_Num],[Work_Dept],[Work_Div],[Work_End_Date],[Work_Start_Date],[Work_State],[Work_Status],[Work_Zone]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Tc_Timecard_Gross_Schedule_Occupation_Id_Is_Deleted]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Schedule_Occupation_Id_Is_Deleted] ON [CapsPay].[Tc_Timecard_Gross_Pt]
(
	[Schedule_Occupation_Id] ASC,
	[Is_Deleted] ASC
)
INCLUDE([Timecard_Header_Id]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Tc_Timecard_Gross_Tc_Fringe_Payout_Id]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Tc_Fringe_Payout_Id] ON [CapsPay].[Tc_Timecard_Gross_Pt]
(
	[Tc_Fringe_Payout_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Tc_Timecard_Gross_Tc_Timecard_Day_Hnw_Payout_Id]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Tc_Timecard_Day_Hnw_Payout_Id] ON [CapsPay].[Tc_Timecard_Gross_Pt]
(
	[Tc_Timecard_Day_Hnw_Payout_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Tc_Timecard_Gross_Timecard_Day_Id_Is_Deleted]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Timecard_Day_Id_Is_Deleted] ON [CapsPay].[Tc_Timecard_Gross_Pt]
(
	[Timecard_Day_Id] ASC,
	[Is_Deleted] ASC
)
INCLUDE([Actual_Work_Hours],[Benefit_Hourly_Scale_Rate],[Client_Prod_Job_Num_Id],[Work_End_Date],[Work_Start_Date],[Work_State],[Tk8_Val],[Tk9_Val],[Union_Local_Id],[Voucher_Number],[Work_Dept],[Work_Div],[Tk2_Val],[Tk3_Val],[Tk4_Val],[Tk5_Val],[Tk6_Val],[Tk7_Val],[Sort_Order],[Tc_Timecard_Day_Hnw_Payout_Id],[Timecard_Gross_Id],[Timecard_Header_Id],[Tk1_Val],[Tk10_Val],[Project_Location_Id],[Rev_Mask],[Rev_Mask_Corp],[Scale],[Schedule_Occupation_Id],[Sick_Time_Hours],[Pay_Rate],[Pay_Type],[Pay_Type_Code],[Pay_Type_Id],[Proj_Gl],[Project_Employee_Id],[Is_Supplemental_Pay],[Is_Taxable],[Is_Usage],[Is_Vacationable],[Job_Gl],[Occupation_Id],[Is_Misc],[Is_Multiple],[Is_Other_Pay],[Is_Override_Pay_Amount],[Is_Override_Sick_Time_Hours],[Is_Pensionable],[Is_Commissionable],[Is_Compable],[Is_Expense],[Is_Feesable],[Is_Hide_Rate],[Is_Holidayable],[G_Mult],[G_Pension_Hours],[Geocode],[Hourly_Ot_Rate],[Hourly_Pay_Rate],[Hourly_Scale_Rate],[Contract_Id],[Exp_Mask],[Exp_Mask_Corp],[G_Calc_Pay_Rate],[G_Gross],[G_Hours],[Updated_On],[Updated_By],[Expense_Location]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [Ix_tc_timecard_gross_timecard_header_id]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [Ix_tc_timecard_gross_timecard_header_id] ON [CapsPay].[Tc_Timecard_Gross_Pt]
(
	[Timecard_Header_Id] ASC
)
INCLUDE([Exp_Mask],[Exp_Mask_Corp],[Is_Commissionable],[Is_Compable],[Is_Deleted],[Is_Expense],[Is_Feesable],[Is_From_Calc],[Is_Holidayable],[Is_Misc],[Is_Multiple],[Is_Other_Pay],[Is_Pensionable],[Is_Supplemental_Pay],[Is_Taxable],[Is_Usage],[Is_Vacationable],[Pay_Type],[Pay_Type_Code],[Pay_Type_Id],[Rev_Mask],[Rev_Mask_Corp],[Timecard_Gross_Id],[Updated_By],[Updated_On]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [Ix_tc_timecard_gross_timecard_header_id_is_deleted]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [Ix_tc_timecard_gross_timecard_header_id_is_deleted] ON [CapsPay].[Tc_Timecard_Gross_Pt]
(
	[Timecard_Header_Id] ASC,
	[Is_Deleted] ASC
)
INCLUDE([Actual_Work_Hours],[Benefit_Hourly_Scale_Rate],[Client_Prod_Job_Num_Id],[Contract_Id],[Exp_Mask],[Exp_Mask_Corp],[Expense_Location],[G_Calc_Pay_Rate],[G_Gross],[G_Hours],[G_Mult],[G_Pension_Hours],[Geocode],[Hourly_Ot_Rate],[Hourly_Pay_Rate],[Hourly_Scale_Rate],[Is_Commissionable],[Is_Compable],[Is_Expense],[Is_Feesable],[Is_Hide_Rate],[Is_Holidayable],[Is_Misc],[Is_Multiple],[Is_Other_Pay],[Is_Override_Pay_Amount],[Is_Override_Sick_Time_Hours],[Is_Pensionable],[Is_Supplemental_Pay],[Is_Taxable],[Is_Usage],[Is_Vacationable],[Job_Gl],[Location_Id],[Occupation_Id],[Pay_Rate],[Pay_Type],[Pay_Type_Code],[Pay_Type_Id],[Proj_Gl],[Project_Employee_Id],[Project_Location_Id],[Rev_Mask],[Rev_Mask_Corp],[Scale],[Schedule_Occupation_Id],[Sick_Time_Hours],[Sort_Order],[Tc_Fringe_Payout_Id],[Timecard_Day_Id],[Timecard_Gross_Id],[Tk1_Val],[Tk10_Val],[Tk2_Val],[Tk3_Val],[Tk4_Val],[Tk5_Val],[Tk6_Val],[Tk7_Val],[Tk8_Val],[Tk9_Val],[Union_Id],[Union_Local_Id],[Update_Count],[Updated_By],[Updated_On],[Voucher_Number],[Work_Dept],[Work_Div],[Work_End_Date],[Work_Start_Date],[Work_State],[Work_Status]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Tc_Timecard_Gross_Timecard_Header_Id_Is_Taxable_Is_Deleted]    Script Date: 7/26/2020 2:34:43 PM ******/
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Timecard_Header_Id_Is_Taxable_Is_Deleted] ON [CapsPay].[Tc_Timecard_Gross_Pt]
(
	[Timecard_Header_Id] ASC,
	[Is_Taxable] ASC,
	[Is_Deleted] ASC
)
INCLUDE([Actual_Work_Hours],[G_Gross],[G_Hours],[Geocode],[Is_Supplemental_Pay],[is_worked_hours],[Location_Id],[Project_Employee_Id],[Project_Location_Id],[Schedule_Occupation_Id],[Work_End_Date],[Work_Start_Date]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

