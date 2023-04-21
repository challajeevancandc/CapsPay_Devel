IF NOT EXISTS
(
    SELECT 1
    FROM CapsPay.API_Log
    WHERE Method_Name = 'addUserToOrgProcess'
)
BEGIN
    INSERT INTO CapsPay.API_Log
    (
        Method_Name,
        Step,
        Params,
        Created_On,
        Created_By
    )
    VALUES
    (   'addUserToOrgProcess', -- Method_Name - varchar(1000)
        'parameters',          -- Step - varchar(1000)
        'varstring',           -- Params - varchar(max)
        GETDATE(),             -- Created_On - datetime
        0                      -- Created_By - int
        );

END;
ELSE
BEGIN
    PRINT 'Already EXISTS';
END;
