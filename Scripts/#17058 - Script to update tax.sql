UPDATE
    CapsPay.Pr_Tax_Type
SET
    Is_Exclude_Billing = 0,
    Is_Exclude_Eor = 0,
	Updated_By=10347,
	Updated_On=GETDATE()
WHERE
    Tax_Type IN (
                    '21-000-500128-OLF-000', 
					'21-000-504157-OLF-000'
                );
