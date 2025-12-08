INSERT INTO CapsPay.Arrival_Method
(
    Arrival_Method,
    Is_Active,
    Is_Deleted,
    Updated_On,
    Updated_By
)
VALUES
(   'CAPS SharePoint', -- Arrival_Method - varchar(200)
    1, -- Is_Active - bit
    0, -- Is_Deleted - bit
    GETDATE(), -- Updated_On - datetime
    10347  -- Updated_By - int
),
(   'ETC', -- Arrival_Method - varchar(200)
    1, -- Is_Active - bit
    0, -- Is_Deleted - bit
    GETDATE(), -- Updated_On - datetime
    10347  -- Updated_By - int
)