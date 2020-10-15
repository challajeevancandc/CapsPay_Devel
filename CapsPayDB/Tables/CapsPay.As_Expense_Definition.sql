CREATE TABLE [CapsPay].[As_Expense_Definition]
(
[Expense_Definition_Id] [smallint] NOT NULL IDENTITY(92, 1) NOT FOR REPLICATION,
[Expense_Code] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Expense_Name] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Expense_Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Am_Pay_Code] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Scale_Rate] [decimal] (16, 6) NULL,
[Is_Taxable] [bit] NULL CONSTRAINT [DF_As_Expense_Definition_Is_Taxable] DEFAULT ((0)),
[Is_Fringeable] [bit] NULL CONSTRAINT [DF_As_Expense_Definition_Is_Fringeable] DEFAULT ((0)),
[Is_Allow_Pay_Sep_Check] [bit] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Is_Active] [bit] NULL CONSTRAINT [DF_As_Expense_Definition_Is_Active] DEFAULT ((0))
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[As_Expense_Definition] ADD CONSTRAINT [PK_As_Expense_Definition] PRIMARY KEY CLUSTERED  ([Expense_Definition_Id]) ON [PRIMARY]
GO
