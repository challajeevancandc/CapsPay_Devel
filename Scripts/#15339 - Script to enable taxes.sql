UPDATE
    CapsPay.Pr_Tax_Type
SET
    Is_Exclude_Billing = 0,
    Is_Exclude_Eor = 0
WHERE
    Tax_Type IN (
                    '21-000-494023-OLF-000', 
					'39-000-1061782-CITY-000'
                );
