CREATE TABLE [CapsPay].[Em_Project_Employee_Expense]
(
[Project_Employee_Expense_Id] [INT] NOT NULL IDENTITY(222, 1) NOT FOR REPLICATION,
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
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Em_Project_Employee_Expense] PRIMARY KEY CLUSTERED
(
	[Project_Employee_Expense_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Em_Project_Employee_Expense])
--)
--GO
CREATE NONCLUSTERED INDEX [ix_em_project_employee_expense_project_employee_id_is_deleted_occupation_id] ON [CapsPay].[Em_Project_Employee_Expense] ([Project_Employee_Id], [Is_Deleted], [Occupation_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Em_Project_Employee_Expense] WITH NOCHECK ADD CONSTRAINT [FK_Em_Project_Employee_Expense_Expense_Definition_Id_As_Expense_Definition] FOREIGN KEY ([Expense_Definition_Id]) REFERENCES [CapsPay].[As_Expense_Definition] ([Expense_Definition_Id])
GO
ALTER TABLE [CapsPay].[Em_Project_Employee_Expense] WITH NOCHECK ADD CONSTRAINT [FK_Em_Project_Employee_Expense_Project_Employee_Id_Em_Project_Employee] FOREIGN KEY ([Project_Employee_Id]) REFERENCES [CapsPay].[Em_Project_Employee] ([Project_Employee_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Em_Project_Employee_Expense]
ON [CapsPay].[Em_Project_Employee_Expense]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Em_Project_Employee_Expense
    (
        Project_Employee_Expense_Id,
        Expense_Definition_Id,
        Project_Employee_Id,
        Tk1_Val,
        Tk2_Val,
        Tk3_Val,
        Tk4_Val,
        Tk5_Val,
        Tk6_Val,
        Tk7_Val,
        Tk8_Val,
        Tk9_Val,
        Tk10_Val,
        Expense_Rate,
        Expense_Quantity,
        Expense_Taxable,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By,
        Occupation_Id
    )
    SELECT dd.Project_Employee_Expense_Id,
           dd.Expense_Definition_Id,
           dd.Project_Employee_Id,
           dd.Tk1_Val,
           dd.Tk2_Val,
           dd.Tk3_Val,
           dd.Tk4_Val,
           dd.Tk5_Val,
           dd.Tk6_Val,
           dd.Tk7_Val,
           dd.Tk8_Val,
           dd.Tk9_Val,
           dd.Tk10_Val,
           dd.Expense_Rate,
           dd.Expense_Quantity,
           dd.Expense_Taxable,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By,
           dd.Occupation_Id
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Project_Employee_Expense_Id = dd.Project_Employee_Expense_Id
    WHERE (
              ISNULL(id.Expense_Definition_Id, 0) != ISNULL(dd.Expense_Definition_Id, 0)
              OR ISNULL(id.Project_Employee_Id, 0) != ISNULL(dd.Project_Employee_Id, 0)
              OR ISNULL(id.Tk1_Val, '') != ISNULL(dd.Tk1_Val, '')
              OR ISNULL(id.Tk2_Val, '') != ISNULL(dd.Tk2_Val, '')
              OR ISNULL(id.Tk3_Val, '') != ISNULL(dd.Tk3_Val, '')
              OR ISNULL(id.Tk4_Val, '') != ISNULL(dd.Tk4_Val, '')
              OR ISNULL(id.Tk5_Val, '') != ISNULL(dd.Tk5_Val, '')
              OR ISNULL(id.Tk6_Val, '') != ISNULL(dd.Tk6_Val, '')
              OR ISNULL(id.Tk7_Val, '') != ISNULL(dd.Tk7_Val, '')
              OR ISNULL(id.Tk8_Val, '') != ISNULL(dd.Tk8_Val, '')
              OR ISNULL(id.Tk9_Val, '') != ISNULL(dd.Tk9_Val, '')
              OR ISNULL(id.Tk10_Val, '') != ISNULL(dd.Tk10_Val, '')
              OR ISNULL(id.Expense_Rate, 0) != ISNULL(dd.Expense_Rate, 0)
              OR ISNULL(id.Expense_Quantity, 0) != ISNULL(dd.Expense_Quantity, 0)
              OR ISNULL(id.Expense_Taxable, 0) != ISNULL(dd.Expense_Taxable, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Occupation_Id, 0) != ISNULL(dd.Occupation_Id, 0)
          );
END;

GO