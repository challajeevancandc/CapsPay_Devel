CREATE TABLE [CapsPay].[Pr_Pay_Type]
(
[Pay_Type_Id] [int] NOT NULL IDENTITY(2530, 1) NOT FOR REPLICATION,
[Pay_Type] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Sort_Order] [smallint] NULL CONSTRAINT [DF_Pr_Pay_Type_Sort_Order] DEFAULT ((0)),
[Is_Multiple] [bit] NULL,
[Is_Usage] [bit] NULL,
[Is_Other_Pay] [bit] NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Other_Pay] DEFAULT ((0)),
[Scale] [decimal] (16, 4) NULL CONSTRAINT [DF_Pr_Pay_Type_Scale] DEFAULT ((1.0000)),
[Is_Vacation] [bit] NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Vacation] DEFAULT ((0)),
[Is_Holiday] [bit] NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Holiday] DEFAULT ((0)),
[Is_Misc] [bit] NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Misc] DEFAULT ((0)),
[Is_Expense] [bit] NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Expense] DEFAULT ((0)),
[Is_Taxable] [bit] NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Taxable] DEFAULT ((0)),
[Is_Compable] [bit] NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Compable] DEFAULT ((0)),
[Is_Fringeable] [bit] NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Fringeable] DEFAULT ((0)),
[Is_Commissionable] [bit] NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Commissionable] DEFAULT ((0)),
[Is_Feesable] [bit] NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Feesable] DEFAULT ((0)),
[Is_Regular_Pay] [bit] NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Regular_Pay] DEFAULT ((0)),
[Is_Overtime_Pay] [bit] NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Overtime_Pay] DEFAULT ((0)),
[Is_Supplemental_Pay] [bit] NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Supplemental_Pay] DEFAULT ((0)),
[Rev_Mask] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Exp_Mask] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Rev_Mask_Corp] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Exp_Mask_Corp] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Status] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_Pr_Pay_Type_Status] DEFAULT ('A'),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Pr_Pay_Type_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL CONSTRAINT [DF_Pr_Pay_Type_Updated_By] DEFAULT ((0)),
[Is_Artist] [bit] NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Artist] DEFAULT ((0)),
[Is_Show_Hours] [bit] NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Show_Hours] DEFAULT ((0)),
[Is_Show_Location] [bit] NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Show_Location] DEFAULT ((0)),
[Is_Sicktime_Accrual] [bit] NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Sicktime_Accrual] DEFAULT ((0)),
[is_worked_hours] [bit] NOT NULL CONSTRAINT [DF_Pr_Pay_Ty_Is_Worked_Hours] DEFAULT ((0)) ,
[Is_Pt_Worked_Hours] [bit] NOT NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Pt_Worked_Hours] DEFAULT ((0)),
[Is_Pt_Non_Worked_Hours] [bit] NOT NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Pt_Non_Worked_Hours] DEFAULT ((0)),
[Is_Fica_And_Med_Exempt] [bit] NOT NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Fica_And_Med_Exempt] DEFAULT ((0)),
[Is_SDI_Exempt] [bit] NOT NULL CONSTRAINT [DF_Pr_Pay_Type_Is_SDI_Exempt] DEFAULT ((0)),
[Is_Sick_Pay] [bit] NOT NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Sick_Pay] DEFAULT ((0)),
[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
[Is_Meal_Penalty] [bit] NOT NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Meal_Penalty] DEFAULT ((0)),
[Is_Nondiscretionary] [bit] NOT NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Nondiscretionary] DEFAULT ((0)),
[Is_Daily_Pay] [bit] NOT NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Daily_Pay] DEFAULT ((0)),
[Is_Exclude_From_Vacation_Accruals] [bit] NOT NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Exclude_From_Vacation_Accruals] DEFAULT ((0)),
[Is_Auto_Deduction_Default] [bit] NOT NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Auto_Deduction_Default] DEFAULT ((0)),
[Is_Apply_Auto_Deduction] [bit] NOT NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Apply_Auto_Deduction] DEFAULT ((0)),
[Deduction_Type_Id] [int] NOT NULL CONSTRAINT [DF_Pr_Pay_Type_Deduction_Type_Id] DEFAULT ((0)),
[Is_Vacation_Accrual_Taken][bit] NOT NULL CONSTRAINT [DF_Pr_Pay_Type_Is_Vacation_Accrual_Taken] DEFAULT ((0))
CONSTRAINT [PK_Pr_Pay_Type] PRIMARY KEY CLUSTERED
(
	[Pay_Type_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
WITH
(
SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Pr_Pay_Type])
)
GO