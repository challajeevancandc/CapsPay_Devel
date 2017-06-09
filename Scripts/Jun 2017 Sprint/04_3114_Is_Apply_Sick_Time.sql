ALTER TABLE CapsPay.Eo_Eor_Employee_Client_Rehire
ADD is_apply_sick_time BIT NOT NULL DEFAULT 1
;

ALTER TABLE CapsPay.Eo_Eor_Employee_Client_Rehire
ADD Max_Accrual_Per_Year INT NULL DEFAULT 0
