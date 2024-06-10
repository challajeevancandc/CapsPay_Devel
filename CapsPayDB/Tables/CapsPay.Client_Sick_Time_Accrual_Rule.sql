CREATE TABLE [CapsPay].[Client_Sick_Time_Accrual_Rule]
(
[Client_Sick_Time_Accrual_Rule_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Sick_Time_Rule_Id] [int] NULL,
[Client_Id] [int] NULL,
[Max_Accrual_Per_Year] [int] NULL,
[Updated_On] [datetime] NULL CONSTRAINT [DF__Client_Si__Updat__0B967E1E] DEFAULT (getdate()),
[Updated_By] [int] NULL,
[Update_Count] [int] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF__Client_Si__Is_De__0C8AA257] DEFAULT ((0)),
[Effective_Date] [date] NULL CONSTRAINT [DF__Client_Si__Effec__1BB7D74E] DEFAULT (NULL),
[Employee_Min_Work_Hours] [int] NULL CONSTRAINT [DF__Client_Si__Emplo__1CABFB87] DEFAULT (NULL),
[Employee_Min_Work_Days] [int] NULL CONSTRAINT [DF__Client_Si__Emplo__1DA01FC0] DEFAULT (NULL),
[Employee_Min_Weekly_Work_Hours] [int] NULL CONSTRAINT [DF__Client_Si__Emplo__1E9443F9] DEFAULT (NULL),
[Min_Employees_Count] [int] NULL CONSTRAINT [DF__Client_Si__Min_E__1F886832] DEFAULT (NULL),
[Max_Employee_Count] [int] NULL CONSTRAINT [DF__Client_Si__Max_E__207C8C6B] DEFAULT (NULL),
[Accrual_Min_Hours] [int] NULL CONSTRAINT [DF__Client_Si__Accru__2170B0A4] DEFAULT (NULL),
[Accrual_Rate] [decimal] (4, 2) NULL CONSTRAINT [DF__Client_Si__Accru__2264D4DD] DEFAULT (NULL),
[Is_Balance_Carry_Over] [bit] NULL CONSTRAINT [DF__Client_Si__Is_Ba__2358F916] DEFAULT ((0)),
[Is_Payout] [bit] NULL CONSTRAINT [DF__Client_Si__Is_Pa__244D1D4F] DEFAULT ((0)),
[Is_Carry_On_Rehire] [bit] NULL CONSTRAINT [DF__Client_Si__Is_Ca__25414188] DEFAULT ((0)),
[Rehired_Days] [int] NULL CONSTRAINT [DF__Client_Si__Rehir__263565C1] DEFAULT (NULL),
[Wait_Period_Days] [int] NULL CONSTRAINT [DF__Client_Si__Wait___272989FA] DEFAULT (NULL),
[Is_Active] [bit] NULL CONSTRAINT [DF__Client_Si__Is_Ac__281DAE33] DEFAULT ((0)),
[Is_Show_On_Check_Stub] [bit] NULL CONSTRAINT [DF__Client_Si__Is_Sh__2911D26C] DEFAULT ((0)),
[Balance_Carry_Over_Cap] [int] NOT NULL CONSTRAINT [DF__Client_Si__Balan__2A05F6A5] DEFAULT ((0)),
[Available_Balance_Cap] [int] NOT NULL CONSTRAINT [DF__Client_Si__Avail__2AFA1ADE] DEFAULT ((0)),
[Front_Load_All_Employees] [int] NULL CONSTRAINT [DF__Client_Si__Front__2BEE3F17] DEFAULT (NULL),
[Is_Force_Eligibility] [bit] NOT NULL CONSTRAINT [DF__Client_Sick_Time_Accrual_Rule_Is_Force_Eligibility] DEFAULT ((0)),
[Is_Show_Last_Pay_Period_Balance] [bit] NULL CONSTRAINT [DF__Client_Sick_Time_Accrual_Rule_Is_Show_Last_Pay_Period_Balance] DEFAULT ((0)),
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
[Is_Display_YTD_Sick_Time_Used] [bit] NULL DEFAULT ((0)),
 CONSTRAINT [PK_Client_Sick_Time_Accrual_Rule] PRIMARY KEY CLUSTERED 
(
	[Client_Sick_Time_Accrual_Rule_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Client_Sick_Time_Accrual_Rule] )
--)
--GO
--ALTER TABLE [CapsPay].[Client_Sick_Time_Accrual_Rule] ADD CONSTRAINT [PK_Client_Sick_Time_Accrual_Rule] PRIMARY KEY CLUSTERED  ([Client_Sick_Time_Accrual_Rule_Id]) ON [PRIMARY]
--GO
ALTER TABLE [CapsPay].[Client_Sick_Time_Accrual_Rule] ADD CONSTRAINT [FK_Client_Sick_Time_Accrual_Rule_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
ALTER TABLE [CapsPay].[Client_Sick_Time_Accrual_Rule] ADD CONSTRAINT [FK_Client_Sick_Time_Accrual_Rule_Sick_Time_Rule_Id_Sick_Time_Accrual_Rule] FOREIGN KEY ([Sick_Time_Rule_Id]) REFERENCES [CapsPay].[Sick_Time_Accrual_Rule] ([Rule_Id])
GO
