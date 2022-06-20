IF NOT EXISTS(SELECT 1 FROM CapsPay.Sick_Time_Accrual_Rule WHERE rule_name='CO SICK TIME')
BEGIN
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
	'CO SICK TIME',    -- Rule_Name - varchar(100)
    'CO',    -- State - varchar(20)
    '',    -- City - varchar(50)
    '2021-01-01',    -- Effective_Date - date
    0, -- Employee_Min_Work_Hours - int
    0, -- Employee_Min_Work_Days - int
    0, -- Employee_Min_Weekly_Work_Hours - int
    NULL,    -- Min_Employees_Count - int
    NULL,    -- Max_Employee_Count - int
    30,    -- Accrual_Min_Hours - int
    1.00,    -- Accrual_Rate - decimal(4, 2)
    48,    -- Max_Accrual_Per_Year - int
    1, -- Is_Balance_Carry_Over - bit
    0, -- Is_Payout - bit
    1, -- Is_Carry_On_Rehire - bit
    0, -- Wait_Period_Days - int
    NULL, -- Rule_Order - int
    1, -- Is_Active - bit
    0, -- Is_Deleted - bit
    0, -- is_show_on_check_stub - bit
    48, -- Balance_Carry_Over_Cap - int
    48, -- Available_Balance_Cap - int
    GETDATE(), -- Updated_On - datetime
    30819, -- Updated_By - int
    0, -- Update_Count - int
    180, -- Rehired_Days - int
    NULL  -- Is_Show_Last_Pay_Period_Balance - bit
    )
END
ELSE
BEGIN
PRINT 'Record already exist'
END

/*

SELECT * FROM CapsPay.Sick_Time_Accrual_Rule (NOLOCK)
WHERE State = 'CO'

*/