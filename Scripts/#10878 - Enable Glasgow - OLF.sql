UPDATE CapsPay.Pr_Tax_Type
SET    Is_Exclude_Billing = 0,
       Is_Exclude_Eor = 0,
	   Updated_On = GETDATE(),
	   Updated_By = 15201
WHERE  Tax_Type IN ( '21-000-492876-OLF-000') 