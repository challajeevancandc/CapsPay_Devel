-- Columns

CREATE TABLE [CapsPay].[Pr_Tax_Non_Symmetry]
(
[Tax_Non_Symmetry_Id] [smallint] NOT NULL IDENTITY(54, 1) NOT FOR REPLICATION,
[Tax_Type_Id] [int] NULL,
[Tax_Type_To_Replace_Id] [int] NULL,
[Eor_Id] [tinyint] NULL,
[Is_All_Employee_Types_Except_Corps] [bit] NULL CONSTRAINT [DF_Pr_Tax_Non_Symmetry_Is_All_Employee_Types_Except_Corps] DEFAULT ((0)),
[Employee_Type_Id] [smallint] NULL,
[Effective_Date] [date] NULL,
[Calc_On] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Calc_By] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Flat] [bit] NULL CONSTRAINT [DF_Pr_Tax_Non_Symmetry_Is_Flat] DEFAULT ((0)),
[Is_Eor_Tax] [bit] NULL CONSTRAINT [DF_Pr_Tax_Non_Symmetry_Is_Eor_Tax] DEFAULT ((0)),
[Is_Billing_Tax] [bit] NULL CONSTRAINT [DF_Pr_Tax_Non_Symmetry_Is_Billing_Tax] DEFAULT ((0)),
[Is_Exclude_Client] [bit] NULL CONSTRAINT [DF_Pr_Tax_Non_Symmetry_Is_Exclude_Client] DEFAULT ((0)),
[Tax_Rate] [decimal] (16, 6) NULL CONSTRAINT [DF_Pr_Tax_Non_Symmetry_Tax_Rate] DEFAULT ((0.000000)),
[Wage_Min_D] [decimal] (9, 2) NULL CONSTRAINT [DF_Pr_Tax_Non_Symmetry_Wage_Min_D] DEFAULT ((0.00)),
[Wage_Min_W] [decimal] (9, 2) NULL CONSTRAINT [DF_Pr_Tax_Non_Symmetry_Wage_Min_W] DEFAULT ((0.00)),
[Wage_Min_Bw] [decimal] (9, 2) NULL CONSTRAINT [DF_Pr_Tax_Non_Symmetry_Wage_Min_Bw] DEFAULT ((0.00)),
[Wage_Min_Sm] [decimal] (9, 2) NULL CONSTRAINT [DF_Pr_Tax_Non_Symmetry_Wage_Min_Sm] DEFAULT ((0.00)),
[Wage_Min_M] [decimal] (9, 2) NULL CONSTRAINT [DF_Pr_Tax_Non_Symmetry_Wage_Min_M] DEFAULT ((0.00)),
[Wage_Min_Q] [decimal] (9, 2) NULL CONSTRAINT [DF_Pr_Tax_Non_Symmetry_Wage_Min_Q] DEFAULT ((0.00)),
[Wage_Min_Sa] [decimal] (9, 2) NULL CONSTRAINT [DF_Pr_Tax_Non_Symmetry_Wage_Min_Sa] DEFAULT ((0.00)),
[Wage_Min_A] [decimal] (9, 2) NULL CONSTRAINT [DF_Pr_Tax_Non_Symmetry_Wage_Min_A] DEFAULT ((0.00)),
[Wage_Base_D] [decimal] (9, 2) NULL CONSTRAINT [DF_Pr_Tax_Non_Symmetry_Wage_Base_D] DEFAULT ((0.00)),
[Wage_Base_W] [decimal] (9, 2) NULL CONSTRAINT [DF_Pr_Tax_Non_Symmetry_Wage_Base_W] DEFAULT ((0.00)),
[Wage_Base_Bw] [decimal] (9, 2) NULL CONSTRAINT [DF_Pr_Tax_Non_Symmetry_Wage_Base_Bw] DEFAULT ((0.00)),
[Wage_Base_Sm] [decimal] (9, 2) NULL CONSTRAINT [DF_Pr_Tax_Non_Symmetry_Wage_Base_Sm] DEFAULT ((0.00)),
[Wage_Base_M] [decimal] (9, 2) NULL CONSTRAINT [DF_Pr_Tax_Non_Symmetry_Wage_Base_M] DEFAULT ((0.00)),
[Wage_Base_Q] [decimal] (9, 2) NULL CONSTRAINT [DF_Pr_Tax_Non_Symmetry_Wage_Base_Q] DEFAULT ((0.00)),
[Wage_Base_Sa] [decimal] (9, 2) NULL CONSTRAINT [DF_Pr_Tax_Non_Symmetry_Wage_Base_Sa] DEFAULT ((0.00)),
[Wage_Base_A] [decimal] (9, 2) NULL CONSTRAINT [DF_Pr_Tax_Non_Symmetry_Wage_Base_A] DEFAULT ((0.00)),
[Is_Based_On_Location] [bit] NULL CONSTRAINT [DF_Pr_Tax_Non_Symmetry_Is_Based_On_Location] DEFAULT ((0)),
[Is_Credit_Fwt] [bit] NULL CONSTRAINT [DF_Pr_Tax_Non_Symmetry_Is_Credit_Fwt] DEFAULT ((0)),
[Is_Replace_Other_Local_Tax] [bit] NULL CONSTRAINT [DF_Pr_Tax_Non_Symmetry_Is_Replace_Other_Local_Tax] DEFAULT ((0)),
[Country] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Wcomp_Type_Code] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Exclude_Wcomp_Type_Code] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Active] [bit] NULL CONSTRAINT [DF_Pr_Tax_Non_Symmetry_Is_Active] DEFAULT ((1)),
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Is_Head_Tax] [bit] NOT NULL CONSTRAINT [DF__Pr_Tax_No__Is_He__17282C5B] DEFAULT ((0)),
[Is_Allow_EOR_Opt_Out] [bit] NOT NULL CONSTRAINT [DF__Pr_Tax_No__Is_Al__181C5094] DEFAULT ((0)),
[is_based_on_worked_hours] [bit] NOT NULL CONSTRAINT [DF__Pr_Tax_No__is_ba__466D2B29] DEFAULT ((0)),
[Flat_Cap_D] [decimal] (9, 2) NOT NULL CONSTRAINT [DF__Pr_Tax_No__Flat___2E60976E] DEFAULT ((0.00)),
[Flat_Cap_W] [decimal] (9, 2) NOT NULL CONSTRAINT [DF__Pr_Tax_No__Flat___2F54BBA7] DEFAULT ((0.00)),
[Flat_Cap_Bw] [decimal] (9, 2) NOT NULL CONSTRAINT [DF__Pr_Tax_No__Flat___3048DFE0] DEFAULT ((0.00)),
[Flat_Cap_Sm] [decimal] (9, 2) NOT NULL CONSTRAINT [DF__Pr_Tax_No__Flat___313D0419] DEFAULT ((0.00)),
[Flat_Cap_M] [decimal] (9, 2) NOT NULL CONSTRAINT [DF__Pr_Tax_No__Flat___32312852] DEFAULT ((0.00)),
[Flat_Cap_Q] [decimal] (9, 2) NOT NULL CONSTRAINT [DF__Pr_Tax_No__Flat___33254C8B] DEFAULT ((0.00)),
[Flat_Cap_Sa] [decimal] (9, 2) NOT NULL CONSTRAINT [DF__Pr_Tax_No__Flat___341970C4] DEFAULT ((0.00)),
[Flat_Cap_A] [decimal] (9, 2) NOT NULL CONSTRAINT [DF__Pr_Tax_No__Flat___350D94FD] DEFAULT ((0.00)),
[Is_Tax_Relief] [bit] NULL CONSTRAINT [DF_Pr_Tax_Non_Symmetry_Is_Tax_Relief] DEFAULT ((0)),
[Tax_Relief_Effective_Date] [date] NULL,
[Tax_Relief_Rate] [decimal] (16, 6) NULL CONSTRAINT [DF_Pr_Tax_Non_Symmetry_Tax_Relief_Rate] DEFAULT ((0.00)),
[Is_Calc_On_HF] [bit] NULL CONSTRAINT [DF_Pr_Tax_Non_Symmetry_Is_Calc_On_HF] DEFAULT ((0)),
[Is_Tax_Incentive_Only] [bit] NULL CONSTRAINT [DF_Pr_Tax_Non_Symmetry_Is_Tax_Incentive_Only] DEFAULT ((0)),
[Is_Calc_On_Exepense] [BIT] NULL CONSTRAINT [DF_Pr_Tax_Non_Symmetry_Is_Calc_On_Exepense] DEFAULT ((0)),
[Is_Calc_On_Invoice_Amount] [BIT] NULL CONSTRAINT [DF_Pr_Tax_Non_Symmetry_Is_Calc_On_Invoice_Amount] DEFAULT ((0))
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Pr_Tax_Non_Symmetry] PRIMARY KEY CLUSTERED
(
	[Tax_Non_Symmetry_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Pr_Tax_Non_Symmetry])
--)
-- Foreign Keys

ALTER TABLE [CapsPay].[Pr_Tax_Non_Symmetry] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Tax_Non_Symmetry_Employee_Type_Id_Aa_Employee_Type] FOREIGN KEY ([Employee_Type_Id]) REFERENCES [CapsPay].[Aa_Employee_Type] ([Employee_Type_Id])
GO
ALTER TABLE [CapsPay].[Pr_Tax_Non_Symmetry] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Tax_Non_Symmetry_Eor_Id_Aa_Eor] FOREIGN KEY ([Eor_Id]) REFERENCES [CapsPay].[Aa_Eor] ([Eor_Id])
GO
ALTER TABLE [CapsPay].[Pr_Tax_Non_Symmetry] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Tax_Non_Symmetry_Tax_Type_Id_Pr_Tax_Type] FOREIGN KEY ([Tax_Type_Id]) REFERENCES [CapsPay].[Pr_Tax_Type] ([Tax_Type_Id])
GO
ALTER TABLE [CapsPay].[Pr_Tax_Non_Symmetry] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Tax_Non_Symmetry_Tax_Type_To_Replace_Id_Pr_Tax_Type] FOREIGN KEY ([Tax_Type_To_Replace_Id]) REFERENCES [CapsPay].[Pr_Tax_Type] ([Tax_Type_Id])
GO
