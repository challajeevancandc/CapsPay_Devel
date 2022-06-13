UPDATE CapsPay.Pr_Tax_Type
SET    Is_Exclude_Billing = 0,
       Is_Exclude_Eor = 0,
	   Updated_On = GETDATE(),
	   Updated_By = 10347
WHERE  Tax_Type IN('21-000-512617-OLF-000'
'21-000-500083-OLF-000'
'39-000-1064300-CITY-000'
)
