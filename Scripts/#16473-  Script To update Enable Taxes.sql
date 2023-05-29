UPDATE
    CapsPay.Pr_Tax_Type
SET
    Is_Exclude_Billing = 0,
    Is_Exclude_Eor = 0,
	Updated_By=10347,
	Updated_On=GETDATE()
WHERE
    Tax_Type IN (
                    '33-000-0000-ER_SUTA_SC-024'
					);