<<<<<<< HEAD
CREATE TABLE [CapsPay].[Pool_Sick_Time_Accrual_Rule]
(
[Pool_Sick_Time_Accrual_Rule_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Client_Sick_Time_Pool_Id] [int] NOT NULL,
[Sick_Time_Rule_Id] [int] NOT NULL,
[Max_Accrual_Per_Year] [int] NULL,
[Effective_Date] [date] NULL,
[Employee_Min_Work_Hours] [int] NULL,
[Employee_Min_Work_Days] [int] NULL,
[Employee_Min_Weekly_Work_Hours] [int] NULL,
[Min_Employees_Count] [int] NULL,
[Max_Employee_Count] [int] NULL,
[Accrual_Min_Hours] [int] NULL,
[Accrual_Rate] [decimal] (4, 2) NULL,
[Is_Balance_Carry_Over] [bit] NULL,
[Is_Payout] [bit] NULL,
[Is_Carry_On_Rehire] [bit] NULL,
[Rehired_Days] [int] NULL,
[Wait_Period_Days] [int] NULL,
[Is_Active] [bit] NULL,
[Is_Show_On_Check_Stub] [bit] NULL,
[Balance_Carry_Over_Cap] [int] NOT NULL,
[Available_Balance_Cap] [int] NOT NULL,
[Front_Load_All_Employees] [int] NULL,
[Is_Force_Eligibility] [bit] NOT NULL DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Update_Count] [int] NULL,
[Is_Deleted] [bit] NULL,
[Eor_Id] [tinyint] NOT NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pool_Sick_Time_Accrual_Rule] ADD CONSTRAINT [PK_Pool_Sick_Time_Accrual_Rule_Pool_Sick_Time_Accrual_Rule_Id] PRIMARY KEY CLUSTERED ([Pool_Sick_Time_Accrual_Rule_Id]) ON [PRIMARY]
GO 
-- Foreign Keys
ALTER TABLE [CapsPay].[Pool_Sick_Time_Accrual_Rule] WITH NOCHECK ADD CONSTRAINT [FK_Pool_Sick_Time_Accrual_Rule_Client_Sick_Time_Pool_Id_Cl_Client_Sick_Time_Pool] FOREIGN KEY ([Client_Sick_Time_Pool_Id]) REFERENCES [CapsPay].[Cl_Client_Sick_Time_Pool] ([Client_Sick_Time_Pool_Id])
GO
ALTER TABLE [CapsPay].[Pool_Sick_Time_Accrual_Rule] WITH NOCHECK ADD CONSTRAINT [FK_Pool_Sick_Time_Accrual_Rule_Eor_Id_Aa_Eor] FOREIGN KEY ([Eor_Id]) REFERENCES [CapsPay].[Aa_Eor] ([Eor_Id])
GO
||||||| merged common ancestors
=======
CREATE TABLE [CapsPay].[Pool_Sick_Time_Accrual_Rule]
(
[Pool_Sick_Time_Accrual_Rule_Id] [int] NOT NULL IDENTITY(1, 1),
[Client_Sick_Time_Pool_Id] [int] NOT NULL,
[Sick_Time_Rule_Id] [int] NOT NULL,
[Max_Accrual_Per_Year] [int] NULL,
[Effective_Date] [date] NULL,
[Employee_Min_Work_Hours] [int] NULL,
[Employee_Min_Work_Days] [int] NULL,
[Employee_Min_Weekly_Work_Hours] [int] NULL,
[Min_Employees_Count] [int] NULL,
[Max_Employee_Count] [int] NULL,
[Accrual_Min_Hours] [int] NULL,
[Accrual_Rate] [decimal] (4, 2) NULL,
[Is_Balance_Carry_Over] [bit] NULL,
[Is_Payout] [bit] NULL,
[Is_Carry_On_Rehire] [bit] NULL,
[Rehired_Days] [int] NULL,
[Wait_Period_Days] [int] NULL,
[Is_Active] [bit] NULL,
[Is_Show_On_Check_Stub] [bit] NULL,
[Balance_Carry_Over_Cap] [int] NOT NULL,
[Available_Balance_Cap] [int] NOT NULL,
[Front_Load_All_Employees] [int] NULL,
[Is_Force_Eligibility] [bit] NOT NULL DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Update_Count] [int] NULL,
[Is_Deleted] [bit] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pool_Sick_Time_Accrual_Rule] ADD CONSTRAINT [PK_Pool_Sick_Time_Accrual_Rule_Pool_Sick_Time_Accrual_Rule_Id] PRIMARY KEY CLUSTERED ([Pool_Sick_Time_Accrual_Rule_Id]) ON [PRIMARY]
GO 
-- Foreign Keys
ALTER TABLE [CapsPay].[Pool_Sick_Time_Accrual_Rule] WITH NOCHECK ADD CONSTRAINT [FK_Pool_Sick_Time_Accrual_Rule_Client_Sick_Time_Pool_Id_Cl_Client_Sick_Time_Pool] FOREIGN KEY ([Client_Sick_Time_Pool_Id]) REFERENCES [CapsPay].[Cl_Client_Sick_Time_Pool] ([Client_Sick_Time_Pool_Id])
GO
>>>>>>> dbcc228aa0f9476b480b6d40958dfd3f5541773e
