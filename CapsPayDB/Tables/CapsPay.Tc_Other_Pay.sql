CREATE TABLE [CapsPay].[Tc_Other_Pay]
(
[Timecard_Other_Pay_Id] [int] NOT NULL IDENTITY(99823, 1) NOT FOR REPLICATION,
[Other_Pay_Definition_Id] [smallint] NULL,
[Timecard_Header_Id] [bigint] NULL,
[Timecard_Day_Id] [bigint] NULL,
[Other_Pay_Date] [date] NULL,
[Other_Pay_Rate] [decimal] (16, 6) NULL,
[Other_Pay_Quantity] [decimal] (13, 4) NULL,
[Other_Pay_Total_Gross] [decimal] (13, 2) NULL,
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
[Is_Deleted] [smallint] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Temp_Id] [bigint] NULL,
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
[is_worked_hours] [bit] NOT NULL CONSTRAINT [DF__Tc_Other___is_wo__4A3DBC0D] DEFAULT ((0)),
[Is_Nondiscretionary] [bit] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Tc_Other_Pay] ADD CONSTRAINT [PK_Tc_Other_Pay] PRIMARY KEY CLUSTERED  ([Timecard_Other_Pay_Id]) ON [PRIMARY]
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Tc_Other_Pay]
ON [CapsPay].[Tc_Other_Pay]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Tc_Other_Pay (Timecard_Other_Pay_Id,
                                                            Other_Pay_Definition_Id,
                                                            Timecard_Header_Id,
                                                            Timecard_Day_Id,
                                                            Other_Pay_Date,
                                                            Other_Pay_Rate,
                                                            Other_Pay_Quantity,
                                                            Other_Pay_Total_Gross,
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
                                                            Is_Deleted,
                                                            Update_Count,
                                                            Updated_On,
                                                            Updated_By,
                                                            Temp_Id,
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
                                                            Is_Nondiscretionary)
    SELECT      dd.Timecard_Other_Pay_Id,
                dd.Other_Pay_Definition_Id,
                dd.Timecard_Header_Id,
                dd.Timecard_Day_Id,
                dd.Other_Pay_Date,
                dd.Other_Pay_Rate,
                dd.Other_Pay_Quantity,
                dd.Other_Pay_Total_Gross,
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
                dd.Is_Deleted,
                dd.Update_Count,
                dd.Updated_On,
                dd.Updated_By,
                dd.Temp_Id,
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
                dd.Is_Nondiscretionary
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Timecard_Other_Pay_Id = dd.Timecard_Other_Pay_Id
     WHERE      (   ISNULL(id.Other_Pay_Definition_Id, 0) != ISNULL(dd.Other_Pay_Definition_Id, 0)
               OR   ISNULL(id.Timecard_Header_Id, 0) != ISNULL(dd.Timecard_Header_Id, 0)
               OR   ISNULL(id.Timecard_Day_Id, 0) != ISNULL(dd.Timecard_Day_Id, 0)
               OR   ISNULL(id.Other_Pay_Date, '') != ISNULL(dd.Other_Pay_Date, '')
               OR   ISNULL(id.Other_Pay_Rate, 0) != ISNULL(dd.Other_Pay_Rate, 0)
               OR   ISNULL(id.Other_Pay_Quantity, 0) != ISNULL(dd.Other_Pay_Quantity, 0)
               OR   ISNULL(id.Other_Pay_Total_Gross, 0) != ISNULL(dd.Other_Pay_Total_Gross, 0)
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
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
               OR   ISNULL(id.Temp_Id, 0) != ISNULL(dd.Temp_Id, 0)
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
               OR   ISNULL(id.Is_Nondiscretionary, 0) != ISNULL(dd.Is_Nondiscretionary, 0));
END;

GO

CREATE NONCLUSTERED INDEX ix_Tc_Other_Pay_Is_Deleted_Work_State ON CapsPay.Tc_Other_Pay ( Is_Deleted ASC  , Work_State ASC ) INCLUDE ( Other_Pay_Total_Gross , Timecard_Header_Id)  ON [PRIMARY] 
GO
CREATE NONCLUSTERED INDEX ix_Tc_Other_Pay_Is_Deleted_Is_Compable ON CapsPay.Tc_Other_Pay ( Is_Deleted ASC  , Is_Compable ASC )   INCLUDE ( Is_Expense , Other_Pay_Date , Other_Pay_Definition_Id , Other_Pay_Quantity , Other_Pay_Rate , Other_Pay_Total_Gross , Scale , Schedule_Occupation_Id , Timecard_Header_Id , Tk1_Val , Tk10_Val , Tk2_Val , Tk3_Val , Tk4_Val , Tk5_Val , Tk6_Val , Tk7_Val , Tk8_Val , Tk9_Val) ON [PRIMARY] 
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Other_Pay_Is_Deleted_Is_Fringeable] ON [CapsPay].[Tc_Other_Pay] (  Is_Deleted ASC  , Is_Fringeable ASC  )   INCLUDE ( Other_Pay_Total_Gross , Timecard_Header_Id )  WITH (  PAD_INDEX = OFF ,FILLFACTOR = 90   ,SORT_IN_TEMPDB = ON , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  ) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Other_Pay_Is_Deleted_is_misc_is_taxable] ON [CapsPay].[Tc_Other_Pay] ([Is_Deleted], [Is_Misc], [Is_Taxable]) INCLUDE ([Other_Pay_Definition_Id], [Other_Pay_Total_Gross], [Sort_Order], [Timecard_Header_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Other_Pay_Is_Deleted_Other_Pay_Date] ON [CapsPay].[Tc_Other_Pay] ([Is_Deleted], [Other_Pay_Date]) INCLUDE ([Other_Pay_Definition_Id], [Other_Pay_Quantity], [Other_Pay_Rate], [Other_Pay_Total_Gross], [Timecard_Header_Id], [Timecard_Other_Pay_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Other_Pay_Other_Pay_Definition_Id_Is_Deleted] ON [CapsPay].[Tc_Other_Pay] ([Other_Pay_Definition_Id], [Is_Deleted]) INCLUDE ([Exp_Mask], [Exp_Mask_Corp], [Is_Commissionable], [Is_Compable], [Tk9_Val], [Update_Count], [Updated_By], [Updated_On], [Tk3_Val], [Tk4_Val], [Tk5_Val], [Tk6_Val], [Tk7_Val], [Tk8_Val], [Sort_Order], [Timecard_Header_Id], [Timecard_Other_Pay_Id], [Tk1_Val], [Tk10_Val], [Tk2_Val], [Other_Pay_Rate], [Other_Pay_Total_Gross], [Pay_Type_Id], [Rev_Mask], [Rev_Mask_Corp], [Scale], [Is_Supplemental_Pay], [Is_Taxable], [Is_Usage], [Is_Vacation], [Other_Pay_Date], [Other_Pay_Quantity], [Is_Expense], [Is_Feesable], [Is_Fringeable], [Is_Holiday], [Is_Misc], [Is_Multiple]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Other_Pay_Timecard_Header_Id_Is_Deleted] ON [CapsPay].[Tc_Other_Pay] ([Timecard_Header_Id], [Is_Deleted]) INCLUDE ([Exp_Mask], [Exp_Mask_Corp], [Is_Commissionable], [Tk8_Val], [Tk9_Val], [Update_Count], [Updated_By], [Updated_On], [Tk2_Val], [Tk3_Val], [Tk4_Val], [Tk5_Val], [Tk6_Val], [Tk7_Val], [Rev_Mask_Corp], [Scale], [Schedule_Occupation_Id], [Sort_Order], [Tk1_Val], [Tk10_Val], [Other_Pay_Definition_Id], [Other_Pay_Quantity], [Other_Pay_Rate], [Other_Pay_Total_Gross], [Pay_Type_Id], [Rev_Mask], [Is_Multiple], [Is_Supplemental_Pay], [Is_Taxable], [Is_Usage], [Is_Vacation], [Other_Pay_Date], [Is_Compable], [Is_Expense], [Is_Feesable], [Is_Fringeable], [Is_Holiday], [Is_Misc], [Work_State]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Other_Pay_Is_Deleted] ON [CapsPay].[Tc_Other_Pay] ([Is_Deleted]) INCLUDE ([Tk1_Val], [Other_Pay_Definition_Id], [Other_Pay_Quantity], [Other_Pay_Rate], [Pay_Type_Id], [Timecard_Header_Id], [Work_State], [Other_Pay_Date], [Other_Pay_Total_Gross]) WITH(SORT_IN_TEMPDB=ON,ONLINE=ON) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Tc_Other_Pay] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Other_Pay_Other_Pay_Definition_Id_As_Other_Pay_Definition] FOREIGN KEY ([Other_Pay_Definition_Id]) REFERENCES [CapsPay].[As_Other_Pay_Definition] ([Other_Pay_Definition_Id])
GO
ALTER TABLE [CapsPay].[Tc_Other_Pay] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Other_Pay_Pay_Type_Id_Pr_Pay_Type] FOREIGN KEY ([Pay_Type_Id]) REFERENCES [CapsPay].[Pr_Pay_Type] ([Pay_Type_Id])
GO
ALTER TABLE [CapsPay].[Tc_Other_Pay] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Other_Pay_Timecard_Day_Id_Tc_Timecard_Day] FOREIGN KEY ([Timecard_Day_Id]) REFERENCES [CapsPay].[Tc_Timecard_Day] ([Timecard_Day_Id])
GO
ALTER TABLE [CapsPay].[Tc_Other_Pay] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Other_Pay_Timecard_Header_Id_Tc_Timecard_Header] FOREIGN KEY ([Timecard_Header_Id]) REFERENCES [CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Id])
GO
