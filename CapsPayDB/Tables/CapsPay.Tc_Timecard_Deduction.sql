CREATE TABLE [CapsPay].[Tc_Timecard_Deduction]
(
[Timecard_Deduction_Id] [bigint] NOT NULL IDENTITY(4163889, 1) NOT FOR REPLICATION,
[Timecard_Header_Id] [bigint] NULL,
[Deduction_Type_Id] [int] NULL,
[Eor_Employee_Deduction_Id] [int] NULL,
[Union_Contract_Deduction_Id] [int] NULL,
[Batch_Deduction_Id] [smallint] NULL,
[Eor_Employee_Garnishment_Id] [int] NULL,
[Eor_Employee_Minor_Trust_Fund_Id] [int] NULL,
[Client_Prod_Job_Num_Id] [int] NULL,
[Deduction_Date] [date] NULL,
[Amount] [decimal] (18, 2) NULL CONSTRAINT [DF_Tc_Timecard_Deduction_Amount] DEFAULT ((0.00)),
[Amount_Calculated_On] [decimal] (18, 2) NULL,
[Is_Not_Taken] [bit] NULL CONSTRAINT [DF_Tc_Timecard_Deduction_Is_Not_Taken] DEFAULT ((0)),
[Is_One_Time_Deduction] [bit] NULL CONSTRAINT [DF_Tc_Timecard_Deduction_Is_One_Time_Deduction] DEFAULT ((0)),
[Is_Zero_Net] [bit] NULL CONSTRAINT [DF_Tc_Timecard_Deduction_Zero_Net] DEFAULT ((0)),
[Calc_By] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Calc_Rate] [decimal] (16, 6) NULL,
[Pr_Vendor_Id] [int] NULL,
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
[Note] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [smallint] NULL CONSTRAINT [DF_Tc_Timecard_Deduction_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Tc_Timecard_Deduction_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Is_Split] [bit] SPARSE NULL,
[Wire_Template_Id] [varchar] (10) NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Deduction] ADD CONSTRAINT [PK_Tc_Timecard_Deduction] PRIMARY KEY CLUSTERED  ([Timecard_Deduction_Id]) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Deduction_Batch_Deduction_Id_Is_Deleted_Update_Count] ON [CapsPay].[Tc_Timecard_Deduction] ([Batch_Deduction_Id], [Is_Deleted], [Update_Count]) INCLUDE ([Amount], [Amount_Calculated_On], [Calc_By], [Calc_Rate], [Deduction_Date], [Deduction_Type_Id], [Pr_Vendor_Id], [Timecard_Deduction_Id], [Timecard_Header_Id], [Updated_By], [Updated_On]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Deduction_Created_On] ON [CapsPay].[Tc_Timecard_Deduction] ([Created_On]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Deduction_Deduction_Type_Id_Is_Deleted] ON [CapsPay].[Tc_Timecard_Deduction] ([Deduction_Type_Id], [Is_Deleted]) INCLUDE ([Timecard_Header_Id], [Amount]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Deduction_Deduction_Type_Id_Is_Not_Taken_Is_Deleted] ON [CapsPay].[Tc_Timecard_Deduction] ([Deduction_Type_Id], [Is_Not_Taken], [Is_Deleted]) INCLUDE ([Timecard_Header_Id], [Eor_Employee_Deduction_Id], [Union_Contract_Deduction_Id], [Amount], [Is_One_Time_Deduction]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [ix_tc_timecard_deduction_deduction_type_id_is_one_time_deduction_is_deleted] ON [CapsPay].[Tc_Timecard_Deduction] ([Deduction_Type_Id], [Is_One_Time_Deduction], [Is_Deleted]) INCLUDE ([Timecard_Header_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Deduction_Eor_Employee_Deduction_Id_Is_Deleted] ON [CapsPay].[Tc_Timecard_Deduction] ([Eor_Employee_Deduction_Id], [Is_Deleted]) INCLUDE ([Amount], [Amount_Calculated_On], [Calc_By], [Calc_Rate], [Client_Prod_Job_Num_Id], [Created_On], [Deduction_Date], [Deduction_Type_Id], [Eor_Employee_Garnishment_Id], [Eor_Employee_Minor_Trust_Fund_Id], [Is_Not_Taken], [Is_One_Time_Deduction], [Is_Split], [Is_Zero_Net], [Note], [Pr_Vendor_Id], [Timecard_Deduction_Id], [Timecard_Header_Id], [Tk1_Val], [Tk10_Val], [Tk2_Val], [Tk3_Val], [Tk4_Val], [Tk5_Val], [Tk6_Val], [Tk7_Val], [Tk8_Val], [Tk9_Val], [Union_Contract_Deduction_Id], [Update_Count], [Updated_By], [Updated_On]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Deduction_Eor_Employee_Deduction_Id_Union_Contract_Deduction_Id_Is_Deleted] ON [CapsPay].[Tc_Timecard_Deduction] ([Eor_Employee_Deduction_Id], [Union_Contract_Deduction_Id], [Is_Deleted]) INCLUDE ([Amount], [Amount_Calculated_On], [Calc_By], [Calc_Rate], [Client_Prod_Job_Num_Id], [Created_On], [Deduction_Date], [Deduction_Type_Id], [Eor_Employee_Garnishment_Id], [Eor_Employee_Minor_Trust_Fund_Id], [Is_Not_Taken], [Is_One_Time_Deduction], [Is_Split], [Is_Zero_Net], [Note], [Pr_Vendor_Id], [Timecard_Deduction_Id], [Timecard_Header_Id], [Tk1_Val], [Tk10_Val], [Tk2_Val], [Tk3_Val], [Tk4_Val], [Tk5_Val], [Tk6_Val], [Tk7_Val], [Tk8_Val], [Tk9_Val], [Update_Count], [Updated_By], [Updated_On]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [Ix_tc_timecard_deduction_is_deleted] ON [CapsPay].[Tc_Timecard_Deduction] ([Is_Deleted]) INCLUDE ([Amount], [Batch_Deduction_Id], [Deduction_Type_Id], [Eor_Employee_Deduction_Id], [Is_One_Time_Deduction], [Timecard_Deduction_Id], [Timecard_Header_Id], [Union_Contract_Deduction_Id], [Update_Count]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Deduction_Is_Deleted_Union_Contract_Deduction_Id] ON [CapsPay].[Tc_Timecard_Deduction] ([Is_Deleted], [Union_Contract_Deduction_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Deduction_Is_Not_Taken_Is_Deleted] ON [CapsPay].[Tc_Timecard_Deduction] ([Is_Not_Taken], [Is_Deleted]) INCLUDE ([Timecard_Header_Id], [Deduction_Type_Id], [Deduction_Date], [Amount], [Amount_Calculated_On]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Deduction_Timecard_Header_Id_Is_Deleted] ON [CapsPay].[Tc_Timecard_Deduction] ([Timecard_Header_Id], [Is_Deleted]) INCLUDE ([Amount], [Amount_Calculated_On], [Batch_Deduction_Id], [Calc_By], [Calc_Rate], [Created_On], [Deduction_Date], [Deduction_Type_Id], [Eor_Employee_Deduction_Id], [Eor_Employee_Garnishment_Id], [Eor_Employee_Minor_Trust_Fund_Id], [Is_Not_Taken], [Is_One_Time_Deduction], [Is_Zero_Net], [Note], [Pr_Vendor_Id], [Timecard_Deduction_Id], [Tk1_Val], [Tk10_Val], [Tk2_Val], [Tk3_Val], [Tk4_Val], [Tk5_Val], [Tk6_Val], [Tk7_Val], [Tk8_Val], [Tk9_Val], [Union_Contract_Deduction_Id], [Update_Count], [Updated_By], [Updated_On]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Deduction_Union_Contract_Deduction_Id_Is_One_Time_Deduction_Is_Deleted] ON [CapsPay].[Tc_Timecard_Deduction] ([Union_Contract_Deduction_Id], [Is_One_Time_Deduction], [Is_Deleted]) INCLUDE ([Timecard_Header_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Deduction_Updated_On] ON [CapsPay].[Tc_Timecard_Deduction] ([Updated_On]) INCLUDE ([Timecard_Deduction_Id], [Updated_By]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Deduction_Is_Not_Taken_Is_Deleted_Amount] ON [CapsPay].[Tc_Timecard_Deduction] ([Is_Not_Taken], [Is_Deleted],[Amount]) INCLUDE ([Timecard_Header_Id], [Deduction_Type_Id], [Eor_Employee_Minor_Trust_Fund_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Deduction_Eor_Employee_Garnishment_Id_Is_Not_Taken_Is_Deleted] ON [CapsPay].[Tc_Timecard_Deduction] ([Eor_Employee_Garnishment_Id], [Is_Not_Taken], [Is_Deleted]) INCLUDE ([Timecard_Header_Id], [Deduction_Type_Id], [Amount]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Deduction_Eor_Employee_Garnishment_Id_Is_Deleted_Note] ON [CapsPay].[Tc_Timecard_Deduction] ([Is_Deleted], [Eor_Employee_Garnishment_Id], [Note]) INCLUDE ([Amount], [Timecard_Header_Id]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Deduction] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Deduction_Batch_Deduction_Id_Pa_Batch_Deduction] FOREIGN KEY ([Batch_Deduction_Id]) REFERENCES [CapsPay].[Pa_Batch_Deduction] ([Batch_Deduction_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Deduction] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Deduction_Deduction_Type_Id_Pr_Deduction_Type] FOREIGN KEY ([Deduction_Type_Id]) REFERENCES [CapsPay].[Pr_Deduction_Type] ([Deduction_Type_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Deduction] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Deduction_Eor_Employee_Deduction_Id_Eo_Eor_Employee_Deduction] FOREIGN KEY ([Eor_Employee_Deduction_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee_Deduction] ([Eor_Employee_Deduction_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Deduction] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Deduction_Eor_Employee_Garnishment_Id_Eo_Eor_Employee_Garnishment] FOREIGN KEY ([Eor_Employee_Garnishment_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee_Garnishment] ([Eor_Employee_Garnishment_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Deduction] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Deduction_Eor_Employee_Minor_Trust_Fund_Id_Eo_Eor_Employee_Minor_Trust_Fund] FOREIGN KEY ([Eor_Employee_Minor_Trust_Fund_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee_Minor_Trust_Fund] ([Eor_Employee_Minor_Trust_Fund_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Deduction] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Deduction_Pr_Vendor_Id_Pr_Vendor] FOREIGN KEY ([Pr_Vendor_Id]) REFERENCES [CapsPay].[Pr_Vendor] ([Pr_Vendor_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Deduction] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Deduction_Timecard_Header_Id_Tc_Timecard_Header] FOREIGN KEY ([Timecard_Header_Id]) REFERENCES [CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Id])
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Deduction] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Deduction_Union_Contract_Deduction_Id_Hg_Union_Contract_Deduction] FOREIGN KEY ([Union_Contract_Deduction_Id]) REFERENCES [CapsPay].[Hg_Union_Contract_Deduction] ([Union_Contract_Deduction_Id])
GO
