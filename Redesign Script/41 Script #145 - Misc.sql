ALTER TABLE CapsPay.Eo_Eor_Employee ADD Source Varchar(10)
GO
Alter TABLE CapsPay.Pa_Batch ADD Source Varchar(10)
GO

UPDATE CapsPay.Pr_Tax_States
SET State_Name = REPLACE(State_Name,' ','')