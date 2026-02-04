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
First_Worked_Date DATE NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pool_Sick_Time_Accrual_Processed_History_Data] ADD CONSTRAINT [PK_Pool_Sick_Time_Accrual_Processed_History_Data] PRIMARY KEY CLUSTERED  ([Pool_Processeed_History_Id]) ON [PRIMARY]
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
CREATE NONCLUSTERED INDEX IX_Pool_History_Pool_Emp_Rule_PaidDate ON [CapsPay].[Pool_Sick_Time_Accrual_Processed_History_Data](Client_Sick_Time_Pool_Id, Eor_Employee_Id,rule_id, Last_Paid_Date)INCLUDE (Pool_Processeed_History_Id, Total_Worked_Hours, Total_Sick_Time_Availble, Total_Sick_Time_Taken, prev_year_sick_time_available, Last_Run_Date, Work_State, City,is_deleted)  ON [PRIMARY]
GO