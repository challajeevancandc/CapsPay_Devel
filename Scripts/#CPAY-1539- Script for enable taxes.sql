UPDATE CapsPay.Pr_Tax_Type
SET Is_Exclude_Billing = 0,
    Is_Exclude_Eor = 0,
    Updated_By = 10347,
    Updated_On = GETDATE()
WHERE  Tax_Type IN ('39-000-1064474-CITY-000','39-000-1075593-CITY-000');
-----------------------------------------------------------------------------------------------------------------
