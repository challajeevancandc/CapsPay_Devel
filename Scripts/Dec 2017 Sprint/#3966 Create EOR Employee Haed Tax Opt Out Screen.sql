CREATE TABLE CapsPay.Eo_Eor_Employee_Head_Tax_Opt_Out
(Eor_Employee_Head_Tax_Opt_Out_Id INT IDENTITY(1,1),
 Tax_Non_Symmetry_Id SMALLINT,
 Eor_Employee_Id INT,
 Effective_Date DATE,
 Notes VARCHAR(500) DEFAULT NULL,
 Updated_On DATETIME DEFAULT GETDATE(),
 Created_On DATETIME DEFAULT GETDATE(),
 Updated_By INT,
 Update_Count INT,
 Is_Deleted BIT DEFAULT 0)
GO

ALTER TABLE CapsPay.Eo_Eor_Employee_Head_Tax_Opt_Out ADD CONSTRAINT FK_Eo_Eor_Employee_Head_Tax_Opt_Out_Tax_Non_Symmetry_Id_Pr_Tax_Non_Symmetry
 FOREIGN KEY (Tax_Non_Symmetry_Id) REFERENCES CapsPay.Pr_Tax_Non_Symmetry(Tax_Non_Symmetry_Id)
GO
ALTER TABLE CapsPay.Eo_Eor_Employee_Head_Tax_Opt_Out ADD CONSTRAINT FK_Eo_Eor_Employee_Head_Tax_Opt_Out_Eor_Employee_Id_Eo_Eor_Employee
 FOREIGN KEY (Eor_Employee_Id) REFERENCES CapsPay.Eo_Eor_Employee(Eor_Employee_Id)
GO