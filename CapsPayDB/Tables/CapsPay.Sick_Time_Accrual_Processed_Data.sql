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
[Verbiage] [VARCHAR](100) NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Sick_Time_Accrual_Processed_Data] ADD CONSTRAINT [PK_Sick_Time_Accrual_Processed_Data] PRIMARY KEY CLUSTERED ([Employee_Accrual_Id]) WITH (FILLFACTOR=70) ON [PRIMARY]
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
