UPDATE CapsPay.Aa_Eor_Status
SET Eor_Status = 'Closed'
WHERE Eor_Year = '2023';

INSERT INTO CapsPay.Aa_Eor_Status
(
    Eor_Id,
    Eor_Year,
    Eor_Status,
    Update_Count,
    Updated_On,
    Updated_By,
    W2_Period_Last_Work_Date
)
VALUES
(   1,           -- Eor_Id - tinyint
    2024,        -- Eor_Year - varchar(4)
    'Open',      -- Eor_Status - varchar(20)
    0,           -- Update_Count - int
    GETDATE(),   -- Updated_On - datetime
    10347,       -- Updated_By - int
    '2024-12-31' -- W2_Period_Last_Work_Date - date
    );


INSERT INTO CapsPay.Aa_Eor_Status
(
    Eor_Id,
    Eor_Year,
    Eor_Status,
    Update_Count,
    Updated_On,
    Updated_By,
    W2_Period_Last_Work_Date
)
VALUES
(   3,           -- Eor_Id - tinyint
    2024,        -- Eor_Year - varchar(4)
    'Open',      -- Eor_Status - varchar(20)
    0,           -- Update_Count - int
    GETDATE(),   -- Updated_On - datetime
    10347,       -- Updated_By - int
    '2024-12-31' -- W2_Period_Last_Work_Date - date
    );