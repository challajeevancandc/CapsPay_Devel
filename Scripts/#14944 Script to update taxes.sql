

UPDATE
    CapsPay.Pr_Tax_Type
SET
    Is_Exclude_Billing = 0,
    Is_Exclude_Eor = 0
WHERE
    Tax_Type IN (
                    '66-000-0000-SIT-000', '69-000-0000-SIT-000'
                );