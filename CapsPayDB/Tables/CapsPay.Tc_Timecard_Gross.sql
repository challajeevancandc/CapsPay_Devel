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
CREATE TRIGGER CapsPay.utrig_Tc_Timecard_Gross_Alloc
ON CapsPay.Tc_Timecard_Gross_Alloc
AFTER UPDATE
AS
BEGIN
    INSERT INTO Caps_Pay_Payroll_History.HIST.Tc_Timecard_Gross_Alloc (Timecard_Gross_Alloc_Id,
                                                                       Timecard_Gross_Id,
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
                                                                       Split_Type,
                                                                       Calc_By,
                                                                       Split_Units,
                                                                       Split_Hours,
                                                                       Split_Gross,
                                                                       Is_Deleted,
                                                                       Created_On,
                                                                       Created_By,
                                                                       Updated_On,
                                                                       Updated_By)
    SELECT      dd.Timecard_Gross_Alloc_Id,
                dd.Timecard_Gross_Id,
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
                dd.Split_Type,
                dd.Calc_By,
                dd.Split_Units,
                dd.Split_Hours,
                dd.Split_Gross,
                dd.Is_Deleted,
                dd.Created_On,
                dd.Created_By,
                dd.Updated_On,
                dd.Updated_By
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Timecard_Gross_Alloc_Id = dd.Timecard_Gross_Alloc_Id
     WHERE      (   ISNULL(id.Timecard_Gross_Id, 0) != ISNULL(dd.Timecard_Gross_Id, 0)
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
               OR   ISNULL(id.Split_Type, '') != ISNULL(dd.Split_Type, '')
               OR   ISNULL(id.Calc_By, '') != ISNULL(dd.Calc_By, '')
               OR   ISNULL(id.Split_Units, 0) != ISNULL(dd.Split_Units, 0)
               OR   ISNULL(id.Split_Hours, 0) != ISNULL(dd.Split_Hours, 0)
               OR   ISNULL(id.Split_Gross, 0) != ISNULL(dd.Split_Gross, 0)
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
               OR   ISNULL(id.Created_By, 0) != ISNULL(dd.Created_By, 0)
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0));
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


