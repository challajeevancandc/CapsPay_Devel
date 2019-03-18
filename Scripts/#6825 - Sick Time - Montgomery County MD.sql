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
            SELECT 'MD MONTGOMERY COUNTY' ,
                   'MD' ,
                   'MONTOGOMERY CO' ,
                   '2016-10-01' ,
                   8 ,
                   0 ,
                   0 ,
                   0 ,
                   0 ,
                   30 ,
                   1.00 ,
                   80 ,
                   1 ,
                   0 ,
                   1 ,
                   270 ,
                   90 ,
                   NULL ,
                   1 ,
                   0 ,
                   1 ,
                   56 ,
                   80 ,
                   GETDATE() ,
                   10347 ,
                   0;

INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('MD' ,'MONTOGOMERY CO' ,'' ,'20886' ,'20886' ,'2016-10-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('MD' ,'MONTOGOMERY CO' ,'' ,'20895' ,'20895' ,'2016-10-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('MD' ,'MONTOGOMERY CO' ,'' ,'20896' ,'20896' ,'2016-10-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('MD' ,'MONTOGOMERY CO' ,'' ,'20899' ,'20899' ,'2016-10-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('MD' ,'MONTOGOMERY CO' ,'' ,'20902' ,'20902' ,'2016-10-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('MD' ,'MONTOGOMERY CO' ,'' ,'20901' ,'20901' ,'2016-10-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('MD' ,'MONTOGOMERY CO' ,'' ,'20904' ,'20904' ,'2016-10-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('MD' ,'MONTOGOMERY CO' ,'' ,'20903' ,'20903' ,'2016-10-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('MD' ,'MONTOGOMERY CO' ,'' ,'20906' ,'20906' ,'2016-10-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('MD' ,'MONTOGOMERY CO' ,'' ,'20905' ,'20905' ,'2016-10-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('MD' ,'MONTOGOMERY CO' ,'' ,'20910' ,'20910' ,'2016-10-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('MD' ,'MONTOGOMERY CO' ,'' ,'20912' ,'20912' ,'2016-10-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('MD' ,'MONTOGOMERY CO' ,'' ,'20810' ,'20810' ,'2016-10-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('MD' ,'MONTOGOMERY CO' ,'' ,'20812' ,'20812' ,'2016-10-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('MD' ,'MONTOGOMERY CO' ,'' ,'20811' ,'20811' ,'2016-10-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('MD' ,'MONTOGOMERY CO' ,'' ,'20814' ,'20814' ,'2016-10-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('MD' ,'MONTOGOMERY CO' ,'' ,'20816' ,'20816' ,'2016-10-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('MD' ,'MONTOGOMERY CO' ,'' ,'20815' ,'20815' ,'2016-10-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('MD' ,'MONTOGOMERY CO' ,'' ,'20818' ,'20818' ,'2016-10-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('MD' ,'MONTOGOMERY CO' ,'' ,'20817' ,'20817' ,'2016-10-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('MD' ,'MONTOGOMERY CO' ,'' ,'20833' ,'20833' ,'2016-10-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('MD' ,'MONTOGOMERY CO' ,'' ,'20832' ,'20832' ,'2016-10-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('MD' ,'MONTOGOMERY CO' ,'' ,'20838' ,'20838' ,'2016-10-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('MD' ,'MONTOGOMERY CO' ,'' ,'20837' ,'20837' ,'2016-10-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('MD' ,'MONTOGOMERY CO' ,'' ,'20841' ,'20841' ,'2016-10-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('MD' ,'MONTOGOMERY CO' ,'' ,'20839' ,'20839' ,'2016-10-01')