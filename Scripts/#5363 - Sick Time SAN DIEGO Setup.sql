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
            SELECT 'SAN DIEGO SICK TIME' ,
                   'CA' ,
                   'SAN DIEGO' ,
                   '2016-07-11' ,
                   2 ,
                   90 ,
                   0 ,
                   0 ,
                   0 ,
                   30 ,
                   1.00 ,
                   80 ,
                   1 ,
                   0 ,
                   1 ,
                   180 ,
                   0 ,
                   NULL ,
                   1 ,
                   0 ,
                   1 ,
                   80 ,
                   40 ,
                   GETDATE() ,
                   10347 ,
                   0;

INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92105','92105','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92106','92106','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92107','92107','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92108','92108','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92113','92113','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92114','92114','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92115','92115','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92116','92116','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92117','92117','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92122','92122','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92123','92123','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92124','92124','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92126','92126','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92127','92127','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92101','92101','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92102','92102','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92103','92103','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92104','92104','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92109','92109','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92110','92110','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92111','92111','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92112','92112','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92119','92119','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92120','92120','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92121','92121','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92128','92128','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92129','92129','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92130','92130','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92131','92131','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92136','92136','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92137','92137','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92145','92145','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92147','92147','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92132','92132','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92134','92134','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92135','92135','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92138','92138','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92139','92139','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92140','92140','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92142','92142','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92149','92149','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92150','92150','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92152','92152','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92158','92158','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92159','92159','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92160','92160','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92161','92161','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92162','92162','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92163','92163','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92164','92164','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92165','92165','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92171','92171','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92172','92172','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92174','92174','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92179','92179','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92182','92182','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92184','92184','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92192','92192','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92193','92193','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92195','92195','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92196','92196','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92197','92197','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92153','92153','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92154','92154','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92155','92155','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92166','92166','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92167','92167','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92168','92168','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92169','92169','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92170','92170','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92175','92175','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92176','92176','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92177','92177','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92186','92186','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92187','92187','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92190','92190','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92191','92191','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92198','92198','2016-07-11')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('CA','SAN DIEGO','' ,'92199','92199','2016-07-11')