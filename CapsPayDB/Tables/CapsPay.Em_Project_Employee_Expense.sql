CREATE TABLE [CapsPay].[Em_Project_Employee_Expense]
(
[Project_Employee_Expense_Id] [smallint] NOT NULL IDENTITY(222, 1) NOT FOR REPLICATION,
[Expense_Definition_Id] [smallint] NULL,
[Project_Employee_Id] [int] NULL,
[Tk1_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk2_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk3_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk4_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk5_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk6_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk7_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk8_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk9_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk10_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Expense_Rate] [decimal] (16, 6) NULL CONSTRAINT [DF_Em_Project_Employee_Expense_Expense_Rate] DEFAULT ((1.0000)),
[Expense_Quantity] [decimal] (13, 4) NULL,
[Expense_Taxable] [decimal] (13, 4) NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Occupation_Id] [int] NULL CONSTRAINT [DF__Em_Projec__Occup__0158E6CD] DEFAULT (NULL)
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Em_Project_Employee_Expense] ADD CONSTRAINT [PK_Em_Project_Employee_Expense] PRIMARY KEY CLUSTERED  ([Project_Employee_Expense_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [ix_em_project_employee_expense_project_employee_id_is_deleted_occupation_id] ON [CapsPay].[Em_Project_Employee_Expense] ([Project_Employee_Id], [Is_Deleted], [Occupation_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Em_Project_Employee_Expense] WITH NOCHECK ADD CONSTRAINT [FK_Em_Project_Employee_Expense_Expense_Definition_Id_As_Expense_Definition] FOREIGN KEY ([Expense_Definition_Id]) REFERENCES [CapsPay].[As_Expense_Definition] ([Expense_Definition_Id])
GO
ALTER TABLE [CapsPay].[Em_Project_Employee_Expense] WITH NOCHECK ADD CONSTRAINT [FK_Em_Project_Employee_Expense_Project_Employee_Id_Em_Project_Employee] FOREIGN KEY ([Project_Employee_Id]) REFERENCES [CapsPay].[Em_Project_Employee] ([Project_Employee_Id])
GO
