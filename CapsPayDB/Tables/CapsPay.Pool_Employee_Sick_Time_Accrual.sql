CREATE TABLE [CapsPay].[Pool_Employee_Sick_Time_Accrual]
(
[Pool_Employee_Sick_Time_Accrual_Id] [bigint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Sick_Time_Rule_Id] [bigint] NOT NULL,
[Client_Sick_Time_Pool_Id] [int] NOT NULL,
[Eor_Employee_Id] [bigint] NOT NULL,
[Max_Accrual_Per_Year] [int] NULL,
[Is_Apply_Sick_Time] [bit] NULL CONSTRAINT [DF_Pool_Employee_Sick_Time_Accrual_Is_Apply_Sick_Time] DEFAULT ((1)),
[Updated_On] [datetime] NULL CONSTRAINT [DF_Pool_Employee_Sick_Time_Accrual_Updated_On] DEFAULT (getdate()),
[Updated_By] [int] NULL CONSTRAINT [DF_Pool_Employee_Sick_Time_Accrual_Updated_By] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Pool_Employee_Sick_Time_Accrual_Update_Count] DEFAULT ((0)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Pool_Employee_Sick_Time_Accrual_Is_Deleted] DEFAULT ((0)),
[Available_Balance_Cap] [int] NOT NULL CONSTRAINT [DF_Pool_Employee_Sick_Time_Accrual_Available_Balance_Cap] DEFAULT ((0)),
[Front_Load_Hours] [int] NULL CONSTRAINT [DF_Pool_Employee_Sick_Time_Accrual_Front_Load_Hours] DEFAULT (NULL),
[Is_Force_Eligibility] [bit] NOT NULL CONSTRAINT [DF_Pool_Employee_Sick_Time_Accrual_Is_Force_Eligibility] DEFAULT ((0))
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pool_Employee_Sick_Time_Accrual] ADD CONSTRAINT [PK_Pool_Employee_Sick_Time_Accrual] PRIMARY KEY CLUSTERED  ([Pool_Employee_Sick_Time_Accrual_Id]) ON [PRIMARY]
GO
