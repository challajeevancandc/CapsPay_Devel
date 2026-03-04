-- Enabling Taxes
UPDATE CapsPay.Pr_Tax_Type
SET   Is_Exclude_Billing = 0,
      Is_Exclude_Eor = 0,
	  Updated_By=10347,
	  Updated_On=GETDATE()
WHERE Tax_Type In (
					'39-000-1079943-CITY-000',
					'42-029-1216180-LST-152003',
					'42-079-1216710-LST-409203'					
				  )

-- Updating MasterTax Code and W2 Local
UPDATE CapsPay.Pr_Tax_Type
SET Is_Exclude_Billing = 1,
    Is_Exclude_Eor = 1,
	Mastertax_Code = 'ClgCrnrOHCWT',
	W2_Local = 'College Corner',
    Updated_By = 10347,
    Updated_On = GETDATE()
WHERE  Tax_Type = '39-000-1060986-CITY-000'
AND Is_Deleted=0;

UPDATE CapsPay.Pr_Tax_Type
SET Mastertax_Code = 'ROMWVCWT',
	W2_Local = 'ROMNEY',
    Updated_By = 10347,
    Updated_On = GETDATE()
WHERE  Tax_Type = '54-000-1560582-CITY-000'
AND Is_Deleted=0;

UPDATE CapsPay.Pr_Tax_Type
SET Mastertax_Code = 'SMITHERS CSF',
	W2_Local = 'SMITHERS CSF',
    Updated_By = 10347,
    Updated_On = GETDATE()
WHERE  Tax_Type = '54-000-1547007-CITY-000'
AND Is_Deleted=0;

UPDATE CapsPay.Pr_Tax_Type
SET Mastertax_Code = 'INDIOHCWT',
	W2_Local = 'Indian Hill',
    Updated_By = 10347,
    Updated_On = GETDATE()
WHERE  Tax_Type = '39-000-1079598-CITY-000'
AND Is_Deleted=0;

UPDATE CapsPay.Pr_Tax_Type
SET Mastertax_Code = 'MNERPFML',
    Updated_By = 10347,
    Updated_On = GETDATE()
WHERE  Tax_Type = '27-000-0000-ER_FLI-000'
AND Is_Deleted=0;

UPDATE CapsPay.Pr_Tax_Type
SET Mastertax_Code = 'MNPFML',
    Updated_By = 10347,
    Updated_On = GETDATE()
WHERE  Tax_Type = '27-000-0000-FLI-000'
AND Is_Deleted=0;

UPDATE CapsPay.Pr_Tax_Type
SET W2_Local = '73',
    Updated_By = 10347,
    Updated_On = GETDATE()
WHERE  Tax_Type = '42-003-1214770-EIT-021252'
AND Is_Deleted=0;

UPDATE CapsPay.Pr_Tax_Type
SET W2_Local = '37',
    Updated_By = 10347,
    Updated_On = GETDATE()
WHERE  Tax_Type = '42-073-1215356-EIT-375302'
AND Is_Deleted=0;