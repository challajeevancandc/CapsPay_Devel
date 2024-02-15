UPDATE
    CapsPay.Pr_Tax_Type
SET
    Is_Exclude_Billing = 0,
    Is_Exclude_Eor = 0,
	Updated_By=10347,
	Updated_On=GETDATE()
WHERE
    Tax_Type IN (
                    '42-099-1216954-LST-508003', 
					'42-015-1215985-LST-086503',
					'42-107-1215546-LST-540803',
					'42-019-1214995-LST-107503'
                );

-------------------------------------------------------------------------------------
UPDATE
    CapsPay.Pr_Tax_Type
SET Description='Hardin County - OLF',
Updated_By=10347,
Updated_On=GETDATE()
WHERE
    Tax_Type IN ('21-093-0000-OLF-001')