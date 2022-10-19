UPDATE CapsPay.Pr_Tax_Type
SET    Is_Exclude_Billing = 0,
       Is_Exclude_Eor = 0,
	   Updated_On = GETDATE(),
	   Updated_By = 10347
 WHERE  Tax_Type IN('39-000-1049274-CITY-000',
'39-000-1047053-CITY-000',
'39-000-1047579-CITY-000')
