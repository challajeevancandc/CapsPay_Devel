IF NOT EXISTS
(
    SELECT 1
    FROM CapsPay.Currency_Exchange_Rates
    WHERE Iso_Country_Id = 39
          AND Currency_Type = 'CAD'
          AND Versus_Iso_Country_Id = 226
          AND Versus_Country_Currency_Type = 'USD'
)
BEGIN
    INSERT INTO CapsPay.Currency_Exchange_Rates
    (
        Iso_Country_Id,
        Currency_Type,
        Exchange_Rate,
        Versus_Iso_Country_Id,
        Versus_Country_Currency_Type,
        Updated_On,
        Updated_By
    )
    VALUES
    (   39,        -- Iso_Country_Id - smallint
        'CAD',     -- Currency_Type - varchar(50)
        0.73,      -- Exchange_Rate - decimal(5, 2)
        226,       -- Versus_Iso_Country_Id - smallint
        'USD',     -- Versus_Country_Currency_Type - varchar(50)
        GETDATE(), -- Updated_On - datetime
        10347      -- Updated_By - int
        );
END;
