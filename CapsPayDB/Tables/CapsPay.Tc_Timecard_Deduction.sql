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

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Tc_Timecard_Deduction]
ON [CapsPay].[Tc_Timecard_Deduction]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Tc_Timecard_Deduction (Timecard_Deduction_Id,
                                                                     Timecard_Header_Id,
                                                                     Deduction_Type_Id,
                                                                     Eor_Employee_Deduction_Id,
                                                                     Union_Contract_Deduction_Id,
                                                                     Batch_Deduction_Id,
                                                                     Eor_Employee_Garnishment_Id,
                                                                     Eor_Employee_Minor_Trust_Fund_Id,
                                                                     Client_Prod_Job_Num_Id,
                                                                     Deduction_Date,
                                                                     Amount,
                                                                     Amount_Calculated_On,
                                                                     Is_Not_Taken,
                                                                     Is_One_Time_Deduction,
                                                                     Is_Zero_Net,
                                                                     Calc_By,
                                                                     Calc_Rate,
                                                                     Pr_Vendor_Id,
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
                                                                     Note,
                                                                     Is_Deleted,
                                                                     Update_Count,
                                                                     Created_On,
                                                                     Updated_On,
                                                                     Updated_By,
                                                                     Is_Split)
    SELECT      dd.Timecard_Deduction_Id,
                dd.Timecard_Header_Id,
                dd.Deduction_Type_Id,
                dd.Eor_Employee_Deduction_Id,
                dd.Union_Contract_Deduction_Id,
                dd.Batch_Deduction_Id,
                dd.Eor_Employee_Garnishment_Id,
                dd.Eor_Employee_Minor_Trust_Fund_Id,
                dd.Client_Prod_Job_Num_Id,
                dd.Deduction_Date,
                dd.Amount,
                dd.Amount_Calculated_On,
                dd.Is_Not_Taken,
                dd.Is_One_Time_Deduction,
                dd.Is_Zero_Net,
                dd.Calc_By,
                dd.Calc_Rate,
                dd.Pr_Vendor_Id,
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
                dd.Note,
                dd.Is_Deleted,
                dd.Update_Count,
                dd.Created_On,
                dd.Updated_On,
                dd.Updated_By,
                dd.Is_Split
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Timecard_Deduction_Id = dd.Timecard_Deduction_Id
     WHERE      (   ISNULL(id.Timecard_Header_Id, 0) != ISNULL(dd.Timecard_Header_Id, 0)
               OR   ISNULL(id.Deduction_Type_Id, 0) != ISNULL(dd.Deduction_Type_Id, 0)
               OR   ISNULL(id.Eor_Employee_Deduction_Id, 0) != ISNULL(dd.Eor_Employee_Deduction_Id, 0)
               OR   ISNULL(id.Union_Contract_Deduction_Id, 0) != ISNULL(dd.Union_Contract_Deduction_Id, 0)
               OR   ISNULL(id.Batch_Deduction_Id, 0) != ISNULL(dd.Batch_Deduction_Id, 0)
               OR   ISNULL(id.Eor_Employee_Garnishment_Id, 0) != ISNULL(dd.Eor_Employee_Garnishment_Id, 0)
               OR   ISNULL(id.Eor_Employee_Minor_Trust_Fund_Id, 0) != ISNULL(dd.Eor_Employee_Minor_Trust_Fund_Id, 0)
               OR   ISNULL(id.Client_Prod_Job_Num_Id, 0) != ISNULL(dd.Client_Prod_Job_Num_Id, 0)
               OR   ISNULL(id.Deduction_Date, '') != ISNULL(dd.Deduction_Date, '')
               OR   ISNULL(id.Amount, 0) != ISNULL(dd.Amount, 0)
               OR   ISNULL(id.Amount_Calculated_On, 0) != ISNULL(dd.Amount_Calculated_On, 0)
               OR   ISNULL(id.Is_Not_Taken, 0) != ISNULL(dd.Is_Not_Taken, 0)
               OR   ISNULL(id.Is_One_Time_Deduction, 0) != ISNULL(dd.Is_One_Time_Deduction, 0)
               OR   ISNULL(id.Is_Zero_Net, 0) != ISNULL(dd.Is_Zero_Net, 0)
               OR   ISNULL(id.Calc_By, '') != ISNULL(dd.Calc_By, '')
               OR   ISNULL(id.Calc_Rate, 0) != ISNULL(dd.Calc_Rate, 0)
               OR   ISNULL(id.Pr_Vendor_Id, 0) != ISNULL(dd.Pr_Vendor_Id, 0)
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
               OR   ISNULL(id.Note, '') != ISNULL(dd.Note, '')
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
               OR   ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
               OR   ISNULL(id.Is_Split, 0) != ISNULL(dd.Is_Split, 0));
END;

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
