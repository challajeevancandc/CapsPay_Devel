CREATE TABLE [CapsPay].[Pool_Sick_Time_Accrual_Processed_History_Data]
(
[Pool_Processeed_History_Id] [int] NOT NULL IDENTITY(19199, 1) NOT FOR REPLICATION,
[Client_Sick_Time_Pool_Id] [int] NULL,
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
[Num_Worked_Days] [int] NULL CONSTRAINT [DF_Pool_Sick_Time_Accrual_Processed_History_Data_Num_Worked_Days] DEFAULT ((0)),
[Is_Eligible] [bit] NULL CONSTRAINT [DF_Pool_Sick_Time_Accrual_Processed_History_Data_Is_Eligible] DEFAULT ((0)),
[prev_year_sick_time_available] [decimal] (18, 6) NULL CONSTRAINT [DF_Pool_Sick_Time_Accrual_Processed_History_Data_prev_year_sick_time_available] DEFAULT ((0)),
[partial_hours] [decimal] (18, 6) NULL,
[rule_id] [int] NULL,
[is_deleted] [bit] NOT NULL CONSTRAINT [DF_Pool_Sick_Time_Accrual_Processed_History_Data_is_deleted] DEFAULT ((0)),
[processed_week_number] [int] NULL,
All_Years_Worked_Hours DECIMAL(18,6),
First_Worked_Date DATE NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pool_Sick_Time_Accrual_Processed_History_Data] ADD CONSTRAINT [PK_Pool_Sick_Time_Accrual_Processed_History_Data] PRIMARY KEY CLUSTERED  ([Pool_Processeed_History_Id]) ON [PRIMARY]
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Pool_Sick_Time_Accrual_Processed_History_Data]
ON [CapsPay].[Pool_Sick_Time_Accrual_Processed_History_Data]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Pool_Sick_Time_Accrual_Processed_History_Data
    (
        Pool_Processeed_History_Id,
        Client_Sick_Time_Pool_Id,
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
        All_Years_Worked_Hours,
        First_Worked_Date
    )
    SELECT dd.Pool_Processeed_History_Id,
           dd.Client_Sick_Time_Pool_Id,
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
           dd.All_Years_Worked_Hours,
           dd.First_Worked_Date
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Pool_Processeed_History_Id = dd.Pool_Processeed_History_Id
    WHERE (
              ISNULL(id.Client_Sick_Time_Pool_Id, 0) != ISNULL(dd.Client_Sick_Time_Pool_Id, 0)
              OR ISNULL(id.Eor_Employee_Id, 0) != ISNULL(dd.Eor_Employee_Id, 0)
              OR ISNULL(id.Work_State, '') != ISNULL(dd.Work_State, '')
              OR ISNULL(id.City, '') != ISNULL(dd.City, '')
              OR ISNULL(id.Total_Worked_Hours, 0) != ISNULL(dd.Total_Worked_Hours, 0)
              OR ISNULL(id.Total_Sick_Time_Availble, 0) != ISNULL(dd.Total_Sick_Time_Availble, 0)
              OR ISNULL(id.Total_Sick_Time_Taken, 0) != ISNULL(dd.Total_Sick_Time_Taken, 0)
              OR ISNULL(id.Last_Worked_Date, '') != ISNULL(dd.Last_Worked_Date, '')
              OR ISNULL(id.Last_Paid_Date, '') != ISNULL(dd.Last_Paid_Date, '')
              OR ISNULL(id.Rehire_Date, '') != ISNULL(dd.Rehire_Date, '')
              OR ISNULL(id.Last_Run_Date, '') != ISNULL(dd.Last_Run_Date, '')
              OR ISNULL(id.Num_Worked_Days, 0) != ISNULL(dd.Num_Worked_Days, 0)
              OR ISNULL(id.Is_Eligible, 0) != ISNULL(dd.Is_Eligible, 0)
              OR ISNULL(id.prev_year_sick_time_available, 0) != ISNULL(dd.prev_year_sick_time_available, 0)
              OR ISNULL(id.partial_hours, 0) != ISNULL(dd.partial_hours, 0)
              OR ISNULL(id.rule_id, 0) != ISNULL(dd.rule_id, 0)
              OR ISNULL(id.is_deleted, 0) != ISNULL(dd.is_deleted, 0)
              OR ISNULL(id.processed_week_number, 0) != ISNULL(dd.processed_week_number, 0)
              OR ISNULL(id.All_Years_Worked_Hours, 0) != ISNULL(dd.All_Years_Worked_Hours, 0)
              OR ISNULL(id.First_Worked_Date, '') != ISNULL(dd.First_Worked_Date, '')
          );
END;
GO
CREATE NONCLUSTERED INDEX [IX_Pool_Sick_Time_Accrual_Processed_History_Data_Eor_Employee_Id_Is_Eligible_Last_Paid_Date] ON [CapsPay].[Pool_Sick_Time_Accrual_Processed_History_Data] ([Eor_Employee_Id], [Is_Eligible], [Last_Paid_Date]) INCLUDE ([City], [Client_Sick_Time_Pool_Id], [Pool_Processeed_History_Id], [Work_State],rule_id,Last_Run_Date,is_deleted) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pool_Sick_Time_Accrual_Processed_History_Data_Eor_Employee_Id_Is_Eligible_Last_Run_Date] ON [CapsPay].[Pool_Sick_Time_Accrual_Processed_History_Data] ([Eor_Employee_Id], [Is_Eligible], [Last_Run_Date]) INCLUDE ([City], [Client_Sick_Time_Pool_Id], [Pool_Processeed_History_Id], [Work_State],rule_id,Last_Paid_Date,is_deleted) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pool_Sick_Time_Accrual_Processed_History_Data_is_deleted] ON [CapsPay].[Pool_Sick_Time_Accrual_Processed_History_Data] ([is_deleted]) INCLUDE ([Client_Sick_Time_Pool_Id], [Eor_Employee_Id], [Work_State], [City], [Last_Worked_Date], [Last_Paid_Date], [rule_id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pool_Sick_Time_Accrual_Processed_History_Data_rule_id] ON [CapsPay].[Pool_Sick_Time_Accrual_Processed_History_Data] ([rule_id]) INCLUDE ([Client_Sick_Time_Pool_Id], [Eor_Employee_Id], [prev_year_sick_time_available], [Pool_Processeed_History_Id], [Total_Sick_Time_Availble]) ON [PRIMARY]
GO
--ALTER TABLE [CapsPay].[Pool_Sick_Time_Accrual_Processed_History_Data] WITH NOCHECK ADD CONSTRAINT [FK_Pool_Sick_Time_Accrual_Processed_History_Data_Client_Sick_Time_Pool_Id_Cl_Client] FOREIGN KEY ([Client_Sick_Time_Pool_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Sick_Time_Pool_Id])
--GO
ALTER TABLE [CapsPay].[Pool_Sick_Time_Accrual_Processed_History_Data] WITH NOCHECK ADD CONSTRAINT [FK_Pool_Sick_Time_Accrual_Processed_History_Data_Eor_Employee_Id_Eo_Eor_Employee] FOREIGN KEY ([Eor_Employee_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee] ([Eor_Employee_Id])
GO
