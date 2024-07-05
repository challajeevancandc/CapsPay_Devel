CREATE TABLE [CapsPay].[Ps_Deduction]
(
[Ps_Deduction_Id] [bigint] NOT NULL IDENTITY(97155, 1) NOT FOR REPLICATION,
[Pay_Sheet_Id] [bigint] NULL,
[Eor_Employee_Garnishment_Id] [int] NULL,
[Eor_Employee_Minor_Trust_Fund_Id] [int] NULL,
[Deduction_Date] [date] NULL,
[Amount] [decimal] (18, 2) NULL,
[Calc_By] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Amount_Calculated_On] [decimal] (18, 2) NULL,
[Is_Not_Taken] [bit] NULL CONSTRAINT [DF_Ps_Deduction_Is_Not_Taken] DEFAULT ((0)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Ps_Deduction_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Ps_Deduction_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Work_Period] [int] NULL,
[Ps_Deduction_Adjustment_From_Id] [bigint] NULL
) ON [PRIMARY]
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Ps_Deduction]
ON [CapsPay].[Ps_Deduction]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Ps_Deduction
    (
        Ps_Deduction_Id,
        Pay_Sheet_Id,
        Eor_Employee_Garnishment_Id,
        Eor_Employee_Minor_Trust_Fund_Id,
        Deduction_Date,
        Amount,
        Calc_By,
        Amount_Calculated_On,
        Is_Not_Taken,
        Is_Deleted,
        Update_Count,
        Created_On,
        Updated_On,
        Updated_By,
        Work_Period,
        Ps_Deduction_Adjustment_From_Id
    )
    SELECT dd.Ps_Deduction_Id,
           dd.Pay_Sheet_Id,
           dd.Eor_Employee_Garnishment_Id,
           dd.Eor_Employee_Minor_Trust_Fund_Id,
           dd.Deduction_Date,
           dd.Amount,
           dd.Calc_By,
           dd.Amount_Calculated_On,
           dd.Is_Not_Taken,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Created_On,
           dd.Updated_On,
           dd.Updated_By,
           dd.Work_Period,
           dd.Ps_Deduction_Adjustment_From_Id
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Ps_Deduction_Id = dd.Ps_Deduction_Id
    WHERE (
              ISNULL(id.Pay_Sheet_Id, 0) != ISNULL(dd.Pay_Sheet_Id, 0)
              OR ISNULL(id.Eor_Employee_Garnishment_Id, 0) != ISNULL(dd.Eor_Employee_Garnishment_Id, 0)
              OR ISNULL(id.Eor_Employee_Minor_Trust_Fund_Id, 0) != ISNULL(dd.Eor_Employee_Minor_Trust_Fund_Id, 0)
              OR ISNULL(id.Deduction_Date, '') != ISNULL(dd.Deduction_Date, '')
              OR ISNULL(id.Amount, 0) != ISNULL(dd.Amount, 0)
              OR ISNULL(id.Calc_By, '') != ISNULL(dd.Calc_By, '')
              OR ISNULL(id.Amount_Calculated_On, 0) != ISNULL(dd.Amount_Calculated_On, 0)
              OR ISNULL(id.Is_Not_Taken, 0) != ISNULL(dd.Is_Not_Taken, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Work_Period, 0) != ISNULL(dd.Work_Period, 0)
              OR ISNULL(id.Ps_Deduction_Adjustment_From_Id, 0) != ISNULL(dd.Ps_Deduction_Adjustment_From_Id, 0)
          );
END;
GO
ALTER TABLE [CapsPay].[Ps_Deduction] ADD CONSTRAINT [PK_Ps_Deduction] PRIMARY KEY CLUSTERED  ([Ps_Deduction_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Deduction_Eor_Employee_Garnishment_Id_Eor_Employee_Minor_Trust_Fund_Id_Is_Deleted] ON [CapsPay].[Ps_Deduction] ([Eor_Employee_Garnishment_Id], [Eor_Employee_Minor_Trust_Fund_Id], [Is_Deleted], [Pay_Sheet_Id], [Amount]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Deduction_Eor_Employee_Minor_Trust_Fund_Id] ON [CapsPay].[Ps_Deduction] ([Eor_Employee_Minor_Trust_Fund_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Deduction_Eor_Employee_Minor_Trust_Fund_Id_Is_Deleted] ON [CapsPay].[Ps_Deduction] ([Eor_Employee_Minor_Trust_Fund_Id], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Deduction_Is_Deleted_Amount] ON [CapsPay].[Ps_Deduction] ([Is_Deleted], [Amount]) INCLUDE ([Eor_Employee_Minor_Trust_Fund_Id], [Pay_Sheet_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Deduction_Is_Deleted_Eor_Employee_Minor_Trust_Fund_Id_Amount] ON [CapsPay].[Ps_Deduction] ([Is_Deleted], [Eor_Employee_Minor_Trust_Fund_Id], [Amount]) INCLUDE ([Pay_Sheet_Id], [Ps_Deduction_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Deduction_Pay_Sheet_Id_Is_Deleted] ON [CapsPay].[Ps_Deduction] ([Pay_Sheet_Id], [Is_Deleted]) INCLUDE ([Amount], [Amount_Calculated_On], [Calc_By], [Deduction_Date], [Eor_Employee_Garnishment_Id], [Eor_Employee_Minor_Trust_Fund_Id], [Work_Period]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Deduction_Pay_Sheet_Id_Is_Deleted_Amount] ON [CapsPay].[Ps_Deduction] ([Pay_Sheet_Id], [Is_Deleted], [Amount]) INCLUDE ([Eor_Employee_Minor_Trust_Fund_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Deduction_Pay_Sheet_Id_Is_Deleted_Eor_Employee_Minor_Trust_Fund_Id_Amount] ON [CapsPay].[Ps_Deduction] ([Pay_Sheet_Id], [Is_Deleted], [Eor_Employee_Minor_Trust_Fund_Id], [Amount]) INCLUDE ([Ps_Deduction_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Ps_Deduction_Is_Deleted] ON [CapsPay].[Ps_Deduction] ([Is_Deleted]) INCLUDE ([Pay_Sheet_Id], [Eor_Employee_Garnishment_Id], [Amount_Calculated_On], [Amount], [Eor_Employee_Minor_Trust_Fund_Id], [Ps_Deduction_Adjustment_From_Id]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Ps_Deduction] WITH NOCHECK ADD CONSTRAINT [FK_Ps_Deduction_Eor_Employee_Garnishment_Id_Eo_Eor_Employee_Garnishment] FOREIGN KEY ([Eor_Employee_Garnishment_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee_Garnishment] ([Eor_Employee_Garnishment_Id])
GO
ALTER TABLE [CapsPay].[Ps_Deduction] WITH NOCHECK ADD CONSTRAINT [FK_Ps_Deduction_Eor_Employee_Minor_Trust_Fund_Id_Eo_Eor_Employee_Minor_Trust_Fund] FOREIGN KEY ([Eor_Employee_Minor_Trust_Fund_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee_Minor_Trust_Fund] ([Eor_Employee_Minor_Trust_Fund_Id])
GO
ALTER TABLE [CapsPay].[Ps_Deduction] WITH NOCHECK ADD CONSTRAINT [FK_Ps_Deduction_Pay_Sheet_Id_Ps_Pay_Sheet] FOREIGN KEY ([Pay_Sheet_Id]) REFERENCES [CapsPay].[Ps_Pay_Sheet] ([Pay_Sheet_Id])
GO
