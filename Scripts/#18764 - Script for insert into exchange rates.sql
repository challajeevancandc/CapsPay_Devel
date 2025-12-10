INSERT INTO CapsPay.Currency_Exchange_Rates
    (
        Iso_Country_Id,
        Exchange_Rate,
        Versus_Iso_Country_Id,
        Updated_On,
        Updated_By
    )
VALUES
    (
        '226',      -- Iso_Country_Id - smallint
        1.44,   -- Exchange_Rate - decimal(5, 2)
        39,      -- Versus_Iso_Country_Id - smallint
        GETDATE(), -- Updated_On - datetime
        10347       -- Updated_By - int
    )