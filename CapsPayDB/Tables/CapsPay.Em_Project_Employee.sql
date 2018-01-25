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
[Is_Pay_Expense_Sep_Check] [bit] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Department_Id] [tinyint] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Em_Project_Employee] ADD CONSTRAINT [PK_Em_Project_Employee] PRIMARY KEY CLUSTERED  ([Project_Employee_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Project_Employee_Contract_Id] ON [CapsPay].[Em_Project_Employee] ([Contract_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Project_Employee_Contract_Id_Is_Deleted] ON [CapsPay].[Em_Project_Employee] ([Contract_Id], [Is_Deleted]) INCLUDE ([Union_Contract_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Project_Employee_Contract_Id_Union_Contract_Id_Is_Deleted] ON [CapsPay].[Em_Project_Employee] ([Contract_Id], [Union_Contract_Id], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Project_Employee_Employee_Id_Is_Deleted] ON [CapsPay].[Em_Project_Employee] ([Employee_Id], [Is_Deleted]) INCLUDE ([Project_Employee_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Project_Employee_Is_Deleted] ON [CapsPay].[Em_Project_Employee] ([Is_Deleted]) INCLUDE ([Contract_Id], [Employee_Id], [Hire_Location_Id], [Project_Employee_Id], [Schedule_Id], [Union_Contract_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Project_Employee_Is_Deleted_Updated_By] ON [CapsPay].[Em_Project_Employee] ([Is_Deleted], [Updated_By]) INCLUDE ([Accrual_Paid_Unworked_Hol], [Card_Number], [Contract_Id], [Department_Id], [Employee_Id], [Hire_Location_Id], [Is_Active], [Is_Allow_Pay_Below_Scale], [Is_On_Producer_Week], [Is_Overtime_Exempt], [Is_Pay_Expense_Sep_Check], [Is_Restrict_To_8_Per_Day], [Project_Employee_Id], [Project_Id], [Schedule_Id], [Union_Contract_Id], [Update_Count], [Updated_On], [Wcomp_Type_Code]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Project_Employee_Project_Id_Is_Deleted] ON [CapsPay].[Em_Project_Employee] ([Project_Id], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Project_Employee_Project_Id_Union_Contract_Id_Is_Deleted] ON [CapsPay].[Em_Project_Employee] ([Project_Id], [Union_Contract_Id], [Is_Deleted]) INCLUDE ([Card_Number], [Contract_Id], [Department_Id], [Employee_Id], [Hire_Location_Id], [Is_Active], [Is_Allow_Pay_Below_Scale], [Is_On_Producer_Week], [Is_Overtime_Exempt], [Is_Pay_Expense_Sep_Check], [Is_Restrict_To_8_Per_Day], [Project_Employee_Id], [Schedule_Id], [Update_Count], [Updated_By], [Updated_On], [Wcomp_Type_Code]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Project_Employee_Union_Contract_Id_Is_Deleted] ON [CapsPay].[Em_Project_Employee] ([Union_Contract_Id], [Is_Deleted]) INCLUDE ([Employee_Id], [Project_Employee_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Em_Project_Employee_Updated_By] ON [CapsPay].[Em_Project_Employee] ([Updated_By]) INCLUDE ([Accrual_Paid_Unworked_Hol], [Card_Number], [Contract_Id], [Department_Id], [Employee_Id], [Hire_Location_Id], [Is_Active], [Is_Allow_Pay_Below_Scale], [Is_Deleted], [Is_On_Producer_Week], [Is_Overtime_Exempt], [Is_Pay_Expense_Sep_Check], [Is_Restrict_To_8_Per_Day], [Project_Employee_Id], [Project_Id], [Schedule_Id], [Union_Contract_Id], [Update_Count], [Updated_On], [Wcomp_Type_Code]) ON [PRIMARY]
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
