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
[Is_Deleted] [smallint] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Batch_Id] [bigint] NULL,
[Project_Employee_Id] [int] NULL,
[Eor_Employee_Id] [int] NULL,
[Timecard_Header_Adjusted_From_Id] [bigint] NULL,
[Is_Reduce_Fwt_To_Avoid_Recoup] [bit] NULL CONSTRAINT [DF__tc_timeca__Is_Re__07B0134A] DEFAULT ((1)),
[Is_Reduce_Swt_To_Avoid_Recoup] [bit] NULL CONSTRAINT [DF__tc_timeca__Is_Re__08A43783] DEFAULT ((1)),
[Resident_Geocode] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Work_Period_D] [int] NULL CONSTRAINT [DF__tc_timeca__Work___09985BBC] DEFAULT ((0)),
[Work_Period_W] [int] NULL CONSTRAINT [DF__tc_timeca__Work___0A8C7FF5] DEFAULT ((0)),
[Work_Period_Bw] [int] NULL CONSTRAINT [DF__tc_timeca__Work___0B80A42E] DEFAULT ((0)),
[Work_Period_Sm] [int] NULL CONSTRAINT [DF__tc_timeca__Work___0C74C867] DEFAULT ((0)),
[Work_Period_M] [int] NULL CONSTRAINT [DF__tc_timeca__Work___0D68ECA0] DEFAULT ((0)),
[Work_Period_Q] [int] NULL CONSTRAINT [DF__tc_timeca__Work___0E5D10D9] DEFAULT ((0)),
[Work_Period_Sa] [int] NULL CONSTRAINT [DF__tc_timeca__Work___0F513512] DEFAULT ((0)),
[Work_Period_A] [int] NULL CONSTRAINT [DF__tc_timeca__Work___1045594B] DEFAULT ((0)),
[Check_Memo] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Flagged] [bit] NULL,
[Is_Cfwt_Exempt] [bit] NULL CONSTRAINT [DF__tc_timeca__Is_Cf__11397D84] DEFAULT ((0)),
[Is_Sick_Time_Accrual] [bit] NULL CONSTRAINT [DF__tc_timeca__Is_Si__122DA1BD] DEFAULT ((1)),
[Union_Local_Id] [int] NULL,
[Timecard_Type_Id] [tinyint] NULL,
[Prev_Timecard_Type_Id] [tinyint] NULL,
[Is_Calc_Error] [bit] NULL,
[Timecard_Header_Overriden_From_Id] [bigint] NULL,
[Is_Sick_Time_Processed] [bit] NOT NULL CONSTRAINT [DF__Tc_Timeca__Is_Si__3A716898] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Is_Auto] [bit] NOT NULL CONSTRAINT [DF__Tc_Timeca__Is_Au__24A2230A] DEFAULT ((0)),
[Tc_Automation_Tracking_Id] Varchar(100) NULL,
[Tc_Doc_Page_Num] Varchar(20) NULL,
[Is_Rework_Required] TINYINT NOT NULL CONSTRAINT [DF_Tc_Timecard_Header_Is_Rework_Required] DEFAULT ((0)),
[Total_Weekly_Mps] INT NULL,
[Rounded_Gross] DECIMAL(2,2) NULL CONSTRAINT [DF_Tc_Timecard_Header_Rounded_Gross] DEFAULT ((0.00)),
[Last_Name] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[First_Name] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Ssn] [VARCHAR] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Coi_Expire_Email_Sent_On] [datetime] NULL,
[Source] Varchar(50) NULL,
[Paid_Gross] DECIMAL (20,2) NULL CONSTRAINT [DF_Tc_Timecard_Header_Paid_Gross] DEFAULT ((0.00)),
[Is_Batch_Defaults] BIT NULL CONSTRAINT [DF_Tc_Timecard_Header_Is_Batch_Defaults] DEFAULT ((0)),
[Status] [VARCHAR] (15) NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Header] ADD CONSTRAINT [PK_Tc_Timecard_Header] PRIMARY KEY CLUSTERED  ([Timecard_Header_Id]) ON [PRIMARY]
GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Tc_Timecard_Header]
ON [CapsPay].[Tc_Timecard_Header]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Tc_Timecard_Header (Timecard_Header_Id,
                                                                  Location_Id,
                                                                  Project_Location_Id,
                                                                  Client_Prod_Job_Num_Id,
                                                                  Created_By,
                                                                  Start_Of_Week,
                                                                  Contract_Id,
                                                                  Is_No_Pension,
                                                                  Occupation_Id,
                                                                  Pay_Rate,
                                                                  Rate_Units,
                                                                  Hourly_Pay_Rate,
                                                                  Is_Pay_Premium_Ot,
                                                                  Ot_Premium_Based_On,
                                                                  Hourly_Ot_Rate,
                                                                  Prior_Period_Work_Days,
                                                                  Is_Override_Consec_Days,
                                                                  Guarantee_Hours,
                                                                  Guarantee_Days,
                                                                  Min_Call_Hrs,
                                                                  Is_Payout_Holiday,
                                                                  Is_Payout_Vacation,
                                                                  Is_Payout_Ot_Only,
                                                                  Is_Payout_St_Only,
                                                                  Total_Gross,
                                                                  Total_Expenses,
                                                                  Total_Otherpay,
                                                                  Estimated_Gross,
                                                                  Pay_Freq,
                                                                  Voucher_Number,
                                                                  Is_New_Commercial,
                                                                  Hire_Location_Id,
                                                                  Is_Allow_Partial_Work_Week,
                                                                  Pay_Sheet_Id,
                                                                  Is_Deductions_Calced,
                                                                  Is_Fringes_Calced,
                                                                  Temp_Id,
                                                                  Is_Deleted,
                                                                  Update_Count,
                                                                  Updated_On,
                                                                  Updated_By,
                                                                  Batch_Id,
                                                                  Project_Employee_Id,
                                                                  Eor_Employee_Id,
                                                                  Timecard_Header_Adjusted_From_Id,
                                                                  Is_Reduce_Fwt_To_Avoid_Recoup,
                                                                  Is_Reduce_Swt_To_Avoid_Recoup,
                                                                  Resident_Geocode,
                                                                  Work_Period_D,
                                                                  Work_Period_W,
                                                                  Work_Period_Bw,
                                                                  Work_Period_Sm,
                                                                  Work_Period_M,
                                                                  Work_Period_Q,
                                                                  Work_Period_Sa,
                                                                  Work_Period_A,
                                                                  Check_Memo,
                                                                  Is_Flagged,
                                                                  Is_Cfwt_Exempt,
                                                                  Is_Sick_Time_Accrual,
                                                                  Union_Local_Id,
                                                                  Timecard_Type_Id,
                                                                  Prev_Timecard_Type_Id,
                                                                  Is_Calc_Error,
                                                                  Timecard_Header_Overriden_From_Id,
                                                                  Is_Sick_Time_Processed,
                                                                  Created_On,
                                                                  Is_Auto,
                                                                  Tc_Automation_Tracking_Id,
                                                                  Tc_Doc_Page_Num,
                                                                  Is_Rework_Required,
                                                                  Total_Weekly_Mps,
                                                                  Rounded_Gross,
                                                                  Last_Name,
                                                                  First_Name,
                                                                  Ssn,
                                                                  Coi_Expire_Email_Sent_On,
                                                                  Source,
                                                                  Paid_Gross,
                                                                  Is_Batch_Defaults,
                                                                  Status)
    SELECT      dd.Timecard_Header_Id,
                dd.Location_Id,
                dd.Project_Location_Id,
                dd.Client_Prod_Job_Num_Id,
                dd.Created_By,
                dd.Start_Of_Week,
                dd.Contract_Id,
                dd.Is_No_Pension,
                dd.Occupation_Id,
                dd.Pay_Rate,
                dd.Rate_Units,
                dd.Hourly_Pay_Rate,
                dd.Is_Pay_Premium_Ot,
                dd.Ot_Premium_Based_On,
                dd.Hourly_Ot_Rate,
                dd.Prior_Period_Work_Days,
                dd.Is_Override_Consec_Days,
                dd.Guarantee_Hours,
                dd.Guarantee_Days,
                dd.Min_Call_Hrs,
                dd.Is_Payout_Holiday,
                dd.Is_Payout_Vacation,
                dd.Is_Payout_Ot_Only,
                dd.Is_Payout_St_Only,
                dd.Total_Gross,
                dd.Total_Expenses,
                dd.Total_Otherpay,
                dd.Estimated_Gross,
                dd.Pay_Freq,
                dd.Voucher_Number,
                dd.Is_New_Commercial,
                dd.Hire_Location_Id,
                dd.Is_Allow_Partial_Work_Week,
                dd.Pay_Sheet_Id,
                dd.Is_Deductions_Calced,
                dd.Is_Fringes_Calced,
                dd.Temp_Id,
                dd.Is_Deleted,
                dd.Update_Count,
                dd.Updated_On,
                dd.Updated_By,
                dd.Batch_Id,
                dd.Project_Employee_Id,
                dd.Eor_Employee_Id,
                dd.Timecard_Header_Adjusted_From_Id,
                dd.Is_Reduce_Fwt_To_Avoid_Recoup,
                dd.Is_Reduce_Swt_To_Avoid_Recoup,
                dd.Resident_Geocode,
                dd.Work_Period_D,
                dd.Work_Period_W,
                dd.Work_Period_Bw,
                dd.Work_Period_Sm,
                dd.Work_Period_M,
                dd.Work_Period_Q,
                dd.Work_Period_Sa,
                dd.Work_Period_A,
                dd.Check_Memo,
                dd.Is_Flagged,
                dd.Is_Cfwt_Exempt,
                dd.Is_Sick_Time_Accrual,
                dd.Union_Local_Id,
                dd.Timecard_Type_Id,
                dd.Prev_Timecard_Type_Id,
                dd.Is_Calc_Error,
                dd.Timecard_Header_Overriden_From_Id,
                dd.Is_Sick_Time_Processed,
                dd.Created_On,
                dd.Is_Auto,
                dd.Tc_Automation_Tracking_Id,
                dd.Tc_Doc_Page_Num,
                dd.Is_Rework_Required,
                dd.Total_Weekly_Mps,
                dd.Rounded_Gross,
                dd.Last_Name,
                dd.First_Name,
                dd.Ssn,
                dd.Coi_Expire_Email_Sent_On,
                dd.Source,
                dd.Paid_Gross,
                dd.Is_Batch_Defaults,
                dd.Status
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Timecard_Header_Id = dd.Timecard_Header_Id
     WHERE      (   ISNULL(id.Location_Id, 0) != ISNULL(dd.Location_Id, 0)
               OR   ISNULL(id.Project_Location_Id, 0) != ISNULL(dd.Project_Location_Id, 0)
               OR   ISNULL(id.Client_Prod_Job_Num_Id, 0) != ISNULL(dd.Client_Prod_Job_Num_Id, 0)
               OR   ISNULL(id.Created_By, 0) != ISNULL(dd.Created_By, 0)
               OR   ISNULL(id.Start_Of_Week, '') != ISNULL(dd.Start_Of_Week, '')
               OR   ISNULL(id.Contract_Id, 0) != ISNULL(dd.Contract_Id, 0)
               OR   ISNULL(id.Is_No_Pension, 0) != ISNULL(dd.Is_No_Pension, 0)
               OR   ISNULL(id.Occupation_Id, 0) != ISNULL(dd.Occupation_Id, 0)
               OR   ISNULL(id.Pay_Rate, 0) != ISNULL(dd.Pay_Rate, 0)
               OR   ISNULL(id.Rate_Units, '') != ISNULL(dd.Rate_Units, '')
               OR   ISNULL(id.Hourly_Pay_Rate, 0) != ISNULL(dd.Hourly_Pay_Rate, 0)
               OR   ISNULL(id.Is_Pay_Premium_Ot, 0) != ISNULL(dd.Is_Pay_Premium_Ot, 0)
               OR   ISNULL(id.Ot_Premium_Based_On, 0) != ISNULL(dd.Ot_Premium_Based_On, 0)
               OR   ISNULL(id.Hourly_Ot_Rate, 0) != ISNULL(dd.Hourly_Ot_Rate, 0)
               OR   ISNULL(id.Prior_Period_Work_Days, 0) != ISNULL(dd.Prior_Period_Work_Days, 0)
               OR   ISNULL(id.Is_Override_Consec_Days, 0) != ISNULL(dd.Is_Override_Consec_Days, 0)
               OR   ISNULL(id.Guarantee_Hours, 0) != ISNULL(dd.Guarantee_Hours, 0)
               OR   ISNULL(id.Guarantee_Days, 0) != ISNULL(dd.Guarantee_Days, 0)
               OR   ISNULL(id.Min_Call_Hrs, 0) != ISNULL(dd.Min_Call_Hrs, 0)
               OR   ISNULL(id.Is_Payout_Holiday, 0) != ISNULL(dd.Is_Payout_Holiday, 0)
               OR   ISNULL(id.Is_Payout_Vacation, 0) != ISNULL(dd.Is_Payout_Vacation, 0)
               OR   ISNULL(id.Is_Payout_Ot_Only, 0) != ISNULL(dd.Is_Payout_Ot_Only, 0)
               OR   ISNULL(id.Is_Payout_St_Only, 0) != ISNULL(dd.Is_Payout_St_Only, 0)
               OR   ISNULL(id.Total_Gross, 0) != ISNULL(dd.Total_Gross, 0)
               OR   ISNULL(id.Total_Expenses, 0) != ISNULL(dd.Total_Expenses, 0)
               OR   ISNULL(id.Total_Otherpay, 0) != ISNULL(dd.Total_Otherpay, 0)
               OR   ISNULL(id.Estimated_Gross, 0) != ISNULL(dd.Estimated_Gross, 0)
               OR   ISNULL(id.Pay_Freq, '') != ISNULL(dd.Pay_Freq, '')
               OR   ISNULL(id.Voucher_Number, '') != ISNULL(dd.Voucher_Number, '')
               OR   ISNULL(id.Is_New_Commercial, 0) != ISNULL(dd.Is_New_Commercial, 0)
               OR   ISNULL(id.Hire_Location_Id, 0) != ISNULL(dd.Hire_Location_Id, 0)
               OR   ISNULL(id.Is_Allow_Partial_Work_Week, 0) != ISNULL(dd.Is_Allow_Partial_Work_Week, 0)
               OR   ISNULL(id.Pay_Sheet_Id, 0) != ISNULL(dd.Pay_Sheet_Id, 0)
               OR   ISNULL(id.Is_Deductions_Calced, 0) != ISNULL(dd.Is_Deductions_Calced, 0)
               OR   ISNULL(id.Is_Fringes_Calced, 0) != ISNULL(dd.Is_Fringes_Calced, 0)
               OR   ISNULL(id.Temp_Id, 0) != ISNULL(dd.Temp_Id, 0)
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
               OR   ISNULL(id.Batch_Id, 0) != ISNULL(dd.Batch_Id, 0)
               OR   ISNULL(id.Project_Employee_Id, 0) != ISNULL(dd.Project_Employee_Id, 0)
               OR   ISNULL(id.Eor_Employee_Id, 0) != ISNULL(dd.Eor_Employee_Id, 0)
               OR   ISNULL(id.Timecard_Header_Adjusted_From_Id, 0) != ISNULL(dd.Timecard_Header_Adjusted_From_Id, 0)
               OR   ISNULL(id.Is_Reduce_Fwt_To_Avoid_Recoup, 0) != ISNULL(dd.Is_Reduce_Fwt_To_Avoid_Recoup, 0)
               OR   ISNULL(id.Is_Reduce_Swt_To_Avoid_Recoup, 0) != ISNULL(dd.Is_Reduce_Swt_To_Avoid_Recoup, 0)
               OR   ISNULL(id.Resident_Geocode, '') != ISNULL(dd.Resident_Geocode, '')
               OR   ISNULL(id.Work_Period_D, 0) != ISNULL(dd.Work_Period_D, 0)
               OR   ISNULL(id.Work_Period_W, 0) != ISNULL(dd.Work_Period_W, 0)
               OR   ISNULL(id.Work_Period_Bw, 0) != ISNULL(dd.Work_Period_Bw, 0)
               OR   ISNULL(id.Work_Period_Sm, 0) != ISNULL(dd.Work_Period_Sm, 0)
               OR   ISNULL(id.Work_Period_M, 0) != ISNULL(dd.Work_Period_M, 0)
               OR   ISNULL(id.Work_Period_Q, 0) != ISNULL(dd.Work_Period_Q, 0)
               OR   ISNULL(id.Work_Period_Sa, 0) != ISNULL(dd.Work_Period_Sa, 0)
               OR   ISNULL(id.Work_Period_A, 0) != ISNULL(dd.Work_Period_A, 0)
               OR   ISNULL(id.Check_Memo, '') != ISNULL(dd.Check_Memo, '')
               OR   ISNULL(id.Is_Flagged, 0) != ISNULL(dd.Is_Flagged, 0)
               OR   ISNULL(id.Is_Cfwt_Exempt, 0) != ISNULL(dd.Is_Cfwt_Exempt, 0)
               OR   ISNULL(id.Is_Sick_Time_Accrual, 0) != ISNULL(dd.Is_Sick_Time_Accrual, 0)
               OR   ISNULL(id.Union_Local_Id, 0) != ISNULL(dd.Union_Local_Id, 0)
               OR   ISNULL(id.Timecard_Type_Id, 0) != ISNULL(dd.Timecard_Type_Id, 0)
               OR   ISNULL(id.Prev_Timecard_Type_Id, 0) != ISNULL(dd.Prev_Timecard_Type_Id, 0)
               OR   ISNULL(id.Is_Calc_Error, 0) != ISNULL(dd.Is_Calc_Error, 0)
               OR   ISNULL(id.Timecard_Header_Overriden_From_Id, 0) != ISNULL(dd.Timecard_Header_Overriden_From_Id, 0)
               OR   ISNULL(id.Is_Sick_Time_Processed, 0) != ISNULL(dd.Is_Sick_Time_Processed, 0)
               OR   ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
               OR   ISNULL(id.Is_Auto, 0) != ISNULL(dd.Is_Auto, 0)
               OR   ISNULL(id.Tc_Automation_Tracking_Id, '') != ISNULL(dd.Tc_Automation_Tracking_Id, '')
               OR   ISNULL(id.Tc_Doc_Page_Num, '') != ISNULL(dd.Tc_Doc_Page_Num, '')
               OR   ISNULL(id.Is_Rework_Required, 0) != ISNULL(dd.Is_Rework_Required, 0)
               OR   ISNULL(id.Total_Weekly_Mps, 0) != ISNULL(dd.Total_Weekly_Mps, 0)
               OR   ISNULL(id.Rounded_Gross, 0) != ISNULL(dd.Rounded_Gross, 0)
               OR   ISNULL(id.Last_Name, '') != ISNULL(dd.Last_Name, '')
               OR   ISNULL(id.First_Name, '') != ISNULL(dd.First_Name, '')
               OR   ISNULL(id.Ssn, '') != ISNULL(dd.Ssn, '')
               OR   ISNULL(id.Coi_Expire_Email_Sent_On, '') != ISNULL(dd.Coi_Expire_Email_Sent_On, '')
               OR   ISNULL(id.Source, '') != ISNULL(dd.Source, '')
               OR   ISNULL(id.Paid_Gross, 0) != ISNULL(dd.Paid_Gross, 0)
               OR   ISNULL(id.Is_Batch_Defaults, 0) != ISNULL(dd.Is_Batch_Defaults, 0)
               OR   ISNULL(id.Status, '') != ISNULL(dd.Status, ''));
END;

GO

CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Batch_Id_Is_Deleted] ON [CapsPay].[Tc_Timecard_Header] ([Batch_Id], [Is_Deleted]) INCLUDE ([Check_Memo], [Client_Prod_Job_Num_Id], [Contract_Id], [Eor_Employee_Id], [Work_Period_Sa], [Work_Period_Sm], [Work_Period_W], [Voucher_Number], [Work_Period_A], [Work_Period_Bw], [Work_Period_D], [Work_Period_M], [Work_Period_Q], [Total_Expenses], [Total_Gross], [Total_Otherpay], [Union_Local_Id], [Update_Count], [Updated_By], [Project_Location_Id], [Rate_Units], [Start_Of_Week], [Timecard_Header_Adjusted_From_Id], [Timecard_Header_Id], [Timecard_Type_Id], [Location_Id], [Occupation_Id], [Pay_Rate], [Pay_Sheet_Id], [Prev_Timecard_Type_Id], [Project_Employee_Id], [Estimated_Gross], [Hire_Location_Id], [Hourly_Ot_Rate], [Hourly_Pay_Rate], [Is_Calc_Error], [Is_Flagged], [Is_No_Pension], [Pay_Freq],Created_By, Is_Pay_Premium_Ot, Ot_Premium_Based_On, Prior_Period_Work_Days, Is_Override_Consec_Days, Guarantee_Hours, Guarantee_Days, Min_Call_Hrs, Is_Payout_Holiday, Is_Payout_Vacation, Is_Payout_Ot_Only, Is_Payout_St_Only, Is_New_Commercial, Is_Allow_Partial_Work_Week, Is_Deductions_Calced, Updated_On, Is_Cfwt_Exempt, Is_Sick_Time_Accrual, Created_On, Is_Auto,Tc_Automation_Tracking_Id) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Eor_Employee_Id] ON [CapsPay].[Tc_Timecard_Header] ([Eor_Employee_Id]) INCLUDE ([Timecard_Header_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [Ix_tc_timecard_header_is_deleted] ON [CapsPay].[Tc_Timecard_Header] ([Is_Deleted]) INCLUDE ([Batch_Id], [Client_Prod_Job_Num_Id], [Eor_Employee_Id], [Work_Period_Sa], [Work_Period_Sm], [Work_Period_W], [Contract_Id], [Union_Local_Id], [Voucher_Number], [Work_Period_A], [Work_Period_Bw], [Work_Period_D], [Work_Period_M], [Work_Period_Q], [Project_Employee_Id], [Project_Location_Id], [Resident_Geocode], [Start_Of_Week], [Timecard_Header_Adjusted_From_Id], [Timecard_Type_Id], [Hire_Location_Id], [Is_Cfwt_Exempt], [Is_No_Pension], [Location_Id], [Occupation_Id], [Pay_Sheet_Id],[Timecard_Header_Overriden_From_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Is_Deleted_Batch_Id_Eor_Employee_Id] ON [CapsPay].[Tc_Timecard_Header] ([Is_Deleted], [Batch_Id], [Eor_Employee_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Is_Deleted_Batch_Id_Is_Calc_Error] ON [CapsPay].[Tc_Timecard_Header] ([Is_Deleted], [Batch_Id], [Is_Calc_Error]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Is_Deleted_Batch_Id_Timecard_Type_Id_Is_Auto] ON [CapsPay].[Tc_Timecard_Header] ([Is_Deleted], [Batch_Id], [Timecard_Type_Id], [Is_Auto]) INCLUDE ([Contract_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [Ix_tc_timecard_header_is_deleted_eor_employee_id] ON [CapsPay].[Tc_Timecard_Header] ([Is_Deleted], [Eor_Employee_Id]) INCLUDE ([Batch_Id], [Check_Memo], [Client_Prod_Job_Num_Id], [Contract_Id], [Work_Period_Q], [Work_Period_Sa], [Work_Period_Sm], [Work_Period_W], [Updated_On], [Voucher_Number], [Work_Period_A], [Work_Period_Bw], [Work_Period_D], [Work_Period_M], [Total_Expenses], [Total_Gross], [Total_Otherpay], [Union_Local_Id], [Update_Count], [Updated_By], [Resident_Geocode], [Start_Of_Week], [Temp_Id], [Timecard_Header_Adjusted_From_Id], [Timecard_Header_Id], [Timecard_Type_Id], [Pay_Sheet_Id], [Prev_Timecard_Type_Id], [Prior_Period_Work_Days], [Project_Employee_Id], [Project_Location_Id], [Rate_Units], [Location_Id], [Min_Call_Hrs], [Occupation_Id], [Ot_Premium_Based_On], [Pay_Freq], [Pay_Rate], [Is_Payout_Ot_Only], [Is_Payout_St_Only], [Is_Payout_Vacation], [Is_Reduce_Fwt_To_Avoid_Recoup], [Is_Reduce_Swt_To_Avoid_Recoup], [Is_Sick_Time_Accrual], [Is_Fringes_Calced], [Is_New_Commercial], [Is_No_Pension], [Is_Override_Consec_Days], [Is_Pay_Premium_Ot], [Is_Payout_Holiday], [Hourly_Pay_Rate], [Is_Allow_Partial_Work_Week], [Is_Calc_Error], [Is_Cfwt_Exempt], [Is_Deductions_Calced], [Is_Flagged], [Created_By], [Estimated_Gross], [Guarantee_Days], [Guarantee_Hours], [Hire_Location_Id], [Hourly_Ot_Rate]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Is_Deleted_Eor_Employee_Id_Pay_Sheet_Id] ON [CapsPay].[Tc_Timecard_Header] ([Is_Deleted], [Eor_Employee_Id], [Pay_Sheet_Id], [Start_Of_Week], [Batch_Id], [Project_Employee_Id], [Timecard_Header_Adjusted_From_Id], [Work_Period_D], [Work_Period_W], [Work_Period_Bw], [Work_Period_Sm], [Work_Period_M], [Work_Period_Q], [Work_Period_Sa], [Work_Period_A]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Is_Deleted_Is_Calc_Error] ON [CapsPay].[Tc_Timecard_Header] ([Is_Deleted], [Is_Calc_Error]) INCLUDE ([Batch_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Is_Deleted_Prev_Timecard_Type_Id] ON [CapsPay].[Tc_Timecard_Header] ([Is_Deleted], [Prev_Timecard_Type_Id]) INCLUDE ([Batch_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Project_Employee_Id_Is_Deleted] ON [CapsPay].[Tc_Timecard_Header] ([Is_Deleted], [Project_Employee_Id]) INCLUDE ([Batch_Id], [Client_Prod_Job_Num_Id], [Contract_Id], [Eor_Employee_Id], [Work_Period_Sa], [Work_Period_Sm], [Work_Period_W], [Voucher_Number], [Work_Period_A], [Work_Period_Bw], [Work_Period_D], [Work_Period_M], [Work_Period_Q], [Location_Id], [Occupation_Id], [Pay_Rate], [Pay_Sheet_Id], [Start_Of_Week], [Union_Local_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Is_Deleted_Timecard_Type_Id] ON [CapsPay].[Tc_Timecard_Header] ([Is_Deleted], [Timecard_Type_Id]) INCLUDE ([Batch_Id], [Client_Prod_Job_Num_Id], [Contract_Id], [Eor_Employee_Id], [Voucher_Number], [Location_Id], [Occupation_Id], [Pay_Sheet_Id], [Project_Employee_Id], [Timecard_Header_Id], [Union_Local_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Is_Deleted_Timecard_Type_Id_Prev_Timecard_Type_Id] ON [CapsPay].[Tc_Timecard_Header] ([Is_Deleted], [Timecard_Type_Id], [Prev_Timecard_Type_Id]) INCLUDE ([Batch_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Is_Sick_Time_Processed] ON [CapsPay].[Tc_Timecard_Header] ([Is_Sick_Time_Processed]) INCLUDE ([Pay_Sheet_Id], [Timecard_Header_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Occupation_Id_Is_Deleted] ON [CapsPay].[Tc_Timecard_Header] ([Occupation_Id], [Is_Deleted]) INCLUDE ([Batch_Id], [Check_Memo], [Client_Prod_Job_Num_Id], [Hourly_Pay_Rate], [Work_Period_D], [Work_Period_M], [Work_Period_Q], [Work_Period_Sa], [Work_Period_Sm], [Work_Period_W], [Timecard_Type_Id], [Update_Count], [Updated_By], [Updated_On], [Work_Period_A], [Work_Period_Bw], [Project_Employee_Id], [Rate_Units], [Resident_Geocode], [Start_Of_Week], [Timecard_Header_Adjusted_From_Id], [Timecard_Header_Id], [Is_Cfwt_Exempt], [Is_Flagged], [Is_Sick_Time_Accrual], [Location_Id], [Pay_Rate], [Prev_Timecard_Type_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Pay_Sheet_Id_Is_Deleted] ON [CapsPay].[Tc_Timecard_Header] ([Pay_Sheet_Id], [Is_Deleted]) INCLUDE ([Batch_Id], [Contract_Id], [Eor_Employee_Id], [Is_Cfwt_Exempt], [Work_Period_W], [Work_Period_Bw], [Work_Period_D], [Work_Period_M], [Work_Period_Q], [Work_Period_Sa], [Work_Period_Sm], [Total_Gross], [Union_Local_Id], [Update_Count], [Updated_By], [Updated_On], [Work_Period_A], [Rate_Units], [Resident_Geocode], [Start_Of_Week], [Timecard_Header_Adjusted_From_Id], [Timecard_Header_Id], [Timecard_Type_Id], [Is_Reduce_Fwt_To_Avoid_Recoup], [Is_Reduce_Swt_To_Avoid_Recoup], [Location_Id], [Occupation_Id], [Project_Employee_Id], [Project_Location_Id], [Pay_Rate], [Client_Prod_Job_Num_Id], [Hourly_Pay_Rate]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Prev_Timecard_Type_Id] ON [CapsPay].[Tc_Timecard_Header] ([Prev_Timecard_Type_Id]) INCLUDE ([Timecard_Header_Id], [Timecard_Type_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Project_Employee_Id] ON [CapsPay].[Tc_Timecard_Header] ([Project_Employee_Id]) INCLUDE ([Batch_Id], [Pay_Sheet_Id], [Timecard_Header_Adjusted_From_Id], [Timecard_Header_Id], [Voucher_Number]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Project_Location_Id_Is_Deleted] ON [CapsPay].[Tc_Timecard_Header] ([Project_Location_Id], [Is_Deleted]) INCLUDE ([Batch_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Temp_Id] ON [CapsPay].[Tc_Timecard_Header] ([Temp_Id]) INCLUDE ([Timecard_Header_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [Ix_tc_timecard_header_timecard_header_adjusted_from_id_is_deleted] ON [CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Adjusted_From_Id], [Is_Deleted]) INCLUDE ([Batch_Id], [Check_Memo], [Work_Period_M], [Work_Period_Q], [Work_Period_Sa], [Work_Period_Sm], [Work_Period_W], [Updated_By], [Updated_On], [Voucher_Number], [Work_Period_A], [Work_Period_Bw], [Work_Period_D], [Timecard_Type_Id], [Total_Expenses], [Total_Gross], [Total_Otherpay], [Union_Local_Id], [Update_Count], [Project_Location_Id], [Rate_Units], [Resident_Geocode], [Start_Of_Week], [Temp_Id], [Timecard_Header_Id], [Pay_Freq], [Pay_Rate], [Pay_Sheet_Id], [Prev_Timecard_Type_Id], [Prior_Period_Work_Days], [Project_Employee_Id], [Is_Reduce_Swt_To_Avoid_Recoup], [Is_Sick_Time_Accrual], [Location_Id], [Min_Call_Hrs], [Occupation_Id], [Ot_Premium_Based_On], [Is_Pay_Premium_Ot], [Is_Payout_Holiday], [Is_Payout_Ot_Only], [Is_Payout_St_Only], [Is_Payout_Vacation], [Is_Reduce_Fwt_To_Avoid_Recoup], [Is_Deductions_Calced], [Is_Flagged], [Is_Fringes_Calced], [Is_New_Commercial], [Is_No_Pension], [Is_Override_Consec_Days], [Hire_Location_Id], [Hourly_Ot_Rate], [Hourly_Pay_Rate], [Is_Allow_Partial_Work_Week], [Is_Calc_Error], [Is_Cfwt_Exempt], [Client_Prod_Job_Num_Id], [Contract_Id], [Created_By], [Estimated_Gross], [Guarantee_Days], [Guarantee_Hours]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Timecard_Type_Id] ON [CapsPay].[Tc_Timecard_Header] ([Timecard_Type_Id]) INCLUDE ([Batch_Id], [Check_Memo], [Client_Prod_Job_Num_Id], [Contract_Id], [Work_Period_M], [Work_Period_Q], [Work_Period_Sa], [Work_Period_Sm], [Work_Period_W], [Updated_By], [Updated_On], [Voucher_Number], [Work_Period_A], [Work_Period_Bw], [Work_Period_D], [Timecard_Header_Id], [Total_Expenses], [Total_Gross], [Total_Otherpay], [Union_Local_Id], [Update_Count], [Project_Location_Id], [Rate_Units], [Resident_Geocode], [Start_Of_Week], [Temp_Id], [Timecard_Header_Adjusted_From_Id], [Pay_Freq], [Pay_Rate], [Pay_Sheet_Id], [Prev_Timecard_Type_Id], [Prior_Period_Work_Days], [Project_Employee_Id], [Is_Reduce_Swt_To_Avoid_Recoup], [Is_Sick_Time_Accrual], [Location_Id], [Min_Call_Hrs], [Occupation_Id], [Ot_Premium_Based_On], [Is_Pay_Premium_Ot], [Is_Payout_Holiday], [Is_Payout_Ot_Only], [Is_Payout_St_Only], [Is_Payout_Vacation], [Is_Reduce_Fwt_To_Avoid_Recoup], [Is_Deleted], [Is_Flagged], [Is_Fringes_Calced], [Is_New_Commercial], [Is_No_Pension], [Is_Override_Consec_Days], [Hourly_Ot_Rate], [Hourly_Pay_Rate], [Is_Allow_Partial_Work_Week], [Is_Calc_Error], [Is_Cfwt_Exempt], [Is_Deductions_Calced], [Created_By], [Eor_Employee_Id], [Estimated_Gross], [Guarantee_Days], [Guarantee_Hours], [Hire_Location_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Updated_By] ON [CapsPay].[Tc_Timecard_Header] ([Updated_By]) INCLUDE ([Batch_Id], [Check_Memo], [Client_Prod_Job_Num_Id], [Contract_Id], [Created_By], [Work_Period_Q], [Work_Period_Sa], [Work_Period_Sm], [Work_Period_W], [Updated_On], [Voucher_Number], [Work_Period_A], [Work_Period_Bw], [Work_Period_D], [Work_Period_M], [Timecard_Type_Id], [Total_Expenses], [Total_Gross], [Total_Otherpay], [Union_Local_Id], [Update_Count], [Rate_Units], [Resident_Geocode], [Start_Of_Week], [Temp_Id], [Timecard_Header_Adjusted_From_Id], [Timecard_Header_Id], [Pay_Rate], [Pay_Sheet_Id], [Prev_Timecard_Type_Id], [Prior_Period_Work_Days], [Project_Employee_Id], [Project_Location_Id], [Is_Sick_Time_Accrual], [Location_Id], [Min_Call_Hrs], [Occupation_Id], [Ot_Premium_Based_On], [Pay_Freq], [Is_Payout_Holiday], [Is_Payout_Ot_Only], [Is_Payout_St_Only], [Is_Payout_Vacation], [Is_Reduce_Fwt_To_Avoid_Recoup], [Is_Reduce_Swt_To_Avoid_Recoup], [Is_Flagged], [Is_Fringes_Calced], [Is_New_Commercial], [Is_No_Pension], [Is_Override_Consec_Days], [Is_Pay_Premium_Ot], [Hourly_Pay_Rate], [Is_Allow_Partial_Work_Week], [Is_Calc_Error], [Is_Cfwt_Exempt], [Is_Deductions_Calced], [Is_Deleted], [Eor_Employee_Id], [Estimated_Gross], [Guarantee_Days], [Guarantee_Hours], [Hire_Location_Id], [Hourly_Ot_Rate]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Header_Is_Deleted_Tc_Automation_Tracking_Id ON [CapsPay].[Tc_Timecard_Header] ([Is_Deleted],[Tc_Automation_Tracking_Id]) INCLUDE ([Location_Id],[Project_Location_Id],[Client_Prod_Job_Num_Id],[Created_By],[Start_Of_Week],[Contract_Id],[Occupation_Id],[Pay_Rate],[Rate_Units],[Hourly_Pay_Rate],[Is_Pay_Premium_Ot],[Ot_Premium_Based_On],[Hourly_Ot_Rate],[Prior_Period_Work_Days],[Is_Override_Consec_Days],[Guarantee_Hours],[Guarantee_Days],[Min_Call_Hrs],[Is_Payout_Holiday],[Is_Payout_Vacation],[Is_Payout_Ot_Only],[Is_Payout_St_Only],[Total_Gross],[Total_Expenses],[Total_Otherpay],[Estimated_Gross],[Pay_Freq],[Voucher_Number],[Is_New_Commercial],[Hire_Location_Id],[Is_Allow_Partial_Work_Week],[Is_Deductions_Calced],[Update_Count],[Updated_On],[Updated_By],[Batch_Id],[Project_Employee_Id],[Eor_Employee_Id],[Timecard_Header_Adjusted_From_Id],[Is_Flagged],[Is_Cfwt_Exempt],[Is_Sick_Time_Accrual],[Timecard_Type_Id],[Prev_Timecard_Type_Id],[Is_Calc_Error],[Created_On],[Is_Auto],[Rounded_Gross]) WITH(ONLINE=ON,DROP_EXISTING=ON) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Is_Deleted_Batch_Id_Tc_Automation_Tracking_Id] ON [CapsPay].[Tc_Timecard_Header] ([Is_Deleted], [Batch_Id], [Tc_Automation_Tracking_Id]) INCLUDE ([Location_Id], [Project_Location_Id], [Occupation_Id]) ON [PRIMARY] 
GO
CREATE NONCLUSTERED INDEX ix_Tc_Timecard_Header_Temp_Id_Is_Deleted ON CapsPay.Tc_Timecard_Header ( Temp_Id ASC  , Is_Deleted ASC ) INCLUDE ( Timecard_Header_Id)  ON [PRIMARY] 
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Is_Deleted_Tc_Automation_Tracking_Id_Location_Id] ON [CapsPay].[Tc_Timecard_Header] ([Is_Deleted],[Tc_Automation_Tracking_Id]) INCLUDE ([Location_Id],[Project_Location_Id],[Client_Prod_Job_Num_Id],[Created_By],[Start_Of_Week],[Contract_Id],[Occupation_Id],[Pay_Rate],[Rate_Units],[Hourly_Pay_Rate],[Is_Pay_Premium_Ot],[Ot_Premium_Based_On],[Hourly_Ot_Rate],[Prior_Period_Work_Days],[Is_Override_Consec_Days],[Guarantee_Hours],[Guarantee_Days],[Min_Call_Hrs],[Is_Payout_Holiday],[Is_Payout_Vacation],[Is_Payout_Ot_Only],[Is_Payout_St_Only],[Total_Gross],[Total_Expenses],[Total_Otherpay],[Estimated_Gross],[Pay_Freq],[Voucher_Number],[Is_New_Commercial],[Hire_Location_Id],[Is_Allow_Partial_Work_Week],[Is_Deductions_Calced],[Update_Count],[Updated_On],[Updated_By],[Batch_Id],[Project_Employee_Id],[Eor_Employee_Id],[Timecard_Header_Adjusted_From_Id],[Is_Flagged],[Is_Cfwt_Exempt],[Is_Sick_Time_Accrual],[Timecard_Type_Id],[Prev_Timecard_Type_Id],[Is_Calc_Error],[Created_On],[Is_Auto],[Rounded_Gross],[SSN],[First_Name],[Last_Name]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Batch_Id_Coi_Expire_Email_Sent_On] ON [CapsPay].[Tc_Timecard_Header] ([Batch_Id],[Coi_Expire_Email_Sent_On]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Is_Deleted_Timecard_Header_Overriden_From_Id] ON [CapsPay].[Tc_Timecard_Header] ([Is_Deleted], [Timecard_Header_Overriden_From_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Batch_Id] ON [CapsPay].[Tc_Timecard_Header] ([Batch_Id]) INCLUDE ([Pay_Sheet_Id], [Temp_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Location_Id_Is_Deleted] ON [CapsPay].[Tc_Timecard_Header] ([Location_Id], [Is_Deleted]) INCLUDE ([Pay_Sheet_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Is_Deleted_Created_On] ON [CapsPay].[Tc_Timecard_Header] ([Is_Deleted],[Created_On]) INCLUDE ([Created_By], [Batch_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Contract_Id_Is_Deleted] ON [CapsPay].[Tc_Timecard_Header] ([Is_Deleted], [Contract_Id]) INCLUDE ([Pay_Sheet_Id], [Occupation_Id], [Batch_Id], [Union_Local_Id]) WITH(SORT_IN_TEMPDB=ON,ONLINE=ON) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Is_Deleted_Timecard_Type_Id_Is_Sick_Time_Processed] ON [CapsPay].[Tc_Timecard_Header] ([Is_Deleted], [Timecard_Type_Id], [Is_Sick_Time_Processed]) INCLUDE ([Timecard_Header_Adjusted_From_Id], [Project_Employee_Id], [Timecard_Header_Id], [Rate_Units], [Batch_Id], [Occupation_Id], [Pay_Sheet_Id], [Project_Location_Id], [Location_Id]) WITH(SORT_IN_TEMPDB=ON,ONLINE=ON) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Is_Deleted_Is_Sick_Time_Processed_Timecard_Type_Id] ON [CapsPay].[Tc_Timecard_Header] ([Is_Sick_Time_Processed], [Timecard_Type_Id], [Is_Deleted]) INCLUDE ([Location_Id], [Project_Location_Id], [Pay_Sheet_Id], [Occupation_Id], [Batch_Id], [Timecard_Header_Adjusted_From_Id]) WITH(SORT_IN_TEMPDB=ON,ONLINE=ON) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Is_Deleted_Union_Local_Id] ON [CapsPay].[Tc_Timecard_Header] ([Union_Local_Id], [Is_Deleted]) INCLUDE ([Pay_Sheet_Id], [Batch_Id]) WITH(SORT_IN_TEMPDB=ON,ONLINE=ON) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Header_Is_Deleted_Is_Sick_Time_Processed] ON [CapsPay].[Tc_Timecard_Header] ([Is_Deleted], [Is_Sick_Time_Processed]) INCLUDE ([Timecard_Header_Adjusted_From_Id], [Timecard_Header_Id], [Project_Employee_Id], [Timecard_Type_Id], [Batch_Id], [Occupation_Id], [Pay_Sheet_Id], [Project_Location_Id], [Location_Id]) WITH(SORT_IN_TEMPDB=ON,ONLINE=ON) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Header] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Header_Batch_Id_Pa_Batch] FOREIGN KEY ([Batch_Id]) REFERENCES [CapsPay].[Pa_Batch] ([Batch_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Header] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Header_Contract_Id_Hg_Contract] FOREIGN KEY ([Contract_Id]) REFERENCES [CapsPay].[Hg_Contract] ([Contract_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Header] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Header_Eor_Employee_Id_Eo_Eor_Employee] FOREIGN KEY ([Eor_Employee_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee] ([Eor_Employee_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Header] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Header_Hire_Location_Id_Su_Hire_Location] FOREIGN KEY ([Hire_Location_Id]) REFERENCES [CapsPay].[Su_Hire_Location] ([Hire_Location_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Header] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Header_Location_Id_Su_Location] FOREIGN KEY ([Location_Id]) REFERENCES [CapsPay].[Su_Location] ([Location_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Header] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Header_Occupation_Id_Em_Occupation] FOREIGN KEY ([Occupation_Id]) REFERENCES [CapsPay].[Em_Occupation] ([Occupation_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Header] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Header_Pay_Sheet_Id_Ps_Pay_Sheet] FOREIGN KEY ([Pay_Sheet_Id]) REFERENCES [CapsPay].[Ps_Pay_Sheet] ([Pay_Sheet_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Header] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Header_Prev_Timecard_Type_Id_Tc_Timecard_Type] FOREIGN KEY ([Prev_Timecard_Type_Id]) REFERENCES [CapsPay].[Tc_Timecard_Type] ([Timecard_Type_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Header] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Header_Project_Employee_Id_Em_Project_Employee] FOREIGN KEY ([Project_Employee_Id]) REFERENCES [CapsPay].[Em_Project_Employee] ([Project_Employee_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Header] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Header_Project_Location_Id_Cl_Project_Location] FOREIGN KEY ([Project_Location_Id]) REFERENCES [CapsPay].[Cl_Project_Location] ([Project_Location_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Header] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Header_Timecard_Header_Adjusted_From_Id_Tc_Timecard_Header] FOREIGN KEY ([Timecard_Header_Adjusted_From_Id]) REFERENCES [CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Header] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Header_Timecard_Type_Id_Tc_Timecard_Type] FOREIGN KEY ([Timecard_Type_Id]) REFERENCES [CapsPay].[Tc_Timecard_Type] ([Timecard_Type_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Header] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Header_Union_Local_Id_Ax_Union_Local] FOREIGN KEY ([Union_Local_Id]) REFERENCES [CapsPay].[Ax_Union_Local] ([Union_Local_Id])
GO
