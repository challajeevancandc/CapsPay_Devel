CREATE TABLE [CapsPay].[Sick_Time_Accrual_Processed_History_Data_Repair]
(
[Processeed_History_Id] [int] NOT NULL IDENTITY(19199, 1) NOT FOR REPLICATION,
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
[Num_Worked_Days] [int] NULL CONSTRAINT [DF_Sick_Time_Accrual_Processed_History_Data_Repair_Num_Worked_Days] DEFAULT ((0)),
[Is_Eligible] [bit] NULL CONSTRAINT [DF_Sick_Time_Accrual_Processed_History_Data_Repair_Is_Eligible] DEFAULT ((0)),
[Prev_Year_Sick_Time_Available] [decimal] (18, 6) NULL CONSTRAINT [DF_Sick_Time_Accrual_Processed_History_Data_Repair_Prev_Year_Sick_Time_Available] DEFAULT ((0)),
[Partial_Hours] [decimal] (18, 6) NULL,
[Rule_Id] [int] NULL,
[Is_Deleted] [bit] NOT NULL CONSTRAINT [DF_Sick_Time_Accrual_Processed_History_Data_Repair_Is_Deleted] DEFAULT ((0)),
[Processed_Week_Number] [int] NULL,
All_Years_Worked_Hours DECIMAL(18,6),
First_Worked_Date DATE NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Sick_Time_Accrual_Processed_History_Data_Repair] ADD CONSTRAINT [PK_Sick_Time_Accrual_Processed_History_Data_Repair] PRIMARY KEY CLUSTERED  ([Processeed_History_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sick_Time_Accrual_Processed_History_Data_Repair_Eor_Employee_Id_Is_Eligible_Last_Run_Date] ON [CapsPay].[Sick_Time_Accrual_Processed_History_Data_Repair] ([Eor_Employee_Id], [Is_Eligible], [Last_Run_Date]) INCLUDE ([City], [Client_Id], [Processeed_History_Id], [Work_State]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sick_Time_Accrual_Processed_History_Data_Repair_Is_Deleted] ON [CapsPay].[Sick_Time_Accrual_Processed_History_Data_Repair] ([Is_Deleted]) INCLUDE ([Client_Id], [Eor_Employee_Id], [Last_Worked_Date], [rule_id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sick_Time_Accrual_Processed_History_Data_Repair_rule_id] ON [CapsPay].[Sick_Time_Accrual_Processed_History_Data_Repair] ([rule_id]) INCLUDE ([Client_Id], [Eor_Employee_Id], [Prev_Year_Sick_Time_Available], [Processeed_History_Id], [Total_Sick_Time_Availble]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Sick_Time_Accrual_Processed_History_Data_Repair] WITH NOCHECK ADD CONSTRAINT [FK_Sick_Time_Accrual_Processed_History_Data_Repair_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
ALTER TABLE [CapsPay].[Sick_Time_Accrual_Processed_History_Data_Repair] WITH NOCHECK ADD CONSTRAINT [FK_Sick_Time_Accrual_Processed_History_Data_Repair_Eor_Employee_Id_Eo_Eor_Employee] FOREIGN KEY ([Eor_Employee_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee] ([Eor_Employee_Id])
GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Sick_Time_Accrual_Processed_History_Data_Repair]
ON [CapsPay].[Sick_Time_Accrual_Processed_History_Data_Repair]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Sick_Time_Accrual_Processed_History_Data_Repair (Processeed_History_Id,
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
                                                                                               Prev_Year_Sick_Time_Available,
                                                                                               Partial_Hours,
                                                                                               Rule_Id,
                                                                                               Is_Deleted,
                                                                                               Processed_Week_Number,
                                                                                               All_Years_Worked_Hours,
                                                                                               First_Worked_Date)
    SELECT      dd.Processeed_History_Id,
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
                dd.Prev_Year_Sick_Time_Available,
                dd.Partial_Hours,
                dd.Rule_Id,
                dd.Is_Deleted,
                dd.Processed_Week_Number,
                dd.All_Years_Worked_Hours,
                dd.First_Worked_Date
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Processeed_History_Id = dd.Processeed_History_Id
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
               OR   ISNULL(id.Prev_Year_Sick_Time_Available, 0) != ISNULL(dd.Prev_Year_Sick_Time_Available, 0)
               OR   ISNULL(id.Partial_Hours, 0) != ISNULL(dd.Partial_Hours, 0)
               OR   ISNULL(id.Rule_Id, 0) != ISNULL(dd.Rule_Id, 0)
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Processed_Week_Number, 0) != ISNULL(dd.Processed_Week_Number, 0)
               OR   ISNULL(id.All_Years_Worked_Hours, 0) != ISNULL(dd.All_Years_Worked_Hours, 0)
               OR   ISNULL(id.First_Worked_Date, '') != ISNULL(dd.First_Worked_Date, ''));
END;

GO