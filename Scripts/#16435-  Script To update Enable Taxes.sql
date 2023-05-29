UPDATE
    CapsPay.Pr_Tax_Type
SET
    Is_Exclude_Billing = 0,
    Is_Exclude_Eor = 0,
	Updated_By=10347,
	Updated_On=GETDATE()
WHERE
    Tax_Type IN (
                    '21-000-488876-OLF-000',
					'69-000-0000-WST-000',
					'39-000-1065468-CITY-000',
					'42-063-1215289-LST-323303'
					);