DELETE FROM CapsPay.Sick_Time_City_Zip_Code_Mapping
WHERE City='TACOMA'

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
            SELECT 'WA TACOMA SICK TIME' ,
                   'WA' ,
                   'TACOMA' ,
                   '2016-02-01' ,
                   80 ,
                   0 ,
                   0 ,
                   0 ,
                   0 ,
                   40 ,
                   1.00 ,
                   0 ,
                   1 ,
                   0 ,
                   1 ,
                   365 ,
                   90 ,
                   NULL ,
                   1 ,
                   0 ,
                   0 ,
                   40 ,
                   0 ,
                   GETDATE() ,
                   10347 ,
                   0;

INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('WA' ,'TACOMA' ,'' ,'98401' ,'98401' ,'2016-02-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('WA' ,'TACOMA' ,'' ,'98402' ,'98402' ,'2016-02-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('WA' ,'TACOMA' ,'' ,'98403' ,'98403' ,'2016-02-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('WA' ,'TACOMA' ,'' ,'98404' ,'98404' ,'2016-02-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('WA' ,'TACOMA' ,'' ,'98405' ,'98405' ,'2016-02-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('WA' ,'TACOMA' ,'' ,'98406' ,'98406' ,'2016-02-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('WA' ,'TACOMA' ,'' ,'98407' ,'98407' ,'2016-02-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('WA' ,'TACOMA' ,'' ,'98408' ,'98408' ,'2016-02-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('WA' ,'TACOMA' ,'' ,'98409' ,'98409' ,'2016-02-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('WA' ,'TACOMA' ,'' ,'98411' ,'98411' ,'2016-02-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('WA' ,'TACOMA' ,'' ,'98412' ,'98412' ,'2016-02-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('WA' ,'TACOMA' ,'' ,'98413' ,'98413' ,'2016-02-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('WA' ,'TACOMA' ,'' ,'98415' ,'98415' ,'2016-02-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('WA' ,'TACOMA' ,'' ,'98416' ,'98416' ,'2016-02-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('WA' ,'TACOMA' ,'' ,'98417' ,'98417' ,'2016-02-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('WA' ,'TACOMA' ,'' ,'98418' ,'98418' ,'2016-02-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('WA' ,'TACOMA' ,'' ,'98419' ,'98419' ,'2016-02-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('WA' ,'TACOMA' ,'' ,'98421' ,'98421' ,'2016-02-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('WA' ,'TACOMA' ,'' ,'98422' ,'98422' ,'2016-02-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('WA' ,'TACOMA' ,'' ,'98424' ,'98424' ,'2016-02-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('WA' ,'TACOMA' ,'' ,'98430' ,'98430' ,'2016-02-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('WA' ,'TACOMA' ,'' ,'98431' ,'98431' ,'2016-02-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('WA' ,'TACOMA' ,'' ,'98433' ,'98433' ,'2016-02-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('WA' ,'TACOMA' ,'' ,'98438' ,'98438' ,'2016-02-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('WA' ,'TACOMA' ,'' ,'98439' ,'98439' ,'2016-02-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('WA' ,'TACOMA' ,'' ,'98443' ,'98443' ,'2016-02-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('WA' ,'TACOMA' ,'' ,'98444' ,'98444' ,'2016-02-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('WA' ,'TACOMA' ,'' ,'98445' ,'98445' ,'2016-02-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('WA' ,'TACOMA' ,'' ,'98446' ,'98446' ,'2016-02-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('WA' ,'TACOMA' ,'' ,'98447' ,'98447' ,'2016-02-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('WA' ,'TACOMA' ,'' ,'98448' ,'98448' ,'2016-02-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('WA' ,'TACOMA' ,'' ,'98464' ,'98464' ,'2016-02-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('WA' ,'TACOMA' ,'' ,'98465' ,'98465' ,'2016-02-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('WA' ,'TACOMA' ,'' ,'98466' ,'98466' ,'2016-02-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('WA' ,'TACOMA' ,'' ,'98467' ,'98467' ,'2016-02-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('WA' ,'TACOMA' ,'' ,'98471' ,'98471' ,'2016-02-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('WA' ,'TACOMA' ,'' ,'98481' ,'98481' ,'2016-02-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('WA' ,'TACOMA' ,'' ,'98490' ,'98490' ,'2016-02-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('WA' ,'TACOMA' ,'' ,'98493' ,'98493' ,'2016-02-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('WA' ,'TACOMA' ,'' ,'98496' ,'98496' ,'2016-02-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('WA' ,'TACOMA' ,'' ,'98497' ,'98497' ,'2016-02-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('WA' ,'TACOMA' ,'' ,'98498' ,'98498' ,'2016-02-01')
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (State ,City ,County ,zip_from ,zip_to ,effective_date) VALUES ('WA' ,'TACOMA' ,'' ,'98499' ,'98499' ,'2016-02-01')