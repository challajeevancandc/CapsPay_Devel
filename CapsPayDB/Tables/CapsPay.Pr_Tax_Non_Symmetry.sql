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
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Pr_Tax_Non_Symmetry]
ON [CapsPay].[Pr_Tax_Non_Symmetry]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Pr_Tax_Non_Symmetry
    (
        Tax_Non_Symmetry_Id,
        Tax_Type_Id,
        Tax_Type_To_Replace_Id,
        Eor_Id,
        Is_All_Employee_Types_Except_Corps,
        Employee_Type_Id,
        Effective_Date,
        Calc_On,
        Calc_By,
        Is_Flat,
        Is_Eor_Tax,
        Is_Billing_Tax,
        Is_Exclude_Client,
        Tax_Rate,
        Wage_Min_D,
        Wage_Min_W,
        Wage_Min_Bw,
        Wage_Min_Sm,
        Wage_Min_M,
        Wage_Min_Q,
        Wage_Min_Sa,
        Wage_Min_A,
        Wage_Base_D,
        Wage_Base_W,
        Wage_Base_Bw,
        Wage_Base_Sm,
        Wage_Base_M,
        Wage_Base_Q,
        Wage_Base_Sa,
        Wage_Base_A,
        Is_Based_On_Location,
        Is_Credit_Fwt,
        Is_Replace_Other_Local_Tax,
        Country,
        State,
        Wcomp_Type_Code,
        Exclude_Wcomp_Type_Code,
        Is_Active,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By,
        Is_Head_Tax,
        Is_Allow_EOR_Opt_Out,
        is_based_on_worked_hours,
        Flat_Cap_D,
        Flat_Cap_W,
        Flat_Cap_Bw,
        Flat_Cap_Sm,
        Flat_Cap_M,
        Flat_Cap_Q,
        Flat_Cap_Sa,
        Flat_Cap_A,
        Is_Tax_Relief,
        Tax_Relief_Effective_Date,
        Tax_Relief_Rate,
        Is_Calc_On_HF,
        Is_Tax_Incentive_Only,
        Is_Calc_On_Exepense,
        Is_Calc_On_Invoice_Amount
    )
    SELECT dd.Tax_Non_Symmetry_Id,
           dd.Tax_Type_Id,
           dd.Tax_Type_To_Replace_Id,
           dd.Eor_Id,
           dd.Is_All_Employee_Types_Except_Corps,
           dd.Employee_Type_Id,
           dd.Effective_Date,
           dd.Calc_On,
           dd.Calc_By,
           dd.Is_Flat,
           dd.Is_Eor_Tax,
           dd.Is_Billing_Tax,
           dd.Is_Exclude_Client,
           dd.Tax_Rate,
           dd.Wage_Min_D,
           dd.Wage_Min_W,
           dd.Wage_Min_Bw,
           dd.Wage_Min_Sm,
           dd.Wage_Min_M,
           dd.Wage_Min_Q,
           dd.Wage_Min_Sa,
           dd.Wage_Min_A,
           dd.Wage_Base_D,
           dd.Wage_Base_W,
           dd.Wage_Base_Bw,
           dd.Wage_Base_Sm,
           dd.Wage_Base_M,
           dd.Wage_Base_Q,
           dd.Wage_Base_Sa,
           dd.Wage_Base_A,
           dd.Is_Based_On_Location,
           dd.Is_Credit_Fwt,
           dd.Is_Replace_Other_Local_Tax,
           dd.Country,
           dd.State,
           dd.Wcomp_Type_Code,
           dd.Exclude_Wcomp_Type_Code,
           dd.Is_Active,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By,
           dd.Is_Head_Tax,
           dd.Is_Allow_EOR_Opt_Out,
           dd.is_based_on_worked_hours,
           dd.Flat_Cap_D,
           dd.Flat_Cap_W,
           dd.Flat_Cap_Bw,
           dd.Flat_Cap_Sm,
           dd.Flat_Cap_M,
           dd.Flat_Cap_Q,
           dd.Flat_Cap_Sa,
           dd.Flat_Cap_A,
           dd.Is_Tax_Relief,
           dd.Tax_Relief_Effective_Date,
           dd.Tax_Relief_Rate,
           dd.Is_Calc_On_HF,
           dd.Is_Tax_Incentive_Only,
           dd.Is_Calc_On_Exepense,
           dd.Is_Calc_On_Invoice_Amount
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Tax_Non_Symmetry_Id = dd.Tax_Non_Symmetry_Id
    WHERE (
              ISNULL(id.Tax_Type_Id, 0) != ISNULL(dd.Tax_Type_Id, 0)
              OR ISNULL(id.Tax_Type_To_Replace_Id, 0) != ISNULL(dd.Tax_Type_To_Replace_Id, 0)
              OR ISNULL(id.Eor_Id, 0) != ISNULL(dd.Eor_Id, 0)
              OR ISNULL(id.Is_All_Employee_Types_Except_Corps, 0) != ISNULL(dd.Is_All_Employee_Types_Except_Corps, 0)
              OR ISNULL(id.Employee_Type_Id, 0) != ISNULL(dd.Employee_Type_Id, 0)
              OR ISNULL(id.Effective_Date, '') != ISNULL(dd.Effective_Date, '')
              OR ISNULL(id.Calc_On, '') != ISNULL(dd.Calc_On, '')
              OR ISNULL(id.Calc_By, '') != ISNULL(dd.Calc_By, '')
              OR ISNULL(id.Is_Flat, 0) != ISNULL(dd.Is_Flat, 0)
              OR ISNULL(id.Is_Eor_Tax, 0) != ISNULL(dd.Is_Eor_Tax, 0)
              OR ISNULL(id.Is_Billing_Tax, 0) != ISNULL(dd.Is_Billing_Tax, 0)
              OR ISNULL(id.Is_Exclude_Client, 0) != ISNULL(dd.Is_Exclude_Client, 0)
              OR ISNULL(id.Tax_Rate, 0) != ISNULL(dd.Tax_Rate, 0)
              OR ISNULL(id.Wage_Min_D, 0) != ISNULL(dd.Wage_Min_D, 0)
              OR ISNULL(id.Wage_Min_W, 0) != ISNULL(dd.Wage_Min_W, 0)
              OR ISNULL(id.Wage_Min_Bw, 0) != ISNULL(dd.Wage_Min_Bw, 0)
              OR ISNULL(id.Wage_Min_Sm, 0) != ISNULL(dd.Wage_Min_Sm, 0)
              OR ISNULL(id.Wage_Min_M, 0) != ISNULL(dd.Wage_Min_M, 0)
              OR ISNULL(id.Wage_Min_Q, 0) != ISNULL(dd.Wage_Min_Q, 0)
              OR ISNULL(id.Wage_Min_Sa, 0) != ISNULL(dd.Wage_Min_Sa, 0)
              OR ISNULL(id.Wage_Min_A, 0) != ISNULL(dd.Wage_Min_A, 0)
              OR ISNULL(id.Wage_Base_D, 0) != ISNULL(dd.Wage_Base_D, 0)
              OR ISNULL(id.Wage_Base_W, 0) != ISNULL(dd.Wage_Base_W, 0)
              OR ISNULL(id.Wage_Base_Bw, 0) != ISNULL(dd.Wage_Base_Bw, 0)
              OR ISNULL(id.Wage_Base_Sm, 0) != ISNULL(dd.Wage_Base_Sm, 0)
              OR ISNULL(id.Wage_Base_M, 0) != ISNULL(dd.Wage_Base_M, 0)
              OR ISNULL(id.Wage_Base_Q, 0) != ISNULL(dd.Wage_Base_Q, 0)
              OR ISNULL(id.Wage_Base_Sa, 0) != ISNULL(dd.Wage_Base_Sa, 0)
              OR ISNULL(id.Wage_Base_A, 0) != ISNULL(dd.Wage_Base_A, 0)
              OR ISNULL(id.Is_Based_On_Location, 0) != ISNULL(dd.Is_Based_On_Location, 0)
              OR ISNULL(id.Is_Credit_Fwt, 0) != ISNULL(dd.Is_Credit_Fwt, 0)
              OR ISNULL(id.Is_Replace_Other_Local_Tax, 0) != ISNULL(dd.Is_Replace_Other_Local_Tax, 0)
              OR ISNULL(id.Country, '') != ISNULL(dd.Country, '')
              OR ISNULL(id.State, '') != ISNULL(dd.State, '')
              OR ISNULL(id.Wcomp_Type_Code, '') != ISNULL(dd.Wcomp_Type_Code, '')
              OR ISNULL(id.Exclude_Wcomp_Type_Code, '') != ISNULL(dd.Exclude_Wcomp_Type_Code, '')
              OR ISNULL(id.Is_Active, 0) != ISNULL(dd.Is_Active, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Is_Head_Tax, 0) != ISNULL(dd.Is_Head_Tax, 0)
              OR ISNULL(id.Is_Allow_EOR_Opt_Out, 0) != ISNULL(dd.Is_Allow_EOR_Opt_Out, 0)
              OR ISNULL(id.is_based_on_worked_hours, 0) != ISNULL(dd.is_based_on_worked_hours, 0)
              OR ISNULL(id.Flat_Cap_D, 0) != ISNULL(dd.Flat_Cap_D, 0)
              OR ISNULL(id.Flat_Cap_W, 0) != ISNULL(dd.Flat_Cap_W, 0)
              OR ISNULL(id.Flat_Cap_Bw, 0) != ISNULL(dd.Flat_Cap_Bw, 0)
              OR ISNULL(id.Flat_Cap_Sm, 0) != ISNULL(dd.Flat_Cap_Sm, 0)
              OR ISNULL(id.Flat_Cap_M, 0) != ISNULL(dd.Flat_Cap_M, 0)
              OR ISNULL(id.Flat_Cap_Q, 0) != ISNULL(dd.Flat_Cap_Q, 0)
              OR ISNULL(id.Flat_Cap_Sa, 0) != ISNULL(dd.Flat_Cap_Sa, 0)
              OR ISNULL(id.Flat_Cap_A, 0) != ISNULL(dd.Flat_Cap_A, 0)
              OR ISNULL(id.Is_Tax_Relief, 0) != ISNULL(dd.Is_Tax_Relief, 0)
              OR ISNULL(id.Tax_Relief_Effective_Date, '') != ISNULL(dd.Tax_Relief_Effective_Date, '')
              OR ISNULL(id.Tax_Relief_Rate, 0) != ISNULL(dd.Tax_Relief_Rate, 0)
              OR ISNULL(id.Is_Calc_On_HF, 0) != ISNULL(dd.Is_Calc_On_HF, 0)
              OR ISNULL(id.Is_Tax_Incentive_Only, 0) != ISNULL(dd.Is_Tax_Incentive_Only, 0)
              OR ISNULL(id.Is_Calc_On_Exepense, 0) != ISNULL(dd.Is_Calc_On_Exepense, 0)
              OR ISNULL(id.Is_Calc_On_Invoice_Amount, 0) != ISNULL(dd.Is_Calc_On_Invoice_Amount, 0)
          );
END;
GO