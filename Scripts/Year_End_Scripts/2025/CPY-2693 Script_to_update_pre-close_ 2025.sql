UPDATE eorstatus
SET eorstatus.Eor_Status = 'Pre-Close',
    eorstatus.Updated_On = GETDATE(),
    eorstatus.Updated_By = 53042
FROM CapsPay.Aa_Eor_Status eorstatus
WHERE Eor_Year = 2025;





