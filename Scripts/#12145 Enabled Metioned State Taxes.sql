UPDATE CapsPay.Pr_Tax_Type
SET    Is_Exclude_Billing = 0,
       Is_Exclude_Eor = 0,
	   Updated_On = GETDATE(),
	   Updated_By = 10347
WHERE  Tax_Type IN ('39-000-1083966-CITY-000', '39-000-1046206-CITY-000')