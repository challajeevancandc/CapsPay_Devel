CREATE TABLE [CapsPay].[Sick_Time_Accrual_Processed_History_Data]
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
[Num_Worked_Days] [int] NULL CONSTRAINT [DF_Sick_Time_Accrual_Processed_History_Data_Num_Worked_Days] DEFAULT ((0)),
[Is_Eligible] [bit] NULL CONSTRAINT [DF_Sick_Time_Accrual_Processed_History_Data_Is_Eligible] DEFAULT ((0)),
[prev_year_sick_time_available] [decimal] (18, 6) NULL CONSTRAINT [DF__sick_time__prev___25BECDC7] DEFAULT ((0)),
[partial_hours] [decimal] (18, 6) NULL,
[rule_id] [int] NULL,
[is_deleted] [bit] NOT NULL CONSTRAINT [DF__Sick_Time__is_de__44EEF70B] DEFAULT ((0)),
[processed_week_number] [int] NULL,
All_Years_Worked_Hours DECIMAL(18,6),
First_Worked_Date DATE NULL,
[Am_Customer_Num] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
Is_Covid_Sick_Time INT NULL CONSTRAINT [DF_Sick_Time_Accrual_Processed_History_Data_Is_Covid_Sick_Time] DEFAULT ((0)),
[Pay_Type_Id] [INT] NULL,
[Employee_Work_Type] [VARCHAR](5) NULL,
[Verbiage] [VARCHAR](100) NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Sick_Time_Accrual_Processed_History_Data] ADD CONSTRAINT [PK_Sick_Time_Accrual_Processed_History_Data] PRIMARY KEY CLUSTERED  ([Processeed_History_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sick_Time_Accrual_Processed_History_Data_Eor_Employee_Id_Is_Eligible_Last_Run_Date] ON [CapsPay].[Sick_Time_Accrual_Processed_History_Data] ([Eor_Employee_Id], [Is_Eligible], [Last_Run_Date]) INCLUDE ([City], [Client_Id], [Processeed_History_Id], [Work_State]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sick_Time_Accrual_Processed_History_Data_is_deleted] ON [CapsPay].[Sick_Time_Accrual_Processed_History_Data] ([is_deleted]) INCLUDE ([Client_Id], [Eor_Employee_Id], [Last_Worked_Date], [rule_id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sick_Time_Accrual_Processed_History_Data_rule_id] ON [CapsPay].[Sick_Time_Accrual_Processed_History_Data] ([rule_id]) INCLUDE ([Client_Id], [Eor_Employee_Id], [prev_year_sick_time_available], [Processeed_History_Id], [Total_Sick_Time_Availble]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Sick_Time_Accrual_Processed_History_Data] WITH NOCHECK ADD CONSTRAINT [FK_Sick_Time_Accrual_Processed_History_Data_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
ALTER TABLE [CapsPay].[Sick_Time_Accrual_Processed_History_Data] WITH NOCHECK ADD CONSTRAINT [FK_Sick_Time_Accrual_Processed_History_Data_Eor_Employee_Id_Eo_Eor_Employee] FOREIGN KEY ([Eor_Employee_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee] ([Eor_Employee_Id])
GO
CREATE NONCLUSTERED INDEX IX_Sick_Process_Emp_Client_Rule_PaidDate ON [CapsPay].[Sick_Time_Accrual_Processed_History_Data](Eor_Employee_Id, Client_Id, rule_id,Last_Paid_Date)INCLUDE(Processeed_History_Id,Total_Sick_Time_Availble,Total_Sick_Time_Taken,prev_year_sick_time_available,Last_Run_Date,Work_State,City,Is_Deleted) ON [PRIMARY]
GO