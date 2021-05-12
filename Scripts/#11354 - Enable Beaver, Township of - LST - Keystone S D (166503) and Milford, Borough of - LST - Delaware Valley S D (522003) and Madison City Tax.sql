UPDATE CapsPay.Pr_Tax_Type
SET    Is_Exclude_Billing = 0,
       Is_Exclude_Eor = 0,
	   Updated_On = GETDATE(),
	   Updated_By = 10347
WHERE  Tax_Type IN ( '41-000-0000-SST-001', '41-051-0000-SST-002','54-000-1542678-CITY-000') 