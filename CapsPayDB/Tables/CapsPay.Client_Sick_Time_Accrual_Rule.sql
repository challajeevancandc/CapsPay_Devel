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
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Client_Sick_Time_Accrual_Rule]
ON [CapsPay].[Client_Sick_Time_Accrual_Rule]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Client_Sick_Time_Accrual_Rule
    (
        Client_Sick_Time_Accrual_Rule_Id,
        Sick_Time_Rule_Id,
        Client_Id,
        Max_Accrual_Per_Year,
        Updated_On,
        Updated_By,
        Update_Count,
        Is_Deleted,
        Effective_Date,
        Employee_Min_Work_Hours,
        Employee_Min_Work_Days,
        Employee_Min_Weekly_Work_Hours,
        Min_Employees_Count,
        Max_Employee_Count,
        Accrual_Min_Hours,
        Accrual_Rate,
        Is_Balance_Carry_Over,
        Is_Payout,
        Is_Carry_On_Rehire,
        Rehired_Days,
        Wait_Period_Days,
        Is_Active,
        Is_Show_On_Check_Stub,
        Balance_Carry_Over_Cap,
        Available_Balance_Cap,
        Front_Load_All_Employees,
        Is_Force_Eligibility,
        Is_Show_Last_Pay_Period_Balance,
        Is_Display_YTD_Sick_Time_Used
    )
    SELECT dd.Client_Sick_Time_Accrual_Rule_Id,
           dd.Sick_Time_Rule_Id,
           dd.Client_Id,
           dd.Max_Accrual_Per_Year,
           dd.Updated_On,
           dd.Updated_By,
           dd.Update_Count,
           dd.Is_Deleted,
           dd.Effective_Date,
           dd.Employee_Min_Work_Hours,
           dd.Employee_Min_Work_Days,
           dd.Employee_Min_Weekly_Work_Hours,
           dd.Min_Employees_Count,
           dd.Max_Employee_Count,
           dd.Accrual_Min_Hours,
           dd.Accrual_Rate,
           dd.Is_Balance_Carry_Over,
           dd.Is_Payout,
           dd.Is_Carry_On_Rehire,
           dd.Rehired_Days,
           dd.Wait_Period_Days,
           dd.Is_Active,
           dd.Is_Show_On_Check_Stub,
           dd.Balance_Carry_Over_Cap,
           dd.Available_Balance_Cap,
           dd.Front_Load_All_Employees,
           dd.Is_Force_Eligibility,
           dd.Is_Show_Last_Pay_Period_Balance,
           dd.Is_Display_YTD_Sick_Time_Used
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Client_Sick_Time_Accrual_Rule_Id = dd.Client_Sick_Time_Accrual_Rule_Id
    WHERE (
              ISNULL(id.Sick_Time_Rule_Id, 0) != ISNULL(dd.Sick_Time_Rule_Id, 0)
              OR ISNULL(id.Client_Id, 0) != ISNULL(dd.Client_Id, 0)
              OR ISNULL(id.Max_Accrual_Per_Year, 0) != ISNULL(dd.Max_Accrual_Per_Year, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Effective_Date, '') != ISNULL(dd.Effective_Date, '')
              OR ISNULL(id.Employee_Min_Work_Hours, 0) != ISNULL(dd.Employee_Min_Work_Hours, 0)
              OR ISNULL(id.Employee_Min_Work_Days, 0) != ISNULL(dd.Employee_Min_Work_Days, 0)
              OR ISNULL(id.Employee_Min_Weekly_Work_Hours, 0) != ISNULL(dd.Employee_Min_Weekly_Work_Hours, 0)
              OR ISNULL(id.Min_Employees_Count, 0) != ISNULL(dd.Min_Employees_Count, 0)
              OR ISNULL(id.Max_Employee_Count, 0) != ISNULL(dd.Max_Employee_Count, 0)
              OR ISNULL(id.Accrual_Min_Hours, 0) != ISNULL(dd.Accrual_Min_Hours, 0)
              OR ISNULL(id.Accrual_Rate, 0) != ISNULL(dd.Accrual_Rate, 0)
              OR ISNULL(id.Is_Balance_Carry_Over, 0) != ISNULL(dd.Is_Balance_Carry_Over, 0)
              OR ISNULL(id.Is_Payout, 0) != ISNULL(dd.Is_Payout, 0)
              OR ISNULL(id.Is_Carry_On_Rehire, 0) != ISNULL(dd.Is_Carry_On_Rehire, 0)
              OR ISNULL(id.Rehired_Days, 0) != ISNULL(dd.Rehired_Days, 0)
              OR ISNULL(id.Wait_Period_Days, 0) != ISNULL(dd.Wait_Period_Days, 0)
              OR ISNULL(id.Is_Active, 0) != ISNULL(dd.Is_Active, 0)
              OR ISNULL(id.Is_Show_On_Check_Stub, 0) != ISNULL(dd.Is_Show_On_Check_Stub, 0)
              OR ISNULL(id.Balance_Carry_Over_Cap, 0) != ISNULL(dd.Balance_Carry_Over_Cap, 0)
              OR ISNULL(id.Available_Balance_Cap, 0) != ISNULL(dd.Available_Balance_Cap, 0)
              OR ISNULL(id.Front_Load_All_Employees, 0) != ISNULL(dd.Front_Load_All_Employees, 0)
              OR ISNULL(id.Is_Force_Eligibility, 0) != ISNULL(dd.Is_Force_Eligibility, 0)
              OR ISNULL(id.Is_Show_Last_Pay_Period_Balance, 0) != ISNULL(dd.Is_Show_Last_Pay_Period_Balance, 0)
              OR ISNULL(id.Is_Display_YTD_Sick_Time_Used, 0) != ISNULL(dd.Is_Display_YTD_Sick_Time_Used, 0)
          );
END;

GO