CREATE TABLE [CapsPay].[Sick_Time_Accrual_Caps_Weekly_Data]
(
[Accrual_Data_Id] [int] NOT NULL IDENTITY(11639, 1) NOT FOR REPLICATION,
[Client_Id] [int] NULL,
[Eor_Employee_Id] [int] NULL,
[Work_State] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[City] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Worked_Hours] [decimal] (18, 6) NULL CONSTRAINT [DF_Sick_Time_Accrual_Caps_Weekly_Data_Worked_Hours] DEFAULT ((0.00)),
[Sick_Time_Applied_Hours] [decimal] (18, 6) NULL CONSTRAINT [DF_Sick_Time_Accrual_Caps_Weekly_Data_Sick_Time_Applied_Hours] DEFAULT ((0.00)),
[Last_Worked_Date] [date] NULL,
[Hire_Date] [date] NULL,
[Rehire_Date] [date] NULL,
[Last_Paid_Date] [date] NULL,
[Client_Employee_Count] [int] NULL CONSTRAINT [DF_Sick_Time_Accrual_Caps_Weekly_Data_Client_Employee_Count] DEFAULT ((0)),
[Employee_Work_Days] [int] NULL CONSTRAINT [DF_Sick_Time_Accrual_Caps_Weekly_Data_Employee_Work_Days] DEFAULT ((0)),
[Is_Processed] [bit] NULL CONSTRAINT [DF_Sick_Time_Accrual_Caps_Weekly_Data_Is_Processed] DEFAULT ((0)),
[Last_Run_Date] [date] NULL,
[is_deleted] [bit] NOT NULL CONSTRAINT [DF__Sick_Time__is_de__46D73F7D] DEFAULT ((0)),
[first_worked_date] [date] NULL,
[processed_week_number] [int] NULL,
[total_worked_hours] [decimal] (18, 6) NOT NULL CONSTRAINT [DF__Sick_Time__total__47CB63B6] DEFAULT ((0)),
[Total_Worked_Days] [int] NULL,
Rule_Id INT NULL,
Client_Sick_Time_Rule_Id INT NULL,
Client_Employee_Sick_Time_Accrual_Id INT NULL,
Pool_Sick_Time_Accrual_Rule_Id INT NULL,
Client_Sick_Time_Pool_Id INT NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Sick_Time_Accrual_Caps_Weekly_Data] ADD CONSTRAINT [PK_Sick_Time_Accrual_Caps_Weekly_Data] PRIMARY KEY CLUSTERED  ([Accrual_Data_Id]) ON [PRIMARY]
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Sick_Time_Accrual_Caps_Weekly_Data]
ON [CapsPay].[Sick_Time_Accrual_Caps_Weekly_Data]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Sick_Time_Accrual_Caps_Weekly_Data (Accrual_Data_Id,
                                                                                  Client_Id,
                                                                                  Eor_Employee_Id,
                                                                                  Work_State,
                                                                                  City,
                                                                                  Worked_Hours,
                                                                                  Sick_Time_Applied_Hours,
                                                                                  Last_Worked_Date,
                                                                                  Hire_Date,
                                                                                  Rehire_Date,
                                                                                  Last_Paid_Date,
                                                                                  Client_Employee_Count,
                                                                                  Employee_Work_Days,
                                                                                  Is_Processed,
                                                                                  Last_Run_Date,
                                                                                  is_deleted,
                                                                                  first_worked_date,
                                                                                  processed_week_number,
                                                                                  total_worked_hours,
                                                                                  Total_Worked_Days,
                                                                                  Rule_Id,
                                                                                  Client_Sick_Time_Rule_Id,
                                                                                  Client_Employee_Sick_Time_Accrual_Id,
                                                                                  Pool_Sick_Time_Accrual_Rule_Id,
                                                                                  Client_Sick_Time_Pool_Id)
    SELECT      dd.Accrual_Data_Id,
                dd.Client_Id,
                dd.Eor_Employee_Id,
                dd.Work_State,
                dd.City,
                dd.Worked_Hours,
                dd.Sick_Time_Applied_Hours,
                dd.Last_Worked_Date,
                dd.Hire_Date,
                dd.Rehire_Date,
                dd.Last_Paid_Date,
                dd.Client_Employee_Count,
                dd.Employee_Work_Days,
                dd.Is_Processed,
                dd.Last_Run_Date,
                dd.is_deleted,
                dd.first_worked_date,
                dd.processed_week_number,
                dd.total_worked_hours,
                dd.Total_Worked_Days,
                dd.Rule_Id,
                dd.Client_Sick_Time_Rule_Id,
                dd.Client_Employee_Sick_Time_Accrual_Id,
                dd.Pool_Sick_Time_Accrual_Rule_Id,
                dd.Client_Sick_Time_Pool_Id
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Accrual_Data_Id = dd.Accrual_Data_Id
     WHERE      (   ISNULL(id.Client_Id, 0) != ISNULL(dd.Client_Id, 0)
               OR   ISNULL(id.Eor_Employee_Id, 0) != ISNULL(dd.Eor_Employee_Id, 0)
               OR   ISNULL(id.Work_State, '') != ISNULL(dd.Work_State, '')
               OR   ISNULL(id.City, '') != ISNULL(dd.City, '')
               OR   ISNULL(id.Worked_Hours, 0) != ISNULL(dd.Worked_Hours, 0)
               OR   ISNULL(id.Sick_Time_Applied_Hours, 0) != ISNULL(dd.Sick_Time_Applied_Hours, 0)
               OR   ISNULL(id.Last_Worked_Date, '') != ISNULL(dd.Last_Worked_Date, '')
               OR   ISNULL(id.Hire_Date, '') != ISNULL(dd.Hire_Date, '')
               OR   ISNULL(id.Rehire_Date, '') != ISNULL(dd.Rehire_Date, '')
               OR   ISNULL(id.Last_Paid_Date, '') != ISNULL(dd.Last_Paid_Date, '')
               OR   ISNULL(id.Client_Employee_Count, 0) != ISNULL(dd.Client_Employee_Count, 0)
               OR   ISNULL(id.Employee_Work_Days, 0) != ISNULL(dd.Employee_Work_Days, 0)
               OR   ISNULL(id.Is_Processed, 0) != ISNULL(dd.Is_Processed, 0)
               OR   ISNULL(id.Last_Run_Date, '') != ISNULL(dd.Last_Run_Date, '')
               OR   ISNULL(id.is_deleted, 0) != ISNULL(dd.is_deleted, 0)
               OR   ISNULL(id.first_worked_date, '') != ISNULL(dd.first_worked_date, '')
               OR   ISNULL(id.processed_week_number, 0) != ISNULL(dd.processed_week_number, 0)
               OR   ISNULL(id.total_worked_hours, 0) != ISNULL(dd.total_worked_hours, 0)
               OR   ISNULL(id.Total_Worked_Days, 0) != ISNULL(dd.Total_Worked_Days, 0)
               OR   ISNULL(id.Rule_Id, 0) != ISNULL(dd.Rule_Id, 0)
               OR   ISNULL(id.Client_Sick_Time_Rule_Id, 0) != ISNULL(dd.Client_Sick_Time_Rule_Id, 0)
               OR   ISNULL(id.Client_Employee_Sick_Time_Accrual_Id, 0) != ISNULL(dd.Client_Employee_Sick_Time_Accrual_Id, 0)
               OR   ISNULL(id.Pool_Sick_Time_Accrual_Rule_Id, 0) != ISNULL(dd.Pool_Sick_Time_Accrual_Rule_Id, 0)
               OR   ISNULL(id.Client_Sick_Time_Pool_Id, 0) != ISNULL(dd.Client_Sick_Time_Pool_Id, 0));
END;

GO

CREATE NONCLUSTERED INDEX [IX_Sick_Time_Accrual_Caps_Weekly_Data_Client_Id_Eor_Employee_Id] ON [CapsPay].[Sick_Time_Accrual_Caps_Weekly_Data] ([Client_Id], [Eor_Employee_Id]) INCLUDE ([Accrual_Data_Id], [City], [Work_State]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sick_Time_Accrual_Caps_Weekly_Data_Client_Id_Eor_Employee_Id_Work_State_City] ON [CapsPay].[Sick_Time_Accrual_Caps_Weekly_Data] ([Client_Id], [Eor_Employee_Id], [Work_State], [City]) INCLUDE ([Last_Worked_Date]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sick_Time_Accrual_Caps_Weekly_Data_Client_Id_Eor_Employee_Id_Work_State_City_is_deleted] ON [CapsPay].[Sick_Time_Accrual_Caps_Weekly_Data] ([Client_Id], [Eor_Employee_Id], [Work_State], [City], [is_deleted]) INCLUDE ([first_worked_date]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sick_Time_Accrual_Caps_Weekly_Data_Eor_Employee_Id] ON [CapsPay].[Sick_Time_Accrual_Caps_Weekly_Data] ([Eor_Employee_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sick_Time_Accrual_Caps_Weekly_Data_is_deleted] ON [CapsPay].[Sick_Time_Accrual_Caps_Weekly_Data] ([is_deleted]) INCLUDE ([City], [Client_Id], [Eor_Employee_Id], [first_worked_date], [Work_State]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [Ix_Sick_Time_Accrual_Caps_Weekly_Data_Is_Processed_Is_Deleted] ON [CapsPay].[Sick_Time_Accrual_Caps_Weekly_Data] ([Is_Processed], [is_deleted]) INCLUDE ([City], [Client_Employee_Count], [Client_Id], [Employee_Work_Days], [Rehire_Date], [Sick_Time_Applied_Hours], [total_worked_hours], [Work_State], [Worked_Hours], [Eor_Employee_Id], [first_worked_date], [Hire_Date], [Last_Paid_Date], [Last_Worked_Date], [processed_week_number]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sick_Time_Accrual_Caps_Weekly_Data_total_worked_hours] ON [CapsPay].[Sick_Time_Accrual_Caps_Weekly_Data] ([total_worked_hours]) INCLUDE ([Accrual_Data_Id], [City], [Client_Id], [Eor_Employee_Id], [Work_State]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sick_Time_Accrual_Caps_Weekly_Data_Work_State_City] ON [CapsPay].[Sick_Time_Accrual_Caps_Weekly_Data] ([Work_State], [City]) INCLUDE ([Client_Id], [Eor_Employee_Id], [Client_Sick_Time_Pool_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Sick_Time_Accrual_Caps_Weekly_Data] WITH NOCHECK ADD CONSTRAINT [FK_Sick_Time_Accrual_Caps_Weekly_Data_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
ALTER TABLE [CapsPay].[Sick_Time_Accrual_Caps_Weekly_Data] WITH NOCHECK ADD CONSTRAINT [FK_Sick_Time_Accrual_Caps_Weekly_Data_Eor_Employee_Id_Eo_Eor_Employee] FOREIGN KEY ([Eor_Employee_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee] ([Eor_Employee_Id])
GO
