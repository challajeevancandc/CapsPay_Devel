CREATE TABLE [CapsPay].[Sick_Time_Accrual_Caps_Weekly_Data]
(
[Accrual_Data_Id] [int] NOT NULL IDENTITY(11639, 1) NOT FOR REPLICATION,
[Client_Id] [int] NULL,
[Eor_Employee_Id] [int] NULL,
[Work_State] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[City] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Worked_Hours] [decimal] (6, 2) NULL CONSTRAINT [DF_Sick_Time_Accrual_Caps_Weekly_Data_Worked_Hours] DEFAULT ((0.00)),
[Sick_Time_Applied_Hours] [decimal] (6, 2) NULL CONSTRAINT [DF_Sick_Time_Accrual_Caps_Weekly_Data_Sick_Time_Applied_Hours] DEFAULT ((0.00)),
[Last_Worked_Date] [date] NULL,
[Hire_Date] [date] NULL,
[Rehire_Date] [date] NULL,
[Last_Paid_Date] [date] NULL,
[Client_Employee_Count] [int] NULL CONSTRAINT [DF_Sick_Time_Accrual_Caps_Weekly_Data_Client_Employee_Count] DEFAULT ((0)),
[Employee_Work_Days] [int] NULL CONSTRAINT [DF_Sick_Time_Accrual_Caps_Weekly_Data_Employee_Work_Days] DEFAULT ((0)),
[Is_Processed] [bit] NULL CONSTRAINT [DF_Sick_Time_Accrual_Caps_Weekly_Data_Is_Processed] DEFAULT ((0)),
[Last_Run_Date] [date] NULL
)
GO
ALTER TABLE [CapsPay].[Sick_Time_Accrual_Caps_Weekly_Data] ADD CONSTRAINT [PK_Sick_Time_Accrual_Caps_Weekly_Data] PRIMARY KEY CLUSTERED  ([Accrual_Data_Id])
GO
ALTER TABLE [CapsPay].[Sick_Time_Accrual_Caps_Weekly_Data] WITH NOCHECK ADD CONSTRAINT [FK_Sick_Time_Accrual_Caps_Weekly_Data_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
ALTER TABLE [CapsPay].[Sick_Time_Accrual_Caps_Weekly_Data] WITH NOCHECK ADD CONSTRAINT [FK_Sick_Time_Accrual_Caps_Weekly_Data_Eor_Employee_Id_Eo_Eor_Employee] FOREIGN KEY ([Eor_Employee_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee] ([Eor_Employee_Id])
GO
