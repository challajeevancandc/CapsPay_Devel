CREATE TABLE [CapsPay].[Pr_Deduction_Type]
(
[Deduction_Type_Id] [int] NOT NULL IDENTITY(1276, 1) NOT FOR REPLICATION,
[Deduction_Class_Id] [tinyint] NULL,
[Deduction_Type] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Short_Description] [varchar] (16) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Calc_By] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Calc_On] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Calc_Rate] [decimal] (16, 6) NULL,
[Gl_Acct] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Cap_Lifetime_Amt] [decimal] (16, 2) NULL CONSTRAINT [DF_Pr_Deduction_Type_Cap_Lifetime_Amt] DEFAULT ((0.00)),
[Cap_Ytd_Amt] [decimal] (16, 2) NULL CONSTRAINT [DF_Pr_Deduction_Type_Cap_Ytd_Amt] DEFAULT ((0.00)),
[Cap_Work_Period_Amt] [decimal] (16, 2) NULL CONSTRAINT [DF_Pr_Deduction_Type_Cap_Work_Period_Amt] DEFAULT ((0.00)),
[Cap_Month_Amt] [decimal] (16, 2) NULL CONSTRAINT [DF_Pr_Deduction_Type_Cap_Month_Amt] DEFAULT ((0.00)),
[Cap_Check_Amt] [decimal] (16, 2) NULL CONSTRAINT [DF_Pr_Deduction_Type_Cap_Check_Amt] DEFAULT ((0.00)),
[Is_Union_Deduction] [bit] NULL CONSTRAINT [DF_Pr_Deduction_Type_Is_Union_Deduction] DEFAULT ((0)),
[Is_Allow_For_Batch] [bit] NULL CONSTRAINT [DF_Pr_Deduction_Type_Is_Allow_For_Batch] DEFAULT ((0)),
[Is_Allow_For_Tc] [bit] NULL CONSTRAINT [DF_Pr_Deduction_Type_Is_Allow_For_Tc] DEFAULT ((0)),
[Is_Billable_Deduction] [bit] NULL CONSTRAINT [DF_Pr_Deduction_Type_Is_Billable_Deduction] DEFAULT ((0)),
[Is_Dga_Ee_Pension] [bit] NULL CONSTRAINT [DF_Pr_Deduction_Type_Is_Dga_Ee_Pension] DEFAULT ((0)),
[Deduction_Limit] [decimal] (16, 2) NULL CONSTRAINT [DF_Pr_Deduction_Type_Deduction_Limit] DEFAULT ((0.00)),
[Created_On] [datetime] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Pr_Deduction_Type_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Pr_Deduction_Type_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[W2_Code] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Restrict_To_Client] [bit] NULL,
[Gl_Acct_Debit] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Gl_Acct_Credit] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Send_To_AP] [bit] NOT NULL CONSTRAINT [Pr_Deduction_Type_Is_Send_To_AP] DEFAULT ((1)),
[Is_Agent_Fee] [bit] NULL CONSTRAINT [DF_Pr_Deduction_Type_Is_Agent_Fee] DEFAULT ((0)),
[Is_401k_Deduction] [bit] NULL CONSTRAINT [DF_Pr_Deduction_Type_Is_401k_Deduction] DEFAULT ((0)),
[Is_AICP_401K] [BIT] NOT NULL CONSTRAINT [DF_Pr_Deduction_Type_Is_AICP_401K] DEFAULT((0))
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Pr_Deduction_Type] PRIMARY KEY CLUSTERED 
(
	[Deduction_Type_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Pr_Deduction_Type] )
--)
--GO
--ALTER TABLE [CapsPay].[Pr_Deduction_Type] ADD CONSTRAINT [PK_Pr_Deduction_Type] PRIMARY KEY CLUSTERED  ([Deduction_Type_Id]) ON [PRIMARY]
--GO
ALTER TABLE [CapsPay].[Pr_Deduction_Type] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Deduction_Type_Deduction_Class_Id_Pr_Deduction_Class] FOREIGN KEY ([Deduction_Class_Id]) REFERENCES [CapsPay].[Pr_Deduction_Class] ([Deduction_Class_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Pr_Deduction_Type]
ON [CapsPay].[Pr_Deduction_Type]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Pr_Deduction_Type
    (
        Deduction_Type_Id,
        Deduction_Class_Id,
        Deduction_Type,
        Description,
        Short_Description,
        Calc_By,
        Calc_On,
        Calc_Rate,
        Gl_Acct,
        Cap_Lifetime_Amt,
        Cap_Ytd_Amt,
        Cap_Work_Period_Amt,
        Cap_Month_Amt,
        Cap_Check_Amt,
        Is_Union_Deduction,
        Is_Allow_For_Batch,
        Is_Allow_For_Tc,
        Is_Billable_Deduction,
        Is_Dga_Ee_Pension,
        Deduction_Limit,
        Created_On,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By,
        W2_Code,
        Is_Restrict_To_Client,
        Gl_Acct_Debit,
        Gl_Acct_Credit,
        Is_Send_To_AP,
        Is_Agent_Fee,
        Is_401k_Deduction,
        Is_AICP_401K
    )
    SELECT dd.Deduction_Type_Id,
           dd.Deduction_Class_Id,
           dd.Deduction_Type,
           dd.Description,
           dd.Short_Description,
           dd.Calc_By,
           dd.Calc_On,
           dd.Calc_Rate,
           dd.Gl_Acct,
           dd.Cap_Lifetime_Amt,
           dd.Cap_Ytd_Amt,
           dd.Cap_Work_Period_Amt,
           dd.Cap_Month_Amt,
           dd.Cap_Check_Amt,
           dd.Is_Union_Deduction,
           dd.Is_Allow_For_Batch,
           dd.Is_Allow_For_Tc,
           dd.Is_Billable_Deduction,
           dd.Is_Dga_Ee_Pension,
           dd.Deduction_Limit,
           dd.Created_On,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By,
           dd.W2_Code,
           dd.Is_Restrict_To_Client,
           dd.Gl_Acct_Debit,
           dd.Gl_Acct_Credit,
           dd.Is_Send_To_AP,
           dd.Is_Agent_Fee,
           dd.Is_401k_Deduction,
           dd.Is_AICP_401K
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Deduction_Type_Id = dd.Deduction_Type_Id
    WHERE (
              ISNULL(id.Deduction_Class_Id, 0) != ISNULL(dd.Deduction_Class_Id, 0)
              OR ISNULL(id.Deduction_Type, '') != ISNULL(dd.Deduction_Type, '')
              OR ISNULL(id.Description, '') != ISNULL(dd.Description, '')
              OR ISNULL(id.Short_Description, '') != ISNULL(dd.Short_Description, '')
              OR ISNULL(id.Calc_By, '') != ISNULL(dd.Calc_By, '')
              OR ISNULL(id.Calc_On, '') != ISNULL(dd.Calc_On, '')
              OR ISNULL(id.Calc_Rate, 0) != ISNULL(dd.Calc_Rate, 0)
              OR ISNULL(id.Gl_Acct, '') != ISNULL(dd.Gl_Acct, '')
              OR ISNULL(id.Cap_Lifetime_Amt, 0) != ISNULL(dd.Cap_Lifetime_Amt, 0)
              OR ISNULL(id.Cap_Ytd_Amt, 0) != ISNULL(dd.Cap_Ytd_Amt, 0)
              OR ISNULL(id.Cap_Work_Period_Amt, 0) != ISNULL(dd.Cap_Work_Period_Amt, 0)
              OR ISNULL(id.Cap_Month_Amt, 0) != ISNULL(dd.Cap_Month_Amt, 0)
              OR ISNULL(id.Cap_Check_Amt, 0) != ISNULL(dd.Cap_Check_Amt, 0)
              OR ISNULL(id.Is_Union_Deduction, 0) != ISNULL(dd.Is_Union_Deduction, 0)
              OR ISNULL(id.Is_Allow_For_Batch, 0) != ISNULL(dd.Is_Allow_For_Batch, 0)
              OR ISNULL(id.Is_Allow_For_Tc, 0) != ISNULL(dd.Is_Allow_For_Tc, 0)
              OR ISNULL(id.Is_Billable_Deduction, 0) != ISNULL(dd.Is_Billable_Deduction, 0)
              OR ISNULL(id.Is_Dga_Ee_Pension, 0) != ISNULL(dd.Is_Dga_Ee_Pension, 0)
              OR ISNULL(id.Deduction_Limit, 0) != ISNULL(dd.Deduction_Limit, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.W2_Code, '') != ISNULL(dd.W2_Code, '')
              OR ISNULL(id.Is_Restrict_To_Client, 0) != ISNULL(dd.Is_Restrict_To_Client, 0)
              OR ISNULL(id.Gl_Acct_Debit, '') != ISNULL(dd.Gl_Acct_Debit, '')
              OR ISNULL(id.Gl_Acct_Credit, '') != ISNULL(dd.Gl_Acct_Credit, '')
              OR ISNULL(id.Is_Send_To_AP, 0) != ISNULL(dd.Is_Send_To_AP, 0)
              OR ISNULL(id.Is_Agent_Fee, 0) != ISNULL(dd.Is_Agent_Fee, 0)
              OR ISNULL(id.Is_401k_Deduction, 0) != ISNULL(dd.Is_401k_Deduction, 0)
              OR ISNULL(id.Is_AICP_401K, 0) != ISNULL(dd.Is_AICP_401K, 0)
          );
END;

GO