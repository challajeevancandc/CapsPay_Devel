CREATE TABLE [CapsPay].[Tc_Timecard_Billing_Tax]
(
[Timecard_Billing_Tax_Id] [bigint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Timecard_Header_Id] [bigint] NULL,
[Tax_Type_Id] [int] SPARSE NULL,
[Schedule_Occupation_Id] [int] NULL,
[Work_Date] [date] NULL,
[Work_State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Flat] [bit] NULL CONSTRAINT [DF_Tc_Timecard_Billing_Tax_Is_Flat] DEFAULT ((0)),
[Amount_Billed_On] [decimal] (18, 2) NULL,
[Taxable_Amount] [decimal] (18, 2) NULL,
[Tax_Rate] [decimal] (16, 6) NULL,
[Calc_By] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Amount] [decimal] (18, 2) NULL,
[Description] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Country] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_Tc_Timecard_Billing_Tax_Country] DEFAULT ('US'),
[State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Client_Prod_Job_Num_Id] [int] SPARSE NULL,
[Tk1_Val_Fringe] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk1_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS SPARSE NULL,
[Tk2_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk3_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk4_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk5_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk6_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk7_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk8_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk9_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk10_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk_Work_State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tax_Type] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [smallint] NULL CONSTRAINT [DF_Tc_Timecard_Billing_Tax_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Tc_Timecard_Billing_Tax_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NOT NULL CONSTRAINT [DF_Tc_Timecard_Billing_Tax_Updated_On] DEFAULT (((1990)-(1))-(1)),
[Updated_By] [int] NULL,
[Temp_Id] [bigint] NULL,
[Is_Tax_Relief] [bit] NULL CONSTRAINT [DF_Tc_Timecard_Billing_Tax_Is_Tax_Relief] DEFAULT ((0)),
 CONSTRAINT [PK_Tc_Timecard_Billing_Tax] PRIMARY KEY NONCLUSTERED 
( [Timecard_Billing_Tax_Id] ASC,[Updated_On] ASC )WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [Partition_By_Year_PS]([Updated_On])
GO
CREATE UNIQUE CLUSTERED INDEX [ClusteredIndex_on_Partition_By_Year_PS_Tc_Timecard_Billing_Tax_Updated_On] ON [CapsPay].[Tc_Timecard_Billing_Tax] ([Updated_On] ASC, [Timecard_Billing_Tax_Id] ASC )WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [Partition_By_Year_PS]([Updated_On])
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Billing_Tax_Is_Deleted] ON [CapsPay].[Tc_Timecard_Billing_Tax] ([Is_Deleted]) INCLUDE ([Amount], [Amount_Billed_On], [Tax_Type_Id], [Taxable_Amount], [Timecard_Header_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Billing_Tax_Timecard_Header_Id_Is_Deleted] ON [CapsPay].[Tc_Timecard_Billing_Tax] ([Timecard_Header_Id], [Is_Deleted]) INCLUDE ([Amount], [Amount_Billed_On], [Calc_By], [Client_Prod_Job_Num_Id], [Country], [Created_On], [Description], [Is_Flat], [Schedule_Occupation_Id], [State], [Tax_Rate], [Tax_Type_Id], [Taxable_Amount], [Temp_Id], [Timecard_Billing_Tax_Id], [Tk_Work_State], [Tk1_Val], [Tk1_Val_Fringe], [Tk10_Val], [Tk2_Val], [Tk3_Val], [Tk4_Val], [Tk5_Val], [Tk6_Val], [Tk7_Val], [Tk8_Val], [Tk9_Val], [Update_Count], [Updated_By], [Updated_On], [Work_Date], [Work_State]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Billing_Tax_Timecard_Header_Id_Tk1_Val_Is_Deleted] ON [CapsPay].[Tc_Timecard_Billing_Tax] ([Timecard_Header_Id], [Tk1_Val], [Is_Deleted]) INCLUDE ([Description], [Schedule_Occupation_Id], [Tax_Type], [Tax_Type_Id], [Timecard_Billing_Tax_Id], [Work_Date], [Work_State]) ON [PRIMARY]
GO

ALTER TABLE [CapsPay].[Tc_Timecard_Billing_Tax] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Billing_Tax_Timecard_Header_Id_Tc_Timecard_Header] FOREIGN KEY ([Timecard_Header_Id]) REFERENCES [CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Id])
GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Tc_Timecard_Billing_Tax]
ON [CapsPay].[Tc_Timecard_Billing_Tax]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Tc_Timecard_Billing_Tax (Timecard_Billing_Tax_Id,
                                                                       Timecard_Header_Id,
                                                                       Tax_Type_Id,
                                                                       Schedule_Occupation_Id,
                                                                       Work_Date,
                                                                       Work_State,
                                                                       Is_Flat,
                                                                       Amount_Billed_On,
                                                                       Taxable_Amount,
                                                                       Tax_Rate,
                                                                       Calc_By,
                                                                       Amount,
                                                                       Description,
                                                                       Country,
                                                                       State,
                                                                       Client_Prod_Job_Num_Id,
                                                                       Tk1_Val_Fringe,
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
                                                                       Tk_Work_State,
                                                                       Tax_Type,
                                                                       Is_Deleted,
                                                                       Update_Count,
                                                                       Created_On,
                                                                       Updated_On,
                                                                       Updated_By,
                                                                       Temp_Id,
                                                                       Is_Tax_Relief)
    SELECT      dd.Timecard_Billing_Tax_Id,
                dd.Timecard_Header_Id,
                dd.Tax_Type_Id,
                dd.Schedule_Occupation_Id,
                dd.Work_Date,
                dd.Work_State,
                dd.Is_Flat,
                dd.Amount_Billed_On,
                dd.Taxable_Amount,
                dd.Tax_Rate,
                dd.Calc_By,
                dd.Amount,
                dd.Description,
                dd.Country,
                dd.State,
                dd.Client_Prod_Job_Num_Id,
                dd.Tk1_Val_Fringe,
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
                dd.Tk_Work_State,
                dd.Tax_Type,
                dd.Is_Deleted,
                dd.Update_Count,
                dd.Created_On,
                dd.Updated_On,
                dd.Updated_By,
                dd.Temp_Id,
                dd.Is_Tax_Relief
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Timecard_Billing_Tax_Id = dd.Timecard_Billing_Tax_Id
     WHERE      (   ISNULL(id.Timecard_Header_Id, 0) != ISNULL(dd.Timecard_Header_Id, 0)
               OR   ISNULL(id.Tax_Type_Id, 0) != ISNULL(dd.Tax_Type_Id, 0)
               OR   ISNULL(id.Schedule_Occupation_Id, 0) != ISNULL(dd.Schedule_Occupation_Id, 0)
               OR   ISNULL(id.Work_Date, '') != ISNULL(dd.Work_Date, '')
               OR   ISNULL(id.Work_State, '') != ISNULL(dd.Work_State, '')
               OR   ISNULL(id.Is_Flat, 0) != ISNULL(dd.Is_Flat, 0)
               OR   ISNULL(id.Amount_Billed_On, 0) != ISNULL(dd.Amount_Billed_On, 0)
               OR   ISNULL(id.Taxable_Amount, 0) != ISNULL(dd.Taxable_Amount, 0)
               OR   ISNULL(id.Tax_Rate, 0) != ISNULL(dd.Tax_Rate, 0)
               OR   ISNULL(id.Calc_By, '') != ISNULL(dd.Calc_By, '')
               OR   ISNULL(id.Amount, 0) != ISNULL(dd.Amount, 0)
               OR   ISNULL(id.Description, '') != ISNULL(dd.Description, '')
               OR   ISNULL(id.Country, '') != ISNULL(dd.Country, '')
               OR   ISNULL(id.State, '') != ISNULL(dd.State, '')
               OR   ISNULL(id.Client_Prod_Job_Num_Id, 0) != ISNULL(dd.Client_Prod_Job_Num_Id, 0)
               OR   ISNULL(id.Tk1_Val_Fringe, '') != ISNULL(dd.Tk1_Val_Fringe, '')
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
               OR   ISNULL(id.Tk_Work_State, '') != ISNULL(dd.Tk_Work_State, '')
               OR   ISNULL(id.Tax_Type, '') != ISNULL(dd.Tax_Type, '')
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
               OR   ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
               OR   ISNULL(id.Temp_Id, 0) != ISNULL(dd.Temp_Id, 0)
               OR   ISNULL(id.Is_Tax_Relief, 0) != ISNULL(dd.Is_Tax_Relief, 0));
END;

GO

