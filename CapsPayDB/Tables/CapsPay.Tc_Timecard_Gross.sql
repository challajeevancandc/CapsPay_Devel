CREATE TABLE [CapsPay].[Tc_Timecard_Gross]
(
[Timecard_Gross_Id] [bigint] NOT NULL IDENTITY(28805475, 1) NOT FOR REPLICATION,
[Timecard_Header_Id] [bigint] NULL,
[Timecard_Day_Id] [bigint] NULL,
[Tk1_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk2_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk3_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk4_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk5_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk6_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk7_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk8_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk9_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk10_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Pay_Type_Code] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Pay_Type] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[G_Mp1units] [int] NULL,
[G_Mp2units] [int] NULL,
[G_Is_Force] [bit] NULL,
[G_Calc_Pay_Rate] [decimal] (16, 6) NULL,
[G_Mult] [decimal] (16, 6) NULL,
[G_Hours] [decimal] (9, 2) NULL,
[G_Gross] [decimal] (20, 6) NULL,
[Is_Actual_Work] [bit] NULL,
[Is_Pensionable] [bit] NULL,
[Is_Compable] [bit] NULL,
[Is_Billable] [bit] NULL,
[Is_Holidayable] [bit] NULL,
[Is_Vacationable] [bit] NULL,
[Is_Taxable] [bit] NULL,
[G_Pension_Hours] [decimal] (9, 2) NULL,
[Is_From_Calc] [bit] NULL,
[Schedule_Occupation_Id] [int] SPARSE NULL,
[Tc_Fringe_Payout_Id] [bigint] SPARSE NULL,
[Tc_Timecard_Day_Hnw_Payout_Id] [bigint] SPARSE NULL,
[Is_Deleted] [smallint] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NOT NULL CONSTRAINT [DF_Tc_Timecard_Gross_Updated_On] DEFAULT (((1990)-(1))-(1)),
[Updated_By] [int] NULL,
[Temp_Id] [bigint] NULL,
[Hourly_Scale_Rate] [decimal] (20, 6) NOT NULL CONSTRAINT [DF_Tc_Timecard_Gross_Hourly_Scale_Rate]  DEFAULT ((0)),
[Benefit_Hourly_Scale_Rate] [decimal] (20, 6) NOT NULL CONSTRAINT [DF_Tc_Timecard_Gross_Benef_Benefit_Hourly_Scale_Rate] DEFAULT ((0)),
[Pay_Type_Id] [int] NULL,
[Scale] [decimal] (16, 4) NULL,
[Job_Gl] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Proj_Gl] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Work_Div] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Work_Dept] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Hide_Rate] [bit] NOT NULL CONSTRAINT [DF_Tc_Timecard_Gross_Is_Hide_Rate] DEFAULT ((0)),
[Is_Override_Sick_Time_Hours] [bit] NOT NULL CONSTRAINT [DF_Tc_Timecard_Gross_Is_Override_Sick_Time_Hours] DEFAULT ((0)),
[Sick_Time_Hours] [decimal] (8, 2) NOT NULL CONSTRAINT [DF_Tc_Timecard_Gross_Sick_Time_Hours] DEFAULT ((0)),
[Is_Override_Pay_Amount] [bit] NULL,
[Work_State] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Actual_Work_Hours] [decimal] (9, 2) NOT NULL CONSTRAINT [DF_Tc_Timecard_Gross_Actual_Work_Hours] DEFAULT ((0)),
[Sort_Order] [int] NOT NULL CONSTRAINT [DF_Tc_Timecard_Gross_Sort_Order] DEFAULT ((0)),
[Is_Multiple] [bit] NOT NULL CONSTRAINT [DF_Tc_Timecard_Gross_Is_Multiple] DEFAULT ((0)),
[Is_Usage] [bit] NOT NULL CONSTRAINT [DF_Tc_Timecard_Gross_Is_Usage] DEFAULT ((0)),
[Exp_Mask] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Exp_Mask_Corp] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Commissionable] [bit] NULL,
[Is_Expense] [bit] NULL,
[Is_Feesable] [bit] NULL,
[Is_Misc] [bit] NULL,
[Is_Other_Pay] [bit] NULL,
[Is_Supplemental_Pay] [bit] NULL,
[Rev_Mask] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Rev_Mask_Corp] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Client_Prod_Job_Num_Id] [int] NULL,
[Voucher_Number] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Work_Zone] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Work_Status] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Work_Day_Num] [int] NULL,
[Is_On_Prod] [bit] NULL,
[Work_Start_Date] [date] NULL,
[Work_End_Date] [date] NULL,
[Pay_Rate] [decimal] (20, 6) NULL,
[Hourly_Pay_Rate] [decimal] (20, 6) NULL,
[Hourly_Ot_Rate] [decimal] (20, 6) NULL,
[Geocode] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Project_Employee_Id] [int] NULL,
[Contract_Id] [int] NULL,
[Union_Local_Id] [int] NULL,
[Union_Id] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Project_Location_Id] [int] NULL,
[Expense_Location] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Occupation_Id] [int] NULL,
[Location_Id] [smallint] NULL,
[Is_Split] [bit] NULL CONSTRAINT [DF_Tc_Timecard_Gross_Is_Split] DEFAULT ((0)),
[Is_Pay_Type_Sick_Time_Accrual] [bit] NOT NULL CONSTRAINT [DF_Tc_Timecard_Gross_Is_Pay_Type_Sick_Time_Accrual] DEFAULT ((0)),
[is_worked_hours] [bit] NOT NULL CONSTRAINT [DF_Tc_Timecard_Gross_is_worked_hours] DEFAULT ((0)),
[G_Pension_Gross] [decimal] (9, 2) NULL,
[G_Pension_Units] [decimal] (9, 2) NULL,
[Is_Cfwt_Exempt] [bit] NULL CONSTRAINT [DF_Tc_Timecard_Gross_Is_Cfwt_Exempt] DEFAULT NULL,
[Created_On] DATETIME NOT NULL CONSTRAINT [DF_Tc_Timecard_Gross_Created_On] DEFAULT GETDATE(),
[Is_Sick_Pay] [bit] NOT NULL DEFAULT ((0)),
[Is_Meal_Penalty] [bit] NOT NULL DEFAULT ((0)),
[Is_Nondiscretionary] [bit] NULL
 CONSTRAINT [PK_Tc_Timecard_Gross] PRIMARY KEY NONCLUSTERED 
([Timecard_Gross_Id] ASC,[Created_On] ASC )WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [Partition_By_Year_PS]([Created_On])
GO

CREATE TABLE [CapsPay].[Tc_Timecard_Gross_Alloc]
(
[Timecard_Gross_Alloc_Id] [bigint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Timecard_Gross_Id] [bigint] NULL,
[Tk1_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk2_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk3_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk4_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk5_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk6_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk7_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk8_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk9_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk10_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Split_Type] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Calc_By] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Split_Units] [decimal] (20, 6) NOT NULL,
[Split_Hours] [decimal] (9, 6) NOT NULL,
[Split_Gross] [decimal] (20, 6) NOT NULL,
[Is_Deleted] [smallint] NULL,
[Created_On] [datetime] NOT NULL,
[Created_By] [int] NOT NULL,
[Updated_On] [datetime] NOT NULL,
[Updated_By] [int] NOT NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Alloc] ADD CONSTRAINT [PK_Tc_Timecard_Gross_Alloc] PRIMARY KEY CLUSTERED  ([Timecard_Gross_Alloc_Id]) ON [PRIMARY]
GO
--ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Alloc] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Gross_Alloc_Timecard_Gross_Id_Tc_Timecard_Gross] FOREIGN KEY ([Timecard_Gross_Id]) REFERENCES [CapsPay].[Tc_Timecard_Gross] ([Timecard_Gross_Id])
--GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Gross_Alloc_Timecard_Gross_Id_Is_Deleted ON [CapsPay].[Tc_Timecard_Gross_Alloc] ([Timecard_Gross_Id], [Is_Deleted]) INCLUDE([Tk1_Val], [Tk2_Val],[Tk3_Val],[Tk4_Val],[Tk5_Val],[Tk6_Val],[Tk7_Val],[Tk8_Val],[Tk9_Val],[Tk10_Val],[Split_Type],[Calc_By],[Split_Units],[Split_Hours],[Split_Gross]) ON [PRIMARY] 
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER CapsPay.utrig_Tc_Timecard_Gross
ON CapsPay.Tc_Timecard_Gross
AFTER UPDATE
AS
BEGIN
    INSERT INTO Caps_Pay_Payroll_History.HIST.Tc_Timecard_Gross (Timecard_Gross_Id,
                                                                 Timecard_Header_Id,
                                                                 Timecard_Day_Id,
                                                                 Tk1_Val,
                                                                 Tk2_Val,
                                                                 Tk3_Val,
                                                                 Tk4_Val,
                                                                 Tk5_Val,
                                                                 Tk6_Val,
                                                                 Tk7_Val,
                                                                 Tk8_Val,
                                                                 Tk9_Val,
                                                                 Tk10_Val,
                                                                 Pay_Type_Code,
                                                                 Pay_Type,
                                                                 G_Mp1units,
                                                                 G_Mp2units,
                                                                 G_Is_Force,
                                                                 G_Calc_Pay_Rate,
                                                                 G_Mult,
                                                                 G_Hours,
                                                                 G_Gross,
                                                                 Is_Actual_Work,
                                                                 Is_Pensionable,
                                                                 Is_Compable,
                                                                 Is_Billable,
                                                                 Is_Holidayable,
                                                                 Is_Vacationable,
                                                                 Is_Taxable,
                                                                 G_Pension_Hours,
                                                                 Is_From_Calc,
                                                                 Schedule_Occupation_Id,
                                                                 Tc_Fringe_Payout_Id,
                                                                 Tc_Timecard_Day_Hnw_Payout_Id,
                                                                 Is_Deleted,
                                                                 Update_Count,
                                                                 Updated_On,
                                                                 Updated_By,
                                                                 Temp_Id,
                                                                 Hourly_Scale_Rate,
                                                                 Benefit_Hourly_Scale_Rate,
                                                                 Pay_Type_Id,
                                                                 Scale,
                                                                 Job_Gl,
                                                                 Proj_Gl,
                                                                 Work_Div,
                                                                 Work_Dept,
                                                                 Is_Hide_Rate,
                                                                 Is_Override_Sick_Time_Hours,
                                                                 Sick_Time_Hours,
                                                                 Is_Override_Pay_Amount,
                                                                 Work_State,
                                                                 Actual_Work_Hours,
                                                                 Sort_Order,
                                                                 Is_Multiple,
                                                                 Is_Usage,
                                                                 Exp_Mask,
                                                                 Exp_Mask_Corp,
                                                                 Is_Commissionable,
                                                                 Is_Expense,
                                                                 Is_Feesable,
                                                                 Is_Misc,
                                                                 Is_Other_Pay,
                                                                 Is_Supplemental_Pay,
                                                                 Rev_Mask,
                                                                 Rev_Mask_Corp,
                                                                 Client_Prod_Job_Num_Id,
                                                                 Voucher_Number,
                                                                 Work_Zone,
                                                                 Work_Status,
                                                                 Work_Day_Num,
                                                                 Is_On_Prod,
                                                                 Work_Start_Date,
                                                                 Work_End_Date,
                                                                 Pay_Rate,
                                                                 Hourly_Pay_Rate,
                                                                 Hourly_Ot_Rate,
                                                                 Geocode,
                                                                 Project_Employee_Id,
                                                                 Contract_Id,
                                                                 Union_Local_Id,
                                                                 Union_Id,
                                                                 Project_Location_Id,
                                                                 Expense_Location,
                                                                 Occupation_Id,
                                                                 Location_Id,
                                                                 Is_Split,
                                                                 Is_Pay_Type_Sick_Time_Accrual,
                                                                 is_worked_hours,
                                                                 G_Pension_Gross,
                                                                 G_Pension_Units,
                                                                 Is_Cfwt_Exempt,
                                                                 Created_On,
                                                                 Is_Sick_Pay,
                                                                 Is_Meal_Penalty,
                                                                 Is_Nondiscretionary)
    SELECT      dd.Timecard_Gross_Id,
                dd.Timecard_Header_Id,
                dd.Timecard_Day_Id,
                dd.Tk1_Val,
                dd.Tk2_Val,
                dd.Tk3_Val,
                dd.Tk4_Val,
                dd.Tk5_Val,
                dd.Tk6_Val,
                dd.Tk7_Val,
                dd.Tk8_Val,
                dd.Tk9_Val,
                dd.Tk10_Val,
                dd.Pay_Type_Code,
                dd.Pay_Type,
                dd.G_Mp1units,
                dd.G_Mp2units,
                dd.G_Is_Force,
                dd.G_Calc_Pay_Rate,
                dd.G_Mult,
                dd.G_Hours,
                dd.G_Gross,
                dd.Is_Actual_Work,
                dd.Is_Pensionable,
                dd.Is_Compable,
                dd.Is_Billable,
                dd.Is_Holidayable,
                dd.Is_Vacationable,
                dd.Is_Taxable,
                dd.G_Pension_Hours,
                dd.Is_From_Calc,
                dd.Schedule_Occupation_Id,
                dd.Tc_Fringe_Payout_Id,
                dd.Tc_Timecard_Day_Hnw_Payout_Id,
                dd.Is_Deleted,
                dd.Update_Count,
                dd.Updated_On,
                dd.Updated_By,
                dd.Temp_Id,
                dd.Hourly_Scale_Rate,
                dd.Benefit_Hourly_Scale_Rate,
                dd.Pay_Type_Id,
                dd.Scale,
                dd.Job_Gl,
                dd.Proj_Gl,
                dd.Work_Div,
                dd.Work_Dept,
                dd.Is_Hide_Rate,
                dd.Is_Override_Sick_Time_Hours,
                dd.Sick_Time_Hours,
                dd.Is_Override_Pay_Amount,
                dd.Work_State,
                dd.Actual_Work_Hours,
                dd.Sort_Order,
                dd.Is_Multiple,
                dd.Is_Usage,
                dd.Exp_Mask,
                dd.Exp_Mask_Corp,
                dd.Is_Commissionable,
                dd.Is_Expense,
                dd.Is_Feesable,
                dd.Is_Misc,
                dd.Is_Other_Pay,
                dd.Is_Supplemental_Pay,
                dd.Rev_Mask,
                dd.Rev_Mask_Corp,
                dd.Client_Prod_Job_Num_Id,
                dd.Voucher_Number,
                dd.Work_Zone,
                dd.Work_Status,
                dd.Work_Day_Num,
                dd.Is_On_Prod,
                dd.Work_Start_Date,
                dd.Work_End_Date,
                dd.Pay_Rate,
                dd.Hourly_Pay_Rate,
                dd.Hourly_Ot_Rate,
                dd.Geocode,
                dd.Project_Employee_Id,
                dd.Contract_Id,
                dd.Union_Local_Id,
                dd.Union_Id,
                dd.Project_Location_Id,
                dd.Expense_Location,
                dd.Occupation_Id,
                dd.Location_Id,
                dd.Is_Split,
                dd.Is_Pay_Type_Sick_Time_Accrual,
                dd.is_worked_hours,
                dd.G_Pension_Gross,
                dd.G_Pension_Units,
                dd.Is_Cfwt_Exempt,
                dd.Created_On,
                dd.Is_Sick_Pay,
                dd.Is_Meal_Penalty,
                dd.Is_Nondiscretionary
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Timecard_Gross_Id = dd.Timecard_Gross_Id
     WHERE      (   ISNULL(id.Timecard_Header_Id, 0) != ISNULL(dd.Timecard_Header_Id, 0)
               OR   ISNULL(id.Timecard_Day_Id, 0) != ISNULL(dd.Timecard_Day_Id, 0)
               OR   ISNULL(id.Tk1_Val, '') != ISNULL(dd.Tk1_Val, '')
               OR   ISNULL(id.Tk2_Val, '') != ISNULL(dd.Tk2_Val, '')
               OR   ISNULL(id.Tk3_Val, '') != ISNULL(dd.Tk3_Val, '')
               OR   ISNULL(id.Tk4_Val, '') != ISNULL(dd.Tk4_Val, '')
               OR   ISNULL(id.Tk5_Val, '') != ISNULL(dd.Tk5_Val, '')
               OR   ISNULL(id.Tk6_Val, '') != ISNULL(dd.Tk6_Val, '')
               OR   ISNULL(id.Tk7_Val, '') != ISNULL(dd.Tk7_Val, '')
               OR   ISNULL(id.Tk8_Val, '') != ISNULL(dd.Tk8_Val, '')
               OR   ISNULL(id.Tk9_Val, '') != ISNULL(dd.Tk9_Val, '')
               OR   ISNULL(id.Tk10_Val, '') != ISNULL(dd.Tk10_Val, '')
               OR   ISNULL(id.Pay_Type_Code, '') != ISNULL(dd.Pay_Type_Code, '')
               OR   ISNULL(id.Pay_Type, '') != ISNULL(dd.Pay_Type, '')
               OR   ISNULL(id.G_Mp1units, 0) != ISNULL(dd.G_Mp1units, 0)
               OR   ISNULL(id.G_Mp2units, 0) != ISNULL(dd.G_Mp2units, 0)
               OR   ISNULL(id.G_Is_Force, 0) != ISNULL(dd.G_Is_Force, 0)
               OR   ISNULL(id.G_Calc_Pay_Rate, 0) != ISNULL(dd.G_Calc_Pay_Rate, 0)
               OR   ISNULL(id.G_Mult, 0) != ISNULL(dd.G_Mult, 0)
               OR   ISNULL(id.G_Hours, 0) != ISNULL(dd.G_Hours, 0)
               OR   ISNULL(id.G_Gross, 0) != ISNULL(dd.G_Gross, 0)
               OR   ISNULL(id.Is_Actual_Work, 0) != ISNULL(dd.Is_Actual_Work, 0)
               OR   ISNULL(id.Is_Pensionable, 0) != ISNULL(dd.Is_Pensionable, 0)
               OR   ISNULL(id.Is_Compable, 0) != ISNULL(dd.Is_Compable, 0)
               OR   ISNULL(id.Is_Billable, 0) != ISNULL(dd.Is_Billable, 0)
               OR   ISNULL(id.Is_Holidayable, 0) != ISNULL(dd.Is_Holidayable, 0)
               OR   ISNULL(id.Is_Vacationable, 0) != ISNULL(dd.Is_Vacationable, 0)
               OR   ISNULL(id.Is_Taxable, 0) != ISNULL(dd.Is_Taxable, 0)
               OR   ISNULL(id.G_Pension_Hours, 0) != ISNULL(dd.G_Pension_Hours, 0)
               OR   ISNULL(id.Is_From_Calc, 0) != ISNULL(dd.Is_From_Calc, 0)
               OR   ISNULL(id.Schedule_Occupation_Id, 0) != ISNULL(dd.Schedule_Occupation_Id, 0)
               OR   ISNULL(id.Tc_Fringe_Payout_Id, 0) != ISNULL(dd.Tc_Fringe_Payout_Id, 0)
               OR   ISNULL(id.Tc_Timecard_Day_Hnw_Payout_Id, 0) != ISNULL(dd.Tc_Timecard_Day_Hnw_Payout_Id, 0)
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
               OR   ISNULL(id.Temp_Id, 0) != ISNULL(dd.Temp_Id, 0)
               OR   ISNULL(id.Hourly_Scale_Rate, 0) != ISNULL(dd.Hourly_Scale_Rate, 0)
               OR   ISNULL(id.Benefit_Hourly_Scale_Rate, 0) != ISNULL(dd.Benefit_Hourly_Scale_Rate, 0)
               OR   ISNULL(id.Pay_Type_Id, 0) != ISNULL(dd.Pay_Type_Id, 0)
               OR   ISNULL(id.Scale, 0) != ISNULL(dd.Scale, 0)
               OR   ISNULL(id.Job_Gl, '') != ISNULL(dd.Job_Gl, '')
               OR   ISNULL(id.Proj_Gl, '') != ISNULL(dd.Proj_Gl, '')
               OR   ISNULL(id.Work_Div, '') != ISNULL(dd.Work_Div, '')
               OR   ISNULL(id.Work_Dept, '') != ISNULL(dd.Work_Dept, '')
               OR   ISNULL(id.Is_Hide_Rate, 0) != ISNULL(dd.Is_Hide_Rate, 0)
               OR   ISNULL(id.Is_Override_Sick_Time_Hours, 0) != ISNULL(dd.Is_Override_Sick_Time_Hours, 0)
               OR   ISNULL(id.Sick_Time_Hours, 0) != ISNULL(dd.Sick_Time_Hours, 0)
               OR   ISNULL(id.Is_Override_Pay_Amount, 0) != ISNULL(dd.Is_Override_Pay_Amount, 0)
               OR   ISNULL(id.Work_State, '') != ISNULL(dd.Work_State, '')
               OR   ISNULL(id.Actual_Work_Hours, 0) != ISNULL(dd.Actual_Work_Hours, 0)
               OR   ISNULL(id.Sort_Order, 0) != ISNULL(dd.Sort_Order, 0)
               OR   ISNULL(id.Is_Multiple, 0) != ISNULL(dd.Is_Multiple, 0)
               OR   ISNULL(id.Is_Usage, 0) != ISNULL(dd.Is_Usage, 0)
               OR   ISNULL(id.Exp_Mask, '') != ISNULL(dd.Exp_Mask, '')
               OR   ISNULL(id.Exp_Mask_Corp, '') != ISNULL(dd.Exp_Mask_Corp, '')
               OR   ISNULL(id.Is_Commissionable, 0) != ISNULL(dd.Is_Commissionable, 0)
               OR   ISNULL(id.Is_Expense, 0) != ISNULL(dd.Is_Expense, 0)
               OR   ISNULL(id.Is_Feesable, 0) != ISNULL(dd.Is_Feesable, 0)
               OR   ISNULL(id.Is_Misc, 0) != ISNULL(dd.Is_Misc, 0)
               OR   ISNULL(id.Is_Other_Pay, 0) != ISNULL(dd.Is_Other_Pay, 0)
               OR   ISNULL(id.Is_Supplemental_Pay, 0) != ISNULL(dd.Is_Supplemental_Pay, 0)
               OR   ISNULL(id.Rev_Mask, '') != ISNULL(dd.Rev_Mask, '')
               OR   ISNULL(id.Rev_Mask_Corp, '') != ISNULL(dd.Rev_Mask_Corp, '')
               OR   ISNULL(id.Client_Prod_Job_Num_Id, 0) != ISNULL(dd.Client_Prod_Job_Num_Id, 0)
               OR   ISNULL(id.Voucher_Number, '') != ISNULL(dd.Voucher_Number, '')
               OR   ISNULL(id.Work_Zone, '') != ISNULL(dd.Work_Zone, '')
               OR   ISNULL(id.Work_Status, '') != ISNULL(dd.Work_Status, '')
               OR   ISNULL(id.Work_Day_Num, 0) != ISNULL(dd.Work_Day_Num, 0)
               OR   ISNULL(id.Is_On_Prod, 0) != ISNULL(dd.Is_On_Prod, 0)
               OR   ISNULL(id.Work_Start_Date, '') != ISNULL(dd.Work_Start_Date, '')
               OR   ISNULL(id.Work_End_Date, '') != ISNULL(dd.Work_End_Date, '')
               OR   ISNULL(id.Pay_Rate, 0) != ISNULL(dd.Pay_Rate, 0)
               OR   ISNULL(id.Hourly_Pay_Rate, 0) != ISNULL(dd.Hourly_Pay_Rate, 0)
               OR   ISNULL(id.Hourly_Ot_Rate, 0) != ISNULL(dd.Hourly_Ot_Rate, 0)
               OR   ISNULL(id.Geocode, '') != ISNULL(dd.Geocode, '')
               OR   ISNULL(id.Project_Employee_Id, 0) != ISNULL(dd.Project_Employee_Id, 0)
               OR   ISNULL(id.Contract_Id, 0) != ISNULL(dd.Contract_Id, 0)
               OR   ISNULL(id.Union_Local_Id, 0) != ISNULL(dd.Union_Local_Id, 0)
               OR   ISNULL(id.Union_Id, '') != ISNULL(dd.Union_Id, '')
               OR   ISNULL(id.Project_Location_Id, 0) != ISNULL(dd.Project_Location_Id, 0)
               OR   ISNULL(id.Expense_Location, '') != ISNULL(dd.Expense_Location, '')
               OR   ISNULL(id.Occupation_Id, 0) != ISNULL(dd.Occupation_Id, 0)
               OR   ISNULL(id.Location_Id, 0) != ISNULL(dd.Location_Id, 0)
               OR   ISNULL(id.Is_Split, 0) != ISNULL(dd.Is_Split, 0)
               OR   ISNULL(id.Is_Pay_Type_Sick_Time_Accrual, 0) != ISNULL(dd.Is_Pay_Type_Sick_Time_Accrual, 0)
               OR   ISNULL(id.is_worked_hours, 0) != ISNULL(dd.is_worked_hours, 0)
               OR   ISNULL(id.G_Pension_Gross, 0) != ISNULL(dd.G_Pension_Gross, 0)
               OR   ISNULL(id.G_Pension_Units, 0) != ISNULL(dd.G_Pension_Units, 0)
               OR   ISNULL(id.Is_Cfwt_Exempt, 0) != ISNULL(dd.Is_Cfwt_Exempt, 0)
               OR   ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
               OR   ISNULL(id.Is_Sick_Pay, 0) != ISNULL(dd.Is_Sick_Pay, 0)
               OR   ISNULL(id.Is_Meal_Penalty, 0) != ISNULL(dd.Is_Meal_Penalty, 0)
               OR   ISNULL(id.Is_Nondiscretionary, 0) != ISNULL(dd.Is_Nondiscretionary, 0));
END;

GO

CREATE UNIQUE CLUSTERED INDEX [ClusteredIndex_on_Partition_By_Year_PS_Tc_Timecard_Gross_Created_On] ON [CapsPay].[Tc_Timecard_Gross] ([Created_On] ASC, [Timecard_Gross_Id] ASC )WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [Partition_By_Year_PS]([Created_On])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Compable_Is_Deleted] ON [CapsPay].[Tc_Timecard_Gross] ([Is_Compable], [Is_Deleted]) INCLUDE ([Client_Prod_Job_Num_Id], [G_Mult], [Geocode], [Tk7_Val], [Tk8_Val], [Tk9_Val], [Work_Start_Date], [Work_State], [Tk10_Val], [Tk2_Val], [Tk3_Val], [Tk4_Val], [Tk5_Val], [Tk6_Val], [Pay_Type], [Project_Location_Id], [Schedule_Occupation_Id], [Timecard_Day_Id], [Timecard_Header_Id], [Tk1_Val]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Deleted_Pay_Type_Code_G_Gross] ON [CapsPay].[Tc_Timecard_Gross] ([Is_Deleted], [Pay_Type_Code], [G_Gross]) INCLUDE ([Timecard_Day_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Deleted_Project_Location_Id] ON [CapsPay].[Tc_Timecard_Gross] ([Is_Deleted], [Project_Location_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Deleted_Work_Start_Date] ON [CapsPay].[Tc_Timecard_Gross] ([Is_Deleted], [Work_Start_Date]) INCLUDE ([Client_Prod_Job_Num_Id], [G_Calc_Pay_Rate], [G_Gross], [Timecard_Header_Id], [Tk1_Val], [G_Hours], [Pay_Type], [Pay_Type_Id], [Schedule_Occupation_Id], [Timecard_Day_Id], [Timecard_Gross_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Pensionable_Is_Deleted] ON [CapsPay].[Tc_Timecard_Gross] ([Is_Pensionable], [Is_Deleted]) INCLUDE ([Timecard_Day_Id], [Timecard_Header_Id], [Union_Local_Id], [Work_End_Date], [Work_Start_Date], [Work_State], [G_Gross], [G_Hours], [G_Pension_Hours], [Occupation_Id], [Pay_Type_Id], [Schedule_Occupation_Id], [Contract_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Taxable_Is_Deleted] ON [CapsPay].[Tc_Timecard_Gross] ([Is_Taxable], [Is_Deleted]) INCLUDE ([Actual_Work_Hours], [Project_Employee_Id], [Project_Location_Id], [Schedule_Occupation_Id], [Timecard_Header_Id], [Work_End_Date], [Work_Start_Date], [G_Gross], [G_Hours], [Geocode], [Is_Supplemental_Pay], [is_worked_hours], [Location_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Taxable_Is_Deleted_Is_Misc] ON [CapsPay].[Tc_Timecard_Gross] ([Is_Taxable], [Is_Deleted], [Is_Misc]) INCLUDE ([G_Gross], [Pay_Type_Id], [Timecard_Header_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Pay_Type] ON [CapsPay].[Tc_Timecard_Gross] ([Pay_Type]) INCLUDE ([Actual_Work_Hours], [Benefit_Hourly_Scale_Rate], [Client_Prod_Job_Num_Id], [Contract_Id], [Work_State], [Work_Status], [Work_Zone], [Voucher_Number], [Work_Day_Num], [Work_Dept], [Work_Div], [Work_End_Date], [Work_Start_Date], [Tk9_Val], [Union_Id], [Union_Local_Id], [Update_Count], [Updated_By], [Updated_On], [Tk3_Val], [Tk4_Val], [Tk5_Val], [Tk6_Val], [Tk7_Val], [Tk8_Val], [Timecard_Day_Id], [Timecard_Gross_Id], [Timecard_Header_Id], [Tk1_Val], [Tk10_Val], [Tk2_Val], [Schedule_Occupation_Id], [Sick_Time_Hours], [Sort_Order], [Tc_Fringe_Payout_Id], [Tc_Timecard_Day_Hnw_Payout_Id], [Temp_Id], [Proj_Gl], [Project_Employee_Id], [Project_Location_Id], [Rev_Mask], [Rev_Mask_Corp], [Scale], [Job_Gl], [Location_Id], [Occupation_Id], [Pay_Rate], [Pay_Type_Code], [Pay_Type_Id], [Is_Override_Sick_Time_Hours], [Is_Pensionable], [Is_Supplemental_Pay], [Is_Taxable], [Is_Usage], [Is_Vacationable], [Is_Holidayable], [Is_Misc], [Is_Multiple], [Is_On_Prod], [Is_Other_Pay], [Is_Override_Pay_Amount], [Is_Compable], [Is_Deleted], [Is_Expense], [Is_Feesable], [Is_From_Calc], [Is_Hide_Rate], [Hourly_Ot_Rate], [Hourly_Pay_Rate], [Hourly_Scale_Rate], [Is_Actual_Work], [Is_Billable], [Is_Commissionable], [G_Is_Force], [G_Mp1units], [G_Mp2units], [G_Mult], [G_Pension_Hours], [Geocode], [Exp_Mask], [Exp_Mask_Corp], [Expense_Location], [G_Calc_Pay_Rate], [G_Gross], [G_Hours]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Pay_Type_Location_Id] ON [CapsPay].[Tc_Timecard_Gross] ([Pay_Type], [Location_Id]) INCLUDE ([Actual_Work_Hours], [Benefit_Hourly_Scale_Rate], [Client_Prod_Job_Num_Id], [Contract_Id], [Work_Status], [Work_Zone], [Work_Day_Num], [Work_Dept], [Work_Div], [Work_End_Date], [Work_Start_Date], [Work_State], [Union_Id], [Union_Local_Id], [Update_Count], [Updated_By], [Updated_On], [Voucher_Number], [Tk4_Val], [Tk5_Val], [Tk6_Val], [Tk7_Val], [Tk8_Val], [Tk9_Val], [Timecard_Gross_Id], [Timecard_Header_Id], [Tk1_Val], [Tk10_Val], [Tk2_Val], [Tk3_Val], [Sick_Time_Hours], [Sort_Order], [Tc_Fringe_Payout_Id], [Tc_Timecard_Day_Hnw_Payout_Id], [Temp_Id], [Timecard_Day_Id], [Project_Employee_Id], [Project_Location_Id], [Rev_Mask], [Rev_Mask_Corp], [Scale], [Schedule_Occupation_Id], [Job_Gl], [Occupation_Id], [Pay_Rate], [Pay_Type_Code], [Pay_Type_Id], [Proj_Gl], [Is_Override_Sick_Time_Hours], [Is_Pensionable], [Is_Supplemental_Pay], [Is_Taxable], [Is_Usage], [Is_Vacationable], [Is_Holidayable], [Is_Misc], [Is_Multiple], [Is_On_Prod], [Is_Other_Pay], [Is_Override_Pay_Amount], [Is_Compable], [Is_Deleted], [Is_Expense], [Is_Feesable], [Is_From_Calc], [Is_Hide_Rate], [Hourly_Ot_Rate], [Hourly_Pay_Rate], [Hourly_Scale_Rate], [Is_Actual_Work], [Is_Billable], [Is_Commissionable], [G_Is_Force], [G_Mp1units], [G_Mp2units], [G_Mult], [G_Pension_Hours], [Geocode], [Exp_Mask], [Exp_Mask_Corp], [Expense_Location], [G_Calc_Pay_Rate], [G_Gross], [G_Hours]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Pay_Type_Id] ON [CapsPay].[Tc_Timecard_Gross] ([Pay_Type_Id]) INCLUDE ([Timecard_Header_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Schedule_Occupation_Id_Is_Deleted] ON [CapsPay].[Tc_Timecard_Gross] ([Schedule_Occupation_Id], [Is_Deleted]) INCLUDE ([Timecard_Header_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Timecard_Day_Id_Is_Deleted] ON [CapsPay].[Tc_Timecard_Gross] ([Timecard_Day_Id], [Is_Deleted]) INCLUDE ([Actual_Work_Hours], [Benefit_Hourly_Scale_Rate], [Client_Prod_Job_Num_Id], [Work_End_Date], [Work_Start_Date], [Work_State], [Tk8_Val], [Tk9_Val], [Union_Local_Id], [Voucher_Number], [Work_Dept], [Work_Div], [Tk2_Val], [Tk3_Val], [Tk4_Val], [Tk5_Val], [Tk6_Val], [Tk7_Val], [Sort_Order], [Tc_Timecard_Day_Hnw_Payout_Id], [Timecard_Gross_Id], [Timecard_Header_Id], [Tk1_Val], [Tk10_Val], [Project_Location_Id], [Rev_Mask], [Rev_Mask_Corp], [Scale], [Schedule_Occupation_Id], [Sick_Time_Hours], [Pay_Rate], [Pay_Type], [Pay_Type_Code], [Pay_Type_Id], [Proj_Gl], [Project_Employee_Id], [Is_Supplemental_Pay], [Is_Taxable], [Is_Usage], [Is_Vacationable], [Job_Gl], [Occupation_Id], [Is_Misc], [Is_Multiple], [Is_Other_Pay], [Is_Override_Pay_Amount], [Is_Override_Sick_Time_Hours], [Is_Pensionable], [Is_Commissionable], [Is_Compable], [Is_Expense], [Is_Feesable], [Is_Hide_Rate], [Is_Holidayable], [G_Mult], [G_Pension_Hours], [Geocode], [Hourly_Ot_Rate], [Hourly_Pay_Rate], [Hourly_Scale_Rate], [Contract_Id], [Exp_Mask], [Exp_Mask_Corp], [G_Calc_Pay_Rate], [G_Gross], [G_Hours], [Updated_On], [Updated_By], [Expense_Location], [Union_Id],[G_Mp1units],[G_Mp2units]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [Ix_tc_timecard_gross_timecard_header_id] ON [CapsPay].[Tc_Timecard_Gross] ([Timecard_Header_Id]) INCLUDE ([Exp_Mask], [Exp_Mask_Corp], [Is_Commissionable], [Is_Compable], [Timecard_Gross_Id], [Updated_By], [Updated_On], [Is_Vacationable], [Pay_Type], [Pay_Type_Code], [Pay_Type_Id], [Rev_Mask], [Rev_Mask_Corp], [Is_Multiple], [Is_Other_Pay], [Is_Pensionable], [Is_Supplemental_Pay], [Is_Taxable], [Is_Usage], [Is_Deleted], [Is_Expense], [Is_Feesable], [Is_From_Calc], [Is_Holidayable], [Is_Misc]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [Ix_tc_timecard_gross_timecard_header_id_is_deleted] ON [CapsPay].[Tc_Timecard_Gross] ([Timecard_Header_Id], [Is_Deleted]) INCLUDE ([Actual_Work_Hours], [Benefit_Hourly_Scale_Rate], [Client_Prod_Job_Num_Id], [Work_End_Date], [Work_Start_Date], [Work_State], [Work_Status], [Update_Count], [Updated_By], [Updated_On], [Voucher_Number], [Work_Dept], [Work_Div], [Tk6_Val], [Tk7_Val], [Tk8_Val], [Tk9_Val], [Union_Id], [Union_Local_Id], [Tk1_Val], [Tk10_Val], [Tk2_Val], [Tk3_Val], [Tk4_Val], [Tk5_Val], [Schedule_Occupation_Id], [Sick_Time_Hours], [Sort_Order], [Tc_Fringe_Payout_Id], [Timecard_Day_Id], [Timecard_Gross_Id], [Proj_Gl], [Project_Employee_Id], [Project_Location_Id], [Rev_Mask], [Rev_Mask_Corp], [Scale], [Location_Id], [Occupation_Id], [Pay_Rate], [Pay_Type], [Pay_Type_Code], [Pay_Type_Id], [Is_Pensionable], [Is_Supplemental_Pay], [Is_Taxable], [Is_Usage], [Is_Vacationable], [Job_Gl], [Is_Holidayable], [Is_Misc], [Is_Multiple], [Is_Other_Pay], [Is_Override_Pay_Amount], [Is_Override_Sick_Time_Hours], [Hourly_Scale_Rate], [Is_Commissionable], [Is_Compable], [Is_Expense], [Is_Feesable], [Is_Hide_Rate], [G_Hours], [G_Mult], [G_Pension_Hours], [Geocode], [Hourly_Ot_Rate], [Hourly_Pay_Rate], [Contract_Id], [Exp_Mask], [Exp_Mask_Corp], [Expense_Location], [G_Calc_Pay_Rate], [G_Gross]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Timecard_Header_Id_Is_Taxable_Is_Deleted] ON [CapsPay].[Tc_Timecard_Gross] ([Timecard_Header_Id], [Is_Taxable], [Is_Deleted]) INCLUDE ([Location_Id], [Project_Employee_Id], [Project_Location_Id], [Schedule_Occupation_Id], [Work_End_Date], [Work_Start_Date], [Actual_Work_Hours], [G_Gross], [G_Hours], [Geocode], [Is_Supplemental_Pay], [is_worked_hours]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Gross_Tc_Fringe_Payout_Id ON [CapsPay].[Tc_Timecard_Gross] ([Tc_Fringe_Payout_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX ix_Tc_Timecard_Gross_Is_Deleted_Project_Employee_Id ON CapsPay.Tc_Timecard_Gross ( Is_Deleted ASC  , Project_Employee_Id ASC ) INCLUDE ( Occupation_Id , Timecard_Header_Id)  ON [PRIMARY] 
GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Gross_Tc_Timecard_Day_Hnw_Payout_Id ON [CapsPay].[Tc_Timecard_Gross] ([Tc_Timecard_Day_Hnw_Payout_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX ix_Tc_Timecard_Gross_Timecard_Header_Id_Timecard_Day_Id_Is_Deleted ON CapsPay.Tc_Timecard_Gross ( Timecard_Header_Id ASC  , Timecard_Day_Id ASC  , Is_Deleted ASC )   ON [PRIMARY] 
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Timecard_Day_Id_Timecard_Header_Id_Is_Deleted] ON [CapsPay].[Tc_Timecard_Gross] ([Timecard_Day_Id],[Timecard_Header_Id], [Is_Deleted]) INCLUDE ([Pay_Type_Code], [Pay_Type], [G_Hours], [G_Gross], [Is_Pensionable], [G_Pension_Hours], [Schedule_Occupation_Id], [Pay_Type_Id], [Work_State], [Work_Start_Date], [Work_End_Date], [Contract_Id], [Union_Local_Id], [Occupation_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Deleted_G_Calc_Pay_Rate] ON [CapsPay].[Tc_Timecard_Gross] ([Is_Deleted],[G_Calc_Pay_Rate]) INCLUDE ([Timecard_Header_Id], [Pay_Type_Id], [Location_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Deleted_Pay_Type_Id] ON [CapsPay].[Tc_Timecard_Gross] ([Is_Deleted], [Pay_Type_Id]) INCLUDE ([Timecard_Header_Id], [Timecard_Day_Id], [Tk1_Val], [Tk2_Val], [Tk3_Val], [Tk4_Val], [Tk5_Val], [Tk6_Val], [Tk7_Val], [Tk8_Val], [Tk9_Val], [Tk10_Val], [G_Calc_Pay_Rate], [G_Mult], [G_Hours], [G_Gross], [G_Pension_Hours], [Schedule_Occupation_Id], [Hourly_Scale_Rate], [Work_State], [Client_Prod_Job_Num_Id], [Work_Start_Date], [Work_End_Date], [Project_Employee_Id], [Contract_Id], [Union_Local_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Deleted] ON [CapsPay].[Tc_Timecard_Gross] ([Is_Deleted]) INCLUDE ([Timecard_Header_Id], [Schedule_Occupation_Id], [Work_State], [Union_Local_Id], [Union_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Deleted_Work_State_Work_Start_Date] ON [CapsPay].[Tc_Timecard_Gross] ([Is_Deleted], [Work_State],[Work_Start_Date]) INCLUDE ([Timecard_Header_Id], [Timecard_Day_Id], [G_Calc_Pay_Rate], [G_Hours], [Schedule_Occupation_Id], [Pay_Type_Id], [Work_End_Date], [Project_Location_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Deleted_Contract_Id_Union_Local_Id] ON [CapsPay].[Tc_Timecard_Gross] ([Is_Deleted], [Contract_Id], [Union_Local_Id]) INCLUDE ([Timecard_Header_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Deleted_Work_State] ON [CapsPay].[Tc_Timecard_Gross] ([Is_Deleted], [Work_State]) INCLUDE ([Timecard_Header_Id], [Work_Start_Date], [Work_End_Date]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Deleted_Location_Id] ON [CapsPay].[Tc_Timecard_Gross] ([Is_Deleted], [Location_Id]) INCLUDE ([Timecard_Header_Id], [G_Calc_Pay_Rate], [Pay_Type_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Deleted_Work_End_Date] ON [CapsPay].[Tc_Timecard_Gross] ([Is_Deleted], [Work_End_Date]) INCLUDE ([Timecard_Header_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Deleted_Contract_Id] ON [CapsPay].[Tc_Timecard_Gross] ([Is_Deleted], [Contract_Id]) INCLUDE ([Timecard_Header_Id], [Work_End_Date]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Deleted_Pay_Type_Id_G_Hours] ON [CapsPay].[Tc_Timecard_Gross] ([Is_Deleted], [Pay_Type_Id]) INCLUDE ([Timecard_Header_Id], [G_Hours], [Schedule_Occupation_Id], [Work_Start_Date], [Work_End_Date]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Deleted_Union_Local_Id] ON [CapsPay].[Tc_Timecard_Gross] ([Is_Deleted], [Union_Local_Id]) INCLUDE ([Timecard_Header_Id], [Schedule_Occupation_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Deleted_Pay_Type_Id_Work_State] ON [CapsPay].[Tc_Timecard_Gross] ([Is_Deleted], [Pay_Type_Id], [Work_State]) INCLUDE ([Timecard_Header_Id], [G_Gross]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Taxable_Is_Deleted_Pay_Type_Id] ON [CapsPay].[Tc_Timecard_Gross] ([Is_Taxable], [Is_Deleted], [Pay_Type_Id]) INCLUDE ([Timecard_Header_Id], [G_Gross]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Gross_Is_Taxable_Is_Deleted_Location_Id] ON [CapsPay].[Tc_Timecard_Gross] ([Is_Taxable], [Is_Deleted], [Location_Id]) INCLUDE ([Timecard_Header_Id], [G_Gross]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Gross_Contract_Id_Hg_Contract] FOREIGN KEY ([Contract_Id]) REFERENCES [CapsPay].[Hg_Contract] ([Contract_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Gross_Location_Id_Su_Location] FOREIGN KEY ([Location_Id]) REFERENCES [CapsPay].[Su_Location] ([Location_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Gross_Occupation_Id_Em_Occupation] FOREIGN KEY ([Occupation_Id]) REFERENCES [CapsPay].[Em_Occupation] ([Occupation_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Gross_Pay_Type_Id_Pr_Pay_Type] FOREIGN KEY ([Pay_Type_Id]) REFERENCES [CapsPay].[Pr_Pay_Type] ([Pay_Type_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Gross_Project_Employee_Id_Em_Project_Employee] FOREIGN KEY ([Project_Employee_Id]) REFERENCES [CapsPay].[Em_Project_Employee] ([Project_Employee_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Gross_Project_Location_Id_Cl_Project_Location] FOREIGN KEY ([Project_Location_Id]) REFERENCES [CapsPay].[Cl_Project_Location] ([Project_Location_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Gross_Schedule_Occupation_Id_Hg_Schedule_Occupation] FOREIGN KEY ([Schedule_Occupation_Id]) REFERENCES [CapsPay].[Hg_Schedule_Occupation] ([Schedule_Occupation_Id])
GO
--ALTER TABLE [CapsPay].[Tc_Timecard_Gross] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Gross_Tc_Fringe_Payout_Id_Tc_Fringe] FOREIGN KEY ([Tc_Fringe_Payout_Id]) REFERENCES [CapsPay].[Tc_Fringe] ([Tc_Fringe_Id])
--GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Gross_Tc_Timecard_Day_Hnw_Payout_Id_Tc_Timecard_Day] FOREIGN KEY ([Tc_Timecard_Day_Hnw_Payout_Id]) REFERENCES [CapsPay].[Tc_Timecard_Day] ([Timecard_Day_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Gross_Timecard_Day_Id_Tc_Timecard_Day] FOREIGN KEY ([Timecard_Day_Id]) REFERENCES [CapsPay].[Tc_Timecard_Day] ([Timecard_Day_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Gross_Timecard_Header_Id_Tc_Timecard_Header] FOREIGN KEY ([Timecard_Header_Id]) REFERENCES [CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Gross_Union_Local_Id_Ax_Union_Local] FOREIGN KEY ([Union_Local_Id]) REFERENCES [CapsPay].[Ax_Union_Local] ([Union_Local_Id])
GO


