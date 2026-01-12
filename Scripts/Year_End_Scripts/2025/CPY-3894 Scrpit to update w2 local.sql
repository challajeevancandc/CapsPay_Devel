UPDATE
    CapsPay.Pr_Tax_Type
SET
    W2_Local = 'WellstonSCH',
    Updated_On = 53042,
    Updated_On = GETDATE()
WHERE
    Tax_Type = '39-000-0000-SCHL-4003'
    AND Is_Deleted = 0;



UPDATE
    CapsPay.Pr_Tax_Type
SET
    W2_Local = 'WellstonCIT',
    Updated_On = 53042,
    Updated_On = GETDATE()
WHERE
    Tax_Type = '39-000-1049301-CITY-000'
    AND Is_Deleted = 0;



UPDATE
    CapsPay.Pr_Tax_Type
SET
    W2_Local = 'FALLSTONEIT',
    Updated_On = 53042,
    Updated_On = GETDATE()
WHERE
    Tax_Type = '42-007-1214873-EIT-045653'
    AND Is_Deleted = 0;




UPDATE
    CapsPay.Pr_Tax_Type
SET
    W2_Local = 'ULSTEREIT',
    Updated_On = 53042,
    Updated_On = GETDATE()
WHERE
    Tax_Type = '42-015-1216001-EIT-080503'
    AND Is_Deleted = 0;