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
