IF NOT EXISTS(SELECT 1 FROM CapsPay.Sick_Time_Accrual_Rule WHERE rule_name IN ('CA West Hollywood Compensated Sick','CA West Hollywood Compensated PTO','CA West Hollywood Uncompensated Leave'))
BEGIN

/* 
Insert statement for CA West Hollywood Compensated Sick
*/
INSERT INTO CapsPay.Sick_Time_Accrual_Rule
(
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
    Is_Show_Last_Pay_Period_Balance
)
VALUES
(   
	'CA West Hollywood Compensated Sick',    -- Rule_Name - varchar(100)
    'CA',    -- State - varchar(20)
    'West Hollywood',    -- City - varchar(50)
    '2022-07-01',    -- Effective_Date - date 
    0, -- Employee_Min_Work_Hours - int
    0, -- Employee_Min_Work_Days - int
    0, -- Employee_Min_Weekly_Work_Hours - int
    0,    -- Min_Employees_Count - int
    0,    -- Max_Employee_Count - int
    1,    -- Accrual_Min_Hours - int
    0.0235,    -- Accrual_Rate - decimal(4, 2)
    96,    -- Max_Accrual_Per_Year - int
    1, -- Is_Balance_Carry_Over - bit
    0, -- Is_Payout - bit
    1, -- Is_Carry_On_Rehire - bit
    90, -- Wait_Period_Days - int
    0, -- Rule_Order - int
    1, -- Is_Active - bit
    0, -- Is_Deleted - bit
    0, -- is_show_on_check_stub - bit
    96, -- Balance_Carry_Over_Cap - int
    48, -- Available_Balance_Cap - int
    GETDATE(), -- Updated_On - datetime
    10347, -- Updated_By - int
    0, -- Update_Count - int
    365, -- Rehired_Days - int
    0  -- Is_Show_Last_Pay_Period_Balance - bit
    )

	/*
	Insert statement for CA West Hollywood Compensated PTO
	*/
INSERT INTO CapsPay.Sick_Time_Accrual_Rule
(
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
    Is_Show_Last_Pay_Period_Balance
)
VALUES
(   
	'CA West Hollywood Compensated PTO',    -- Rule_Name - varchar(100)
    'CA',    -- State - varchar(20)
    'West Hollywood',    -- City - varchar(50)
    '2022-07-01',    -- Effective_Date - date 
    0, -- Employee_Min_Work_Hours - int
    0, -- Employee_Min_Work_Days - int
    0, -- Employee_Min_Weekly_Work_Hours - int
    0,    -- Min_Employees_Count - int
    0,    -- Max_Employee_Count - int
    1,    -- Accrual_Min_Hours - int
    0.0235,    -- Accrual_Rate - decimal(4, 2)
    96,    -- Max_Accrual_Per_Year - int
    1, -- Is_Balance_Carry_Over - bit
    0, -- Is_Payout - bit
    1, -- Is_Carry_On_Rehire - bit
    90, -- Wait_Period_Days - int
    0, -- Rule_Order - int
    1, -- Is_Active - bit
    0, -- Is_Deleted - bit
    0, -- is_show_on_check_stub - bit
    96, -- Balance_Carry_Over_Cap - int
    48, -- Available_Balance_Cap - int
    GETDATE(), -- Updated_On - datetime
    10347, -- Updated_By - int
    0, -- Update_Count - int
    365, -- Rehired_Days - int
    0  -- Is_Show_Last_Pay_Period_Balance - bit
    )

/*
Insert statement for CA West Hollywood Uncompensated Leave
*/
INSERT INTO CapsPay.Sick_Time_Accrual_Rule
(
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
    Is_Show_Last_Pay_Period_Balance
)
VALUES
(   
	'CA West Hollywood Uncompensated Leave',    -- Rule_Name - varchar(100)
    'CA',    -- State - varchar(20)
    'West Hollywood',    -- City - varchar(50)
    '2022-07-01',    -- Effective_Date - date 
    0, -- Employee_Min_Work_Hours - int
    0, -- Employee_Min_Work_Days - int
    0, -- Employee_Min_Weekly_Work_Hours - int
    0,    -- Min_Employees_Count - int
    0,    -- Max_Employee_Count - int
    1,    -- Accrual_Min_Hours - int
    0.039,    -- Accrual_Rate - decimal(4, 2)
    80,    -- Max_Accrual_Per_Year - int
    1, -- Is_Balance_Carry_Over - bit
    0, -- Is_Payout - bit
    1, -- Is_Carry_On_Rehire - bit
    180, -- Wait_Period_Days - int
    0, -- Rule_Order - int
    1, -- Is_Active - bit
    0, -- Is_Deleted - bit
    0, -- is_show_on_check_stub - bit
    80, -- Balance_Carry_Over_Cap - int
    80, -- Available_Balance_Cap - int
    GETDATE(), -- Updated_On - datetime
    10347, -- Updated_By - int
    0, -- Update_Count - int
    365, -- Rehired_Days - int
    0  -- Is_Show_Last_Pay_Period_Balance - bit
    )
END
ELSE
BEGIN
PRINT 'Record already exist'
END

/*

SELECT * FROM CapsPay.Sick_Time_Accrual_Rule (NOLOCK)
WHERE State = 'CA'

*/