CREATE TABLE [CapsPay].[Cf_Fee_Type]
(
[Fee_Type_Id] [int] NOT NULL IDENTITY(4675, 1) NOT FOR REPLICATION,
[Fee_Type] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Glacct_Id] [int] NULL,
[Is_Gl_Breakdown] [bit] NULL CONSTRAINT [DF_Cf_Fee_Type_Is_Gl_Breakdown] DEFAULT ((0)),
[Rate] [decimal] (16, 4) NULL,
[Category] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Rate_Type] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Fee_Employee_Type] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Overhead_Type_Id] [smallint] NULL,
[Overhead_Type_Cc_Id] [smallint] NULL,
[Overhead_Type_Uf_Id] [smallint] NULL,
[Contract_Id] [int] NULL,
[Union_Local_Id] [int] NULL,
[Is_Based_On_Wcomp] [bit] NULL CONSTRAINT [DF_Cf_Fee_Type_Is_Based_On_Wcomp] DEFAULT ((0)),
[Is_Exclude_Wcomp] [bit] NULL CONSTRAINT [DF_Cf_Fee_Type_Is_Exclude_Wcomp] DEFAULT ((0)),
[Is_Replace_Billing_Taxes] [bit] NULL CONSTRAINT [DF_Cf_Fee_Type_Is_Replace_Billing_Taxes] DEFAULT ((0)),
[Is_Based_On_Location] [bit] NULL CONSTRAINT [DF_Cf_Fee_Type_Is_Based_On_Location] DEFAULT ((0)),
[Is_Calc_On_Gross_Taxable] [bit] NULL CONSTRAINT [DF_Cf_Fee_Type_Is_Calc_On_Gross_Taxable] DEFAULT ((0)),
[Is_Calc_On_Gross_Nontaxable] [bit] NULL CONSTRAINT [DF_Cf_Fee_Type_Is_Calc_On_Gross_Nontaxable] DEFAULT ((0)),
[Is_Calc_On_Expense_Taxable] [bit] NULL CONSTRAINT [DF_Cf_Fee_Type_Is_Calc_On_Expense_Taxable] DEFAULT ((0)),
[Is_Calc_On_Expense_Nontaxable] [bit] NULL CONSTRAINT [DF_Cf_Fee_Type_Is_Calc_On_Expense_Nontaxable] DEFAULT ((0)),
[Is_Calc_On_Fringes] [bit] NULL CONSTRAINT [DF_Cf_Fee_Type_Is_Calc_On_Fringes] DEFAULT ((0)),
[Is_Calc_On_Wcomp] [bit] NULL CONSTRAINT [DF_Cf_Fee_Type_Is_Calc_On_Wcomp] DEFAULT ((0)),
[Is_Calc_On_Taxes] [bit] NULL CONSTRAINT [DF_Cf_Fee_Type_Is_Calc_On_Taxes] DEFAULT ((0)),
[Is_Calc_On_Invoice_Total] [bit] NULL CONSTRAINT [DF_Cf_Fee_Type_Is_Calc_On_Invoice_Total] DEFAULT ((0)),
[Is_Allow_For_Batch] [bit] NULL CONSTRAINT [DF_Cf_Fee_Type_Is_Allow_For_Batch] DEFAULT ((0)),
[Status] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_Cf_Fee_Type_Status] DEFAULT ('A'),
[Not_Before_Client_Total_Gross] [decimal] (16, 2) NULL,
[Not_Before_Client_Payroll_Weeks] [int] NULL,
[Not_Before_Pay_Date] [date] NULL,
[Min_Invoice_Amt] [decimal] (16, 2) NULL,
[Min_Person_Invoice_Amt] [decimal] (16, 2) NULL,
[Cap_Person_Invoice_Amt] [decimal] (16, 2) NULL,
[Min_Person_Day_Invoice_Amt] [decimal] (16, 2) NULL,
[Cap_Person_Day_Invoice_Amt] [decimal] (16, 2) NULL,
[Min_Person_Period_Invoice_Amt] [decimal] (16, 2) NULL,
[Cap_Person_Period_Invoice_Amt] [decimal] (16, 2) NULL,
[Cap_Total_Invoice_Amt] [decimal] (16, 2) NULL,
[Cap_Ytd_Limit_Amt] [decimal] (16, 2) NULL,
[Created_On] [datetime] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Cf_Fee_Type_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Cf_Fee_Type_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Debit_Glacct_Id] [int] NULL,
[Credit_Glacct_Id] [int] NULL,
[Caps_sw_rate] [decimal] (16, 6) NULL,
[Pai_sw_rate] [decimal] (16, 6) NULL,
[Rebate_Debit_Glacct_Id] [int] NULL,
[Rebate_Credit_Glacct_Id] [int] NULL,
[Tech_Fee_Rate] [decimal] (16, 4) NULL,
[Is_Tech_Fee] [bit] NOT NULL CONSTRAINT [DF_Cf_Fee_Type_Is_Tech_Fee] DEFAULT ((0)),
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
[Is_Send_To_AP] [bit] NOT NULL CONSTRAINT [DF_Cf_Fee_Type_Is_Send_To_AP] DEFAULT ((0)),
[Is_Send_To_AR] [bit] NOT NULL CONSTRAINT [DF_Cf_Fee_Type_Is_Send_To_AR] DEFAULT ((0))
 CONSTRAINT [PK_Cf_Fee_Type] PRIMARY KEY CLUSTERED 
(
	[Fee_Type_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cf_Fee_Type] )
--)
--GO
ALTER TABLE [CapsPay].[Cf_Fee_Type] WITH NOCHECK ADD CONSTRAINT [FK_Cf_Fee_Type_Contract_Id_Hg_Contract] FOREIGN KEY ([Contract_Id]) REFERENCES [CapsPay].[Hg_Contract] ([Contract_Id])
GO
ALTER TABLE [CapsPay].[Cf_Fee_Type] WITH NOCHECK ADD CONSTRAINT [FK_Cf_Fee_Type_Glacct_Id_Pr_Gl_Acct] FOREIGN KEY ([Glacct_Id]) REFERENCES [CapsPay].[Pr_Gl_Acct] ([Glacct_Id])
GO
ALTER TABLE [CapsPay].[Cf_Fee_Type] WITH NOCHECK ADD CONSTRAINT [FK_Cf_Fee_Type_Overhead_Type_Cc_Id_Cc_Overhead_Type] FOREIGN KEY ([Overhead_Type_Cc_Id]) REFERENCES [CapsPay].[Cc_Overhead_Type] ([Overhead_Type_Id])
GO
ALTER TABLE [CapsPay].[Cf_Fee_Type] WITH NOCHECK ADD CONSTRAINT [FK_Cf_Fee_Type_Overhead_Type_Id_Cc_Overhead_Type] FOREIGN KEY ([Overhead_Type_Id]) REFERENCES [CapsPay].[Cc_Overhead_Type] ([Overhead_Type_Id])
GO
ALTER TABLE [CapsPay].[Cf_Fee_Type] WITH NOCHECK ADD CONSTRAINT [FK_Cf_Fee_Type_Overhead_Type_Uf_Id_Cc_Overhead_Type] FOREIGN KEY ([Overhead_Type_Uf_Id]) REFERENCES [CapsPay].[Cc_Overhead_Type] ([Overhead_Type_Id])
GO
ALTER TABLE [CapsPay].[Cf_Fee_Type] WITH NOCHECK ADD CONSTRAINT [FK_Cf_Fee_Type_Union_Local_Id_Ax_Union_Local] FOREIGN KEY ([Union_Local_Id]) REFERENCES [CapsPay].[Ax_Union_Local] ([Union_Local_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Cf_Fee_Type]
ON [CapsPay].[Cf_Fee_Type]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Cf_Fee_Type
    (
        Fee_Type_Id,
        Fee_Type,
        Description,
        Glacct_Id,
        Is_Gl_Breakdown,
        Rate,
        Category,
        Rate_Type,
        Fee_Employee_Type,
        Overhead_Type_Id,
        Overhead_Type_Cc_Id,
        Overhead_Type_Uf_Id,
        Contract_Id,
        Union_Local_Id,
        Is_Based_On_Wcomp,
        Is_Exclude_Wcomp,
        Is_Replace_Billing_Taxes,
        Is_Based_On_Location,
        Is_Calc_On_Gross_Taxable,
        Is_Calc_On_Gross_Nontaxable,
        Is_Calc_On_Expense_Taxable,
        Is_Calc_On_Expense_Nontaxable,
        Is_Calc_On_Fringes,
        Is_Calc_On_Wcomp,
        Is_Calc_On_Taxes,
        Is_Calc_On_Invoice_Total,
        Is_Allow_For_Batch,
        Status,
        Not_Before_Client_Total_Gross,
        Not_Before_Client_Payroll_Weeks,
        Not_Before_Pay_Date,
        Min_Invoice_Amt,
        Min_Person_Invoice_Amt,
        Cap_Person_Invoice_Amt,
        Min_Person_Day_Invoice_Amt,
        Cap_Person_Day_Invoice_Amt,
        Min_Person_Period_Invoice_Amt,
        Cap_Person_Period_Invoice_Amt,
        Cap_Total_Invoice_Amt,
        Cap_Ytd_Limit_Amt,
        Created_On,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By,
        Debit_Glacct_Id,
        Credit_Glacct_Id,
        Caps_sw_rate,
        Pai_sw_rate,
        Rebate_Debit_Glacct_Id,
        Rebate_Credit_Glacct_Id,
        Tech_Fee_Rate,
        Is_Tech_Fee
    )
    SELECT dd.Fee_Type_Id,
           dd.Fee_Type,
           dd.Description,
           dd.Glacct_Id,
           dd.Is_Gl_Breakdown,
           dd.Rate,
           dd.Category,
           dd.Rate_Type,
           dd.Fee_Employee_Type,
           dd.Overhead_Type_Id,
           dd.Overhead_Type_Cc_Id,
           dd.Overhead_Type_Uf_Id,
           dd.Contract_Id,
           dd.Union_Local_Id,
           dd.Is_Based_On_Wcomp,
           dd.Is_Exclude_Wcomp,
           dd.Is_Replace_Billing_Taxes,
           dd.Is_Based_On_Location,
           dd.Is_Calc_On_Gross_Taxable,
           dd.Is_Calc_On_Gross_Nontaxable,
           dd.Is_Calc_On_Expense_Taxable,
           dd.Is_Calc_On_Expense_Nontaxable,
           dd.Is_Calc_On_Fringes,
           dd.Is_Calc_On_Wcomp,
           dd.Is_Calc_On_Taxes,
           dd.Is_Calc_On_Invoice_Total,
           dd.Is_Allow_For_Batch,
           dd.Status,
           dd.Not_Before_Client_Total_Gross,
           dd.Not_Before_Client_Payroll_Weeks,
           dd.Not_Before_Pay_Date,
           dd.Min_Invoice_Amt,
           dd.Min_Person_Invoice_Amt,
           dd.Cap_Person_Invoice_Amt,
           dd.Min_Person_Day_Invoice_Amt,
           dd.Cap_Person_Day_Invoice_Amt,
           dd.Min_Person_Period_Invoice_Amt,
           dd.Cap_Person_Period_Invoice_Amt,
           dd.Cap_Total_Invoice_Amt,
           dd.Cap_Ytd_Limit_Amt,
           dd.Created_On,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By,
           dd.Debit_Glacct_Id,
           dd.Credit_Glacct_Id,
           dd.Caps_sw_rate,
           dd.Pai_sw_rate,
           dd.Rebate_Debit_Glacct_Id,
           dd.Rebate_Credit_Glacct_Id,
           dd.Tech_Fee_Rate,
           dd.Is_Tech_Fee
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Fee_Type_Id = dd.Fee_Type_Id
    WHERE (
              ISNULL(id.Fee_Type, '') != ISNULL(dd.Fee_Type, '')
              OR ISNULL(id.Description, '') != ISNULL(dd.Description, '')
              OR ISNULL(id.Glacct_Id, 0) != ISNULL(dd.Glacct_Id, 0)
              OR ISNULL(id.Is_Gl_Breakdown, 0) != ISNULL(dd.Is_Gl_Breakdown, 0)
              OR ISNULL(id.Rate, 0) != ISNULL(dd.Rate, 0)
              OR ISNULL(id.Category, '') != ISNULL(dd.Category, '')
              OR ISNULL(id.Rate_Type, '') != ISNULL(dd.Rate_Type, '')
              OR ISNULL(id.Fee_Employee_Type, '') != ISNULL(dd.Fee_Employee_Type, '')
              OR ISNULL(id.Overhead_Type_Id, 0) != ISNULL(dd.Overhead_Type_Id, 0)
              OR ISNULL(id.Overhead_Type_Cc_Id, 0) != ISNULL(dd.Overhead_Type_Cc_Id, 0)
              OR ISNULL(id.Overhead_Type_Uf_Id, 0) != ISNULL(dd.Overhead_Type_Uf_Id, 0)
              OR ISNULL(id.Contract_Id, 0) != ISNULL(dd.Contract_Id, 0)
              OR ISNULL(id.Union_Local_Id, 0) != ISNULL(dd.Union_Local_Id, 0)
              OR ISNULL(id.Is_Based_On_Wcomp, 0) != ISNULL(dd.Is_Based_On_Wcomp, 0)
              OR ISNULL(id.Is_Exclude_Wcomp, 0) != ISNULL(dd.Is_Exclude_Wcomp, 0)
              OR ISNULL(id.Is_Replace_Billing_Taxes, 0) != ISNULL(dd.Is_Replace_Billing_Taxes, 0)
              OR ISNULL(id.Is_Based_On_Location, 0) != ISNULL(dd.Is_Based_On_Location, 0)
              OR ISNULL(id.Is_Calc_On_Gross_Taxable, 0) != ISNULL(dd.Is_Calc_On_Gross_Taxable, 0)
              OR ISNULL(id.Is_Calc_On_Gross_Nontaxable, 0) != ISNULL(dd.Is_Calc_On_Gross_Nontaxable, 0)
              OR ISNULL(id.Is_Calc_On_Expense_Taxable, 0) != ISNULL(dd.Is_Calc_On_Expense_Taxable, 0)
              OR ISNULL(id.Is_Calc_On_Expense_Nontaxable, 0) != ISNULL(dd.Is_Calc_On_Expense_Nontaxable, 0)
              OR ISNULL(id.Is_Calc_On_Fringes, 0) != ISNULL(dd.Is_Calc_On_Fringes, 0)
              OR ISNULL(id.Is_Calc_On_Wcomp, 0) != ISNULL(dd.Is_Calc_On_Wcomp, 0)
              OR ISNULL(id.Is_Calc_On_Taxes, 0) != ISNULL(dd.Is_Calc_On_Taxes, 0)
              OR ISNULL(id.Is_Calc_On_Invoice_Total, 0) != ISNULL(dd.Is_Calc_On_Invoice_Total, 0)
              OR ISNULL(id.Is_Allow_For_Batch, 0) != ISNULL(dd.Is_Allow_For_Batch, 0)
              OR ISNULL(id.Status, '') != ISNULL(dd.Status, '')
              OR ISNULL(id.Not_Before_Client_Total_Gross, 0) != ISNULL(dd.Not_Before_Client_Total_Gross, 0)
              OR ISNULL(id.Not_Before_Client_Payroll_Weeks, 0) != ISNULL(dd.Not_Before_Client_Payroll_Weeks, 0)
              OR ISNULL(id.Not_Before_Pay_Date, '') != ISNULL(dd.Not_Before_Pay_Date, '')
              OR ISNULL(id.Min_Invoice_Amt, 0) != ISNULL(dd.Min_Invoice_Amt, 0)
              OR ISNULL(id.Min_Person_Invoice_Amt, 0) != ISNULL(dd.Min_Person_Invoice_Amt, 0)
              OR ISNULL(id.Cap_Person_Invoice_Amt, 0) != ISNULL(dd.Cap_Person_Invoice_Amt, 0)
              OR ISNULL(id.Min_Person_Day_Invoice_Amt, 0) != ISNULL(dd.Min_Person_Day_Invoice_Amt, 0)
              OR ISNULL(id.Cap_Person_Day_Invoice_Amt, 0) != ISNULL(dd.Cap_Person_Day_Invoice_Amt, 0)
              OR ISNULL(id.Min_Person_Period_Invoice_Amt, 0) != ISNULL(dd.Min_Person_Period_Invoice_Amt, 0)
              OR ISNULL(id.Cap_Person_Period_Invoice_Amt, 0) != ISNULL(dd.Cap_Person_Period_Invoice_Amt, 0)
              OR ISNULL(id.Cap_Total_Invoice_Amt, 0) != ISNULL(dd.Cap_Total_Invoice_Amt, 0)
              OR ISNULL(id.Cap_Ytd_Limit_Amt, 0) != ISNULL(dd.Cap_Ytd_Limit_Amt, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Debit_Glacct_Id, 0) != ISNULL(dd.Debit_Glacct_Id, 0)
              OR ISNULL(id.Credit_Glacct_Id, 0) != ISNULL(dd.Credit_Glacct_Id, 0)
              OR ISNULL(id.Caps_sw_rate, 0) != ISNULL(dd.Caps_sw_rate, 0)
              OR ISNULL(id.Pai_sw_rate, 0) != ISNULL(dd.Pai_sw_rate, 0)
              OR ISNULL(id.Rebate_Debit_Glacct_Id, 0) != ISNULL(dd.Rebate_Debit_Glacct_Id, 0)
              OR ISNULL(id.Rebate_Credit_Glacct_Id, 0) != ISNULL(dd.Rebate_Credit_Glacct_Id, 0)
              OR ISNULL(id.Tech_Fee_Rate, 0) != ISNULL(dd.Tech_Fee_Rate, 0)
              OR ISNULL(id.Is_Tech_Fee, 0) != ISNULL(dd.Is_Tech_Fee, 0)
              
          );
END;
GO