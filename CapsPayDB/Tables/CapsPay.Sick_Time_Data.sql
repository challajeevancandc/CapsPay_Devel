CREATE TABLE [CapsPay].[Sick_Time_Data]
(
[Sick_Time_Data_Id] [int] NOT NULL IDENTITY(1, 1),
[Client_Id] [int] NULL,
[Project_Id] [int] NULL,
[Eor_Employee_Id] [int] NULL,
[Invoice_Group_Id] [int] NULL,
[Pay_Sheet_Id] [int] NULL,
[Batch_Id] [int] NULL,
[Timecard_Header_Id] [int] NULL,
[Timecard_Header_Adjusted_From_Id] [int] NULL,
[sick_rule_id] [int] NULL,
[Work_Start_Date] [date] NULL,
[Work_End_Date] [date] NULL,
[Total_Worked_Hours] [decimal] (9, 2) NULL,
[Sick_Time_Hours] [decimal] (8, 2) NULL CONSTRAINT [DF_Sick_Time_Data_Sick_Time_Hours] DEFAULT ((0)),
[Sick_Taken_Hours] [decimal] (9, 2) NULL,
[Is_Sick_Time_Accrual] [bit] NULL CONSTRAINT [DF_Sick_Time_Data_Is_Sick_Time_Accrual] DEFAULT ((1)),
[Work_State] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Zip] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Pay_Date] [date] NULL,
[Pay_Year] [int] NULL,
[Last_Run_Date] [date] NULL
) ON [PRIMARY]

ALTER TABLE [CapsPay].[Sick_Time_Data] ADD CONSTRAINT [PK_Sick_Time_Data] PRIMARY KEY CLUSTERED  ([Sick_Time_Data_Id]) ON [PRIMARY]
GO
