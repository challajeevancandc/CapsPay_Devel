UPDATE CapsPay.Pr_Tax_Type
SET   Is_Exclude_Billing = 0,
      Is_Exclude_Eor = 0,
	  Updated_By=10347,
	  Updated_On=GETDATE()
WHERE Tax_Type In ('41-000-0000-FLI-000','41-000-0000-ER_FLI-000');