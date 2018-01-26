Drop Index [Ix_Sick_Time_Accrual_Caps_Weekly_Data_Is_Processed_Is_Deleted] ON CapsPay.[Sick_Time_Accrual_Caps_Weekly_Data]
GO
Drop Index [IX_Sick_Time_Accrual_Processed_Data_Client_Id_Eor_Employee_Id_Work_State] ON CapsPay.[Sick_Time_Accrual_Processed_Data]
GO
ALTER TABLE CapsPay.Sick_Time_Accrual_Caps_Weekly_Data ALTER COLUMN Worked_Hours DECIMAL(18,6)
GO
ALTER TABLE CapsPay.Sick_Time_Accrual_Caps_Weekly_Data ALTER COLUMN Sick_Time_Applied_Hours DECIMAL(18,6)
GO
ALTER TABLE CapsPay.Sick_Time_Accrual_Caps_Weekly_Data ALTER COLUMN total_worked_hours DECIMAL(18,6)
GO
ALTER TABLE CapsPay.Sick_Time_Accrual_Processed_Data ALTER COLUMN Total_Worked_Hours DECIMAL(18,6)
GO
ALTER TABLE CapsPay.Sick_Time_Accrual_Processed_Data ALTER COLUMN Total_Sick_Time_Availble DECIMAL(18,6)
GO
ALTER TABLE CapsPay.Sick_Time_Accrual_Processed_Data ALTER COLUMN Total_Sick_Time_Taken DECIMAL(18,6)
GO
ALTER TABLE CapsPay.Sick_Time_Accrual_Processed_Data ALTER COLUMN prev_year_sick_time_available DECIMAL(18,6)
GO
ALTER TABLE CapsPay.Sick_Time_Accrual_Processed_Data ALTER COLUMN partial_hours DECIMAL(18,6)
GO
ALTER TABLE CapsPay.Sick_Time_Accrual_Processed_History_Data ALTER COLUMN Total_Worked_Hours DECIMAL(18,6)
GO
ALTER TABLE CapsPay.Sick_Time_Accrual_Processed_History_Data ALTER COLUMN Total_Sick_Time_Availble DECIMAL(18,6)
GO
ALTER TABLE CapsPay.Sick_Time_Accrual_Processed_History_Data ALTER COLUMN Total_Sick_Time_Taken DECIMAL(18,6)
GO
ALTER TABLE CapsPay.Sick_Time_Accrual_Processed_History_Data ALTER COLUMN prev_year_sick_time_available DECIMAL(18,6)
GO
ALTER TABLE CapsPay.Sick_Time_Accrual_Processed_History_Data ALTER COLUMN partial_hours DECIMAL(18,6)
GO
CREATE NONCLUSTERED INDEX [Ix_Sick_Time_Accrual_Caps_Weekly_Data_Is_Processed_Is_Deleted] ON CapsPay.[Sick_Time_Accrual_Caps_Weekly_Data] (  Is_Processed ASC  , is_deleted ASC  )   INCLUDE ( City , Client_Employee_Count , Client_Id , Employee_Work_Days , Eor_Employee_Id , first_worked_date , Hire_Date , Last_Paid_Date , Last_Worked_Date , processed_week_number , Rehire_Date , Sick_Time_Applied_Hours , Work_State , Worked_Hours )
GO
CREATE NONCLUSTERED INDEX [IX_Sick_Time_Accrual_Processed_Data_Client_Id_Eor_Employee_Id_Work_State] ON CapsPay.[Sick_Time_Accrual_Processed_Data] (  Client_Id ASC  , Eor_Employee_Id ASC  , Work_State ASC  )   INCLUDE ( City , Employee_Accrual_Id , is_deleted , Is_Eligible , Last_Paid_Date , Last_Run_Date , Last_Worked_Date , Num_Worked_Days , partial_hours , prev_year_sick_time_available , Rehire_Date , rule_id , tmp_id , Total_Sick_Time_Availble , Total_Sick_Time_Taken , Total_Worked_Hours )
GO