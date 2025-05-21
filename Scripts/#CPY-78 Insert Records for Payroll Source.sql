UPDATE CapsPay.Payroll_Source SET Payroll_Source='CAPS EXTERNAL' WHERE Payroll_Source_Id=1
 
UPDATE CapsPay.Payroll_Source SET is_active=0 WHERE Payroll_Source_Id IN (2,3,4,5,7,9,11)
 
UPDATE CapsPay.Payroll_Source SET is_active=1,Is_Deleted=0 WHERE Payroll_Source_Id IN (1,6,8,10)
 
SET IDENTITY_INSERT CapsPay.Payroll_Source ON;
INSERT INTO CapsPay.Payroll_Source
    ( Payroll_Source_Id,
        Payroll_Source,
        Is_Active,
        Is_Deleted
    )
VALUES
    ( 12,
        'FPS', -- Payroll_Source - varchar(200)
        1, -- Is_Active - bit
        0  -- Is_Deleted - bit
    ),
 
    ( 13,
        'EXCEL IMPORT', -- Payroll_Source - varchar(200)
        1, -- Is_Active - bit
        0  -- Is_Deleted - bit
    ),
 
    ( 14,
        'CAPS', -- Payroll_Source - varchar(200)
        1, -- Is_Active - bit
        0  -- Is_Deleted - bit
    )
SET IDENTITY_INSERT CapsPay.Payroll_Source OFF;