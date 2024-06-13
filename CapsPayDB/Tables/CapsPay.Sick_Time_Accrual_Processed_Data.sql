CREATE TABLE [CapsPay].[Sick_Time_Accrual_Processed_Data]
(
[Employee_Accrual_Id] [int] NOT NULL IDENTITY(18027, 1) NOT FOR REPLICATION,
[Client_Id] [int] NULL,
[Eor_Employee_Id] [int] NULL,
[Work_State] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[City] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Total_Worked_Hours] [decimal] (18, 6) NULL,
[Total_Sick_Time_Availble] [decimal] (18, 6) NULL,
[Total_Sick_Time_Taken] [decimal] (18, 6) NULL,
[Last_Worked_Date] [date] NULL,
[Last_Paid_Date] [date] NULL,
[Rehire_Date] [date] NULL,
[Last_Run_Date] [date] NULL,
[Num_Worked_Days] [int] NULL CONSTRAINT [DF_Sick_Time_Accrual_Processed_Data_Num_Worked_Days] DEFAULT ((0)),
[Is_Eligible] [bit] NULL CONSTRAINT [DF_Sick_Time_Accrual_Processed_Data_Is_Eligible] DEFAULT ((0)),
[prev_year_sick_time_available] [decimal] (18, 6) NULL CONSTRAINT [DF__sick_time__prev___23D68555] DEFAULT ((0)),
[partial_hours] [decimal] (18, 6) NULL,
[rule_id] [int] NULL,
[is_deleted] [bit] NOT NULL CONSTRAINT [DF__Sick_Time__is_de__4306AE99] DEFAULT ((0)),
[processed_week_number] [int] NULL,
[tmp_id] [int] NULL,
[All_Years_Worked_Hours] [decimal] (18, 6) NULL,
[First_Worked_Date] [date] NULL,
[Am_Customer_Num] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Covid_Sick_Time] [int] NULL CONSTRAINT [DF_Sick_Time_Accrual_Processed_Data_Is_Covid_Sick_Time] DEFAULT ((0)),
[Pay_Type_Id] [INT] NULL,
[Employee_Work_Type] [VARCHAR](5) NULL,
[Verbiage] [VARCHAR](100) NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Sick_Time_Accrual_Processed_Data] ADD CONSTRAINT [PK_Sick_Time_Accrual_Processed_Data] PRIMARY KEY CLUSTERED ([Employee_Accrual_Id]) WITH (FILLFACTOR=70) ON [PRIMARY]
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Sick_Time_Accrual_Processed_Data]
ON [CapsPay].[Sick_Time_Accrual_Processed_Data]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Sick_Time_Accrual_Processed_Data (Employee_Accrual_Id,
                                                                                Client_Id,
                                                                                Eor_Employee_Id,
                                                                                Work_State,
                                                                                City,
                                                                                Total_Worked_Hours,
                                                                                Total_Sick_Time_Availble,
                                                                                Total_Sick_Time_Taken,
                                                                                Last_Worked_Date,
                                                                                Last_Paid_Date,
                                                                                Rehire_Date,
                                                                                Last_Run_Date,
                                                                                Num_Worked_Days,
                                                                                Is_Eligible,
                                                                                prev_year_sick_time_available,
                                                                                partial_hours,
                                                                                rule_id,
                                                                                is_deleted,
                                                                                processed_week_number,
                                                                                tmp_id,
                                                                                All_Years_Worked_Hours,
                                                                                First_Worked_Date,
                                                                                Am_Customer_Num,
                                                                                Is_Covid_Sick_Time,
                                                                                Pay_Type_Id,
                                                                                Employee_Work_Type,
                                                                                Verbiage)
    SELECT      dd.Employee_Accrual_Id,
                dd.Client_Id,
                dd.Eor_Employee_Id,
                dd.Work_State,
                dd.City,
                dd.Total_Worked_Hours,
                dd.Total_Sick_Time_Availble,
                dd.Total_Sick_Time_Taken,
                dd.Last_Worked_Date,
                dd.Last_Paid_Date,
                dd.Rehire_Date,
                dd.Last_Run_Date,
                dd.Num_Worked_Days,
                dd.Is_Eligible,
                dd.prev_year_sick_time_available,
                dd.partial_hours,
                dd.rule_id,
                dd.is_deleted,
                dd.processed_week_number,
                dd.tmp_id,
                dd.All_Years_Worked_Hours,
                dd.First_Worked_Date,
                dd.Am_Customer_Num,
                dd.Is_Covid_Sick_Time,
                dd.Pay_Type_Id,
                dd.Employee_Work_Type,
                dd.Verbiage
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Employee_Accrual_Id = dd.Employee_Accrual_Id
     WHERE      (   ISNULL(id.Client_Id, 0) != ISNULL(dd.Client_Id, 0)
               OR   ISNULL(id.Eor_Employee_Id, 0) != ISNULL(dd.Eor_Employee_Id, 0)
               OR   ISNULL(id.Work_State, '') != ISNULL(dd.Work_State, '')
               OR   ISNULL(id.City, '') != ISNULL(dd.City, '')
               OR   ISNULL(id.Total_Worked_Hours, 0) != ISNULL(dd.Total_Worked_Hours, 0)
               OR   ISNULL(id.Total_Sick_Time_Availble, 0) != ISNULL(dd.Total_Sick_Time_Availble, 0)
               OR   ISNULL(id.Total_Sick_Time_Taken, 0) != ISNULL(dd.Total_Sick_Time_Taken, 0)
               OR   ISNULL(id.Last_Worked_Date, '') != ISNULL(dd.Last_Worked_Date, '')
               OR   ISNULL(id.Last_Paid_Date, '') != ISNULL(dd.Last_Paid_Date, '')
               OR   ISNULL(id.Rehire_Date, '') != ISNULL(dd.Rehire_Date, '')
               OR   ISNULL(id.Last_Run_Date, '') != ISNULL(dd.Last_Run_Date, '')
               OR   ISNULL(id.Num_Worked_Days, 0) != ISNULL(dd.Num_Worked_Days, 0)
               OR   ISNULL(id.Is_Eligible, 0) != ISNULL(dd.Is_Eligible, 0)
               OR   ISNULL(id.prev_year_sick_time_available, 0) != ISNULL(dd.prev_year_sick_time_available, 0)
               OR   ISNULL(id.partial_hours, 0) != ISNULL(dd.partial_hours, 0)
               OR   ISNULL(id.rule_id, 0) != ISNULL(dd.rule_id, 0)
               OR   ISNULL(id.is_deleted, 0) != ISNULL(dd.is_deleted, 0)
               OR   ISNULL(id.processed_week_number, 0) != ISNULL(dd.processed_week_number, 0)
               OR   ISNULL(id.tmp_id, 0) != ISNULL(dd.tmp_id, 0)
               OR   ISNULL(id.All_Years_Worked_Hours, 0) != ISNULL(dd.All_Years_Worked_Hours, 0)
               OR   ISNULL(id.First_Worked_Date, '') != ISNULL(dd.First_Worked_Date, '')
               OR   ISNULL(id.Am_Customer_Num, '') != ISNULL(dd.Am_Customer_Num, '')
               OR   ISNULL(id.Is_Covid_Sick_Time, 0) != ISNULL(dd.Is_Covid_Sick_Time, 0)
               OR   ISNULL(id.Pay_Type_Id, 0) != ISNULL(dd.Pay_Type_Id, 0)
               OR   ISNULL(id.Employee_Work_Type, '') != ISNULL(dd.Employee_Work_Type, '')
               OR   ISNULL(id.Verbiage, '') != ISNULL(dd.Verbiage, ''));
END;

GO

CREATE NONCLUSTERED INDEX [IX_Sick_Time_Accrual_Processed_Data_Client_Id_Eor_Employee_Id_rule_id] ON [CapsPay].[Sick_Time_Accrual_Processed_Data] ([Client_Id], [Eor_Employee_Id], [rule_id]) INCLUDE ([Last_Worked_Date]) WITH (FILLFACTOR=70) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sick_Time_Accrual_Processed_Data_Client_Id_Eor_Employee_Id_Work_State] ON [CapsPay].[Sick_Time_Accrual_Processed_Data] ([Client_Id], [Eor_Employee_Id], [Work_State]) INCLUDE ([City], [Employee_Accrual_Id], [is_deleted], [Is_Eligible], [Last_Paid_Date], [Last_Run_Date], [Last_Worked_Date], [Num_Worked_Days], [partial_hours], [prev_year_sick_time_available], [Rehire_Date], [rule_id], [tmp_id], [Total_Sick_Time_Availble], [Total_Sick_Time_Taken], [Total_Worked_Hours]) WITH (FILLFACTOR=70) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sick_Time_Accrual_Processed_Data_Client_Id_Eor_Employee_Id_Work_State_is_deleted] ON [CapsPay].[Sick_Time_Accrual_Processed_Data] ([Client_Id], [Eor_Employee_Id], [Work_State], [is_deleted]) WITH (FILLFACTOR=70) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sick_Time_Accrual_Processed_Data_Eor_Employee_Id] ON [CapsPay].[Sick_Time_Accrual_Processed_Data] ([Eor_Employee_Id]) INCLUDE ([City], [Client_Id], [Employee_Accrual_Id], [is_deleted], [Is_Eligible], [Last_Paid_Date], [Last_Run_Date], [Last_Worked_Date], [Num_Worked_Days], [partial_hours], [prev_year_sick_time_available], [processed_week_number], [Rehire_Date], [rule_id], [tmp_id], [Total_Sick_Time_Availble], [Total_Sick_Time_Taken], [Total_Worked_Hours], [Work_State]) WITH (FILLFACTOR=70) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sick_Time_Accrual_Processed_Data_Eor_Employee_Id_is_deleted_Last_Run_Date] ON [CapsPay].[Sick_Time_Accrual_Processed_Data] ([Eor_Employee_Id], [is_deleted], [Last_Run_Date]) INCLUDE ([City], [Client_Id], [Is_Eligible], [Num_Worked_Days], [prev_year_sick_time_available], [rule_id], [Total_Sick_Time_Availble], [Total_Sick_Time_Taken], [Total_Worked_Hours], [Work_State]) WITH (FILLFACTOR=70) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sick_Time_Accrual_Processed_Data_is_deleted] ON [CapsPay].[Sick_Time_Accrual_Processed_Data] ([is_deleted]) INCLUDE ([Client_Id], [Employee_Accrual_Id], [Eor_Employee_Id], [Is_Eligible], [Last_Paid_Date], [Last_Run_Date], [Last_Worked_Date], [Num_Worked_Days], [partial_hours], [prev_year_sick_time_available], [rule_id], [tmp_id], [Total_Sick_Time_Availble], [Total_Sick_Time_Taken], [Total_Worked_Hours]) WITH (FILLFACTOR=70) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sick_Time_Accrual_Processed_Data_is_deleted_Last_Run_Date] ON [CapsPay].[Sick_Time_Accrual_Processed_Data] ([is_deleted], [Last_Run_Date]) INCLUDE ([City], [Client_Id], [Eor_Employee_Id], [Is_Eligible], [Num_Worked_Days], [prev_year_sick_time_available], [rule_id], [Total_Sick_Time_Availble], [Total_Sick_Time_Taken], [Total_Worked_Hours], [Work_State]) WITH (FILLFACTOR=70) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sick_Time_Accrual_Processed_Data_Is_Eligible] ON [CapsPay].[Sick_Time_Accrual_Processed_Data] ([Is_Eligible]) INCLUDE ([Client_Id], [Employee_Accrual_Id], [Eor_Employee_Id], [rule_id]) WITH (FILLFACTOR=70) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sick_Time_Accrual_Processed_Data_Last_Run_Date_is_deleted] ON [CapsPay].[Sick_Time_Accrual_Processed_Data] ([Last_Run_Date], [is_deleted]) INCLUDE ([Client_Id], [Eor_Employee_Id], [Work_State], [City], [Total_Worked_Hours], [Total_Sick_Time_Availble], [Total_Sick_Time_Taken], [Last_Worked_Date], [Last_Paid_Date], [Rehire_Date], [Num_Worked_Days], [Is_Eligible], [prev_year_sick_time_available], [partial_hours], [rule_id], [tmp_id], [All_Years_Worked_Hours], [First_Worked_Date]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sick_Time_Accrual_Processed_Data_rule_id] ON [CapsPay].[Sick_Time_Accrual_Processed_Data] ([rule_id]) INCLUDE ([Client_Id], [Employee_Accrual_Id], [Eor_Employee_Id], [is_deleted], [Last_Run_Date], [prev_year_sick_time_available], [Total_Sick_Time_Availble], [Total_Sick_Time_Taken], [Total_Worked_Hours], [Work_State], [City]) WITH (FILLFACTOR=70) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Sick_Time_Accrual_Processed_Data] WITH NOCHECK ADD CONSTRAINT [FK_Sick_Time_Accrual_Processed_Data_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
ALTER TABLE [CapsPay].[Sick_Time_Accrual_Processed_Data] WITH NOCHECK ADD CONSTRAINT [FK_Sick_Time_Accrual_Processed_Data_Eor_Employee_Id_Eo_Eor_Employee] FOREIGN KEY ([Eor_Employee_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee] ([Eor_Employee_Id])
GO
