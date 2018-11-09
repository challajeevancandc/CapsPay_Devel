INSERT INTO CapsPay.Sick_Time_Accrual_Rule (   Rule_Name ,
                                               State ,
                                               City ,
                                               Effective_Date ,
                                               Employee_Min_Work_Hours ,
                                               Employee_Min_Work_Days ,
                                               Employee_Min_Weekly_Work_Hours ,
                                               Min_Employees_Count ,
                                               Max_Employee_Count ,
                                               Accrual_Min_Hours ,
                                               Accrual_Rate ,
                                               Max_Accrual_Per_Year ,
                                               Is_Balance_Carry_Over ,
                                               Is_Payout ,
                                               Is_Carry_On_Rehire ,
                                               Wait_Period_Days ,
                                               Rule_Order ,
                                               Is_Active ,
                                               Is_Deleted ,
                                               is_show_on_check_stub ,
                                               Balance_Carry_Over_Cap ,
                                               Available_Balance_Cap ,
                                               Updated_On ,
                                               Updated_By ,
                                               Update_Count ,
                                               Rehired_Days
                                           )
VALUES (   'NEW JERSEY SICK TIME' ,        -- Rule_Name - varchar(100)
           'NJ' ,        -- State - varchar(20)
           '' ,        -- City - varchar(50)
           '2018-10-29' , -- Effective_Date - date
           0 ,         -- Employee_Min_Work_Hours - int
           0 ,         -- Employee_Min_Work_Days - int
           0 ,         -- Employee_Min_Weekly_Work_Hours - int
           0 ,         -- Min_Employees_Count - int
           0 ,         -- Max_Employee_Count - int
           30 ,         -- Accrual_Min_Hours - int
           1.00 ,      -- Accrual_Rate - decimal(4, 2)
           40 ,         -- Max_Accrual_Per_Year - int
           1 ,      -- Is_Balance_Carry_Over - bit
           0 ,      -- Is_Payout - bit
           1 ,      -- Is_Carry_On_Rehire - bit
           120 ,         -- Wait_Period_Days - int
           0 ,         -- Rule_Order - int
           1 ,      -- Is_Active - bit
           0 ,      -- Is_Deleted - bit
           0 ,      -- is_show_on_check_stub - bit
           40 ,         -- Balance_Carry_Over_Cap - int
           40 ,         -- Available_Balance_Cap - int
           GETDATE() , -- Updated_On - datetime
           10347 ,         -- Updated_By - int
           1 ,         -- Update_Count - int
           180           -- Rehired_Days - int
       )