UPDATE
    CapsPay.Pr_Tax_Type
SET
    Is_Exclude_Billing = 0,
    Is_Exclude_Eor = 0
WHERE
    Tax_Type IN (
                    '16-000-0000-ER_SUTA_SC-013', 
					'39-000-1048521-CITY-000',
					'39-000-1065069-CITY-000',
					'39-000-1061709-CITY-000',
					'39-000-1047551-CITY-000'
                );
