UPDATE CapsPay.Pr_Tax_Type
SET    Is_Exclude_Billing = 0,
       Is_Exclude_Eor = 0,
	   Updated_On = GETDATE(),
	   Updated_By = 10347
WHERE  Tax_Type IN ( '21-000-501513-OLF-000', '39-000-1061440-CITY-000', '39-000-1061483-CITY-000', '27-000-0000-ER_SUTA_SC-043') 