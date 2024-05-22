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
[Is_Draft] [bit] NULL CONSTRAINT [DF_Em_Project_Employee_Is_Draft] DEFAULT(0),
[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Em_Project_Employee] PRIMARY KEY CLUSTERED
(
	[Project_Employee_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
WITH
(
SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Em_Project_Employee])
)
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [CapsPay].[utrig_em_project_employee]
ON [CapsPay].[Em_Project_Employee]
AFTER UPDATE
AS
  BEGIN
      INSERT INTO CapsPay.Em_Project_Employee_History
                  (project_employee_id,
                   project_id,
                   employee_id,
                   contract_id,
                   union_contract_id,
                   schedule_id,
                   hire_location_id,
                   wcomp_type_code,
                   is_on_producer_week,
                   is_overtime_exempt,
                   is_restrict_to_8_per_day,
                   is_allow_pay_below_scale,
                   accrual_paid_unworked_hol,
                   card_number,
                   is_active,
                   is_pay_expense_sep_check,
                   is_deleted,
                   update_count,
                   updated_on,
                   updated_by,
                   department_id,
                   source,
				   Notes,
				   Is_Pay_To_Agent,
				   Agent_Id,
				   Agent_Num,
				   Is_Draft
				   )
      SELECT     dd.project_employee_id,
                 dd.project_id,
                 dd.employee_id,
                 dd.contract_id,
                 dd.union_contract_id,
                 dd.schedule_id,
                 dd.hire_location_id,
                 dd.wcomp_type_code,
                 dd.is_on_producer_week,
                 dd.is_overtime_exempt,
                 dd.is_restrict_to_8_per_day,
                 dd.is_allow_pay_below_scale,
                 dd.accrual_paid_unworked_hol,
                 dd.card_number,
                 dd.is_active,
                 dd.is_pay_expense_sep_check,
                 dd.is_deleted,
                 dd.update_count,
                 dd.updated_on,
                 dd.updated_by,
                 dd.department_id,
                 dd.source,
				 dd.Notes,
				 dd.Is_Pay_To_Agent,
				 dd.Agent_Id,
				 dd.Agent_Num,
				 dd.Is_Draft
      FROM       Inserted id
      INNER JOIN Deleted dd ON id.project_employee_id = dd.project_employee_id
  END 
GO
CREATE NONCLUSTERED INDEX [IX_Em_Project_Employee_Contract_Id] ON [CapsPay].[Em_Project_Employee] ([Contract_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Project_Employee_Contract_Id_Is_Deleted] ON [CapsPay].[Em_Project_Employee] ([Contract_Id], [Is_Deleted]) INCLUDE ([Union_Contract_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Project_Employee_Contract_Id_Union_Contract_Id_Is_Deleted] ON [CapsPay].[Em_Project_Employee] ([Contract_Id], [Union_Contract_Id], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Project_Employee_Employee_Id_Is_Deleted] ON [CapsPay].[Em_Project_Employee] ([Employee_Id], [Is_Deleted]) INCLUDE ([Project_Employee_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Project_Employee_Is_Deleted] ON [CapsPay].[Em_Project_Employee] ([Is_Deleted]) INCLUDE ([Union_Contract_Id], [Contract_Id], [Employee_Id], [Hire_Location_Id], [Project_Employee_Id], [Schedule_Id]) ON [PRIMARY]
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
