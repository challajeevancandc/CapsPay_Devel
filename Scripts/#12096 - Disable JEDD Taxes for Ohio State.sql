UPDATE CapsPay.Pr_Tax_Type
SET    Is_Exclude_Billing = 1,
       Is_Exclude_Eor = 1,
	   Updated_On = GETDATE(),
	   Updated_By = 10347
WHERE  Tax_Type IN('39-000-0000-JEDD-064','39-000-0000-JEDD-132','39-000-0000-JEDD-133','39-000-0000-JEDD-134')