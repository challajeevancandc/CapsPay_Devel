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
