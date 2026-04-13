-- Updating MasterTax Code and W2 Local
UPDATE CapsPay.Pr_Tax_Type
SET W2_Local = 'U.Sandusky',
    Updated_By = 10347,
    Updated_On = GETDATE()
WHERE  Tax_Type = '39-000-1065414-CITY-000'
AND Is_Deleted=0;