UPDATE CapsPay.Pr_Tax_Type
SET W2_Local = '42',
    Updated_By = 10347,
    Updated_On = GETDATE()
WHERE  Tax_Type = '42-081-1216753-EIT-417202'
AND Is_Deleted=0;
