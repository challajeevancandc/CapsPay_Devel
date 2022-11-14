if not exists (select 1 from CapsPay.Sick_Time_Accrual_Rule where [Rule_Name] ='SF PUBLIC HEALTH EMERGENCY LEAVE' and Is_Deleted=0 and is_active=1)

INSERT INTO CapsPay.Sick_Time_Accrual_Rule
    (
        
        [Rule_Name],
        [State],
        [City],
        [Effective_Date],
        [Employee_Min_Work_Hours],
        [Employee_Min_Work_Days],
        [Employee_Min_Weekly_Work_Hours],
        [Min_Employees_Count],
        [Max_Employee_Count],
        [Accrual_Min_Hours],
        [Accrual_Rate],
        [Max_Accrual_Per_Year],
        [Is_Balance_Carry_Over],
        [Is_Payout],
        [Is_Carry_On_Rehire],
        [Wait_Period_Days],
        [Rule_Order],
        [Is_Active],
        [Is_Deleted],
        [is_show_on_check_stub],
        [Balance_Carry_Over_Cap],
        [Available_Balance_Cap],
        [Updated_On],
        [Updated_By],
        [Update_Count],
        [Rehired_Days],
        [Is_Show_Last_Pay_Period_Balance],
        [Is_Display_YTD_Sick_Time_Used],
        [Valid_From],
        [Valid_To]
    )
VALUES
    (
         'SF PUBLIC HEALTH EMERGENCY LEAVE', 'CA', 'SAN FRANCISCO', N'2022-10-01', 0, 0, 0, NULL, NULL, 0, 0.0000,
        0, 0, 0, 0, 0, NULL, 0, 0, 1, 0, 0, GETDATE(), 10347, 0, NULL, 0, 0, GETDATE(), GETDATE()
    );
