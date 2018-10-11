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
                                               Rehired_Days ,
                                               Wait_Period_Days ,
                                               Rule_Order ,
                                               Is_Active ,
                                               Is_Deleted ,
                                               is_show_on_check_stub ,
                                               Balance_Carry_Over_Cap ,
                                               Available_Balance_Cap ,
                                               Updated_On ,
                                               Updated_By ,
                                               Update_Count
                                           )
            SELECT 'EMERYVILLE SICK TIME' ,
                   'CA' ,
                   'EMERYVILLE' ,
                   '2015-07-02' ,
                   2 ,
                   0 ,
                   0 ,
                   0 ,
                   0 ,
                   30 ,
                   1.00 ,
                   72 ,
                   1 ,
                   0 ,
                   1 ,
                   365 ,
                   90 ,
                   NULL ,
                   1 ,
                   0 ,
                   1 ,
                   72 ,
                   72 ,
                   GETDATE() ,
                   10347 ,
                   0;

INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (   State ,
                                                        City ,
                                                        County ,
                                                        zip_from ,
                                                        zip_to ,
                                                        effective_date
                                                    )
VALUES (   'CA' ,      -- State - varchar(50)
           'EMERYVILLE' ,      -- City - varchar(100)
           '' ,      -- County - varchar(100)
           '94608' ,      -- zip_from - varchar(10)
           '94608' ,      -- zip_to - varchar(10)
           '2015-07-02' -- effective_date - date
       );
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (   State ,
                                                        City ,
                                                        County ,
                                                        zip_from ,
                                                        zip_to ,
                                                        effective_date
                                                    )
VALUES (   'CA' ,      -- State - varchar(50)
           'EMERYVILLE' ,      -- City - varchar(100)
           '' ,      -- County - varchar(100)
           '94662' ,      -- zip_from - varchar(10)
           '94662' ,      -- zip_to - varchar(10)
           '2015-07-02' -- effective_date - date
       );