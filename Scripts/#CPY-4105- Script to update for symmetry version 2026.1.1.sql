UPDATE CapsPay.Pr_Tax_Type
SET Mastertax_Code = 'BREKYCWT',
	W2_Local = 'Breathitt',
    Updated_By = 10347,
    Updated_On = GETDATE()
WHERE  Tax_Type = '21-025-0000-OLF-000'
AND Is_Deleted=0;