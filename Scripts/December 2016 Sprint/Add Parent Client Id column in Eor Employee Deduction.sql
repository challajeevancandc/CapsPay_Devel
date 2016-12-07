ALTER TABLE CapsPay.Eo_Eor_Employee_Deduction
ADD Client_Parent_Id INT DEFAULT NULL
GO 
ALTER TABLE CapsPay.Eo_Eor_Employee_Deduction ADD CONSTRAINT FK_Eo_Eor_Employee_Deduction_Client_Parent_Id_Cl_Client FOREIGN KEY(Client_Parent_Id) REFERENCES CapsPay.Cl_Client(Client_Id)
GO 