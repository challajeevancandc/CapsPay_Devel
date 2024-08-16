CREATE TABLE [CapsPay].[Sick_Time_Accrual_Processed_Data_Repair]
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
[Num_Worked_Days] [int] NULL CONSTRAINT [DF_Sick_Time_Accrual_Processed_Data_Repair_Num_Worked_Days] DEFAULT ((0)),
[Is_Eligible] [bit] NULL CONSTRAINT [DF_Sick_Time_Accrual_Processed_Data_Repair_Is_Eligible] DEFAULT ((0)),
[Prev_Year_Sick_Time_Available] [decimal] (18, 6) NULL CONSTRAINT [DF_Sick_Time_Accrual_Processed_Data_Repair_Prev_Year_Sick_Time_Available] DEFAULT ((0)),
[Partial_Hours] [decimal] (18, 6) NULL,
[Rule_Id] [int] NULL,
[Is_Deleted] [bit] NOT NULL CONSTRAINT [DF_Sick_Time_Accrual_Processed_Data_Repair_Is_Deleted] DEFAULT ((0)),
[Processed_Week_Number] [int] NULL,
[Tmp_id] [int] NULL,
All_Years_Worked_Hours DECIMAL(18,6),
First_Worked_Date DATE NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Sick_Time_Accrual_Processed_Data_Repair] ADD CONSTRAINT [PK_Sick_Time_Accrual_Processed_Data_Repair] PRIMARY KEY CLUSTERED  ([Employee_Accrual_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sick_Time_Accrual_Processed_Data_Repair_Client_Id_Eor_Employee_Id_rule_id] ON [CapsPay].[Sick_Time_Accrual_Processed_Data_Repair] ([Client_Id], [Eor_Employee_Id], [rule_id]) INCLUDE ([Last_Worked_Date]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sick_Time_Accrual_Processed_Data_Repair_Client_Id_Eor_Employee_Id_Work_State] ON [CapsPay].[Sick_Time_Accrual_Processed_Data_Repair] ([Client_Id], [Eor_Employee_Id], [Work_State]) INCLUDE ([City], [Employee_Accrual_Id], [is_deleted], [Is_Eligible], [Last_Paid_Date], [Last_Run_Date], [Last_Worked_Date], [Num_Worked_Days], [partial_hours], [prev_year_sick_time_available], [Rehire_Date], [rule_id], [tmp_id], [Total_Sick_Time_Availble], [Total_Sick_Time_Taken], [Total_Worked_Hours]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sick_Time_Accrual_Processed_Data_Repair_Client_Id_Eor_Employee_Id_Work_State_is_deleted] ON [CapsPay].[Sick_Time_Accrual_Processed_Data_Repair] ([Client_Id], [Eor_Employee_Id], [Work_State], [is_deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sick_Time_Accrual_Processed_Data_Repair_Eor_Employee_Id] ON [CapsPay].[Sick_Time_Accrual_Processed_Data_Repair] ([Eor_Employee_Id]) INCLUDE ([City], [Client_Id], [Employee_Accrual_Id], [is_deleted], [Is_Eligible], [Last_Paid_Date], [Last_Run_Date], [Last_Worked_Date], [Num_Worked_Days], [partial_hours], [prev_year_sick_time_available], [processed_week_number], [Rehire_Date], [rule_id], [tmp_id], [Total_Sick_Time_Availble], [Total_Sick_Time_Taken], [Total_Worked_Hours], [Work_State]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sick_Time_Accrual_Processed_Data_Repair_Eor_Employee_Id_is_deleted_Last_Run_Date] ON [CapsPay].[Sick_Time_Accrual_Processed_Data_Repair] ([Eor_Employee_Id], [is_deleted], [Last_Run_Date]) INCLUDE ([City], [Client_Id], [Is_Eligible], [Num_Worked_Days], [prev_year_sick_time_available], [rule_id], [Total_Sick_Time_Availble], [Total_Sick_Time_Taken], [Total_Worked_Hours], [Work_State]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sick_Time_Accrual_Processed_Data_Repair_is_deleted] ON [CapsPay].[Sick_Time_Accrual_Processed_Data_Repair] ([is_deleted]) INCLUDE ([Client_Id], [Employee_Accrual_Id], [Eor_Employee_Id], [Is_Eligible], [Last_Paid_Date], [Last_Run_Date], [Last_Worked_Date], [Num_Worked_Days], [partial_hours], [prev_year_sick_time_available], [rule_id], [tmp_id], [Total_Sick_Time_Availble], [Total_Sick_Time_Taken], [Total_Worked_Hours]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sick_Time_Accrual_Processed_Data_Repair_is_deleted_Last_Run_Date] ON [CapsPay].[Sick_Time_Accrual_Processed_Data_Repair] ([is_deleted], [Last_Run_Date]) INCLUDE ([City], [Client_Id], [Eor_Employee_Id], [Is_Eligible], [Num_Worked_Days], [prev_year_sick_time_available], [rule_id], [Total_Sick_Time_Availble], [Total_Sick_Time_Taken], [Total_Worked_Hours], [Work_State]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sick_Time_Accrual_Processed_Data_Repair_Is_Eligible] ON [CapsPay].[Sick_Time_Accrual_Processed_Data_Repair] ([Is_Eligible]) INCLUDE ([Client_Id], [Employee_Accrual_Id], [Eor_Employee_Id], [rule_id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sick_Time_Accrual_Processed_Data_Repair_rule_id] ON [CapsPay].[Sick_Time_Accrual_Processed_Data_Repair] ([rule_id]) INCLUDE ([Client_Id], [Employee_Accrual_Id], [Eor_Employee_Id], [is_deleted], [Last_Run_Date], [prev_year_sick_time_available], [Total_Sick_Time_Availble], [Total_Sick_Time_Taken], [Total_Worked_Hours]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Sick_Time_Accrual_Processed_Data_Repair] WITH NOCHECK ADD CONSTRAINT [FK_Sick_Time_Accrual_Processed_Data_Repair_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
ALTER TABLE [CapsPay].[Sick_Time_Accrual_Processed_Data_Repair] WITH NOCHECK ADD CONSTRAINT [FK_Sick_Time_Accrual_Processed_Data_Repair_Eor_Employee_Id_Eo_Eor_Employee] FOREIGN KEY ([Eor_Employee_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee] ([Eor_Employee_Id])
GO
