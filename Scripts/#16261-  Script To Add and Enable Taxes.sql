UPDATE
    CapsPay.Pr_Tax_Type
SET
    Is_Exclude_Billing = 0,
    Is_Exclude_Eor = 0,
	Updated_By=10347,
	Updated_On=GETDATE()
WHERE
    Tax_Type IN (
                    '21-025-0000-OLF-000',
					'21-207-0000-OLF-000',
					'39-000-1064763-CITY-000'
                );