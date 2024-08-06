CREATE TABLE [CapsPay].[Tc_Expense]
(
[Timecard_Expense_Id] [bigint] NOT NULL IDENTITY(602297, 1) NOT FOR REPLICATION,
[Expense_Definition_Id] [smallint] NULL,
[Timecard_Header_Id] [bigint] NULL,
[Client_Prod_Job_Num_Id] [int] NULL,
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
[Expense_Date] [date] NULL CONSTRAINT [DF_Tc_Expense_Expense_Date] DEFAULT ('2009-04-01'),
[Expense_Rate] [decimal] (16, 6) NULL CONSTRAINT [DF_Tc_Expense_Expense_Rate] DEFAULT ((1.0000)),
[Location_Id] [smallint] NULL,
[Expense_Quantity] [decimal] (13, 4) NULL,
[Expense_Amount] [decimal] (13, 4) NULL,
[Is_Deleted] [smallint] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Temp_Id] [bigint] NULL,
[Expense_Location] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Project_Location_Id] [int] NULL,
[Is_Split] [bit] SPARSE NULL,
[Schedule_Occupation_Id] [int] NULL,
[Work_State] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Sort_Order] [int] NULL,
[Is_Multiple] [bit] NULL,
[Is_Usage] [bit] NULL,
[Is_Session] [bit] NULL,
[Scale] [decimal] (16, 4) NULL,
[Is_Vacation] [bit] NULL,
[Is_Holiday] [bit] NULL,
[Is_Misc] [bit] NULL,
[Is_Expense] [bit] NULL,
[Is_Taxable] [bit] NULL,
[Is_Compable] [bit] NULL,
[Is_Fringeable] [bit] NULL,
[Is_Commissionable] [bit] NULL,
[Is_Feesable] [bit] NULL,
[Rev_Mask] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Exp_Mask] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Rev_Mask_Corp] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Exp_Mask_Corp] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Supplemental_Pay] [bit] NULL,
[Pay_Type_Id] [int] NULL,
[is_worked_hours] [bit] NOT NULL CONSTRAINT [DF__Tc_Expens__is_wo__4855739B] DEFAULT ((0)),
[project_employee_expense_id] [int] NULL,
[Is_Nondiscretionary] [bit] NULL,
[Expense_Tracking_Id] Varchar(100) NULL
)
GO
ALTER TABLE [CapsPay].[Tc_Expense] ADD CONSTRAINT [PK_Tc_Expense] PRIMARY KEY CLUSTERED  ([Timecard_Expense_Id])
GO

SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Tc_Expense]
ON [CapsPay].[Tc_Expense]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Tc_Expense (Timecard_Expense_Id,
                                                          Expense_Definition_Id,
                                                          Timecard_Header_Id,
                                                          Client_Prod_Job_Num_Id,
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
                                                          Expense_Date,
                                                          Expense_Rate,
                                                          Location_Id,
                                                          Expense_Quantity,
                                                          Expense_Amount,
                                                          Is_Deleted,
                                                          Update_Count,
                                                          Updated_On,
                                                          Updated_By,
                                                          Temp_Id,
                                                          Expense_Location,
                                                          Project_Location_Id,
                                                          Is_Split,
                                                          Schedule_Occupation_Id,
                                                          Work_State,
                                                          Sort_Order,
                                                          Is_Multiple,
                                                          Is_Usage,
                                                          Is_Session,
                                                          Scale,
                                                          Is_Vacation,
                                                          Is_Holiday,
                                                          Is_Misc,
                                                          Is_Expense,
                                                          Is_Taxable,
                                                          Is_Compable,
                                                          Is_Fringeable,
                                                          Is_Commissionable,
                                                          Is_Feesable,
                                                          Rev_Mask,
                                                          Exp_Mask,
                                                          Rev_Mask_Corp,
                                                          Exp_Mask_Corp,
                                                          Is_Supplemental_Pay,
                                                          Pay_Type_Id,
                                                          is_worked_hours,
                                                          project_employee_expense_id,
                                                          Is_Nondiscretionary,
                                                          Expense_Tracking_Id)
    SELECT      dd.Timecard_Expense_Id,
                dd.Expense_Definition_Id,
                dd.Timecard_Header_Id,
                dd.Client_Prod_Job_Num_Id,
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
                dd.Expense_Date,
                dd.Expense_Rate,
                dd.Location_Id,
                dd.Expense_Quantity,
                dd.Expense_Amount,
                dd.Is_Deleted,
                dd.Update_Count,
                dd.Updated_On,
                dd.Updated_By,
                dd.Temp_Id,
                dd.Expense_Location,
                dd.Project_Location_Id,
                dd.Is_Split,
                dd.Schedule_Occupation_Id,
                dd.Work_State,
                dd.Sort_Order,
                dd.Is_Multiple,
                dd.Is_Usage,
                dd.Is_Session,
                dd.Scale,
                dd.Is_Vacation,
                dd.Is_Holiday,
                dd.Is_Misc,
                dd.Is_Expense,
                dd.Is_Taxable,
                dd.Is_Compable,
                dd.Is_Fringeable,
                dd.Is_Commissionable,
                dd.Is_Feesable,
                dd.Rev_Mask,
                dd.Exp_Mask,
                dd.Rev_Mask_Corp,
                dd.Exp_Mask_Corp,
                dd.Is_Supplemental_Pay,
                dd.Pay_Type_Id,
                dd.is_worked_hours,
                dd.project_employee_expense_id,
                dd.Is_Nondiscretionary,
                dd.Expense_Tracking_Id
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Timecard_Expense_Id = dd.Timecard_Expense_Id
     WHERE      (   ISNULL(id.Expense_Definition_Id, 0) != ISNULL(dd.Expense_Definition_Id, 0)
               OR   ISNULL(id.Timecard_Header_Id, 0) != ISNULL(dd.Timecard_Header_Id, 0)
               OR   ISNULL(id.Client_Prod_Job_Num_Id, 0) != ISNULL(dd.Client_Prod_Job_Num_Id, 0)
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
               OR   ISNULL(id.Expense_Date, '') != ISNULL(dd.Expense_Date, '')
               OR   ISNULL(id.Expense_Rate, 0) != ISNULL(dd.Expense_Rate, 0)
               OR   ISNULL(id.Location_Id, 0) != ISNULL(dd.Location_Id, 0)
               OR   ISNULL(id.Expense_Quantity, 0) != ISNULL(dd.Expense_Quantity, 0)
               OR   ISNULL(id.Expense_Amount, 0) != ISNULL(dd.Expense_Amount, 0)
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
               OR   ISNULL(id.Temp_Id, 0) != ISNULL(dd.Temp_Id, 0)
               OR   ISNULL(id.Expense_Location, '') != ISNULL(dd.Expense_Location, '')
               OR   ISNULL(id.Project_Location_Id, 0) != ISNULL(dd.Project_Location_Id, 0)
               OR   ISNULL(id.Is_Split, 0) != ISNULL(dd.Is_Split, 0)
               OR   ISNULL(id.Schedule_Occupation_Id, 0) != ISNULL(dd.Schedule_Occupation_Id, 0)
               OR   ISNULL(id.Work_State, '') != ISNULL(dd.Work_State, '')
               OR   ISNULL(id.Sort_Order, 0) != ISNULL(dd.Sort_Order, 0)
               OR   ISNULL(id.Is_Multiple, 0) != ISNULL(dd.Is_Multiple, 0)
               OR   ISNULL(id.Is_Usage, 0) != ISNULL(dd.Is_Usage, 0)
               OR   ISNULL(id.Is_Session, 0) != ISNULL(dd.Is_Session, 0)
               OR   ISNULL(id.Scale, 0) != ISNULL(dd.Scale, 0)
               OR   ISNULL(id.Is_Vacation, 0) != ISNULL(dd.Is_Vacation, 0)
               OR   ISNULL(id.Is_Holiday, 0) != ISNULL(dd.Is_Holiday, 0)
               OR   ISNULL(id.Is_Misc, 0) != ISNULL(dd.Is_Misc, 0)
               OR   ISNULL(id.Is_Expense, 0) != ISNULL(dd.Is_Expense, 0)
               OR   ISNULL(id.Is_Taxable, 0) != ISNULL(dd.Is_Taxable, 0)
               OR   ISNULL(id.Is_Compable, 0) != ISNULL(dd.Is_Compable, 0)
               OR   ISNULL(id.Is_Fringeable, 0) != ISNULL(dd.Is_Fringeable, 0)
               OR   ISNULL(id.Is_Commissionable, 0) != ISNULL(dd.Is_Commissionable, 0)
               OR   ISNULL(id.Is_Feesable, 0) != ISNULL(dd.Is_Feesable, 0)
               OR   ISNULL(id.Rev_Mask, '') != ISNULL(dd.Rev_Mask, '')
               OR   ISNULL(id.Exp_Mask, '') != ISNULL(dd.Exp_Mask, '')
               OR   ISNULL(id.Rev_Mask_Corp, '') != ISNULL(dd.Rev_Mask_Corp, '')
               OR   ISNULL(id.Exp_Mask_Corp, '') != ISNULL(dd.Exp_Mask_Corp, '')
               OR   ISNULL(id.Is_Supplemental_Pay, 0) != ISNULL(dd.Is_Supplemental_Pay, 0)
               OR   ISNULL(id.Pay_Type_Id, 0) != ISNULL(dd.Pay_Type_Id, 0)
               OR   ISNULL(id.is_worked_hours, 0) != ISNULL(dd.is_worked_hours, 0)
               OR   ISNULL(id.project_employee_expense_id, 0) != ISNULL(dd.project_employee_expense_id, 0)
               OR   ISNULL(id.Is_Nondiscretionary, 0) != ISNULL(dd.Is_Nondiscretionary, 0)
               OR   ISNULL(id.Expense_Tracking_Id, 0) != ISNULL(dd.Expense_Tracking_Id, 0));
END;

GO
CREATE NONCLUSTERED INDEX [IX_Tc_Expense_Expense_Definition_Id_Is_Deleted] ON [CapsPay].[Tc_Expense] (  Expense_Definition_Id ASC  , Is_Deleted ASC  )   INCLUDE ( Timecard_Header_Id )  WITH (  PAD_INDEX = OFF ,FILLFACTOR = 90   ,SORT_IN_TEMPDB = ON , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  ) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Expense_Expense_Date_Is_Deleted] ON [CapsPay].[Tc_Expense] ([Expense_Date], [Is_Deleted]) INCLUDE ([Client_Prod_Job_Num_Id], [Expense_Amount], [Expense_Definition_Id], [Expense_Quantity], [Expense_Rate], [Pay_Type_Id], [Timecard_Expense_Id], [Timecard_Header_Id], [Tk1_Val])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Expense_Is_Deleted] ON [CapsPay].[Tc_Expense] ([Is_Deleted]) INCLUDE ([Timecard_Header_Id], [Expense_Date], [Expense_Amount], [Schedule_Occupation_Id], [Is_Taxable], [Pay_Type_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Expense_Is_Deleted_Expense_Date] ON [CapsPay].[Tc_Expense] ([Is_Deleted], [Expense_Date]) INCLUDE ([Expense_Amount], [Expense_Definition_Id], [Expense_Quantity], [Expense_Rate], [Location_Id], [Timecard_Expense_Id], [Timecard_Header_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Expense_Is_Deleted_Is_Misc_Is_Taxable] ON [CapsPay].[Tc_Expense] ([Is_Deleted], [Is_Misc], [Is_Taxable]) INCLUDE ([Expense_Amount], [Expense_Definition_Id], [Is_Holiday], [Is_Vacation], [Pay_Type_Id], [Sort_Order], [Timecard_Header_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Expense_Is_Deleted_Project_Location_Id] ON [CapsPay].[Tc_Expense] ([Is_Deleted], [Project_Location_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Expense_Location_Id_Is_Deleted] ON [CapsPay].[Tc_Expense] ([Location_Id], [Is_Deleted]) INCLUDE ([Timecard_Header_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Expense_Timecard_Header_Id_Is_Deleted] ON [CapsPay].[Tc_Expense] ([Timecard_Header_Id], [Is_Deleted]) INCLUDE ([Client_Prod_Job_Num_Id], [Exp_Mask], [Exp_Mask_Corp], [Expense_Amount], [Updated_On], [Tk6_Val], [Tk7_Val], [Tk8_Val], [Tk9_Val], [Update_Count], [Updated_By], [Tk1_Val], [Tk10_Val], [Tk2_Val], [Tk3_Val], [Tk4_Val], [Tk5_Val], [Project_Location_Id], [Rev_Mask], [Rev_Mask_Corp], [Scale], [Schedule_Occupation_Id], [Sort_Order], [Is_Supplemental_Pay], [Is_Taxable], [Is_Usage], [Is_Vacation], [Location_Id], [Pay_Type_Id], [Is_Expense], [Is_Feesable], [Is_Fringeable], [Is_Holiday], [Is_Misc], [Is_Multiple], [Expense_Date], [Expense_Definition_Id], [Expense_Quantity], [Expense_Rate], [Is_Commissionable], [Is_Compable], [Expense_Location], [Work_State]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Expense_Timecard_Header_Id_Is_Deleted_Is_Compable] ON [CapsPay].[Tc_Expense] ([Timecard_Header_Id], [Is_Deleted], [Is_Compable]) INCLUDE ([Client_Prod_Job_Num_Id], [Exp_Mask], [Exp_Mask_Corp], [Expense_Amount], [Updated_On], [Tk6_Val], [Tk7_Val], [Tk8_Val], [Tk9_Val], [Update_Count], [Updated_By], [Tk1_Val], [Tk10_Val], [Tk2_Val], [Tk3_Val], [Tk4_Val], [Tk5_Val], [Project_Location_Id], [Rev_Mask], [Rev_Mask_Corp], [Scale], [Schedule_Occupation_Id], [Sort_Order], [Is_Supplemental_Pay], [Is_Taxable], [Is_Usage], [Is_Vacation], [Location_Id], [Pay_Type_Id], [Is_Expense], [Is_Feesable], [Is_Fringeable], [Is_Holiday], [Is_Misc], [Is_Multiple], [Expense_Date], [Expense_Definition_Id], [Expense_Quantity], [Expense_Rate], [Is_Commissionable], [Expense_Location]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX IX_Tc_Expense_Is_Deleted_Is_Compable ON [CapsPay].[Tc_Expense] ([Is_Deleted],[Is_Compable]) INCLUDE ([Expense_Definition_Id],[Timecard_Header_Id],[Client_Prod_Job_Num_Id],[Tk1_Val],[Tk2_Val],[Tk3_Val],[Tk4_Val],[Tk5_Val],[Tk6_Val],[Tk7_Val],[Tk8_Val],[Tk9_Val],[Tk10_Val],[Expense_Date],[Expense_Rate],[Location_Id],[Expense_Quantity],[Expense_Amount],[Project_Location_Id],[Schedule_Occupation_Id],[Scale],[Is_Expense])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Expense_Is_Deleted_project_employee_expense_id] ON [CapsPay].[Tc_Expense] ([Is_Deleted], [project_employee_expense_id]) INCLUDE ([Timecard_Header_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Expense_Is_Deleted_Is_Taxable_Expense_Date] ON [CapsPay].[Tc_Expense] ([Is_Deleted], [Is_Taxable],[Expense_Date]) INCLUDE ([Timecard_Header_Id], [Expense_Amount]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Expense_Is_Deleted_Is_Fringeable] ON [CapsPay].[Tc_Expense] ([Is_Deleted], [Is_Fringeable]) INCLUDE ([Schedule_Occupation_Id], [Timecard_Header_Id], [Work_State], [Pay_Type_Id], [Expense_Amount], [Expense_Date], [Expense_Quantity]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Expense_Is_Deleted_Pay_Type_Id] ON [CapsPay].[Tc_Expense] ([Is_Deleted], [Pay_Type_Id]) INCLUDE ([Timecard_Header_Id], [Expense_Date], [Expense_Amount], [Schedule_Occupation_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Tc_Expense] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Expense_Client_Prod_Job_Num_Id_Cl_Client_Prod_Job_Num] FOREIGN KEY ([Client_Prod_Job_Num_Id]) REFERENCES [CapsPay].[Cl_Client_Prod_Job_Num] ([Client_Prod_Job_Num_Id])
GO
ALTER TABLE [CapsPay].[Tc_Expense] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Expense_Expense_Definition_Id_As_Expense_Definition] FOREIGN KEY ([Expense_Definition_Id]) REFERENCES [CapsPay].[As_Expense_Definition] ([Expense_Definition_Id])
GO
ALTER TABLE [CapsPay].[Tc_Expense] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Expense_Location_Id_Su_Location] FOREIGN KEY ([Location_Id]) REFERENCES [CapsPay].[Su_Location] ([Location_Id])
GO
ALTER TABLE [CapsPay].[Tc_Expense] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Expense_Pay_Type_Id_Pr_Pay_Type] FOREIGN KEY ([Pay_Type_Id]) REFERENCES [CapsPay].[Pr_Pay_Type] ([Pay_Type_Id])
GO
ALTER TABLE [CapsPay].[Tc_Expense] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Expense_Project_Location_Id_Cl_Project_Location] FOREIGN KEY ([Project_Location_Id]) REFERENCES [CapsPay].[Cl_Project_Location] ([Project_Location_Id])
GO
ALTER TABLE [CapsPay].[Tc_Expense] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Expense_Timecard_Header_Id_Tc_Timecard_Header] FOREIGN KEY ([Timecard_Header_Id]) REFERENCES [CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Id])
GO
