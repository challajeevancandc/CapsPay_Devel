CREATE TABLE [CapsPay].[Em_Project_Employee]
(
[Project_Employee_Id] [int] NOT NULL IDENTITY(1320702, 1) NOT FOR REPLICATION,
[Project_Id] [int] NULL,
[Employee_Id] [int] NULL,
[Contract_Id] [int] NULL,
[Union_Contract_Id] [int] NULL,
[Schedule_Id] [int] NULL,
[Hire_Location_Id] [smallint] NULL,
[Wcomp_Type_Code] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_On_Producer_Week] [bit] NULL,
[Is_Overtime_Exempt] [bit] NULL,
[Is_Restrict_To_8_Per_Day] [bit] NULL,
[Is_Allow_Pay_Below_Scale] [bit] NULL,
[Accrual_Paid_Unworked_Hol] [decimal] (9, 2) NULL CONSTRAINT [DF_Em_Project_Employee_Accrual_Paid_Unworked_Hol] DEFAULT ((0.00)),
[Card_Number] [varchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Active] [bit] NULL CONSTRAINT [DF_Em_Project_Employee_Is_Active] DEFAULT ((1)),
[Is_Pay_Expense_Sep_Check] [BIT] NULL,
[Is_Deleted] [BIT] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Department_Id] [tinyint] NULL,
[Source] [varchar](50) NULL,
[Notes] [varchar](500) NULL,
[Is_Pay_To_Agent] [bit] NULL,
[Agent_Id] [int] NULL,
[Agent_Num] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Draft] [bit] NULL CONSTRAINT [DF_Em_Project_Employee_Is_Draft] DEFAULT(0)
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Em_Project_Employee] PRIMARY KEY CLUSTERED
(
	[Project_Employee_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Em_Project_Employee])
--)
--GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Em_Project_Employee]
ON [CapsPay].[Em_Project_Employee]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Caps_Pay_Payroll_History.HIST.Em_Project_Employee
    (
        Project_Employee_Id,
        Project_Id,
        Employee_Id,
        Contract_Id,
        Union_Contract_Id,
        Schedule_Id,
        Hire_Location_Id,
        Wcomp_Type_Code,
        Is_On_Producer_Week,
        Is_Overtime_Exempt,
        Is_Restrict_To_8_Per_Day,
        Is_Allow_Pay_Below_Scale,
        Accrual_Paid_Unworked_Hol,
        Card_Number,
        Is_Active,
        Is_Pay_Expense_Sep_Check,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By,
        Department_Id,
        Source,
        Notes,
        Is_Pay_To_Agent,
        Agent_Id,
        Agent_Num,
        Is_Draft
    )
    SELECT dd.Project_Employee_Id,
           dd.Project_Id,
           dd.Employee_Id,
           dd.Contract_Id,
           dd.Union_Contract_Id,
           dd.Schedule_Id,
           dd.Hire_Location_Id,
           dd.Wcomp_Type_Code,
           dd.Is_On_Producer_Week,
           dd.Is_Overtime_Exempt,
           dd.Is_Restrict_To_8_Per_Day,
           dd.Is_Allow_Pay_Below_Scale,
           dd.Accrual_Paid_Unworked_Hol,
           dd.Card_Number,
           dd.Is_Active,
           dd.Is_Pay_Expense_Sep_Check,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By,
           dd.Department_Id,
           dd.Source,
           dd.Notes,
           dd.Is_Pay_To_Agent,
           dd.Agent_Id,
           dd.Agent_Num,
           dd.Is_Draft
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Project_Employee_Id = dd.Project_Employee_Id
    WHERE (
              ISNULL(id.Project_Id, 0) != ISNULL(dd.Project_Id, 0)
              OR ISNULL(id.Employee_Id, 0) != ISNULL(dd.Employee_Id, 0)
              OR ISNULL(id.Contract_Id, 0) != ISNULL(dd.Contract_Id, 0)
              OR ISNULL(id.Union_Contract_Id, 0) != ISNULL(dd.Union_Contract_Id, 0)
              OR ISNULL(id.Schedule_Id, 0) != ISNULL(dd.Schedule_Id, 0)
              OR ISNULL(id.Hire_Location_Id, 0) != ISNULL(dd.Hire_Location_Id, 0)
              OR ISNULL(id.Wcomp_Type_Code, '') != ISNULL(dd.Wcomp_Type_Code, '')
              OR ISNULL(id.Is_On_Producer_Week, 0) != ISNULL(dd.Is_On_Producer_Week, 0)
              OR ISNULL(id.Is_Overtime_Exempt, 0) != ISNULL(dd.Is_Overtime_Exempt, 0)
              OR ISNULL(id.Is_Restrict_To_8_Per_Day, 0) != ISNULL(dd.Is_Restrict_To_8_Per_Day, 0)
              OR ISNULL(id.Is_Allow_Pay_Below_Scale, 0) != ISNULL(dd.Is_Allow_Pay_Below_Scale, 0)
              OR ISNULL(id.Accrual_Paid_Unworked_Hol, 0) != ISNULL(dd.Accrual_Paid_Unworked_Hol, 0)
              OR ISNULL(id.Card_Number, '') != ISNULL(dd.Card_Number, '')
              OR ISNULL(id.Is_Active, 0) != ISNULL(dd.Is_Active, 0)
              OR ISNULL(id.Is_Pay_Expense_Sep_Check, 0) != ISNULL(dd.Is_Pay_Expense_Sep_Check, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Department_Id, 0) != ISNULL(dd.Department_Id, 0)
              OR ISNULL(id.Source, '') != ISNULL(dd.Source, '')
              OR ISNULL(id.Notes, '') != ISNULL(dd.Notes, '')
              OR ISNULL(id.Is_Pay_To_Agent, 0) != ISNULL(dd.Is_Pay_To_Agent, 0)
              OR ISNULL(id.Agent_Id, 0) != ISNULL(dd.Agent_Id, 0)
              OR ISNULL(id.Agent_Num, '') != ISNULL(dd.Agent_Num, '')
              OR ISNULL(id.Is_Draft, 0) != ISNULL(dd.Is_Draft, 0)
          );
END;
GO
CREATE NONCLUSTERED INDEX [IX_Em_Project_Employee_Contract_Id] ON [CapsPay].[Em_Project_Employee] ([Contract_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Project_Employee_Contract_Id_Is_Deleted] ON [CapsPay].[Em_Project_Employee] ([Contract_Id], [Is_Deleted]) INCLUDE ([Union_Contract_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Project_Employee_Contract_Id_Union_Contract_Id_Is_Deleted] ON [CapsPay].[Em_Project_Employee] ([Contract_Id], [Union_Contract_Id], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Project_Employee_Employee_Id_Is_Deleted] ON [CapsPay].[Em_Project_Employee] ([Employee_Id], [Is_Deleted]) INCLUDE ([Project_Employee_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Project_Employee_Is_Deleted_Updated_By] ON [CapsPay].[Em_Project_Employee] ([Is_Deleted], [Updated_By]) INCLUDE ([Wcomp_Type_Code], [Project_Employee_Id], [Project_Id], [Schedule_Id], [Union_Contract_Id], [Update_Count], [Updated_On], [Is_Active], [Is_Allow_Pay_Below_Scale], [Is_On_Producer_Week], [Is_Overtime_Exempt], [Is_Pay_Expense_Sep_Check], [Is_Restrict_To_8_Per_Day], [Accrual_Paid_Unworked_Hol], [Card_Number], [Contract_Id], [Department_Id], [Employee_Id], [Hire_Location_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Project_Employee_Project_Id_Is_Deleted] ON [CapsPay].[Em_Project_Employee] ([Project_Id], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Project_Employee_Project_Id_Union_Contract_Id_Is_Deleted] ON [CapsPay].[Em_Project_Employee] ([Project_Id], [Union_Contract_Id], [Is_Deleted]) INCLUDE ([Card_Number], [Contract_Id], [Department_Id], [Updated_On], [Wcomp_Type_Code], [Is_Pay_Expense_Sep_Check], [Is_Restrict_To_8_Per_Day], [Project_Employee_Id], [Schedule_Id], [Update_Count], [Updated_By], [Employee_Id], [Hire_Location_Id], [Is_Active], [Is_Allow_Pay_Below_Scale], [Is_On_Producer_Week], [Is_Overtime_Exempt]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Project_Employee_Union_Contract_Id_Is_Deleted] ON [CapsPay].[Em_Project_Employee] ([Union_Contract_Id], [Is_Deleted]) INCLUDE ([Employee_Id], [Project_Employee_Id], [Project_Id],[Schedule_Id], [Update_Count], [Updated_On]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Project_Employee_Updated_By] ON [CapsPay].[Em_Project_Employee] ([Updated_By]) INCLUDE ([Accrual_Paid_Unworked_Hol], [Card_Number], [Contract_Id], [Department_Id], [Union_Contract_Id], [Update_Count], [Updated_On], [Wcomp_Type_Code], [Is_Overtime_Exempt], [Is_Pay_Expense_Sep_Check], [Is_Restrict_To_8_Per_Day], [Project_Employee_Id], [Project_Id], [Schedule_Id], [Employee_Id], [Hire_Location_Id], [Is_Active], [Is_Allow_Pay_Below_Scale], [Is_Deleted], [Is_On_Producer_Week]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Project_Employee_Is_Deleted] ON [CapsPay].[Em_Project_Employee] ([Is_Deleted]) INCLUDE ([Union_Contract_Id], [Contract_Id], [Employee_Id], [Hire_Location_Id], [Project_Employee_Id], [Schedule_Id],[Wcomp_Type_Code],[Is_On_Producer_Week],[Is_Overtime_Exempt],[Is_Restrict_To_8_Per_Day],[Is_Allow_Pay_Below_Scale],[Update_Count],[Is_Pay_To_Agent],[Agent_Id],[Is_Draft]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Project_Employee_Project_Id_Contract_Id_Is_Deleted] ON [CapsPay].[Em_Project_Employee] ([Project_Id], [Contract_Id], [Is_Deleted]) INCLUDE ([Employee_Id], [Union_Contract_Id], [Schedule_Id], [Hire_Location_Id], [Wcomp_Type_Code], [Is_On_Producer_Week], [Is_Overtime_Exempt], [Is_Restrict_To_8_Per_Day], [Is_Allow_Pay_Below_Scale], [Card_Number], [Is_Active], [Is_Pay_Expense_Sep_Check], [Update_Count], [Updated_On], [Updated_By], [Department_Id], [Notes], [Is_Pay_To_Agent], [Agent_Id], [Agent_Num]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Project_Employee_Is_Deleted_Updated_On_Updated_By] ON [CapsPay].[Em_Project_Employee] ([Is_Deleted],[Updated_On], [Updated_By]) INCLUDE ([Project_Id], [Employee_Id], [Contract_Id], [Union_Contract_Id], [Schedule_Id], [Source]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Em_Project_Employee] WITH NOCHECK ADD CONSTRAINT [FK_Em_Project_Employee_Contract_Id_Hg_Contract] FOREIGN KEY ([Contract_Id]) REFERENCES [CapsPay].[Hg_Contract] ([Contract_Id])
GO
ALTER TABLE [CapsPay].[Em_Project_Employee] WITH NOCHECK ADD CONSTRAINT [FK_Em_Project_Employee_Department_Id_Cl_Department] FOREIGN KEY ([Department_Id]) REFERENCES [CapsPay].[Cl_Department] ([Department_Id])
GO
ALTER TABLE [CapsPay].[Em_Project_Employee] WITH NOCHECK ADD CONSTRAINT [FK_Em_Project_Employee_Employee_Id_Em_Employee] FOREIGN KEY ([Employee_Id]) REFERENCES [CapsPay].[Em_Employee] ([Employee_Id])
GO
ALTER TABLE [CapsPay].[Em_Project_Employee] WITH NOCHECK ADD CONSTRAINT [FK_Em_Project_Employee_Hire_Location_Id_Su_Hire_Location] FOREIGN KEY ([Hire_Location_Id]) REFERENCES [CapsPay].[Su_Hire_Location] ([Hire_Location_Id])
GO
ALTER TABLE [CapsPay].[Em_Project_Employee] WITH NOCHECK ADD CONSTRAINT [FK_Em_Project_Employee_Project_Id_Cl_Project] FOREIGN KEY ([Project_Id]) REFERENCES [CapsPay].[Cl_Project] ([Project_Id])
GO
ALTER TABLE [CapsPay].[Em_Project_Employee] WITH NOCHECK ADD CONSTRAINT [FK_Em_Project_Employee_Schedule_Id_Hg_Schedule] FOREIGN KEY ([Schedule_Id]) REFERENCES [CapsPay].[Hg_Schedule] ([Schedule_Id])
GO
ALTER TABLE [CapsPay].[Em_Project_Employee] WITH NOCHECK ADD CONSTRAINT [FK_Em_Project_Employee_Union_Contract_Id_Hg_Union_Contract] FOREIGN KEY ([Union_Contract_Id]) REFERENCES [CapsPay].[Hg_Union_Contract] ([Union_Contract_Id])
GO
