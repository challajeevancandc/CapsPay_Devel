CREATE TABLE [CapsPay].[Sick_Time_Accrual_Processed_History_Data_Revised]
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
[Num_Worked_Days] [int] NULL CONSTRAINT [DF_Sick_Time_Accrual_Processed_History_Data_Revised_Num_Worked_Days] DEFAULT ((0)),
[Is_Eligible] [bit] NULL CONSTRAINT [DF_Sick_Time_Accrual_Processed_History_Data_Revised_Is_Eligible] DEFAULT ((0)),
[prev_year_sick_time_available] [decimal] (18, 6) NULL CONSTRAINT [DF__Sick_Time__prev___263565C1] DEFAULT ((0)),
[partial_hours] [decimal] (18, 6) NULL,
[rule_id] [int] NULL,
[is_deleted] [bit] NOT NULL CONSTRAINT [DF__Sick_Time__is_de__Sick_Time_Accrual_Processed_History_Data_Revised] DEFAULT ((0)),
[processed_week_number] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Sick_Time_Accrual_Processed_History_Data_Revised] ADD CONSTRAINT [PK_Sick_Time_Accrual_Processed_History_Data_Revised] PRIMARY KEY CLUSTERED  ([Processeed_History_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sick_Time_Accrual_Processed_History_Data_Revised_Client_Id_Eor_Employee_Id_rule_id] ON [CapsPay].[Sick_Time_Accrual_Processed_History_Data_Revised] ([Client_Id], [Eor_Employee_Id], [rule_id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sick_Time_Accrual_Processed_History_Data_Revised_is_deleted] ON [CapsPay].[Sick_Time_Accrual_Processed_History_Data_Revised] ([is_deleted]) INCLUDE ([Client_Id], [Eor_Employee_Id], [Last_Worked_Date], [rule_id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Sick_Time_Accrual_Processed_History_Data_Revised] WITH NOCHECK ADD CONSTRAINT [FK_Sick_Time_Accrual_Processed_History_Data_Revised_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
ALTER TABLE [CapsPay].[Sick_Time_Accrual_Processed_History_Data_Revised] WITH NOCHECK ADD CONSTRAINT [FK_Sick_Time_Accrual_Processed_History_Data_Revised_Eor_Employee_Id_Eo_Eor_Employee] FOREIGN KEY ([Eor_Employee_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee] ([Eor_Employee_Id])
GO
