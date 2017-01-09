CREATE TABLE CapsPay.Client_Sick_Time_Accrual_Rule
(Client_Sick_Time_Accrual_Rule_Id INT,
 Sick_Time_Rule_Id INT,
 Client_Id INT,
 Max_Accrual_Per_Year INT, 
 Created_On DATETIME DEFAULT GETDATE(),
 Created_By INT,
 Update_On DATETIME DEFAULT GETDATE(),
 Updated_By INT,
 Update_Count INT,
 Is_Deleted BIT DEFAULT 0)
GO

ALTER TABLE CapsPay.Client_Sick_Time_Accrual_Rule ADD CONSTRAINT FK_Client_Sick_Time_Accrual_Rule_Client_Id_Cl_Client FOREIGN KEY (Client_Id) REFERENCES CapsPay.Cl_Client(Client_Id)
GO
ALTER TABLE CapsPay.Client_Sick_Time_Accrual_Rule ADD CONSTRAINT FK_Client_Sick_Time_Accrual_Rule_Sick_Time_Rule_Id_Sick_Time_Accrual_Rule FOREIGN KEY (Sick_Time_Rule_Id) REFERENCES CapsPay.Sick_Time_Accrual_Rule(Rule_Id)
GO