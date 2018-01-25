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
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_Union_Contract_Deduction] ADD CONSTRAINT [PK_Hg_Union_Contract_Deduction] PRIMARY KEY CLUSTERED  ([Union_Contract_Deduction_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_Union_Contract_Deduction] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Union_Contract_Deduction_Deduction_Type_Id_Pr_Deduction_Type] FOREIGN KEY ([Deduction_Type_Id]) REFERENCES [CapsPay].[Pr_Deduction_Type] ([Deduction_Type_Id])
GO
ALTER TABLE [CapsPay].[Hg_Union_Contract_Deduction] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Union_Contract_Deduction_Pr_Vendor_Id_Pr_Vendor] FOREIGN KEY ([Pr_Vendor_Id]) REFERENCES [CapsPay].[Pr_Vendor] ([Pr_Vendor_Id])
GO
ALTER TABLE [CapsPay].[Hg_Union_Contract_Deduction] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Union_Contract_Deduction_Union_Contract_Id_Hg_Union_Contract] FOREIGN KEY ([Union_Contract_Id]) REFERENCES [CapsPay].[Hg_Union_Contract] ([Union_Contract_Id])
GO
