CREATE TABLE [CapsPay].[Tc_Timecard_Header]
(
[Timecard_Header_Id] [bigint] NOT NULL IDENTITY(2631009, 1) NOT FOR REPLICATION,
[Location_Id] [smallint] NULL,
[Project_Location_Id] [int] NULL,
[Client_Prod_Job_Num_Id] [int] NULL,
[Created_By] [int] NULL,
[Start_Of_Week] [date] NULL,
[Contract_Id] [int] NULL,
[Is_No_Pension] [bit] NULL CONSTRAINT [DF_Tc_Timecard_Header_Is_No_Pension] DEFAULT ((0)),
[Occupation_Id] [int] NULL,
[Pay_Rate] [decimal] (16, 6) NULL,
[Rate_Units] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Hourly_Pay_Rate] [decimal] (16, 6) NULL,
[Is_Pay_Premium_Ot] [bit] NULL CONSTRAINT [DF_Tc_Timecard_Header_Is_Pay_Premium_Ot] DEFAULT ((0)),
[Ot_Premium_Based_On] [decimal] (6, 4) NULL CONSTRAINT [DF_Tc_Timecard_Header_Ot_Premium_Based_On] DEFAULT ((0.0000)),
[Hourly_Ot_Rate] [decimal] (16, 6) NULL,
[Prior_Period_Work_Days] [int] NULL,
[Is_Override_Consec_Days] [bit] NULL,
[Guarantee_Hours] [decimal] (5, 2) NULL,
[Guarantee_Days] [smallint] NULL,
[Min_Call_Hrs] [decimal] (5, 2) NULL,
[Is_Payout_Holiday] [bit] NULL,
[Is_Payout_Vacation] [bit] NULL,
[Is_Payout_Ot_Only] [bit] NULL,
[Is_Payout_St_Only] [bit] NULL,
[Total_Gross] [decimal] (20, 2) NULL CONSTRAINT [DF_Tc_Timecard_Header_Total_Gross] DEFAULT ((0.00)),
[Total_Expenses] [decimal] (20, 2) NULL CONSTRAINT [DF_Tc_Timecard_Header_Total_Expenses] DEFAULT ((0.00)),
[Total_Otherpay] [decimal] (20, 2) NULL,
[Estimated_Gross] [decimal] (20, 2) NULL CONSTRAINT [DF_Tc_Timecard_Header_Estimated_Gross] DEFAULT ((0.00)),
[Pay_Freq] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Voucher_Number] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_New_Commercial] [bit] NULL CONSTRAINT [DF_Tc_Timecard_Header_Is_New_Commercial] DEFAULT ((0)),
[Hire_Location_Id] [smallint] NULL,
[Is_Allow_Partial_Work_Week] [bit] NULL CONSTRAINT [DF_Tc_Timecard_Header_Is_Allow_Partial_Work_Week] DEFAULT ((0)),
[Pay_Sheet_Id] [bigint] NULL,
[Is_Deductions_Calced] [bit] NULL CONSTRAINT [DF_Tc_Timecard_Header_Is_Deductions_Calced] DEFAULT ((0)),
[Is_Fringes_Calced] [bit] NULL CONSTRAINT [DF_Tc_Timecard_Header_Is_Fringes_Calced] DEFAULT ((0)),
[Temp_Id] [bigint] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Batch_Id] [bigint] NULL,
[Project_Employee_Id] [int] NULL,
[Eor_Employee_Id] [int] NULL,
[Timecard_Header_Adjusted_From_Id] [bigint] NULL,
[Is_Reduce_Fwt_To_Avoid_Recoup] [bit] NULL CONSTRAINT [DF__tc_timeca__Is_Re__6B7D1D99] DEFAULT ((1)),
[Is_Reduce_Swt_To_Avoid_Recoup] [bit] NULL CONSTRAINT [DF__tc_timeca__Is_Re__6C7141D2] DEFAULT ((1)),
[Resident_Geocode] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Work_Period_D] [int] NULL CONSTRAINT [DF__tc_timeca__Work___6D65660B] DEFAULT ((0)),
[Work_Period_W] [int] NULL CONSTRAINT [DF__tc_timeca__Work___6E598A44] DEFAULT ((0)),
[Work_Period_Bw] [int] NULL CONSTRAINT [DF__tc_timeca__Work___6F4DAE7D] DEFAULT ((0)),
[Work_Period_Sm] [int] NULL CONSTRAINT [DF__tc_timeca__Work___7041D2B6] DEFAULT ((0)),
[Work_Period_M] [int] NULL CONSTRAINT [DF__tc_timeca__Work___7135F6EF] DEFAULT ((0)),
[Work_Period_Q] [int] NULL CONSTRAINT [DF__tc_timeca__Work___722A1B28] DEFAULT ((0)),
[Work_Period_Sa] [int] NULL CONSTRAINT [DF__tc_timeca__Work___731E3F61] DEFAULT ((0)),
[Work_Period_A] [int] NULL CONSTRAINT [DF__tc_timeca__Work___7412639A] DEFAULT ((0)),
[Check_Memo] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Flagged] [bit] NULL,
[Is_Cfwt_Exempt] [bit] NULL CONSTRAINT [DF__tc_timeca__Is_Cf__750687D3] DEFAULT ((0)),
[Is_Sick_Time_Accrual] [bit] NULL CONSTRAINT [DF__tc_timeca__Is_Si__75FAAC0C] DEFAULT ((1)),
[Union_Local_Id] [int] NULL,
[Timecard_Type_Id] [tinyint] NULL,
[Prev_Timecard_Type_Id] [tinyint] NULL,
[Is_Calc_Error] [bit] NULL
)
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Header] ADD CONSTRAINT [PK_Tc_Timecard_Header] PRIMARY KEY CLUSTERED  ([Timecard_Header_Id])
GO
CREATE NONCLUSTERED INDEX [Ix_tc_timecard_header_batch_id_is_deleted] ON [CapsPay].[Tc_Timecard_Header] ([Batch_Id], [Is_Deleted]) INCLUDE ([Eor_Employee_Id], [Occupation_Id], [Pay_Sheet_Id], [Project_Employee_Id], [Timecard_Header_Adjusted_From_Id], [Timecard_Header_Id], [Timecard_Type_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Eor_Employee_Id] ON [CapsPay].[Tc_Timecard_Header] ([Eor_Employee_Id]) INCLUDE ([Timecard_Header_Id])
GO
CREATE NONCLUSTERED INDEX [Ix_tc_timecard_header_is_deleted] ON [CapsPay].[Tc_Timecard_Header] ([Is_Deleted]) INCLUDE ([Batch_Id], [Client_Prod_Job_Num_Id], [Eor_Employee_Id], [Hire_Location_Id], [Is_Cfwt_Exempt], [Is_No_Pension], [Location_Id], [Occupation_Id], [Pay_Sheet_Id], [Project_Employee_Id], [Project_Location_Id], [Resident_Geocode], [Start_Of_Week], [Timecard_Header_Adjusted_From_Id], [Timecard_Header_Id], [Timecard_Type_Id], [Voucher_Number], [Work_Period_A], [Work_Period_Bw], [Work_Period_D], [Work_Period_M], [Work_Period_Q], [Work_Period_Sa], [Work_Period_Sm], [Work_Period_W])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Is_Deleted_Batch_Id] ON [CapsPay].[Tc_Timecard_Header] ([Is_Deleted], [Batch_Id]) INCLUDE ([Is_Calc_Error], [Is_Flagged])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Is_Deleted_Eor_Employee_Id] ON [CapsPay].[Tc_Timecard_Header] ([Is_Deleted], [Eor_Employee_Id]) INCLUDE ([Batch_Id], [Check_Memo], [Client_Prod_Job_Num_Id], [Contract_Id], [Created_By], [Estimated_Gross], [Guarantee_Days], [Guarantee_Hours], [Hire_Location_Id], [Hourly_Ot_Rate], [Hourly_Pay_Rate], [Is_Allow_Partial_Work_Week], [Is_Calc_Error], [Is_Cfwt_Exempt], [Is_Deductions_Calced], [Is_Flagged], [Is_Fringes_Calced], [Is_New_Commercial], [Is_No_Pension], [Is_Override_Consec_Days], [Is_Pay_Premium_Ot], [Is_Payout_Holiday], [Is_Payout_Ot_Only], [Is_Payout_St_Only], [Is_Payout_Vacation], [Is_Reduce_Fwt_To_Avoid_Recoup], [Is_Reduce_Swt_To_Avoid_Recoup], [Is_Sick_Time_Accrual], [Location_Id], [Min_Call_Hrs], [Occupation_Id], [Ot_Premium_Based_On], [Pay_Freq], [Pay_Rate], [Pay_Sheet_Id], [Prev_Timecard_Type_Id], [Prior_Period_Work_Days], [Project_Employee_Id], [Project_Location_Id], [Rate_Units], [Resident_Geocode], [Start_Of_Week], [Temp_Id], [Timecard_Header_Adjusted_From_Id], [Timecard_Header_Id], [Timecard_Type_Id], [Total_Expenses], [Total_Gross], [Total_Otherpay], [Union_Local_Id], [Update_Count], [Updated_By], [Updated_On], [Voucher_Number], [Work_Period_A], [Work_Period_Bw], [Work_Period_D], [Work_Period_M], [Work_Period_Q], [Work_Period_Sa], [Work_Period_Sm], [Work_Period_W])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Is_Deleted_Eor_Employee_Id_Pay_Sheet_Id] ON [CapsPay].[Tc_Timecard_Header] ([Is_Deleted], [Eor_Employee_Id], [Pay_Sheet_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Project_Employee_Id_Is_Deleted] ON [CapsPay].[Tc_Timecard_Header] ([Is_Deleted], [Project_Employee_Id]) INCLUDE ([Batch_Id], [Occupation_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Is_Deleted_Timecard_Type_Id] ON [CapsPay].[Tc_Timecard_Header] ([Is_Deleted], [Timecard_Type_Id]) INCLUDE ([Batch_Id], [Client_Prod_Job_Num_Id], [Contract_Id], [Eor_Employee_Id], [Location_Id], [Occupation_Id], [Pay_Sheet_Id], [Project_Employee_Id], [Timecard_Header_Id], [Union_Local_Id], [Voucher_Number])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Occupation_Id_Is_Deleted] ON [CapsPay].[Tc_Timecard_Header] ([Occupation_Id], [Is_Deleted]) INCLUDE ([Batch_Id], [Check_Memo], [Client_Prod_Job_Num_Id], [Hourly_Pay_Rate], [Is_Cfwt_Exempt], [Is_Flagged], [Is_Sick_Time_Accrual], [Location_Id], [Pay_Rate], [Prev_Timecard_Type_Id], [Project_Employee_Id], [Rate_Units], [Resident_Geocode], [Start_Of_Week], [Timecard_Header_Adjusted_From_Id], [Timecard_Header_Id], [Timecard_Type_Id], [Update_Count], [Updated_By], [Updated_On], [Work_Period_A], [Work_Period_Bw], [Work_Period_D], [Work_Period_M], [Work_Period_Q], [Work_Period_Sa], [Work_Period_Sm], [Work_Period_W])
GO
CREATE NONCLUSTERED INDEX [Ix_tc_timecard_header_pay_sheet_id_is_deleted] ON [CapsPay].[Tc_Timecard_Header] ([Pay_Sheet_Id], [Is_Deleted]) INCLUDE ([Batch_Id], [Contract_Id], [Project_Employee_Id], [Rate_Units], [Start_Of_Week], [Timecard_Header_Adjusted_From_Id], [Timecard_Header_Id], [Timecard_Type_Id], [Total_Gross], [Union_Local_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Prev_Timecard_Type_Id] ON [CapsPay].[Tc_Timecard_Header] ([Prev_Timecard_Type_Id]) INCLUDE ([Timecard_Header_Id], [Timecard_Type_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Project_Employee_Id] ON [CapsPay].[Tc_Timecard_Header] ([Project_Employee_Id]) INCLUDE ([Batch_Id], [Pay_Sheet_Id], [Timecard_Header_Adjusted_From_Id], [Timecard_Header_Id], [Voucher_Number])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Project_Location_Id_Is_Deleted] ON [CapsPay].[Tc_Timecard_Header] ([Project_Location_Id], [Is_Deleted]) INCLUDE ([Batch_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Temp_Id] ON [CapsPay].[Tc_Timecard_Header] ([Temp_Id]) INCLUDE ([Timecard_Header_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Timecard_Header_Adjusted_From_Id_Is_Deleted] ON [CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Adjusted_From_Id], [Is_Deleted]) INCLUDE ([Batch_Id], [Check_Memo], [Client_Prod_Job_Num_Id], [Contract_Id], [Created_By], [Estimated_Gross], [Guarantee_Days], [Guarantee_Hours], [Hire_Location_Id], [Hourly_Ot_Rate], [Hourly_Pay_Rate], [Is_Allow_Partial_Work_Week], [Is_Calc_Error], [Is_Cfwt_Exempt], [Is_Deductions_Calced], [Is_Flagged], [Is_Fringes_Calced], [Is_New_Commercial], [Is_No_Pension], [Is_Override_Consec_Days], [Is_Pay_Premium_Ot], [Is_Payout_Holiday], [Is_Payout_Ot_Only], [Is_Payout_St_Only], [Is_Payout_Vacation], [Is_Reduce_Fwt_To_Avoid_Recoup], [Is_Reduce_Swt_To_Avoid_Recoup], [Is_Sick_Time_Accrual], [Location_Id], [Min_Call_Hrs], [Occupation_Id], [Ot_Premium_Based_On], [Pay_Freq], [Pay_Rate], [Pay_Sheet_Id], [Prev_Timecard_Type_Id], [Prior_Period_Work_Days], [Project_Employee_Id], [Project_Location_Id], [Rate_Units], [Resident_Geocode], [Start_Of_Week], [Temp_Id], [Timecard_Header_Id], [Timecard_Type_Id], [Total_Expenses], [Total_Gross], [Total_Otherpay], [Union_Local_Id], [Update_Count], [Updated_By], [Updated_On], [Voucher_Number], [Work_Period_A], [Work_Period_Bw], [Work_Period_D], [Work_Period_M], [Work_Period_Q], [Work_Period_Sa], [Work_Period_Sm], [Work_Period_W])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Timecard_Type_Id] ON [CapsPay].[Tc_Timecard_Header] ([Timecard_Type_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Header] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Header_Location_Id_Su_Location] FOREIGN KEY ([Location_Id]) REFERENCES [CapsPay].[Su_Location] ([Location_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Header] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Header_Pay_Sheet_Id_Ps_Pay_Sheet] FOREIGN KEY ([Pay_Sheet_Id]) REFERENCES [CapsPay].[Ps_Pay_Sheet] ([Pay_Sheet_Id])
GO
