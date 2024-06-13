SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
GO

CREATE TABLE [CapsPay].[Em_Project_Employee_History](
	[Project_Employee_History_Id] [INT] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[Project_Employee_Id] [INT] NOT NULL,
	[Project_Id] [INT] NULL,
	[Employee_Id] [INT] NULL,
	[Contract_Id] [INT] NULL,
	[Union_Contract_Id] [INT] NULL,
	[Schedule_Id] [INT] NULL,
	[Hire_Location_Id] [SMALLINT] NULL,
	[Wcomp_Type_Code] [VARCHAR](15) NULL,
	[Is_On_Producer_Week] [BIT] NULL,
	[Is_Overtime_Exempt] [BIT] NULL,
	[Is_Restrict_To_8_Per_Day] [BIT] NULL,
	[Is_Allow_Pay_Below_Scale] [BIT] NULL,
	[Accrual_Paid_Unworked_Hol] [DECIMAL](9, 2) NULL CONSTRAINT [DF_Em_Project_Employee__History_Accrual_Paid_Unworked_Hol] DEFAULT ((0.00)),
	[Card_Number] [VARCHAR](25) NULL,
	[Is_Active] [BIT] NULL CONSTRAINT [DF__Em_Projec__Is_Ac__21E90E3] DEFAULT ((1)),
	[Is_Pay_Expense_Sep_Check] [BIT] NULL,
	[Is_Deleted] [BIT] NULL,
	[Update_Count] [INT] NULL,
	[Updated_On] [DATETIME] NULL,
	[Updated_By] [INT] NULL,
	[Department_Id] [TINYINT] NULL,
	[Source] [VARCHAR] (50) CONSTRAINT [DF_Em_Project_Employee__History_Source] DEFAULT (NULL),
    [Notes] [varchar](500) NULL,
    [Is_Pay_To_Agent] [bit] NULL,
    [Agent_Id] [int] NULL,
    [Agent_Num] [varchar] (10)  NULL,
	[Is_Draft] [bit] NULL CONSTRAINT [DF_Em_Project_Employee_History_Is_Draft] DEFAULT(0)
) ON [PRIMARY]

GO
  -- Constraints and Indexes

ALTER TABLE [CapsPay].[Em_Project_Employee_History] ADD CONSTRAINT [PK_Em_Project_Employee_History] PRIMARY KEY CLUSTERED  ([Project_Employee_History_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Project_Employee_History_Is_Deleted] ON [CapsPay].[Em_Project_Employee_History] ([Is_Deleted]) INCLUDE ([Project_Employee_Id]) ON [PRIMARY]
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Em_Project_Employee_History]
ON [CapsPay].[Em_Project_Employee_History]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Em_Project_Employee_History
    (
        Project_Employee_History_Id,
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
    SELECT dd.Project_Employee_History_Id,
           dd.Project_Employee_Id,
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
            ON id.Project_Employee_History_Id = dd.Project_Employee_History_Id
    WHERE (
              ISNULL(id.Project_Employee_Id, 0) != ISNULL(dd.Project_Employee_Id, 0)
              OR ISNULL(id.Project_Id, 0) != ISNULL(dd.Project_Id, 0)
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