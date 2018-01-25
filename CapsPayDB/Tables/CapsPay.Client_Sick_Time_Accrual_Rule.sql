CREATE TABLE [CapsPay].[Client_Sick_Time_Accrual_Rule]
(
[Client_Sick_Time_Accrual_Rule_Id] [int] NOT NULL IDENTITY(1, 1),
[Sick_Time_Rule_Id] [int] NULL,
[Client_Id] [int] NULL,
[Max_Accrual_Per_Year] [int] NULL,
[Updated_On] [datetime] NULL CONSTRAINT [DF__Client_Si__Updat__0B967E1E] DEFAULT (getdate()),
[Updated_By] [int] NULL,
[Update_Count] [int] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF__Client_Si__Is_De__0C8AA257] DEFAULT ((0)),
[Effective_Date] [date] NULL CONSTRAINT [DF__Client_Si__Effec__2D176D7A] DEFAULT (NULL),
[Employee_Min_Work_Hours] [int] NULL CONSTRAINT [DF__Client_Si__Emplo__2E0B91B3] DEFAULT (NULL),
[Employee_Min_Work_Days] [int] NULL CONSTRAINT [DF__Client_Si__Emplo__2EFFB5EC] DEFAULT (NULL),
[Employee_Min_Weekly_Work_Hours] [int] NULL CONSTRAINT [DF__Client_Si__Emplo__2FF3DA25] DEFAULT (NULL),
[Min_Employees_Count] [int] NULL CONSTRAINT [DF__Client_Si__Min_E__30E7FE5E] DEFAULT (NULL),
[Max_Employee_Count] [int] NULL CONSTRAINT [DF__Client_Si__Max_E__31DC2297] DEFAULT (NULL),
[Accrual_Min_Hours] [int] NULL CONSTRAINT [DF__Client_Si__Accru__32D046D0] DEFAULT (NULL),
[Accrual_Rate] [decimal] (4, 2) NULL CONSTRAINT [DF__Client_Si__Accru__33C46B09] DEFAULT (NULL),
[Is_Balance_Carry_Over] [bit] NULL CONSTRAINT [DF__Client_Si__Is_Ba__34B88F42] DEFAULT ((0)),
[Is_Payout] [bit] NULL CONSTRAINT [DF__Client_Si__Is_Pa__35ACB37B] DEFAULT ((0)),
[Is_Carry_On_Rehire] [bit] NULL CONSTRAINT [DF__Client_Si__Is_Ca__36A0D7B4] DEFAULT ((0)),
[Rehired_Days] [int] NULL CONSTRAINT [DF__Client_Si__Rehir__3794FBED] DEFAULT (NULL),
[Wait_Period_Days] [int] NULL CONSTRAINT [DF__Client_Si__Wait___38892026] DEFAULT (NULL),
[Is_Active] [bit] NULL CONSTRAINT [DF__Client_Si__Is_Ac__397D445F] DEFAULT ((0)),
[Is_Show_On_Check_Stub] [bit] NULL CONSTRAINT [DF__Client_Si__Is_Sh__3A716898] DEFAULT ((0)),
[Balance_Carry_Over_Cap] [int] NOT NULL CONSTRAINT [DF__Client_Si__Balan__3B658CD1] DEFAULT ((0)),
[Available_Balance_Cap] [int] NOT NULL CONSTRAINT [DF__Client_Si__Avail__3C59B10A] DEFAULT ((0)),
[Front_Load_All_Employees] [int] NULL CONSTRAINT [DF__Client_Si__Front__3D4DD543] DEFAULT (NULL)
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Client_Sick_Time_Accrual_Rule] ADD CONSTRAINT [FK_Client_Sick_Time_Accrual_Rule_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
ALTER TABLE [CapsPay].[Client_Sick_Time_Accrual_Rule] ADD CONSTRAINT [FK_Client_Sick_Time_Accrual_Rule_Sick_Time_Rule_Id_Sick_Time_Accrual_Rule] FOREIGN KEY ([Sick_Time_Rule_Id]) REFERENCES [CapsPay].[Sick_Time_Accrual_Rule] ([Rule_Id])
GO
