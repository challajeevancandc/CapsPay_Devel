CREATE TABLE [CapsPay].[Sick_Time_Accrual_Rule]
(
[Rule_Id] [INT] NOT NULL IDENTITY(4, 1) NOT FOR REPLICATION,
[Rule_Name] [VARCHAR] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[State] [VARCHAR] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[City] [VARCHAR] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Effective_Date] [DATE] NULL,
[Employee_Min_Work_Hours] [INT] NULL CONSTRAINT [DF_Sick_Time_Accrual_Rule_Employee_Min_Work_Hours] DEFAULT ((0)),
[Employee_Min_Work_Days] [INT] NULL CONSTRAINT [DF_Sick_Time_Accrual_Rule_Employee_Min_Work_Days] DEFAULT ((0)),
[Employee_Min_Weekly_Work_Hours] [INT] NULL CONSTRAINT [DF_Sick_Time_Accrual_Rule_Employee_Min_Weekly_Work_Hours] DEFAULT ((0)),
[Min_Employees_Count] [INT] NULL,
[Max_Employee_Count] [INT] NULL,
[Accrual_Min_Hours] [INT] NULL,
[Accrual_Rate] [DECIMAL] (6, 4) NULL,
[Max_Accrual_Per_Year] [INT] NULL,
[Is_Balance_Carry_Over] [BIT] NULL CONSTRAINT [DF_Sick_Time_Accrual_Rule_Is_Balance_Carry_Over] DEFAULT ((0)),
[Is_Payout] [BIT] NULL CONSTRAINT [DF_Sick_Time_Accrual_Rule_Is_Payout] DEFAULT ((1)),
[Is_Carry_On_Rehire] [bit] NULL CONSTRAINT [DF_Sick_Time_Accrual_Rule_Is_Carry_On_Rehire] DEFAULT ((0)),
[Wait_Period_Days] [int] NULL CONSTRAINT [DF_Sick_Time_Accrual_Rule_Wait_Period_Days] DEFAULT ((0)),
[Rule_Order] [int] NULL CONSTRAINT [DF_Sick_Time_Accrual_Rule_Rule_Order] DEFAULT ((0)),
[Is_Active] [bit] NULL CONSTRAINT [DF_Sick_Time_Accrual_Rule_Is_Active] DEFAULT ((0)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Sick_Time_Accrual_Rule_Is_Deleted] DEFAULT ((0)),
[is_show_on_check_stub] [bit] NOT NULL CONSTRAINT [DF__Sick_Time__is_sh__48F49219] DEFAULT ((1)),
[Balance_Carry_Over_Cap] [int] NOT NULL CONSTRAINT [DF__Sick_Time__Balan__3D4DD543] DEFAULT ((0)),
[Available_Balance_Cap] [int] NOT NULL CONSTRAINT [DF__Sick_Time__Avail__3E41F97C] DEFAULT ((0)),
[Updated_On] [datetime] NOT NULL CONSTRAINT [DF__Sick_Time__Updat__3F361DB5] DEFAULT (getdate()),
[Updated_By] [int] NULL CONSTRAINT [DF__Sick_Time__Updat__402A41EE] DEFAULT (NULL),
[Update_Count] [int] NOT NULL CONSTRAINT [DF__Sick_Time__Updat__411E6627] DEFAULT ((0)),
[Rehired_Days] [int] NULL CONSTRAINT [DF__Sick_Time__Rehir__6467A264] DEFAULT (NULL),
[Is_Show_Last_Pay_Period_Balance] [bit] NULL CONSTRAINT [DF__Sick_Time_Accrual_Rule_Is_Show_Last_Pay_Period_Balance] DEFAULT ((0)),
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
[Is_Display_YTD_Sick_Time_Used] [BIT] NULL DEFAULT ((0)),
 CONSTRAINT [PK_Sick_Time_Accrual_Rule] PRIMARY KEY CLUSTERED 
(
	[Rule_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Sick_Time_Accrual_Rule] )
--)
--GO
--ALTER TABLE [CapsPay].[Sick_Time_Accrual_Rule] ADD CONSTRAINT [PK_Sick_Time_Accrual_Rule] PRIMARY KEY CLUSTERED  ([Rule_Id]) ON [PRIMARY]
--GO
