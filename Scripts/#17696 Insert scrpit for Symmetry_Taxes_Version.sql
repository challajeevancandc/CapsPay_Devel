INSERT INTO CapsPay.Symmetry_Tables
(
    Table_Name,
    Release_Num,
    Input_Json,
    Is_Proessed,
    Created_On,
    Created_By
)
VALUES
(   'Symmetry_Taxes_Version',      -- Table_Name - varchar(100)
    'R01',      -- Release_Num - varchar(100)
    '[
    {
        "product_name": "ste",
        "version_number": "2024-R1b"
    }
]',    -- Input_Json - varchar(max)
    0, -- Is_Proessed - bit
    GETDATE(), -- Created_On - datetime
    10347     -- Created_By - int
    )