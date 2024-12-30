/*

SELECT * FROM CapsPay.As_Expense_Definition
WHERE Is_Deleted = 0
AND Expense_Code IN ('MIL','MILN')


SELECT * FROM [CapsPay].[As_Expense_Scale_Rate] 
WHERE IS_DELETED = 0 
AND Expense_Definition_Id IN (2, 22)

Expense Code: MIL and MILN
Update Contract Scale Rate to 0.67

old 
Scale_Rate
0.655
*/
-- updates the contract scale rate
UPDATE CapsPay.As_Expense_Definition
SET Scale_Rate = 0.70 , Updated_On = GETDATE() , Updated_By = 53042
WHERE Is_Deleted = 0
AND Expense_Code IN ('MIL','MILN')
GO

--updates each contract
update [CapsPay].[As_Expense_Scale_Rate] 
		set Scale_Rate = 0.70,
		Updated_By = 53042,
		Updated_On = GETDATE()
WHERE IS_DELETED = 0 
AND Expense_Definition_Id IN (2, 22)
GO