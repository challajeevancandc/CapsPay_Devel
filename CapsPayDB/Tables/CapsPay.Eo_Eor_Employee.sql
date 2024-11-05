CREATE TABLE [CapsPay].[Eo_Eor_Employee]
(
[Eor_Employee_Id] [int] NOT NULL IDENTITY(1526263, 1) NOT FOR REPLICATION,
[Eor_Id] [tinyint] NULL,
[Employee_Type_Id] [smallint] NULL,
[Eor_Loan_Out_Corp_Id] [int] NULL,
[Status] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Pay_Frequency] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Eor_Hire_Date] [date] NULL,
[Is_Pay_To_Agent] [bit] NULL CONSTRAINT [DF_Eo_Eor_Employee_Is_Pay_To_Agent] DEFAULT ((0)),
[Is_Direct_Deposit] [bit] NULL CONSTRAINT [DF_Eo_Eor_Employee_Is_Direct_Deposit] DEFAULT ((0)),
[Is_Expense_On_Sep_Check] [bit] NULL CONSTRAINT [DF_Eo_Eor_Employee_Is_Expense_On_Sep_Check] DEFAULT ((0)),
[Agent_Id] [int] NULL,
[Agent_Commission] [decimal] (18, 4) NULL,
[Term_Date] [datetime] NULL,
[Warning_Message] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Check_Memo] [varchar] (150) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Eo_Eor_Employee_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Eo_Eor_Employee_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Nra_Expiry_Date] [date] NULL,
[Eor_Employee_Master_Id] [int] NULL,
[Source] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Completed_I9_Received] [bit] NOT NULL CONSTRAINT [DF_Eo_Eor_Employee_Is_Completed_I9_Received] DEFAULT ((0)),
[Is_W9_Received] [bit] NULL,
[Last_W9_Verified_Date] [date] NULL,
[Is_LOI_Received] [bit] NULL,
[LOI_Received_Date] [date] NULL,
[LOI_Expiry_Date] [date] NULL,
[LOI_Updated_By] [int] NULL,
[LOI_Updated_On] [datetime] NULL,
[Corporation_Type_Id] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
[Last_Payroll_Input_Id] [bigint] NULL
 CONSTRAINT [PK_Eo_Eor_Employee] PRIMARY KEY CLUSTERED 
(
	[Eor_Employee_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Eo_Eor_Employee] )
--)
--GO
--ALTER TABLE [CapsPay].[Eo_Eor_Employee] ADD CONSTRAINT [PK_Eo_Eor_Employee] PRIMARY KEY CLUSTERED  ([Eor_Employee_Id]) ON [PRIMARY]
--GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Created_On] ON [CapsPay].[Eo_Eor_Employee] ([Created_On]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Eor_Id_Employee_Type_Id_Is_Deleted] ON [CapsPay].[Eo_Eor_Employee] (  Eor_Id ASC  , Employee_Type_Id ASC  , Is_Deleted ASC  ) INCLUDE ([Eor_Loan_Out_Corp_Id], [Status], [Agent_Id], [Eor_Employee_Master_Id]) WITH (  PAD_INDEX = OFF ,FILLFACTOR = 90   ,SORT_IN_TEMPDB = ON , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  ) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Employee_Type_Id_Is_Deleted] ON [CapsPay].[Eo_Eor_Employee] ([Employee_Type_Id], [Is_Deleted]) INCLUDE ([Agent_Commission], [Agent_Id], [Check_Memo], [Created_On], [Eor_Employee_Id], [Eor_Employee_Master_Id], [Eor_Hire_Date], [Eor_Id], [Eor_Loan_Out_Corp_Id], [Is_Direct_Deposit], [Is_Expense_On_Sep_Check], [Is_Pay_To_Agent], [Pay_Frequency], [Source], [Status], [Term_Date], [Update_Count], [Updated_By], [Updated_On], [Warning_Message]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Eor_Employee_Master_Id] ON [CapsPay].[Eo_Eor_Employee] ([Eor_Employee_Master_Id]) INCLUDE ([Agent_Commission], [Agent_Id], [Check_Memo], [Created_On], [Employee_Type_Id], [Eor_Employee_Id], [Eor_Hire_Date], [Eor_Id], [Eor_Loan_Out_Corp_Id], [Is_Deleted], [Is_Direct_Deposit], [Is_Expense_On_Sep_Check], [Is_Pay_To_Agent], [Pay_Frequency], [Term_Date], [Update_Count], [Updated_By], [Updated_On], [Warning_Message]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Eor_Id_Employee_Type_Id_status_Is_Deleted_Eor_Employee_Id] ON [CapsPay].[Eo_Eor_Employee] ([Eor_Id], [Employee_Type_Id], [Status], [Is_Deleted], [Eor_Employee_Id]) INCLUDE ([Eor_Employee_Master_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Eor_Id_Eor_Loan_Out_Corp_Id_Is_Deleted] ON [CapsPay].[Eo_Eor_Employee] ([Eor_Id], [Eor_Loan_Out_Corp_Id], [Is_Deleted]) INCLUDE ([Employee_Type_Id], [Eor_Employee_Id], [Eor_Employee_Master_Id], [Status]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Eor_Id_Is_Deleted] ON [CapsPay].[Eo_Eor_Employee] ([Eor_Id], [Is_Deleted]) INCLUDE ([Employee_Type_Id], [Eor_Employee_Id], [Eor_Employee_Master_Id], [Eor_Loan_Out_Corp_Id], [Pay_Frequency], [Status], [Is_Direct_Deposit],[Agent_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Eor_Id_Is_Deleted_Eor_Employee_Master_Id] ON [CapsPay].[Eo_Eor_Employee] ([Eor_Id], [Is_Deleted], [Eor_Employee_Master_Id]) INCLUDE ([Employee_Type_Id], [Eor_Employee_Id], [Eor_Loan_Out_Corp_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Eor_Loan_Out_Corp_Id] ON [CapsPay].[Eo_Eor_Employee] ([Eor_Loan_Out_Corp_Id]) INCLUDE ([Agent_Commission], [Agent_Id], [Check_Memo], [Created_On], [Employee_Type_Id], [Eor_Employee_Id], [Eor_Employee_Master_Id], [Eor_Hire_Date], [Eor_Id], [Is_Deleted], [Is_Direct_Deposit], [Is_Expense_On_Sep_Check], [Is_Pay_To_Agent], [Pay_Frequency], [Status], [Term_Date], [Update_Count], [Updated_By], [Updated_On], [Warning_Message]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Eor_Loan_Out_Corp_Id_Status_Is_Deleted] ON [CapsPay].[Eo_Eor_Employee] ([Eor_Loan_Out_Corp_Id], [Status], [Is_Deleted]) INCLUDE ([Eor_Employee_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Is_Deleted] ON [CapsPay].[Eo_Eor_Employee] ([Is_Deleted]) INCLUDE ([Agent_Id], [Employee_Type_Id], [Eor_Employee_Id], [Eor_Employee_Master_Id], [Eor_Hire_Date], [Eor_Id], [Eor_Loan_Out_Corp_Id], [Is_Pay_To_Agent], [Pay_Frequency], [Status], [Is_Expense_On_Sep_Check],[Is_Direct_Deposit]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Is_Deleted_Eor_Employee_Master_Id] ON [CapsPay].[Eo_Eor_Employee] ([Is_Deleted], [Eor_Employee_Master_Id]) INCLUDE ([Eor_Employee_Id], [status], [Is_Direct_Deposit], [Employee_Type_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Is_Direct_Deposit_Is_Deleted] ON [CapsPay].[Eo_Eor_Employee] ([Is_Direct_Deposit], [Is_Deleted]) INCLUDE ([Eor_Employee_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Status_Is_Deleted_Eor_Employee_Id] ON [CapsPay].[Eo_Eor_Employee] ([Status], [Is_Deleted], [Eor_Employee_Id]) INCLUDE ([Eor_Loan_Out_Corp_Id], [Pay_Frequency]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Eor_Id_Status_Is_Deleted] ON [CapsPay].[Eo_Eor_Employee] ([Eor_Id], [Status], [Is_Deleted]) INCLUDE ([Employee_Type_Id], [Eor_Employee_Master_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Employee_Agent_Id_Ax_Agent] FOREIGN KEY ([Agent_Id]) REFERENCES [CapsPay].[Ax_Agent] ([Agent_Id])
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Employee_Employee_Type_Id_Aa_Employee_Type] FOREIGN KEY ([Employee_Type_Id]) REFERENCES [CapsPay].[Aa_Employee_Type] ([Employee_Type_Id])
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Employee_Eor_Employee_Master_Id_Eo_Eor_Employee_Master] FOREIGN KEY ([Eor_Employee_Master_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee_Master] ([Eor_Employee_Master_Id])
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Employee_Eor_Id_Aa_Eor] FOREIGN KEY ([Eor_Id]) REFERENCES [CapsPay].[Aa_Eor] ([Eor_Id])
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Employee_Eor_Loan_Out_Corp_Id_Eo_Eor_Loan_Out_Corp] FOREIGN KEY ([Eor_Loan_Out_Corp_Id]) REFERENCES [CapsPay].[Eo_Eor_Loan_Out_Corp] ([Eor_Loan_Out_Corp_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Eo_Eor_Employee]
ON [CapsPay].[Eo_Eor_Employee]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee
    (
        Eor_Employee_Id,
        Eor_Id,
        Employee_Type_Id,
        Eor_Loan_Out_Corp_Id,
        Status,
        Pay_Frequency,
        Eor_Hire_Date,
        Is_Pay_To_Agent,
        Is_Direct_Deposit,
        Is_Expense_On_Sep_Check,
        Agent_Id,
        Agent_Commission,
        Term_Date,
        Warning_Message,
        Check_Memo,
        Is_Deleted,
        Update_Count,
        Created_On,
        Updated_On,
        Updated_By,
        Nra_Expiry_Date,
        Eor_Employee_Master_Id,
        Source,
        Is_Completed_I9_Received,
        Is_W9_Received,
        Last_W9_Verified_Date,
        Is_LOI_Received,
        LOI_Received_Date,
        LOI_Expiry_Date,
        LOI_Updated_By,
        LOI_Updated_On,
        Corporation_Type_Id,
        Last_Payroll_Input_Id
    )
    SELECT dd.Eor_Employee_Id,
           dd.Eor_Id,
           dd.Employee_Type_Id,
           dd.Eor_Loan_Out_Corp_Id,
           dd.Status,
           dd.Pay_Frequency,
           dd.Eor_Hire_Date,
           dd.Is_Pay_To_Agent,
           dd.Is_Direct_Deposit,
           dd.Is_Expense_On_Sep_Check,
           dd.Agent_Id,
           dd.Agent_Commission,
           dd.Term_Date,
           dd.Warning_Message,
           dd.Check_Memo,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Created_On,
           dd.Updated_On,
           dd.Updated_By,
           dd.Nra_Expiry_Date,
           dd.Eor_Employee_Master_Id,
           dd.Source,
           dd.Is_Completed_I9_Received,
           dd.Is_W9_Received,
           dd.Last_W9_Verified_Date,
           dd.Is_LOI_Received,
           dd.LOI_Received_Date,
           dd.LOI_Expiry_Date,
           dd.LOI_Updated_By,
           dd.LOI_Updated_On,
           dd.Corporation_Type_Id,
           dd.Last_Payroll_Input_Id
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Eor_Employee_Id = dd.Eor_Employee_Id
    WHERE (
              ISNULL(id.Eor_Id, 0) != ISNULL(dd.Eor_Id, 0)
              OR ISNULL(id.Employee_Type_Id, 0) != ISNULL(dd.Employee_Type_Id, 0)
              OR ISNULL(id.Eor_Loan_Out_Corp_Id, 0) != ISNULL(dd.Eor_Loan_Out_Corp_Id, 0)
              OR ISNULL(id.Status, '') != ISNULL(dd.Status, '')
              OR ISNULL(id.Pay_Frequency, '') != ISNULL(dd.Pay_Frequency, '')
              OR ISNULL(id.Eor_Hire_Date, '') != ISNULL(dd.Eor_Hire_Date, '')
              OR ISNULL(id.Is_Pay_To_Agent, 0) != ISNULL(dd.Is_Pay_To_Agent, 0)
              OR ISNULL(id.Is_Direct_Deposit, 0) != ISNULL(dd.Is_Direct_Deposit, 0)
              OR ISNULL(id.Is_Expense_On_Sep_Check, 0) != ISNULL(dd.Is_Expense_On_Sep_Check, 0)
              OR ISNULL(id.Agent_Id, 0) != ISNULL(dd.Agent_Id, 0)
              OR ISNULL(id.Agent_Commission, 0) != ISNULL(dd.Agent_Commission, 0)
              OR ISNULL(id.Term_Date, '') != ISNULL(dd.Term_Date, '')
              OR ISNULL(id.Warning_Message, '') != ISNULL(dd.Warning_Message, '')
              OR ISNULL(id.Check_Memo, '') != ISNULL(dd.Check_Memo, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Nra_Expiry_Date, '') != ISNULL(dd.Nra_Expiry_Date, '')
              OR ISNULL(id.Eor_Employee_Master_Id, 0) != ISNULL(dd.Eor_Employee_Master_Id, 0)
              OR ISNULL(id.Source, '') != ISNULL(dd.Source, '')
              OR ISNULL(id.Is_Completed_I9_Received, 0) != ISNULL(dd.Is_Completed_I9_Received, 0)
              OR ISNULL(id.Is_W9_Received, 0) != ISNULL(dd.Is_W9_Received, 0)
              OR ISNULL(id.Last_W9_Verified_Date, '') != ISNULL(dd.Last_W9_Verified_Date, '')
              OR ISNULL(id.Is_LOI_Received, 0) != ISNULL(dd.Is_LOI_Received, 0)
              OR ISNULL(id.LOI_Received_Date, '') != ISNULL(dd.LOI_Received_Date, '')
              OR ISNULL(id.LOI_Expiry_Date, '') != ISNULL(dd.LOI_Expiry_Date, '')
              OR ISNULL(id.LOI_Updated_By, 0) != ISNULL(dd.LOI_Updated_By, 0)
              OR ISNULL(id.LOI_Updated_On, '') != ISNULL(dd.LOI_Updated_On, '')
              OR ISNULL(id.Corporation_Type_Id, '') != ISNULL(dd.Corporation_Type_Id, '')
              OR ISNULL(id.Last_Payroll_Input_Id, 0) != ISNULL(dd.Last_Payroll_Input_Id, 0)
          );
END;

GO


