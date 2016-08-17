CREATE TABLE [CapsPay].[Sick_Time_Accrual_Processed_Data]
(
[Employee_Accrual_Id] [int] NOT NULL IDENTITY(18027, 1) NOT FOR REPLICATION,
[Client_Id] [int] NULL,
[Eor_Employee_Id] [int] NULL,
[Work_State] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[City] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Total_Worked_Hours] [decimal] (8, 2) NULL,
[Total_Sick_Time_Availble] [decimal] (8, 2) NULL,
[Total_Sick_Time_Taken] [decimal] (8, 2) NULL,
[Last_Worked_Date] [date] NULL,
[Last_Paid_Date] [date] NULL,
[Rehire_Date] [date] NULL,
[Last_Run_Date] [date] NULL,
[Num_Worked_Days] [int] NULL CONSTRAINT [DF_Sick_Time_Accrual_Processed_Data_Num_Worked_Days] DEFAULT ((0)),
[Is_Eligible] [bit] NULL CONSTRAINT [DF_Sick_Time_Accrual_Processed_Data_Is_Eligible] DEFAULT ((0)),
[prev_year_sick_time_available] [decimal] (8, 2) NOT NULL CONSTRAINT [DF__sick_time__prev___23D68555] DEFAULT ((0))
)
GO
ALTER TABLE [CapsPay].[Sick_Time_Accrual_Processed_Data] ADD CONSTRAINT [PK_Sick_Time_Accrual_Processed_Data] PRIMARY KEY CLUSTERED  ([Employee_Accrual_Id])
GO
ALTER TABLE [CapsPay].[Sick_Time_Accrual_Processed_Data] WITH NOCHECK ADD CONSTRAINT [FK_Sick_Time_Accrual_Processed_Data_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
ALTER TABLE [CapsPay].[Sick_Time_Accrual_Processed_Data] WITH NOCHECK ADD CONSTRAINT [FK_Sick_Time_Accrual_Processed_Data_Eor_Employee_Id_Eo_Eor_Employee] FOREIGN KEY ([Eor_Employee_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee] ([Eor_Employee_Id])
GO
