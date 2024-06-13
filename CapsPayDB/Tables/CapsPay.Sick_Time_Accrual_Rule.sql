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

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Sick_Time_Accrual_Rule]
ON [CapsPay].[Sick_Time_Accrual_Rule]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Sick_Time_Accrual_Rule (Rule_Id,
                                                                      Rule_Name,
                                                                      State,
                                                                      City,
                                                                      Effective_Date,
                                                                      Employee_Min_Work_Hours,
                                                                      Employee_Min_Work_Days,
                                                                      Employee_Min_Weekly_Work_Hours,
                                                                      Min_Employees_Count,
                                                                      Max_Employee_Count,
                                                                      Accrual_Min_Hours,
                                                                      Accrual_Rate,
                                                                      Max_Accrual_Per_Year,
                                                                      Is_Balance_Carry_Over,
                                                                      Is_Payout,
                                                                      Is_Carry_On_Rehire,
                                                                      Wait_Period_Days,
                                                                      Rule_Order,
                                                                      Is_Active,
                                                                      Is_Deleted,
                                                                      is_show_on_check_stub,
                                                                      Balance_Carry_Over_Cap,
                                                                      Available_Balance_Cap,
                                                                      Updated_On,
                                                                      Updated_By,
                                                                      Update_Count,
                                                                      Rehired_Days,
                                                                      Is_Show_Last_Pay_Period_Balance,
                                                                      Is_Display_YTD_Sick_Time_Used)
    SELECT      dd.Rule_Id,
                dd.Rule_Name,
                dd.State,
                dd.City,
                dd.Effective_Date,
                dd.Employee_Min_Work_Hours,
                dd.Employee_Min_Work_Days,
                dd.Employee_Min_Weekly_Work_Hours,
                dd.Min_Employees_Count,
                dd.Max_Employee_Count,
                dd.Accrual_Min_Hours,
                dd.Accrual_Rate,
                dd.Max_Accrual_Per_Year,
                dd.Is_Balance_Carry_Over,
                dd.Is_Payout,
                dd.Is_Carry_On_Rehire,
                dd.Wait_Period_Days,
                dd.Rule_Order,
                dd.Is_Active,
                dd.Is_Deleted,
                dd.is_show_on_check_stub,
                dd.Balance_Carry_Over_Cap,
                dd.Available_Balance_Cap,
                dd.Updated_On,
                dd.Updated_By,
                dd.Update_Count,
                dd.Rehired_Days,
                dd.Is_Show_Last_Pay_Period_Balance,
                dd.Is_Display_YTD_Sick_Time_Used
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Rule_Id = dd.Rule_Id
     WHERE      (   ISNULL(id.Rule_Name, '') != ISNULL(dd.Rule_Name, '')
               OR   ISNULL(id.State, '') != ISNULL(dd.State, '')
               OR   ISNULL(id.City, '') != ISNULL(dd.City, '')
               OR   ISNULL(id.Effective_Date, '') != ISNULL(dd.Effective_Date, '')
               OR   ISNULL(id.Employee_Min_Work_Hours, 0) != ISNULL(dd.Employee_Min_Work_Hours, 0)
               OR   ISNULL(id.Employee_Min_Work_Days, 0) != ISNULL(dd.Employee_Min_Work_Days, 0)
               OR   ISNULL(id.Employee_Min_Weekly_Work_Hours, 0) != ISNULL(dd.Employee_Min_Weekly_Work_Hours, 0)
               OR   ISNULL(id.Min_Employees_Count, 0) != ISNULL(dd.Min_Employees_Count, 0)
               OR   ISNULL(id.Max_Employee_Count, 0) != ISNULL(dd.Max_Employee_Count, 0)
               OR   ISNULL(id.Accrual_Min_Hours, 0) != ISNULL(dd.Accrual_Min_Hours, 0)
               OR   ISNULL(id.Accrual_Rate, 0) != ISNULL(dd.Accrual_Rate, 0)
               OR   ISNULL(id.Max_Accrual_Per_Year, 0) != ISNULL(dd.Max_Accrual_Per_Year, 0)
               OR   ISNULL(id.Is_Balance_Carry_Over, 0) != ISNULL(dd.Is_Balance_Carry_Over, 0)
               OR   ISNULL(id.Is_Payout, 0) != ISNULL(dd.Is_Payout, 0)
               OR   ISNULL(id.Is_Carry_On_Rehire, 0) != ISNULL(dd.Is_Carry_On_Rehire, 0)
               OR   ISNULL(id.Wait_Period_Days, 0) != ISNULL(dd.Wait_Period_Days, 0)
               OR   ISNULL(id.Rule_Order, 0) != ISNULL(dd.Rule_Order, 0)
               OR   ISNULL(id.Is_Active, 0) != ISNULL(dd.Is_Active, 0)
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.is_show_on_check_stub, 0) != ISNULL(dd.is_show_on_check_stub, 0)
               OR   ISNULL(id.Balance_Carry_Over_Cap, 0) != ISNULL(dd.Balance_Carry_Over_Cap, 0)
               OR   ISNULL(id.Available_Balance_Cap, 0) != ISNULL(dd.Available_Balance_Cap, 0)
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
               OR   ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
               OR   ISNULL(id.Rehired_Days, 0) != ISNULL(dd.Rehired_Days, 0)
               OR   ISNULL(id.Is_Show_Last_Pay_Period_Balance, 0) != ISNULL(dd.Is_Show_Last_Pay_Period_Balance, 0)
               OR   ISNULL(id.Is_Display_YTD_Sick_Time_Used, 0) != ISNULL(dd.Is_Display_YTD_Sick_Time_Used, 0));
END;

GO