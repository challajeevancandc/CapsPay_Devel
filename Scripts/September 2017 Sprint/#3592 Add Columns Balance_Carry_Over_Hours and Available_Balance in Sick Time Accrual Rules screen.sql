ALTER TABLE CapsPay.Sick_Time_Accrual_Rule 
ADD Balance_Carry_Over_Cap INT DEFAULT 0 NOT NULL,
Available_Balance_Cap INT DEFAULT 0 NOT NULL,
Updated_On DATETIME DEFAULT GETDATE() NOT NULL,
Updated_By INT DEFAULT NULL,
Update_Count INT DEFAULT 0 NOT NULL;