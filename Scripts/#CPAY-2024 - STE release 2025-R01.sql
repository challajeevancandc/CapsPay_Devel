
UPDATE CapsPay.Pr_Tax_Type
SET Is_Exclude_Billing = 1,
    Is_Exclude_Eor = 1,
    Updated_By = 10347,
    Updated_On = GETDATE()
WHERE Tax_Type = '08-000-204737-CITY-000';

------------------------------------------------------------------------------------------------------------------------

UPDATE CapsPay.Pr_Tax_Type
SET Is_Exclude_Billing = 1,
    Is_Exclude_Eor = 1,
    Updated_By = 10347,
    Updated_On = GETDATE()
WHERE Tax_Type = '08-000-204737-ER_EHT-000';

------------------------------------------------------------------------------------------------------------------------

UPDATE CapsPay.Pr_Tax_Type
SET Is_Exclude_Billing = 0,
    Is_Exclude_Eor = 0,
    Updated_By = 10347,
    Updated_On = GETDATE()
WHERE Tax_Type = '08-000-0000-ER_SUTA_SC-005';

------------------------------------------------------------------------------------------------------------------------

UPDATE CapsPay.Pr_Tax_Type
SET Is_Exclude_Billing = 0,
    Is_Exclude_Eor = 0,
    Updated_By = 10347,
    Updated_On = GETDATE()
WHERE Tax_Type = '08-000-0000-ER_SUTA_SC-063';

------------------------------------------------------------------------------------------------------------------------
 
 UPDATE CapsPay.Pr_Tax_Type
SET Description = 'Oregon Workers'' Benefit Fund Assessment - Employer',
    Updated_By = 10347,
    Updated_On = GETDATE()
WHERE Tax_Type = '41-000-0000-ER_WC-000';

------------------------------------------------------------------------------------------------------------------------

 UPDATE CapsPay.Pr_Tax_Type
SET Description = 'Oregon Workers'' Benefit Fund Assessment - Employee',
    Updated_By = 10347,
    Updated_On = GETDATE()
WHERE Tax_Type = '41-000-0000-WC-000';