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
[Is_Force_Eligibility] [bit] NOT NULL CONSTRAINT [DF__Pool_Sick_Time_Accrual_Rule_Is_Force_Eligibility] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Update_Count] [int] NULL,
[Is_Deleted] [bit] NULL,
[Eor_Id] [tinyint] NOT NULL,
[Is_Show_Last_Pay_Period_Balance] [bit] NULL CONSTRAINT [DF__Pool_Sick_Time_Accrual_Rule_Is_Show_Last_Pay_Period_Balance] DEFAULT ((0)),
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
[Is_Display_YTD_Sick_Time_Used] [bit] NULL DEFAULT ((0)),
 CONSTRAINT [PK_Pool_Sick_Time_Accrual_Rule_Pool_Sick_Time_Accrual_Rule_Id] PRIMARY KEY CLUSTERED 
(
	[Pool_Sick_Time_Accrual_Rule_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Pool_Sick_Time_Accrual_Rule] )
--)
--GO
--ALTER TABLE [CapsPay].[Pool_Sick_Time_Accrual_Rule] ADD CONSTRAINT [PK_Pool_Sick_Time_Accrual_Rule_Pool_Sick_Time_Accrual_Rule_Id] PRIMARY KEY CLUSTERED ([Pool_Sick_Time_Accrual_Rule_Id]) ON [PRIMARY]
--GO 
-- Foreign Keys
ALTER TABLE [CapsPay].[Pool_Sick_Time_Accrual_Rule] WITH NOCHECK ADD CONSTRAINT [FK_Pool_Sick_Time_Accrual_Rule_Client_Sick_Time_Pool_Id_Cl_Client_Sick_Time_Pool] FOREIGN KEY ([Client_Sick_Time_Pool_Id]) REFERENCES [CapsPay].[Cl_Client_Sick_Time_Pool] ([Client_Sick_Time_Pool_Id])
GO
ALTER TABLE [CapsPay].[Pool_Sick_Time_Accrual_Rule] WITH NOCHECK ADD CONSTRAINT [FK_Pool_Sick_Time_Accrual_Rule_Eor_Id_Aa_Eor] FOREIGN KEY ([Eor_Id]) REFERENCES [CapsPay].[Aa_Eor] ([Eor_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Pool_Sick_Time_Accrual_Rule]
ON [CapsPay].[Pool_Sick_Time_Accrual_Rule]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Pool_Sick_Time_Accrual_Rule
    (
        Pool_Sick_Time_Accrual_Rule_Id,
        Client_Sick_Time_Pool_Id,
        Sick_Time_Rule_Id,
        Max_Accrual_Per_Year,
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
        Updated_On,
        Updated_By,
        Update_Count,
        Is_Deleted,
        Eor_Id,
        Is_Show_Last_Pay_Period_Balance,
        Is_Display_YTD_Sick_Time_Used
    )
    SELECT dd.Pool_Sick_Time_Accrual_Rule_Id,
           dd.Client_Sick_Time_Pool_Id,
           dd.Sick_Time_Rule_Id,
           dd.Max_Accrual_Per_Year,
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
           dd.Updated_On,
           dd.Updated_By,
           dd.Update_Count,
           dd.Is_Deleted,
           dd.Eor_Id,
           dd.Is_Show_Last_Pay_Period_Balance,
           dd.Is_Display_YTD_Sick_Time_Used
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Pool_Sick_Time_Accrual_Rule_Id = dd.Pool_Sick_Time_Accrual_Rule_Id
    WHERE (
              ISNULL(id.Client_Sick_Time_Pool_Id, 0) != ISNULL(dd.Client_Sick_Time_Pool_Id, 0)
              OR ISNULL(id.Sick_Time_Rule_Id, 0) != ISNULL(dd.Sick_Time_Rule_Id, 0)
              OR ISNULL(id.Max_Accrual_Per_Year, 0) != ISNULL(dd.Max_Accrual_Per_Year, 0)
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
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Eor_Id, 0) != ISNULL(dd.Eor_Id, 0)
              OR ISNULL(id.Is_Show_Last_Pay_Period_Balance, 0) != ISNULL(dd.Is_Show_Last_Pay_Period_Balance, 0)
              OR ISNULL(id.Is_Display_YTD_Sick_Time_Used, 0) != ISNULL(dd.Is_Display_YTD_Sick_Time_Used, 0)
          );
END;
GO
