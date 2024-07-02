CREATE TABLE [CapsPay].[Vi_Interface_Timecard]
(
[Interface_Timecard_Id] [bigint] NOT NULL IDENTITY(710214, 1) NOT FOR REPLICATION,
[Interface_Batch_Id] [bigint] NOT NULL,
[Work_Address_1] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Work_City] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Work_State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Work_Zip] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Work_Country] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Work_Start_Date] [date] NULL,
[Work_End_Date] [date] NULL,
[Week_Start_Date] [date] NULL,
[Ssn] [varchar] (11) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Work_Department] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Work_Division] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Project_Gl] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Job_Gl] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Client_Prod_Job_Num] [bigint] NULL,
[Union_Code] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Earnings_Code] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Performance_Type] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Contract_Name] [varchar] (128) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Contract_Id] [int] NOT NULL,
[Worker_Comp_Type] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Paid_Rate] [decimal] (20, 6) NOT NULL CONSTRAINT [DF__vi_interf__paid___0BF1ACC7] DEFAULT ((0.0000)),
[Scale_Rate] [decimal] (20, 6) NOT NULL CONSTRAINT [DF__vi_interf__scale__0CE5D100] DEFAULT ((0.0000)),
[Cost_Code] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Pay_Period] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Work_Units] [decimal] (9, 2) NOT NULL,
[Time_In] [decimal] (9, 2) NULL,
[Meal1_Out] [decimal] (9, 2) NULL,
[Meal1_In] [decimal] (9, 2) NULL,
[Meal2_Out] [decimal] (9, 2) NULL,
[Meal2_In] [decimal] (9, 2) NULL,
[Time_Out] [decimal] (9, 2) NULL,
[Num_100_Hrs] [decimal] (9, 2) NULL,
[Num_150_Hrs] [decimal] (9, 2) NULL,
[Num_200_Hrs] [decimal] (9, 2) NULL,
[Num_Oth_Hrs] [decimal] (9, 2) NULL,
[Oth_Multiplier] [decimal] (5, 2) NULL,
[Per_Diem_Amount] [decimal] (20, 2) NULL,
[Misc_Amount] [decimal] (20, 2) NULL,
[Status] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Msg] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NOT NULL CONSTRAINT [DF__vi_interf__Delet__0DD9F539] DEFAULT ((0)),
[Update_Count] [int] NOT NULL CONSTRAINT [DF_Vi_Interface_Timecard_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL CONSTRAINT [DF_Vi_Interface_Timecard_Created_On] DEFAULT (getdate()),
[Updated_On] [datetime] NULL CONSTRAINT [DF_Vi_Interface_Timecard_Updated_On] DEFAULT (getdate()),
[Updated_By] [int] NOT NULL,
[Is_Deduction] [bit] NULL CONSTRAINT [DF_Vi_Interface_Timecard_Is_Deduction] DEFAULT ((0)),
[Timecard_Header_Id] [bigint] NULL,
[Alternate_Employee_ID] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Project_Location_Id] [int] NULL,
[Location_Id] [smallint] NULL,
[Work_Status] [varchar] (30) NULL,
[Estimated_Gross] [decimal] (20, 2) NULL,
[Last_Name] [varchar] (50) NULL,
[First_Name] [varchar] (50) NULL,
[Guarantee_Hours] [decimal] (5,2) NULL,
[Guarantee_Days] [smallint] NULL,
[Rate_Units] [varchar] (3) NULL,
[Bump] [decimal] (20, 2) NULL,
[Tk2_Val] [varchar] (20) NULL,
[Tk3_Val] [varchar] (20) NULL,
[Tk4_Val] [varchar] (20) NULL,
[Tk5_Val] [varchar] (20) NULL,
[Tk6_Val] [varchar] (20) NULL,
[Tk7_Val] [varchar] (20) NULL,
[Tk8_Val] [varchar] (20) NULL,
[Tk9_Val] [varchar] (20) NULL,
[Tk10_Val] [varchar] (20) NULL,
[Is_Reimbursement] [bit] NULL,
[Is_Expense] [bit] NULL,
[Schedule_Occupation_Id] [int] NULL,
[Parent_Id] [bigint] null,
[Client_Employee_Alternate_Id] [int] null,
[Timecard_Type_Id] tinyint null,
[EO_Tax_Withholding] [varchar] (200) NULL,
[EO_Tax_Type_Id] [int] null,
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Vi_Interface_Timecard] ADD CONSTRAINT [PK__Vi_Inter__70E15BF3302FB361] PRIMARY KEY CLUSTERED  ([Interface_Timecard_Id]) ON [PRIMARY]
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Vi_Interface_Timecard]
ON [CapsPay].[Vi_Interface_Timecard]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Vi_Interface_Timecard (Interface_Timecard_Id,
                                                                     Interface_Batch_Id,
                                                                     Work_Address_1,
                                                                     Work_City,
                                                                     Work_State,
                                                                     Work_Zip,
                                                                     Work_Country,
                                                                     Work_Start_Date,
                                                                     Work_End_Date,
                                                                     Week_Start_Date,
                                                                     Ssn,
                                                                     Work_Department,
                                                                     Work_Division,
                                                                     Project_Gl,
                                                                     Job_Gl,
                                                                     Client_Prod_Job_Num,
                                                                     Union_Code,
                                                                     Earnings_Code,
                                                                     Performance_Type,
                                                                     Contract_Name,
                                                                     Contract_Id,
                                                                     Worker_Comp_Type,
                                                                     Paid_Rate,
                                                                     Scale_Rate,
                                                                     Cost_Code,
                                                                     Pay_Period,
                                                                     Work_Units,
                                                                     Time_In,
                                                                     Meal1_Out,
                                                                     Meal1_In,
                                                                     Meal2_Out,
                                                                     Meal2_In,
                                                                     Time_Out,
                                                                     Num_100_Hrs,
                                                                     Num_150_Hrs,
                                                                     Num_200_Hrs,
                                                                     Num_Oth_Hrs,
                                                                     Oth_Multiplier,
                                                                     Per_Diem_Amount,
                                                                     Misc_Amount,
                                                                     Status,
                                                                     Msg,
                                                                     Is_Deleted,
                                                                     Update_Count,
                                                                     Created_On,
                                                                     Updated_On,
                                                                     Updated_By,
                                                                     Is_Deduction,
                                                                     Timecard_Header_Id,
                                                                     Alternate_Employee_ID,
                                                                     Project_Location_Id,
                                                                     Location_Id,
                                                                     Work_Status,
                                                                     Estimated_Gross,
                                                                     Last_Name,
                                                                     First_Name,
                                                                     Guarantee_Hours,
                                                                     Guarantee_Days,
                                                                     Rate_Units,
                                                                     Bump,
                                                                     Tk2_Val,
                                                                     Tk3_Val,
                                                                     Tk4_Val,
                                                                     Tk5_Val,
                                                                     Tk6_Val,
                                                                     Tk7_Val,
                                                                     Tk8_Val,
                                                                     Tk9_Val,
                                                                     Tk10_Val,
                                                                     Is_Reimbursement,
                                                                     Is_Expense,
                                                                     Schedule_Occupation_Id,
                                                                     Parent_Id,
                                                                     Client_Employee_Alternate_Id,
                                                                     Timecard_Type_Id,
                                                                     EO_Tax_Withholding,
                                                                     EO_Tax_Type_Id)
    SELECT      dd.Interface_Timecard_Id,
                dd.Interface_Batch_Id,
                dd.Work_Address_1,
                dd.Work_City,
                dd.Work_State,
                dd.Work_Zip,
                dd.Work_Country,
                dd.Work_Start_Date,
                dd.Work_End_Date,
                dd.Week_Start_Date,
                dd.Ssn,
                dd.Work_Department,
                dd.Work_Division,
                dd.Project_Gl,
                dd.Job_Gl,
                dd.Client_Prod_Job_Num,
                dd.Union_Code,
                dd.Earnings_Code,
                dd.Performance_Type,
                dd.Contract_Name,
                dd.Contract_Id,
                dd.Worker_Comp_Type,
                dd.Paid_Rate,
                dd.Scale_Rate,
                dd.Cost_Code,
                dd.Pay_Period,
                dd.Work_Units,
                dd.Time_In,
                dd.Meal1_Out,
                dd.Meal1_In,
                dd.Meal2_Out,
                dd.Meal2_In,
                dd.Time_Out,
                dd.Num_100_Hrs,
                dd.Num_150_Hrs,
                dd.Num_200_Hrs,
                dd.Num_Oth_Hrs,
                dd.Oth_Multiplier,
                dd.Per_Diem_Amount,
                dd.Misc_Amount,
                dd.Status,
                dd.Msg,
                dd.Is_Deleted,
                dd.Update_Count,
                dd.Created_On,
                dd.Updated_On,
                dd.Updated_By,
                dd.Is_Deduction,
                dd.Timecard_Header_Id,
                dd.Alternate_Employee_ID,
                dd.Project_Location_Id,
                dd.Location_Id,
                dd.Work_Status,
                dd.Estimated_Gross,
                dd.Last_Name,
                dd.First_Name,
                dd.Guarantee_Hours,
                dd.Guarantee_Days,
                dd.Rate_Units,
                dd.Bump,
                dd.Tk2_Val,
                dd.Tk3_Val,
                dd.Tk4_Val,
                dd.Tk5_Val,
                dd.Tk6_Val,
                dd.Tk7_Val,
                dd.Tk8_Val,
                dd.Tk9_Val,
                dd.Tk10_Val,
                dd.Is_Reimbursement,
                dd.Is_Expense,
                dd.Schedule_Occupation_Id,
                dd.Parent_Id,
                dd.Client_Employee_Alternate_Id,
                dd.Timecard_Type_Id,
                dd.EO_Tax_Withholding,
                dd.EO_Tax_Type_Id
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Interface_Timecard_Id = dd.Interface_Timecard_Id
     WHERE      (   ISNULL(id.Interface_Batch_Id, 0) != ISNULL(dd.Interface_Batch_Id, 0)
               OR   ISNULL(id.Work_Address_1, '') != ISNULL(dd.Work_Address_1, '')
               OR   ISNULL(id.Work_City, '') != ISNULL(dd.Work_City, '')
               OR   ISNULL(id.Work_State, '') != ISNULL(dd.Work_State, '')
               OR   ISNULL(id.Work_Zip, '') != ISNULL(dd.Work_Zip, '')
               OR   ISNULL(id.Work_Country, '') != ISNULL(dd.Work_Country, '')
               OR   ISNULL(id.Work_Start_Date, '') != ISNULL(dd.Work_Start_Date, '')
               OR   ISNULL(id.Work_End_Date, '') != ISNULL(dd.Work_End_Date, '')
               OR   ISNULL(id.Week_Start_Date, '') != ISNULL(dd.Week_Start_Date, '')
               OR   ISNULL(id.Ssn, '') != ISNULL(dd.Ssn, '')
               OR   ISNULL(id.Work_Department, '') != ISNULL(dd.Work_Department, '')
               OR   ISNULL(id.Work_Division, '') != ISNULL(dd.Work_Division, '')
               OR   ISNULL(id.Project_Gl, '') != ISNULL(dd.Project_Gl, '')
               OR   ISNULL(id.Job_Gl, '') != ISNULL(dd.Job_Gl, '')
               OR   ISNULL(id.Client_Prod_Job_Num, 0) != ISNULL(dd.Client_Prod_Job_Num, 0)
               OR   ISNULL(id.Union_Code, '') != ISNULL(dd.Union_Code, '')
               OR   ISNULL(id.Earnings_Code, '') != ISNULL(dd.Earnings_Code, '')
               OR   ISNULL(id.Performance_Type, '') != ISNULL(dd.Performance_Type, '')
               OR   ISNULL(id.Contract_Name, '') != ISNULL(dd.Contract_Name, '')
               OR   ISNULL(id.Contract_Id, 0) != ISNULL(dd.Contract_Id, 0)
               OR   ISNULL(id.Worker_Comp_Type, '') != ISNULL(dd.Worker_Comp_Type, '')
               OR   ISNULL(id.Paid_Rate, 0) != ISNULL(dd.Paid_Rate, 0)
               OR   ISNULL(id.Scale_Rate, 0) != ISNULL(dd.Scale_Rate, 0)
               OR   ISNULL(id.Cost_Code, '') != ISNULL(dd.Cost_Code, '')
               OR   ISNULL(id.Pay_Period, '') != ISNULL(dd.Pay_Period, '')
               OR   ISNULL(id.Work_Units, 0) != ISNULL(dd.Work_Units, 0)
               OR   ISNULL(id.Time_In, 0) != ISNULL(dd.Time_In, 0)
               OR   ISNULL(id.Meal1_Out, 0) != ISNULL(dd.Meal1_Out, 0)
               OR   ISNULL(id.Meal1_In, 0) != ISNULL(dd.Meal1_In, 0)
               OR   ISNULL(id.Meal2_Out, 0) != ISNULL(dd.Meal2_Out, 0)
               OR   ISNULL(id.Meal2_In, 0) != ISNULL(dd.Meal2_In, 0)
               OR   ISNULL(id.Time_Out, 0) != ISNULL(dd.Time_Out, 0)
               OR   ISNULL(id.Num_100_Hrs, 0) != ISNULL(dd.Num_100_Hrs, 0)
               OR   ISNULL(id.Num_150_Hrs, 0) != ISNULL(dd.Num_150_Hrs, 0)
               OR   ISNULL(id.Num_200_Hrs, 0) != ISNULL(dd.Num_200_Hrs, 0)
               OR   ISNULL(id.Num_Oth_Hrs, 0) != ISNULL(dd.Num_Oth_Hrs, 0)
               OR   ISNULL(id.Oth_Multiplier, 0) != ISNULL(dd.Oth_Multiplier, 0)
               OR   ISNULL(id.Per_Diem_Amount, 0) != ISNULL(dd.Per_Diem_Amount, 0)
               OR   ISNULL(id.Misc_Amount, 0) != ISNULL(dd.Misc_Amount, 0)
               OR   ISNULL(id.Status, '') != ISNULL(dd.Status, '')
               OR   ISNULL(id.Msg, '') != ISNULL(dd.Msg, '')
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
               OR   ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
               OR   ISNULL(id.Is_Deduction, 0) != ISNULL(dd.Is_Deduction, 0)
               OR   ISNULL(id.Timecard_Header_Id, 0) != ISNULL(dd.Timecard_Header_Id, 0)
               OR   ISNULL(id.Alternate_Employee_ID, '') != ISNULL(dd.Alternate_Employee_ID, '')
               OR   ISNULL(id.Project_Location_Id, 0) != ISNULL(dd.Project_Location_Id, 0)
               OR   ISNULL(id.Location_Id, 0) != ISNULL(dd.Location_Id, 0)
               OR   ISNULL(id.Work_Status, '') != ISNULL(dd.Work_Status, '')
               OR   ISNULL(id.Estimated_Gross, 0) != ISNULL(dd.Estimated_Gross, 0)
               OR   ISNULL(id.Last_Name, '') != ISNULL(dd.Last_Name, '')
               OR   ISNULL(id.First_Name, '') != ISNULL(dd.First_Name, '')
               OR   ISNULL(id.Guarantee_Hours, 0) != ISNULL(dd.Guarantee_Hours, 0)
               OR   ISNULL(id.Guarantee_Days, 0) != ISNULL(dd.Guarantee_Days, 0)
               OR   ISNULL(id.Rate_Units, '') != ISNULL(dd.Rate_Units, '')
               OR   ISNULL(id.Bump, 0) != ISNULL(dd.Bump, 0)
               OR   ISNULL(id.Tk2_Val, '') != ISNULL(dd.Tk2_Val, '')
               OR   ISNULL(id.Tk3_Val, '') != ISNULL(dd.Tk3_Val, '')
               OR   ISNULL(id.Tk4_Val, '') != ISNULL(dd.Tk4_Val, '')
               OR   ISNULL(id.Tk5_Val, '') != ISNULL(dd.Tk5_Val, '')
               OR   ISNULL(id.Tk6_Val, '') != ISNULL(dd.Tk6_Val, '')
               OR   ISNULL(id.Tk7_Val, '') != ISNULL(dd.Tk7_Val, '')
               OR   ISNULL(id.Tk8_Val, '') != ISNULL(dd.Tk8_Val, '')
               OR   ISNULL(id.Tk9_Val, '') != ISNULL(dd.Tk9_Val, '')
               OR   ISNULL(id.Tk10_Val, '') != ISNULL(dd.Tk10_Val, '')
               OR   ISNULL(id.Is_Reimbursement, 0) != ISNULL(dd.Is_Reimbursement, 0)
               OR   ISNULL(id.Is_Expense, 0) != ISNULL(dd.Is_Expense, 0)
               OR   ISNULL(id.Schedule_Occupation_Id, 0) != ISNULL(dd.Schedule_Occupation_Id, 0)
               OR   ISNULL(id.Parent_Id, 0) != ISNULL(dd.Parent_Id, 0)
               OR   ISNULL(id.Client_Employee_Alternate_Id, 0) != ISNULL(dd.Client_Employee_Alternate_Id, 0)
               OR   ISNULL(id.Timecard_Type_Id, 0) != ISNULL(dd.Timecard_Type_Id, 0)
               OR   ISNULL(id.EO_Tax_Withholding, '') != ISNULL(dd.EO_Tax_Withholding, '')
               OR   ISNULL(id.EO_Tax_Type_Id, 0) != ISNULL(dd.EO_Tax_Type_Id, 0));
END;
GO
CREATE NONCLUSTERED INDEX [IX_Vi_Interface_Timecard_Alternate_Employee_Id] ON [CapsPay].[Vi_Interface_Timecard] ([Alternate_Employee_ID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [Ix_Vi_Interface_Timecard_Interface_Batch_Id] ON [CapsPay].[Vi_Interface_Timecard] ([Interface_Batch_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Vi_Interface_Timecard_Performance_Type_Contract_Id] ON [CapsPay].[Vi_Interface_Timecard] ([Performance_Type], [Contract_Id]) INCLUDE ([Work_State], [Work_Units], [Work_Zip], [Worker_Comp_Type], [Work_City], [Work_Country], [Work_Department], [Work_Division], [Work_End_Date], [Work_Start_Date], [Status], [Time_In], [Time_Out], [Union_Code], [Week_Start_Date], [Work_Address_1], [Paid_Rate], [Pay_Period], [Per_Diem_Amount], [Project_Gl], [Scale_Rate], [Ssn], [Msg], [Num_100_Hrs], [Num_150_Hrs], [Num_200_Hrs], [Num_Oth_Hrs], [Oth_Multiplier], [Job_Gl], [Meal1_In], [Meal1_Out], [Meal2_In], [Meal2_Out], [Misc_Amount], [Client_Prod_Job_Num], [Contract_Name], [Cost_Code], [Earnings_Code], [Interface_Batch_Id], [Interface_Timecard_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [Ix_Vi_Interface_Timecard] ON [CapsPay].[Vi_Interface_Timecard] ([Ssn]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX IX_Vi_Interface_Timecard_Timecard_Header_Id ON [CapsPay].[Vi_Interface_Timecard] ([Timecard_Header_Id])
GO
CREATE NONCLUSTERED INDEX [ix_Vi_Interface_Timecard_Interface_Batch_Id_Is_Deduction_Timecard_Header_Id] ON [CapsPay].[Vi_Interface_Timecard] ([Interface_Batch_Id], [Is_Deduction], [Timecard_Header_Id]) INCLUDE ([Work_Department], [Work_Division], [Project_Gl], [Job_Gl], [Client_Prod_Job_Num], [Earnings_Code], [Paid_Rate]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Vi_Interface_Timecard_Interface_Batch_Id_Is_Deleted] ON [CapsPay].[Vi_Interface_Timecard] ([Is_Deleted], [Interface_Batch_Id]) INCLUDE ([Alternate_Employee_ID], [Work_State], [Work_Zip], [Client_Prod_Job_Num], [Bump], [Work_Start_Date], [Updated_By], [Timecard_Header_Id], [Ssn], [Is_Deduction], [Guarantee_Days], [Guarantee_Hours], [First_Name], [Created_On], [Contract_Name], [Client_Employee_Alternate_Id], [Cost_Code], [Estimated_Gross], [Is_Expense], [Is_Reimbursement], [Job_Gl], [Last_Name], [Location_Id], [Meal1_In], [Meal1_Out], [Meal2_In], [Meal2_Out], [Misc_Amount], [Msg], [Num_100_Hrs], [Num_150_Hrs], [Num_200_Hrs], [Num_Oth_Hrs], [Per_Diem_Amount], [Project_Gl], [Pay_Period], [Oth_Multiplier], [Updated_On], [Week_Start_Date], [Work_Address_1], [Work_City], [Work_Country], [Work_Department], [Work_Division], [Work_End_Date], [Work_Status], [Work_Units], [Worker_Comp_Type], [Update_Count], [Union_Code], [Tk10_Val], [Tk2_Val], [Tk3_Val], [Tk4_Val], [Tk5_Val], [Tk6_Val], [Tk7_Val], [Tk8_Val], [Tk9_Val], [Rate_Units], [Project_Location_Id], [Time_In], [Time_Out], [Status], [Scale_Rate], [Schedule_Occupation_Id], [Paid_Rate], [Performance_Type], [Contract_Id], [EO_Tax_Type_Id], [EO_Tax_Withholding], [Earnings_Code]) WITH(SORT_IN_TEMPDB=ON,ONLINE=ON) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Vi_Interface_Timecard] WITH NOCHECK ADD CONSTRAINT [FK_Vi_Interface_Timecard_Contract_Id_Hg_Contract] FOREIGN KEY ([Contract_Id]) REFERENCES [CapsPay].[Hg_Contract] ([Contract_Id])
GO
ALTER TABLE [CapsPay].[Vi_Interface_Timecard] WITH NOCHECK ADD CONSTRAINT [FK_Vi_Interface_Timecard_Interface_Batch_Id_Vi_Interface_Batch] FOREIGN KEY ([Interface_Batch_Id]) REFERENCES [CapsPay].[Vi_Interface_Batch] ([Interface_Batch_Id])
GO
ALTER TABLE [CapsPay].[Vi_Interface_Timecard] WITH NOCHECK ADD CONSTRAINT [FK_Vi_Interface_Timecard_Timecard_Header_Id_Tc_Timecard_Header] FOREIGN KEY ([Timecard_Header_Id]) REFERENCES [CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Id])
GO
ALTER TABLE [CapsPay].[Vi_Interface_Timecard] WITH NOCHECK ADD CONSTRAINT [Fk_Vi_Interface_Timecard_Vi_Interface_Batch] FOREIGN KEY ([Interface_Batch_Id]) REFERENCES [CapsPay].[Vi_Interface_Batch] ([Interface_Batch_Id])
GO
