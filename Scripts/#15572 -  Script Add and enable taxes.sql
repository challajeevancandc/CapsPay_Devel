UPDATE
    CapsPay.Pr_Tax_Type
SET
    Is_Exclude_Billing = 0,
    Is_Exclude_Eor = 0
WHERE
    Tax_Type IN (
                    '39-000-1065190-CITY-000', 
			  '39-000-1048903-CITY-000'
                );