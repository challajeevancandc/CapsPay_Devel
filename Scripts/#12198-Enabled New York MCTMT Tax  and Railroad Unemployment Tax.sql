UPDATE CapsPay.Pr_Tax_Type
SET    Is_Exclude_Eor = 0,
	   Updated_On = GETDATE(),
	   Updated_By = 10347
WHERE  Tax_Type IN ('36-000-0000-ER_MCTMT-000','00-000-0000-ER_RUIA-000')