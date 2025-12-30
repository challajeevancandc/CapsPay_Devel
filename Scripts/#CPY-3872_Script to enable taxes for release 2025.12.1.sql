UPDATE
    CapsPay.Pr_Tax_Type
SET
    Is_Exclude_Billing = 0,
    Is_Exclude_Eor = 0,
    Updated_On = GETDATE(),
    Updated_By = 10347
FROM
    CapsPay.Pr_Tax_Type AS ptt
WHERE
    ptt.Tax_Type IN (
                        '39-000-1064365-CITY-000', 
						'39-000-1048536-CITY-000',
						'39-000-1061018-CITY-000',
						'39-000-1057795-CITY-000',
						'39-000-1048957-CITY-000',
						'39-000-1065046-CITY-000',
						'39-000-1065163-CITY-000',
						'39-000-1076745-CITY-000',
						'39-000-1065369-CITY-000'
                    );