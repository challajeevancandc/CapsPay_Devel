UPDATE CapsPay.Pr_Tax_Type
SET    Is_Exclude_Billing = 0,
       Is_Exclude_Eor = 0,
	   Updated_On = GETDATE(),
	   Updated_By = 10347
WHERE  Tax_Type IN ('01-000-159683-CITY-000', '08-000-0000-ER_FLI-000', '08-000-0000-FLI-000')