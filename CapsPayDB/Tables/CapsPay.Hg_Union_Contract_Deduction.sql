CREATE TABLE [CapsPay].[Hg_Union_Contract_Deduction]
(
[Union_Contract_Deduction_Id] [int] NOT NULL IDENTITY(659, 1) NOT FOR REPLICATION,
[Union_Contract_Id] [int] NULL,
[Deduction_Type_Id] [int] NULL,
[Is_Billable_Deduction] [bit] NULL CONSTRAINT [DF_Hg_Union_Contract_Deduction_Is_Billable_Deduction] DEFAULT ((0)),
[Is_Reduce_Pensionable_Wages] [bit] NULL CONSTRAINT [DF_Hg_Union_Contract_Deduction_Is_Reduce_Pensionable_Wages] DEFAULT ((0)),
[Is_Exclude_Vac] [bit] NULL CONSTRAINT [DF_Hg_Union_Contract_Deduction_Is_Exclude_Vac] DEFAULT ((0)),
[Is_Exclude_Hol] [bit] NULL CONSTRAINT [DF_Hg_Union_Contract_Deduction_Is_Exclude_Hol] DEFAULT ((0)),
[Calc_By] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Calc_On] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Calc_Rate] [decimal] (16, 6) NULL,
[Pay_Cycle] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Cap_Lifetime_Amt] [decimal] (16, 2) NULL CONSTRAINT [DF_Hg_Union_Contract_Deduction_Cap_Lifetime_Amt] DEFAULT ((0.00)),
[Cap_Ytd_Amt] [decimal] (16, 2) NULL CONSTRAINT [DF_Hg_Union_Contract_Deduction_Cap_Ytd_Amt] DEFAULT ((0.00)),
[Cap_Work_Period_Amt] [decimal] (16, 2) NULL CONSTRAINT [DF_Hg_Union_Contract_Deduction_Cap_Work_Period_Amt] DEFAULT ((0.00)),
[Cap_Month_Amt] [decimal] (16, 2) NULL CONSTRAINT [DF_Hg_Union_Contract_Deduction_Cap_Month_Amt] DEFAULT ((0.00)),
[Cap_Check_Amt] [decimal] (16, 2) NULL CONSTRAINT [DF_Hg_Union_Contract_Deduction_Cap_Check_Amt] DEFAULT ((0.00)),
[Pr_Vendor_Id] [int] NULL,
[Net_Check_Min] [decimal] (16, 2) NULL CONSTRAINT [DF_Hg_Union_Contract_Deduction_Net_Check_Min] DEFAULT ((0.00)),
[Inactive_Reason] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Priority] [smallint] NULL CONSTRAINT [DF_Hg_Union_Contract_Deduction_Priority] DEFAULT ((10)),
[Effective_Date] [datetime] NULL,
[Cap_Ytd_Catchup_Amt] [decimal] (16, 2) NULL CONSTRAINT [DF_Hg_Union_Contract_Deduction_Cap_Ytd_Catchup_Amt] DEFAULT ((0.00)),
[Is_Zero_Net] [bit] NULL CONSTRAINT [DF_Hg_Union_Contract_Deduction_Zero_Net] DEFAULT ((0)),
[Emp_Match_Pct] [decimal] (16, 4) NULL CONSTRAINT [DF_Hg_Union_Contract_Deduction_Emp_Match_Pct] DEFAULT ((0.0000)),
[Emp_Match_Amt] [decimal] (16, 2) NULL CONSTRAINT [DF_Hg_Union_Contract_Deduction_Emp_Match_Amt] DEFAULT ((0.00)),
[Is_Active] [bit] NULL CONSTRAINT [DF_Hg_Union_Contract_Deduction_Is_Active] DEFAULT ((1)),
[Created_On] [datetime] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Hg_Union_Contract_Deduction_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Hg_Union_Contract_Deduction_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Is_Calc_On_Presumed_Sal] [bit] NULL CONSTRAINT [DF_Hg_Union_Contract_Deduction_Is_Calc_On_Presumed_Sal] DEFAULT ((0))
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Hg_Union_Contract_Deduction] PRIMARY KEY CLUSTERED
(
	[Union_Contract_Deduction_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Hg_Union_Contract_Deduction]
ON [CapsPay].[Hg_Union_Contract_Deduction]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Hg_Union_Contract_Deduction
    (
        Union_Contract_Deduction_Id,
        Union_Contract_Id,
        Deduction_Type_Id,
        Is_Billable_Deduction,
        Is_Reduce_Pensionable_Wages,
        Is_Exclude_Vac,
        Is_Exclude_Hol,
        Calc_By,
        Calc_On,
        Calc_Rate,
        Pay_Cycle,
        Cap_Lifetime_Amt,
        Cap_Ytd_Amt,
        Cap_Work_Period_Amt,
        Cap_Month_Amt,
        Cap_Check_Amt,
        Pr_Vendor_Id,
        Net_Check_Min,
        Inactive_Reason,
        Priority,
        Effective_Date,
        Cap_Ytd_Catchup_Amt,
        Is_Zero_Net,
        Emp_Match_Pct,
        Emp_Match_Amt,
        Is_Active,
        Created_On,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By,
        Is_Calc_On_Presumed_Sal
    )
    SELECT dd.Union_Contract_Deduction_Id,
           dd.Union_Contract_Id,
           dd.Deduction_Type_Id,
           dd.Is_Billable_Deduction,
           dd.Is_Reduce_Pensionable_Wages,
           dd.Is_Exclude_Vac,
           dd.Is_Exclude_Hol,
           dd.Calc_By,
           dd.Calc_On,
           dd.Calc_Rate,
           dd.Pay_Cycle,
           dd.Cap_Lifetime_Amt,
           dd.Cap_Ytd_Amt,
           dd.Cap_Work_Period_Amt,
           dd.Cap_Month_Amt,
           dd.Cap_Check_Amt,
           dd.Pr_Vendor_Id,
           dd.Net_Check_Min,
           dd.Inactive_Reason,
           dd.Priority,
           dd.Effective_Date,
           dd.Cap_Ytd_Catchup_Amt,
           dd.Is_Zero_Net,
           dd.Emp_Match_Pct,
           dd.Emp_Match_Amt,
           dd.Is_Active,
           dd.Created_On,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By,
           dd.Is_Calc_On_Presumed_Sal
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Union_Contract_Deduction_Id = dd.Union_Contract_Deduction_Id
    WHERE (
              ISNULL(id.Union_Contract_Id, 0) != ISNULL(dd.Union_Contract_Id, 0)
              OR ISNULL(id.Deduction_Type_Id, 0) != ISNULL(dd.Deduction_Type_Id, 0)
              OR ISNULL(id.Is_Billable_Deduction, 0) != ISNULL(dd.Is_Billable_Deduction, 0)
              OR ISNULL(id.Is_Reduce_Pensionable_Wages, 0) != ISNULL(dd.Is_Reduce_Pensionable_Wages, 0)
              OR ISNULL(id.Is_Exclude_Vac, 0) != ISNULL(dd.Is_Exclude_Vac, 0)
              OR ISNULL(id.Is_Exclude_Hol, 0) != ISNULL(dd.Is_Exclude_Hol, 0)
              OR ISNULL(id.Calc_By, '') != ISNULL(dd.Calc_By, '')
              OR ISNULL(id.Calc_On, '') != ISNULL(dd.Calc_On, '')
              OR ISNULL(id.Calc_Rate, 0) != ISNULL(dd.Calc_Rate, 0)
              OR ISNULL(id.Pay_Cycle, '') != ISNULL(dd.Pay_Cycle, '')
              OR ISNULL(id.Cap_Lifetime_Amt, 0) != ISNULL(dd.Cap_Lifetime_Amt, 0)
              OR ISNULL(id.Cap_Ytd_Amt, 0) != ISNULL(dd.Cap_Ytd_Amt, 0)
              OR ISNULL(id.Cap_Work_Period_Amt, 0) != ISNULL(dd.Cap_Work_Period_Amt, 0)
              OR ISNULL(id.Cap_Month_Amt, 0) != ISNULL(dd.Cap_Month_Amt, 0)
              OR ISNULL(id.Cap_Check_Amt, 0) != ISNULL(dd.Cap_Check_Amt, 0)
              OR ISNULL(id.Pr_Vendor_Id, 0) != ISNULL(dd.Pr_Vendor_Id, 0)
              OR ISNULL(id.Net_Check_Min, 0) != ISNULL(dd.Net_Check_Min, 0)
              OR ISNULL(id.Inactive_Reason, '') != ISNULL(dd.Inactive_Reason, '')
              OR ISNULL(id.Priority, 0) != ISNULL(dd.Priority, 0)
              OR ISNULL(id.Effective_Date, '') != ISNULL(dd.Effective_Date, '')
              OR ISNULL(id.Cap_Ytd_Catchup_Amt, 0) != ISNULL(dd.Cap_Ytd_Catchup_Amt, 0)
              OR ISNULL(id.Is_Zero_Net, 0) != ISNULL(dd.Is_Zero_Net, 0)
              OR ISNULL(id.Emp_Match_Pct, 0) != ISNULL(dd.Emp_Match_Pct, 0)
              OR ISNULL(id.Emp_Match_Amt, 0) != ISNULL(dd.Emp_Match_Amt, 0)
              OR ISNULL(id.Is_Active, 0) != ISNULL(dd.Is_Active, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Is_Calc_On_Presumed_Sal, 0) != ISNULL(dd.Is_Calc_On_Presumed_Sal, 0)
          );
END;
GO
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Hg_Union_Contract_Deduction] )
--)
--GO
CREATE NONCLUSTERED INDEX [IX_Hg_Union_Contract_Deduction_Is_Active_Is_Deleted] ON [CapsPay].[Hg_Union_Contract_Deduction] ([Is_Active], [Is_Deleted]) INCLUDE ([Union_Contract_Id], [Deduction_Type_Id], [Is_Exclude_Vac], [Is_Exclude_Hol], [Calc_By], [Calc_On], [Calc_Rate], [Pay_Cycle], [Cap_Lifetime_Amt], [Cap_Ytd_Amt], [Cap_Work_Period_Amt], [Cap_Month_Amt], [Cap_Check_Amt], [Pr_Vendor_Id], [Net_Check_Min], [Inactive_Reason], [Priority], [Effective_Date], [Cap_Ytd_Catchup_Amt], [Is_Zero_Net], [Emp_Match_Pct], [Emp_Match_Amt]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Union_Contract_Deduction_Is_Deleted] ON [CapsPay].[Hg_Union_Contract_Deduction] ([Is_Deleted]) INCLUDE ([Deduction_Type_Id], [Effective_Date], [Pay_Cycle], [Union_Contract_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [ix_hg_union_contract_deduction_union_contract_id_deduction_type_id_effective_date_is_active_is_deleted] ON [CapsPay].[Hg_Union_Contract_Deduction] ([Union_Contract_Id], [Deduction_Type_Id], [Effective_Date], [Is_Active], [Is_Deleted]) INCLUDE ([Pay_Cycle]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [ix_hg_union_contract_deduction_union_contract_id_is_deleted] ON [CapsPay].[Hg_Union_Contract_Deduction] ([Union_Contract_Id], [Is_Deleted]) INCLUDE ([Deduction_Type_Id], [Effective_Date], [Pay_Cycle]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Union_Contract_Deduction_Deduction_Type_Id_Is_Active_Is_Deleted] ON [CapsPay].[Hg_Union_Contract_Deduction] ([Deduction_Type_Id], [Is_Active], [Is_Deleted])
GO
ALTER TABLE [CapsPay].[Hg_Union_Contract_Deduction] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Union_Contract_Deduction_Deduction_Type_Id_Pr_Deduction_Type] FOREIGN KEY ([Deduction_Type_Id]) REFERENCES [CapsPay].[Pr_Deduction_Type] ([Deduction_Type_Id])
GO
ALTER TABLE [CapsPay].[Hg_Union_Contract_Deduction] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Union_Contract_Deduction_Pr_Vendor_Id_Pr_Vendor] FOREIGN KEY ([Pr_Vendor_Id]) REFERENCES [CapsPay].[Pr_Vendor] ([Pr_Vendor_Id])
GO
ALTER TABLE [CapsPay].[Hg_Union_Contract_Deduction] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Union_Contract_Deduction_Union_Contract_Id_Hg_Union_Contract] FOREIGN KEY ([Union_Contract_Id]) REFERENCES [CapsPay].[Hg_Union_Contract] ([Union_Contract_Id])
GO
