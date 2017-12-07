ALTER TABLE CapsPay.Sick_Time_Accrual_Processed_Data
  ADD is_deleted BIT NOT NULL DEFAULT 0, processed_week_number INT, tmp_id INT

ALTER TABLE CapsPay.Sick_Time_Accrual_Processed_History_Data
  ADD is_deleted BIT NOT NULL DEFAULT 0, processed_week_number INT

ALTER TABLE CapsPay.Sick_Time_Accrual_Caps_Weekly_Data
  ADD is_deleted BIT NOT NULL DEFAULT 0, first_worked_date DATE, processed_week_number INT, total_worked_hours DECIMAL NOT NULL DEFAULT 0



