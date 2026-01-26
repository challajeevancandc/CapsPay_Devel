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
[Is_AICP_401K] [BIT] NOT NULL CONSTRAINT [DF_Pr_Deduction_Type_Is_AICP_401K] DEFAULT((0)),
[Is_Active] [BIT] NOT NULL CONSTRAINT [DF_Pr_Deduction_Type_Is_Active] DEFAULT((1)),
[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Pr_Deduction_Type] PRIMARY KEY CLUSTERED 
(
	[Deduction_Type_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
WITH
(
SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Pr_Deduction_Type] )
)
GO
--ALTER TABLE [CapsPay].[Pr_Deduction_Type] ADD CONSTRAINT [PK_Pr_Deduction_Type] PRIMARY KEY CLUSTERED  ([Deduction_Type_Id]) ON [PRIMARY]
--GO
ALTER TABLE [CapsPay].[Pr_Deduction_Type] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Deduction_Type_Deduction_Class_Id_Pr_Deduction_Class] FOREIGN KEY ([Deduction_Class_Id]) REFERENCES [CapsPay].[Pr_Deduction_Class] ([Deduction_Class_Id])
GO
