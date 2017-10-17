ALTER TABLE CapsPay.Sick_Time_Accrual_Processed_Data ADD Is_Deleted BIT NOT NULL DEFAULT 0
ALTER TABLE CapsPay.Sick_Time_Accrual_Processed_History_Data ADD Is_Deleted BIT NOT NULL DEFAULT 0
ALTER TABLE CapsPay.Sick_Time_Accrual_Caps_Weekly_Data ADD Is_Deleted BIT NOT NULL DEFAULT 0
ALTER TABLE CapsPay.Sick_Time_Accrual_Caps_Weekly_Data ADD first_worked_date DATE
ALTER TABLE CapsPay.Sick_Time_Accrual_Caps_Weekly_Data ADD Processed_Week_Number INT
ALTER TABLE CapsPay.Sick_Time_Accrual_Processed_Data ADD Processed_Week_Number INT
ALTER TABLE CapsPay.Sick_Time_Accrual_Processed_History_Data ADD Processed_Week_Number INT